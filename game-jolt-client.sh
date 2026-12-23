#!/bin/bash
# SPDX-FileCopyrightText: 2026 jedace07
# SPDX-License-Identifier: Apache-2.0

# Downloads the official Game Jolt client on first launch, then runs it.
# The client's own loader keeps it updated in the app's data directory.
set -euo pipefail

# Linux x86-64 installer for Game Jolt 1.39.4. The signed URL changes daily.
build_id=1621830
sha256=43c34c7f26b2c6d69236415349d135539624b4cadf230bf46a0a62b16527e564
api=https://gamejolt.com/site-api
client_dir="${XDG_DATA_HOME:-$HOME/.local/share}/game-jolt-client"
loader="$client_dir/game-jolt-client"

if [ -x "$loader" ] && [ -f "$client_dir/.manifest" ]; then
	cd "$client_dir"
	exec "$loader" "$@"
fi

fail() {
	printf 'game-jolt-client: %s\n' "$1" >&2
	if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
		zenity --error --title="Game Jolt" --text="$1" 2>/dev/null || true
	fi
	exit 1
}

download_client() {
	local staging=$1 download_url archive

	download_url=$(curl -fsSL --retry 3 -X POST -H 'Content-Type: application/json' -d '{}' \
		"$api/web/discover/games/builds/get-download-url/$build_id" |
		python3 -I -c '
import json, sys
url = json.load(sys.stdin)["payload"]["url"]
if not url.startswith("https://download.gamejolt.net/"):
    sys.exit("Unexpected download host")
print(url)
') || return 1

	archive="$staging/gamejoltclient.tar.gz"
	curl -fL --proto =https --retry 3 -o "$archive" "$download_url" || return 1
	printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check --status || return 1

	tar -xzf "$archive" -C "$staging" --no-same-owner || return 1
	rm "$archive"
	[ -x "$staging/game-jolt-client" ] && [ -f "$staging/.manifest" ]
}

mkdir -p "$(dirname "$client_dir")"
staging=$(mktemp -d "$client_dir.download.XXXXXX")
trap 'rm -rf "$staging"' EXIT

progress_fd=
if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && command -v zenity >/dev/null; then
	exec {progress_fd}> >(zenity --progress --pulsate --no-cancel --auto-close --title="Game Jolt" \
		--text="Downloading the Game Jolt client…" 2>/dev/null)
fi

download_status=0
download_client "$staging" || download_status=$?
if [ -n "$progress_fd" ]; then
	{ echo 100 >&"$progress_fd"; } 2>/dev/null || true
	exec {progress_fd}>&-
fi
[ "$download_status" = 0 ] || fail "Could not download the Game Jolt client. Check your connection and try again."

# Keep an incomplete earlier download for inspection instead of deleting it.
if [ -e "$client_dir" ]; then
	mv "$client_dir" "$client_dir.incomplete.$(date +%Y%m%d%H%M%S)"
fi
mv "$staging" "$client_dir"
trap - EXIT

cd "$client_dir"
exec "$loader" "$@"
