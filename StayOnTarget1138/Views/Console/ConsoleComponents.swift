import SwiftUI

// MARK: - Retro CRT Bezel & Scanline Overlay
struct RetroCRTFrame<Content: View>: View {
    let palette: ColorPalette
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            palette.background

            content()

            // CRT Scanlines Overlay
            Canvas { ctx, size in
                var y: CGFloat = 0
                while y < size.height {
                    ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)), with: .color(Color.black.opacity(0.28)))
                    y += 4
                }
            }
            .allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(palette.primary.opacity(0.75), lineWidth: 2.2)
                .shadow(color: palette.glow, radius: 10)
        )
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(palette.crtBezel)
                .overlay(RoundedRectangle(cornerRadius: 26).stroke(Color.white.opacity(0.08), lineWidth: 1))
        )
    }
}

// MARK: - Glowing 7-Segment LED Clock & Tactical Date
struct DigitalLedClockView: View {
    let palette: ColorPalette
    let onDateTapped: () -> Void

    @State private var is24Hour = true

    private static let formatter24: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()

    private static let formatter12: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "hh:mm:ss a"
        return df
    }()

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MM dd yy"
        return df
    }()

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { context in
            let now = context.date
            let timeString = (is24Hour ? Self.formatter24 : Self.formatter12).string(from: now)
            let dateString = Self.dateFormatter.string(from: now)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("CHRONOMETER (\(is24Hour ? "24H" : "12H"))")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(palette.primary.opacity(0.65))
                    Text(timeString)
                        .font(.system(size: 28, weight: .black, design: .monospaced))
                        .foregroundColor(palette.primary)
                        .shadow(color: palette.glow, radius: 8)
                }
                .onTapGesture {
                    is24Hour.toggle()
                    RetroAudioSynthesizer.shared.playBeep(freq: 1040)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("MISSION DATE ▸")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(palette.secondary.opacity(0.8))
                    Text(dateString)
                        .font(.system(size: 18, weight: .heavy, design: .monospaced))
                        .foregroundColor(palette.secondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 10).stroke(palette.primary.opacity(0.45), lineWidth: 1))
                .onTapGesture {
                    RetroAudioSynthesizer.shared.playBeep(freq: 780)
                    onDateTapped()
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14).fill(palette.crtBezel))
        }
    }
}

// MARK: - Interactive Digital Crown Knob
struct DigitalCrownKnobView: View {
    let palette: ColorPalette
    let onRotateStep: (Int) -> Void

    @ObservedObject private var audio = RetroAudioSynthesizer.shared
    @State private var dialAngle: Double = 0
    @State private var accumulatedDrag: CGFloat = 0

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(palette.crtBezel)
                    .frame(width: 54, height: 54)
                    .overlay(Circle().stroke(palette.primary, lineWidth: 2))

                ForEach(0..<12, id: \.self) { i in
                    Rectangle()
                        .fill(palette.primary.opacity(i == 0 ? 1.0 : 0.45))
                        .frame(width: 2.5, height: i == 0 ? 11 : 6)
                        .offset(y: -20)
                        .rotationEffect(.degrees(Double(i) * 30 + dialAngle))
                }
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let delta = value.translation.height - accumulatedDrag
                        if abs(delta) > 18 {
                            let step = delta > 0 ? 1 : -1
                            dialAngle += Double(step * 30)
                            accumulatedDrag = value.translation.height
                            RetroAudioSynthesizer.shared.playRadioCallout()
                            onRotateStep(step)
                        }
                    }
                    .onEnded { _ in accumulatedDrag = 0 }
            )
            .onTapGesture {
                dialAngle += 30
                RetroAudioSynthesizer.shared.playRadioCallout()
                onRotateStep(1)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("DIGITAL CROWN")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(palette.primary.opacity(0.7))
                Text(audio.lastCallout)
                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                    .foregroundColor(palette.secondary)
                    .lineLimit(1)
            }
        }
    }
}

// MARK: - Star Wars 3D Crawl Mission Briefing Sheet
struct MissionBriefingView: View {
    let palette: ColorPalette
    @Environment(\.dismiss) var dismiss
    @State private var crawlOffset: CGFloat = 220

