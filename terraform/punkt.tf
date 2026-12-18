# «Пункт» — юридический сервис по подписке (тестовый стенд; бой — сервер в РФ).
# Ставится Ansible-плейбуком из ~/prj/homeserver/legal-kb/deploy/ansible на Mac. Доступ снаружи — Cloudflare Tunnel «punkt».
locals {
  punkt = {
    vm_id     = 280
    ip        = "192.168.1.80"
    mac       = "BC:24:11:4B:38:80"
    cores     = 4
    memory_mb = 6144
    disk_gb   = 60
    role      = "Punkt legal SaaS: Django + Celery + Postgres + observability (test stand)"
  }
}

resource "proxmox_virtual_environment_vm" "punkt" {
  node_name   = var.proxmox_node
  vm_id       = local.punkt.vm_id
  name        = "punkt"
  description = "Punkt legal SaaS test stand (Django+Celery+Postgres+observability). Created by Claude 2026-10-24; terraform role lacks Sys.Modify, so made with qm; definition in homelab/terraform/punkt.tf"
  tags        = ["punkt"]

  on_boot = true
  startup {
    order = 10
  }

  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = true
  }

  cpu {
    cores = local.punkt.cores
    type  = "host"
  }

  memory {
    dedicated = local.punkt.memory_mb
    floating  = 3072
  }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    import_from  = local.ubuntu_noble_image
    size         = local.punkt.disk_gb
    iothread     = true
    discard      = "on"
  }

  network_device {
    bridge      = local.lan.bridge
    mac_address = local.punkt.mac
    firewall    = true
  }

  serial_device {
    device = "socket"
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
        address = "${local.punkt.ip}/${local.lan.prefix}"
        gateway = local.lan.gateway
      }
    }

    user_account {
      username = "kalikys"
      keys     = [var.lab_ssh_public_key]
    }
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [disk[0].import_from]
  }
}
