# claude-desktop-rpm

**English** | [Deutsch](README.de.md)

Repackages the official **Claude Desktop** `.deb` from Anthropic as an **RPM for Fedora**.

> **Unofficial.** This repo contains only a spec file and a build script. It contains **no**
> Anthropic binaries. Claude Desktop is proprietary software by Anthropic PBC; you have to
> download the `.deb` yourself from <https://claude.ai/download>. This project is not affiliated
> with or endorsed by Anthropic.

## What it does

`build-rpm.sh` extracts `data.tar.*` from the `.deb` and builds an RPM from it with `rpmbuild`.
The Electron binaries are **not rebuilt and not stripped**, they are taken over unchanged.
Debian-specific parts (`postinst` scripts for the apt repo and AppArmor) are left out because
they do nothing on Fedora.

Tested with: Claude Desktop `19.9903.1`, Fedora 45, x86_64 (MacBook with T2 chip).

## Requirements

    sudo dnf install rpm-build rpmdevtools binutils python3 zstd

- the original `claude-desktop_amd64.deb`
- Fedora (x86_64)

## Build and install

    ./build-rpm.sh /path/to/claude-desktop_amd64.deb
    sudo dnf install ~/rpmbuild/RPMS/x86_64/claude-desktop-*.x86_64.rpm

`dnf` pulls in the required Fedora packages (GTK 3, NSS, PipeWire, etc.) automatically. The
warning about skipped OpenPGP checks is normal for a local RPM.

Start it from the application menu ("Claude") or run `claude-desktop` in a terminal.

## No updates, reinstall only

The app is **not updated via dnf**, because there is no repository. For a new version:

1. Download the new `.deb` from <https://claude.ai/download>.
2. Adjust the version in `claude-desktop.spec` (if it is not read from the `.deb` automatically).
3. `./build-rpm.sh /path/to/new.deb`
4. `sudo dnf install ~/rpmbuild/RPMS/x86_64/claude-desktop-<new-version>*.rpm`

`dnf install` on a local RPM with a higher version replaces the old one. For the same version,
use `sudo dnf reinstall <rpm>`. Your settings and logins are kept.

## Uninstall

    ./uninstall.sh

The script removes the package and then asks separately about build leftovers (`~/rpmbuild`)
and user data (folders with "claude" in the name under `~/.config`, `~/.cache`, `~/.local`).
Without the script, `sudo dnf remove claude-desktop` is enough; user data stays in place.
In both cases, `dnf` also removes dependencies that were only installed for Claude
(e.g. `gnome-keyring`), as long as no other package needs them.

## Good to know

- **chrome-sandbox** must be SUID root (`4755`), otherwise Electron will not start. The RPM sets
  this. Check: `ls -l /usr/lib/claude-desktop/chrome-sandbox`
- **Login** goes through `claude://`. Check: `xdg-mime query default x-scheme-handler/claude`
  should return `com.anthropic.Claude.desktop`.
- **Startup message** `Gtk: gtk_widget_get_scale_factor: assertion ... failed` is a harmless
  Electron warning.
- **Blank or flickering window** (e.g. T2 Macs): try `claude-desktop --disable-gpu`.
- **Optional packages** (`bubblewrap`, `qemu-system-x86`, `ovmf`, `virtiofsd`) are recommendations
  of the original package for features like Cowork. The normal app runs without them.
- **No SELinux/AppArmor profile** is shipped. On SELinux denials: `sudo ausearch -m avc -ts recent`.
- **No signature:** the locally built RPM is unsigned. That is fine for personal use.

## License

The script and spec are my own work. Claude Desktop itself belongs to Anthropic PBC and is
subject to their terms. This repo does not distribute the software.
