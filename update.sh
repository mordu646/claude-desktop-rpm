#!/usr/bin/env bash
# Installiert oder aktualisiert Claude Desktop: neueste .deb laden, mit build-rpm.sh bauen, installieren.
# Aufruf: ./update.sh [--force]
set -euo pipefail

BASE="https://downloads.claude.ai/claude-desktop/apt/stable"
HERE="$(cd "$(dirname "$0")" && pwd)"
DL="${XDG_CACHE_HOME:-$HOME/.cache}/claude-desktop-rpm"
FORCE=0; [[ "${1:-}" == "--force" ]] && FORCE=1

[[ "$(uname -m)" == "x86_64" ]] || { echo "Nur x86_64."; exit 1; }

# Werkzeuge für build-rpm.sh
need=()
command -v curl >/dev/null || need+=(curl)
command -v ar >/dev/null || need+=(binutils)
command -v dpkg-deb >/dev/null || need+=(dpkg)
command -v rpmbuild >/dev/null || need+=(rpm-build)
command -v rpmdev-setuptree >/dev/null || need+=(rpmdevtools)
if (( ${#need[@]} )); then sudo dnf install -y "${need[@]}"; fi

# Neueste Version im Index suchen
FILE="$(curl -fsS "$BASE/dists/stable/main/binary-amd64/Packages" \
  | grep '^Filename: pool/main/c/claude-desktop/claude-desktop_' | sort -V | tail -n 1 | cut -d' ' -f2)"
[[ -n "$FILE" ]] || { echo "Kein Paket im Index gefunden (Netzwerk?)."; exit 1; }
LATEST="$(basename "$FILE" | sed -E 's/^claude-desktop_(.*)_amd64\.deb$/\1/')"
INST="$(rpm -q --qf '%{VERSION}' claude-desktop 2>/dev/null || true)"
echo "Installiert: ${INST:-nichts}   Neueste: $LATEST"

if [[ "$INST" == "$LATEST" && $FORCE -eq 0 ]]; then
    echo "Bereits aktuell."; exit 0
fi

# Download
mkdir -p "$DL"
DEB="$DL/$(basename "$FILE")"
if [[ ! -f "$DEB" ]]; then
    curl -fL -o "$DEB.part" "$BASE/$FILE"
    mv -f "$DEB.part" "$DEB"
fi

# Bauen (erst danach wird die alte Version angefasst)
"$HERE/build-rpm.sh" "$DEB"
RPM="$(ls -1t "$HOME"/rpmbuild/RPMS/x86_64/claude-desktop-"$LATEST"-*.rpm | head -n 1)"

# Installieren bzw. ersetzen (ohne vorheriges remove, damit Abhängigkeiten bleiben)
if [[ "$INST" == "$LATEST" ]]; then
    sudo dnf reinstall -y "$RPM"
else
    sudo dnf install -y "$RPM"
fi
xdg-mime default com.anthropic.Claude.desktop x-scheme-handler/claude

find "$HOME/rpmbuild/RPMS/x86_64" -name 'claude-desktop-*.rpm' ! -name "$(basename "$RPM")" -delete

# Alte .deb aufräumen, nur die neueste behalten
find "$DL" -name 'claude-desktop_*.deb' ! -name "$(basename "$DEB")" -delete
echo "Fertig: $(rpm -q claude-desktop)"
