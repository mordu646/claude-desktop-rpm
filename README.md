# Claude Desktop for Fedora (RPM)

Repackages the official **Claude Desktop** `.deb` from Anthropic as an **RPM for Fedora**, plus a small GTK4 app, the **Claude Manager**, to install, update and remove it.

> **Unofficial community project.** Not affiliated with or endorsed by Anthropic.
> Claude is a trademark of Anthropic. This repo contains only build scripts; Claude Desktop is downloaded directly from Anthropic.

🇩🇪 [Deutsche Version](README.de.md) · 📖 [Wiki](https://wiki.mordulab.bid)

![Claude Manager](docs/screenshot.png)

## What it does

1. Checks Anthropic's official APT index for the newest version
2. Downloads the `.deb` and repackages it as an RPM with `rpmbuild`
3. Installs or upgrades it with `dnf` (your data in `~/.config/Claude` is kept)
4. Cleans up old `.deb`/`.rpm` files

## Install

~~~bash
git clone https://github.com/mordu646/claude-desktop-rpm.git
cd claude-desktop-rpm
./install.sh
~~~

The installer checks dependencies, copies the scripts to `~/.local/share/claude-desktop-rpm`,
adds **Claude Manager** to your app menu and the `claude-manager` command.

## Usage

| Action | Manager | Terminal |
|---|---|---|
| Install / update | *Update* | `~/.local/share/claude-desktop-rpm/update.sh` |
| Only check for a new version | *Status* | `update.sh --check` |
| Force reinstall | *Reinstall* | `update.sh --force` |
| Uninstall Claude Desktop | *Uninstall* | `uninstall.sh` |
| Remove the manager | – | `./install.sh --uninstall` |

## Requirements

Fedora (x86_64), `rpm-build`, `curl`, `binutils`, `python3-gobject`, `gtk4`, `libadwaita`. The installer installs missing packages.

## License

Scripts: [MIT](LICENSE) © mordu. Claude Desktop itself is proprietary software by Anthropic.


## Install via COPR (Fedora)

```bash
sudo dnf copr enable mordu/claude-manager
sudo dnf install claude-manager
```

The COPR package contains only the manager. Claude Desktop itself is fetched directly from Anthropic.
Project: https://copr.fedorainfracloud.org/coprs/mordu/claude-manager/

---
by **mordu** · [wiki.mordulab.bid](https://wiki.mordulab.bid)
