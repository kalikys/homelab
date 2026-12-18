# sellbird: Vardhold outreach agent (github.com/ethanplusai/harvey, now Sellbird, AGPL, run unmodified).
# Phase 1 (2026-11-10): find companies and draft emails only, sending disabled; Claude login = owner's subscription.
# Terraform only creates the VM; scripts/sellbird-provision.sh installs Sellbird.
locals {
  sellbird = {
    vm_id      = 300
    ip         = "192.168.1.100"
    mac        = "BC:24:11:4B:38:A0"
    cores      = 2
    memory_mb  = 2048
    balloon_mb = 1024
    disk_gb    = 20
    role       = "Sellbird (ex-Harvey) outreach agent for Vardhold: lead search and email drafts, sending off until a mail domain exists"
  }
}

resource "proxmox_virtual_environment_vm" "sellbird" {
  node_name   = var.proxmox_node
  vm_id       = local.sellbird.vm_id
  name        = "sellbird"
  description = "${local.sellbird.role}. Created by Claude 2026-11-10; definition in homelab/terraform/sellbird.tf\n"
  tags        = ["vardhold", "sales"]

  on_boot = true
  started = true

  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  # The guest agent is installed by the provision script, not in the image.
  agent {
    enabled = false
  }

  cpu {
    cores = local.sellbird.cores
    type  = "host"
  }

  memory {
    dedicated = local.sellbird.memory_mb
    floating  = local.sellbird.balloon_mb
  }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    import_from  = local.ubuntu_noble_image
    size         = local.sellbird.disk_gb
    iothread     = true
    discard      = "on"
  }

  network_device {
    bridge      = local.lan.bridge
    mac_address = local.sellbird.mac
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
        address = "${local.sellbird.ip}/${local.lan.prefix}"
        gateway = local.lan.gateway
      }
    }

    user_account {
      username = "kalikys"
      keys     = [var.lab_ssh_public_key]
    }
  }

  lifecycle {
    ignore_changes = [started, agent, disk[0].import_from]
  }
}
