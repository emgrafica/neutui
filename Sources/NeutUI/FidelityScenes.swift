import SwiftUI
import RealityKit

/// High-fidelity Swiss-chromatic compositions based on the approved Neut concept images.
/// These are functional native views, not screenshot overlays.
private enum Fidelity {
    static let yellow = NeutPalette.yellow
    static let pink = NeutPalette.pink
    static let cyan = NeutPalette.cyan
    static let ink = NeutPalette.ink
    static let rainbow = LinearGradient(
        colors: [.cyan, .green, .yellow, .orange, .pink, .purple],
        startPoint: .leading, endPoint: .trailing
    )
}

private struct OpticalPanel: ViewModifier {
    var radius: CGFloat = 23
    func body(content: Content) -> some View {
        content
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius)
                .strokeBorder(.white.opacity(0.7), lineWidth: 1.5))
            .shadow(color: .pink.opacity(0.09), radius: 16, y: 7)
    }
}
private extension View {
    func optical(_ radius: CGFloat = 23) -> some View { modifier(OpticalPanel(radius: radius)) }
}

struct NeutMenuFidelity: View {
    let play: () -> Void
    let lab: () -> Void
    let table: () -> Void
    let settings: () -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                NeutSpaceBackground()
                RadialGradient(colors: [Fidelity.pink.opacity(0.35), .clear],
                               center: .bottomTrailing, startRadius: 20,
                               endRadius: geo.size.width * 0.65)
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 16) {
                        Spacer(minLength: 0)
                        ZStack {
                            Circle()
                                .fill(RadialGradient(colors: [.white, Fidelity.yellow,
                                    Fidelity.pink, Fidelity.pink.opacity(0.08)],
                                    center: .topLeading, startRadius: 0, endRadius: 115))
                                .shadow(color: Fidelity.pink.opacity(0.85), radius: 25)
                            Circle().strokeBorder(.white.opacity(0.65), lineWidth: 1.3)
                            Ellipse().stroke(.white.opacity(0.5), lineWidth: 1.2)
                                .frame(width: 145, height: 50).rotationEffect(.degrees(-31))
                        }
                        .frame(width: min(geo.size.width * 0.22, 185),
                               height: min(geo.size.width * 0.22, 185))
                        Spacer(minLength: 8)
                        Text("PILOT\nA NEUTRINO\nTHROUGH\nTHE UNIVERSE")
                            .font(.system(size: 12, weight: .medium))
                            .tracking(3).lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                        Rectangle().fill(.white).frame(width: 42, height: 2)
                        Text("PARTICLE GAME\nFOR ALL AGES 9+")
                            .font(.system(size: 10, weight: .medium)).tracking(2.2)
                            .lineSpacing(5)
                        Spacer(minLength: 0)
                    }
                    .frame(width: max(175, geo.size.width * 0.25), alignment: .leading)
                    .padding(.leading, 32)
                    .padding(.trailing, 22)
                    Rectangle().fill(.white.opacity(0.5)).frame(width: 1)
                    VStack(alignment: .leading, spacing: 13) {
                        HStack(alignment: .bottom, spacing: 12) {
                            Text("Neut")
                                .font(.system(size: min(geo.size.width * 0.13, 118),
                                              weight: .black, design: .rounded))
                                .tracking(-5).minimumScaleFactor(0.5)
                                .foregroundStyle(NeutPalette.brand)
                            Spacer()
                        }
                        Text("A NEUTRINO JOURNEY")
                            .font(.system(size: 12, weight: .medium))
                            .tracking(6)
                            .padding(.bottom, geo.size.height > 500 ? 24 : 3)
                        FidelityMenuRow(text: "Play", icon: "play.fill",
                                        filled: true, compact: geo.size.height < 500, action: play)
                        FidelityMenuRow(text: "Lab", icon: "flask", compact: geo.size.height < 500, action: lab)
                        FidelityMenuRow(text: "Periodic Table",
                                        icon: "square.grid.3x3", compact: geo.size.height < 500, action: table)
                        FidelityMenuRow(text: "Settings", icon: "gearshape", compact: geo.size.height < 500, action: settings)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, geo.size.height > 500 ? 45 : 17)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .foregroundStyle(.white)
            }
        }
    }
}

