#!/bin/sh
# Build the homepage stage app (stage/app) for the browser and publish it,
# with Alicorn's browser host files, into public/stage/.
#
#   ./stage/build.sh [path/to/Alicorn]
#
# Needs Odin, node and wasm-ld (LLVM's lld) on PATH. The Alicorn checkout
# defaults to ../alicorn, and the app builds against its HEAD commit (set
# ALICORN_REV for another). The version is recorded in
# src/data/stage-alicorn.json. The output is committed because CI does not
# build Odin.
set -eu

SITE=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)
ALICORN=$(CDPATH='' cd -- "${1:-$SITE/../alicorn}" && pwd -P)
OUT=$SITE/public/stage

command -v odin >/dev/null || { echo "odin is not on PATH" >&2; exit 1; }
if ! command -v wasm-ld >/dev/null; then
	# Homebrew keeps lld keg-only.
	for keg in /opt/homebrew/opt/lld/bin /opt/homebrew/opt/lld@22/bin /usr/local/opt/lld/bin; do
		[ -x "$keg/wasm-ld" ] && PATH="$keg:$PATH" && break
	done
fi
command -v wasm-ld >/dev/null || { echo "wasm-ld is not on PATH (install lld)" >&2; exit 1; }

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/alicorn"
"$SITE/stage/export-alicorn.sh" "$ALICORN" "${ALICORN_REV:-HEAD}" "$WORK/alicorn" "$WORK/version.json"

ODIN_ROOT=$(odin root)
mkdir -p "$OUT"
odin build "$SITE/stage/app" "-collection:alicorn=$WORK/alicorn" -target:js_wasm32 -o:size \
	"-out:$OUT/app.wasm" -extra-linker-flags:--export-table
cp "$ODIN_ROOT/core/sys/wasm/js/odin.js" "$OUT/odin.js"
cp "$ODIN_ROOT/vendor/wgpu/wgpu.js" "$OUT/wgpu.js"
node "$WORK/alicorn/tools/patch_odin_wgpu_js.js" "$OUT/wgpu.js"
cp "$WORK/alicorn/host/web/demand_scheduler.js" "$OUT/alicorn_demand_scheduler.js"
cp "$WORK/alicorn/host/web/accessibility_dom.js" "$OUT/alicorn_accessibility_dom.js"
cp "$WORK/alicorn/host/web/webgpu_ui_host.js" "$OUT/alicorn_webgpu_host.js"
cp "$WORK/version.json" "$SITE/src/data/stage-alicorn.json"
printf 'Stage build complete: %s\n' "$OUT"
