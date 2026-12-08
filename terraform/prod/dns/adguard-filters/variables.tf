# The password is NOT stored here. Before running terraform, do:
#   export TF_VAR_adguard_admin_password='...'
variable "adguard_admin_password" {
  type      = string
  sensitive = true
}