private struct FidelityMenuRow: View {
    let text: String
    let icon: String
    var filled = false
    var compact = false
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.system(size: 25, weight: .black))
                    .lineLimit(1).minimumScaleFactor(0.65)
                Spacer(minLength: 8)
                Image(systemName: icon).font(.system(size: 23, weight: .medium))
            }
            .padding(.horizontal, 25)
            .frame(height: compact ? 48 : 65)
            .foregroundStyle(filled ? .black : .white)
            .background {
                if filled {
                    RoundedRectangle(cornerRadius: 24).fill(Fidelity.yellow)
                        .shadow(color: Fidelity.yellow.opacity(0.5), radius: 18)
                } else {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.ultraThinMaterial)
                        .overlay(RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(.white.opacity(0.25), lineWidth: 1))
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
    }
}

struct NeutLabFidelity: View {
    @Binding var reaction: NeutReaction
    @Binding var laureate: Bool
    @Binding var formula: String
    let onBack: () -> Void
    let onRun: () -> Void
    @State private var calculatorText = ""
    @State private var stability: Double = 0.76

    var body: some View {
        GeometryReader { outer in
            ScrollView([.vertical, .horizontal]) {
                VStack(spacing: 18) {
                    HStack(alignment: .top, spacing: 18) {
                        leftRail.frame(width: 205)
                        reactorFrame
                            .frame(minWidth: 250, maxWidth: .infinity)
                        reactionColumn.frame(width: 350)
                    }
                    .frame(minHeight: 350, maxHeight: 450)
                    HStack(alignment: .top, spacing: 16) {
                        calculator.frame(width: 205)
                        VStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(laureate ? "LAUREATE FORMULA" : "VISUAL CALCULATOR")
                                    .font(.caption.bold()).tracking(1.7)
                                    .foregroundStyle(Fidelity.pink)
                                if laureate {
                                    TextField("Enter a reaction formula", text: $formula)
                                        .font(.system(size: 22, weight: .semibold, design: .monospaced))
                                        .textFieldStyle(.plain)
                                        .padding(15)
                                        .background(Fidelity.ink, in: RoundedRectangle(cornerRadius: 18))
                                        .foregroundStyle(.white)
                                } else {
                                    Text(calculatorText.isEmpty ? "Select an operation" : calculatorText)
                                        .font(.system(size: 22, weight: .bold, design: .monospaced))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(15)
                                        .background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 15))
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            Button(action: onRun) {
                                Label("Run Experiment", systemImage: "play.fill")
                                    .font(.system(size: 23, weight: .black))
                                    .frame(maxWidth: .infinity, minHeight: 62)
                                    .foregroundStyle(.black)
                                    .background(Fidelity.yellow,
                                                in: RoundedRectangle(cornerRadius: 22))
                            }
                            .buttonStyle(.plain)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(16).optical()
                    }
                }
                .padding(20)
                .frame(minWidth: 850, minHeight: outer.size.height, alignment: .top)
            }
            .background(Fidelity.ink.opacity(0.015))
        }
        .background(Color(red: 0.985, green: 0.985, blue: 0.99))
        .foregroundStyle(.black)
        .preferredColorScheme(.light)
    }

    private var leftRail: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("Neut")
                    .font(.system(size: 47, weight: .black, design: .rounded))
                    .tracking(-3)
                    .foregroundStyle(NeutPalette.brand)
                Spacer()
                Button(action: onBack) { Image(systemName: "chevron.left").font(.title3.bold()) }
                    .tint(.black)
            }
            Text("Laboratory").font(.system(size: 25, weight: .black))
            Text("PARTICLE SYNTHESIS LAB")
                .font(.system(size: 9, weight: .semibold)).tracking(2)
            Divider()
            Text("NEXT TRANSIT")
                .font(.system(size: 10, weight: .bold)).tracking(2)
            Text("02/18").font(.system(size: 44, weight: .black))
                .foregroundStyle(Fidelity.pink)
            Divider()
            Text("REACTOR STATE")
                .font(.system(size: 10, weight: .bold)).tracking(2)
            HStack {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.black.opacity(0.07))
                        Capsule().fill(Fidelity.rainbow).frame(width: geo.size.width * stability)
                    }
                }
                .frame(height: 11)
                Text("\(Int(stability * 100))%").font(.headline.monospacedDigit())
            }
            HStack {
                Text("STABILITY").font(.system(size: 10, weight: .bold)).tracking(1)
                Spacer()
                ForEach(0..<4) { i in
                    Circle().fill(i < 3 ? Fidelity.pink : .gray.opacity(0.3))
                        .frame(width: 10, height: 10)
                }
            }
            HStack {
                Text("YIELD").font(.system(size: 10, weight: .bold)).tracking(1)
                Spacer()
                Text("×1.4").font(.headline.bold())
            }
            Spacer(minLength: 0)
            Label("Reactor stable", systemImage: "bolt.fill")
                .font(.system(size: 12, weight: .bold))
                .padding(12)
                .background(.white.opacity(0.8), in: Capsule())
        }
    }

    private var reactorFrame: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: Fidelity.pink.opacity(0.1), radius: 22)
            ReactorSceneView(reaction: reaction)
                .clipShape(RoundedRectangle(cornerRadius: 20))
            VStack {
                HStack {
                    Spacer()
                    Text("TITANIUM / GLASS")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .padding(9)
                        .background(.white.opacity(0.8), in: Capsule())
                }
                Spacer()
                Text("CONTAINMENT REACTOR")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(2)
                    .padding(10)
                    .background(.white.opacity(0.85), in: Capsule())
            }
            .padding(10)
        }
    }

    private var reactionColumn: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("LAB   —   TRANSIT 02")
                .font(.system(size: 11, weight: .bold)).tracking(2)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text("Choose a reaction")
                .font(.system(size: 27, weight: .black))
            Text("CONFIGURE  ·  MIX  ·  LAUNCH")
                .font(.system(size: 10, weight: .medium)).tracking(2)
            Divider()
            HStack(spacing: 8) {
                ForEach(NeutReaction.allCases) { candidate in
                    Button { reaction = candidate } label: {
                        VStack(spacing: 8) {
                            ReactionGlyph(reaction: candidate)
                                .frame(height: 48)
                            Text(candidate.rawValue)
                                .font(.system(size: 15, weight: .black))
                                .minimumScaleFactor(0.7)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, minHeight: 105)
                        .padding(6)
                        .foregroundStyle(.black)
                        .background(candidate.color.opacity(candidate == reaction ? 1 : 0.58),
                                    in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(candidate == reaction ? .white : .clear, lineWidth: 3))
                        .shadow(color: candidate.color.opacity(candidate == reaction ? 0.45 : 0.09),
                                radius: 12)
                    }
                    .buttonStyle(.plain)
                }
            }
            VStack(alignment: .leading, spacing: 10) {
                Text(reaction.rawValue)
                    .font(.system(size: 21, weight: .black))
                Text(reaction == .fusion ? "Combine particles into something new." :
                        reaction == .fission ? "Split a nucleus and release energy." :
                        "Transform the particle state.")
                    .font(.subheadline)
                ReactionGlyph(reaction: reaction).frame(height: 46)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(15).optical()
            HStack(spacing: 0) {
                Button { laureate = false } label: {
                    Label("Play", systemImage: "gamecontroller")
                        .frame(maxWidth: .infinity)
                }
                Button { laureate = true } label: {
                    Label("Laureate", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .foregroundStyle(laureate ? Fidelity.pink : .black)
            }
            .font(.system(size: 13, weight: .bold))
            .buttonStyle(.plain)
            .padding(15).optical()
            Spacer(minLength: 0)
        }
    }

    private var calculator: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Calculator").font(.title3.bold())
            let keys = [["7", "8", "9", "÷"], ["4", "5", "6", "×"],
                        ["1", "2", "3", "−"], ["0", ".", "=", "+"]]
            ForEach(keys.indices, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(keys[row], id: \.self) { key in
                        Button {
                            calculatorText += key
                            laureate = false
                        } label: {
                            Text(key).font(.headline.bold())
                                .frame(maxWidth: .infinity, minHeight: 35)
                                .background("÷×−+=".contains(key) ? Fidelity.cyan :
                                            Color.white, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(13).optical()
    }
}

private struct ReactionGlyph: View {
    let reaction: NeutReaction
    var body: some View {
        GeometryReader { g in
            ZStack {
                Circle().fill(Fidelity.pink).frame(width: 35, height: 35)
                    .offset(x: reaction == .beta ? -25 : -11)
                Circle().fill(Fidelity.yellow).frame(width: 30, height: 30)
                    .offset(x: reaction == .fission ? 25 : 11)
                    .opacity(reaction == .beta ? 0.0 : 0.9)
                if reaction == .beta {
                    Image(systemName: "arrow.right")
                        .font(.headline.bold()).offset(x: 7)
                    Circle().fill(NeutPalette.violet).frame(width: 11, height: 11).offset(x: 35)
                }
            }
            .frame(width: g.size.width, height: g.size.height)
        }
    }
}

struct NeutPauseFidelity: View {
    let rings: Int
    let energy: Double
    let onResume: () -> Void
    let onTable: () -> Void
    let onMenu: () -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                NeutSpaceBackground()
                TunnelRings()
                    .frame(width: geo.size.width * 0.85, height: geo.size.height * 1.15)
                    .offset(x: geo.size.width * 0.23)
                IcePattern()
                    .opacity(0.85)
                    .allowsHitTesting(false)
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 13) {
                        HStack {
                            Text("Neut").font(.title.bold())
                            Rectangle().fill(.white.opacity(0.6))
                                .frame(width: 1, height: 25)
                            Text("PARTICLE\nPHYSICS GAME")
                                .font(.system(size: 9, weight: .medium))
                                .tracking(2)
                        }
                        Divider().overlay(.white.opacity(0.5))
                        Text("Paused")
                            .font(.system(size: min(62, geo.size.height * 0.19),
                                          weight: .black))
                            .minimumScaleFactor(0.7)
                        Spacer(minLength: 0)
                        pauseRow("Resume", icon: "play.fill", color: Fidelity.yellow,
                                 action: onResume)
                        pauseRow("Periodic Table", icon: "square.grid.3x3",
                                 color: Fidelity.cyan, action: onTable)
                        pauseRow("Quit to Menu", icon: "house.fill",
                                 color: .white.opacity(0.18), action: onMenu)
                        Spacer(minLength: 0)
                    }
                    .padding(22)
                    .frame(width: max(275, geo.size.width * 0.42))
                    .frame(maxHeight: .infinity)
                    .background(.black.opacity(0.75))
                    Spacer()
                    VStack(alignment: .leading) {
                        Text("RINGS").font(.caption.bold()).tracking(3)
                        Text("\(rings.formatted(.number.precision(.integerLength(2)))) / 18")
                            .font(.system(size: 34, weight: .black))
                        Rectangle().fill(.white.opacity(0.6)).frame(height: 1)
                        Text("ENERGY").font(.caption.bold()).tracking(3)
                        Text("\(Int(energy * 100))%")
                            .font(.system(size: 35, weight: .black))
                        ProgressView(value: energy).tint(Fidelity.yellow)
                        Spacer()
                        Text("FLIGHT TUNNEL / FROZEN")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .tracking(2)
                    }
                    .padding(22)
                    .frame(width: max(180, geo.size.width * 0.27))
                }
                .foregroundStyle(.white)
            }
        }
    }

    private func pauseRow(_ title: String, icon: String, color: Color,
                          action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.headline)
                Text(title).font(.system(size: 20, weight: .bold))
                Spacer()
            }
            .foregroundStyle(color == Fidelity.yellow || color == Fidelity.cyan ? .black : .white)
            .padding(.horizontal, 15).frame(height: 49)
            .background(color, in: RoundedRectangle(cornerRadius: 4))
        }
        .buttonStyle(.plain)
    }
}


