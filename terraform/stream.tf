# 24/7 YouTube stream «Schiphol Tower Lofi»: Xvfb + Chrome (страница-оболочка с горячей подменой) + PulseAudio + ffmpeg → RTMP.
# Код стрима: ~/prj/homeserver/youtube-farm/tower-lofi на Mac → rsync в /opt/tower-lofi. Видеокарты нет — рендер и x264 на CPU (1080p30).
locals {
  stream = {
    vm_id     = 270
    ip        = "192.168.1.70"
    mac       = "BC:24:11:4B:38:70"
    cores     = 4
    memory_mb = 3072
    disk_gb   = 30
    role      = "24/7 YouTube stream: tower-lofi (Chrome + ffmpeg)"
  }
}

resource "proxmox_virtual_environment_vm" "stream" {
  node_name   = var.proxmox_node
  vm_id       = local.stream.vm_id
  name        = "stream"
  description = "${local.stream.role}\n"
  tags        = ["stream"]

  # Stopped 2026-10-25 by the owner to free RAM for the Northgate platform; start with `qm start`.
  on_boot = false
  started = false
  startup {
    order = 10
  }

  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = true
  }

  cpu {
    cores = local.stream.cores
    type  = "host"
  }

  memory {
    dedicated = local.stream.memory_mb
  }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    import_from  = local.ubuntu_noble_image
    size         = local.stream.disk_gb
    iothread     = true
    discard      = "on"
  }

  network_device {
    bridge      = local.lan.bridge
    mac_address = local.stream.mac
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
        address = "${local.stream.ip}/${local.lan.prefix}"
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
