import SwiftUI
import RealityKit

/// iPhone-first Lab, designed for landscape devices without horizontal panning.
/// Uses the same approved Neut visual hierarchy and native iOS 26 glass surfaces.
struct NeutLabCompact: View {
    @Binding var reaction: NeutReaction
    @Binding var laureate: Bool
    @Binding var formula: String
    let onBack: () -> Void
    let onRun: () -> Void

    @State private var activeMode = 1
    @State private var pulse = false
    @State private var status = "Reactor stable"
    @State private var calculation = ""
    @State private var stability = 0.76

    private let ink = Color(red: 0.055, green: 0.04, blue: 0.065)
    private let pink = Color(red: 1, green: 0, blue: 0.58)
    private let yellow = Color(red: 1, green: 0.94, blue: 0)
    private let cyan = Color(red: 0, green: 0.94, blue: 0.96)

    var body: some View {
        GeometryReader { geo in
            let landscape = geo.size.width > 600
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 13) {
                    heading
                    HStack(alignment: .top, spacing: 14) {
                        if landscape {
                            reactorPane
                                .frame(width: max(230, geo.size.width * 0.42),
                                       height: max(244, geo.size.height * 0.66))
                            selections
                                .frame(maxWidth: .infinity)
                        } else {
                            selections.frame(maxWidth: .infinity)
                        }
                    }
                    if !landscape {
                        reactorPane.frame(height: 310)
                    }
                    bottomControls(landscape: landscape)
                }
                .padding(.horizontal, 17)
                .padding(.top, 12)
                .padding(.bottom, 25)
                .frame(maxWidth: .infinity)
            }
            .background(Color(red: 0.99, green: 0.985, blue: 0.995))
        }
        .foregroundStyle(ink)
        .preferredColorScheme(.light)
    }

    private var heading: some View {
        HStack(alignment: .center, spacing: 11) {
            Text("Neut")
                .font(.system(size: 39, weight: .black, design: .rounded))
                .tracking(-3)
                .foregroundStyle(NeutPalette.brand)
            Rectangle().fill(ink.opacity(0.2)).frame(width: 1, height: 34)
            VStack(alignment: .leading, spacing: 1) {
                Text("Laboratory").font(.system(size: 19, weight: .black))
                Text("PARTICLE SYNTHESIS LAB")
                    .font(.system(size: 8, weight: .bold)).tracking(1.7)
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 0) {
                Text("NEXT TRANSIT")
                    .font(.system(size: 9, weight: .bold)).tracking(1.5)
                Text("02/18").font(.system(size: 28, weight: .black))
                    .foregroundStyle(pink)
            }
            Button(action: onBack) {
                Image(systemName: "xmark")
                    .font(.headline.weight(.bold))
                    .frame(width: 36, height: 36)
                    .glassSurface(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to main menu")
        }
    }

    private var reactorPane: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 19)
                .fill(Color.white.opacity(0.45))
            RadialGradient(colors: [pink.opacity(0.12), .clear],
                           center: .bottom, startRadius: 15, endRadius: 200)
                .clipShape(RoundedRectangle(cornerRadius: 19))
            ReactorSceneView(reaction: reaction, pulse: pulse)
                .clipShape(RoundedRectangle(cornerRadius: 19))
            VStack {
                HStack {
                    Text("TITANIUM / GLASS")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .glassSurface(Capsule())
                    Spacer()
                }
                Spacer()
                HStack {
                    Label(status, systemImage: "bolt.fill")
                        .font(.system(size: 11, weight: .bold))
                        .lineLimit(1)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .glassSurface(Capsule())
                    Spacer()
                    Text("\(Int(stability * 100))%")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .padding(9)
                        .glassSurface(Capsule())
                }
            }
            .padding(9)
            .allowsHitTesting(false)
        }
        .accessibilityLabel("Rotatable 3D reactor")
    }

    private var selections: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CHOOSE A REACTION")
                .font(.system(size: 10, weight: .bold)).tracking(1.4)
            Text("Choose a reaction")
                .font(.system(size: 23, weight: .black))
                .tracking(-0.7)
                .minimumScaleFactor(0.8)
                .lineLimit(1)
            HStack(spacing: 7) {
                reactionTile(.fusion, color: cyan)
                reactionTile(.fission, color: yellow)
                reactionTile(.beta, color: Color(red: 0.81, green: 0.55, blue: 0.98))
            }
            .frame(height: 115)
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(reaction.rawValue)
                        .font(.system(size: 19, weight: .black))
                    Spacer()
                    Text("CONFIGURE · MIX · LAUNCH")
                        .font(.system(size: 8, weight: .bold))
                        .tracking(0.5)
                }
                Text(reaction == .fusion ? "Combine particles to create higher energy." :
                     reaction == .fission ? "Split an unstable nucleus to release energy." :
                     "Transform the nuclear state.")
                    .font(.system(size: 12))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(RoundedRectangle(cornerRadius: 17))
            HStack(spacing: 5) {
                modeButton("Play", icon: "gamecontroller", index: 0)
                modeButton("Laureate", icon: "sparkles", index: 1)
                modeButton("Learn", icon: "graduationcap", index: 2)
            }
            .padding(5)
            .glassSurface(Capsule())
        }
    }

    private func reactionTile(_ option: NeutReaction, color: Color) -> some View {
        Button {
            reaction = option
            status = "Reactor stable"
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    Circle().fill(pink)
                        .frame(width: 24, height: 24).offset(x: -9)
                    Circle().fill(option == .beta ? .purple : .yellow)
                        .frame(width: option == .beta ? 13 : 25,
                               height: option == .beta ? 13 : 25)
                        .offset(x: 10)
                }
                .frame(height: 35)
                Text(option.rawValue)
                    .font(.system(size: 14, weight: .black))
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
            }
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(color, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16)
                .stroke(.white, lineWidth: reaction == option ? 3 : 1))
            .shadow(color: color.opacity(0.38), radius: reaction == option ? 10 : 4)
        }
        .buttonStyle(.plain)
    }

    private func modeButton(_ title: String, icon: String, index: Int) -> some View {
        Button {
            activeMode = index
            laureate = index == 1
        } label: {
            Label(title, systemImage: icon)
                .font(.system(size: 11, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, minHeight: 34)
                .foregroundStyle(activeMode == index && index == 1 ? .white : ink)
                .background(activeMode == index ?
                            (index == 1 ? pink : Color.white) : Color.clear,
                            in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func bottomControls(landscape: Bool) -> some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                if landscape {
                    calculatorPad.frame(width: 195)
                }
                VStack(alignment: .leading, spacing: 7) {
                    Text("Laureate Formula")
                        .font(.system(size: 16, weight: .black))
                        .foregroundStyle(pink)
                    HStack(spacing: 5) {
                        TextField("Enter a reaction formula…", text: $formula)
                            .font(.system(size: 16, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.white)
                            .tint(.white)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                        Image(systemName: "viewfinder").foregroundStyle(.white)
                    }
                    .padding(14)
                    .background(LinearGradient(
                        colors: [Color(red: 0.75, green: 0.21, blue: 0.82),
                                 Color(red: 0.19, green: 0.17, blue: 0.6)],
                        startPoint: .leading, endPoint: .trailing),
                        in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.85), lineWidth: 2))
                    .shadow(color: pink.opacity(0.37), radius: 11)
                    Button {
                        if laureate && formula.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            status = "Mix unstable — enter formula"
                            stability = 0.43
                        } else {
                            status = "Reaction active"
                            stability = 0.9
                            pulse.toggle()
                            onRun()
                        }
                    } label: {
                        Label("Run Experiment", systemImage: "play.fill")
                            .font(.system(size: 22, weight: .black))
                            .frame(maxWidth: .infinity, minHeight: 55)
                            .background(yellow, in: Capsule())
                            .foregroundStyle(.black)
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)
            }
            if !landscape { calculatorPad }
        }
        .padding(9)
        .glassSurface(RoundedRectangle(cornerRadius: 24))
    }

    private var calculatorPad: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Calculator").font(.system(size: 15, weight: .black))
            let rows = [["7", "8", "9", "÷"], ["4", "5", "6", "×"],
                        ["1", "2", "3", "−"], ["0", ".", "=", "+"]]
            ForEach(rows.indices, id: \.self) { i in
                HStack(spacing: 4) {
                    ForEach(rows[i], id: \.self) { value in
                        Button {
                            if value == "=" {
                                formula = calculation
                            } else {
                                calculation += value
                                formula = calculation
                            }
                        } label: {
                            Text(value)
                                .font(.system(size: 15, weight: .bold))
                                .frame(maxWidth: .infinity, minHeight: 27)
                                .background(value == "=" ? pink :
                                            "÷×−+".contains(value) ? cyan : .white,
                                            in: Capsule())
                                .foregroundStyle(value == "=" ? .white : ink)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(9)
        .glassSurface(RoundedRectangle(cornerRadius: 17))
    }
}

/// A real iOS 26 Liquid Glass surface, with a pre-iOS-26 fallback.
private struct NeutGlassSurface<S: Shape>: ViewModifier {
    let shape: S
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.regularMaterial, in: shape)
                .overlay(shape.stroke(.white.opacity(0.65), lineWidth: 1))
        }
    }
}

private extension View {
    func glassSurface<S: Shape>(_ shape: S) -> some View {
        modifier(NeutGlassSurface(shape: shape))
    }
}
