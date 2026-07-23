# How-To Guide: Running Demanding Windows Applications (Electron/Proctoring) via Wine on Linux

This guide details the complete technical procedure to run demanding Windows software—specifically Electron-based applications requiring **webcam access**, **WebRTC screen sharing**, **multi-monitor detection**, and **full-screen proctoring**—on Linux (Fedora 44 / Wayland / KDE) using Wine 11.

---

## Technical Overview & Challenges

| Requirement / Challenge | Technical Problem under Wine | Solution / Optimization |
| :--- | :--- | :--- |
| **Camera Access** | Windows DirectShow / Media Foundation APIs fail to see `/dev/video*`. | Install GStreamer plugins (`gstreamer1-plugins-good/bad/ugly`) + add user to `video` group. |
| **WebRTC Screen Sharing** | DXGI / GDI screen capture fails or produces black streams under Wayland. | Xwayland GDI root window mapping. |
| **Full-Screen White Screen** | Chromium GPU compositing fails under Xwayland in full-screen mode, rendering a solid white canvas. | Force 2D software rasterization (`--disable-gpu --disable-gpu-compositing`) + Wine Virtual Desktop mode. |
| **Chromium Sandbox Crash** | Electron Windows sandbox driver fails inside Wine container. | Launch binary with `--no-sandbox --disable-gpu-sandbox`. |
| **Multi-Monitor Topology** | Application fails to enumerate display bounds. | Wine X11 Driver display mapping via Xrandr / Xwayland. |
| **Small UI / High-DPI Text** | Text and editor elements appear tiny on high-resolution displays under default 96 DPI. | Configure `--force-device-scale-factor=1.5`, `--high-dpi-support=1`, and set Wine DPI registry (`LogPixels` = 144). |

---

## Step 1: System Package Installation

Install Wine 11 core, Winetricks, multimedia codecs (GStreamer), and video utilities:

### Fedora 44 / RHEL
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

### Grant Video Permissions
```bash
sudo usermod -aG video $USER
```
*(Re-login or run `su - $USER` to refresh group membership).*

---

## Step 2: Isolated Wine Prefix & Runtime Setup

Creating a dedicated 64-bit Wine prefix ensures system cleanliness and avoids conflicts with other Windows applications.

```bash
export WINEPREFIX="$HOME/Desktop/wine-agy/.wine-hackerrank"
export WINEARCH=win64

# 1. Initialize Prefix
wineboot --init

# 2. Set Windows Version to Windows 10
winecfg /v win10

# 3. Install Visual C++ & Font Runtimes
winetricks -q vcrun2015_2022 corefonts d3dcompiler_47
```

---

## Step 3: Fixing Full-Screen White Screen & Electron Crashes

Electron apps (Chromium-based) rely on hardware-accelerated DirectComposition surfaces. When entering full screen under Linux/Xwayland, GPU hardware compositing fails and outputs a solid white canvas.

### The Fix:
1. **Disable Chromium GPU Acceleration**:
   Pass the following launch flags to force 2D software rasterization:
   - `--no-sandbox`
   - `--disable-gpu`
   - `--disable-gpu-sandbox`
   - `--disable-gpu-compositing`
   - `--disable-direct-composition`
   - `--disable-features=CalculateNativeWinOcclusion`

2. **Wine Virtual Desktop Mode**:
   Launch the app inside a Wine Virtual Desktop container to keep full-screen mode contained within a fixed canvas:
   ```bash
   wine explorer /desktop=HackerRank,1920x1080 "C:\path\to\HackerRank.exe" <flags>
   ```

---

## Step 4: Complete Production Launcher Script (`run_hackerrank.sh`)

Create a unified launcher script that handles environment variables, first-time prefix initialization, runtime installation, and application execution:

