# seller-prod: live instance of seller-platform behind the Cloudflare tunnel "seller".
# Terraform only creates the VM; seller-platform/deploy/prod/install.sh installs Docker, the secrets
# and the GitOps timer that deploys the `release` branch.
locals {
  seller_prod = {
    vm_id      = 292
    ip         = "192.168.1.92"
    mac        = "BC:24:11:4B:38:92"
    cores      = 4
    memory_mb  = 6144
    balloon_mb = 3072
    disk_gb    = 60
    # Dedicated key, private part lives only on the Mac (~/prj/ssh-keys/seller-prod/).
    ssh_pub = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIPxkV++gmJuC898jZUyjJJLxhPvPc9LmB8e08CAIb8x seller-prod-vm"
    role    = "seller-platform live instance (seller.kalik8s.com), GitOps from the release branch"
  }
}

resource "proxmox_virtual_environment_vm" "seller_prod" {
  node_name   = var.proxmox_node
  vm_id       = local.seller_prod.vm_id
  name        = "seller-prod"
  description = "${local.seller_prod.role}. Created by Claude 2026-12-23; definition in homelab/terraform/seller-prod.tf\n"
  tags        = ["seller-platform"]

  on_boot = true
  started = true

  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  # The guest agent is installed by the provision script, not in the image.
  agent {
    enabled = false
  }

  cpu {
    cores = local.seller_prod.cores
    type  = "host"
  }

  memory {
    dedicated = local.seller_prod.memory_mb
    floating  = local.seller_prod.balloon_mb
  }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    import_from  = local.ubuntu_noble_image
    size         = local.seller_prod.disk_gb
    iothread     = true
    discard      = "on"
  }

  network_device {
    bridge      = local.lan.bridge
    mac_address = local.seller_prod.mac
    firewall    = true
  }

  operating_system {
    type = "l26"
  }

  initialization {
    datastore_id = "local-zfs"

    dns {
      domain  = local.lan.domain
      servers = ["192.168.1.2"]
    }

    ip_config {
      ipv4 {
        address = "${local.seller_prod.ip}/${local.lan.prefix}"
        gateway = local.lan.gateway
      }
    }

    user_account {
      username = "kalikys"
      keys     = [local.seller_prod.ssh_pub]
    }
  }

  lifecycle {
    ignore_changes = [started, agent, disk[0].import_from]
  }
}
