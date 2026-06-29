# Frontend / Web Nodes
resource "proxmox_lxc" "web_nodes" {
  count        = var.container_count
  target_node  = var.target_node
  hostname     = "prod-web-${count.index + 1}"
  ostemplate   = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
  password     = "your-default-password"
  unprivileged = true
  start        = true

  rootfs {
    storage = "local-lvm"
    size    = "4G"
  }

  network {
    name   = "eth0"
    bridge = "vmbr0"
    ip     = "192.168.1.${110 + count.index}/24"
    gw     = "192.168.1.1"
  }
}

# LocalStack Emulator Node
resource "proxmox_lxc" "mock_aws" {
  target_node  = var.target_node
  hostname     = "mock-aws"
  ostemplate   = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
  password     = var.pm_password
  unprivileged = true
  start        = true
  memory       = 2048

  ssh_public_keys = <<-EOF
  ssh-ed25519 AAAAC3NzaC1... your-email@example.com
  EOF

  # Required to run Docker (and LocalStack) inside an unprivileged LXC
  features {
    nesting = true
    keyctl  = true
  }

  rootfs {
    storage = "local-lvm"
    size    = "8G"
  }

  network {
    name   = "eth0"
    bridge = "vmbr0"
    ip     = "192.168.1.200/24"
    gw     = "192.168.1.1"
  }
}
