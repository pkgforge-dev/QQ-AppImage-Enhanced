#!/bin/sh

set -eu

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

echo "Downloading QQ..."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
config=https://qq-web.cdn-go.cn/im.qq.com_new/latest/rainbow/pcConfig.json
sign=https://im.qq.com/http2rpc/gotrpc/noauth/trpc.qqntv2.urlsign.UrlSign/GetSign
curl -fsSL --retry 3 "$config" -o "$tmp/config.json"
jq -ec '.Linux.x64DownloadUrl.deb | strings | {url: .}' \
	"$tmp/config.json" > "$tmp/request.json"
# Tencent's website signs the download URL before fetching the package.
curl -fsSL --retry 3 "$sign" \
	-H 'Content-Type: application/json' \
	-H 'x-oidb: {"uint32_command":"0x9b8e","uint32_service_type":1}' \
	--data-binary "@$tmp/request.json" -o "$tmp/sign.json"
url=$(jq -er 'select(.retcode == 0) | .data.url | strings |
	select(startswith("https://qqdl.gtimg.cn/qqfile/"))' "$tmp/sign.json")
curl -fsSL --retry 3 --retry-all-errors --speed-limit 1024 --speed-time 30 \
	"$url" -o "$tmp/qq.deb"
bsdtar -xf "$tmp/qq.deb" -C "$tmp" data.tar.xz
bsdtar -xf "$tmp/data.tar.xz" -C ./AppDir/bin --strip-components 3 ./opt/QQ
jq -er '.version' ./AppDir/bin/resources/app/package.json > ~/version

echo "Building linuxqq-wayland-fix..."
repo=https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix.git
tag=$(git ls-remote --refs --tags --sort=-v:refname "$repo" |
	awk -F/ '$3 ~ /^v[0-9]+\.[0-9]+\.[0-9]+$/ {print $3; exit}')
git clone --depth 1 --branch "${tag:?No stable release found}" "$repo"
make -C linuxqq-wayland-fix -j"$(nproc)"
make -C linuxqq-wayland-fix install PREFIX=/usr
