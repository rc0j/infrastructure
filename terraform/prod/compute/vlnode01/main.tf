# VLNODE01 was never created by Terraform (there was no tfvars or state for it).
# Before using this file: fill in the TODO values from the Proxmox UI (VMID 19298),
# then run:  terraform import 'proxmox_vm_qemu.cloudinit[0]' orion/qemu/19298

resource "proxmox_vm_qemu" "cloudinit" {
  count = 1 # keep this: the existing state file refers to cloudinit[0]

  # --- Identity ---
  name        = "VLNODE01"
  vmid        = 19298
  target_node = "orion"
  description = "Deployed & managed by Terraform"
  clone       = "debian-template-restore" # template to copy from
  vm_state    = "running"                 # Terraform keeps the VM powered on
  onboot      = true                      # start when Proxmox boots

  # --- Size ---
  cores   = 1 # TODO: check in Proxmox
  sockets = 1
  memory  = 0 # TODO: MB, check in Proxmox
  scsihw  = "virtio-scsi-pci"

  # --- Cloud-init (network + SSH) ---
  os_type   = "cloud-init"
  ipconfig0 = "ip=192.168.100.98/24,gw=192.168.100.1"
  ssh_user  = "root"
  sshkeys   = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJi9QOy/QVWlFd0+aJ1b4rhrze1C/HPYW0IDAvH5Ic9x raifcoonjah@protonmail.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJQ0La48tvrn1X5AVzYXmOioaW6lPczO1lbYYNK5Sz+p root@orion"

  # --- Disks ---
  # Order matters: Proxmox lists ide2 before scsi0, so keep the cloud-init disk first.
  boot = "order=scsi0"

  disk {
    type    = "cloudinit"
    slot    = "ide2"
    storage = "local"
    format  = "qcow2"
  }

  disk {
    type    = "disk"
    slot    = "scsi0"
    storage = "local"
    format  = "qcow2"
    size    = "TODO" # e.g. "10G", check in Proxmox
  }

  # --- Network card ---
  network {
    id      = 0
    model   = "virtio"
    macaddr = "TODO" # check in Proxmox
    bridge  = "vmbr0"
  }

  # --- Startup order (-1 = Proxmox default, not set) ---
  startup_shutdown {
    order            = -1
    shutdown_timeout = -1
    startup_delay    = -1
  }
}
