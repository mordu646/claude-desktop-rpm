#!/usr/bin/env bash
# Grafischer Manager: Installieren/Aktualisieren/Deinstallieren
HERE="$(cd "$(dirname "$0")" && pwd)"
if command -v ptyxis >/dev/null; then TERM_CMD=(ptyxis --); 
elif command -v gnome-terminal >/dev/null; then TERM_CMD=(gnome-terminal --wait --);
else zenity --error --text="Kein Terminal gefunden (ptyxis/gnome-terminal)."; exit 1; fi
run() { "${TERM_CMD[@]}" bash -c "$1; echo; read -rp 'Enter zum Schliessen...'"; }
while true; do
    if rpm -q claude-desktop >/dev/null 2>&1; then
        STATE="Installiert: $(rpm -q claude-desktop)"
        A="Aktualisieren (prüft auf neue Version)"
    else
        STATE="Claude Desktop ist nicht installiert"
        A="Installieren"
    fi
    C="$(zenity --list --title="Claude Manager" --text="<b>$STATE</b>\n\nWas möchtest du tun?" \
        --column=Aktion --column=Beschreibung --hide-column=1 --print-column=1 --hide-header \
        --width=520 --height=380 --ok-label="Ausführen" --cancel-label="Beenden" \
        update "$A" force "Neu installieren (erzwingen)" uninstall "Deinstallieren")" || exit 0
    case "$C" in
        update)    run "'$HERE/update.sh'" ;;
        force)     run "'$HERE/update.sh' --force" ;;
        uninstall) run "'$HERE/uninstall.sh'" ;;
    esac
done
