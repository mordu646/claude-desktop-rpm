# Electron-Binaries nicht strippen, keine Debuginfo, keine Auto-Abhängigkeiten
%global debug_package %{nil}
%global __strip /bin/true
%global _build_id_links none
AutoReqProv: no

Name:           claude-desktop
Version:        %{?pkgver}%{!?pkgver:0}
Release:        1%{?dist}
Summary:        Claude Desktop (repackaged from the official .deb)
License:        Proprietary
URL:            https://claude.ai
ExclusiveArch:  x86_64
Source0:        claude-desktop-payload.tar

Requires:       gtk3, libnotify, nss, xdg-utils, at-spi2-core, libdrm, mesa-libgbm
Requires:       libxcb, libsecret, libXtst, libuuid, pipewire-libs
Requires:       xdg-desktop-portal, glib2
Recommends:     xdg-desktop-portal-gtk, libayatana-appindicator-gtk3, bubblewrap
Recommends:     socat, openssh-clients, qemu-system-x86, edk2-ovmf
Recommends:     gnome-keyring

%description
Unofficial repackaging of Anthropic's official claude-desktop .deb for Fedora.
No automatic updates; rebuild when a new .deb is released.

%prep
%setup -q -c -n %{name}-%{version}

%install
mkdir -p %{buildroot}
cp -a usr %{buildroot}/

# GNOME-Shell-Suchprovider (macht das postinst der .deb)
SP=%{buildroot}/usr/lib/claude-desktop/resources/gnome-search-provider
install -Dm644 $SP/com.anthropic.Claude.search-provider.ini \
  %{buildroot}/usr/share/gnome-shell/search-providers/com.anthropic.Claude.search-provider.ini
install -Dm644 $SP/com.anthropic.Claude.SearchProvider.service \
  %{buildroot}/usr/share/dbus-1/services/com.anthropic.Claude.SearchProvider.service

# MIME-Typen
install -Dm644 %{buildroot}/usr/lib/claude-desktop/resources/linux-mime/com.anthropic.Claude.xml \
  %{buildroot}/usr/share/mime/packages/com.anthropic.Claude.xml

chmod 4755 %{buildroot}/usr/lib/claude-desktop/chrome-sandbox

# Debian-spezifisches entfernen
rm -rf %{buildroot}/usr/share/lintian

%post
/usr/bin/update-mime-database /usr/share/mime >/dev/null 2>&1 || :
/usr/bin/update-desktop-database -q /usr/share/applications >/dev/null 2>&1 || :
/usr/bin/gtk-update-icon-cache -q /usr/share/icons/hicolor >/dev/null 2>&1 || :

%postun
/usr/bin/update-mime-database /usr/share/mime >/dev/null 2>&1 || :
/usr/bin/update-desktop-database -q /usr/share/applications >/dev/null 2>&1 || :
/usr/bin/gtk-update-icon-cache -q /usr/share/icons/hicolor >/dev/null 2>&1 || :

%files
/usr/bin/claude-desktop
/usr/lib/claude-desktop
/usr/share/applications/com.anthropic.Claude.desktop
/usr/share/icons/hicolor/*/apps/claude-desktop.png
/usr/share/pixmaps/claude-desktop.png
/usr/share/doc/claude-desktop
/usr/share/gnome-shell/search-providers/com.anthropic.Claude.search-provider.ini
/usr/share/dbus-1/services/com.anthropic.Claude.SearchProvider.service
/usr/share/mime/packages/com.anthropic.Claude.xml

%changelog
* Sun Dec 13 2026 mordu - 19.9903.1-1
- Repackaged from upstream .deb
