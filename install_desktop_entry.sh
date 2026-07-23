#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAUNCHER_SCRIPT="${SCRIPT_DIR}/run_hackerrank.sh"
DESKTOP_FILE="${HOME}/Desktop/HackerRank.desktop"
APP_DESKTOP_DIR="${HOME}/.local/share/applications"
APP_DESKTOP_FILE="${APP_DESKTOP_DIR}/hackerrank.desktop"

mkdir -p "${APP_DESKTOP_DIR}"

cat <<EOF > "${DESKTOP_FILE}"
[Desktop Entry]
Name=HackerRank Desktop
Comment=HackerRank Assessment Environment (Wine)
Exec="${LAUNCHER_SCRIPT}" %u
Icon=application-x-executable
Terminal=false
Type=Application
Categories=Development;Education;
MimeType=x-scheme-handler/hackerranktest;x-scheme-handler/hackerrank;
EOF

chmod +x "${DESKTOP_FILE}"
cp "${DESKTOP_FILE}" "${APP_DESKTOP_FILE}"
chmod +x "${APP_DESKTOP_FILE}"

# Register custom protocol handlers for Chrome / xdg-open
if command -v xdg-mime &>/dev/null; then
    xdg-mime default hackerrank.desktop x-scheme-handler/hackerranktest
    xdg-mime default hackerrank.desktop x-scheme-handler/hackerrank
    echo "[+] Registered hackerranktest:// and hackerrank:// URL schemes with xdg-open."
fi

# Refresh desktop database if tool is present
if command -v update-desktop-database &>/dev/null; then
    update-desktop-database "${APP_DESKTOP_DIR}" &>/dev/null || true
fi

echo "[+] Desktop shortcut and Chrome xdg-open protocol integration completed successfully!"
