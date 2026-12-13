# ==========================================================
# PROXMOX FIREWALL
# ==========================================================
#
# Design:
#   - Cluster firewall enabled
#   - VM firewalls use default-deny inbound policy
#   - Each VM gets its own Security Group
#   - Security Groups explicitly allow required services
#   - Outbound traffic is allowed by default
#
# ==========================================================


# ==========================================================
# 1. CLUSTER FIREWALL - BASELINE
# ==========================================================

resource "proxmox_virtual_environment_cluster_firewall" "datacenter_fw" {
  enabled       = true
  input_policy  = "ACCEPT"
  output_policy = "ACCEPT"
}

# ==========================================================
# 2. SECURITY GROUP - VAULTWARDEN
# ==========================================================

resource "proxmox_virtual_environment_cluster_firewall_security_group" "vaultwarden_sg" {
  name    = "vaultwarden-sg"
  comment = "Default-deny inbound profile for Vaultwarden"


  # --------------------------------------------------------
  # INBOUND
  # --------------------------------------------------------

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    comment = "Allow SSH"
    log     = "info"
    source  = "192.168.100.0/24"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "8000"
    comment = "Allow Vaultwarden"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "icmp"
    comment = "Allow ICMP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "161"
    comment = "Allow SNMP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "161"
    comment = "Allow SNMP"
    log     = "info"
  }

  # --------------------------------------------------------
  # OUTBOUND
  # --------------------------------------------------------

  rule {
    type    = "out"
    action  = "ACCEPT"
    comment = "Allow outbound traffic"
    log     = "info"
  }
}

# ==========================================================
# 3. APPLY VAULTWARDEN FIREWALL
# ==========================================================

resource "proxmox_virtual_environment_firewall_options" "vaultwarden_policy" {
  node_name    = "orion"
  vm_id        = 19299
  enabled      = true
  input_policy = "DROP"
}

resource "proxmox_virtual_environment_firewall_rules" "vaultwarden_vm_rules" {
  node_name = "orion"
  vm_id     = 19299

  rule {
    type           = "in"
    security_group = proxmox_virtual_environment_cluster_firewall_security_group.vaultwarden_sg.name
    comment        = "Attach Vaultwarden Security Group"
  }
}

# ==========================================================
# 4. SECURITY GROUP - VLNODE01 / NGINX PROXY MANAGER
# ==========================================================

resource "proxmox_virtual_environment_cluster_firewall_security_group" "vlnode01_sg" {
  name    = "vlnode01-sg"
  comment = "Default-deny inbound profile for Nginx Proxy Manager"


  # --------------------------------------------------------
  # INBOUND
  # --------------------------------------------------------

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    comment = "Allow SSH"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "icmp"
    comment = "Allow ICMP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "80"
    comment = "Allow HTTP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "443"
    comment = "Allow HTTPS"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "81"
    comment = "Allow Nginx Proxy Manager admin"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "8080"
    comment = "Allow PHPIPAM"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "161"
    comment = "Allow SNMP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "9100"
    comment = "Allow Prometheus Node Exporter"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "8082"
    comment = "Allow Prometheus Alertmanager"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "5984"
    comment = "Allow Obsidian Sync"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22000"
    comment = "Allow Syncthing"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "22000"
    comment = "Allow Syncthing"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "8384"
    comment = "Allow Syncthing web UI"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "21027"
    comment = "Allow Syncthing discovery"
    log     = "info"
  }
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "22067"
    comment = "Allow Syncthing Relay Protocol Data Fallback"
    log     = "info"
  }
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "21027"
    comment = "Allow Syncthing discovery"
    log     = "info"
  }
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "21027"
    comment = "Allow Syncthing discovery"
    log     = "info"
  }
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22067"
    comment = "Allow Syncthing Relay Protocol Data Fallback"
    log     = "info"
  }
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "22067"
    comment = "Allow Syncthing Relay Protocol Data Fallback"
    log     = "info"
  }
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22068"
    comment = "Allow Syncthing Relay Protocol Control Fallback"
    log     = "info"
  }




  # --------------------------------------------------------
  # OUTBOUND
  # --------------------------------------------------------

  rule {
    type    = "out"
    action  = "ACCEPT"
    comment = "Allow outbound traffic"
    log     = "info"
  }

}



# ==========================================================
# 5. APPLY VLNODE01 FIREWALL
# ==========================================================

resource "proxmox_virtual_environment_firewall_options" "vlnode01_policy" {
  node_name    = "orion"
  vm_id        = 19298
  enabled      = true
  input_policy = "DROP"
}

resource "proxmox_virtual_environment_firewall_rules" "vlnode01_vm_rules" {
  node_name = "orion"
  vm_id     = 19298

  rule {
    type           = "in"
    security_group = proxmox_virtual_environment_cluster_firewall_security_group.vlnode01_sg.name
    comment        = "Attach VLNODE01 Security Group"
  }
}

# ==========================================================
# 6. IMMICH SECURITY GROUP
# ==========================================================
resource "proxmox_virtual_environment_cluster_firewall_security_group" "immich_sg" {
  name    = "immich-sg"
  comment = "Default-deny inbound profile for Immich"

  # --------------------------------------------------------
  # INBOUND
  # --------------------------------------------------------

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    comment = "Allow SSH"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "2283"
    comment = "Allow Immich"
    log     = "info"
  }
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "icmp"
    comment = "Allow ICMP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "161"
    comment = "Allow SNMP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "161"
    comment = "Allow SNMP"
    log     = "info"
  }

  # --------------------------------------------------------
  # OUTBOUND
  # --------------------------------------------------------

  rule {
    type    = "out"
    action  = "ACCEPT"
    comment = "Allow outbound traffic"
    log     = "info"
  }

}

