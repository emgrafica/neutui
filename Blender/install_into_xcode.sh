#!/bin/sh
set -eu
REPO="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
OUTPUT="$REPO/Blender/output"
DEST="$REPO/Sources/NeutUI/Resources/Reactor"
mkdir -p "$DEST"
if [ -s "$OUTPUT/NeutReactor.usdc" ]; then
  cp "$OUTPUT/NeutReactor.usdc" "$DEST/NeutReactor.usdc"
  echo "Installed USD to $DEST/NeutReactor.usdc"
elif [ -s "$OUTPUT/NeutReactor.usdz" ]; then
  cp "$OUTPUT/NeutReactor.usdz" "$DEST/NeutReactor.usdz"
  echo "Installed USDZ to $DEST/NeutReactor.usdz"
else
  echo "No NeutReactor.usdc or NeutReactor.usdz in $OUTPUT" >&2
  echo "Run the Blender export script first." >&2
  exit 1
fi
echo "Rebuild the NeutUI target in Xcode. The Blender mesh loads automatically."
