#!/usr/bin/env python3
# Claude Manager – Claude Desktop (inoffizielles RPM) für Fedora
# by mordu · https://wiki.mordulab.bid · Lizenz: MIT
import os, re, shlex, shutil, subprocess, sys
import gi
gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw, Gio, GLib, Gtk

HERE = os.path.dirname(os.path.realpath(__file__))
VERSION = "1.3.1"
APP_ID = "io.github.mordu646.ClaudeManager"
WIKI = "https://wiki.mordulab.bid"
REPO = "https://github.com/mordu646/claude-desktop-rpm"


def installed():
    """Installierte Version von Claude Desktop oder None."""
    if shutil.which("rpm"):
        r = subprocess.run(["rpm", "-q", "--qf", "%{VERSION}", "claude-desktop"],
                           capture_output=True, text=True)
        return r.stdout.strip() if r.returncode == 0 else None
    if shutil.which("dpkg-query"):
        r = subprocess.run(["dpkg-query", "-W", "-f=${Version}", "claude-desktop"],
                           capture_output=True, text=True)
        return r.stdout.strip() if r.returncode == 0 and r.stdout.strip() else None
    return None


def run_in_terminal(cmd):
    inner = f"{cmd}; echo; read -rp 'Enter zum Schliessen...'"
    if shutil.which("ptyxis"):
        argv = ["ptyxis", "--", "bash", "-c", inner]
    elif shutil.which("gnome-terminal"):
        argv = ["gnome-terminal", "--", "bash", "-c", inner]
    else:
        return False
    subprocess.Popen(argv)
    return True


