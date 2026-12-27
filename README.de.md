<p align="center">
  <img src="packaging/claude-manager.svg" width="96" alt="Icon des Claude Managers">
</p>

# Claude Manager für Fedora

Der **Claude Manager** installiert, aktualisiert und entfernt **Claude Desktop** unter Fedora. Er lädt das offizielle `.deb` direkt von Anthropic, baut daraus auf deinem Rechner ein RPM und installiert es mit DNF.

🇬🇧 [English version](README.md) · 📖 [Wiki](https://wiki.mordulab.bid) · 📦 [COPR](https://copr.fedorainfracloud.org/coprs/mordu/claude-manager/)

[![Geschrieben in: Python + Shell](https://raw.githubusercontent.com/mordu646/mordu646/main/assets/badges/python-shell-de.svg)](https://github.com/mordu646/claude-desktop-rpm)
[![Lizenz: MIT](https://raw.githubusercontent.com/mordu646/mordu646/main/assets/badges/mit-de.svg)](LICENSE)
[![Buy Me a Coffee: mordu](https://raw.githubusercontent.com/mordu646/mordu646/main/assets/badges/buy-me-a-coffee.svg)](https://buymeacoffee.com/mordu)

> **Inoffizielles Community-Projekt**, nicht von Anthropic. Claude ist eine Marke von Anthropic.
> Repo und COPR-Paket enthalten nur den Manager, nicht Claude Desktop selbst.

<p align="center">
  <img src="docs/screenshot.png" width="490" alt="Claude Manager mit installierter und neuester Version">
</p>

## Installation

Für Fedora 43, 44, 45 und Rawhide (x86_64):

```bash
sudo dnf copr enable mordu/claude-manager
sudo dnf install claude-manager
```

Öffne danach **Claude Manager** im App-Menü und klicke auf **Installieren**. Es öffnet sich ein Terminal, das dich nach deinem Passwort fragt, sobald DNF es braucht.

## Benutzung

Das Fenster zeigt, welche Version installiert ist, welche Anthropic gerade anbietet und ob du aktuell bist. Geprüft wird beim Start und mit <kbd>F5</kbd>.

| Schaltfläche | Was passiert |
|---|---|
| **Installieren** / **Aktualisieren** | Holt die neueste Version, falls du sie noch nicht hast |
| **Neu installieren** | Baut und installiert die neueste Version noch einmal, z. B. wenn etwas klemmt |
| **Deinstallieren** | Entfernt Claude Desktop und fragt einzeln nach Build-Resten und Benutzerdaten |

### Updates

- **Claude Desktop** aktualisierst du im Claude Manager. Das passiert nicht automatisch und auch nicht über `dnf upgrade`.
- **Der Claude Manager** selbst kommt mit den normalen Systemupdates (`sudo dnf upgrade`).

Deine Einstellungen in `~/.config/Claude` bleiben bei Updates erhalten.

### Im Terminal

```bash
/usr/share/claude-manager/update.sh           # installieren oder aktualisieren
/usr/share/claude-manager/update.sh --check   # nur prüfen
/usr/share/claude-manager/update.sh --force   # neu installieren
/usr/share/claude-manager/uninstall.sh        # Claude Desktop entfernen
```

## Entfernen

Claude Desktop entfernst du im Manager mit **Deinstallieren**. Auf Wunsch löscht das Skript auch deine Benutzerdaten, danach musst du dich neu anmelden. Die Ordner von Claude Code bleiben unberührt.

Den Manager selbst entfernst du so:

```bash
sudo dnf remove claude-manager
sudo dnf copr remove mordu/claude-manager
```

Claude Desktop bleibt dabei installiert.

## Hilfe bei Problemen

**Claude Manager steht doppelt im App-Menü.** Dann ist er einmal über COPR und einmal über `install.sh` installiert. Entferne die zweite Kopie im geklonten Ordner mit `./install.sh --uninstall`. Das COPR-Paket und Claude Desktop bleiben erhalten.

**„Kein Terminal gefunden“.** Der Manager braucht Ptyxis (Standard in Fedora Workstation) oder GNOME Terminal: `sudo dnf install ptyxis`

**Etwas anderes?** Melde es gern als [Issue](https://github.com/mordu646/claude-desktop-rpm/issues), am besten mit der Ausgabe aus dem Terminal.

<details>
<summary><b>Ohne COPR: direkt aus dem Repo installieren</b></summary>

Nutze entweder diesen Weg oder COPR, nicht beides.

```bash
git clone https://github.com/mordu646/claude-desktop-rpm.git
cd claude-desktop-rpm
./install.sh
```

Der Installer ergänzt fehlende Pakete und legt den Manager unter `~/.local/share/claude-desktop-rpm` ab. Dort liegen dann auch `update.sh` und `uninstall.sh`.

- **Manager aktualisieren:** im geklonten Ordner `git pull` und danach wieder `./install.sh`
- **Manager entfernen:** `./install.sh --uninstall`

</details>

<details>
<summary><b>Was im Hintergrund passiert</b></summary>

1. `update.sh` liest den offiziellen APT-Index von Anthropic und sucht die neueste Version.
2. Das `.deb` landet in `~/.cache/claude-desktop-rpm`.
3. `build-rpm.sh` entpackt es in einem temporären Ordner und baut mit `rpmbuild` ein RPM in `~/rpmbuild`.
4. DNF installiert das RPM. Bis dahin bleibt die alte Version unangetastet.
5. Ältere `.deb`- und `.rpm`-Dateien von Claude Desktop werden gelöscht, die neuesten bleiben liegen.

</details>

## Lizenz

Die Skripte stehen unter der [MIT-Lizenz](LICENSE) © mordu. Claude Desktop ist proprietäre Software von Anthropic. Gib das gebaute RPM deshalb bitte nicht weiter.

---
by **mordu** · [wiki.mordulab.bid](https://wiki.mordulab.bid)
