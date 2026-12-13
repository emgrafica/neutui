import SwiftUI

@main
struct NeutUIApp: App {
    var body: some SwiftUI.Scene {
        WindowGroup {
            NeutPrototypeRoot()
                .preferredColorScheme(.dark)
        }
    }
}

enum NeutPalette {
    static let ink = Color(red: 0.063, green: 0, blue: 0.035)
    static let yellow = Color(red: 1, green: 0.941, blue: 0)
    static let pink = Color(red: 1, green: 0, blue: 0.549)
    static let cyan = Color(red: 0, green: 0.91, blue: 1)
    static let violet = Color(red: 0.314, green: 0.188, blue: 1)
    static let paper = Color(red: 0.985, green: 0.985, blue: 0.985)
    static let brand = LinearGradient(
        colors: [yellow, Color.orange, pink],
        startPoint: .leading, endPoint: .trailing
    )
}

enum NeutPage: String, CaseIterable {
    case menu = "Menu", flight = "Flight", pause = "Pause"
    case lab = "Lab", table = "Table"
}

enum NeutReaction: String, CaseIterable, Identifiable {
    case fusion = "Fusion", fission = "Fission", beta = "Beta decay"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .fusion: .cyan
        case .fission: NeutPalette.yellow
        case .beta: NeutPalette.pink
        }
    }
}

