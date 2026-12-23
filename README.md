<!--
SPDX-FileCopyrightText: 2026 jedace07
SPDX-License-Identifier: Apache-2.0
-->

# Game Jolt Flatpak

An unofficial Flatpak wrapper for the official Game Jolt desktop client on Linux x86-64.

Game Jolt only serves the client through download links that expire after about
a day, so the manifest can't pin it as a source or as `extra-data`. Instead, the
launcher requests a fresh link for the official Linux x86-64 installer on
first launch, checks its SHA-256 digest and unpacks it into the app's data directory
(`~/.var/app/com.gamejolt.GameJolt/data/game-jolt-client`). From then on, the
client's own loader keeps itself updated, as it does in a native install.

The Flatpak itself contains only the launcher script, desktop entry, metainfo,
icon and license files. It has no binaries.

## Installer releases

Each [release](https://github.com/jedace07/com.gamejolt.GameJolt/releases)
includes an archive for Flatpak packagers with the launcher script and its
license. The installer and the Game Jolt client have separate version numbers.

To reproduce an installer archive from a release tag, run the following
commands with the matching version.

```sh
version=1.0.2
git archive --format=tar.gz -o "game-jolt-installer-$version.tar.gz" \
  "v$version" game-jolt-client.sh LICENSES/Apache-2.0.txt
```

## Licensing

The installer, original Flatpak packaging files and documentation use the
[Apache License 2.0](LICENSE). The AppStream metadata uses
[CC0 1.0](LICENSES/CC0-1.0.txt). The Game Jolt client, artwork and third-party
components remain under their respective upstream terms.

Run `reuse lint` from the repository root to check the licensing information.

## Build

Install Flathub's Builder, the Freedesktop Platform and the SDK.

```sh
flatpak install flathub org.flatpak.Builder \
  org.freedesktop.Platform//26.08 org.freedesktop.Sdk//26.08
```

Build and export the package to `repo/`.

```sh
flatpak run org.flatpak.Builder --force-clean --repo=repo \
  builddir com.gamejolt.GameJolt.yaml
flatpak build-bundle repo com.gamejolt.GameJolt.flatpak com.gamejolt.GameJolt
```

Install and run it.

```sh
flatpak install ./com.gamejolt.GameJolt.flatpak
flatpak run com.gamejolt.GameJolt
```

To redownload the client, remove
`~/.var/app/com.gamejolt.GameJolt/data/game-jolt-client` and launch the app again.

## Permissions

- `--filesystem=host` lets the game installer and launched games write to a game
  library in your home directory or on a mounted drive.
- Read-only access to the host GTK 3 and GTK 4 settings lets the client detect
  your theme.

## Flathub submission notes

- Flathub reviewers may not accept an app that downloads its main program at
  runtime. `extra-data` would be preferred, but it needs a stable upstream URL.
- The `com.gamejolt.GameJolt` app ID requires control of gamejolt.com, so Game
  Jolt would need to submit or approve it.
- The client bundles NW.js 0.62.2 (Chromium 98), which is end-of-life.
- The metainfo needs a hosted screenshot.

[Flathub requirements](https://docs.flathub.org/docs/for-app-authors/requirements)
