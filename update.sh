#!/usr/bin/env bash
# Installiert oder aktualisiert Claude Desktop (Fedora: .deb -> RPM bauen; Debian/Ubuntu: .deb direkt).
# Aufruf: ./update.sh [--force]
set -euo pipefail

BASE="https://downloads.claude.ai/claude-desktop/apt/stable"
HERE="$(cd "$(dirname "$0")" && pwd)"
DL="${XDG_CACHE_HOME:-$HOME/.cache}/claude-desktop-rpm"
FORCE=0; [[ "${1:-}" == "--force" ]] && FORCE=1

[[ "$(uname -m)" == "x86_64" ]] || { echo "Nur x86_64."; exit 1; }

# Paketsystem erkennen
if command -v dnf >/dev/null; then PM=dnf
elif command -v apt-get >/dev/null; then PM=apt
else echo "Weder dnf noch apt gefunden."; exit 1; fi

# Werkzeuge
need=()
command -v curl >/dev/null || need+=(curl)
if [[ $PM == dnf ]]; then
    command -v ar >/dev/null || need+=(binutils)
    command -v dpkg-deb >/dev/null || need+=(dpkg)
    command -v rpmbuild >/dev/null || need+=(rpm-build)
    command -v rpmdev-setuptree >/dev/null || need+=(rpmdevtools)
    if (( ${#need[@]} )); then sudo dnf install -y "${need[@]}"; fi
else
    if (( ${#need[@]} )); then sudo apt-get install -y "${need[@]}"; fi
fi

# Neueste Version im Index suchen
FILE="$(curl -fsS "$BASE/dists/stable/main/binary-amd64/Packages" \
  | grep '^Filename: pool/main/c/claude-desktop/claude-desktop_' | sort -V | tail -n 1 | cut -d' ' -f2)"
[[ -n "$FILE" ]] || { echo "Kein Paket im Index gefunden (Netzwerk?)."; exit 1; }
LATEST="$(basename "$FILE" | sed -E 's/^claude-desktop_(.*)_amd64\.deb$/\1/')"
if [[ $PM == dnf ]]; then
    INST="$(rpm -q --qf '%{VERSION}' claude-desktop 2>/dev/null || true)"
else
    INST="$(dpkg-query -W -f='${Version}' claude-desktop 2>/dev/null || true)"
fi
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

if [[ $PM == dnf ]]; then
    # Bauen (erst danach wird die alte Version angefasst)
    "$HERE/build-rpm.sh" "$DEB"
    RPM="$(ls -1t "$HOME"/rpmbuild/RPMS/x86_64/claude-desktop-"$LATEST"-*.rpm | head -n 1)"
    if [[ "$INST" == "$LATEST" ]]; then
        sudo dnf reinstall -y "$RPM"
    else
        sudo dnf install -y "$RPM"
    fi
    find "$HOME/rpmbuild/RPMS/x86_64" -name 'claude-desktop-*.rpm' ! -name "$(basename "$RPM")" -delete
else
    sudo apt-get install -y --reinstall "$DEB"
fi

xdg-mime default com.anthropic.Claude.desktop x-scheme-handler/claude 2>/dev/null || true

# Alte .deb aufräumen, nur die neueste behalten
find "$DL" -name 'claude-desktop_*.deb' ! -name "$(basename "$DEB")" -delete

if [[ $PM == dnf ]]; then echo "Fertig: $(rpm -q claude-desktop)"
else echo "Fertig: claude-desktop $(dpkg-query -W -f='${Version}' claude-desktop)"; fi
