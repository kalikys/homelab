# Tunnels of the other projects. Each one is remotely managed: cloudflared next to the app
# only holds the tunnel token, routes live here. Services are names inside that app's
# docker network, not addresses on the LAN.
locals {
  tapeclip_zone_id = "9097994529fb0660aa63005e8283e737"

  app_tunnels = {
    # Consultancy site, cloudflared runs in the compose project on VM 240 "consulting".
    consulting = {
      name = "consulting"
      ingress = [
        { hostname = "consulting.${var.cloudflare_zone}", service = "http://app:3000", path = null },
      ]
    }

    # seller-platform, cloudflared runs in the compose project on VM 292 "seller-prod".
    seller = {
      name = "seller"
      ingress = [
        { hostname = "seller.${var.cloudflare_zone}", service = "http://caddy:80", path = null },
      ]
    }

    # Tapeclip (ex-Vibeo) API and landing, cloudflared runs next to the server on VM 260.
    # Only the paths the app serves publicly are routed; everything else gets the 404 rule.
    vibeo = {
      name = "vibeo"
      ingress = [
        { hostname = "vibeo-api.${var.cloudflare_zone}", service = "http://server:8787", path = "^/(v1/|updates/|health$)" },
        { hostname = "tapeclip.${var.cloudflare_zone}", service = "http://server:8787", path = "^/(play/|play$|v1/|health$|$)" },
        { hostname = "tapeclip.app", service = "http://server:8787", path = "^/(play/|play$|v1/|updates/|health$|$)" },
        { hostname = "www.tapeclip.app", service = "http://server:8787", path = "^/(play/|play$|v1/|updates/|health$|$)" }, # same allowlist as the apex; the server 301s www to the apex
      ]
    }
  }

  # DNS name -> tunnel key and zone. Every record is a proxied CNAME to the tunnel.
  app_tunnel_records = {
    "consulting.${var.cloudflare_zone}" = { tunnel = "consulting", zone_id = local.public_zone_id }
    "seller.${var.cloudflare_zone}"     = { tunnel = "seller", zone_id = local.public_zone_id }
    "vibeo-api.${var.cloudflare_zone}"  = { tunnel = "vibeo", zone_id = local.public_zone_id }
    "tapeclip.${var.cloudflare_zone}"   = { tunnel = "vibeo", zone_id = local.public_zone_id }
    "tapeclip.app"                      = { tunnel = "vibeo", zone_id = local.tapeclip_zone_id }
    "www.tapeclip.app"                  = { tunnel = "vibeo", zone_id = local.tapeclip_zone_id }
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "app" {
  for_each = local.app_tunnels

  account_id = var.cloudflare_account_id
  name       = each.value.name
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "app" {
  for_each = local.app_tunnels

  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.app[each.key].id

  config = {
    ingress = concat(
      [for rule in each.value.ingress : {
        hostname = rule.hostname
        service  = rule.service
        path     = rule.path
      }],
      [{ service = "http_status:404" }],
    )
  }
}

resource "cloudflare_dns_record" "app" {
  for_each = local.app_tunnel_records

  zone_id = each.value.zone_id
  name    = each.key
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.app[each.value.tunnel].id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}
