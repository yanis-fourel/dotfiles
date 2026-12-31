#!/usr/bin/env bash
# Run as the desktop user; only the system installation steps need sudo.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if [[ $# -gt 1 || ( $# == 1 && $1 != --check ) ]]; then
    echo "Usage: $0 [--check]" >&2
    exit 2
fi

# Arch packages required by the power policy and its desktop integration.
packages=('tlp>=1.11' 'tlp-pd>=1.11' upower brightnessctl libnotify python quickshell hyprland)
if ! missing=$(pacman -T "${packages[@]}"); then
    printf 'Missing requirements (install before continuing):\n%s\n' "$missing" >&2
    exit 1
fi
echo "Laptop power dependencies: OK"

# Existing bar tools: informative only; not required for power management.
for tool in wpctl iw bluetoothctl bluetui impala pavucontrol kitty; do
    if ! command -v "$tool" >/dev/null; then
        echo "Optional desktop command not found: $tool"
    fi
done

dest=/etc/tlp.d/90-laptop.conf
if [[ ${1:-} == --check ]]; then
    cmp -s tlp/90-laptop.conf "$dest" && echo "$dest: current" || echo "$dest: install pending"
    for unit in tlp.service tlp-pd.service; do
        systemctl is-enabled --quiet "$unit" || echo "$unit: enable pending"
    done
    exit 0
fi

# Don't symlink into $HOME: TLP runs as root with ProtectHome=yes.
sudo install -D -m 0644 -o root -g root tlp/90-laptop.conf "$dest"
sudo systemctl enable --now tlp.service tlp-pd.service
sudo tlp start
