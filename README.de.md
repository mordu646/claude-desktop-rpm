# Claude Desktop für Fedora (RPM)

Verpackt das offizielle **Claude Desktop** `.deb` von Anthropic als **RPM für Fedora**. Dazu gibt es eine kleine GTK4-App, den **Claude Manager**, zum Installieren, Aktualisieren und Entfernen.

> **Inoffizielles Community-Projekt.** Keine Verbindung zu Anthropic.
> Claude ist eine Marke von Anthropic. Dieses Repo enthält nur Build-Skripte; Claude Desktop wird direkt von Anthropic geladen.

🇬🇧 [English version](README.md) · 📖 [Wiki](https://wiki.mordulab.bid)

![Claude Manager](docs/screenshot.png)

## Was es macht

1. Prüft den offiziellen APT-Index von Anthropic auf die neueste Version
2. Lädt die `.deb` und baut daraus mit `rpmbuild` ein RPM
3. Installiert oder aktualisiert es per `dnf` (deine Daten in `~/.config/Claude` bleiben erhalten)
4. Räumt alte `.deb`- und `.rpm`-Dateien auf

## Installation

~~~bash
git clone https://github.com/mordu646/claude-desktop-rpm.git
cd claude-desktop-rpm
./install.sh
~~~

Der Installer prüft die Abhängigkeiten, kopiert die Skripte nach `~/.local/share/claude-desktop-rpm`
und legt **Claude Manager** im App-Menü sowie den Befehl `claude-manager` an.

## Benutzung

| Aktion | Manager | Terminal |
|---|---|---|
| Installieren / aktualisieren | *Aktualisieren* | `~/.local/share/claude-desktop-rpm/update.sh` |
| Nur auf neue Version prüfen | *Status* | `update.sh --check` |
| Neu installieren erzwingen | *Neu installieren* | `update.sh --force` |
| Claude Desktop entfernen | *Deinstallieren* | `uninstall.sh` |
| Manager entfernen | – | `./install.sh --uninstall` |

## Voraussetzungen

Fedora (x86_64), `rpm-build`, `curl`, `binutils`, `python3-gobject`, `gtk4`, `libadwaita`. Fehlende Pakete installiert der Installer.

## Lizenz

Skripte: [MIT](LICENSE) © mordu. Claude Desktop selbst ist proprietäre Software von Anthropic.


## Installation über COPR (Fedora)

```bash
sudo dnf copr enable mordu/claude-manager
sudo dnf install claude-manager
```

Das COPR-Paket enthält nur den Manager. Claude Desktop selbst wird direkt von Anthropic geladen.
Projekt: https://copr.fedorainfracloud.org/coprs/mordu/claude-manager/

---
by **mordu** · [wiki.mordulab.bid](https://wiki.mordulab.bid)
