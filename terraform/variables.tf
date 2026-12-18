variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint."
  type        = string
  default     = "https://proxmox.home.kalik8s.ru/"
}

variable "proxmox_api_token" {
  description = "Proxmox API token in the form user@realm!tokenid=secret."
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Proxmox node name."
  type        = string
  default     = "pve"
}

variable "cloudflare_api_token" {
  description = "Cloudflare API token: Zone DNS Edit, Zone Read, Account Cloudflare Tunnel Edit."
  type        = string
  sensitive   = true
}

variable "cloudflare_account_id" {
  description = "Cloudflare account ID."
  type        = string
}

variable "cloudflare_zone" {
  description = "Public DNS zone."
  type        = string
  default     = "kalik8s.com"
}

# TODO(owner): set to the Zone ID of lumolab.club (Cloudflare dashboard -> lumolab.club -> Overview -> API, Zone ID)
# in secrets.auto.tfvars (see terraform.tfvars.example). The API token must cover that zone too (Zone Read + DNS Edit). Empty = no DNS record yet.
variable "lumolab_zone_id" {
  description = "Cloudflare zone ID of lumolab.club (One Word). Empty skips its DNS record."
  type        = string
  default     = ""
}

variable "lab_ssh_public_key" {
  description = "SSH public key for the admin user on VMs created from cloud images."
  type        = string
  default     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB35wNepEsb8AdYVR/g7VwgKj93mQlByi6E9ecBZSabl kalikys@Kalislavs-MacBook-Pro.local"
}
