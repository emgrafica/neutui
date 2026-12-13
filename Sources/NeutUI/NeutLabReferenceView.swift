import SwiftUI
import RealityKit

/// Laboratory reference composition, December 2026.
/// All controls are native SwiftUI. The reactor remains a true RealityKit scene.
/// Wide layouts follow the approved art direction; small phones can pan the
/// full-size laboratory rather than squeezing interactive targets to tiny sizes.
struct NeutLabReferenceView: View {
    @Binding var reaction: NeutReaction
    @Binding var laureate: Bool
    @Binding var formula: String
    let onBack: () -> Void
    let onRun: () -> Void

    @State private var calculator = ""
    @State private var showingWarning = false
    @State private var showingPulse = false
    @State private var experimentalResult = "REACTOR STABLE"
    @State private var stability: Double = 0.76
    @State private var selectedMode: LabMode = .play

    private enum LabMode: String, CaseIterable {
        case play = "Play", laureate = "Laureate", learn = "Learn"
    }

    private let ink = Color(red: 0.065, green: 0.055, blue: 0.08)
    private let pink = Color(red: 1.0, green: 0.0, blue: 0.57)
    private let yellow = Color(red: 1.0, green: 0.94, blue: 0.0)
    private let cyan = Color(red: 0.0, green: 0.94, blue: 0.96)
    private let lilac = Color(red: 0.79, green: 0.44, blue: 1.0)

    var body: some View {
        GeometryReader { available in
            ScrollView([.horizontal, .vertical]) {
                VStack(spacing: 17) {
                    upperLayout
                        .frame(height: 445)
                    bottomLayout
                        .frame(height: 240)
                }
                .padding(22)
                .frame(width: max(1244, available.size.width),
                       alignment: .topLeading)
                .frame(minHeight: available.size.height, alignment: .top)
            }
            .background(Color(red: 0.99, green: 0.987, blue: 0.995))
        }
        .foregroundStyle(ink)
        .preferredColorScheme(.light)
    }

    private var upperLayout: some View {
        HStack(alignment: .top, spacing: 15) {
            leftInformation
                .frame(width: 290)
            reactor
                .frame(width: 370)
            rightControls
                .frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }

    private var leftInformation: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Text("Neut")
                    .font(.system(size: 66, weight: .black, design: .rounded))
                    .tracking(-5)
                    .foregroundStyle(NeutPalette.brand)
                Spacer(minLength: 0)
                Text("TM").font(.system(size: 8, weight: .bold))
                    .padding(.top, 9)
            }
            Text("Laboratory")
                .font(.system(size: 32, weight: .black))
                .tracking(-1.5)
            Text("PARTICLE SYNTHESIS LAB")
                .font(.system(size: 10, weight: .semibold))
                .tracking(2.4)
                .padding(.top, 4)

            Rectangle().fill(ink.opacity(0.18))
                .frame(height: 1).padding(.vertical, 22)

            overline("NEXT TRANSIT")
            Text("02/18")
                .font(.system(size: 65, weight: .black))
                .tracking(-2)
                .foregroundStyle(pink)
                .padding(.top, 6)

            Rectangle().fill(ink.opacity(0.18))
                .frame(height: 1).padding(.vertical, 11)

