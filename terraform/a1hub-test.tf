# a1hub-test: dedicated test runner VM. Runs the A1HUB test suites (pytest with throwaway PG16 clusters,
# vitest, Playwright) and later other projects' suites, so tests never run on the Mac.
# Terraform only creates the VM; scripts/a1hub-test-provision.sh installs the toolchain,
# scripts/a1hub-test-sync.sh (on the Mac) rsyncs a worktree to it.
# Sizing: the host has ~6.5 GB available with zram swap already in use (2026-10-31),
# so 4 GB with a 2 GB balloon floor instead of 8 GB.
locals {
  a1hub_test = {
    vm_id      = 290
    ip         = "192.168.1.90"
    mac        = "BC:24:11:4B:38:90"
    cores      = 4
    memory_mb  = 4096
    balloon_mb = 2048
    disk_gb    = 60
    role       = "Test runner: A1HUB suites (pytest/PG16, vitest, Playwright), later other projects"
  }
}

resource "proxmox_virtual_environment_vm" "a1hub_test" {
  node_name   = var.proxmox_node
  vm_id       = local.a1hub_test.vm_id
  name        = "a1hub-test"
  description = "${local.a1hub_test.role}. Created by Claude 2026-10-31; definition in homelab/terraform/a1hub-test.tf\n"
  tags        = ["test", "a1hub"]

  on_boot = false
  started = true

  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  # The guest agent is installed by the provision script, not in the image.
  agent {
    enabled = false
  }

  cpu {
    cores = local.a1hub_test.cores
    type  = "host"
  }

  memory {
    dedicated = local.a1hub_test.memory_mb
    floating  = local.a1hub_test.balloon_mb
  }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    import_from  = local.ubuntu_noble_image
    size         = local.a1hub_test.disk_gb
    iothread     = true
    discard      = "on"
  }

  network_device {
    bridge      = local.lan.bridge
    mac_address = local.a1hub_test.mac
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
        address = "${local.a1hub_test.ip}/${local.lan.prefix}"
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