```bash
#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export WINEPREFIX="${SCRIPT_DIR}/.wine-hackerrank"
export WINEARCH=win64
export GST_PLUGIN_SYSTEM_PATH=/usr/lib64/gstreamer-1.0

SETUP_EXE="${SCRIPT_DIR}/HackerRank-latest-setup.exe"

if [ ! -f "${SETUP_EXE}" ]; then
    echo "[!] Error: Installer '${SETUP_EXE}' not found."
    exit 1
fi

if ! command -v wine &>/dev/null; then
    echo "[!] Error: Wine is not installed."
    exit 1
fi

HACKERRANK_EXE=$(find "${WINEPREFIX}/drive_c" -iname "HackerRank.exe" 2>/dev/null | head -n 1 || true)

# First-time setup logic
if [ -z "${HACKERRANK_EXE}" ]; then
    echo "[+] Initializing Wine prefix..."
    wineboot --init

    echo "[+] Setting Windows version to Windows 10..."
    winecfg /v win10

    if command -v winetricks &>/dev/null; then
        echo "[+] Installing Visual C++ and font runtimes..."
        winetricks -q vcrun2015_2022 corefonts d3dcompiler_47 || true
    fi

    echo "[+] Running application installer..."
    wine "${SETUP_EXE}"
    
    HACKERRANK_EXE=$(find "${WINEPREFIX}/drive_c" -iname "HackerRank.exe" 2>/dev/null | head -n 1 || true)
fi

# Display, DPI & Performance rendering configuration
SCALE_FACTOR="${SCALE_FACTOR:-1.5}"
WINE_DPI="${WINE_DPI:-144}"

# Auto-detect native monitor resolution if DESKTOP_RES is not set
if [ -z "${DESKTOP_RES}" ] && command -v xrandr &>/dev/null; then
    AUTODETECT_RES=$(xrandr 2>/dev/null | grep -w "connected" | grep -oP '\d{3,4}x\d{3,4}' | head -n 1 || true)
    [ -n "${AUTODETECT_RES}" ] && DESKTOP_RES="${AUTODETECT_RES}"
fi
DESKTOP_RES="${DESKTOP_RES:-1920x1080}"
USE_VIRTUAL_DESKTOP="${USE_VIRTUAL_DESKTOP:-1}"

# Ensure Wine DPI, ClearType, & Direct3D CSMT low-latency settings are applied to registry
wine reg add "HKCU\Control Panel\Desktop" /v LogPixels /t REG_DWORD /d "${WINE_DPI}" /f &>/dev/null || true
wine reg add "HKCU\Control Panel\Desktop" /v FontSmoothing /t REG_SZ /d "2" /f &>/dev/null || true
wine reg add "HKCU\Control Panel\Desktop" /v FontSmoothingType /t REG_DWORD /d 2 /f &>/dev/null || true
wine reg add "HKCU\Control Panel\Desktop" /v FontSmoothingOrientation /t REG_DWORD /d 1 /f &>/dev/null || true
wine reg add "HKCU\Software\Wine\Direct3D" /v CSMT /t REG_DWORD /d 1 /f &>/dev/null || true
wine reg add "HKCU\Software\Wine\Direct3D" /v StrictDrawOrdering /t REG_SZ /d "disabled" /f &>/dev/null || true

# Safe, stable Electron launcher flags (avoids JavaScript main process errors)
ELECTRON_FLAGS=(
    --no-sandbox
    --disable-gpu
    --disable-gpu-sandbox
    --disable-gpu-compositing
    --disable-direct-composition
    --disable-features=CalculateNativeWinOcclusion
    --force-device-scale-factor="${SCALE_FACTOR}"
    --high-dpi-support=1
)

if [ -n "${HACKERRANK_EXE}" ]; then
    if [ "${USE_VIRTUAL_DESKTOP}" = "1" ]; then
        echo "[+] Starting HackerRank Desktop inside Virtual Desktop (${DESKTOP_RES}, ${SCALE_FACTOR}x Scale)..."
        exec wine explorer /desktop=HackerRank,${DESKTOP_RES} "${HACKERRANK_EXE}" \
            "${ELECTRON_FLAGS[@]}" \
            "$@"
    else
        echo "[+] Starting HackerRank Desktop in Direct Window Mode (${SCALE_FACTOR}x Scale)..."
        exec wine "${HACKERRANK_EXE}" \
            "${ELECTRON_FLAGS[@]}" \
            "$@"
    fi
else
    echo "[!] HackerRank.exe was not found. Running installer..."
    exec wine "${SETUP_EXE}"
fi
```

---

## Step 5: Verification & Device Checks

1. **Camera Test**:
   Verify video device permissions:
   ```bash
   v4l2-ctl --list-devices
   ```
   Inside the application system check, select `/dev/video0`.

2. **Screen Share Test**:
   Start screen sharing test; WebRTC captures the 1920x1080 virtual desktop canvas cleanly.

3. **Full-Screen Sample Test**:
   Click "Start Test / Full Screen". The interface opens without white-screen artifacts.

---

## Step 6: Desktop Entry & Chrome `xdg-open` URI Scheme Integration

To launch HackerRank directly from your desktop launcher or automatically when clicking assessment links in Chrome:

1. **Run Desktop Integrator**:
   ```bash
   ./install_desktop_entry.sh
   ```
2. **Chrome `xdg-open` Integration**:
   When clicking an assessment link in Chrome, select **"Open xdg-open"** when prompted. The link (`hackerranktest://...`) will automatically invoke `./run_hackerrank.sh` with your assessment session parameters.

---

## Summary Command

To launch the app at any time:
```bash
./run_hackerrank.sh
# Or click 'HackerRank Desktop' in your Linux Application Launcher / Desktop Icon
```