            overline("REACTOR STATE")
            HStack(spacing: 10) {
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(ink.opacity(0.07))
                        Capsule().fill(LinearGradient(
                            colors: [cyan, .green, yellow, .orange, pink],
                            startPoint: .leading, endPoint: .trailing))
                            .frame(width: proxy.size.width * stability)
                    }
                }
                .frame(height: 13)
                Text("\(Int(stability * 100))%")
                    .font(.system(size: 21, weight: .black, design: .rounded))
                    .monospacedDigit()
            }
            .padding(.top, 10)
            HStack {
                overline("STABILITY")
                Spacer()
                ForEach(0..<4) { i in
                    Circle()
                        .fill(i < Int(stability * 4.5) ? pink : ink.opacity(0.13))
                        .frame(width: 12, height: 12)
                }
            }
            .padding(.top, 14)
            HStack {
                overline("YIELD")
                Spacer()
                Text("× 1.4").font(.system(size: 21, weight: .bold))
            }
            .padding(.top, 5)
            Spacer(minLength: 8)
            HStack(spacing: 10) {
                Image(systemName: showingWarning ? "exclamationmark.triangle.fill" : "bolt.fill")
                    .foregroundStyle(showingWarning ? .orange : yellow)
                Text(experimentalResult)
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
            }
            .padding(.horizontal, 12).frame(height: 38)
            .background(.white, in: Capsule())
            .shadow(color: ink.opacity(0.08), radius: 8, y: 3)
        }
    }

    private var reactor: some View {
        ZStack {
            // The very pale backing keeps the glass physically legible on white.
            RoundedRectangle(cornerRadius: 30)
                .fill(LinearGradient(
                    colors: [.white, Color(red: 0.97, green: 0.95, blue: 1.0)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
            Ellipse().fill(pink.opacity(0.17))
                .frame(width: 285, height: 44)
                .blur(radius: 21)
                .offset(y: 180)
            Ellipse().stroke(pink.opacity(0.4), lineWidth: 3)
                .frame(width: 305, height: 59)
                .blur(radius: 3)
                .offset(y: 174)
            Ellipse().stroke(cyan.opacity(0.7), lineWidth: 2)
                .frame(width: 325, height: 71)
                .offset(y: 174)
            ReactorSceneView(reaction: reaction, pulse: showingPulse)
                .frame(width: 365, height: 425)
                .allowsHitTesting(true)
            VStack {
                HStack {
                    Spacer()
                    overline("TITANIUM / GLASS")
                        .padding(.horizontal, 9)
                        .padding(.vertical, 7)
                        .background(.white.opacity(0.73), in: Capsule())
                }
                Spacer()
            }
            .padding(8)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .accessibilityLabel("Interactive three-dimensional titanium and glass reactor")
    }

    private var rightControls: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Spacer()
                overline("LAB")
                Rectangle().fill(ink).frame(width: 46, height: 1)
                overline("TRANSIT 02")
                Button(action: onBack) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .frame(width: 30, height: 30)
                        .background(.white, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close laboratory")
            }
            Text("Choose a reaction")
                .font(.system(size: 32, weight: .black))
                .tracking(-1.4)
            overline("CONFIGURE  ·  MIX  ·  LAUNCH")
            Rectangle().fill(ink.opacity(0.13)).frame(height: 1)
                .padding(.vertical, 4)

            HStack(spacing: 11) {
                choice(.fusion, tint: cyan)
                choice(.fission, tint: yellow)
                choice(.beta, tint: lilac)
            }
            .frame(height: 152)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(reaction.rawValue)
                        .font(.system(size: 23, weight: .black))
                    Spacer()
                    Text("More").foregroundStyle(.purple)
                        .font(.system(size: 13, weight: .bold))
                    Image(systemName: "chevron.down")
                        .font(.caption.bold()).foregroundStyle(.purple)
                }
                HStack {
                    Text(reaction == .fusion ? "Combine particles to create\na new energy state." :
                         reaction == .fission ? "Split an unstable nucleus\nand release energy." :
                         "Change the nuclear state\nthrough beta decay.")
                        .font(.system(size: 13))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    ReactionArt(reaction: reaction)
                        .frame(width: 125, height: 55)
                }
            }
            .padding(15)
            .frame(maxWidth: .infinity, minHeight: 99)
            .referenceGlass(corner: 23)

            HStack(spacing: 8) {
                ForEach(LabMode.allCases, id: \.self) { mode in
                    Button {
                        selectedMode = mode
                        laureate = mode == .laureate
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: mode == .play ? "gamecontroller" :
                                  mode == .laureate ? "sparkles" : "graduationcap")
                            Text(mode.rawValue)
                                .font(.system(size: 14, weight: .bold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .foregroundStyle(selectedMode == mode && mode == .laureate ?
                                         .white : ink)
                        .background(selectedMode == mode ?
                                    (mode == .laureate ? pink : Color.white) :
                                    Color.clear,
                                    in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(7)
            .referenceGlass(corner: 25)
        }
    }

    private func choice(_ option: NeutReaction, tint: Color) -> some View {
        Button {
            reaction = option
            showingWarning = false
            experimentalResult = "REACTOR STABLE"
        } label: {
            VStack(spacing: 12) {
                ReactionArt(reaction: option)
                    .frame(height: 69)
                Text(option.rawValue)
                    .font(.system(size: 21, weight: .black))
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(tint.opacity(reaction == option ? 1 : 0.75),
                        in: RoundedRectangle(cornerRadius: 25))
            .overlay(RoundedRectangle(cornerRadius: 25)
                .stroke(.white.opacity(reaction == option ? 0.95 : 0.4), lineWidth: 3))
            .shadow(color: tint.opacity(reaction == option ? 0.42 : 0.1),
                    radius: reaction == option ? 15 : 6, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select \(option.rawValue)")
    }

    private var bottomLayout: some View {
        HStack(alignment: .top, spacing: 14) {
            calculatorPad
                .frame(width: 282)
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Laureate Formula")
                        .font(.system(size: 19, weight: .black))
                        .foregroundStyle(pink)
                    HStack {
                        TextField("Enter a formula…", text: $formula)
                            .font(.system(size: 19, weight: .semibold, design: .monospaced))
                            .tint(pink)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .foregroundStyle(.white)
                        Image(systemName: "viewfinder")
                            .font(.title2).foregroundStyle(.white)
                    }
                    .padding(17)
                    .background(LinearGradient(
                        colors: [Color(red: 0.69, green: 0.19, blue: 0.75),
                                 Color(red: 0.22, green: 0.18, blue: 0.59)],
                        startPoint: .leading, endPoint: .trailing),
                        in: RoundedRectangle(cornerRadius: 23))
                    .overlay(RoundedRectangle(cornerRadius: 23)
                        .stroke(.white.opacity(0.65), lineWidth: 2))
                    .shadow(color: pink.opacity(0.4), radius: 12, y: 4)
                }
                .padding(14).referenceGlass(corner: 23)
                Button {
                    if laureate && formula.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        showingWarning = true
                        experimentalResult = "FORMULA REQUIRED"
                        stability = 0.42
                    } else {
                        showingPulse.toggle()
                        showingWarning = false
                        experimentalResult = reaction.rawValue.uppercased() + " ACTIVE"
                        stability = 0.9
                        onRun()
                    }
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "play.fill")
                        Text("Run Experiment")
                    }
                    .font(.system(size: 26, weight: .black))
                    .frame(maxWidth: .infinity, minHeight: 70)
                    .foregroundStyle(.black)
                    .background(yellow, in: Capsule())
                    .shadow(color: yellow.opacity(0.4), radius: 12, y: 4)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Run experiment")
            }
            .frame(maxWidth: .infinity)
            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    Image(systemName: showingWarning ? "exclamationmark.triangle.fill" :
                          "bolt.fill")
                        .foregroundStyle(.orange)
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(showingWarning ? "Mix unstable" : "Reactor stable")
                            .font(.system(size: 14, weight: .black))
                        Text(showingWarning ? "Adjust formula" : "Ready to experiment")
                            .font(.system(size: 12))
                    }
                    Spacer()
                    Image(systemName: "burst.fill")
                        .foregroundStyle(.orange)
                }
                .padding(13).referenceGlass(corner: 22)
                HStack {
                    Button {
                        stability = 0.76
                        showingWarning = false
                        experimentalResult = "REACTOR STABLE"
                        formula = ""
                        calculator = ""
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.title2).frame(width: 52, height: 52)
                    }
                    Button(action: onBack) {
                        Image(systemName: "gearshape")
                            .font(.title2).frame(width: 52, height: 52)
                    }
                }
                .buttonStyle(.plain)
                .referenceGlass(corner: 30)
            }
            .frame(width: 225)
        }
    }

    private var calculatorPad: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Calculator").font(.system(size: 19, weight: .black))
            let rows = [["7", "8", "9", "÷"],
                        ["4", "5", "6", "×"],
                        ["1", "2", "3", "−"],
                        ["0", ".", "=", "+"]]
            ForEach(rows.indices, id: \.self) { row in
                HStack(spacing: 7) {
                    ForEach(rows[row], id: \.self) { key in
                        Button {
                            if key == "=" {
                                formula = calculator
                            } else {
                                calculator += key
                                formula = calculator
                            }
                        } label: {
                            Text(key)
                                .font(.system(size: 20, weight: .bold))
                                .frame(maxWidth: .infinity, minHeight: 36)
                                .background("÷×−+".contains(key) ? cyan :
                                            key == "=" ? pink : Color.white,
                                            in: Capsule())
                                .foregroundStyle(key == "=" ? .white : ink)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Calculator \(key)")
                    }
                }
            }
        }
        .padding(13)
        .referenceGlass(corner: 24)
    }

    private func overline(_ value: String) -> some View {
        Text(value)
            .font(.system(size: 11, weight: .bold))
            .tracking(1.7)
            .lineLimit(1)
    }
}