struct NeutPrototypeRoot: View {
    @State private var page: NeutPage = .menu
    @State private var rings = 7
    @State private var energy = 0.72
    @State private var rightBoost = true
    @State private var reaction: NeutReaction = .fusion
    @State private var showLaureate = false
    @State private var formula = ""
    @State private var selectedElement = "Au"
    @State private var auros = 2450
    @State private var cart: [String] = []
    @State private var notice = ""

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                switch page {
                case .menu:
                    NeutMenuFidelity(
                        play: { page = .flight },
                        lab: { page = .lab },
                        table: { page = .table },
                        settings: { notice = "Settings — prototype" }
                    )
                case .flight: flight
                case .pause:
                    NeutPauseFidelity(
                        rings: rings, energy: energy,
                        onResume: { page = .flight },
                        onTable: { page = .table },
                        onMenu: { page = .menu }
                    )
                case .lab:
                    NeutLabReferenceView(
                        reaction: $reaction,
                        laureate: $showLaureate,
                        formula: $formula,
                        onBack: { page = .menu },
                        onRun: { notice = "\(reaction.rawValue) — simulated reaction" }
                    )
                case .table:
                    NeutStoreFidelity(
                        selected: $selectedElement, cart: $cart,
                        auros: auros,
                        onBack: { page = .menu },
                        onLab: { page = .lab },
                        onCheckout: { notice = "Checkout simulated — no charge" },
                        onFund: { notice = "Fund purchase simulated" }
                    )
                }
                VStack {
                    Spacer()
                    if !notice.isEmpty {
                        Text(notice)
                            .font(.system(size: 14, weight: .bold))
                            .padding(12)
                            .foregroundStyle(.black)
                            .background(NeutPalette.yellow, in: Capsule())
                            .padding(.bottom, 12)
                            .onTapGesture { notice = "" }
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var menu: some View {
        GeometryReader { geo in
            ZStack {
                NeutSpaceBackground()
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 16) {
                        NeutBrand()
                            .frame(maxWidth: 350, alignment: .leading)
                        Text("A NEUTRINO JOURNEY")
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .tracking(5)
                        Spacer()
                        Text("PILOT A NEUTRINO\nTHROUGH THE UNIVERSE")
                            .font(.system(size: 12, weight: .medium))
                            .tracking(3)
                            .lineSpacing(6)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Rectangle().fill(.white.opacity(0.35)).frame(width: 1)
                    VStack(spacing: 12) {
                        primaryButton("Play", icon: "play.fill", color: NeutPalette.yellow) { page = .flight }
                        menuButton("Lab", icon: "flask") { page = .lab }
                        menuButton("Periodic table", icon: "square.grid.3x3") { page = .table }
                        menuButton("Settings", icon: "gearshape") {
                            notice = "Settings — visual prototype"
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 26)
                }
                .padding(.horizontal, 38)
                .padding(.vertical, geo.size.height < 500 ? 34 : 65)
            }
        }
    }

    private var flight: some View {
        GeometryReader { geo in
            ZStack {
                NeutSpaceBackground()
                HStack {
                    Spacer()
                    TunnelRings()
                        .frame(width: geo.size.width * 0.7, height: geo.size.height * 0.8)
                    Spacer()
                }
                VStack {
                    HStack(alignment: .top, spacing: 25) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("TRAINING / 01").font(.caption2.weight(.bold)).tracking(2)
                            HStack(alignment: .firstTextBaseline, spacing: 3) {
                                Text("\(rings)").font(.system(size: 60, weight: .black))
                                Text("/18").font(.title2.bold())
                            }
                        }
                        Spacer()
                        VStack(alignment: .leading, spacing: 5) {
                            Text("ENERGY").font(.caption2.weight(.bold)).tracking(2)
                            Text("\(Int(energy * 100))%").font(.title2.bold().monospacedDigit())
                            ProgressView(value: energy).tint(NeutPalette.yellow).frame(width: 110)
                        }
                        Button { page = .pause } label: {
                            Image(systemName: "pause.fill")
                                .font(.title2)
                                .frame(width: 48, height: 48)
                                .background(.regularMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                    HStack(alignment: .bottom) {
                        if rightBoost {
                            stick
                            Spacer()
                            boost
                        } else {
                            boost
                            Spacer()
                            stick
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                VStack {
                    Spacer()
                    Text("NEUT / FLIGHT TEST")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(2)
                        .padding(.bottom, 12)
                }
            }
            .foregroundStyle(.white)
        }
    }

    private var stick: some View {
        DirectionalStick { vector in
            if hypot(vector.width, vector.height) > 0.95 { notice = "Full steering" }
        }
        .frame(width: 126, height: 126)
        .accessibilityLabel("360 degree directional stick")
    }

    private var boost: some View {
        VStack(spacing: 6) {
            ProgressView(value: energy).tint(NeutPalette.pink).frame(width: 110)
            Image(systemName: "bolt.fill")
                .font(.system(size: 39, weight: .black))
                .foregroundStyle(NeutPalette.yellow)
                .frame(width: 118, height: 118)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().stroke(NeutPalette.yellow, lineWidth: 3))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onEnded { _ in
                            if energy >= 0.18 {
                                energy -= 0.18
                                notice = "ATOMIC FIRE!"
                            } else {
                                notice = "Collect energy"
                            }
                        }
                )
        }
        .accessibilityLabel("Hold and release boost")
    }

    private var pause: some View {
        ZStack {
            NeutSpaceBackground()
            TunnelRings().opacity(0.6)
            IcePattern().allowsHitTesting(false)
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("FLIGHT / 01").font(.caption.bold()).tracking(3)
                    Text("Paused.").font(.system(size: 62, weight: .black))
                    Rectangle().fill(.white.opacity(0.5)).frame(height: 1)
                    primaryButton("Resume", icon: "play.fill", color: NeutPalette.yellow) { page = .flight }
                    menuButton("Periodic table", icon: "square.grid.3x3") { page = .table }
                    menuButton("Main menu", icon: "house") { page = .menu }
                    Spacer()
                    Text("\(rings) / 18 RINGS    \(Int(energy * 100))% ENERGY")
                        .font(.caption.bold().monospacedDigit())
                }
                .padding(26)
                .frame(maxWidth: 390)
                .background(.black.opacity(0.78))
                Spacer()
            }
        }
        .foregroundStyle(.white)
    }

    private var lab: some View {
        GeometryReader { geo in
            ZStack {
                NeutPalette.paper
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("NEUT / LAB").font(.caption.bold()).tracking(2)
                            Spacer()
                            Button("Menu") { page = .menu }
                        }
                        Text("Let's mix.")
                            .font(.system(size: geo.size.width < 700 ? 36 : 52, weight: .black))
                        ReactorSceneView(reaction: reaction)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(.white, in: RoundedRectangle(cornerRadius: 22))
                        Text("TITANIUM / GLASS / CONTAINMENT")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                    }
                    .frame(maxWidth: .infinity)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("CHOOSE A REACTION")
                            .font(.caption.bold()).tracking(2)
                        ForEach(NeutReaction.allCases) { candidate in
                            Button {
                                reaction = candidate
                                notice = ""
                            } label: {
                                HStack {
                                    Circle().fill(candidate.color).frame(width: 27)
                                    Text(candidate.rawValue).font(.headline)
                                    Spacer()
                                    if candidate == reaction {
                                        Image(systemName: "checkmark.circle.fill")
                                    }
                                }
                                .foregroundStyle(.black)
                                .padding(16)
                                .background(candidate.color.opacity(candidate == reaction ? 1 : 0.28),
                                            in: RoundedRectangle(cornerRadius: 15))
                            }
                            .buttonStyle(.plain)
                        }
                        Toggle("Laureate", isOn: $showLaureate).tint(NeutPalette.pink)
                        if showLaureate {
                            TextField("Enter formula", text: $formula)
                                .textFieldStyle(.roundedBorder)
                                .foregroundStyle(.black)
                        } else {
                            Text("VISUAL CALCULATOR")
                                .font(.caption2.bold()).tracking(2)
                            HStack {
                                ForEach(["+", "−", "×", "÷"], id: \.self) { sign in
                                    Button(sign) { notice = "Calculator: \(sign)" }
                                        .font(.title2.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(9)
                                        .background(.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                        Spacer(minLength: 0)
                        primaryButton("React!", icon: "bolt.fill", color: NeutPalette.yellow) {
                            notice = "\(reaction.rawValue) — simulated"
                        }
                        .foregroundStyle(.black)
                    }
                    .frame(maxWidth: 340)
                }
                .padding(24)
            }
            .foregroundStyle(.black)
        }
    }

    private var table: some View {
        GeometryReader { geo in
            ZStack {
                NeutPalette.paper
                VStack(alignment: .leading, spacing: 13) {
                    HStack {
                        Button("← Menu") { page = .menu }.font(.headline)
                        Spacer()
                        Text("AUROS \(auros)")
                            .font(.headline.monospacedDigit())
                            .padding(9)
                            .background(NeutPalette.yellow, in: Capsule())
                    }
                    Text("Elements.")
                        .font(.system(size: geo.size.width < 700 ? 38 : 54, weight: .black))
                    HStack(alignment: .top, spacing: 18) {
                        ScrollView([.horizontal, .vertical]) {
                            ElementGrid(selected: $selectedElement)
                                .frame(width: 750, height: 300)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        VStack(alignment: .leading, spacing: 12) {
                            Text(selectedElement)
                                .font(.system(size: 65, weight: .black))
                            Text("SELECTED ELEMENT")
                                .font(.caption.bold()).tracking(2)
                            primaryButton("Add to cart", icon: "cart.badge.plus", color: NeutPalette.pink) {
                                cart.append(selectedElement)
                                notice = "Added \(selectedElement)"
                            }
                            Text("CART / \(cart.count)")
                                .font(.headline)
                            primaryButton("Checkout", icon: "arrow.right", color: NeutPalette.yellow) {
                                notice = "Checkout simulated — no transaction"
                            }
                            Button("Fund — one-time unlock") {
                                notice = "Fund purchase simulated"
                            }
                            .font(.subheadline.bold())
                            Spacer(minLength: 0)
                        }
                        .frame(width: min(250, geo.size.width * 0.32))
                    }
                }
                .padding(23)
                .foregroundStyle(.black)
            }
        }
    }

    private func primaryButton(_ title: String, icon: String, color: Color,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).font(.system(size: 26, weight: .black))
                Spacer()
                Image(systemName: icon).font(.title2.bold())
            }
            .padding(.horizontal, 20).frame(height: 62)
            .background(color, in: RoundedRectangle(cornerRadius: 19))
        }
        .buttonStyle(.plain)
        .foregroundStyle(.black)
    }

    private func menuButton(_ title: String, icon: String,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).font(.system(size: 22, weight: .bold))
                Spacer()
                Image(systemName: icon)
            }
            .padding(.horizontal, 20).frame(height: 58)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.2)))
        }
        .buttonStyle(.plain)
    }
}

