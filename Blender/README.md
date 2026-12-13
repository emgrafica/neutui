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


## Integrate the Blender reactor into the iPhone app

The iOS Xcode target now bundles \`Sources/NeutUI/Resources/Reactor\` as a folder resource.
RealityKit loads \`Reactor/NeutReactor.usdc\` or \`Reactor/NeutReactor.usdz\`
**asynchronously**, with the original procedural scene as a safe fallback.
There is no need to convert a working USDC export to USDZ for this test.

After pulling the latest commit, **regenerate the USD export** to exclude
Blender's studio camera and lights, and copy it into the Xcode resource folder:

\`\`\`bash
cd /Users/mdempsey/Developer/neutui
/Applications/Blender.app/Contents/MacOS/Blender --background --python Blender/build_neut_reactor.py
sh Blender/install_into_xcode.sh
open NeutUI.xcodeproj
\`\`\`

In Xcode, Clean Build Folder (Shift-Command-K), choose your iPhone 16,
then Run (Command-R). In the Lab, drag directly over the reactor to orbit
it horizontally through 360 degrees, and drag vertically to tilt it.
The scene applies a Z-up to Y-up correction to the imported Blender model.

The generated \`.usdc\` / \`.usdz\` stays ignored by Git because the file
may be large; it exists locally in your app bundle. If other collaborators
need the final asset, review its materials and size first and then decide
whether to commit the binary or use Git LFS. The Blender source \`.blend\`
and rendered PNG likewise remain local until explicitly shared.

If the model still looks procedural, verify that
\`Sources/NeutUI/Resources/Reactor/NeutReactor.usdc\` exists and is not empty.
If RealityKit cannot load it, the Xcode console prints a load error and
shows the procedural fallback; send that diagnostic for correction.

### Fidelity verification

Compare the local render (\`Blender/output/NeutReactor.png\`) against the
approved Lab mockup and the model on the physical iPhone 16. In particular:
- Titanium needs all-around polished reflections and real metal structure.
- The glass cylinder must keep the inner nucleus visible.
- Yellow/pink/cyan orbits must remain crisp without major transparency artifacts.
- Touch rotation must expose the entire rear and side geometry without clipping.
- iPhone landscape must use the responsive Lab, not the 1536px canvas.

**Limitations:** the Blender render was not available to the assistant for visual
inspection, and the repository cannot be compiled in Xcode in this environment.
Material translation from Blender to RealityKit may vary; photographic equivalence
is not yet verified.


## Precision mechanical and lighting pass

- Single-segment 45-degree machining chamfers (typically 0.004 m on collars and 0.001 m on fasteners), with weighted flat-face normals. Edges must remain hard rather than rounded.
- Twelve radial three-part fastener sets on both collars: metal washer, six-sided rivet head and black recessed socket. All 24 sets appear across 360 degrees.
- Full circumference segmented caution insets with tiny hard chamfers.
- Hollow glass containment shell, with top and bottom polygons removed before the Solidify modifier.
- Micro-scale directional titanium bump, polished clearcoat, less roughness and stronger linear edge highlights.
- Narrow rectangular stripbox lights for crisp titanium reflections, plus cyan/pink rim lighting.

Blender procedural bump, clearcoat and Cycles transmission will NOT automatically transfer with identical results into USD/RealityKit. Treat the Blender render as the look-development reference; iPhone material appearance must be independently checked. Re-run the generation command to rebuild the native .blend and USD export, then run the installation script. Compare the output render from front, side and rear in Blender against the approved reference.


## Required Claude runtime export: Reactor.usdz

Claude's runtime contract replaces the earlier optional NeutReactor.usdc prototype.
The **only** deliverable that should be copied to Xcode is
\`Blender/output/Reactor.usdz\`.

From the NeutUI repository root on your Mac:

\`\`\`bash
git pull --ff-only origin main
/Applications/Blender.app/Contents/MacOS/Blender --background --python Blender/build_neut_reactor.py
/Applications/Blender.app/Contents/MacOS/Blender --background --python Blender/export_reactor_for_claude.py
sh Blender/install_into_xcode.sh
\`\`\`

The second script opens the generated editable Blender model and builds a
**separate mobile asset**. It does not modify the source .blend or studio render.

### Asset contract

- \`Reactor.usdz\`, 1 metre tall, base centre at (0,0,0), up +Y, forward +Z.
- Vertex transforms baked; geometry objects have unit scale.
- Root has named, independently addressable groups:
  \`CapTop\`, \`CapBottom\`, \`Glass\`, \`Nucleus\`, \`GlowRing\`, \`Base\`, \`Orbit\`.
- \`Orbit\` is an empty transform for adding code-driven particles.
- No cameras, lights, baked animation or particles in exported asset.
- Simple PBR titanium (metallic 1 / roughness 0.3 / cool grey-blue);
  separate glass (roughness 0.05, transparency configurable);
  emissive nucleus and ring materials.
- UV-mapped 512 x 128 warning-stripe PNG on a circumferential sleeve.
- Fewer than 50,000 triangles; binary smaller than 15 MiB.
- Validation report: \`Blender/output/Reactor.manifest.json\`.

Blender exports USDZ directly from a .usdz file extension. **Still open the
actual \`Reactor.usdz\` in Apple's Reality Converter**, and inspect hierarchy,
materials, axis, visual appearance and orientation before running on iPhone.
Checks performed by the Python script cannot substitute for viewing the
actual final USDZ in Reality Converter. If that viewer reports broken
materials or missing transforms, the USDZ is not ready to ship.

The Xcode target includes \`Resources/Reactor\` as a folder reference. The
RealityKit viewer loads \`Reactor.usdz\` and can rotate it by dragging. If the
asset is absent or unreadable, it falls back to the procedural reactor with
an Xcode console diagnostic. The generated binary stays ignored by Git until
a deliberate reviewed asset commit is made.