/// Bright periodic-table store: native interactive tiles, cart and Fund presentation.
/// Prices remain example credits until wired to the game's real store.
struct NeutStoreFidelity: View {
    @Binding var selected: String
    @Binding var cart: [String]
    let auros: Int
    let onBack: () -> Void
    let onLab: () -> Void
    let onCheckout: () -> Void
    let onFund: () -> Void

    private var name: String {
        switch selected {
        case "Au": return "Gold"
        case "Ne": return "Neon"
        case "H": return "Hydrogen"
        case "He": return "Helium"
        default: return "Element " + selected
        }
    }

    private var examplePrice: Int { selected == "Au" ? 800 : 120 }

    var body: some View {
        GeometryReader { geo in
            ScrollView([.vertical, .horizontal]) {
                HStack(alignment: .top, spacing: 22) {
                    VStack(alignment: .leading, spacing: 19) {
                        HStack(spacing: 17) {
                            Circle()
                                .fill(RadialGradient(colors: [.white, Fidelity.yellow,
                                    Fidelity.pink, Fidelity.cyan], center: .topLeading,
                                    startRadius: 0, endRadius: 85))
                                .frame(width: 56, height: 56)
                            Text("Neut.")
                                .font(.system(size: 44, weight: .black, design: .rounded))
                                .tracking(-3)
                            Spacer()
                            Button("Store") {}
                                .padding(.horizontal, 22).padding(.vertical, 11)
                                .background(Fidelity.pink.opacity(0.23), in: Capsule())
                            Button("Lab", action: onLab)
                            Button("Menu", action: onBack)
                        }
                        .buttonStyle(.plain)
                        Text("Periodic Table")
                            .font(.system(size: 53, weight: .black))
                            .tracking(-2.2)
                        Capsule().fill(Fidelity.pink).frame(width: 76, height: 7)
                        periodicTable
                        HStack(spacing: 16) {
                            VStack(alignment: .leading) {
                                Text(selected)
                                    .font(.system(size: 41, weight: .black))
                                Text(name).font(.headline)
                            }
                            .frame(width: 105, height: 95)
                            .background(Fidelity.yellow, in: RoundedRectangle(cornerRadius: 18))
                            Spacer()
                            VStack(alignment: .leading) {
                                Text(name).font(.title2.bold())
                                Text("\(examplePrice) Auros")
                                    .font(.subheadline)
                            }
                            Button {
                                cart.append(selected)
                            } label: {
                                Label("Add to Cart", systemImage: "plus")
                                    .font(.headline.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 20).padding(.vertical, 16)
                                    .background(Fidelity.pink, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(15)
                        .frame(maxWidth: .infinity)
                        .optical()
                    }
                    .frame(width: 800, alignment: .leading)
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Auros").font(.system(size: 29, weight: .black))
                                Text("Lab credits").font(.subheadline)
                            }
                            Spacer()
                            Image(systemName: "circle.stack.3d")
                                .font(.title).foregroundStyle(.orange)
                            Text("\(auros)")
                                .font(.system(size: 27, weight: .black))
                        }
                        .padding(20).optical()
                        Button(action: onFund) {
                            HStack {
                                VStack(alignment: .leading, spacing: 7) {
                                    Text("Fund")
                                        .font(.system(size: 40, weight: .black))
                                    Text("Unlock the funded lab.\nOne time only.")
                                        .font(.headline)
                                }
                                Spacer()
                                ZStack {
                                    Circle().fill(RadialGradient(
                                        colors: [.white, Fidelity.pink, Fidelity.cyan],
                                        center: .topLeading, startRadius: 0, endRadius: 65))
                                        .frame(width: 90, height: 90)
                                    Image(systemName: "flask")
                                        .font(.system(size: 32, weight: .medium))
                                        .foregroundStyle(.white)
                                }
                            }
                            .foregroundStyle(.black)
                            .padding(19)
                            .background(Fidelity.yellow,
                                        in: RoundedRectangle(cornerRadius: 23))
                        }
                        .buttonStyle(.plain)
                        VStack(alignment: .leading, spacing: 13) {
                            HStack {
                                Text("Cart").font(.system(size: 31, weight: .black))
                                Spacer()
                                Image(systemName: "cart")
                                    .font(.title2)
                                Text("\(cart.count)").font(.headline)
                            }
                            Divider()
                            if cart.isEmpty {
                                Text("Your cart is empty").foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, minHeight: 65)
                            } else {
                                ForEach(cart.indices, id: \.self) { i in
                                    HStack {
                                        Text(cart[i]).font(.title3.bold())
                                            .frame(width: 45, height: 45)
                                            .background(Fidelity.yellow,
                                                        in: RoundedRectangle(cornerRadius: 10))
                                        Text(cart[i] == "Au" ? "Gold" : "Element " + cart[i])
                                        Spacer()
                                        Button {
                                            cart.remove(at: i)
                                        } label: {
                                            Image(systemName: "minus.circle")
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    Divider()
                                }
                            }
                            Text("Example total / \(cart.reduce(0) { $0 + ($1 == "Au" ? 800 : 120) }) Auros")
                                .font(.headline)
                            Button(action: onCheckout) {
                                HStack {
                                    Text("Checkout")
                                        .font(.system(size: 24, weight: .black))
                                    Spacer()
                                    Image(systemName: "arrow.right")
                                }
                                .foregroundStyle(.white)
                                .padding(20)
                                .background(Fidelity.pink,
                                            in: RoundedRectangle(cornerRadius: 20))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(20).optical()
                    }
                    .frame(width: 320)
                }
                .padding(23)
                .frame(minWidth: max(geo.size.width, 1188),
                       minHeight: max(geo.size.height, 640), alignment: .topLeading)
            }
        }
        .background(.white)
        .foregroundStyle(.black)
        .preferredColorScheme(.light)
    }

    private var periodicTable: some View {
        // Keep the 18-column structure. Main-table placements are from ElementGrid.
        // Lanthanide/actinide rows will be added in the next fidelity pass.
        ElementGrid(selected: $selected)
            .frame(width: 750, height: 300, alignment: .topLeading)
    }
}
