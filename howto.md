# Technical Guide: Running HackerRank Desktop (Electron/Proctoring) via Wine on Linux

This guide explains the technical architecture behind `hackerrank-desktop` and how it solves Electron, Wayland/X11, proctoring, webcam, and notification issues across Linux desktop environments.

---

## Technical Overview & Fixes

| Requirement / Challenge | Technical Problem under Wine | Solution in `hackerrank-desktop` |
| :--- | :--- | :--- |
| **Camera Access** | Windows DirectShow / Media Foundation APIs fail to enumerate `/dev/video*`. | Multi-distro GStreamer plugin auto-detection (`/usr/lib`, `/usr/lib64`, `/usr/lib/x86_64-linux-gnu`) + `gst-plugins-{good,bad,ugly,libav}`. |
| **WebRTC Screen Sharing** | DXGI / GDI capture fails or produces black frames on Wayland. | X11/Xwayland root window mapping via `winex11.drv` + Virtual Desktop container. |
| **Full-Screen White Screen** | Chromium GPU compositing fails under Xwayland when entering fullscreen. | Software compositing Electron flags (`--disable-gpu --disable-gpu-compositing --disable-direct-composition`) + `wine explorer /desktop=HackerRank,<RES>`. |
| **Chromium Sandbox Crash** | Windows Electron sandbox fails inside Wine. | Launch with `--no-sandbox --disable-gpu-sandbox`. |
| **Notifications System Check** | Proctoring check requires Windows notifications to be disabled, but `ms-settings:notifications` cannot open in Wine. | Sets `ToastEnabled=0`, `NOC_GLOBAL_SETTING_TOASTS_ENABLED=0`, `EnableBalloonTips=0` directly in `HKCU` registry. |
| **Cross-DE Resolution & HiDPI** | Static resolutions or X11-only scripts break across Wayland compositors and HiDPI monitors. | Fallback chain: `xrandr` -> `hyprctl` -> `swaymsg` -> `kscreen-doctor` -> `wlr-randr` -> GNOME `gdbus` -> `/sys/class/drm` + auto `SCALE_FACTOR`/`LogPixels`. |
| **Browser Protocol Links** | `hackerranktest://` links from Chrome/Firefox/Flatpak browsers don't reach Wine. | XDG `.desktop` entry with `MimeType=x-scheme-handler/hackerranktest;x-scheme-handler/hackerrank;` + automatic `xdg-mime` registration. |

---

## How the Wine Prefix is Built

On first run, `hackerrank-desktop` initializes a dedicated 64-bit prefix (`~/.local/share/hackerrank-desktop/wine` by default):

1. `wineboot --init` + `wineserver -w`
2. `winecfg /v win10`
3. `winetricks -q vcrun2022`, `corefonts`, `d3dcompiler_47`
4. Runs `HackerRank-latest-setup.exe` inside the prefix
5. Applies a single-shot `.reg` file via `wine regedit /S`:
   - `HKCU\Control Panel\Desktop`: `LogPixels`, ClearType `FontSmoothing`
   - `HKCU\Software\Wine\Direct3D`: `CSMT=1`, `StrictDrawOrdering=disabled`
   - `HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications`: `ToastEnabled=0`
   - `HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings`: `NOC_GLOBAL_SETTING_*=0`
   - `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`: `EnableBalloonTips=0`

Registry settings are stamped in `${WINEPREFIX}/.hackerrank-reg-stamp` so subsequent launches skip redundant `regedit` spawns unless `WINE_DPI` changes.

---

## Verification & Diagnostics

Run the built-in diagnostic command:

```bash
hackerrank-desktop --doctor
```

### Manual Device Checks

1. **Webcam**:
   ```bash
   v4l2-ctl --list-devices
   ```
   Verify your user can read `/dev/video0` (either via systemd `uaccess` ACL or membership in the `video` group).

2. **URI Handler**:
   ```bash
   xdg-mime query default x-scheme-handler/hackerranktest
   # Should print: hackerrank-desktop.desktop
   ```

3. **Logs**:
   When launched from a desktop menu or browser (no terminal attached), output is written to:
   ```
   ~/.local/state/hackerrank-desktop/launch.log
   ```
