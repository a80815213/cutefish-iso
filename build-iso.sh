#!/usr/bin/env bash
# Builds a Arch-based ISO with Cutefish desktop installed via pacman.
# Uses the cutefish-arch repo for packages instead of binary extraction.
set -Eeuo pipefail

CUTEFISH_ARCH="${1:-../cutefish-arch}"
OUTPUT="${OUTPUT:-cutefish-arch.iso}"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

say() { printf '\n==> %s\n' "$*"; }

say "Preparing archiso workspace"
cp -a /usr/share/archiso/configs/relcore "$WORKDIR/"

# Add the cutefish-arch repo to pacman.conf
cat >> "$WORKDIR/airootfs/etc/pacman.conf" <<EOF

[cutefish-arch]
SigLevel = Never
Server = https://a80815213.github.io/cutefish-arch
EOF

# Copy packages list
cp packages.x86_64 "$WORKDIR/packages.x86_64"

# Hyper-V guests: the synthetic bus and storage drivers have to be in the
# initramfs, otherwise the root filesystem is invisible and the console never
# comes up. Harmless on bare metal.
install -d "$WORKDIR/airootfs/etc/mkinitcpio.conf.d"
cat > "$WORKDIR/airootfs/etc/mkinitcpio.conf.d/10-hyperv.conf" <<'EOF'
MODULES=(hv_vmbus hv_storvsc hv_blkvsc hv_netvsc hv_utils hyperv_drm)
EOF

say "Running mkarchiso"
mkarchiso -v "$WORKDIR" "$OUTPUT"

say "Done: $OUTPUT"