class Window(Adw.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title="Claude Manager",
                         default_width=500, default_height=560)
        self.pkg = None        # installierte Version
        self.latest = None     # neueste Version laut Anthropic
        self.checking = False

        # ── Kopfleiste mit ☰-Menü ──
        menu = Gio.Menu()
        menu.append("Nach Updates suchen", "app.refresh")
        links = Gio.Menu()
        links.append("Wiki öffnen", "app.wiki")
        links.append("Projekt auf GitHub", "app.repo")
        menu.append_section(None, links)
        info = Gio.Menu()
        info.append("Über Claude Manager", "app.about")
        menu.append_section(None, info)

        header = Adw.HeaderBar()
        header.pack_end(Gtk.MenuButton(icon_name="open-menu-symbolic",
                                       menu_model=menu, tooltip_text="Menü",
                                       primary=True))

        # ── Inhalt ──
        page = Adw.PreferencesPage()

        status_group = Adw.PreferencesGroup(title="Status")
        self.status = Adw.ActionRow()
        self.status_icon = Gtk.Image(pixel_size=32)
        self.status.add_prefix(self.status_icon)
        status_group.add(self.status)
        self.online = Adw.ActionRow(title="Neueste Version")
        status_group.add(self.online)
        page.add(status_group)

        actions = Adw.PreferencesGroup(title="Aktionen")
        self.row_update = self._row(actions, "software-update-available-symbolic",
                                    "", "",
                                    lambda *_: self._run(""))
        self._row(actions, "view-refresh-symbolic", "Neu installieren",
                  "Baut die neueste Version neu und installiert sie erneut",
                  lambda *_: self._run(" --force"))
        self.row_remove = self._row(actions, "user-trash-symbolic", "Deinstallieren",
                                    "Entfernt Claude Desktop", self._uninstall)
        page.add(actions)

        sig = Gtk.Label(use_markup=True, margin_top=6, margin_bottom=12,
                        css_classes=["dim-label", "caption"],
                        label=f'by <b>mordu</b> · <a href="{WIKI}">wiki.mordulab.bid</a>'
                              '\nInoffizielles Projekt – nicht von Anthropic')
        sig.set_justify(Gtk.Justification.CENTER)

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        page.set_vexpand(True)
        box.append(page)
        box.append(sig)

        view = Adw.ToolbarView()
        view.add_top_bar(header)
        view.set_content(box)
        self.set_content(view)

        # Installierten Stand neu lesen, sobald das Fenster wieder aktiv wird (z. B. nach
        # dem Terminal). Bei Anthropic wird nur beim Start und auf Wunsch nachgefragt.
        self.connect("notify::is-active", lambda *_: self.is_active() and self.refresh())
        self.refresh()
        self.check()

    def _row(self, group, icon, title, sub, cb):
        row = Adw.ActionRow(title=title, subtitle=sub, activatable=True)
        row.add_prefix(Gtk.Image(icon_name=icon))
        row.add_suffix(Gtk.Image(icon_name="go-next-symbolic"))
        row.connect("activated", cb)
        group.add(row)
        return row

    def refresh(self):
        self.pkg = installed()
        self.row_remove.set_sensitive(bool(self.pkg))
        if not self.pkg:
            self.status.set_title("Claude Desktop ist nicht installiert")
            self.status.set_subtitle("Mit „Installieren“ herunterladen und einrichten")
            self.status_icon.set_from_icon_name("dialog-warning-symbolic")
            self.row_update.set_title("Installieren")
            self.row_update.set_subtitle("Lädt die offizielle .deb und baut daraus ein RPM")
            return
        self.status.set_subtitle(f"Version {self.pkg}")
        self.row_update.set_title("Aktualisieren")
        if self.latest and self._key(self.latest) > self._key(self.pkg):
            self.status.set_title("Update verfügbar")
            self.status_icon.set_from_icon_name("software-update-available-symbolic")
            self.row_update.set_subtitle(f"Von {self.pkg} auf {self.latest}")
        else:
            self.status.set_title("Claude Desktop ist aktuell" if self.latest
                                  else "Claude Desktop ist installiert")
            # nicht emblem-ok-symbolic: das fehlt im aktuellen Adwaita-Icon-Theme
            self.status_icon.set_from_icon_name("object-select-symbolic")
            self.row_update.set_subtitle("Prüft auf eine neue Version")

    @staticmethod
    def _key(version):
        return [int(n) for n in re.findall(r"\d+", version)]

    def check(self):
        if self.checking:
            return
        self.checking = True
        self.online.set_subtitle("Wird geprüft …")
        try:
            p = Gio.Subprocess.new([os.path.join(HERE, "update.sh"), "--check"],
                                   Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE)
        except GLib.Error as e:
            self._checked(None, e.message)
            return
        p.communicate_utf8_async(None, None, self._check_done)

    def _check_done(self, p, res):
        try:
            _ok, out, err = p.communicate_utf8_finish(res)
        except GLib.Error as e:
            self._checked(None, e.message)
            return
        parts = (out or "").split()
        if p.get_successful() and len(parts) == 3:
            self._checked(parts[2])
        else:
            lines = (err or "").strip().splitlines()
            self._checked(None, lines[-1] if lines else "Prüfung fehlgeschlagen")

    def _checked(self, latest, error=None):
        self.checking = False
        self.latest = latest
        self.online.set_subtitle(GLib.markup_escape_text(latest or error))
        self.refresh()

    def _run(self, args):
        if not run_in_terminal(shlex.quote(os.path.join(HERE, "update.sh")) + args):
            self._error("Kein Terminal gefunden (ptyxis/gnome-terminal).")

    def _uninstall(self, *_):
        d = Adw.AlertDialog(heading="Claude Desktop deinstallieren?",
                            body="Das Paket wird entfernt. Reste und Benutzerdaten "
                                 "fragt das Skript gleich noch separat ab.")
        d.add_response("cancel", "Abbrechen")
        d.add_response("ok", "Deinstallieren")
        d.set_response_appearance("ok", Adw.ResponseAppearance.DESTRUCTIVE)
        d.connect("response", lambda _d, r: r == "ok" and
                  run_in_terminal(shlex.quote(os.path.join(HERE, "uninstall.sh"))))
        d.present(self)

    def _error(self, msg):
        d = Adw.AlertDialog(heading="Fehler", body=msg)
        d.add_response("ok", "OK")
        d.present(self)


class App(Adw.Application):
    def __init__(self):
        super().__init__(application_id=APP_ID)
        for name, cb in {
            "refresh": lambda *_: self.win.check(),
            "wiki": lambda *_: Gio.AppInfo.launch_default_for_uri(WIKI, None),
            "repo": lambda *_: Gio.AppInfo.launch_default_for_uri(REPO, None),
            "about": self.about,
        }.items():
            a = Gio.SimpleAction.new(name, None)
            a.connect("activate", cb)
            self.add_action(a)
        self.set_accels_for_action("app.refresh", ["F5"])

    def do_activate(self):
        if not getattr(self, "win", None):
            self.win = Window(self)
        self.win.present()

    def about(self, *_):
        Adw.AboutDialog(
            application_name="Claude Manager",
            application_icon=APP_ID,
            version=VERSION,
            developer_name="mordu",
            website=WIKI,
            issue_url=REPO + "/issues",
            license_type=Gtk.License.MIT_X11,
            comments="Verpackt das offizielle Claude Desktop (.deb von Anthropic) "
                     "als RPM für Fedora und hält es aktuell.\n\n"
                     "Inoffizielles Community-Projekt, nicht von Anthropic. "
                     "Claude ist eine Marke von Anthropic.",
        ).present(self.win)


if __name__ == "__main__":
    sys.exit(App().run(sys.argv))
