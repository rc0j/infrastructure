terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.2-rc10"
    }
  }
}

provider "proxmox" {
  pm_api_url      = "https://192.168.100.122:8006/api2/json" # orion-node02
  pm_user         = "root@pam"
  pm_password     = var.proxmox_admin_password
  pm_tls_insecure = true
}
