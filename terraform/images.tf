# Cloud images shared by the VMs created from Terraform (agent, Kubernetes lab).
# The Terraform token may not download by URL (needs Sys.Modify on /), so images are fetched on the host by hand:
#   F=/var/lib/vz/import/ubuntu-24.04-server-cloudimg-amd64-20260926.qcow2
#   wget -O $F https://cloud-images.ubuntu.com/releases/noble/release-20260926/ubuntu-24.04-server-cloudimg-amd64.img
#   echo "6a81c37564db9b1ee84e141922625e1d7c5b389b99bb3c572e0243607d5bb4d2  $F" | sha256sum -c -
#   F=/var/lib/vz/import/debian-13-genericcloud-amd64-20261026-2643.qcow2
#   wget -O $F https://cloud.debian.org/images/cloud/trixie/20261026-2643/debian-13-genericcloud-amd64-20261026-2643.qcow2
#   SHA512 3ace18e33bdd036edb49d1f79342bd01d2ab980e35194edb0b410435cd543538d286a0bd13bbb0835f7862306e3d385ce2f6a70d8ecf0bd961111166adbc1b8e
locals {
  ubuntu_noble_image  = "local:import/ubuntu-24.04-server-cloudimg-amd64-20260926.qcow2"
  debian_trixie_image = "local:import/debian-13-genericcloud-amd64-20261026-2643.qcow2"
}
