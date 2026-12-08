resource "proxmox_vm_qemu" "cloudinit" {
  count = 1 # keep this: the existing state file refers to cloudinit[0]

  # --- Identity ---
  name        = "VLCENTREON"
  vmid        = 192107
  target_node = "orion-node02"
  description = "This VM is created and is managed by Terraform. Any manual changes to this VM may be overwritten by Terraform during the next apply."
  clone       = "template-generic-alma-9.8" # template to copy from
  vm_state    = "running"                   # Terraform keeps the VM powered on
  onboot      = true                        # start when Proxmox boots

  # --- Size ---
  cores   = 2
  sockets = 1
  memory  = 2096 # MB
  scsihw  = "virtio-scsi-pci"

  # --- Cloud-init (network + SSH) ---
  os_type   = "cloud-init"
  ipconfig0 = "ip=192.168.100.107/24,gw=192.168.100.1"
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
    size    = "10G"
  }

  # --- Network card ---
  network {
    id      = 0
    model   = "virtio"
    macaddr = "BC:24:11:A8:64:6B"
    bridge  = "vmbr0"
  }

  # --- Startup order (-1 = Proxmox default, not set) ---
  startup_shutdown {
    order            = -1
    shutdown_timeout = -1
    startup_delay    = -1
  }
}
