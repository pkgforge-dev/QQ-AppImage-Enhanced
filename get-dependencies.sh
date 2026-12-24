#!/bin/sh

set -eu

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

echo "Downloading QQ..."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
base=https://raw.githubusercontent.com/flathub/com.qq.QQ/master
curl -fsSL --retry 3 "$base/com.qq.QQ.yaml" -o "$tmp/qq.yaml"
url=$(ARCH=$(uname -m) yq -er '
	.modules[] | select(.name == "qq") | .sources[]
	| select(.filename == "qq.deb" and .only-arches[0] == strenv(ARCH))
	| .url' "$tmp/qq.yaml")
case "$url" in
	https://qqdl.gtimg.cn/qqfile/*.deb) ;;
	*) echo "Unexpected QQ download URL: $url" >&2; exit 1 ;;
esac

echo "Downloading $url"
curl -fsSL --retry 5 --retry-all-errors --connect-timeout 15 --max-time 600 \
	--speed-limit 1024 --speed-time 30 "$url" -o "$tmp/qq.deb"
bsdtar -xf "$tmp/qq.deb" -C "$tmp" data.tar.xz
bsdtar -xf "$tmp/data.tar.xz" -C ./AppDir/bin --strip-components 3 ./opt/QQ
version=$(jq -er '.version' ./AppDir/bin/resources/app/package.json)
for arch in amd64 arm64; do
	grep -Fq "linuxqq_${version}_$arch.deb" "$tmp/qq.yaml" || {
		echo "QQ $version is unavailable for $arch" >&2
		exit 1
	}
done
printf '%s\n' "$version" > ~/version

echo "Building linuxqq-wayland-fix..."
repo=https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix.git
tag=$(git ls-remote --refs --tags --sort=-v:refname "$repo" |
	awk -F/ '$3 ~ /^v[0-9]+\.[0-9]+\.[0-9]+$/ {print $3; exit}')
git clone --depth 1 --branch "${tag:?No stable release found}" "$repo"
make -C linuxqq-wayland-fix -j"$(nproc)"
make -C linuxqq-wayland-fix install PREFIX=/usr
