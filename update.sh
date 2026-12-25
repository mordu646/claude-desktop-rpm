#!/usr/bin/env bash
# Installiert oder aktualisiert Claude Desktop (Fedora: .deb -> RPM bauen; Debian/Ubuntu: .deb direkt).
# Aufruf: ./update.sh [--force | --check]
#   --check  prüft nur und gibt "<status> <installiert> <neueste>" aus
#            (Status: missing, update, current)
set -euo pipefail

BASE="https://downloads.claude.ai/claude-desktop/apt/stable"
HERE="$(cd "$(dirname "$0")" && pwd)"
DL="${XDG_CACHE_HOME:-$HOME/.cache}/claude-desktop-rpm"
MODE="${1:-}"
case "$MODE" in ""|--force|--check) ;; *) echo "Aufruf: $0 [--force | --check]" >&2; exit 2 ;; esac

die() { echo "Fehler: $*" >&2; exit 1; }

[[ "$(uname -m)" == "x86_64" ]] || die "Nur x86_64 wird unterstützt."

# Paketsystem erkennen
if command -v dnf >/dev/null; then PM=dnf
elif command -v apt-get >/dev/null; then PM=apt
else die "Weder dnf noch apt gefunden."; fi

# Neueste Version im Index suchen
if ! command -v curl >/dev/null; then
    [[ "$MODE" != "--check" ]] || die "curl fehlt."
    if [[ $PM == dnf ]]; then sudo dnf install -y curl; else sudo apt-get install -y curl; fi
fi
INDEX="$(curl -fsS --max-time 30 "$BASE/dists/stable/main/binary-amd64/Packages")" \
    || die "Paketindex von Anthropic nicht erreichbar."
FILE="$(grep '^Filename: pool/main/c/claude-desktop/claude-desktop_' <<<"$INDEX" \
    | sort -V | tail -n 1 | cut -d' ' -f2 || true)"
[[ -n "$FILE" ]] || die "Kein Paket im Index gefunden."
LATEST="$(basename "$FILE" | sed -E 's/^claude-desktop_(.*)_amd64\.deb$/\1/')"
if [[ $PM == dnf ]]; then
    INST="$(rpm -q --qf '%{VERSION}' claude-desktop 2>/dev/null)" || INST=""
else
    INST="$(dpkg-query -W -f='${Version}' claude-desktop 2>/dev/null)" || INST=""
fi

if [[ -z "$INST" ]]; then STATE=missing
elif [[ "$INST" != "$LATEST" && "$(printf '%s\n' "$INST" "$LATEST" | sort -V | tail -n 1)" == "$LATEST" ]]; then STATE=update
else STATE=current; fi

if [[ "$MODE" == "--check" ]]; then echo "$STATE ${INST:--} $LATEST"; exit 0; fi

echo "Installiert: ${INST:-nichts}   Neueste: $LATEST"
if [[ $STATE == current && "$MODE" != "--force" ]]; then echo "Bereits aktuell."; exit 0; fi

# Werkzeuge
need=()
if [[ $PM == dnf ]]; then
    command -v ar >/dev/null || need+=(binutils)
    command -v dpkg-deb >/dev/null || need+=(dpkg)
    command -v rpmbuild >/dev/null || need+=(rpm-build)
    command -v rpmdev-setuptree >/dev/null || need+=(rpmdevtools)
    if (( ${#need[@]} )); then sudo dnf install -y "${need[@]}"; fi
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
