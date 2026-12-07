#!/bin/sh
# Export a committed Alicorn revision for a demo build, and record which one it
# was so the site can show it next to the demo.
#
#   ./stage/export-alicorn.sh path/to/Alicorn revision destination version.json
#
# The build compiles exactly this export, so uncommitted edits in the checkout
# never end up in a demo that is labelled with a commit.
set -eu

REPO=$1 DEST=$3 RECORD=$4
REV=$(git -C "$REPO" rev-parse --verify "$2^{commit}")

# v0.2.4-60-gd3ccc03 reads as v0.2.4+60: sixty commits past the release.
VERSION=$(git -C "$REPO" describe --tags --long --match 'v[0-9]*' "$REV" |
	sed -E 's/-0-g[0-9a-f]+$//; s/-([0-9]+)-g[0-9a-f]+$/+\1/')

git -C "$REPO" archive "$REV" | tar -x -C "$DEST"
# Odin compiles *_test.odin files into ordinary builds, and some of them import
# core:testing and core:os, which js/wasm cannot build. Tests are not needed.
find "$DEST" -name '*_test.odin' -delete

printf '{\n  "version": "%s",\n  "revision": "%s"\n}\n' "$VERSION" "$REV" > "$RECORD"
