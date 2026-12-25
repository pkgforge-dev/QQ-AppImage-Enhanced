#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --needed --noconfirm \
	alsa-lib             \
	at-spi2-core         \
	gjs                  \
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

case "$ARCH" in
	x86_64) deb_arch=amd64 ;;
	aarch64) deb_arch=arm64 ;;
	*) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

# Tencent's QQ changelog lists direct downloads, newest first.
id=DVXNoRlpKaWhEY015
url=$(curl -fsSL --retry 3 --max-time 30 -e "https://docs.qq.com/doc/$id" \
	"https://docs.qq.com/dop-api/opendoc?id=$id&normal=1&outformat=1" |
	jq -er --arg arch "$deb_arch" '
		first(.. | strings | scan(
			"https://qqdl[.]gtimg[.]cn/qqfile/QQNT/[0-9.]+/beta/" +
			"[0-9a-f]+/linuxqq_[0-9.]+-[0-9]+_\($arch)[.]deb"
		)) // error("No QQ download for \($arch)")
	')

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
