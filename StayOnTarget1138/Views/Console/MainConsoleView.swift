import SwiftUI

struct MainConsoleView: View {
    @StateObject private var motion = MotionSensorManager()
    @ObservedObject private var audio = RetroAudioSynthesizer.shared

    @State private var palette: ColorPalette = .amber
    @State private var mode: TargetingMode = .anq36
    @State private var fitness = FitnessData()
    @State private var showBriefing = false
    @State private var showTelemetry = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                palette.background.ignoresSafeArea()

                if geo.size.width > geo.size.height {
                    // LANDSCAPE 3-SCREEN COCKPIT MODE
                    landscapeCockpit
                } else {
                    // PORTRAIT HANDHELD TARGETING CONSOLE
                    portraitConsole
                }
            }
        }
        .onAppear { motion.start() }
        .onDisappear { motion.stop() }
        .sheet(isPresented: $showBriefing) {
            MissionBriefingView(palette: palette)
        }
        .sheet(isPresented: $showTelemetry) {
            TelemetrySheetView(palette: palette, fitness: $fitness)
        }
    }

    // MARK: - Portrait Console
    private var portraitConsole: some View {
        VStack(spacing: 12) {
            // Top Tactical Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("STAY ON TARGET 1138")
                        .font(.system(size: 15, weight: .black, design: .monospaced))
                        .foregroundColor(palette.primary)
                    Text("\(mode.rawValue) — \(mode.title)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(palette.secondary)
                }

                Spacer()

                HStack(spacing: 8) {
                    Button {
                        showTelemetry = true
                        audio.playBeep(freq: 920)
                    } label: {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(palette.primary)
                            .frame(width: 36, height: 36)
                            .background(RoundedRectangle(cornerRadius: 10).stroke(palette.primary.opacity(0.6), lineWidth: 1.5))
                    }

                    Button {
                        audio.isMuted.toggle()
                    } label: {
                        Image(systemName: audio.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(audio.isMuted ? .gray : palette.primary)
                            .frame(width: 36, height: 36)
                            .background(RoundedRectangle(cornerRadius: 10).stroke(palette.primary.opacity(0.6), lineWidth: 1.5))
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)

            // Main Vector CRT Display
            RetroCRTFrame(palette: palette) {
                activeDisplay
            }
            .frame(maxHeight: .infinity)
            .padding(.horizontal, 10)

            // Digital LED Clock & Mission Date
            DigitalLedClockView(palette: palette) {
                showBriefing = true
            }
            .padding(.horizontal, 12)

            // Mode Selector Strip (5 Modes)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(TargetingMode.allCases) { m in
                        Button {
                            mode = m
                            audio.playBeep(freq: 860)
                        } label: {
                            Text(m.rawValue)
                                .font(.system(size: 12, weight: .black, design: .monospaced))
                                .foregroundColor(mode == m ? palette.background : palette.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(mode == m ? palette.primary : palette.crtBezel)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.primary.opacity(0.5), lineWidth: 1))
                                )
                        }
                    }
                }
                .padding(.horizontal, 12)
            }

            // Bottom Deck: Digital Crown + 4 Color Palettes
            HStack {
                DigitalCrownKnobView(palette: palette) { step in
                    let all = TargetingMode.allCases
                    if let idx = all.firstIndex(of: mode) {
                        let next = (idx + step + all.count) % all.count
                        mode = all[next]
                    }
                }

                Spacer()

                HStack(spacing: 8) {
                    ForEach(ColorPalette.allCases) { p in
                        Circle()
                            .fill(p.primary)
                            .frame(width: 24, height: 24)
                            .overlay(Circle().stroke(Color.white, lineWidth: palette == p ? 2.5 : 0))
                            .onTapGesture {
                                palette = p
                                audio.playBeep(freq: 1120)
                            }
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
        }
    }

    // MARK: - Landscape 3-Screen Cockpit Mode
    private var landscapeCockpit: some View {
        VStack(spacing: 8) {
            HStack {
                Text("COCKPIT MULTI-DISPLAY // STAY ON TARGET 1138")
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(palette.primary)
                Spacer()
                HStack(spacing: 8) {
                    ForEach(ColorPalette.allCases) { p in
                        Circle()
                            .fill(p.primary)
                            .frame(width: 18, height: 18)
                            .overlay(Circle().stroke(.white, lineWidth: palette == p ? 2 : 0))
                            .onTapGesture { palette = p; audio.playBeep() }
                    }
                    Button("BRIEFING") { showBriefing = true }
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(palette.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(RoundedRectangle(cornerRadius: 6).stroke(palette.primary, lineWidth: 1))
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 6)

            HStack(spacing: 8) {
                RetroCRTFrame(palette: palette) {
                    BaseTrackerDisplayView(palette: palette)
                }
                RetroCRTFrame(palette: palette) {
                    TunnelDisplayView(palette: palette, tiltOffset: CGSize(width: motion.tiltX, height: motion.tiltY))
                }
                .frame(maxWidth: .infinity)
                RetroCRTFrame(palette: palette) {
                    OrbitalApproachDisplayView(palette: palette, fitness: fitness)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
        }
    }

    @ViewBuilder
    private var activeDisplay: some View {
        switch mode {
        case .anq36:
            TunnelDisplayView(palette: palette, tiltOffset: CGSize(width: motion.tiltX, height: motion.tiltY))
        case .ts7b:
            RangeGridDisplayView(palette: palette)
        case .ds1:
            OrbitalApproachDisplayView(palette: palette, fitness: fitness)
        case .yv4:
            BaseTrackerDisplayView(palette: palette)
        case .tb12:
            CombatInterceptorDisplayView(palette: palette)
        }
    }
}
