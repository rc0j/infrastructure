# Terraform

All Terraform lives in `terraform/prod/`. Each folder is **independent**: you `cd` into
it and run `terraform init / plan / apply` there. Each folder has its own state file, so a
mistake in one can't affect another.

```text
terraform/prod/
├── compute/<vm>/            # one folder per VM
├── network/                 # Proxmox firewall (applied by CI)
└── dns/
    ├── adguard-rewrites/    # local DNS names (applied by CI)
    └── adguard-filters/     # block/allow lists (by hand)
```

Every folder has the same three files:

| File | What's in it |
|------|--------------|
| `main.tf` | The actual stuff: the VM, firewall rules, DNS records… |
| `providers.tf` | Which provider (plugin) to use, its version, and how to connect |
| `variables.tf` | Only the password variable. The value is never written in the repo |

| Folder | Provider | State | Applied by |
|--------|----------|-------|------------|
| `compute/<vm>/` | telmate/proxmox 3.0.2-rc10 | Local `terraform.tfstate` (gitignored) | By hand |
| `network/` | bpg/proxmox 0.122.0 | Runner disk: `/var/local/terraform-state/firewall.tfstate` | CI (`orion-firewall.yml`) |
| `dns/adguard-rewrites/` | gmichels/adguard ≥ 1.7.0 | Runner disk: `/var/local/terraform-state/adguard-dns.tfstate` | CI (`adguard-dns.yml`) |
| `dns/adguard-filters/` | gmichels/adguard ≥ 1.7.0 | Local | By hand |

## Passwords

Passwords are not in the repo. Set them in your terminal before you run Terraform:

```bash
export TF_VAR_proxmox_admin_password='...'   # for compute/* and network/
export TF_VAR_adguard_admin_password='...'   # for dns/*
```

Terraform automatically reads any environment variable named `TF_VAR_<name>` into
`var.<name>`.

## VMs (`compute/`)

Each VM's `main.tf` holds one `proxmox_vm_qemu` resource with every value written in, so
you can read the whole VM in one file. It's split into sections: identity, size,
cloud-init (IP and SSH keys), disks and network card.

`count = 1` is left on purpose. The existing state files refer to the VM as
`proxmox_vm_qemu.cloudinit[0]`, and removing `count` would make Terraform think it has to
replace the VM.

### Changing a VM

```bash
cd terraform/prod/compute/vlimmich
$EDITOR main.tf          # e.g. memory = 4096
terraform plan           # read it! look for "update in-place" vs "must be replaced"
terraform apply
```

### Creating a new VM

```bash
cp -r terraform/prod/compute/vlimmich terraform/prod/compute/vlnewhost
cd terraform/prod/compute/vlnewhost
rm -rf .terraform .terraform.lock.hcl terraform.tfstate*   # don't copy another VM's state!
$EDITOR main.tf      # name, vmid (192<octet>), target_node, ip, a NEW unique MAC, sizing
terraform init && terraform plan && terraform apply
```

After it boots:

1. Add the host to `ansible/inventories/prod/hosts.yml` and run `ansible/main.yml` against it.
2. Add a DNS name to `dns/adguard-rewrites/main.tf` and merge to `main`.
3. If the VM needs a firewall, add a security group in `network/firewall.tf`.
4. Add the IP and MAC to phpIPAM, and add it to Centreon.

`vlnode01/` was never created by Terraform. Fill in its `TODO` values from the Proxmox UI,
then import it (the command is at the top of its `main.tf`).

### Templates in use

| Template | OS | Used by |
|----------|----|---------|
| `debian-template-restore` | Debian (cloud-init) | Most VMs |
| `template-generic-alma-9.8` | AlmaLinux 9.8 | VLCENTREON (Centreon packages target EL) |

## Network – Proxmox firewall

File: `terraform/prod/network/firewall.tf`. It logs in to `orion` as `root@pam`, with the
password from `TF_VAR_proxmox_admin_password`.

Each protected VM gets three resources:

```hcl
resource "proxmox_virtual_environment_cluster_firewall_security_group" "<svc>_sg" { ...rules... }
resource "proxmox_virtual_environment_firewall_options" "<svc>_policy" {   # enable + DROP inbound
  node_name = "orion"; vm_id = <id>; enabled = true; input_policy = "DROP"
}
resource "proxmox_virtual_environment_firewall_rules" "<svc>_vm_rules" {   # attach the group
  rule { type = "in"; security_group = <svc>_sg.name }
}
```

### Allowed inbound ports

| Group | VMID | TCP | UDP | Other |
|-------|------|-----|-----|-------|
| `vaultwarden-sg` | 19299 | 22 (from 192.168.100.0/24 only), 8000 (Vaultwarden), 161 | 161 | ICMP |
| `immich-sg` | 192104 | 22, 2283 (Immich), 161 | 161 | ICMP |
| `adguard-sg` | 192105 | 22, 53, 3000 (AdGuard UI) | 53, 161 | ICMP |
| `opencloud_sg` | 192101 | 22, 9200 (OpenCloud) | 161 | ICMP |
| `vlnode01-sg` | 19298 | 22, 80, 443, 81 (NPM admin), 8080 (phpIPAM), 9100 (node_exporter), 8082 (cAdvisor), 5984 (CouchDB/Obsidian), 8384 (Syncthing UI), 22000, 21027, 22067, 22068 (Syncthing) | 161, 22000, 21027, 22067 | ICMP |

All groups allow every outbound connection. Every rule sets `log = "info"`, so accepted
packets show up in the Proxmox firewall log.

**To change a rule**, add a `rule {}` block to that VM's security group in `firewall.tf`,
open a PR and merge it to `main`. The `terraform_firewall_update` workflow then plans and
applies the change. Don't run `terraform apply` locally in `network/`, because the real
state file is on the CI runner.

## AdGuard

Both AdGuard folders live in `terraform/prod/dns/` and take the admin password from
`TF_VAR_adguard_admin_password`.

### `dns/adguard-rewrites/`: local DNS records

`main.tf` keeps a `locals.dns_records` map of `name => answer` and turns each entry into an
`adguard_rewrite` with `for_each`. To add a record, add one line to the map and merge to
`main`. The `adguard_dns_update` workflow applies it.

### `dns/adguard-filters/`: filter lists

These are `adguard_list_filter` resources, applied by hand (`terraform apply` with
`TF_VAR_adguard_admin_password` exported):

| Type | Lists |
|------|-------|
| Blocklists | OISD Big, AdGuard HostlistsRegistry filters 10, 11, 61 |
| Allowlists | GoodnessJSON (main, referral-sites, optional), O365 whitelist, a Mauritius allowlist gist and a custom gist (both owned by `rc0j`) |

## Conventions and tips

- Provider versions are pinned exactly in each `providers.tf` (`3.0.2-rc10`, `0.122.0`),
  and Renovate opens PRs to bump them.
- Run `terraform fmt -recursive terraform/` before you commit.
- `.terraform/` and the lock files are gitignored, so every `terraform init` re-downloads
  the providers (~20 MB per folder).
- State files are gitignored. The state for each `compute/*` root exists **only on the
  machine that last applied it**, so back up `terraform/prod/compute/*/terraform.tfstate`
  or move to a remote backend (see [known issues](known-issues.md)).
