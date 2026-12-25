%global app_id io.github.mordu646.ClaudeManager

Name:           claude-manager
Version:        1.3.1
Release:        1%{?dist}
Summary:        GTK4 application to install and update Claude Desktop on Fedora
License:        MIT
URL:            https://github.com/mordu646/claude-desktop-rpm
Source0:        https://github.com/mordu646/claude-desktop-rpm/archive/refs/tags/v%{version}.tar.gz
BuildArch:      noarch

BuildRequires:  desktop-file-utils
BuildRequires:  libappstream-glib

Requires:       python3
Requires:       python3-gobject
Requires:       gtk4
Requires:       libadwaita
Requires:       hicolor-icon-theme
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
install -Dpm 0644 packaging/%{app_id}.desktop \
    %{buildroot}%{_datadir}/applications/%{app_id}.desktop
install -Dpm 0644 packaging/%{app_id}.metainfo.xml \
    %{buildroot}%{_metainfodir}/%{app_id}.metainfo.xml
install -Dpm 0644 packaging/claude-manager.svg \
    %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/%{app_id}.svg

%check
desktop-file-validate %{buildroot}%{_datadir}/applications/%{app_id}.desktop
appstream-util validate-relax --nonet %{buildroot}%{_metainfodir}/%{app_id}.metainfo.xml

%files
%{_bindir}/claude-manager
%{_datadir}/claude-manager/
%{_datadir}/applications/%{app_id}.desktop
%{_metainfodir}/%{app_id}.metainfo.xml
%{_datadir}/icons/hicolor/scalable/apps/%{app_id}.svg
%license %{_datadir}/claude-manager/LICENSE

%changelog
* Fri Dec 25 2026 mordu <https://wiki.mordulab.bid> - 1.3.1-1
- Only offer Claude Desktop's own folders for deletion when uninstalling,
  no longer those of Claude Code or Claude Manager.
- Fix a false warning about a remaining menu entry after uninstalling.

* Fri Dec 25 2026 mordu <https://wiki.mordulab.bid> - 1.3-1
- Show the newest available version and whether Claude Desktop is up to date.
- Fix the missing status icon with current Adwaita icon themes.

* Fri Dec 25 2026 mordu <https://wiki.mordulab.bid> - 1.2.1-1
- Build Claude Desktop in a temporary directory instead of /usr/share/claude-manager,
  which is not writable for regular users.

* Fri Dec 25 2026 mordu <https://wiki.mordulab.bid> - 1.2-1
- Add AppStream metainfo and a dedicated application icon.
- Rename the desktop file to match the application ID.
- Validate desktop file and metainfo in %%check.

* Sat Dec 19 2026 mordu <https://wiki.mordulab.bid> - 1.1-1
- Package Claude Manager for Fedora as a noarch RPM.
