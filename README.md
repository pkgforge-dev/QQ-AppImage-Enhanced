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

## Enhancements on X11 and Wayland

Each build bundles the latest stable release of [linuxqq-wayland-fix](https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix). On both X11 and Wayland, you can send and play voice messages, right-click messages to translate them, preview files and links, open QQ Flash Transfer (闪传) cards and manage multiple chats at once.

Group notifications also [show who reviewed a request or invitation to join a group](https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix/releases/tag/v0.2.48) when QQ provides that information. Click the reviewer's name to open their profile.

| How you start QQ | What runs |
| --- | --- |
| On X11 | Shared enhancements only |
| On Wayland | Shared enhancements plus fixes for screen sharing, screenshots, clipboard, input methods and profile card placement |
| With `--ozone-platform=x11` on Wayland | Shared enhancements only, using XWayland |
| With `QQ_WAYLAND_FIX_DISABLE=1` | All bundled enhancements are off. QQ chooses the display backend unless you specify one. |

To start QQ on X11 with all enhancements off, run `QQ_WAYLAND_FIX_DISABLE=1 ./QQ.AppImage --ozone-platform=x11`.

On aarch64, the input method popup positioning fix and some screen sharing fixes are unavailable. See the [upstream ARM64 limitations](https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix/blob/v0.2.47/docs/常见问题与排错.md#arm64-上不生效的修复).

## Environment variables

Quit QQ completely, including the tray icon, before relaunching. Replace `QQ.AppImage` with your downloaded filename. This example sets Japanese as the translation target for one launch.

```sh
QQ_TRANSLATE_TARGET=ja ./QQ.AppImage
```

To save settings for desktop and terminal launches, append `.env` to the **full AppImage filename** and put the file beside it. For example, `QQ.AppImage.env` could contain these two lines.

```ini
QQ_TRANSLATE_TARGET=ja
QQ_HOVERTIME_DISABLE=1
```

Use one assignment per line. Remove a line to restore its default. Run `./QQ.AppImage --appimage-help` to see the exact file path.

### Both display backends

| Setting | Effect |
| --- | --- |
| `QQ_WAYLAND_FIX_DISABLE=1` | Skip all enhancements on both X11 and Wayland, including QQ hot update blocking. |
| `QQ_HOTUPDATE_DISABLE=1` | Block new QQ hot update requests. QQ allows hot updates by default. |
| `DISABLE_AUTO_UPDATES=1` | Skip the AppImage updater's checks. See [Updates](#updates). |
| `QQ_TRANSLATE_TARGET=en` | Set the translation language. The default is Simplified Chinese (`zh-CN`). |
| `QQ_TRANSLATE_DISABLE=1` | Hide the translation action in the message menu. |
| `QQ_TRANSLATE_FALLBACK=1` | If Bing fails, try MyMemory and then Google. Off by default. |
| `QQ_PTT_FIX_DISABLE=1` | Disable both playback and recording of voice messages. |
| `QQ_PTT_SEND_DISABLE=1` | Disable recording only. |
| `QQ_FLASHCARD_DISABLE=1` | Show Flash Transfer links as plain links. |
| `QQ_FLASHCARD_DOM_DEBUG=1` | Log the page structure around Flash Transfer links for troubleshooting. Check logs for private content before sharing them. |
| `QQ_FILE_THUMB_DISABLE=1` | Disable image previews for file attachments. |
| `QQ_LINKCARD_DISABLE=1` | Disable link previews. |
| `QQ_LINKCARD_FETCH=tencent` | Use Tencent for all previews. The default (`known`) fetches selected sites directly. `all` contacts any public site directly, revealing your IP address to it. |
| `QQ_HOVERTIME_DISABLE=1` | Restore QQ's original hover delay for message timestamps. |
| `QQ_NOTICE_ACTOR_DISABLE=1` | Hide the reviewer (处理人) in group join requests and invitation notifications. |
| `QQ_MULTIREMOVE_DISABLE=1` | Hide the option to remove multiple chats from the conversation list. |
| `QQ_KICKBLOCK_DISABLE=1` | Hide the combined action to remove and block a group member. |

Choosing **Translate** sends that message to Microsoft Bing. If you enable fallback, MyMemory may retain the text long term. See the [upstream translation notes](https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix/releases/tag/v0.2.47).

### Wayland only

| Setting | Effect |
| --- | --- |
| `QQ_PROFILECARD_FIX_DISABLE=1` | Restore the original placement of profile cards. |
| `QQ_IME_FIX_DISABLE=1` | Disable input method popup positioning fixes. |
| `QQ_CLIPBOARD_FIX_DISABLE=1` | Disable the clipboard bridge. |
| `QQ_SCREENSHOT_FIX_DISABLE=1` | Disable the screenshot fix. |
| `QQ_WL_NATIVE_DISABLE=1` | Disable native screen sharing fixes, including system audio sharing. |
| `QQ_VOICE_LATENCY_MSEC=30` | Set the microphone buffer for calls in milliseconds. The default is 30. Use `0` to keep QQ's buffer. |
| `QQ_BORDER_FIX_DISABLE=1` | Disable window fixes for sharing borders, screenshot overlays and video playback. |
| `QQ_WAYLAND_FIX_VIDEO_PLAYER=qq` | Keep unsupported videos in QQ instead of opening an external player. |
| `QQ_WINRESIZE_DISABLE=1` | Disable the embedded browser resize fix. |
| `QQ_SHAREBAR_DISABLE=1` | Disable the screen sharing toolbar size fix. |
| `QQ_THEMESYNC_DISABLE=1` | Disable live light and dark theme synchronization. |

<details>
<summary>Wayland troubleshooting options</summary>

| Setting | Effect |
| --- | --- |
| `QQ_WL_GEOMETRY_FIX_DISABLE=1` | Disable the screen sharing crash fix for offset monitors. |
| `QQ_WL_FRAME_REUSE_DISABLE=1` | Disable capture texture reuse. |
| `QQ_WL_DMABUF=off` | Disable the linear DMA-BUF fallback. Use `first` to prefer it over shared memory. |
| `QQ_DRAWING_RECT_FIX_DISABLE=1` | Disable coordinate correction for screen annotations. |
| `QQ_CLIPBOARD_FIX_FORCE=1` | Force clipboard bridging on KDE for testing. It can conflict with KDE's own bridge. |
| `QQ_SCREENSHOT_KDE=0` | Disable KWin ScreenShot2 capture. |
| `QQ_SCREENSHOT_PORTAL=0` | Disable portal capture. Use `1` to enable it outside GNOME. |
| `QQ_SCREENSHOT_PORTAL_TIMEOUT=120` | Set the portal confirmation timeout in seconds. The default is 60. |
| `QQ_SCREENSHOT_PROTOCOL=ext` | Restrict protocol capture to `ext-image-copy-capture`. Use `wlr` for `wlr-screencopy`. |
| `QQ_PROFILECARD_FIX_DEBUG=1` | Log profile card placement. |
| `QQ_SHAREBAR_DEBUG=1` | Log screen sharing toolbar size changes. |
| `QQ_BORDER_FIX_DEBUG=1` | Log window and border fixes. |
| `QQ_CLIPBOARD_DEBUG=1` | Log clipboard requests. |

</details>

The AppImage starts QQ through its [own hook](AppDir/bin/90-qq-wayland.hook). Options handled only by the upstream launcher, such as `QQ_WAYLAND_FIX_ANGLE`, `QQ_WAYLAND_FIX_LOG` and `QQ_WAYLAND_FIX_QQ`, have no effect here.

## Updates

**QQ hot updates** are enabled by default. Tencent can download new client files into the QQ profile (normally `~/.config/QQ/versions/`). The running version can then differ from the AppImage filename. To keep QQ from downloading further hot updates while using the enhancements, set `QQ_HOTUPDATE_DISABLE=1`. This [upstream option](https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix/blob/v0.2.47/src/inject/hotupdate.cjs) blocks known update requests. Previously downloaded updates can still take effect.

**AppImage updates** replace the whole package, including the bundled fixes. The built-in updater asks for permission to check for updates and uses [AppImageUpdate](https://github.com/pkgforge-dev/AppImageUpdate) for delta updates. It skips checks when `DISABLE_AUTO_UPDATES=1` or when it detects an AppImage manager such as [AM](https://github.com/ivan-hc/AM), [Soar](https://github.com/pkgforge/soar) or [dbin](https://github.com/xplshn/dbin).

<details>
  <summary><b><i>raison d'être</i></b></summary>
    <img src="https://github.com/user-attachments/assets/d40067a6-37d2-4784-927c-2c7f7cc6104b" alt="Inspiration Image">
</details>

---

More at [AnyLinux-AppImages](https://pkgforge-dev.github.io/Anylinux-AppImages/)
