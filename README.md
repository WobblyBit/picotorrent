# PicoTorrent

[![Latest release](https://img.shields.io/github/v/release/WobblyBit/picotorrent)](https://github.com/WobblyBit/picotorrent/releases/latest)

A tiny, hackable BitTorrent client built on Rasterbar-libtorrent for high
performance and low memory use. Native Windows interface (C++, wxWidgets) and a
native Linux port written in Odin.

This is a maintained fork of [picotorrent/picotorrent](https://github.com/picotorrent/picotorrent)
(forked at upstream `24e3e86`, 86 commits after v0.25.0). Version numbers
continue upstream's: this fork starts at 0.26. See [CHANGELOG.md](CHANGELOG.md)
for every change.

<p align="center">
    <img src="res/screenshot-dark.png?raw=true" width="760" alt="PicoTorrent in dark mode" />
</p>


## Downloads

Get them from the [latest release](https://github.com/WobblyBit/picotorrent/releases/latest).
Each release lists a `SHA256SUMS` file.

| Platform | File | Notes |
|---|---|---|
| Windows 10/11, 64-bit | `picotorrent-<version>-x64-setup.exe` | Installs for all users, registers `.torrent` files and `magnet:` links, uninstalls cleanly. `/S` for a silent install. |
| Windows 10/11, 64-bit | `picotorrent-<version>-windows-x64.zip` | Portable, nothing to install. No Visual C++ Redistributable needed (static runtime). |
| Linux, x86-64 | `picotorrent-<version>-linux-x86_64.tar.gz` | Binary plus a per-user `install.sh`, desktop entry and icon. Needs glibc 2.36 or newer and X11 or Wayland. |
| Linux, Flatpak | `picotorrent-<version>-x86_64.flatpak` | `io.github.WobblyBit.PicoTorrent`, GNOME 50 runtime. |

The app checks this repository for new releases (Windows: bundled update plugin; Linux: Help > Check for updates).


## Quick facts

- Full support for BitTorrent 2.0 ([BEP-52](http://bittorrent.org/beps/bep_0052.html)): v1, v2 and v1+v2 hybrid torrents.
- DHT, PeX, LSD, UPnP / NAT-PMP, encryption, proxies, IP filter.
- (Azureus-style) peer ID: `-PI-`, for example `-PI0266-` for 0.26.6.
- User agent: `PicoTorrent/x.y.z`.
- Built on libtorrent 2.1.


## What this fork adds

### Windows

- **Current dependencies:** libtorrent 2.1, Boost 1.92, fmt 12, current wxWidgets; vcpkg baseline pinned for reproducible builds.
- **BitTorrent v2 first:** new torrents are created as v2 by default; a "Torrent version" column with v1, hybrid and v2 badges; the details view shows both the v1 and v2 info-hash; the tracker list reads v2 announce data.
- **Dark mode:** an explicit Dark theme (besides System and Light), with the details tabs, menu bar, lists, text fields and every dialog drawn in the dark palette.
- **Look:** slim rounded progress bars in the torrent list and the Files tab; View > Columns menu with the same toggles as the header menu.
- **More control:** per-torrent speed limits (multi-select), disk I/O cache modes and AIO threads in the advanced settings, magnet link and `.torrent` export from a running torrent.
- **Update check** against this repository's releases.
- **Setup program (NSIS)** and a portable zip with a static C++ runtime.
- **Robustness:** plugins built for other versions are skipped instead of crashing the app; data goes to `%LOCALAPPDATA%\PicoTorrent` when the program folder is read-only; the restart after changing a setting works; settings no longer throw on a missing key.

### Linux (new)

A native port written in [Odin](https://odin-lang.org/), without GTK or Qt (GLFW and NanoVG), sharing the same libtorrent and translations:

- Torrent list with sortable, resizable, reorderable and hideable columns, slim progress bars, v1 / hybrid / v2 badges, labels and a label filter.
- Add torrents from files or magnet links (with save path and per-file selection); create torrents (v1, hybrid or v2); details pane with Overview, Files (priorities), Peers and Trackers.
- Context menu with pause, resume, recheck, force announce, queue order, sequential download, speed limits, labels, copy magnet link, export `.torrent`.
- Preferences: download folder, port, speed and queue limits, DHT, LSD, UPnP, proxy, IP filter, advanced libtorrent options, start at login.
- Resume data, translations (language picked from the locale, with fallback fonts for CJK and other scripts), light and dark themes.
- Packaged as a tarball and a Flatpak.

Known gaps are listed at the end of the 0.26.0 entry in the [changelog](CHANGELOG.md).


## Building PicoTorrent

### Windows

You need [CMake](https://cmake.org/download/) (>= 3.14), Ninja, the MSVC C++ toolset (Visual Studio 2022 or its Build Tools) and Git. Dependencies come from the vendored vcpkg (`vcpkg.json`).

```
git submodule update --init --recursive
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release ^
      -DVCPKG_TARGET_TRIPLET=x64-windows-static-md ^
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 ^
      -DGITVERSION_VAR_VERSION_MAJOR=0 -DGITVERSION_VAR_VERSION_MINOR=26 -DGITVERSION_VAR_VERSION_PATCH=6 ^
      -DGITVERSION_VAR_SHORTSHA=dev
cmake --build build
```

Switches: `-DPICO_BUILD_UPDATER=ON` builds the update-check plugin, `-DPICO_BUILD_TESTS=ON` builds the tests (`ctest --test-dir build`).

CI builds through [Cake](https://cakebuild.net/) (`dotnet tool restore`, then `dotnet cake --target=Publish`); that also builds the setup program with [NSIS](https://nsis.sourceforge.io/) (`packaging/NSIS`).

### Linux

`linux/build.sh` builds the Odin app and the libtorrent shim in a container; `linux/package.sh` makes the release tarball. See the scripts for the requirements.


## Translations

PicoTorrent uses [Weblate](https://translate.picotorrent.org/) (run by the upstream project) for translations. The `lang/*.json` files are shared by the Windows and Linux apps.


## License

Copyright (c) Viktor Elofsson and contributors. PicoTorrent is provided
as-is under the MIT license. For more information see [LICENSE](LICENSE).
