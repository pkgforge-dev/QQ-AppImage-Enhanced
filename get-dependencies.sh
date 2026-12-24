#!/bin/sh

set -eu

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --needed --noconfirm \
	libappindicator-gtk3 \
	libcups              \
	libpipewire          \
	libpulse             \
	libsamplerate        \
	libssh2              \
	libxss               \
	libxtst              \
	ncurses              \
	nettle3              \
	pipewire-audio       \
	pipewire-jack        \
	ttf-dejavu           \
	wayland

# Tencent's CDN sometimes closes the TLS connection mid-download.
sed -i '/https::/s/--retry 3/--retry 3 --retry-all-errors --speed-limit 1024 --speed-time 30/' /etc/makepkg.conf
make-aur-package linuxqq
make-aur-package linuxqq-wayland-fix

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano
