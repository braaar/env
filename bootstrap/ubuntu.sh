#!/usr/bin/env bash
# One-time, root-level bootstrap for an Ubuntu dev VPS.
# Everything user-level lives in the Home Manager flake; this only does what
# needs root: apt packages, the dev user, Docker and the Nix daemon.
#
# Usage (as root):  DEV_USER=brage bash bootstrap/ubuntu.sh
# Safe to re-run.
set -euo pipefail

DEV_USER="${DEV_USER:-brage}"

[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }

echo "==> apt packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq \
  zsh git curl xz-utils ca-certificates build-essential \
  docker.io docker-buildx docker-compose-v2

echo "==> user $DEV_USER"
if ! id "$DEV_USER" &>/dev/null; then
  useradd --create-home --shell /usr/bin/zsh --groups sudo,docker "$DEV_USER"
else
  usermod --shell /usr/bin/zsh --append --groups sudo,docker "$DEV_USER"
fi
# Key-only login (SSH password auth is already off); passwordless sudo.
echo "$DEV_USER ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/90-$DEV_USER"
chmod 440 "/etc/sudoers.d/90-$DEV_USER"
install -d -m 700 -o "$DEV_USER" -g "$DEV_USER" "/home/$DEV_USER/.ssh"
if [[ -f /root/.ssh/authorized_keys ]]; then
  install -m 600 -o "$DEV_USER" -g "$DEV_USER" /root/.ssh/authorized_keys "/home/$DEV_USER/.ssh/authorized_keys"
fi

echo "==> docker"
systemctl enable --now docker

echo "==> nix (multi-user daemon)"
if [[ ! -d /nix/store ]]; then
  curl -fsSL https://nixos.org/nix/install -o /tmp/nix-install.sh
  sh /tmp/nix-install.sh --daemon --yes
  rm -f /tmp/nix-install.sh
fi

# Flakes + devenv's binary cache. trusted-users lets devenv/cachix add caches.
cat > /etc/nix/nix.conf <<EOF
build-users-group = nixbld
experimental-features = nix-command flakes
trusted-users = root $DEV_USER
auto-optimise-store = true
extra-substituters = https://devenv.cachix.org https://nix-community.cachix.org
extra-trusted-public-keys = devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw= nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=
EOF
systemctl restart nix-daemon

# Weekly GC of old generations so the disk doesn't fill up.
cat > /etc/systemd/system/nix-gc.service <<'EOF'
[Unit]
Description=Nix garbage collection
[Service]
Type=oneshot
ExecStart=/nix/var/nix/profiles/default/bin/nix-collect-garbage --delete-older-than 30d
EOF
cat > /etc/systemd/system/nix-gc.timer <<'EOF'
[Unit]
Description=Weekly Nix garbage collection
[Timer]
OnCalendar=weekly
Persistent=true
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload
systemctl enable --now nix-gc.timer

echo "==> done. Next, as $DEV_USER:"
echo "    nix run home-manager/master -- switch --flake ~/env#$DEV_USER@\$(hostname -s)"
