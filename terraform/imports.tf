# Existing guests were created by hand before this repo existed and are adopted into state here.
import {
  for_each = local.containers
  to       = proxmox_virtual_environment_container.lxc[each.key]
  id       = "${var.proxmox_node}/${each.value.vm_id}"
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared.public
  id = "${var.cloudflare_account_id}/0358b353-00db-4fb2-aaa8-8f01d950bb21"
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared_config.public
  id = "${var.cloudflare_account_id}/0358b353-00db-4fb2-aaa8-8f01d950bb21"
}

import {
  to = cloudflare_dns_record.tunnel["cv"]
  id = "${local.legacy_zone_id}/c88aade9123dca169c779ed48a409756"
}

import {
  to = cloudflare_dns_record.tunnel["status"]
  id = "${local.legacy_zone_id}/821fd5b07dc962619e757a1f0b394eeb"
}

import {
  to = cloudflare_dns_record.tunnel["shell"]
  id = "${local.legacy_zone_id}/51d27437ec9b0020438747f7c938919e"
}

# Proxied CNAMEs of the CV tunnel under kalik8s.com. Record IDs are not secret.
import {
  for_each = {
    cv       = "2aea806060dd2c030d292e61ab2e2fe7"
    www      = "485298880dd53b501e8f28669a9aeea7"
    status   = "b179de691dcb4bd6692363a5dfb1e0a9"
    shell    = "3ef16b7e668e77b25c04de2050d78ecc"
    research = "53f5f78eb0a391b503699a3515aef6c6"
    nodesize = "eb81dbd5a991f9da768085ad02262b12"
    img      = "f26401b99136254edf0d411e1b098f96"
    pdf      = "e6cb9773757b55127327125bdd124549"
    pay      = "85fb7a7361230daf0a871361f1cb5d70"
    px       = "facde3792f13744d76d2f0e710c8b70f"
    cve      = "e7efef2fc9dfe418a756b56988b6b54e"
    punkt    = "a3ce09a5714ed88f49eef563c5582a81"
  }
  to = cloudflare_dns_record.public[each.key]
  id = "${local.public_zone_id}/${each.value}"
}

# Tunnels of the other projects (cloudflare-tunnels.tf), created by hand before they were described here.
import {
  for_each = {
    consulting = "bca3d0ef-fb60-4798-9e8a-8e55ff7c9648"
    vibeo      = "7d98e969-8892-4cdd-baf9-14b00515e845"
  }
  to = cloudflare_zero_trust_tunnel_cloudflared.app[each.key]
  id = "${var.cloudflare_account_id}/${each.value}"
}

import {
  for_each = {
    consulting = "bca3d0ef-fb60-4798-9e8a-8e55ff7c9648"
    vibeo      = "7d98e969-8892-4cdd-baf9-14b00515e845"
  }
  to = cloudflare_zero_trust_tunnel_cloudflared_config.app[each.key]
  id = "${var.cloudflare_account_id}/${each.value}"
}

import {
  for_each = {
    "consulting.kalik8s.com" = "70e79d3542071a5ee78e996fd30e5227/78dba1733125ee2b6e076e51307e8ceb"
    "vibeo-api.kalik8s.com"  = "70e79d3542071a5ee78e996fd30e5227/d69ec2e5f76f253195ea11185a774495"
    "tapeclip.kalik8s.com"   = "70e79d3542071a5ee78e996fd30e5227/1cfcb6cb21b1a853093157fb721230dc"
    "tapeclip.app"           = "9097994529fb0660aa63005e8283e737/dc2dad0876887aef495e802fa4e83a0c"
    "www.tapeclip.app"       = "9097994529fb0660aa63005e8283e737/597b59e561e022007c414f8050cd5c91"
  }
  to = cloudflare_dns_record.app[each.key]
  id = each.value
}

import {
  to = proxmox_virtual_environment_vm.farm
  id = "${var.proxmox_node}/${local.farm.vm_id}"
}

import {
  to = proxmox_virtual_environment_vm.content
  id = "${var.proxmox_node}/${local.content.vm_id}"
}

import {
  to = proxmox_virtual_environment_vm.stream
  id = "${var.proxmox_node}/${local.stream.vm_id}"
}

import {
  to = proxmox_virtual_environment_vm.punkt
  id = "${var.proxmox_node}/${local.punkt.vm_id}"
}
