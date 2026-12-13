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