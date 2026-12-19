Name:           claude-manager
Version:        1.1
Release:        1%{?dist}
Summary:        GTK4 application to install and update Claude Desktop on Fedora
License:        MIT
URL:            https://github.com/mordu646/claude-desktop-rpm
Source0:        https://github.com/mordu646/claude-desktop-rpm/archive/refs/tags/v%{version}.tar.gz
BuildArch:      noarch

Requires:       python3
Requires:       python3-gobject
Requires:       gtk4
Requires:       libadwaita
Requires:       curl
Requires:       rpm-build
Requires:       rpmdevtools
Requires:       binutils
Requires:       dpkg

%description
Claude Manager is an unofficial GTK4/libadwaita graphical frontend for
installing, updating, and removing Claude Desktop on Fedora. It retrieves
Claude Desktop directly from Anthropic's official Debian package repository
and builds a local RPM; this package does not redistribute Claude Desktop.

%prep
%autosetup -n claude-desktop-rpm-%{version}

%build
# The application consists of interpreted Python and shell scripts.

%install
install -d %{buildroot}%{_datadir}/claude-manager
install -pm 0755 claude-manager.py claude-manager.sh update.sh uninstall.sh build-rpm.sh \
    %{buildroot}%{_datadir}/claude-manager/
install -pm 0644 claude-desktop.spec LICENSE \
    %{buildroot}%{_datadir}/claude-manager/
install -d %{buildroot}%{_bindir}
cat > %{buildroot}%{_bindir}/claude-manager <<'WRAPPER'
#!/bin/sh
exec /usr/share/claude-manager/claude-manager.sh "$@"
WRAPPER
chmod 0755 %{buildroot}%{_bindir}/claude-manager
install -d %{buildroot}%{_datadir}/applications
cat > %{buildroot}%{_datadir}/applications/claude-manager.desktop <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Claude Manager
Comment=Claude Desktop für Fedora installieren, aktualisieren und entfernen
Exec=claude-manager
Icon=claude-desktop
Terminal=false
Categories=System;Utility;
Keywords=claude;anthropic;update;rpm;
DESKTOP

%files
%{_bindir}/claude-manager
%{_datadir}/claude-manager/
%{_datadir}/applications/claude-manager.desktop
%license %{_datadir}/claude-manager/LICENSE

%changelog
* Sat Dec 19 2026 mordu <https://wiki.mordulab.bid> - 1.1-1
- Package Claude Manager for Fedora as a noarch RPM.
