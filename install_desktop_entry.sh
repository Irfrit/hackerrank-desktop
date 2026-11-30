#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAUNCHER_SCRIPT="${SCRIPT_DIR}/hackerrank-desktop"

XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
APP_DIR="${XDG_DATA_HOME}/applications"
ICON_DIR="${XDG_DATA_HOME}/icons/hicolor/scalable/apps"
APP_DESKTOP_FILE="${APP_DIR}/hackerrank-desktop.desktop"

INSTALL_DESKTOP_ICON=0
if [ "${1:-}" = "--desktop-icon" ]; then
    INSTALL_DESKTOP_ICON=1
fi

mkdir -p "${APP_DIR}" "${ICON_DIR}"

if [ -f "${SCRIPT_DIR}/hackerrank-desktop.svg" ]; then
    cp "${SCRIPT_DIR}/hackerrank-desktop.svg" "${ICON_DIR}/hackerrank-desktop.svg"
fi

sed "s|^Exec=hackerrank-desktop %u|Exec=\"${LAUNCHER_SCRIPT}\" %u|" \
    "${SCRIPT_DIR}/hackerrank-desktop.desktop" > "${APP_DESKTOP_FILE}"
chmod 644 "${APP_DESKTOP_FILE}"

# Optionally copy shortcut to user's Desktop folder (localized via xdg-user-dir)
if [ "${INSTALL_DESKTOP_ICON}" -eq 1 ]; then
    DESKTOP_DIR=""
    if command -v xdg-user-dir &>/dev/null; then
        DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || true)"
    fi
    DESKTOP_DIR="${DESKTOP_DIR:-${HOME}/Desktop}"

    if [ -d "${DESKTOP_DIR}" ] && [ "${DESKTOP_DIR}" != "${HOME}" ]; then
        cp "${APP_DESKTOP_FILE}" "${DESKTOP_DIR}/HackerRank.desktop"
        chmod +x "${DESKTOP_DIR}/HackerRank.desktop"
        echo "[+] Installed desktop icon at ${DESKTOP_DIR}/HackerRank.desktop"
    else
        echo "[!] Skipping desktop icon: Desktop directory '${DESKTOP_DIR}' does not exist."
    fi
fi

# Register URI protocol handlers across all XDG-compliant DEs and browsers
if command -v xdg-mime &>/dev/null; then
    xdg-mime default hackerrank-desktop.desktop x-scheme-handler/hackerranktest
    xdg-mime default hackerrank-desktop.desktop x-scheme-handler/hackerrank
    echo "[+] Registered hackerranktest:// and hackerrank:// URL schemes."
fi

if command -v update-desktop-database &>/dev/null; then
    update-desktop-database "${APP_DIR}" &>/dev/null || true
fi

if command -v gtk-update-icon-cache &>/dev/null; then
    gtk-update-icon-cache -f -t "${XDG_DATA_HOME}/icons/hicolor" &>/dev/null || true
fi

# Refresh KDE service cache if running on Plasma
if command -v kbuildsycoca6 &>/dev/null; then
    kbuildsycoca6 &>/dev/null || true
elif command -v kbuildsycoca5 &>/dev/null; then
    kbuildsycoca5 &>/dev/null || true
fi

echo "[+] Installed ${APP_DESKTOP_FILE} and protocol handlers successfully!"
