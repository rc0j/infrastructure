# The password is NOT stored here. Before running terraform, do:
#   export TF_VAR_proxmox_admin_password='...'
variable "proxmox_admin_password" {
  type      = string
  sensitive = true
}