struct NeutBrand: View {
    var body: some View {
        HStack(spacing: 13) {
            Circle()
                .fill(
                    RadialGradient(colors: [.white, NeutPalette.yellow, NeutPalette.pink,
                                            NeutPalette.violet], center: .topLeading,
                                   startRadius: 0, endRadius: 100)
                )
                .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 2))
                .frame(width: 95, height: 95)
            Text("Neut")
                .font(.system(size: 77, weight: .black, design: .rounded))
                .tracking(-5)
                .foregroundStyle(NeutPalette.brand)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .accessibilityLabel("Neut")
    }
}

struct NeutSpaceBackground: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                NeutPalette.ink
                RadialGradient(colors: [NeutPalette.pink.opacity(0.5), .clear],
                               center: .bottomTrailing, startRadius: 0,
                               endRadius: geo.size.width * 0.65)
                RadialGradient(colors: [NeutPalette.violet.opacity(0.4), .clear],
                               center: .top, startRadius: 0,
                               endRadius: geo.size.width * 0.55)
                Canvas { context, size in
                    for i in 0..<185 {
                        let x = CGFloat((i * 733 + 47) % 997) / 997 * size.width
                        let y = CGFloat((i * 421 + 97) % 991) / 991 * size.height
                        let r: CGFloat = i % 17 == 0 ? 1.4 : 0.45
                        context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                                     with: .color(.white.opacity(i % 5 == 0 ? 0.8 : 0.35)))
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct TunnelRings: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<16, id: \.self) { i in
                    let fraction = pow(0.82, Double(i))
                    Ellipse()
                        .stroke(
                            AngularGradient(colors: [NeutPalette.pink, NeutPalette.yellow,
                                                     NeutPalette.cyan, NeutPalette.violet,
                                                     NeutPalette.pink], center: .center),
                            lineWidth: i == 0 ? 5 : 2
                        )
                        .frame(width: geo.size.width * fraction,
                               height: geo.size.height * fraction)
                        .offset(x: CGFloat(i) * 3, y: CGFloat(i) * -1.5)
                        .opacity(0.85)
                }
                Circle()
                    .fill(.black)
                    .frame(width: 20, height: 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct IcePattern: View {
    var body: some View {
        Canvas { context, size in
            for i in 0..<30 {
                let x = CGFloat((i * 311) % 997) / 997 * size.width
                let y = CGFloat((i * 619) % 991) / 991 * size.height
                var path = Path()
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + CGFloat(i % 4 + 1) * 15,
                                         y: y - CGFloat(i % 6 + 1) * 13))
                path.addLine(to: CGPoint(x: x + CGFloat(i % 7 + 1) * 8,
                                         y: y + CGFloat(i % 3 + 1) * 22))
                path.closeSubpath()
                context.fill(path, with: .color(.cyan.opacity(0.06)))
                context.stroke(path, with: .color(.white.opacity(0.5)), lineWidth: 0.7)
            }
        }
    }
}