# ==========================================================
# 7. APPLY IMMICH FIREWALL
# ==========================================================

resource "proxmox_virtual_environment_firewall_options" "immich_policy" {
  node_name    = "orion"
  vm_id        = 192104
  enabled      = true
  input_policy = "DROP"
}

resource "proxmox_virtual_environment_firewall_rules" "immich_vm_rules" {
  node_name = "orion"
  vm_id     = 192104

  rule {
    type           = "in"
    security_group = proxmox_virtual_environment_cluster_firewall_security_group.immich_sg.name
    comment        = "Attach Immich Security Group"
  }
}

# ==========================================================
# 8. SECURITY GROUP - ADGUARD HOME (Primary NODE - CRITICAL)
# ==========================================================
resource "proxmox_virtual_environment_cluster_firewall_security_group" "adguard_sg" {
  name    = "adguard-sg"
  comment = "Default-deny inbound profile for AdGuard Home"

  # --------------------------------------------------------
  # INBOUND
  # --------------------------------------------------------

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    comment = "Allow SSH"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "3000"
    comment = "Allow AdGuard Home web UI"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "53"
    comment = "Allow DNS TCP queries to AdGuard Home"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "53"
    comment = "Allow DNS UDP queries to AdGuard Home"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "161"
    comment = "Allow SNMP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "icmp"
    comment = "Allow ICMP"
    log     = "info"
  }

  # --------------------------------------------------------
  # OUTBOUND
  # --------------------------------------------------------
  rule {
    type    = "out"
    action  = "ACCEPT"
    comment = "Allow outbound traffic"
    log     = "info"
  }
}

# ==========================================================
# 7. APPLY ADGUARD FIREWALL
# ==========================================================

resource "proxmox_virtual_environment_firewall_options" "adguard_policy" {
  node_name    = "orion"
  vm_id        = 192105
  enabled      = true
  input_policy = "DROP"
}

resource "proxmox_virtual_environment_firewall_rules" "adguard_vm_rules" {
  node_name = "orion"
  vm_id     = 192105

  rule {
    type           = "in"
    security_group = proxmox_virtual_environment_cluster_firewall_security_group.adguard_sg.name
    comment        = "Attach AdGuard Security Group"
  }
}


# ==========================================================
# 8. SECURITY GROUP - VLDRIVE
# ==========================================================

resource "proxmox_virtual_environment_cluster_firewall_security_group" "opencloud_sg" {
  name    = "opencloud_sg"
  comment = "Default-deny inbound profile for OpenCloud_SG"

  # --------------------------------------------------------
  # INBOUND
  # --------------------------------------------------------

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    comment = "Allow SSH"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "9200"
    comment = "Allow opencloudeu web client"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "161"
    comment = "Allow SNMP"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "icmp"
    comment = "Allow ICMP"
    log     = "info"
  }

  # --------------------------------------------------------
  # OUTBOUND
  # --------------------------------------------------------
  rule {
    type    = "out"
    action  = "ACCEPT"
    comment = "Allow outbound traffic"
    log     = "info"
  }
}

# ==========================================================
# 7. APPLY OPENCLOUD FIREWALL
# ==========================================================

resource "proxmox_virtual_environment_firewall_options" "opencloud_policy" {
  node_name    = "orion"
  vm_id        = 192101
  enabled      = true
  input_policy = "DROP"
}

resource "proxmox_virtual_environment_firewall_rules" "opencloud_vm_rules" {
  node_name = "orion"
  vm_id     = 192101

  rule {
    type           = "in"
    security_group = proxmox_virtual_environment_cluster_firewall_security_group.opencloud_sg.name
    comment        = "Attach OPENCLOUD Security group"
  }
}


# ==========================================================
# 8. SECURITY GROUP - tailscale-node
# ==========================================================

resource "proxmox_virtual_environment_cluster_firewall_security_group" "tailscale_sg" {
  name    = "tailscale-sg"
  comment = "Default-deny inbound profile for Tailscale Node"

  # --------------------------------------------------------
  # INBOUND
  # --------------------------------------------------------

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    source  = "192.168.100.0/24" # LAN only
    comment = "Allow SSH"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "udp"
    dport   = "41641"
    comment = "Allow Tailscale UDP traffic"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "icmp"
    comment = "Allow ICMP"
    log     = "info"
  }
}

# =========================================================
# 7. APPLY TAILSCALE FIREWALL
# ==========================================================

resource "proxmox_virtual_environment_firewall_options" "tailscale_policy" {
  node_name    = "orion"
  vm_id        = 9999
  enabled      = true
  input_policy = "DROP"
}

resource "proxmox_virtual_environment_firewall_rules" "tailscale_vm_rules" {
  node_name = "orion"
  vm_id     = 9999

  rule {
    type           = "in"
    security_group = proxmox_virtual_environment_cluster_firewall_security_group.tailscale_sg.name
    comment        = "Attach Tailscale Security group"
  }
}