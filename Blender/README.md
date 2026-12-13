# Neut / Blender reactor build

## Prerequisite

Install **Blender 4.3 or later** on your Mac from https://www.blender.org/download/ .
If Homebrew is installed, an alternative is:

```bash
brew install --cask blender
```

Open Blender once after installation so macOS can approve launching it.

## Build the editable model and render

From Terminal:

```bash
cd /Users/mdempsey/Developer/neutui
/Applications/Blender.app/Contents/MacOS/Blender --background --python Blender/build_neut_reactor.py
```

The script generates a native `.blend` file, a PNG studio render, a GLB interchange export and, when supported by the installed version, a USD/USDC export in `Blender/output/`.

Open the editable reactor with:

```bash
open Blender/output/NeutReactor.blend
```

The Blender model is true 360-degree geometry: titanium cap/collars/foot, machined bolts, full circumferential warning band, glass vessel, support struts, emission rings, inner nucleus and charged particles. The camera and studio lights are included for the rendered preview.

The current iOS prototype uses its own procedural RealityKit reactor assembly, now with drag-to-rotate; it does not yet load the Blender-built mesh automatically. The exported USD needs material review and conversion to USDZ before wiring into RealityKit. The goal is to replace the procedural stand-in with the approved Blender mesh in the next integration pass.

### Important

The script has been written and committed but **has not been executed in Blender** in the assistant environment. A `.blend` file does not exist until the command above runs successfully on your Mac. If Blender reports an API error, share the error text so the script can be patched.
