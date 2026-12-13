import SwiftUI
import RealityKit
import UIKit
import simd

/// Independent, fully procedural RealityKit reactor assembly.
/// Geometries are native mesh resources, not textured 2D artwork.
@MainActor
enum ReactorFactory {
    /// A closed 3D torus, used for the luminous containment rings.
    /// This is a true mesh; it remains a volume when the user rotates the reactor.
    private static func torus(major: Float, minor: Float,
                              segments: Int = 96, sides: Int = 9) -> MeshResource? {
        var positions: [SIMD3<Float>] = []
        var indices: [UInt32] = []
        for i in 0..<segments {
            let a = Float(i) * 2 * .pi / Float(segments)
            for j in 0..<sides {
                let b = Float(j) * 2 * .pi / Float(sides)
                let radial = major + minor * cos(b)
                positions.append([radial * cos(a), minor * sin(b), radial * sin(a)])
            }
        }
        for i in 0..<segments {
            for j in 0..<sides {
                let nextI = (i + 1) % segments
                let nextJ = (j + 1) % sides
                let a = UInt32(i * sides + j)
                let b = UInt32(nextI * sides + j)
                let cc = UInt32(i * sides + nextJ)
                let d = UInt32(nextI * sides + nextJ)
                indices.append(contentsOf: [a, b, cc, cc, b, d])
            }
        }
        var descriptor = MeshDescriptor(name: "Neut containment ring")
        descriptor.positions = MeshBuffers.Positions(positions)
        descriptor.primitives = .triangles(indices)
        return try? MeshResource.generate(from: [descriptor])
    }

