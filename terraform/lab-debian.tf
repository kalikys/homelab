# Kubernetes lab on Debian 13 (kubeadm), all three nodes on Proxmox:
#   k8s-cp  192.168.1.25  VM 215, control plane
#   k8s-w1  192.168.1.26  VM 213, worker
#   k8s-w2  192.168.1.27  VM 214, worker
# Terraform only creates the VMs; host/lab/provision-debian.sh installs containerd and kubeadm,
# and the cluster is bootstrapped by hand with kubeadm.
locals {
  lab_debian_nodes = {
    k8s-cp = { vm_id = 215, ip = "192.168.1.25", mac = "BC:24:11:4B:38:25", memory_mb = 4096, role = "control plane" }
    k8s-w1 = { vm_id = 213, ip = "192.168.1.26", mac = "BC:24:11:4B:38:26", memory_mb = 2560, role = "worker" }
    k8s-w2 = { vm_id = 214, ip = "192.168.1.27", mac = "BC:24:11:4B:38:27", memory_mb = 2560, role = "worker" }
  }
}

resource "proxmox_virtual_environment_vm" "lab_debian" {
  for_each = local.lab_debian_nodes

  node_name   = var.proxmox_node
  vm_id       = each.value.vm_id
  name        = each.key
  description = "Kubernetes lab (Debian 13): ${each.value.role}.\n"
  tags        = ["k8s-lab", "debian"]

  on_boot = false
  started = true

  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  # The guest agent is installed by provision-debian.sh, not in the image.
  agent {
    enabled = false
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = each.value.memory_mb
  }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    import_from  = local.debian_trixie_image
    size         = 20
    iothread     = true
    discard      = "on"
  }

  network_device {
    bridge      = local.lan.bridge
    mac_address = each.value.mac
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
        address = "${each.value.ip}/${local.lan.prefix}"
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
