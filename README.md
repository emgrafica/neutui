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
Create a new iOS App project in Xcode named `NeutUI` (SwiftUI lifecycle, Swift, iOS 26 target recommended). Include the `.swift` source files from `Sources/NeutUI` in the app target. Do not copy a second `@main` app declaration from another project. Run on a device or simulator with RealityKit support.

This is a **visual/prototype implementation**, not yet compiled or device-verified. Purchases, multiplayer, gyroscope flight and physics remain simulated / out of scope.

## Handoff
See [DESIGN.md](DESIGN.md), [ARCHITECTURE.md](ARCHITECTURE.md), and [AGENTS.md](AGENTS.md).