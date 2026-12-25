#!/usr/bin/env bash
# Claude Manager – Installer · by mordu · https://wiki.mordulab.bid · MIT
set -euo pipefail

SRC="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
DEST="$HOME/.local/share/claude-desktop-rpm"
BIN="$HOME/.local/bin"
APPS="$HOME/.local/share/applications"
ICONS="$HOME/.local/share/icons/hicolor/scalable/apps"
APP_ID="io.github.mordu646.ClaudeManager"
FILES=(build-rpm.sh claude-desktop.spec update.sh uninstall.sh claude-manager.sh claude-manager.py LICENSE)
DEPS=(rpm-build curl binutils python3-gobject gtk4 libadwaita)

B=$'\e[1m'; G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; C=$'\e[36m'; N=$'\e[0m'
step() { echo "${C}==>${N} ${B}$*${N}"; }
ok()   { echo "    ${G}✔${N} $*"; }
warn() { echo "    ${Y}!${N} $*"; }
die()  { echo "    ${R}✘${N} $*"; exit 1; }

echo "${B}"
echo "  ┌──────────────────────────────────────────┐"
echo "  │   Claude Manager – Installer für Fedora  │"
echo "  │   by mordu · wiki.mordulab.bid           │"
echo "  └──────────────────────────────────────────┘${N}"
echo "  Inoffizielles Projekt – nicht von Anthropic."
echo

if [[ "${1:-}" == "--uninstall" ]]; then
    step "Entferne Claude Manager (Claude Desktop bleibt installiert)"
    rm -rf "$DEST" "$BIN/claude-manager" "$APPS/claude-manager.desktop" \
        "$APPS/$APP_ID.desktop" "$ICONS/$APP_ID.svg"
    update-desktop-database "$APPS" 2>/dev/null || true
    ok "Entfernt."; exit 0
fi

step "System prüfen"
[[ $EUID -ne 0 ]] || die "Bitte NICHT als root starten (sudo wird bei Bedarf selbst gefragt)."
grep -q '^ID=fedora' /etc/os-release || warn "Kein Fedora erkannt – weiter auf eigene Gefahr."
[[ "$(uname -m)" == x86_64 ]] || die "Nur x86_64 wird unterstützt."
ok "Fedora $(rpm -E %fedora), $(uname -m)"

step "Abhängigkeiten prüfen"
MISSING=()
for p in "${DEPS[@]}"; do rpm -q "$p" >/dev/null 2>&1 || MISSING+=("$p"); done
if ((${#MISSING[@]})); then
    warn "Fehlt: ${MISSING[*]}"
    sudo dnf install -y "${MISSING[@]}"
fi
ok "Alles vorhanden"

step "Dateien installieren nach $DEST"
mkdir -p "$DEST" "$BIN" "$APPS"
for f in "${FILES[@]}"; do
    [[ -f "$SRC/$f" ]] || die "Datei fehlt im Repo: $f"
    install -m "$([[ $f == *.sh || $f == *.py ]] && echo 755 || echo 644)" "$SRC/$f" "$DEST/$f"
done
ln -sf "$DEST/claude-manager.sh" "$BIN/claude-manager"
ok "${#FILES[@]} Dateien kopiert, Befehl: claude-manager"

step "Menüeintrag anlegen"
rm -f "$APPS/claude-manager.desktop"   # Name bis v1.1
sed "s|^Exec=.*|Exec=$DEST/claude-manager.sh|" "$SRC/packaging/$APP_ID.desktop" > "$APPS/$APP_ID.desktop"
install -Dm644 "$SRC/packaging/claude-manager.svg" "$ICONS/$APP_ID.svg"
update-desktop-database "$APPS" 2>/dev/null || true
ok "Claude Manager erscheint im App-Menü"

echo
echo "${G}${B}Fertig!${N}"
echo "  Starten:      App-Menü → ${B}Claude Manager${N}  oder  ${B}claude-manager${N}"
echo "  Direkt:       $DEST/update.sh   (--force = neu installieren)"
echo "  Entfernen:    ./install.sh --uninstall"
echo "  Hilfe/Wiki:   https://wiki.mordulab.bid"
echo
if ! rpm -q claude-desktop >/dev/null 2>&1; then
    read -rp "Claude Desktop jetzt installieren? [J/n] " a
    [[ "${a,,}" == n* ]] || "$DEST/update.sh"
fi
