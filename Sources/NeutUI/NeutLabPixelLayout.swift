import SwiftUI
import RealityKit

/// Exact-composition laboratory study based on the approved 1536 x 1024 reference.
/// The entire design uses a fixed coordinate system to preserve the art direction.
/// On small displays the canvas pans instead of rearranging its visual hierarchy.
/// All buttons, formula entry, tabs and calculator are native SwiftUI controls.
/// The central reactor is rendered live by RealityKit.
struct NeutLabPixelLayout: View {
    @Binding var reaction: NeutReaction
    @Binding var laureate: Bool
    @Binding var formula: String
    let onBack: () -> Void
    let onRun: () -> Void

    @State private var activeMode: Mode = .laureate
    @State private var result: Status = .ready
    @State private var pulse = false
    @State private var calculatorBuffer = ""
    @State private var stability = 0.76
    @State private var lastSelection: NeutReaction = .fusion

    private enum Mode: String, CaseIterable {
        case play = "Play", laureate = "Laureate", learn = "Learn"
    }

    private enum Status {
        case ready, unstable, success
    }

    private let ink = Color(red: 0.043, green: 0.035, blue: 0.055)
    private let yellow = Color(red: 1.0, green: 0.93, blue: 0.0)
    private let pink = Color(red: 1.0, green: 0, blue: 0.58)
    private let cyan = Color(red: 0, green: 0.92, blue: 0.97)
    private let purple = Color(red: 0.72, green: 0.18, blue: 0.91)

    var body: some View {
        GeometryReader { geo in
            if geo.size.width < 1100 {
                NeutLabCompact(
                    reaction: $reaction, laureate: $laureate, formula: $formula,
                    onBack: onBack, onRun: onRun
                )
            } else {
            let scale = min(1.0, min(geo.size.width / 1536, geo.size.height / 1024))
            ScrollView([.horizontal, .vertical]) {
                stage
                    .frame(width: 1536, height: 1024)
                    .scaleEffect(scale, anchor: .topLeading)
                    .frame(width: 1536 * scale, height: 1024 * scale, alignment: .topLeading)
            }
            .scrollIndicators(.visible)
            .background(.white)
            }
        }
        .preferredColorScheme(.light)
        .onAppear { activeMode = laureate ? .laureate : .play }
    }

