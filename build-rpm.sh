#!/usr/bin/env bash
# Baut ein RPM aus der offiziellen claude-desktop .deb
set -euo pipefail
DEB="${1:-$HOME/Downloads/claude-desktop_amd64.deb}"
[ -f "$DEB" ] || { echo "Nicht gefunden: $DEB"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$HERE/build"
rm -rf "$WORK" && mkdir -p "$WORK/payload"
cd "$WORK"
ar x "$DEB"
tar xf data.tar.* -C payload
VER="$(dpkg-deb -f "$DEB" Version)"
echo "Version: $VER"
rpmdev-setuptree
tar -C payload -cf ~/rpmbuild/SOURCES/claude-desktop-payload.tar usr
rpmbuild -bb --define "pkgver $VER" "$HERE/claude-desktop.spec"
echo; echo "Fertig:"; ls -1 ~/rpmbuild/RPMS/x86_64/claude-desktop-*.rpm