    var body: some View {
        ZStack {
            palette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("MISSION BRIEFING // EPISODE IV")
                        .font(.system(size: 14, weight: .heavy, design: .monospaced))
                        .foregroundColor(palette.primary)
                    Spacer()
                    Button("CLOSE [X]") {
                        RetroAudioSynthesizer.shared.playBeep()
                        dismiss()
                    }
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(palette.secondary)
                }
                .padding()
                .background(palette.crtBezel)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        Text("STAY ON TARGET 1138")
                            .font(.system(size: 24, weight: .black, design: .monospaced))
                            .foregroundColor(palette.primary)

                        Text("TACTICAL SQUADRON SCHEDULE")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(palette.secondary)

                        ForEach(MissionItem.sampleMissions) { m in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("[\(m.time)] \(m.code)")
                                        .font(.system(size: 13, weight: .black, design: .monospaced))
                                        .foregroundColor(palette.secondary)
                                    Spacer()
                                    Text(m.sector)
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(palette.primary.opacity(0.7))
                                }
                                Text(m.title)
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(palette.primary)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: 10).stroke(palette.primary.opacity(0.45), lineWidth: 1))
                        }
                    }
                    .padding(22)
                    .rotation3DEffect(.degrees(22), axis: (x: 1, y: 0, z: 0))
                    .offset(y: crawlOffset)
                }
                .onAppear {
                    crawlOffset = 220
                    DispatchQueue.main.async {
                        withAnimation(.easeOut(duration: 2.2)) {
                            crawlOffset = 0
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Biometric Telemetry Sheet
struct TelemetrySheetView: View {
    let palette: ColorPalette
    @Binding var fitness: FitnessData
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            palette.background.ignoresSafeArea()

            VStack(spacing: 16) {
                HStack {
                    Text("BIOMETRIC TELEMETRY // DS-1 SYNC")
                        .font(.system(size: 14, weight: .heavy, design: .monospaced))
                        .foregroundColor(palette.primary)
                    Spacer()
                    Button("DONE") {
                        RetroAudioSynthesizer.shared.playBeep()
                        dismiss()
                    }
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(palette.secondary)
                }
                .padding()
                .background(palette.crtBezel)

                ScrollView {
                    VStack(spacing: 16) {
                        telemetrySlider(title: "MOVE (KCAL)", value: $fitness.moveKcal, range: 0...800, suffix: "kcal")
                        telemetrySlider(title: "EXERCISE (MIN)", value: $fitness.exerciseMinutes, range: 0...60, suffix: "min")
                        telemetrySlider(title: "STAND (HOURS)", value: $fitness.standHours, range: 0...16, suffix: "hr")

                        HStack {
                            statBox(label: "STEPS", value: "\(fitness.steps)")
                            statBox(label: "REST HR", value: "\(fitness.restingHeartRate) BPM")
                            statBox(label: "SLEEP", value: String(format: "%.1fh", fitness.sleepHours))
                        }

                        Button {
                            RetroAudioSynthesizer.shared.playTargetLockSiren()
                            fitness.steps += Int.random(in: 120...450)
                            fitness.moveKcal = min(fitness.moveGoal, fitness.moveKcal + 45)
                            fitness.exerciseMinutes = min(fitness.exerciseGoal, fitness.exerciseMinutes + 5)
                            fitness.standHours = min(fitness.standGoal, fitness.standHours + 1)
                        } label: {
                            Text("SYNC HEALTH TELEMETRY ⚡")
                                .font(.system(size: 14, weight: .black, design: .monospaced))
                                .foregroundColor(palette.background)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 12).fill(palette.primary))
                        }
                    }
                    .padding()
                }
            }
        }
    }

    private func telemetrySlider(title: String, value: Binding<Double>, range: ClosedRange<Double>, suffix: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text("\(Int(value.wrappedValue)) \(suffix)")
                    .foregroundColor(palette.secondary)
            }
            .font(.system(size: 12, weight: .bold, design: .monospaced))
            .foregroundColor(palette.primary)

            Slider(value: value, in: range)
                .tint(palette.primary)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(palette.crtBezel))
    }

    private func statBox(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(palette.primary.opacity(0.7))
            Text(value)
                .font(.system(size: 15, weight: .black, design: .monospaced))
                .foregroundColor(palette.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 10).stroke(palette.primary.opacity(0.4), lineWidth: 1))
    }
}