    private var stage: some View {
        ZStack(alignment: .topLeading) {
            Color.white

            // Broad swath of visual light from the containment vessel,
            // not a screenshot or static reactor illustration.
            Ellipse()
                .fill(pink.opacity(0.12))
                .frame(width: 500, height: 90)
                .blur(radius: 29)
                .position(x: 620, y: 655)

            // LEFT INFORMATION RAIL (x: 50...423)
            brand.position(x: 226, y: 111)
            rule(width: 396).position(x: 248, y: 251)
            overline("NEXT TRANSIT").position(x: 119, y: 289)
            Text("02/18")
                .font(.system(size: 99, weight: .black, design: .rounded))
                .tracking(-6)
                .foregroundStyle(pink)
                .frame(width: 350, alignment: .leading)
                .position(x: 224, y: 347)
            rule(width: 366).position(x: 234, y: 413)
            overline("REACTOR STATE").position(x: 122, y: 442)

            HStack(spacing: 14) {
                GeometryReader { meter in
                    Capsule().fill(ink.opacity(0.08))
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(LinearGradient(
                                    colors: [cyan, .green, yellow, .orange, pink],
                                    startPoint: .leading, endPoint: .trailing))
                                .frame(width: meter.size.width * stability)
                        }
                }
                .frame(width: 302, height: 20)
                Text("\(Int(stability * 100))%")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .monospacedDigit()
            }
            .frame(width: 371)
            .position(x: 236, y: 474)
            rule(width: 368).position(x: 234, y: 502)

            overline("STABILITY").position(x: 100, y: 528)
            HStack(spacing: 8) {
                ForEach(0..<4) { i in
                    Circle()
                        .fill(i < 3 ? pink : Color.gray.opacity(0.34))
                        .frame(width: 18, height: 18)
                }
            }
            .position(x: 212, y: 528)
            overline("YIELD").position(x: 81, y: 559)
            Text("× 1.4").font(.system(size: 24, weight: .bold))
                .position(x: 205, y: 557)

            HStack(spacing: 11) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 22)).foregroundStyle(yellow)
                Text("Reactor stable")
                    .font(.system(size: 16, weight: .bold))
            }
            .padding(.horizontal, 22)
            .frame(height: 52)
            .background(Color(red: 0.96, green: 0.955, blue: 0.97), in: Capsule())
            .position(x: 162, y: 627)

            // REACTOR (x: 430...858). Genuine RealityKit scene.
            reactorViewport
                .frame(width: 449, height: 689)
                .position(x: 644, y: 347)

            // RIGHT WORKFLOW (x: 889...1514)
            HStack(spacing: 25) {
                overline("LAB")
                Rectangle().fill(ink).frame(width: 75, height: 1)
                overline("TRANSIT  02")
                Spacer()
                Button(action: onBack) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(ink)
                        .frame(width: 35, height: 35)
                        .background(.regularMaterial, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back to menu")
            }
            .frame(width: 597)
            .position(x: 1201, y: 38)

            Text("Choose a reaction")
                .font(.system(size: 43, weight: .black))
                .tracking(-1.5)
                .frame(width: 610, alignment: .leading)
                .position(x: 1204, y: 119)
            overline("CONFIGURE  ·  MIX  ·  LAUNCH")
                .position(x: 1044, y: 162)
            rule(width: 605).position(x: 1206, y: 185)

            HStack(spacing: 18) {
                tile(.fusion, fill: cyan)
                tile(.fission, fill: yellow)
                tile(.beta, fill: Color(red: 0.82, green: 0.57, blue: 0.97))
            }
            .frame(width: 613, height: 210)
            .position(x: 1204, y: 312)

            reactionDetails
                .frame(width: 611, height: 148)
                .position(x: 1204, y: 515)

            modeSelector
                .frame(width: 611, height: 82)
                .position(x: 1204, y: 641)

            // LOWER THIRD: calculator, formula and primary action
            calculator
                .frame(width: 305, height: 290)
                .position(x: 201, y: 845)

            VStack(alignment: .leading, spacing: 10) {
                Text("Laureate Formula")
                    .font(.system(size: 23, weight: .black))
                    .foregroundStyle(pink)
                HStack {
                    TextField("Enter a formula…", text: $formula)
                        .font(.system(size: 28, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white)
                        .tint(.white)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .accessibilityLabel("Laureate formula")
                    Image(systemName: "viewfinder")
                        .font(.system(size: 29, weight: .medium))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 23)
                .frame(height: 74)
                .background(LinearGradient(
                    colors: [purple, Color(red: 0.22, green: 0.19, blue: 0.64)],
                    startPoint: .leading, endPoint: .trailing),
                    in: RoundedRectangle(cornerRadius: 37))
                .overlay(RoundedRectangle(cornerRadius: 37)
                    .stroke(.white.opacity(0.9), lineWidth: 3))
                .shadow(color: pink.opacity(0.46), radius: 16)
            }
            .padding(18)
            .referencePanel(corner: 34)
            .frame(width: 808, height: 164)
            .position(x: 776, y: 787)

            Button(action: fire) {
                HStack(spacing: 17) {
                    Image(systemName: "play.fill")
                    Text("Run Experiment")
                }
                .font(.system(size: 31, weight: .black))
                .foregroundStyle(.black)
                .frame(width: 851, height: 87)
                .background(yellow, in: Capsule())
                .shadow(color: yellow.opacity(0.46), radius: 15, y: 3)
            }
            .buttonStyle(.plain)
            .position(x: 805, y: 934)

            VStack {
                HStack(spacing: 11) {
                    Image(systemName: result == .unstable ?
                          "exclamationmark.triangle.fill" : "bolt.fill")
                        .font(.system(size: 25))
                        .foregroundStyle(.orange)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(result == .unstable ? "Mix unstable" :
                             result == .success ? "Reaction active" : "Reactor stable")
                            .font(.system(size: 16, weight: .black))
                        Text(result == .unstable ? "Adjust formula" :
                             result == .success ? "Experiment running" : "Ready to experiment")
                            .font(.system(size: 13))
                    }
                    Spacer()
                    Image(systemName: "burst.fill")
                        .foregroundStyle(.orange).font(.system(size: 28))
                }
                .padding(.horizontal, 21)
                .frame(height: 99)
                .referencePanel(corner: 31)
                HStack(spacing: 22) {
                    roundAction("arrow.clockwise") {
                        stability = 0.76
                        result = .ready
                        formula = ""
                        calculatorBuffer = ""
                        pulse = false
                    }
                    roundAction("gearshape") { onBack() }
                }
            }
            .frame(width: 311, height: 245)
            .position(x: 1353, y: 864)
        }
        .foregroundStyle(ink)
    }

    private var brand: some View {
        VStack(alignment: .leading, spacing: -1) {
            Text("Neut")
                .font(.system(size: 141, weight: .black, design: .rounded))
                .tracking(-9)
                .foregroundStyle(NeutPalette.brand)
                .minimumScaleFactor(0.75)
                .lineLimit(1)
            Text("Laboratory")
                .font(.system(size: 46, weight: .black))
                .tracking(-2)
            Text("P A R T I C L E   S Y N T H E S I S   L A B")
                .font(.system(size: 12, weight: .semibold))
                .padding(.top, 8)
        }
        .frame(width: 380, alignment: .leading)
    }

    private var reactorViewport: some View {
        ZStack {
            // Light is intentionally concentrated behind the real 3D vessel.
            RadialGradient(
                colors: [pink.opacity(0.14), Color.cyan.opacity(0.04), .clear],
                center: .center, startRadius: 10, endRadius: 260
            )
            .frame(width: 450, height: 655)
            ReactorSceneView(reaction: reaction, pulse: pulse)
                .frame(width: 449, height: 689)
                .clipped()
            Ellipse()
                .stroke(pink.opacity(0.52), lineWidth: 3)
                .frame(width: 382, height: 71)
                .blur(radius: 2)
                .offset(y: 311)
                .allowsHitTesting(false)
            Ellipse()
                .stroke(cyan.opacity(0.54), lineWidth: 2)
                .frame(width: 410, height: 86)
                .offset(y: 312)
                .allowsHitTesting(false)
        }
        .accessibilityLabel("Three-dimensional reactor with titanium housing, glass chamber and luminous particles")
    }

    private var reactionDetails: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Image(systemName: "chevron.up")
                Text(reaction.rawValue)
                    .font(.system(size: 25, weight: .black))
                Spacer()
                Text("More").foregroundStyle(.purple)
                Image(systemName: "chevron.down").foregroundStyle(.purple)
            }
            .font(.system(size: 15, weight: .bold))
            HStack(spacing: 16) {
                Text(reaction == .fusion ? "Combine particles to create\nhigher energy and a stronger beam." :
                     reaction == .fission ? "Split a nucleus and release energy." :
                     "Transform the particle state.")
                    .font(.system(size: 17))
                    .frame(maxWidth: .infinity, alignment: .leading)
                AtomDiagram(reaction: reaction)
                    .frame(width: 180, height: 75)
            }
        }
        .padding(.horizontal, 23)
        .padding(.vertical, 16)
        .referencePanel(corner: 28)
    }

    private var modeSelector: some View {
        HStack(spacing: 7) {
            ForEach(Mode.allCases, id: \.self) { mode in
                Button {
                    activeMode = mode
                    laureate = mode == .laureate
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: mode == .play ? "gamecontroller" :
                              mode == .laureate ? "sparkles" : "graduationcap")
                        Text(mode.rawValue)
                    }
                    .font(.system(size: 17, weight: .black))
                    .foregroundStyle(mode == .laureate && activeMode == mode ? .white : ink)
                    .frame(maxWidth: .infinity, minHeight: 55)
                    .background(activeMode == mode ?
                                (mode == .laureate ? pink : Color.white) : .clear,
                                in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .referencePanel(corner: 42)
    }

    private var calculator: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Calculator")
                .font(.system(size: 25, weight: .black))
            let rows = [["7", "8", "9", "÷"], ["4", "5", "6", "×"],
                        ["1", "2", "3", "−"], ["0", ".", "=", "+"]]
            ForEach(rows.indices, id: \.self) { r in
                HStack(spacing: 7) {
                    ForEach(rows[r], id: \.self) { value in
                        Button {
                            calculatorBuffer += value
                            formula = calculatorBuffer
                        } label: {
                            Text(value)
                                .font(.system(size: 22, weight: .bold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .foregroundStyle(value == "=" ? .white : ink)
                                .background(value == "=" ? pink :
                                            "÷×−+".contains(value) ? cyan : .white,
                                            in: Capsule())
                                .shadow(color: ink.opacity(0.06), radius: 3, y: 3)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(18)
        .referencePanel(corner: 31)
    }

    private func tile(_ candidate: NeutReaction, fill: Color) -> some View {
        Button {
            reaction = candidate
            lastSelection = candidate
            result = .ready
        } label: {
            VStack(spacing: 20) {
                AtomDiagram(reaction: candidate)
                    .frame(height: 85)
                Text(candidate.rawValue)
                    .font(.system(size: 31, weight: .black))
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .foregroundStyle(ink)
            .background(fill, in: RoundedRectangle(cornerRadius: 34))
            .overlay(RoundedRectangle(cornerRadius: 34)
                .stroke(.white.opacity(candidate == reaction ? 0.98 : 0.45),
                        lineWidth: candidate == reaction ? 5 : 2))
            .shadow(color: fill.opacity(candidate == reaction ? 0.48 : 0.15),
                    radius: candidate == reaction ? 18 : 8, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select \(candidate.rawValue)")
    }

    private func roundAction(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 32, weight: .medium))
                .frame(width: 94, height: 86)
                .referencePanel(corner: 45)
        }
        .buttonStyle(.plain)
    }

    private func fire() {
        if activeMode == .laureate && formula.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            result = .unstable
            stability = 0.41
        } else {
            result = .success
            stability = 0.9
            pulse.toggle()
            onRun()
        }
    }

    private func overline(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .bold))
            .tracking(2.0)
            .fixedSize()
    }

    private func rule(width: CGFloat) -> some View {
        Rectangle().fill(ink.opacity(0.15)).frame(width: width, height: 1)
    }
}

private struct AtomDiagram: View {
    let reaction: NeutReaction

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if reaction == .fusion {
                    Circle().fill(.yellow).frame(width: 50, height: 50).offset(x: -22, y: 7)
                    Circle().fill(.pink).frame(width: 65, height: 65).offset(x: 10, y: -7)
                } else if reaction == .fission {
                    Circle().fill(.pink).frame(width: 54, height: 54).offset(x: -15)
                    Circle().fill(.orange).frame(width: 48, height: 48).offset(x: 23)
                    Image(systemName: "arrow.left").offset(x: -60)
                    Image(systemName: "arrow.right").offset(x: 61)
                } else {
                    Circle().fill(.purple).frame(width: 52, height: 52).offset(x: -35)
                    Image(systemName: "arrow.right").offset(x: 14)
                    Circle().fill(.purple).frame(width: 21, height: 21).offset(x: 56)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}

private struct ReferencePanel: ViewModifier {
    let corner: CGFloat
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: RoundedRectangle(cornerRadius: corner))
        } else {
            content
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: corner))
                .overlay(RoundedRectangle(cornerRadius: corner)
                    .stroke(.white.opacity(0.74), lineWidth: 1))
        }
    }
}

private extension View {
    func referencePanel(corner: CGFloat) -> some View {
        modifier(ReferencePanel(corner: corner))
    }
}
