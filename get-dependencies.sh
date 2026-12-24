#!/bin/sh

set -eu

case "$(uname -m)" in
	x86_64) download_key=x64DownloadUrl ;;
	aarch64) download_key=armDownloadUrl ;;
	*) echo "Unsupported QQ architecture: $(uname -m)" >&2; exit 1 ;;
esac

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

download_qq() {
	echo "Fetching QQ download configuration..."
	curl -fsSL --connect-timeout 15 --max-time 30 \
		"$config" -o "$tmp/config.json" || return 1
	jq -ec --arg key "$download_key" '.Linux[$key].deb | strings | {url: .}' \
		"$tmp/config.json" > "$tmp/request.json" || return 1

	echo "Requesting a fresh QQ download signature..."
	curl -fsSL --connect-timeout 15 --max-time 30 "$sign" \
		-H 'Content-Type: application/json' \
		-H 'x-oidb: {"uint32_command":"0x9b8e","uint32_service_type":1}' \
		--data-binary "@$tmp/request.json" -o "$tmp/sign.json" || return 1
	url=$(jq -er 'select(.retcode == 0) | .data.url | strings |
		select(startswith("https://qqdl.gtimg.cn/qqfile/"))' \
		"$tmp/sign.json") || return 1

	echo "Downloading the QQ Debian package..."
	curl -fsSL --connect-timeout 15 --max-time 600 \
		--speed-limit 1024 --speed-time 30 \
		"$url" -o "$tmp/qq.deb" || return 1
	bsdtar -xf "$tmp/qq.deb" -C "$tmp" data.tar.xz
}

attempt=1
delay=5
until download_qq; do
	if [ "$attempt" -ge 6 ]; then
		echo "QQ download failed after $attempt attempts." >&2
		exit 1
	fi
	echo "QQ download attempt $attempt failed. Retrying in ${delay}s..." >&2
	sleep "$delay"
	delay=$((delay * 2))
	attempt=$((attempt + 1))
done

bsdtar -xf "$tmp/data.tar.xz" -C ./AppDir/bin --strip-components 3 ./opt/QQ
jq -er '.version' ./AppDir/bin/resources/app/package.json > ~/version

echo "Building linuxqq-wayland-fix..."
repo=https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix.git
tag=$(git ls-remote --refs --tags --sort=-v:refname "$repo" |
	awk -F/ '$3 ~ /^v[0-9]+\.[0-9]+\.[0-9]+$/ {print $3; exit}')
git clone --depth 1 --branch "${tag:?No stable release found}" "$repo"
make -C linuxqq-wayland-fix -j"$(nproc)"
make -C linuxqq-wayland-fix install PREFIX=/usr
