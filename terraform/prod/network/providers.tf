terraform {
  required_version = ">= 1.5.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.124.0"
    }
  }
}

module "globals" {
  source = "../_globals"
}

provider "proxmox" {
  endpoint = module.globals.proxmox_nodes["orion"].endpoint
  insecure = true
  username = var.proxmox_username
  password = var.proxmox_admin_password
}
