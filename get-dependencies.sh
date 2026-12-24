#!/bin/sh

set -eu

qq_sources() {
	base=https://raw.githubusercontent.com/flathub/com.qq.QQ/master
	curl -fsSL --retry 3 --connect-timeout 15 --max-time 60 \
		"$base/com.qq.QQ.yaml" | yq -o=json '.' | jq -ce '
		[.modules[] | objects | select(.name == "qq") | .sources[]
			| select(.type == "extra-data" and .filename == "qq.deb")]
		| def package($arch; $deb):
			map(select(."only-arches" == [$arch]))
			| if length != 1 then error("Expected one QQ package for " + $arch) end
			| .[0]
			| if (.sha256 | test("^[0-9a-f]{64}$") | not) then
				error("Invalid QQ checksum for " + $arch)
			  end
			| (.url | capture("^https://qqdl[.]gtimg[.]cn/qqfile/QQNT/"
				+ "[0-9.]+/beta/[a-f0-9]+/linuxqq_"
				+ "(?<version>[0-9]+[.][0-9]+[.][0-9]+-[0-9]+)_"
				+ $deb + "[.]deb$") // error("Invalid QQ URL for " + $arch)) as $v
			| {url, sha256, version: $v.version};
		{x86_64: package("x86_64"; "amd64"), aarch64: package("aarch64"; "arm64")}
		| if .x86_64.version != .aarch64.version then
			error("QQ versions differ: " + .x86_64.version + " vs " + .aarch64.version)
		  end'
}

if [ "${1:-}" = --sources ]; then
	qq_sources
	exit 0
fi

arch=$(uname -m)
case "$arch" in
	x86_64|aarch64) ;;
	*) echo "Unsupported QQ architecture: $arch" >&2; exit 1 ;;
esac

set --
if [ -z "${QQ_SOURCES:-}" ]; then
	set -- go-yq
fi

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
	wayland              \
	"$@"

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sources=${QQ_SOURCES:-$(qq_sources)}
pkg=$(printf '%s\n' "$sources" | jq -ce --arg arch "$arch" '.[$arch]')
url=$(printf '%s\n' "$pkg" | jq -er '.url')
sha=$(printf '%s\n' "$pkg" | jq -er '.sha256')
version=$(printf '%s\n' "$pkg" | jq -er '.version')

echo "Downloading $url"
curl -fsSL --retry 5 --retry-all-errors --connect-timeout 15 --max-time 600 \
	--speed-limit 1024 --speed-time 30 "$url" -o "$tmp/qq.deb"
printf '%s  %s\n' "$sha" "$tmp/qq.deb" | sha256sum -c -
bsdtar -xf "$tmp/qq.deb" -C "$tmp" data.tar.xz
bsdtar -xf "$tmp/data.tar.xz" -C ./AppDir/bin --strip-components 3 ./opt/QQ
actual=$(jq -er '.version' ./AppDir/bin/resources/app/package.json)
if [ "$actual" != "$version" ]; then
	echo "Expected QQ $version, got $actual" >&2
	exit 1
fi
printf '%s\n' "$version" > ~/version

echo "Building linuxqq-wayland-fix..."
repo=https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix.git
tag=$(git ls-remote --refs --tags --sort=-v:refname "$repo" |
	awk -F/ '$3 ~ /^v[0-9]+\.[0-9]+\.[0-9]+$/ {print $3; exit}')
git clone --depth 1 --branch "${tag:?No stable release found}" "$repo"
make -C linuxqq-wayland-fix -j"$(nproc)"
make -C linuxqq-wayland-fix install PREFIX=/usr
