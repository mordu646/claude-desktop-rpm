#!/usr/bin/env bash
# Builds claude-manager_<ver>_all.deb (manager only, no proprietary files)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
VER="$(grep -m1 '^VERSION' "$HERE/claude-manager.py" | cut -d'"' -f2)"
PKG="$HERE/build/deb/claude-manager_${VER}_all"
rm -rf "$PKG" && mkdir -p "$PKG/DEBIAN" "$PKG/usr/lib/claude-manager" \
  "$PKG/usr/bin" "$PKG/usr/share/applications"
install -m755 "$HERE/claude-manager.py" "$HERE/claude-manager.sh" \
  "$HERE/update.sh" "$HERE/uninstall.sh" "$PKG/usr/lib/claude-manager/"
ln -s /usr/lib/claude-manager/claude-manager.sh "$PKG/usr/bin/claude-manager"
cat > "$PKG/usr/share/applications/claude-manager.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Claude Manager
Comment=Manage Claude Desktop
Exec=claude-manager
Icon=claude-desktop
Categories=Utility;
EOF
cat > "$PKG/DEBIAN/control" <<EOF
Package: claude-manager
Version: $VER
Architecture: all
Maintainer: mordu <https://wiki.mordulab.bid>
Depends: python3, python3-gi, gir1.2-gtk-4.0, gir1.2-adw-1
Description: GTK4 manager for Claude Desktop (unofficial)
 Install, update and remove Claude Desktop. Not affiliated with Anthropic.
EOF
dpkg-deb --build --root-owner-group "$PKG" "$HERE/build/"
ls -1 "$HERE"/build/claude-manager_*.deb
