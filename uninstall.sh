#!/usr/bin/env bash
# Entfernt Claude Desktop (RPM) und fragt optional nach Build-Resten und Benutzerdaten.
set -u

ask() { read -r -p "$1 [j/N] " a; [[ "$a" =~ ^[jJyY]$ ]]; }

echo "== Claude Desktop deinstallieren =="

# 1. Paket
if command -v rpm >/dev/null; then
    is_inst() { rpm -q claude-desktop >/dev/null 2>&1; }
    show_inst() { rpm -q claude-desktop; }
    do_remove() { sudo dnf remove claude-desktop; }
else
    is_inst() { dpkg-query -W claude-desktop >/dev/null 2>&1; }
    show_inst() { dpkg-query -W claude-desktop; }
    do_remove() { sudo apt-get remove claude-desktop; }
fi
if is_inst; then
    echo "Installiert: $(show_inst)"
    if ask "Paket claude-desktop entfernen?"; then
        do_remove || { echo "Entfernen fehlgeschlagen."; exit 1; }
    else
        echo "Abgebrochen."; exit 0
    fi
else
    echo "Paket claude-desktop ist nicht installiert."
fi

# 2. Build-Reste
echo
echo "Build-Reste:"
shopt -s nullglob
rpms=( "$HOME"/rpmbuild/RPMS/x86_64/claude-desktop-*.rpm "$HOME"/rpmbuild/SRPMS/claude-desktop-*.rpm )
builds=( "$HOME"/rpmbuild/BUILD/claude-desktop-* )
leftovers=( "${rpms[@]}" "${builds[@]}" )
if (( ${#leftovers[@]} )); then
    printf '  %s\n' "${leftovers[@]}"
    if ask "Diese Build-Reste löschen?"; then
        rm -rf -- "${leftovers[@]}"
        echo "Gelöscht."
    fi
else
    echo "  keine gefunden."
fi

# 3. Benutzerdaten (enthalten Login, Chats-Cache, Einstellungen)
# Nur feste Namen, kein *claude*: sonst wären auch Claude Code (~/.local/share/claude,
# ~/.cache/claude-cli-nodejs, ...) und der Claude Manager selbst dabei.
echo
echo "Benutzerdaten:"
data=()
for base in "$HOME/.config" "$HOME/.cache" "$HOME/.local/share" "$HOME/.local/state"; do
    for name in Claude Claude-3p claude-desktop com.anthropic.Claude; do
        [[ -e "$base/$name" ]] && data+=( "$base/$name" )
    done
done
[[ -e "$HOME/.cache/claude-desktop-rpm" ]] && data+=( "$HOME/.cache/claude-desktop-rpm" )   # geladene .deb
if (( ${#data[@]} )); then
    printf '  %s\n' "${data[@]}"
    echo "ACHTUNG: Danach musst du dich neu anmelden."
    if ask "Diese Ordner endgültig löschen?"; then
        rm -rf -- "${data[@]}"
        echo "Gelöscht."
    fi
else
    echo "  keine gefunden."
fi

# 4. Kontrolle
echo
echo "== Kontrolle =="
command -v claude-desktop >/dev/null && echo "WARNUNG: claude-desktop noch im PATH" || echo "claude-desktop: entfernt"
[[ -e /usr/share/applications/com.anthropic.Claude.desktop ]] && echo "WARNUNG: .desktop-Datei noch vorhanden" || echo "Menüeintrag: entfernt"
echo "Fertig."
