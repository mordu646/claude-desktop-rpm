#!/usr/bin/env bash
# Baut ein RPM aus der offiziellen claude-desktop .deb
set -euo pipefail
DEB="${1:-$HOME/Downloads/claude-desktop_amd64.deb}"
[ -f "$DEB" ] || { echo "Nicht gefunden: $DEB"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
# Nicht in $HERE bauen: beim COPR-Paket ist das /usr/share/claude-manager (gehört root).
# /var/tmp statt /tmp, weil /tmp unter Fedora im Arbeitsspeicher liegt.
WORK="$(mktemp -d "${TMPDIR:-/var/tmp}/claude-desktop-rpm.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/payload"
cd "$WORK"
ar x "$DEB"
tar xf data.tar.* -C payload
VER="$(dpkg-deb -f "$DEB" Version)"
echo "Version: $VER"
rpmdev-setuptree
tar -C payload -cf ~/rpmbuild/SOURCES/claude-desktop-payload.tar usr
rpmbuild -bb --define "pkgver $VER" "$HERE/claude-desktop.spec"
echo; echo "Fertig:"; ls -1 ~/rpmbuild/RPMS/x86_64/claude-desktop-*.rpm
