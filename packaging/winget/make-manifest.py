"""Writes the winget manifest files for a release.

  uv run python packaging/winget/make-manifest.py VERSION SETUP_SHA256 [OUTDIR]

VERSION is e.g. 0.26.7; SETUP_SHA256 is the hash of picotorrent-VERSION-x64-setup.exe from the release's
SHA256SUMS. The three files go to OUTDIR (default: build/winget/WobblyBit.PicoTorrent/VERSION). To publish, copy
them to manifests/w/WobblyBit/PicoTorrent/VERSION/ in a fork of microsoft/winget-pkgs and open a pull request there
(or use `wingetcreate`). Validate first with `winget validate --manifest DIR`.
"""
import sys
from pathlib import Path

version, sha = sys.argv[1], sys.argv[2].upper()
out = Path(sys.argv[3] if len(sys.argv) > 3 else f"build/winget/WobblyBit.PicoTorrent/{version}")
out.mkdir(parents=True, exist_ok=True)

ID = "WobblyBit.PicoTorrent"
HEAD = f"PackageIdentifier: {ID}\nPackageVersion: {version}\n"
SCHEMA = "# yaml-language-server: $schema=https://aka.ms/winget-manifest.{}.1.6.0.schema.json\n"
URL = f"https://github.com/WobblyBit/picotorrent/releases/download/v{version}/picotorrent-{version}-x64-setup.exe"

files = {
    f"{ID}.yaml": SCHEMA.format("version") + HEAD + "DefaultLocale: en-US\nManifestType: version\nManifestVersion: 1.6.0\n",
    f"{ID}.locale.en-US.yaml": SCHEMA.format("defaultLocale") + HEAD + """PackageLocale: en-US
Publisher: PicoTorrent contributors
PublisherUrl: https://github.com/WobblyBit/picotorrent
PackageName: PicoTorrent
PackageUrl: https://github.com/WobblyBit/picotorrent
License: MIT
LicenseUrl: https://github.com/WobblyBit/picotorrent/blob/develop/LICENSE
ShortDescription: BitTorrent client on libtorrent with a native Windows UI, BitTorrent v2 support and dark mode
Tags:
- bittorrent
- torrent
- libtorrent
- bittorrent-v2
ReleaseNotesUrl: """ + f"https://github.com/WobblyBit/picotorrent/releases/tag/v{version}\nManifestType: defaultLocale\nManifestVersion: 1.6.0\n",
    f"{ID}.installer.yaml": SCHEMA.format("installer") + HEAD + f"""InstallerType: nullsoft
Scope: machine
InstallerSwitches:
  Silent: /S
  SilentWithProgress: /S
UpgradeBehavior: install
Installers:
- Architecture: x64
  InstallerUrl: {URL}
  InstallerSha256: {sha}
ManifestType: installer
ManifestVersion: 1.6.0
""",
}
for name, text in files.items():
    (out / name).write_text(text, newline="\n")
print(out)
