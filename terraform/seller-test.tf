# seller-test: dedicated test runner VM for the seller-platform project (Go, Node/Playwright, Docker/Timescale).
# Terraform only creates the VM; seller-platform/scripts/provision-testvm.sh installs the toolchain,
# seller-platform/scripts/testvm.sh (on the Mac) starts/syncs/tests/stops it. Never keep it running idle.
locals {
  seller_test = {
    vm_id      = 291
    ip         = "192.168.1.91"
    mac        = "BC:24:11:4B:38:91"
    cores      = 4
    memory_mb  = 6144
    balloon_mb = 3072
    disk_gb    = 80
    # Dedicated key, private part lives only on the Mac (~/prj/ssh-keys/seller-test/).
    ssh_pub = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJfAZOU+lfmwEKBSrdVrkTpXWuhyUfEWFRHmMTUgsFKY seller-test-vm"
    role    = "Test runner: seller-platform suites (Go, vitest, Playwright, Docker/Timescale)"
  }
}

resource "proxmox_virtual_environment_vm" "seller_test" {
  node_name   = var.proxmox_node
  vm_id       = local.seller_test.vm_id
  name        = "seller-test"
  description = "${local.seller_test.role}. Created by Claude 2026-11-19; definition in homelab/terraform/seller-test.tf\n"
  tags        = ["test", "seller-platform"]

  on_boot = false
  started = true

  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  # The guest agent is installed by the provision script, not in the image.
  agent {
    enabled = false
  }

  cpu {
    cores = local.seller_test.cores
    type  = "host"
  }

  memory {
    dedicated = local.seller_test.memory_mb
    floating  = local.seller_test.balloon_mb
  }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    import_from  = local.ubuntu_noble_image
    size         = local.seller_test.disk_gb
    iothread     = true
    discard      = "on"
  }

  network_device {
    bridge      = local.lan.bridge
    mac_address = local.seller_test.mac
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
        address = "${local.seller_test.ip}/${local.lan.prefix}"
        gateway = local.lan.gateway
      }
    }

    user_account {
      username = "kalikys"
      keys     = [local.seller_test.ssh_pub]
    }
  }

  lifecycle {
    ignore_changes = [started, agent, disk[0].import_from]
  }
}
