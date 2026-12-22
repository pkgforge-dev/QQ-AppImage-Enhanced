<div align="center">

# QQ-AppImage 🐧

[![GitHub Downloads](https://img.shields.io/github/downloads/sorubedo/QQ-AppImage/total?logo=github&label=GitHub%20Downloads)](https://github.com/sorubedo/QQ-AppImage/releases/latest)
[![CI Build Status](https://github.com/sorubedo/QQ-AppImage/actions/workflows/appimage.yml/badge.svg)](https://github.com/sorubedo/QQ-AppImage/actions/workflows/appimage.yml)
[![Latest Stable Release](https://img.shields.io/github/v/release/sorubedo/QQ-AppImage)](https://github.com/sorubedo/QQ-AppImage/releases/latest)

<p align="center">
  <img src="qq.png" width="128" />
</p>


| Latest Stable Release | Upstream URL |
| :---: | :---: |
| [Click here](https://github.com/sorubedo/QQ-AppImage/releases/latest) | [Click here](https://im.qq.com/linuxqq/) |

</div>

---

Unofficial AppImage of QQ for Linux, packaged from [linuxqq](https://aur.archlinux.org/packages/linuxqq) with [quick-sharun](https://github.com/pkgforge-dev/Anylinux-AppImages/blob/main/useful-tools/quick-sharun.sh).

On Wayland, QQ runs natively with [linuxqq-wayland-fix](https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix) for screen sharing, screenshots, clipboard and input methods. Pass `--ozone-platform=x11` to use X11 without the hooks.

**This AppImage bundles its dependencies and can run on older and musl-based Linux distributions.**

Thanks to [uruntime](https://github.com/VHSgunzo/uruntime), it can also run without FUSE.

The desktop entry passes `--no-sandbox`, as in Tencent’s AppImage. When launching from a terminal, pass it explicitly to disable Electron’s sandbox.

The built-in self-updater asks for permission to check for updates and uses [AppImageUpdate](https://github.com/pkgforge-dev/AppImageUpdate) for delta updates.

Update checks are disabled by default when an AppImage manager such as [AM](https://github.com/ivan-hc/AM), [Soar](https://github.com/pkgforge/soar) or [dbin](https://github.com/xplshn/dbin) is present.

<details>
  <summary><b><i>raison d'être</i></b></summary>
    <img src="https://github.com/user-attachments/assets/d40067a6-37d2-4784-927c-2c7f7cc6104b" alt="Inspiration Image">
</details>

---

More at [AnyLinux-AppImages](https://pkgforge-dev.github.io/Anylinux-AppImages/)