    static func make() -> Entity {
        let assembly = Entity()
        assembly.name = "NeutReactor"

        func metal(_ roughness: Float = 0.22) -> SimpleMaterial {
            SimpleMaterial(color: UIColor(white: 0.79, alpha: 1), roughness: .float(roughness), isMetallic: true)
        }

        func emissive(_ color: UIColor) -> UnlitMaterial {
            UnlitMaterial(color: color)
        }

        func cylinder(_ name: String, radius: Float, height: Float, y: Float,
                      material: any RealityKit.Material) -> ModelEntity {
            let model = ModelEntity(
                mesh: .generateCylinder(height: height, radius: radius),
                materials: [material]
            )
            model.name = name
            model.position.y = y
            assembly.addChild(model)
            return model
        }

        // Chamber: independent translucent surface, titanium rings and base.
        var glass = UnlitMaterial(color: UIColor(red: 0.62, green: 0.92, blue: 1, alpha: 1))
        glass.blending = .transparent(opacity: .init(scale: 0.16))
        cylinder("glassChamber", radius: 0.48, height: 1.5, y: 0, material: glass)

        cylinder("topCollar", radius: 0.59, height: 0.18, y: 0.78, material: metal())
        cylinder("topRim", radius: 0.57, height: 0.06, y: 0.64, material: metal(0.08))
        cylinder("bottomCollar", radius: 0.59, height: 0.2, y: -0.78, material: metal())
        cylinder("bottomRim", radius: 0.57, height: 0.06, y: -0.65, material: metal(0.08))
        cylinder("bottomPlinth", radius: 0.69, height: 0.11, y: -0.94, material: metal(0.17))
        cylinder("topCap", radius: 0.56, height: 0.05, y: 0.9, material: metal(0.15))

        // Bolts on both collars and containment struts.
        for index in 0..<8 {
            let a = Float(index) * (2 * .pi / 8)
            for y in [Float(-0.78), Float(0.78)] {
                let bolt = ModelEntity(mesh: .generateSphere(radius: 0.038),
                                       materials: [metal(0.09)])
                bolt.position = [cos(a) * 0.596, y, sin(a) * 0.596]
                assembly.addChild(bolt)
            }
        }

        for index in 0..<4 {
            let a = Float(index) * (.pi / 2) + (.pi / 4)
            let rail = ModelEntity(mesh: .generateCylinder(height: 1.39, radius: 0.018),
                                   materials: [metal(0.12)])
            rail.position = [cos(a) * 0.51, 0, sin(a) * 0.51]
            assembly.addChild(rail)
        }

        // Energy nucleus with sub-particles. Animation occurs in ReactorSceneView.
        let core = Entity()
        core.name = "energyCore"
        let centre = ModelEntity(mesh: .generateSphere(radius: 0.17),
                                 materials: [emissive(.systemPink)])
        centre.name = "centre"
        core.addChild(centre)
        for i in 0..<7 {
            let a = Float(i) * (2 * .pi / 7)
            let ball = ModelEntity(mesh: .generateSphere(radius: 0.065),
                                   materials: [emissive(i.isMultiple(of: 2) ? .systemYellow : .systemTeal)])
            ball.position = [cos(a) * 0.15, sin(a * 2) * 0.11, sin(a) * 0.15]
            core.addChild(ball)
        }
        assembly.addChild(core)

        // Continuous, luminous orbit tubes. These supplement the individual
        // particles and read as crisp optical rings like the approved reference.
        if let ringMesh = torus(major: 0.39, minor: 0.008) {
            for i in 0..<3 {
                let orbital = Entity()
                orbital.name = "opticalTube\(i)"
                let hue: UIColor = i == 0 ? .systemPink :
                                   i == 1 ? .systemCyan : .systemYellow
                orbital.addChild(ModelEntity(mesh: ringMesh,
                                             materials: [emissive(hue)]))
                orbital.orientation = simd_quatf(
                    angle: Float(i) * .pi / 3 + .pi / 7,
                    axis: normalize(SIMD3<Float>(0.6, 0.7, 0.2)))
                assembly.addChild(orbital)
            }
        }

        // Real three-dimensional orbiting spheres arranged as three tilted rings.
        // Kept separate for later replacement by efficient custom Metal geometry.
        for orbitIndex in 0..<3 {
            let orbit = Entity()
            orbit.name = "orbit\(orbitIndex)"
            orbit.orientation = simd_quatf(angle: Float(orbitIndex) * .pi / 3 + 0.3,
                                           axis: normalize(SIMD3<Float>(1, 0.4, 0.7)))
            let colour: UIColor = orbitIndex == 0 ? .systemPink :
                                 orbitIndex == 1 ? .systemCyan : .systemYellow
            for i in 0..<72 {
                let a = Float(i) * 2 * .pi / 72
                let bead = ModelEntity(mesh: .generateSphere(radius: 0.009),
                                       materials: [emissive(colour)])
                bead.position = [cos(a) * 0.36, sin(a) * 0.36, 0]
                orbit.addChild(bead)
            }
            assembly.addChild(orbit)
        }

        // Concentric containment halo emitters. Sphere beads are genuine 3D meshes
        // and don't rely on pre-rendered artwork.
        for ringIndex in 0..<2 {
            let halo = Entity()
            halo.name = "containmentHalo\(ringIndex)"
            halo.position.y = ringIndex == 0 ? 0.58 : -0.55
            let radius: Float = ringIndex == 0 ? 0.38 : 0.4
            let material = emissive(ringIndex == 0 ? .systemPink : .systemCyan)
            for i in 0..<96 {
                let angle = Float(i) * 2 * .pi / 96
                let point = ModelEntity(mesh: .generateSphere(radius: 0.008),
                                        materials: [material])
                point.position = [cos(angle) * radius, 0, sin(angle) * radius]
                halo.addChild(point)
            }
            assembly.addChild(halo)
        }

        // Coloured inner reflectors support the glass/reactor optical identity.
        for (index, color) in [UIColor.systemPink, UIColor.systemCyan,
                               UIColor.systemYellow].enumerated() {
            let dot = ModelEntity(mesh: .generateSphere(radius: 0.046),
                                  materials: [emissive(color)])
            let a = Float(index) * 2 * .pi / 3
            dot.position = [cos(a) * 0.33, Float(index - 1) * 0.33,
                            sin(a) * 0.33]
            assembly.addChild(dot)
        }

        // Front-facing machined warning plate and black/yellow reactor caution markings.
        let warningPlate = ModelEntity(
            mesh: .generateBox(size: SIMD3<Float>(0.44, 0.09, 0.025)),
            materials: [emissive(.systemYellow)]
        )
        warningPlate.name = "warningPlate"
        warningPlate.position = [0, -0.78, 0.601]
        assembly.addChild(warningPlate)
        for i in 0..<6 {
            let stripe = ModelEntity(
                mesh: .generateBox(size: SIMD3<Float>(0.024, 0.087, 0.009)),
                materials: [emissive(.black)]
            )
            stripe.orientation = simd_quatf(angle: .pi / 5,
                                             axis: SIMD3<Float>(0, 0, 1))
            stripe.position = [Float(i - 3) * 0.075 + 0.035, -0.78, 0.621]
            assembly.addChild(stripe)
        }

        // Small visually emissive base warning band.
        for i in 0..<10 {
            let a = Float(i) * 2 * .pi / 10
            let beacon = ModelEntity(mesh: .generateSphere(radius: 0.018),
                                     materials: [emissive(i.isMultiple(of: 2) ? .systemYellow : .black)])
            beacon.position = [cos(a) * 0.61, -0.87, sin(a) * 0.61]
            assembly.addChild(beacon)
        }

        // Neutral studio lights: these are child lights, not gameplay entities.
        let key = DirectionalLight()
        key.light.intensity = 16000
        key.look(at: [0, 0, 0], from: [2, 3, 4], relativeTo: nil)
        assembly.addChild(key)
        let pinkLight = PointLight()
        pinkLight.light.color = .systemPink
        pinkLight.light.intensity = 3500
        pinkLight.light.attenuationRadius = 3.0
        pinkLight.position = [-0.8, 0.25, 1.15]
        assembly.addChild(pinkLight)

        let cyanLight = PointLight()
        cyanLight.light.color = .systemCyan
        cyanLight.light.intensity = 2800
        cyanLight.light.attenuationRadius = 3.0
        cyanLight.position = [0.8, -0.3, 0.9]
        assembly.addChild(cyanLight)

        return assembly
    }
}

