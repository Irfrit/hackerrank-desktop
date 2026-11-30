# HackerRank Desktop for Linux (Wine)

> [!WARNING]
> **TEMPORARY WORKAROUND — THIS REPOSITORY WILL BE PURGED**
>
> **This repository (and the `hackerrank-desktop` AUR package) will be permanently deleted as soon as HackerRank releases an official native Linux desktop app.**
>
> This project exists solely because HackerRank currently ships Desktop App Mode only for Windows and macOS. The moment an official native Linux build is available, this repo will be purged.

A Linux launcher and isolated Wine runtime environment for running **HackerRank Desktop Assessment Software** across **all Linux desktop environments and window managers** (GNOME, KDE Plasma, Hyprland, Sway, XFCE, Cinnamon, MATE, LXQt, i3, COSMIC, Niri, etc.) on both **Wayland** and **X11**.

> Based on initial Wine launcher work by [mohit-79/hackerrank-for-linux](https://github.com/mohit-79/hackerrank-for-linux), extended for universal DE/WM support, XDG compliance, proctoring notification checks, and Arch Linux (AUR) packaging.

---

## Features

- **Works on All DEs & Window Managers**: Automatic monitor resolution & HiDPI scaling detection across X11, Xwayland (`xrandr`), Hyprland (`hyprctl`), Sway (`swaymsg`), KDE Plasma (`kscreen-doctor`), GNOME (`gdbus`), generic wlroots (`wlr-randr`), and kernel DRM fallback.
- **Full-Screen White Screen Fix**: Eliminates the Chromium GPU compositing white-screen bug under Xwayland using stable Electron software-compositing flags + Wine Virtual Desktop mode.
- **Proctoring Notification Check Fix**: Disables Windows toast notifications / enables Focus Assist directly in the Wine registry so HackerRank's proctoring check passes automatically (fixing `"Failed to open notification settings"` under Wine).
- **Webcam, Audio & WebRTC Screen Sharing**: Auto-detects GStreamer plugin paths across Arch, Fedora, Debian, Ubuntu, and openSUSE for `/dev/video*` capture, PipeWire/PulseAudio audio, and screen sharing.
- **Browser `xdg-open` Protocol Integration**: Registers `hackerranktest://` and `hackerrank://` URI schemes so clicking test links in Chrome, Chromium, Brave, or Firefox launches HackerRank Desktop directly (including Flatpak browsers via `xdg-desktop-portal`).
- **XDG-Compliant & Clean**: Stores Wine prefix in `~/.local/share/hackerrank-desktop/wine`, config in `~/.config/hackerrank-desktop/config.env`, and logs in `~/.local/state/hackerrank-desktop/launch.log`.
- **GUI-Friendly First Run**: Automatically discovers `HackerRank-latest-setup.exe` in your Downloads folder (including localized XDG download folders) or opens a file picker (`zenity` / `kdialog` / `yad`) when launched from your app menu.

---

## Installation

### Arch Linux (AUR)

Install with your preferred AUR helper:

```bash
yay -S hackerrank-desktop
# or
paru -S hackerrank-desktop
```

> Make sure `[multilib]` is enabled in `/etc/pacman.conf` so `wine` (or `wine-staging`) can be installed.

### Other Distributions (Fedora, Ubuntu, Debian, openSUSE)

#### 1. Install Dependencies

**Fedora / RHEL:**
```bash
sudo dnf install -y wine winetricks \
    gstreamer1-plugins-good gstreamer1-plugins-bad-free gstreamer1-plugins-ugly-free gstreamer1-libav \
    xrandr v4l-utils xdg-utils
```

**Ubuntu / Debian:**
```bash
sudo apt update && sudo apt install -y wine winetricks \
    gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav \
    x11-xserver-utils v4l-utils xdg-utils
```

**openSUSE:**
```bash
sudo zypper install -y wine winetricks \
    gstreamer-plugins-good gstreamer-plugins-bad gstreamer-plugins-ugly gstreamer-plugins-libav \
    xrandr v4l-utils xdg-utils
```

#### 2. Install `hackerrank-desktop`

```bash
git clone https://github.com/Irfrit/hackerrank-desktop.git
cd hackerrank-desktop

# System-wide install (recommended):
sudo make install

# Or user-only desktop entry without sudo:
./install_desktop_entry.sh
```

---

## First-Time Setup

HackerRank does not distribute a static public installer URL — you receive the official Windows installer (`HackerRank-latest-setup.exe`) from your HackerRank test/interview invitation page.

1. Open your HackerRank test invitation in your browser and download **`HackerRank-latest-setup.exe`** (usually saved to `~/Downloads`).
2. Launch **HackerRank Desktop** from your application menu or run:
   ```bash
   hackerrank-desktop
   # or point directly to the installer:
   hackerrank-desktop --install ~/Downloads/HackerRank-latest-setup.exe
   ```
3. On first run, `hackerrank-desktop` automatically:
   - Initializes an isolated 64-bit Wine prefix (`~/.local/share/hackerrank-desktop/wine`)
   - Sets Windows version to Windows 10
   - Installs `vcrun2022`, `corefonts`, and `d3dcompiler_47` via `winetricks`
   - Launches the HackerRank setup wizard
   - Applies ClearType font smoothing, HiDPI scaling, Direct3D CSMT, and Windows Do-Not-Disturb registry settings
4. Once installed, you can delete `HackerRank-latest-setup.exe` if you want — subsequent launches start directly.
5. Click your assessment link in Chrome/Firefox and choose **Open `xdg-open` / HackerRank Desktop**.

---

## Configuration

Generate/edit your per-user config file:

```bash
hackerrank-desktop --config
```

Default config (`~/.config/hackerrank-desktop/config.env`):

```env
# UI Display Scale Factor (auto, 1.0, 1.25, 1.5, 1.75, 2.0)
SCALE_FACTOR=auto

# Wine Font DPI (auto, 96 = 100%, 120 = 125%, 144 = 150%, 192 = 200%)
WINE_DPI=auto

# Virtual Desktop Resolution (auto, or explicit e.g. 1920x1080, 2560x1440)
DESKTOP_RES=auto

# Wine Virtual Desktop Mode (1 = Enabled Container, 0 = Direct Window)
USE_VIRTUAL_DESKTOP=1
```

### Command-Line Overrides & Utilities

```bash
# Override scaling for a single launch
SCALE_FACTOR=1.75 hackerrank-desktop

# Override virtual desktop resolution
DESKTOP_RES=2560x1440 hackerrank-desktop

# Check DE/display detection, Wine, GStreamer, webcam, and MIME handlers
hackerrank-desktop --doctor

# Open winecfg in the HackerRank prefix
hackerrank-desktop --winecfg

# Install or update using a newer HackerRank setup exe
hackerrank-desktop --install ~/Downloads/HackerRank-latest-setup.exe

# Reset and rebuild the Wine prefix from scratch
hackerrank-desktop --reset
```

---

## Desktop Environment & WM Notes

- **GNOME / KDE Plasma / XFCE / Cinnamon / MATE / LXQt**: Works out of the box with auto-detected resolution and app-menu + browser URI integration.
- **Tiling WMs (Hyprland, Sway, i3, Niri, River, bspwm, AwesomeWM)**: `USE_VIRTUAL_DESKTOP=1` wraps HackerRank in a single `explorer.exe` window (`WM_CLASS=explorer.exe`). Toggle fullscreen on that window during proctored tests so the virtual desktop fills your monitor without status-bar cropping.
- **Wayland Fractional Scaling**: Under Xwayland, `xrandr` automatically matches the coordinate space Wine sees. If the app looks too big/small on a fractional-scaled monitor, set `SCALE_FACTOR` and `DESKTOP_RES` explicitly in `~/.config/hackerrank-desktop/config.env`.
- **Webcam Permissions**: Most systemd distros grant `/dev/video*` access automatically via `uaccess`. If your camera isn't visible inside the app, add yourself to the `video` group and re-login:
  ```bash
  sudo usermod -aG video "$USER"
  ```

---

## Troubleshooting

Run `hackerrank-desktop --doctor` to inspect your environment, and check `~/.local/state/hackerrank-desktop/launch.log` for GUI launch logs. See [howto.md](howto.md) for deep technical details.

## License

MIT License — see [LICENSE](LICENSE).
