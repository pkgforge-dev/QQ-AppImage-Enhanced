#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q linuxqq | awk '{print $2; exit}')
VERSION=${VERSION#*:}
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/512x512/apps/qq.png
export DESKTOP=/usr/share/applications/qq.desktop
export MAIN_BIN=qq
export STRACE_BINARY=qq
export STRACE_FLAGS=--no-sandbox
export DEPLOY_PULSE=1

# Keep Electron's resources next to the launcher.
mkdir -p ./AppDir/bin
cp -a /opt/QQ/. ./AppDir/bin/

# Deploy dependencies
quick-sharun ./AppDir/bin/* \
	/usr/lib/libappindicator3.so* \
	/usr/lib/libcups.so.2 \
	/usr/lib/libhogweed.so.6 \
	/usr/lib/libncursesw.so.6 \
	/usr/lib/libnettle.so.8 \
	/usr/lib/libsamplerate.so.0 \
	/usr/lib/libssh2.so.1 \
	/usr/lib/linuxqq-wayland-fix \
	/usr/share/licenses/linuxqq-wayland-fix

# Keep the official AppImage's desktop arguments.
sed -i -e 's|^Exec=.*|Exec=qq --no-sandbox %U|' -e 's|^Icon=.*|Icon=qq|' \
	-e 's|^Categories=.*|Categories=Network;InstantMessaging;|' ./AppDir/qq.desktop

# sharun clears LD_PRELOAD on every exec, including QQ's subprocesses.
echo 'SHARUN_ALLOW_LD_PRELOAD=${QQ_WAYLAND_FIX_ORIG}' >> ./AppDir/.env
install -Dm644 qq-wayland.hook ./AppDir/bin/90-qq-wayland.hook

# Turn AppDir into AppImage
quick-sharun --make-appimage

DISABLE_AUTO_UPDATES=1 quick-sharun --test ./dist/*.AppImage --no-sandbox
