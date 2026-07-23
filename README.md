# HackerRank Desktop Environment for Linux (Wine)

A production-ready launcher and isolated Wine runtime environment for running **HackerRank Desktop Assessment Software** on Linux (Fedora, Ubuntu, Arch, Debian, openSUSE) under X11 & Wayland (KDE / GNOME).

---

## Key Features & Fixes

- **Full-Screen White Screen Fix**: Eliminates the Xwayland Chromium GPU compositing white-screen canvas bug.
- **High-DPI & Display Scaling**: Fully customizable UI scale factor (`1.5x`, `1.75x`, `2.0x`) and Wine font DPI (`144` DPI ClearType subpixel rendering) for modern 1080p, 1440p, and 4K monitors.
- **Full Proctoring Support**: Enables GStreamer multimedia pipelines for webcam (`/dev/video*`) access, WebRTC screen sharing, and audio capture.
- **Chrome `xdg-open` Protocol Integration**: Registers `hackerranktest://` and `hackerrank://` URI schemes so clicking test links in Chrome or Firefox launches the app automatically.
- **Linux Desktop Launcher**: Installs a native `.desktop` shortcut for KDE / GNOME application menus and desktop icons.
- **Per-PC Customization Config**: Easily adjust display scale, resolution, and window mode in `config.env`.

---

## Prerequisites

Install Wine, Winetricks, and GStreamer multimedia codecs for your Linux distribution:

### Fedora / RHEL
```bash
sudo dnf install -y wine winetricks \
    gstreamer1-plugins-good gstreamer1-plugins-bad-free gstreamer1-plugins-ugly-free gstreamer1-libav \
    xrandr v4l-utils
```

### Ubuntu / Debian
```bash
sudo apt update && sudo apt install -y wine winetricks \
    gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav \
    x11-xserver-utils v4l-utils
```

### Grant Video Device Permissions
```bash
sudo usermod -aG video $USER
```
*(Re-login or run `su - $USER` for group membership to take effect).*

---

## Quick Start & Installation

### 1. Clone & Run Launcher
```bash
git clone https://github.com/your-username/wine-hackerrank.x86_64.git
cd wine-hackerrank

# Run the launcher (Initializes Wine prefix & installs HackerRank automatically)
./run_hackerrank.sh
```

### 2. Add Linux Desktop Shortcut & Chrome Integration
To add HackerRank to your Linux Application Launcher menu, Desktop icon, and integrate Chrome's `xdg-open` URI handler:

```bash
./install_desktop_entry.sh
```

Now, when you click an assessment link on www.hackerrank.com in Chrome or Firefox, click **"Open xdg-open"** when prompted. The link will launch HackerRank directly!

---

## Per-PC Customization Guide (`config.env`)

You can customize the UI size, font DPI, and window resolution per PC by editing [config.env](file:///home/harjani/Desktop/wine-agy/config.env):

```env
# UI Display Scale Factor (e.g. 1.0, 1.25, 1.5, 1.75, 2.0)
SCALE_FACTOR=1.5

# Wine Font DPI (96 = 100%, 120 = 125%, 144 = 150%, 192 = 200%)
WINE_DPI=144

# Virtual Desktop Resolution (Leave empty to auto-detect native monitor resolution via xrandr)
DESKTOP_RES=1920x1080

# Wine Virtual Desktop Mode (1 = Enabled Container, 0 = Direct Window)
USE_VIRTUAL_DESKTOP=1
```

### Command Line Overrides

You can also pass environment variables directly when launching:
```bash
# Force 175% scale on a 4K display:
SCALE_FACTOR=1.75 ./run_hackerrank.sh
```

---

## Automatic Prefix Reconstruction (No Prefix Upload Needed)


When running `./run_hackerrank.sh` on a fresh system or new PC where `.wine-hackerrank/` does not exist, the script automatically:

1. **Creates an Isolated 64-bit Prefix**: Runs `wineboot --init` at `.wine-hackerrank`.
2. **Sets Windows 10 Version**: Runs `winecfg /v win10`.
3. **Installs VC++ & Font Runtimes**: Uses Winetricks to silently install `vcrun2015_2022`, `corefonts`, and `d3dcompiler_47`.
4. **Installs HackerRank**: Executes `wine HackerRank-latest-setup.exe`.
5. **Applies Registry Tweaks**: Automatically writes ClearType font smoothing, DPI scaling (`LogPixels=144`), and Direct3D CSMT multi-threading settings to the registry.
6. **Injects Low-Latency Environment Variables**: Sets `vblank_mode=0`, `WINEESYNC=1`, `WINEFSYNC=1`, and `PULSE_LATENCY_MSEC=30`.

Everything is **100% reproducible automatically** by just cloning the repository and running `./run_hackerrank.sh`.

---

## Project Structure

- `run_hackerrank.sh`: Production launcher script handling runtime, scaling, and execution.
- `install_desktop_entry.sh`: Installer script for desktop shortcut and `xdg-mime` protocol handler setup.
- `config.env`: Per-PC configuration file.
- `howto.md`: Deep technical architecture and troubleshooting guide.
