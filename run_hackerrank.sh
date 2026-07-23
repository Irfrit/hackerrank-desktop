#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export WINEPREFIX="${SCRIPT_DIR}/.wine-hackerrank"
export WINEARCH=win64
export GST_PLUGIN_SYSTEM_PATH=/usr/lib64/gstreamer-1.0
export vblank_mode=0
export STAGING_SHARED_MEMORY=1
export WINEESYNC=1
export WINEFSYNC=1
export PULSE_LATENCY_MSEC=30

SETUP_EXE="${SCRIPT_DIR}/HackerRank-latest-setup.exe"
if [ ! -f "${SETUP_EXE}" ]; then
    SETUP_EXE=$(find "${SCRIPT_DIR}" -maxdepth 1 -iname "HackerRank-latest-setup*.exe" | head -n 1 || true)
fi

if [ -z "${SETUP_EXE}" ] || [ ! -f "${SETUP_EXE}" ]; then
    echo "[!] Error: HackerRank installer setup exe not found."
    exit 1
fi

if ! command -v wine &>/dev/null; then
    echo "[!] Error: Wine is not installed."
    exit 1
fi

HACKERRANK_EXE=$(find "${WINEPREFIX}/drive_c" -iname "HackerRank.exe" 2>/dev/null | head -n 1 || true)

if [ -z "${HACKERRANK_EXE}" ]; then
    echo "[+] Initializing Wine prefix at ${WINEPREFIX}..."
    wineboot --init

    echo "[+] Setting Windows version to Windows 10..."
    winecfg /v win10

    if command -v winetricks &>/dev/null; then
        echo "[+] Installing required Visual C++ and font runtimes..."
        winetricks -q vcrun2015_2022 corefonts d3dcompiler_47 || true
    fi

    echo "[+] Running HackerRank installer..."
    wine "${SETUP_EXE}"
    
    HACKERRANK_EXE=$(find "${WINEPREFIX}/drive_c" -iname "HackerRank.exe" 2>/dev/null | head -n 1 || true)
fi

# Source external configuration file if present
if [ -f "${SCRIPT_DIR}/config.env" ]; then
    source "${SCRIPT_DIR}/config.env"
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
    echo "[!] HackerRank.exe was not found in ${WINEPREFIX}/drive_c."
    exec wine "${SETUP_EXE}"
fi
