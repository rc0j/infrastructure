terraform {
  required_providers {
    adguard = {
      source  = "gmichels/adguard"
      version = ">= 1.7.0"
    }
  }
}

provider "adguard" {
  host     = "192.168.100.97"
  username = "admin"
  password = var.adguard_admin_password
  scheme   = "http"
  timeout  = 5
  insecure = false
}

provider "adguard" {
  alias    = "secondary"
  host     = "192.168.100.111"
  username = "admin"
  password = var.adguard_admin_password
  scheme   = "http"
  timeout  = 5
  insecure = false
}