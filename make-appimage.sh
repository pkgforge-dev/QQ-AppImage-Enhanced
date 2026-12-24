#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export MAIN_BIN=qq
export STRACE_BINARY=qq
export STRACE_FLAGS=--no-sandbox
export DEPLOY_PULSE=1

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

# sharun clears LD_PRELOAD on every exec, including QQ's subprocesses.
echo 'SHARUN_ALLOW_LD_PRELOAD=${QQ_WAYLAND_FIX_ORIG}' >> ./AppDir/.env

# Turn AppDir into AppImage
quick-sharun --make-appimage

DISABLE_AUTO_UPDATES=1 quick-sharun --test ./dist/*.AppImage --no-sandbox