struct DirectionalStick: View {
    let onChange: (CGSize) -> Void
    @State private var offset: CGSize = .zero

    var body: some View {
        GeometryReader { geo in
            let diameter = min(geo.size.width, geo.size.height)
            ZStack {
                Circle().fill(.black.opacity(0.15))
                Circle().stroke(.white.opacity(0.6), lineWidth: 2)
                Circle().stroke(.white.opacity(0.32), lineWidth: 1)
                    .padding(diameter * 0.2)
                Circle().fill(NeutPalette.yellow)
                    .frame(width: diameter * 0.23, height: diameter * 0.23)
                    .offset(offset)
            }
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { v in
                        let limit = diameter * 0.55
                        offset = CGSize(width: min(max(v.translation.width, -limit), limit),
                                        height: min(max(v.translation.height, -limit), limit))
                        onChange(CGSize(width: offset.width / limit,
                                        height: -offset.height / limit))
                    }
                    .onEnded { _ in
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                            offset = .zero
                        }
                        onChange(.zero)
                    }
            )
        }
    }
}

struct ElementGrid: View {
    @Binding var selected: String
    private let rows: [[String]] = [
        ["H", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "He"],
        ["Li", "Be", "", "", "", "", "", "", "", "", "", "", "B", "C", "N", "O", "F", "Ne"],
        ["Na", "Mg", "", "", "", "", "", "", "", "", "", "", "Al", "Si", "P", "S", "Cl", "Ar"],
        ["K", "Ca", "Sc", "Ti", "V", "Cr", "Mn", "Fe", "Co", "Ni", "Cu", "Zn", "Ga", "Ge", "As", "Se", "Br", "Kr"],
        ["Rb", "Sr", "Y", "Zr", "Nb", "Mo", "Tc", "Ru", "Rh", "Pd", "Ag", "Cd", "In", "Sn", "Sb", "Te", "I", "Xe"],
        ["Cs", "Ba", "La", "Hf", "Ta", "W", "Re", "Os", "Ir", "Pt", "Au", "Hg", "Tl", "Pb", "Bi", "Po", "At", "Rn"],
        ["Fr", "Ra", "Ac", "Rf", "Db", "Sg", "Bh", "Hs", "Mt", "Ds", "Rg", "Cn", "Nh", "Fl", "Mc", "Lv", "Ts", "Og"]
    ]
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(rows.indices, id: \.self) { r in
                HStack(spacing: 3) {
                    ForEach(rows[r].indices, id: \.self) { c in
                        let symbol = rows[r][c]
                        if symbol.isEmpty {
                            Color.clear.frame(width: 38, height: 38)
                        } else {
                            Button { selected = symbol } label: {
                                Text(symbol)
                                    .font(.system(size: 12, weight: .bold))
                                    .frame(width: 38, height: 38)
                                    .background(
                                        selected == symbol ? NeutPalette.yellow :
                                        (c < 2 ? NeutPalette.pink.opacity(0.55) :
                                         c < 12 ? NeutPalette.cyan.opacity(0.7) :
                                         NeutPalette.violet.opacity(0.4)),
                                        in: RoundedRectangle(cornerRadius: 5)
                                    )
                                    .overlay(RoundedRectangle(cornerRadius: 5)
                                        .stroke(selected == symbol ? .black : .clear, lineWidth: 2))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            Text("Prototype subset: main-table rows only")
                .font(.caption2).foregroundStyle(.secondary)
                .padding(.top, 6)
        }
    }
}
