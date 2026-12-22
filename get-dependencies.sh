#!/bin/sh

set -eu

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --needed --noconfirm \
	libappindicator-gtk3 \
	libcups              \
	libpipewire          \
	libpulse             \
	libssh2              \
	libxss               \
	libxtst              \
	pipewire-audio       \
	pipewire-jack        \
	ttf-dejavu           \
	wayland

make-aur-package linuxqq
make-aur-package linuxqq-wayland-fix

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano
