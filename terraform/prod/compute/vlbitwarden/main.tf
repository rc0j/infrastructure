resource "proxmox_vm_qemu" "cloudinit" {
  count = 1

  # --- Identity ---
  name        = "VLBITWARDEN"
  vmid        = 19299
  target_node = "orion"
  description = "This VM is created and is managed by Terraform. Any manual changes to this VM may be overwritten by Terraform during the next apply."
  clone       = "debian-template-restore"             
  tags        = "always_on;do_not_delete;prod"
  vm_state    = "running" # deprecated, we can remove later
  onboot      = true  # deprecated, we can remove later

  # --- Size ---
  cores   = 1
  sockets = 1
  memory  = 512 # MB
  scsihw  = "virtio-scsi-pci"

  # --- Cloud-init (network + SSH) ---
  os_type   = "cloud-init"
  ipconfig0 = "ip=192.168.100.99/24,gw=192.168.100.1"
  ssh_user  = "root"
  sshkeys   = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJi9QOy/QVWlFd0+aJ1b4rhrze1C/HPYW0IDAvH5Ic9x raifcoonjah@protonmail.com"

  # --- Disks ---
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
    size    = "4G"
  }

  # --- Network card ---
  network {
    id       = 0
    model    = "virtio"
    macaddr  = "BC:24:11:26:F2:3A"
    bridge   = "vmbr0"
    firewall = true
  }

  vga {
    type   = "serial0"
    memory = 16
  }

  startup_shutdown {
    order            = -1
    shutdown_timeout = -1
    startup_delay    = -1
  }
}
