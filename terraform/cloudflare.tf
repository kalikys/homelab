locals {
  # Public pages live on kalik8s.com. kalik8s.ru keeps the home zone (home.kalik8s.ru)
  # and its old public names only redirect to the new ones.
  public_zone_id = "70e79d3542071a5ee78e996fd30e5227"
  legacy_zone_id = "bf49c54c8775914b78435b97d296958f"
  legacy_zone    = "kalik8s.ru"

  # Route key -> public hostname, service inside the docker network on LXC "public",
  # and the guest that ends up serving it (used by the CV architecture diagram).
  public_routes = {
    cv        = { hostname = var.cloudflare_zone, service = "http://site:80", guest = "public" }
    www       = { hostname = "www.${var.cloudflare_zone}", service = "http://site:80", guest = "public" } # nginx redirects to the apex
    status    = { hostname = "status.${var.cloudflare_zone}", service = "http://gatus:8080", guest = "public" }
    shell     = { hostname = "shell.${var.cloudflare_zone}", service = "http://10.66.0.10:7681", guest = "sandbox" } # sandbox VM on the isolated bridge, reached through LXC 104 eth1
    research  = { hostname = "research.${var.cloudflare_zone}", service = "http://research:80", guest = "public" }   # market research for the consultancy founders, noindex
    nodesize  = { hostname = "nodesize.${var.cloudflare_zone}", service = "http://nodesize:80", guest = "public" }   # K8s node size calculator
    img       = { hostname = "img.${var.cloudflare_zone}", service = "http://toolsites:80", guest = "public" }       # Pixfit, one nginx for the three tool sites
    pdf       = { hostname = "pdf.${var.cloudflare_zone}", service = "http://toolsites:80", guest = "public" }       # PDF Desk
    pay       = { hostname = "pay.${var.cloudflare_zone}", service = "http://toolsites:80", guest = "public" }       # PayMath
    px        = { hostname = "px.${var.cloudflare_zone}", service = "http://pixfit-bot:8090", guest = "public" }     # Telegram Mini App of @pixfit_bot
    cve       = { hostname = "cve.${var.cloudflare_zone}", service = "http://cve-bot:8091", guest = "public" }       # Telegram Mini App of the CVE alert bot
    punkt     = { hostname = "punkt-preview.${var.cloudflare_zone}", service = "http://punkt:80", guest = "public" } # static preview of the Punkt landing, noindex
    genplat   = { hostname = "genplat.${var.cloudflare_zone}", service = "http://genplat:80", guest = "public" }     # added live via API, imported into terraform 2026-11-11
    esim      = { hostname = "esim.${var.cloudflare_zone}", service = "http://esim-shop:8095", guest = "public" }    # eSIM delivery pages for GGSel orders (esim-resale), noindex
    darya     = { hostname = "daryaovechkina.com", service = "http://daryaovechkina:80", guest = "public" }          # Darya's portfolio, own zone; DNS outside terraform (added live 2026-11-12)
    darya_www = { hostname = "www.daryaovechkina.com", service = "http://daryaovechkina:80", guest = "public" }
    oneword   = { hostname = "lumolab.club", service = "http://oneword:8096", guest = "public" }                     # One Word, own zone lumolab.club; DNS record in cloudflare_dns_record.lumolab
    books     = { hostname = "books.${var.cloudflare_zone}", service = "http://192.168.1.10:13378", guest = "apps" } # Audiobookshelf on LXC 103 apps, media in ZFS rpool/media/audiobooks
  }

  # Routes whose hostname is not under kalik8s.com; they get their DNS record in their own zone.
  other_zone_routes = ["darya", "darya_www", "oneword"]

  # Old names under kalik8s.ru go to nginx on the site container, which answers with a 301.
  legacy_hosts = ["cv", "status", "shell"]

  # Ingress rules are an ordered list; keep this order stable to avoid no-op diffs.
  public_route_order = ["cv", "www", "status", "shell", "research", "nodesize", "img", "pdf", "pay", "px", "cve", "punkt", "genplat", "esim", "darya", "darya_www", "oneword", "books"]

  # Routes added later through the API landed after the legacy rules; the live order is
  # public routes up to and including this key, the legacy rules, then the rest.
  legacy_rules_after = index(local.public_route_order, "research") + 1
}

# Remotely managed tunnel: cloudflared on LXC "public" only needs the token,
# routes live here.
resource "cloudflare_zero_trust_tunnel_cloudflared" "public" {
  account_id = var.cloudflare_account_id
  name       = "CV"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "public" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.public.id

  config = {
    ingress = concat(
      [for key in slice(local.public_route_order, 0, local.legacy_rules_after) : {
        hostname = local.public_routes[key].hostname
        service  = local.public_routes[key].service
      }],
      [for sub in local.legacy_hosts : {
        hostname = "${sub}.${local.legacy_zone}"
        service  = "http://site:80"
      }],
      [for key in slice(local.public_route_order, local.legacy_rules_after, length(local.public_route_order)) : {
        hostname = local.public_routes[key].hostname
        service  = local.public_routes[key].service
      }],
      [{ service = "http_status:404" }],
    )
  }
}

resource "cloudflare_dns_record" "public" {
  for_each = { for k, v in local.public_routes : k => v if !contains(local.other_zone_routes, k) }

  zone_id = local.public_zone_id
  name    = each.value.hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.public.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

# Old public names under kalik8s.ru, kept so existing links keep working (nginx redirects them).
resource "cloudflare_dns_record" "tunnel" {
  for_each = toset(local.legacy_hosts)

  zone_id = local.legacy_zone_id
  name    = "${each.key}.${local.legacy_zone}"
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.public.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

# lumolab.club (One Word, service "oneword" on LXC "public"). Created only once var.lumolab_zone_id is set.
resource "cloudflare_dns_record" "lumolab" {
  count = var.lumolab_zone_id == "" ? 0 : 1

  zone_id = var.lumolab_zone_id
  name    = local.public_routes.oneword.hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.public.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}
