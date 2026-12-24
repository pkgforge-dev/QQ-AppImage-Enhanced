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

download_qq() {
	curl -fsSL --retry 3 --retry-all-errors --speed-limit 1024 --speed-time 30 \
		"$1" -o "$tmp/qq.deb"
}

if ! download_qq "$url"; then
	# Some runners get a 404 from the signed URL. Only use the identical build.
	jq -e '.url | endswith("/1f13231a/QQ_3.2.36_261216_amd64_01.deb")' \
		"$tmp/request.json" >/dev/null
	base=https://qqdl.gtimg.cn/qqfile/QQNT/9.9.38/beta/1f13231a
	download_qq "$base/linuxqq_3.2.36-55723_amd64.deb"
	sha=43ff54299eebf3069ccfc4d9f07c40092d842109b3a991f4d967c7613486ab93
	sha=${sha}c76f66b0371fdbee7ec3054cac53a12ae1b64eb9a053d97fe578f91a171b7ddb
	echo "$sha  $tmp/qq.deb" | sha512sum -c -
fi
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