struct ReactorSceneView: View {
    var reaction: NeutReaction
    var pulse: Bool = false
    @State private var elapsed: Float = 0
    @State private var yaw: Float = 0
    @State private var pitch: Float = 0
    @State private var accumulatedYaw: Float = 0
    @State private var accumulatedPitch: Float = 0

    var body: some View {
        RealityView { content in
            let reactor = Entity()
            reactor.name = "NeutReactor"
            var importedModel = false
            if let url = Bundle.main.url(forResource: "Reactor",
                                         withExtension: "usdz",
                                         subdirectory: "Reactor") {
                do {
                    let imported = try await Entity(contentsOf: url)
                    imported.name = "BlenderReactor"
                    // Contract: one metre tall, +Y up, +Z forward.
                    // Geometry and axes are already baked in Blender's USDZ export.
                    // Do not rotate or rescale the imported model.
                    reactor.addChild(imported)
                    importedModel = true
                    print("NeutUI: loaded Reactor.usdz")
                } catch {
                    print("NeutUI: Reactor.usdz failed to load: \(error)")
                    reactor.addChild(ReactorFactory.make())
                }
            } else {
                print("NeutUI: Reactor.usdz not bundled; showing procedural fallback")
                reactor.addChild(ReactorFactory.make())
            }
            content.add(reactor)
            let camera = PerspectiveCamera()
            // The mobile USDZ is 1 metre tall and its origin is at the base;
            // the older procedural fallback is twice as tall and centred at zero.
            camera.position = importedModel ? [0, 0.50, 1.40] : [0, 0.12, 2.65]
            let target: SIMD3<Float> = importedModel ? [0, 0.50, 0] : [0, 0, 0]
            camera.look(at: target, from: camera.position, relativeTo: nil)
            content.add(camera)
        } update: { content in
            guard let reactor = content.entities.first(where: { $0.name == "NeutReactor" }) else { return }
            // Drag-to-rotate, independent of animated containment rings.
            let manualYaw = simd_quatf(angle: yaw, axis: SIMD3<Float>(0, 1, 0))
            let manualPitch = simd_quatf(angle: pitch, axis: SIMD3<Float>(1, 0, 0))
            reactor.orientation = manualYaw * manualPitch
            // The USDZ groups are specifically named for live code control.
            // Nucleus movement and glow are supplied at runtime rather than baked.
            if let nucleus = reactor.findEntity(named: "Nucleus") {
                nucleus.scale = SIMD3<Float>(
                    repeating: (pulse ? 1.10 : 1.0) * (1 + sin(elapsed * 2.8) * 0.045)
                )
            }
            if let glow = reactor.findEntity(named: "GlowRing") {
                glow.orientation = simd_quatf(angle: elapsed * 0.28,
                                               axis: SIMD3<Float>(0, 1, 0))
            }
            if let core = reactor.findEntity(named: "energyCore") {
                core.orientation = simd_quatf(angle: elapsed * 1.3, axis: [0, 1, 0])
                core.scale = SIMD3<Float>(repeating: (pulse ? 1.24 : 1) * (1 + sin(elapsed * 3) * 0.07))
                if let centre = core.findEntity(named: "centre") as? ModelEntity {
                    let color: UIColor = switch reaction {
                    case .fusion: .systemCyan
                    case .fission: .systemYellow
                    case .beta: .systemPink
                    }
                    centre.model?.materials = [UnlitMaterial(color: color)]
                }
            }
            for i in 0..<3 {
                reactor.findEntity(named: "opticalTube\(i)")?.orientation =
                    simd_quatf(angle: elapsed * (i == 1 ? -0.42 : 0.34) + Float(i) * .pi / 3,
                               axis: normalize(SIMD3<Float>(0.6, 0.7, 0.2)))
                reactor.findEntity(named: "orbit\(i)")?.orientation =
                    simd_quatf(angle: elapsed * (i.isMultiple(of: 2) ? 0.55 : -0.7),
                               axis: normalize(SIMD3<Float>(0.6, 0.8, Float(i + 1))))
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(33))
                elapsed += 0.033
            }
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 1)
                .onChanged { value in
                    yaw = accumulatedYaw + Float(value.translation.width) * 0.009
                    pitch = max(-0.7, min(0.7,
                        accumulatedPitch + Float(value.translation.height) * 0.006))
                }
                .onEnded { _ in
                    accumulatedYaw = yaw
                    accumulatedPitch = pitch
                }
        )
        .accessibilityLabel("Rotate the three-dimensional reactor by dragging")
    }
}
