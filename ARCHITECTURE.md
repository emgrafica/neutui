# Architecture

## Separation
`emgrafica/neut` is read-only. NeutUI has no import/dependency on original game implementation. Claude may adapt components explicitly when integrating.

## iOS prototype
The app entrypoint and screen router live in `Sources/NeutUI/NeutUIApp.swift`. `PrototypeViews.swift` holds the SwiftUI screens, palette and UI components. `ReactorScene.swift` constructs procedural RealityKit mesh entities.

The reactor is procedural 3D geometry, not a 2D impostor, built with cylinders and spheres. Translucent walls and metallic bands approximate the image reference. Animated nucleus and orbit particles are visual only.

## RealityKit and Metal
Stage 1 uses native RealityKit materials and transforms without custom compiled Metal shaders so that the project remains portable. Stage 2 can introduce CustomMaterial and .metal sources, integrated with the game's shader pipeline after review.

## Testing
Not built in Xcode in this environment. A compile/run verification on iOS 26 with latest Xcode is required. Do not treat this as shipping code.
