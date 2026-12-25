<div align="center">

# QQ-AppImage-Enhanced 🐧

[![GitHub Downloads](https://img.shields.io/github/downloads/pkgforge-dev/QQ-AppImage-Enhanced/total?logo=github&label=GitHub%20Downloads)](https://github.com/pkgforge-dev/QQ-AppImage-Enhanced/releases/latest)
[![CI Build Status](https://github.com/pkgforge-dev/QQ-AppImage-Enhanced/actions/workflows/appimage.yml/badge.svg)](https://github.com/pkgforge-dev/QQ-AppImage-Enhanced/actions/workflows/appimage.yml)
[![Latest Stable Release](https://img.shields.io/github/v/release/pkgforge-dev/QQ-AppImage-Enhanced)](https://github.com/pkgforge-dev/QQ-AppImage-Enhanced/releases/latest)

<p align="center">
  <img src="AppDir/qq.png" width="128" />
</p>


| Latest Stable Release | Upstream URL |
| :---: | :---: |
| [Click here](https://github.com/pkgforge-dev/QQ-AppImage-Enhanced/releases/latest) | [Click here](https://im.qq.com/linux) |

</div>

---

Unofficial AppImage of QQ for Linux, built with [quick-sharun](https://github.com/pkgforge-dev/Anylinux-AppImages/blob/main/useful-tools/quick-sharun.sh). The build downloads Tencent’s Debian package using the latest link for each architecture in [Tencent’s QQ changelog](https://docs.qq.com/doc/DVXNoRlpKaWhEY015) and reads the version from QQ’s `package.json`.

**This AppImage bundles its dependencies and can run on older and musl-based Linux distributions.**

Thanks to [uruntime](https://github.com/VHSgunzo/uruntime), it can also run without FUSE.

The desktop entry passes `--no-sandbox`, as in Tencent’s AppImage. When launching from a terminal, pass it explicitly to disable Electron’s sandbox.

## Wayland

On Wayland, QQ uses [linuxqq-wayland-fix](https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix) by default for screen sharing, screenshots, clipboard and input methods.

On aarch64, the input method popup positioning fix and some screen sharing fixes are unavailable. See the [upstream ARM64 limitations](https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix/blob/v0.2.44/docs/常见问题与排错.md#arm64-上不生效的修复).

Pass `--ozone-platform=x11` to run QQ on X11 without the fixes. To skip the hook and let QQ choose the display backend, set `QQ_WAYLAND_FIX_DISABLE=1`.

```sh
QQ_WAYLAND_FIX_DISABLE=1 ./QQ.AppImage
```

To save environment variables across launches, append `.env` to the full AppImage filename and place the file in the same directory. For example, to keep the hook disabled for `QQ.AppImage`, add this line to `QQ.AppImage.env`.

```ini
QQ_WAYLAND_FIX_DISABLE=1
```

Remove the line to re-enable the hook. Run `./QQ.AppImage --appimage-help` to see the exact path to the `.env` file and other runtime options.

## Updates

The built-in self-updater asks for permission to check for updates and uses [AppImageUpdate](https://github.com/pkgforge-dev/AppImageUpdate) for delta updates.

Update checks are disabled by default when an AppImage manager such as [AM](https://github.com/ivan-hc/AM), [Soar](https://github.com/pkgforge/soar) or [dbin](https://github.com/xplshn/dbin) is present.

<details>
  <summary><b><i>raison d'être</i></b></summary>
    <img src="https://github.com/user-attachments/assets/d40067a6-37d2-4784-927c-2c7f7cc6104b" alt="Inspiration Image">
</details>

---

More at [AnyLinux-AppImages](https://pkgforge-dev.github.io/Anylinux-AppImages/)
