#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --needed --noconfirm \
	alsa-lib             \
	at-spi2-core         \
	gjs                  \
	go-yq                \
	gtk3                 \
	libappindicator-gtk3 \
	libcups              \
	libnotify            \
	libpipewire          \
	libpulse             \
	libsamplerate        \
	libsecret            \
	libssh2              \
	libxss               \
	libxtst              \
	ncurses              \
	nettle3              \
	openjpeg2            \
	openslide            \
	pipewire-audio       \
	pipewire-jack        \
	ttf-dejavu           \
	wayland

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

# Tencent's website can serve different QQ builds to different runners.
flathub=https://raw.githubusercontent.com/flathub/com.qq.QQ/master
url=$(curl -fsSL --retry 3 "$flathub/com.qq.QQ.yaml" | yq -er '
	.modules[] | select(.name == "qq") | .sources[]
	| select(.filename == "qq.deb" and .only-arches[0] == strenv(ARCH))
	| .url | select(. == "https://qqdl.gtimg.cn/qqfile/*.deb")')

echo "Downloading $url"
deb=$(mktemp)
trap 'rm -f "$deb"' EXIT
curl -fsSL --retry 5 --retry-all-errors --connect-timeout 15 --max-time 600 \
	--speed-limit 1024 --speed-time 30 "$url" -o "$deb"
bsdtar -xOf "$deb" 'data.tar.*' |
	bsdtar -xf - -C ./AppDir/bin --strip-components 3 ./opt/QQ
jq -er '.version' ./AppDir/bin/resources/app/package.json > ~/version

echo "Building linuxqq-wayland-fix..."
repo=https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix.git
tag=$(git ls-remote --refs --tags --sort=-v:refname "$repo" |
	awk -F/ '$3 ~ /^v[0-9]+\.[0-9]+\.[0-9]+$/ {print $3; exit}')
git clone --depth 1 --branch "${tag:?No stable release found}" "$repo"
make -C linuxqq-wayland-fix -j"$(nproc)"
make -C linuxqq-wayland-fix install PREFIX=/usr
