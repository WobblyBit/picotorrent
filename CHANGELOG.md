# Changelog

This fork starts from upstream PicoTorrent at `24e3e86` (2023-10-17, 86 commits after `v0.25.0`).

## 0.26.6 (2026-11-29)

### Windows

- Dark mode is much more polished: the details tabs are drawn in a dark style, the menu bar matches the window instead of a light grey strip, the white frames around lists, text fields and the preferences page list are gone, and the Files tab uses the same slim progress bar as the main list. The same fixes apply to every dialog (add torrent, magnet, create torrent, preferences, about, speed limits). Light mode is unchanged.
- New: a setup program (`picotorrent-0.26.6-x64-setup.exe`, NSIS). It installs for all users, registers `.torrent` files and `magnet:` links, adds an uninstall entry and removes everything again. The zip stays available and needs no install. The old WiX/MSI installer and its .NET bootstrapper are removed.

### Linux

- No functional change; the version, the update check and the Flatpak metainfo follow this release.

## 0.26.5 (2026-11-29)

### Windows

- Fix: the app crashed at startup when an old `Plugin_Updater.dll` from the 0.25.0 installer was in its folder. Plugins from other builds are now checked (plugin API version 2) and skipped instead of loaded.
- Fix: installed under `Program Files` without the old installer, the app tried to write its database and logs next to the exe and crashed. If its own folder is read-only it now keeps its data in `%LOCALAPPDATA%\PicoTorrent`.
- The update check is now part of the release (`Plugin_Updater.dll` in the zip). It reads the latest release of this repository, understands both the GitHub and the old reply format, and shows the version number in the message (the `{0}` placeholder of the translations was shown literally).
- The updater plugin did not compile any more; fixed.
- The build now carries its real version number (it was empty, so the update check compared against nothing).

### Linux

- No functional change; the version, the update check and the Flatpak metainfo follow this release.

## 0.26.4 (2026-11-28)

### Windows

- Fix: after changing a setting that needs a restart (for example the language) and choosing "Restart PicoTorrent", the new copy quit and showed "Failed to create connection to server 'PicoTorrent' on topic 'ApplicationOptions'". The restarted copy decided another instance was running before the old one had exited. It now checks again after the old copy is gone, quotes its own path, waits up to 60 seconds for the old copy, and no longer shows a dialog when it cannot reach another instance.

### Linux

- No functional change; the version, the update check and the Flatpak metainfo follow this release.

## 0.26.3 (2026-11-28)

### Windows

- Fix: in dark mode the highlighted row in drop-down lists was white with white text and could not be read. Drop-downs (language, theme, start type, proxy type, torrent version, network adapter, save path) and the list of preferences pages now show a blue highlight with white text.

### Linux

- No functional change; rebuilt so the version, the update check and the Flatpak metainfo match this release. The older releases (0.26.0 to 0.26.2) were removed, so this one carries every download.

## 0.26.2 (2026-11-28)

### Windows

- The exe is now built with the static C++ runtime, so it runs without the Visual C++ Redistributable (0.26.0 and 0.26.1 needed it and showed nothing on a PC without it).
- Windows only; Linux unchanged.

## 0.26.1 (2026-11-28)

### Windows

- Fix: the portable zip was missing `coredb.sqlite` (and `crashpad_handler.exe`), so menus showed raw translation keys and the window could fail to appear. The zip now contains both.
- Windows only; the Linux tarball and Flatpak are unchanged from 0.26.0.

## 0.26.0 (2026-11-28)

### Linux port (new, written in Odin on libtorrent 2.1.2)

- Native window (GLFW and NanoVG), no GTK or Qt; light and dark themes.
- Torrent list: sortable, resizable, reorderable and hideable columns, multi-select, slim progress bars, v1 / hybrid / v2 version badges, label column.
- Add torrents from files or magnet links; add dialog with save path and per-file selection.
- Details pane: Overview (v1 and v2 info-hashes), Files (priorities: skip, normal, high), Peers, Trackers.
- Context menu: pause, resume, recheck, force announce, queue order, sequential download, per-torrent speed limits, labels, copy magnet link, export `.torrent`, remove.
- Create torrent: v1, hybrid or v2 (default v2), trackers, comment, private flag; hashing runs on a worker thread.
- Preferences: download folder, listen port, global speed limits, queue limits, DHT, local peer discovery, UPnP and NAT-PMP, SOCKS5 and HTTP proxy, IP filter (eMule `.dat`), connections, unchoke slots, disk threads, anonymous mode, check for updates at start, start at login.
- Labels with a filter view; resume data saved every 2 minutes and at exit, so torrents resume without re-checking.
- Translations: the shared `lang/*.json` files, language picked from the locale, View > Language to change it; Noto fallback fonts for CJK, Georgian, Armenian, Hebrew, Arabic, Devanagari and Sinhala.
- Update check against the latest GitHub release (HTTPS through OpenSSL built into the app).
- Packaging: portable tarball with a per-user `install.sh`, a desktop entry and icon, and a Flatpak (`io.github.WobblyBit.PicoTorrent`, GNOME 50 runtime, zenity bundled for file dialogs).
- Needs glibc 2.36 or newer (Debian 12, Ubuntu 24.04, Fedora 37+, Arch). File pickers need zenity or kdialog.
- Decisions: no tray icon (it would need a D-Bus StatusNotifier client and GNOME shows none); autostart is an XDG autostart entry.

### Windows app (changes since upstream)

- Dependencies updated: libtorrent 2.1 (ABI 4), Boost 1.92, current wxWidgets; vcpkg baseline pinned to the vendored vcpkg commit.
- Torrents are created as v2 by default; new hidden "Torrent version" column with v1, hybrid and v2 badges.
- The details overview shows both the v1 and v2 info-hash; copy info hash gives one hash per line.
- Tracker list reads v2 announce data (v2-only torrents showed nothing).
- Per-torrent speed limits dialog (context menu, multi-select).
- Advanced settings expose disk I/O read and write cache modes and the number of I/O threads.
- Explicit Dark theme option; View > Columns submenu; slim rounded progress bars.
- Update check now reads the GitHub releases API of this fork (default URL changed by migration); the updater was off by default before.
- Robustness: tolerant settings loading, deferred torrent handle deletion, saved column layout kept when columns are added.
- Build and CI: refreshed CI, Cake and WiX tooling, magnet-link unit test, `PICOTORRENT_INSTANCE_ID` for separate test instances.
- Translations for the new strings in 17 languages, Greek strings for the theme choices.

### Known gaps

- Linux: no tray icon; Arabic and Indic text is not shaped; some dynamic strings (status bar, errors) stay English; Flatpak autostart is not supported; the file chooser portal and the IP filter block against a real peer are untested.
- Windows: no country column (the GeoIP code needs a database from the upstream service); this release has no Windows installer.
