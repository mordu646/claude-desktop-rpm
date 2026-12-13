# claude-desktop-rpm

[English](README.md) | **Deutsch**

Repackaging des offiziellen **Claude Desktop** `.deb` von Anthropic als **RPM für Fedora**.

> **Inoffiziell.** Dieses Repo enthält nur eine Spec-Datei und ein Build-Skript. Es enthält **keine**
> Anthropic-Binärdateien. Claude Desktop ist proprietäre Software von Anthropic PBC; die `.deb`
> musst du selbst von <https://claude.ai/download> laden. Dieses Projekt steht in keiner Verbindung
> zu Anthropic und wird nicht von Anthropic unterstützt.

## Was es macht

`build-rpm.sh` entpackt die `data.tar.*` aus der `.deb` und baut daraus mit `rpmbuild` ein RPM.
Die Electron-Binärdateien werden **nicht neu gebaut und nicht gestrippt**, sondern unverändert
übernommen. Debian-spezifische Teile (`postinst`-Skripte für apt-Repo und AppArmor) werden
weggelassen, weil sie unter Fedora nichts tun.

Getestet mit: Claude Desktop `19.9903.1`, Fedora 45, x86_64 (MacBook mit T2-Chip).

## Voraussetzungen

    sudo dnf install rpm-build rpmdevtools binutils python3 zstd

- die originale `claude-desktop_amd64.deb`
- Fedora (x86_64)

## Bauen und installieren

    ./build-rpm.sh /pfad/zu/claude-desktop_amd64.deb
    sudo dnf install ~/rpmbuild/RPMS/x86_64/claude-desktop-*.x86_64.rpm

`dnf` zieht die benötigten Fedora-Pakete (GTK 3, NSS, PipeWire usw.) automatisch nach. Die
Warnung über übersprungene OpenPGP-Prüfung ist bei einem lokalen RPM normal.

Starten: im Anwendungsmenü "Claude" oder im Terminal `claude-desktop`.

## Updates gibt es nicht, nur Neuinstallation

Die App wird **nicht über dnf aktualisiert**, weil es kein Repository gibt. Für eine neue Version:

1. Neue `.deb` von <https://claude.ai/download> laden.
2. Version in `claude-desktop.spec` anpassen (falls nicht automatisch aus der `.deb` gelesen).
3. `./build-rpm.sh /pfad/zur/neuen.deb`
4. `sudo dnf install ~/rpmbuild/RPMS/x86_64/claude-desktop-<neue-version>*.rpm`

`dnf install` auf ein lokales RPM mit höherer Version ersetzt die alte. Bei gleicher Version
hilft `sudo dnf reinstall <rpm>`. Deine Einstellungen und Logins bleiben dabei erhalten.

## Deinstallieren

    ./uninstall.sh

Das Skript entfernt das Paket und fragt danach einzeln nach Build-Resten (`~/rpmbuild`) und
Benutzerdaten (Ordner mit "claude" im Namen unter `~/.config`, `~/.cache`, `~/.local`).
Ohne Skript genügt `sudo dnf remove claude-desktop`. Benutzerdaten bleiben dann liegen.

In beiden Fällen entfernt `dnf` auch Abhängigkeiten, die nur für Claude installiert wurden
(z. B. `gnome-keyring`), sofern sie kein anderes Paket braucht.

## Gut zu wissen

- **chrome-sandbox** muss SUID-root (`4755`) sein, sonst startet Electron nicht. Das RPM setzt das.
  Prüfen: `ls -l /usr/lib/claude-desktop/chrome-sandbox`
- **Login** läuft über `claude://`. Prüfen: `xdg-mime query default x-scheme-handler/claude`
  sollte `com.anthropic.Claude.desktop` liefern.
- **Meldung beim Start** `Gtk: gtk_widget_get_scale_factor: assertion ... failed` ist eine
  harmlose Electron-Warnung.
- **Leeres oder flackerndes Fenster** (z. B. T2-Macs): `claude-desktop --disable-gpu` probieren.
- **Optionale Pakete** (`bubblewrap`, `qemu-system-x86`, `ovmf`, `virtiofsd`) sind Empfehlungen
  des Originalpakets für Funktionen wie Cowork. Ohne sie läuft die normale App trotzdem.
- **Kein SELinux-/AppArmor-Profil** mitgeliefert. Bei SELinux-Meldungen: `sudo ausearch -m avc -ts recent`.
- **Keine Signatur:** Das lokal gebaute RPM ist nicht signiert. Das ist für den Eigengebrauch okay.

## Lizenz

Skript und Spec sind meine eigene Arbeit. Claude Desktop selbst gehört Anthropic PBC und unterliegt
deren Bedingungen. Dieses Repo verteilt die Software nicht.
