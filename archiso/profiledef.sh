#!/usr/bin/env bash

iso_name="lfshs"
iso_label="LFSHS_$(date +%Y%m)"
iso_publisher="LFSHS Project"
iso_application="Arch Resource-Oriented AI System"
iso_version="0.1.0"
install_dir="lfshs"
buildmodes=('iso')
bootmodes=('uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')

file_permissions=(
  ["/usr/local/bin/lfshs-resource-orchestrator"]="0:0:0755"
)