private struct ReactionArt: View {
    let reaction: NeutReaction
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if reaction == .fusion {
                    Circle().fill(Color.yellow)
                        .frame(width: 37, height: 37).offset(x: -17, y: 5)
                    Circle().fill(Color.pink)
                        .frame(width: 52, height: 52).offset(x: 12, y: -3)
                    Circle().stroke(.white.opacity(0.7), lineWidth: 1.6)
                        .frame(width: 52, height: 52).offset(x: 12, y: -3)
                } else if reaction == .fission {
                    Circle().fill(Color.pink)
                        .frame(width: 43, height: 43).offset(x: -17)
                    Circle().fill(Color.orange)
                        .frame(width: 40, height: 40).offset(x: 18)
                    Image(systemName: "arrow.left")
                        .offset(x: -46).font(.headline.bold())
                    Image(systemName: "arrow.right")
                        .offset(x: 46).font(.headline.bold())
                } else {
                    Circle().fill(Color.purple)
                        .frame(width: 43, height: 43).offset(x: -24)
                    Image(systemName: "arrow.right")
                        .offset(x: 8).font(.headline.bold())
                    Circle().fill(Color.purple)
                        .frame(width: 17, height: 17).offset(x: 41)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .accessibilityHidden(true)
    }
}

private struct ReferenceGlass: ViewModifier {
    let corner: CGFloat
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: RoundedRectangle(cornerRadius: corner))
        } else {
            content
                .background(.regularMaterial,
                            in: RoundedRectangle(cornerRadius: corner))
                .overlay(RoundedRectangle(cornerRadius: corner)
                    .stroke(.white.opacity(0.65), lineWidth: 1.0))
        }
    }
}

private extension View {
    func referenceGlass(corner: CGFloat) -> some View {
        modifier(ReferenceGlass(corner: corner))
    }
}
