#!/bin/sh
set -eu
REPO="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
OUTPUT="$REPO/Blender/output"
DEST="$REPO/Sources/NeutUI/Resources/Reactor"
MODEL="$OUTPUT/Reactor.usdz"
MANIFEST="$OUTPUT/Reactor.manifest.json"
if [ ! -s "$MODEL" ]; then
  echo "Missing $MODEL" >&2
  echo "Run the mobile contract exporter first:" >&2
  echo "/Applications/Blender.app/Contents/MacOS/Blender --background --python Blender/export_reactor_for_claude.py" >&2
  exit 1
fi
if [ ! -s "$MANIFEST" ]; then
  echo "Missing validation manifest; refusing to install unchecked USDZ." >&2
  exit 1
fi
mkdir -p "$DEST"
rm -f "$DEST/NeutReactor.usdc" "$DEST/NeutReactor.usdz"
cp "$MODEL" "$DEST/Reactor.usdz"
echo "Installed $DEST/Reactor.usdz"
echo "USDZ bundle size: $(wc -c < "$MODEL" | tr -d ' ') bytes"
echo "Inspect Reactor.usdz in Reality Converter, then build NeutUI in Xcode."
