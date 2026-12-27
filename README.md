<p align="center">
  <img src="packaging/claude-manager.svg" width="96" alt="Claude Manager icon">
</p>

# Claude Manager for Fedora

**Claude Manager** installs, updates and removes **Claude Desktop** on Fedora. It downloads the official `.deb` directly from Anthropic, builds an RPM from it on your computer and installs that with DNF.

🇩🇪 [Deutsche Version](README.de.md) · 📖 [Wiki](https://wiki.mordulab.bid) · 📦 [COPR](https://copr.fedorainfracloud.org/coprs/mordu/claude-manager/)

[![Written in: Python + Shell](https://raw.githubusercontent.com/mordu646/mordu646/main/assets/badges/python-shell-en.svg)](https://github.com/mordu646/claude-desktop-rpm)
[![License: MIT](https://raw.githubusercontent.com/mordu646/mordu646/main/assets/badges/mit-en.svg)](LICENSE)
[![Buy Me a Coffee: mordu](https://raw.githubusercontent.com/mordu646/mordu646/main/assets/badges/buy-me-a-coffee.svg)](https://buymeacoffee.com/mordu)

> **Unofficial community project**, not affiliated with or endorsed by Anthropic. Claude is a trademark of Anthropic.
> This repo and the COPR package contain only the manager, not Claude Desktop itself.

<p align="center">
  <img src="docs/screenshot.png" width="490" alt="Claude Manager showing the installed and the newest version">
</p>

## Install

For Fedora 43, 44, 45 and Rawhide (x86_64):

```bash
sudo dnf copr enable mordu/claude-manager
sudo dnf install claude-manager
```

Then open **Claude Manager** from your app menu and click **Installieren** (Install). A terminal opens and asks for your password when DNF needs it.

## Usage

The app is currently in German only; the table below translates the buttons.

The window shows which version is installed, which one Anthropic currently offers and whether you are up to date. It checks at startup and when you press <kbd>F5</kbd>.

| Button | What it does |
|---|---|
| **Installieren** / **Aktualisieren** (Install / Update) | Gets the newest version if you don't have it yet |
| **Neu installieren** (Reinstall) | Builds and installs the newest version again, for example if something is broken |
| **Deinstallieren** (Uninstall) | Removes Claude Desktop and asks separately about build leftovers and user data |

### Updates

- **Claude Desktop** is updated from Claude Manager. This does not happen automatically, nor through `dnf upgrade`.
- **Claude Manager** itself arrives with your regular system updates (`sudo dnf upgrade`).

Your settings in `~/.config/Claude` are kept when you update.

### In the terminal

```bash
/usr/share/claude-manager/update.sh           # install or update
/usr/share/claude-manager/update.sh --check   # only check
/usr/share/claude-manager/update.sh --force   # reinstall
/usr/share/claude-manager/uninstall.sh        # remove Claude Desktop
```

## Remove

Remove Claude Desktop with **Deinstallieren** in the manager. If you want, the script also deletes your user data; you will have to sign in again afterwards. Claude Code's folders are left alone.

To remove the manager itself:

```bash
sudo dnf remove claude-manager
sudo dnf copr remove mordu/claude-manager
```

Claude Desktop stays installed.

## Troubleshooting

**Claude Manager appears twice in the app menu.** It is installed both from COPR and through `install.sh`. Remove the second copy by running `./install.sh --uninstall` in the cloned folder. The COPR package and Claude Desktop are kept.

**"Kein Terminal gefunden" (no terminal found).** The manager needs Ptyxis (the default in Fedora Workstation) or GNOME Terminal: `sudo dnf install ptyxis`

**Something else?** Please open an [issue](https://github.com/mordu646/claude-desktop-rpm/issues), ideally with the terminal output.

<details>
<summary><b>Without COPR: install straight from the repo</b></summary>

Use either this or COPR, not both.

```bash
git clone https://github.com/mordu646/claude-desktop-rpm.git
cd claude-desktop-rpm
./install.sh
```

The installer adds missing packages and puts the manager in `~/.local/share/claude-desktop-rpm`. You will also find `update.sh` and `uninstall.sh` there.

- **Update the manager:** run `git pull` in the cloned folder, then `./install.sh` again
- **Remove the manager:** `./install.sh --uninstall`

</details>

<details>
<summary><b>What happens behind the scenes</b></summary>

1. `update.sh` reads Anthropic's official APT index and looks up the newest version.
2. The `.deb` is saved to `~/.cache/claude-desktop-rpm`.
3. `build-rpm.sh` unpacks it in a temporary folder and builds an RPM in `~/rpmbuild` with `rpmbuild`.
4. DNF installs the RPM. The old version is left alone until then.
5. Older Claude Desktop `.deb` and `.rpm` files are deleted; the newest ones are kept.

</details>

## License

The scripts are [MIT](LICENSE) licensed © mordu. Claude Desktop is proprietary software by Anthropic, so please don't redistribute the RPM you build.

---
by **mordu** · [wiki.mordulab.bid](https://wiki.mordulab.bid)
