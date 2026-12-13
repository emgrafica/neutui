# NeutUI

Independent native Apple UI and 3D experimentation for **Neut**.

## Repository boundary
- `emgrafica/neut` is **read-only reference**. Never commit, push or modify that repository.
- All experiments and implementation belong in this repository only.
- No gameplay engine duplication. Visual states are simulated until Claude connects them.

## Initial prototype
- SwiftUI screens: Menu, Flight, Pause, Lab, Periodic Table / Store.
- RealityKit procedural 3D reactor: glass containment chamber, titanium bands, energy nucleus and orbital particles.
- Swiss International typography with saturated yellow, pink, cyan and deep-magenta palette.

## Build
Open `NeutUI.xcodeproj` directly in Xcode (iOS 26 SDK recommended), select the **NeutUI** scheme and an iPhone or iPad simulator, then Run. The project already references source files in `Sources/NeutUI`; do **not** create a second app entrypoint.\n\nOn the Mac, clone once with `git clone https://github.com/emgrafica/neutui.git /Users/mdempsey/Developer/neutui` or, if already cloned, run `git -C /Users/mdempsey/Developer/neutui pull --ff-only origin main`. Then open `/Users/mdempsey/Developer/neutui/NeutUI.xcodeproj`.

This is a **visual/prototype implementation**, not yet compiled or device-verified. Purchases, multiplayer, gyroscope flight and physics remain simulated / out of scope.

## Handoff
See [DESIGN.md](DESIGN.md), [ARCHITECTURE.md](ARCHITECTURE.md), and [AGENTS.md](AGENTS.md).
## Fidelity pass 1 (December 2026)

`Sources/NeutUI/FidelityScenes.swift` recreates the approved mockups as native interactive compositions: the dark Neut menu with optical buttons, a white laboratory featuring the live procedural reactor and reaction controls, the icy pause interface, and a bright periodic table / Auros cart. The app now routes to these new views. Flight remains the existing prototype HUD. Lab and store scroll on compact landscape devices rather than shrinking interactive hit targets below usable sizes.

**Visual fidelity note:** the mockups are reference artwork, not shipped as static backgrounds. This pass reconstructs hierarchy, colours, controls and interaction in SwiftUI. The realistic ice refraction, titanium shading, optical glass caustics and precise Honk brand asset still require an additional 3D/material pass. No StoreKit transactions are invoked.


## Laboratory visual fidelity pass 2

The `NeutLabReferenceView.swift` scene is the active Lab route. The approved laboratory mockup is the layout specification: left-side transit/telemetry, centred live 3D reactor, large reaction-selection tiles and detail glass, bottom calculator and Laureate formula bar, and a signal-yellow experiment button. Touch targets stay useful by allowing horizontal/vertical panning on iPhone landscape; the composition is authored at a wide reference canvas for later adaptive refinement.

The `ReactorScene.swift` factory now includes the metallic containment housing, bolts, struts, live nucleus, multicoloured orbital beads, containment halos and modelled yellow/black warning plate. Reacting pulses the nucleus and updates the prototype status; there is no real chemical or nuclear calculation.

The project keeps the existing committed Apple Developer Team setting. It remains source-verified via GitHub rather than compiled in this environment. Build and visual-verify with Xcode on the iPhone 16 before treating this pass as complete. Optical glass and reactor material quality will differ from the photorealistic concept artwork until dedicated Metal shaders and higher-quality geometry are added.


## Laboratory visual fidelity pass 3 — fixed reference composition

The active Laboratory route now uses \`Sources/NeutUI/NeutLabPixelLayout.swift\` instead of the earlier approximate flex layout. The composition uses the exact **1536 × 1024 reference coordinate space** and separately reconstructs each text field, control and panel in native SwiftUI. The approved concept image is not shipped as a fake UI.

- Fixed spatial hierarchy: left identity and metrics; central live RealityKit reactor; right three reaction tiles + details + mode; lower calculator, purple formula bar, yellow CTA and status.
- iPhone landscape supports horizontal/vertical panning of this canvas to preserve visual proportions and touch sizes. A responsive reflow will need another pass.
- The RealityKit reactor now includes 3D torus meshes, emissive halos, bolt/rail/collar detail, caution plate, chromatic point lights and orbit animations.
- No real fusion simulation, purchases or multiplayer are introduced; actions remain prototype states.
- The reactor is **still an approximation** of the concept art's photorealistic glass and brushed titanium, which require texture and custom material/shader work.
- Honk wordmark is not embedded as a font in this repo; the wordmark is a heavy rounded gradient substitute.

Run Xcode on iPhone 16 to validate compile, material sorting, legibility, frame rate and layout. The current tool environment cannot run Xcode builds.
