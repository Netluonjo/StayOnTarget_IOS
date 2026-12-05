import SwiftUI

// MARK: - 1. ANq 3.6 THE TUNNEL (12-Second Targeting Loop)
struct TunnelDisplayView: View {
    let palette: ColorPalette
    let tiltOffset: CGSize
    @State private var dragOffset: CGSize = .zero
    @State private var lastLockCycle: Int = -1

    private let loopDuration: TimeInterval = 12.0

    var body: some View {
        TimelineView(.animation) { context in
            let elapsed = context.date.timeIntervalSinceReferenceDate
            let cycle = Int(elapsed / loopDuration)
            let scanProgress = (elapsed / loopDuration).truncatingRemainder(dividingBy: 1.0)
            let rangeMeters = max(1138, Int(12000 - scanProgress * (12000 - 1138)))
            let isLocked = scanProgress >= 0.88

            ZStack {
                Canvas { ctx, size in
                    let w = size.width
                    let h = size.height
                    let vx = w * 0.5 + tiltOffset.width + dragOffset.width * 0.25
                    let vy = h * 0.5 + tiltOffset.height + dragOffset.height * 0.25

                    // Corner Perspective Beams
                    let corners = [
                        CGPoint(x: 0, y: 0), CGPoint(x: w, y: 0),
                        CGPoint(x: w, y: h), CGPoint(x: 0, y: h)
                    ]
                    for c in corners {
                        let line = Path { p in p.move(to: c); p.addLine(to: CGPoint(x: vx, y: vy)) }
                        ctx.stroke(line, with: .color(palette.primary.opacity(0.45)), lineWidth: 1.4)
                    }

                    // Receding Wireframe Trench Frames
                    let frameCount = 7
                    let scroll = (scanProgress * 4.0).truncatingRemainder(dividingBy: 1.0)
                    for i in 0..<frameCount {
                        let depth = (Double(i) + scroll) / Double(frameCount)
                        let scale = pow(depth, 1.7)
                        let fw = w * scale
                        let fh = h * scale
                        let rect = CGRect(x: vx - fw * 0.5, y: vy - fh * 0.5, width: fw, height: fh)
                        ctx.stroke(Path(rect), with: .color(palette.primary.opacity(0.25 + scale * 0.7)), lineWidth: 1.5)
                    }

                    // Converging Target Lock Brackets
                    let spread = (1.0 - min(1.0, scanProgress / 0.88)) * (w * 0.34)
                    let bracketH: CGFloat = 46
                    let lockColor = isLocked ? Color(hex: "#FF2B2B") : palette.secondary

                    let brackets = Path { p in
                        let lx = vx - 24 - spread
                        p.move(to: CGPoint(x: lx + 12, y: vy - bracketH * 0.5))
                        p.addLine(to: CGPoint(x: lx, y: vy - bracketH * 0.5))
                        p.addLine(to: CGPoint(x: lx, y: vy + bracketH * 0.5))
                        p.addLine(to: CGPoint(x: lx + 12, y: vy + bracketH * 0.5))

                        let rx = vx + 24 + spread
                        p.move(to: CGPoint(x: rx - 12, y: vy - bracketH * 0.5))
                        p.addLine(to: CGPoint(x: rx, y: vy - bracketH * 0.5))
                        p.addLine(to: CGPoint(x: rx, y: vy + bracketH * 0.5))
                        p.addLine(to: CGPoint(x: rx - 12, y: vy + bracketH * 0.5))
                    }
                    ctx.stroke(brackets, with: .color(lockColor), lineWidth: isLocked ? 3.2 : 2.2)

                    // Exhaust Port Center Crosshair
                    ctx.stroke(Path(ellipseIn: CGRect(x: vx - 14, y: vy - 14, width: 28, height: 28)), with: .color(lockColor), lineWidth: 2)
                }
                .gesture(
                    DragGesture()
                        .onChanged { dragOffset = $0.translation }
                        .onEnded { _ in withAnimation(.spring()) { dragOffset = .zero } }
                )

                // HUD Overlay Readout
                VStack {
                    HStack {
                        Text("ANq 3.6 // TRENCH")
                        Spacer()
                        Text(isLocked ? "LOCKED!" : "SCANNING")
                            .foregroundColor(isLocked ? Color(hex: "#FF2B2B") : palette.secondary)
                    }
                    Spacer()
                    HStack {
                        Text("RANGE: \(rangeMeters)m")
                        Spacer()
                        Text("LOOP: \(Int(scanProgress * loopDuration))s / 12s")
                    }
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(palette.primary)
                .padding(10)
                .onChange(of: isLocked) { locked in
                    if locked && lastLockCycle != cycle {
                        lastLockCycle = cycle
                        RetroAudioSynthesizer.shared.playTargetLockSiren()
                    }
                }
            }
        }
    }
}

// MARK: - 2. T-s7b THE RANGE GRID
struct RangeGridDisplayView: View {
    let palette: ColorPalette

    var body: some View {
        TimelineView(.animation) { context in
            let phase = context.date.timeIntervalSinceReferenceDate * 1.2
            let range = max(1138, Int(12000 - (phase.truncatingRemainder(dividingBy: 10.0) / 10.0) * 10862))

            ZStack {
                Canvas { ctx, size in
                    let w = size.width
                    let h = size.height
                    let cx = w * 0.5
                    let cy = h * 0.5

                    // Orthogonal Range Grid
                    let cols = 8
                    let rows = 6
                    for c in 1..<cols {
                        let x = CGFloat(c) * (w / CGFloat(cols))
                        let p = Path { p in p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: h)) }
                        ctx.stroke(p, with: .color(palette.primary.opacity(0.2)), lineWidth: 1)
                    }
                    for r in 1..<rows {
                        let y = CGFloat(r) * (h / CGFloat(rows))
                        let p = Path { p in p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: w, y: y)) }
                        ctx.stroke(p, with: .color(palette.primary.opacity(0.2)), lineWidth: 1)
                    }

                    // Rotating Spatial Gates
                    for idx in 0..<3 {
                        let rad = min(w, h) * (0.16 + CGFloat(idx) * 0.11)
                        let angle = phase * (idx % 2 == 0 ? 0.6 : -0.45)
                        var gate = Path()
                        for s in 0..<6 {
                            let a = angle + Double(s) * (.pi / 3.0)
                            let pt = CGPoint(x: cx + cos(a) * rad, y: cy + sin(a) * rad)
                            if s == 0 { gate.move(to: pt) } else { gate.addLine(to: pt) }
                        }
                        gate.closeSubpath()
                        ctx.stroke(gate, with: .color(palette.primary.opacity(0.75 - Double(idx) * 0.18)), lineWidth: 1.6)
                    }

                    // Vector Fighter & Lead Reticle
                    let fx = cx + cos(phase * 1.4) * w * 0.25
                    let fy = cy + sin(phase * 1.9) * h * 0.22
                    let trail = Path { p in
                        p.move(to: CGPoint(x: cx, y: cy))
                        p.addLine(to: CGPoint(x: fx, y: fy))
                    }
                    ctx.stroke(trail, with: .color(palette.secondary), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))

                    let fighter = Path { p in
                        p.move(to: CGPoint(x: fx, y: fy - 12))
                        p.addLine(to: CGPoint(x: fx + 12, y: fy + 10))
                        p.addLine(to: CGPoint(x: fx, y: fy + 5))
                        p.addLine(to: CGPoint(x: fx - 12, y: fy + 10))
                        p.closeSubpath()
                    }
                    ctx.stroke(fighter, with: .color(palette.secondary), lineWidth: 2)
                }

                VStack {
                    HStack {
                        Text("T-s7b // RANGE GRID")
                        Spacer()
                        Text("VECTOR SYNC")
                    }
                    Spacer()
                    HStack {
                        Text("DIST: \(range)m")
                        Spacer()
                        Text("LEAD RETICLE ACTIVE")
                    }
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(palette.primary)
                .padding(10)
            }
        }
    }
}

// MARK: - 3. DS-1 THE ORBITAL APPROACH (Linked to Biometric FitnessData)
struct OrbitalApproachDisplayView: View {
    let palette: ColorPalette
    let fitness: FitnessData

    var body: some View {
        TimelineView(.animation) { context in
            let rot = context.date.timeIntervalSinceReferenceDate * 0.75

            ZStack {
                Canvas { ctx, size in
                    let w = size.width
                    let h = size.height
                    let cx = w * 0.5
                    let cy = h * 0.5
                    let r = min(w, h) * 0.28

                    // Exercise-Linked Vector Stars
                    let visibleStars = max(4, Int(fitness.exerciseProgress * 28))
                    for i in 0..<visibleStars {
                        let sx = CGFloat((i * 73 + 29) % Int(max(1, w)))
                        let sy = CGFloat((i * 47 + 19) % Int(max(1, h)))
                        ctx.fill(Path(ellipseIn: CGRect(x: sx, y: sy, width: 2.5, height: 2.5)), with: .color(palette.secondary.opacity(0.85)))
                    }

                    // Wireframe Death Star Sphere
                    ctx.stroke(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(palette.primary), lineWidth: 2)
                    // Equatorial Trench
                    let eq = Path { p in
                        p.move(to: CGPoint(x: cx - r, y: cy))
                        p.addLine(to: CGPoint(x: cx + r, y: cy))
                    }
                    ctx.stroke(eq, with: .color(Color(hex: "#FF2B2B")), lineWidth: 2.2)

                    // Longitude Meridians
                    for m in [-0.55, 0.0, 0.55] {
                        let rx = max(6, abs(CGFloat(m) + CGFloat(sin(rot)) * 0.15) * r)
                        ctx.stroke(Path(ellipseIn: CGRect(x: cx - rx, y: cy - r, width: rx * 2, height: r * 2)), with: .color(palette.primary.opacity(0.45)), lineWidth: 1.2)
                    }

                    // Superlaser Dish
                    let dishR = r * 0.28
                    ctx.stroke(Path(ellipseIn: CGRect(x: cx + r * 0.18 - dishR, y: cy - r * 0.42 - dishR, width: dishR * 2, height: dishR * 2)), with: .color(palette.secondary), lineWidth: 1.8)

                    // Stand-Linked 360° Energy Ring
                    let standRing = Path { p in
                        p.addArc(center: CGPoint(x: cx, y: cy), radius: r * 1.32, startAngle: .degrees(-90), endAngle: .degrees(-90 + 360 * fitness.standProgress), clockwise: false)
                    }
                    ctx.stroke(standRing, with: .color(palette.secondary), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))

                    // Move-Linked Orbiting Rebel Craft / Moon
                    let orbitAngle = -Double.pi * 0.5 + fitness.moveProgress * Double.pi * 2.0
                    let ox = cx + cos(orbitAngle) * r * 1.5
                    let oy = cy + sin(orbitAngle) * r * 1.15
                    ctx.fill(Path(ellipseIn: CGRect(x: ox - 6, y: oy - 6, width: 12, height: 12)), with: .color(palette.primary))
                }

                VStack {
                    HStack {
                        Text("DS-1 // ORBITAL")
                        Spacer()
                        Text("HR: \(fitness.restingHeartRate) BPM")
                    }
                    Spacer()
                    HStack {
                        Text("MOVE \(Int(fitness.moveProgress * 100))%")
                        Spacer()
                        Text("EX \(Int(fitness.exerciseProgress * 100))%")
                        Spacer()
                        Text("STAND \(Int(fitness.standProgress * 100))%")
                    }
                }
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(palette.primary)
                .padding(10)
            }
        }
    }
}

// MARK: - 4. YV-4 THE BASE TRACKER (360° War Room Radar Scope)
struct BaseTrackerDisplayView: View {
    let palette: ColorPalette

    let blips: [(Double, CGFloat, Bool)] = [
        (45, 0.45, true), (130, 0.72, false), (215, 0.58, true), (310, 0.36, false)
    ]

    var body: some View {
        TimelineView(.animation) { context in
            let sweepDeg = (context.date.timeIntervalSinceReferenceDate * 96.0).truncatingRemainder(dividingBy: 360.0)
            let quadrant = Int(sweepDeg / 90.0)

            ZStack {
                Canvas { ctx, size in
                    let cx = size.width * 0.5
                    let cy = size.height * 0.5
                    let maxR = min(size.width, size.height) * 0.42

                    // Concentric Radar Rings
                    for k in 1...4 {
                        let r = maxR * CGFloat(k) / 4.0
                        ctx.stroke(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(palette.primary.opacity(0.35)), lineWidth: 1.2)
                    }

                    // Crosshair Axes
                    let axes = Path { p in
                        p.move(to: CGPoint(x: cx - maxR, y: cy)); p.addLine(to: CGPoint(x: cx + maxR, y: cy))
                        p.move(to: CGPoint(x: cx, y: cy - maxR)); p.addLine(to: CGPoint(x: cx, y: cy + maxR))
                    }
                    ctx.stroke(axes, with: .color(palette.primary.opacity(0.3)), lineWidth: 1)

                    // Rotating Radar Sweep Cone
                    let cone = Path { p in
                        p.move(to: CGPoint(x: cx, y: cy))
                        p.addArc(center: CGPoint(x: cx, y: cy), radius: maxR, startAngle: .degrees(sweepDeg - 36), endAngle: .degrees(sweepDeg), clockwise: false)
                        p.closeSubpath()
                    }
                    ctx.fill(cone, with: .color(palette.primary.opacity(0.28)))

                    let sweepRad = sweepDeg * .pi / 180.0
                    let beam = Path { p in
                        p.move(to: CGPoint(x: cx, y: cy))
                        p.addLine(to: CGPoint(x: cx + cos(sweepRad) * maxR, y: cy + sin(sweepRad) * maxR))
                    }
                    ctx.stroke(beam, with: .color(palette.secondary), lineWidth: 2.2)

                    // Target Blips with Phosphor Decay
                    for (deg, dist, hostile) in blips {
                        var delta = (sweepDeg - deg).truncatingRemainder(dividingBy: 360)
                        if delta < 0 { delta += 360 }
                        let decay = max(0.15, 1.0 - delta / 260.0)
                        let rad = deg * .pi / 180.0
                        let bx = cx + cos(rad) * maxR * dist
                        let by = cy + sin(rad) * maxR * dist
                        let col = hostile ? Color(hex: "#FF2B2B") : palette.secondary
                        ctx.fill(Path(ellipseIn: CGRect(x: bx - 5, y: by - 5, width: 10, height: 10)), with: .color(col.opacity(decay)))
                        if delta < 35 {
                            ctx.stroke(Path(ellipseIn: CGRect(x: bx - 12, y: by - 12, width: 24, height: 24)), with: .color(col.opacity(0.75)), lineWidth: 1.5)
                        }
                    }
                }

                VStack {
                    HStack {
                        Text("YV-4 // WAR ROOM")
                        Spacer()
                        Text("HDG: \(Int(sweepDeg))°")
                    }
                    Spacer()
                    HStack {
                        Text("HOSTILES: 2")
                        Spacer()
                        Text("RADAR SWEEP ACTIVE")
                    }
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(palette.primary)
                .padding(10)
                .onChange(of: quadrant) { _ in
                    RetroAudioSynthesizer.shared.playRadarPing()
                }
            }
        }
    }
}

// MARK: - 5. TB-12 TRENCH DOGFIGHT MINIGAME
struct DroneTarget: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var dx: CGFloat
    var dy: CGFloat
}

final class CombatGameModel: ObservableObject {
    @Published var aimPoint: CGPoint = CGPoint(x: 150, y: 120)
    @Published var drones: [DroneTarget] = [
        DroneTarget(x: 90, y: 80, dx: 2.2, dy: 1.4),
        DroneTarget(x: 210, y: 130, dx: -1.8, dy: 2.0)
    ]
    @Published var laserFlash = false
    @Published var score = 0
    @Published var kills = 0
    @Published var shields = 100

    var bounds: CGSize = CGSize(width: 300, height: 260)
    private var timer: Timer?

    func start() {
        guard timer == nil else { return }
        let t = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        let maxW = max(60, bounds.width - 28)
        let maxH = max(70, bounds.height - 36)
        for i in drones.indices {
            drones[i].x += drones[i].dx
            drones[i].y += drones[i].dy
            if drones[i].x < 28 {
                drones[i].x = 28
                drones[i].dx = abs(drones[i].dx)
            } else if drones[i].x > maxW {
                drones[i].x = maxW
                drones[i].dx = -abs(drones[i].dx)
            }
            if drones[i].y < 36 {
                drones[i].y = 36
                drones[i].dy = abs(drones[i].dy)
            } else if drones[i].y > maxH {
                drones[i].y = maxH
                drones[i].dy = -abs(drones[i].dy)
            }
        }
    }

    func fireLasers() {
        RetroAudioSynthesizer.shared.playLaserBlast()
        laserFlash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            self?.laserFlash = false
        }

        for i in drones.indices {
            let dist = hypot(drones[i].x - aimPoint.x, drones[i].y - aimPoint.y)
            if dist < 38 {
                RetroAudioSynthesizer.shared.playExplosion()
                score += 100
                kills += 1
                drones[i].x = CGFloat.random(in: 40...max(60, bounds.width - 40))
                drones[i].y = CGFloat.random(in: 40...max(70, bounds.height - 40))
            }
        }
    }
}

struct CombatInterceptorDisplayView: View {
    let palette: ColorPalette
    @StateObject private var game = CombatGameModel()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Canvas { ctx, size in
                    // Wireframe Trench Horizon
                    let midY = size.height * 0.5
                    let horizon = Path { p in
                        p.move(to: CGPoint(x: 0, y: midY)); p.addLine(to: CGPoint(x: size.width, y: midY))
                    }
                    ctx.stroke(horizon, with: .color(palette.primary.opacity(0.3)), lineWidth: 1)

                    // Draw TIE Drones
                    for d in game.drones {
                        let wingL = Path { p in p.move(to: CGPoint(x: d.x - 16, y: d.y - 14)); p.addLine(to: CGPoint(x: d.x - 16, y: d.y + 14)) }
                        let wingR = Path { p in p.move(to: CGPoint(x: d.x + 16, y: d.y - 14)); p.addLine(to: CGPoint(x: d.x + 16, y: d.y + 14)) }
                        let strut = Path { p in p.move(to: CGPoint(x: d.x - 16, y: d.y)); p.addLine(to: CGPoint(x: d.x + 16, y: d.y)) }
                        ctx.stroke(wingL, with: .color(Color(hex: "#FF2B2B")), lineWidth: 3)
                        ctx.stroke(wingR, with: .color(Color(hex: "#FF2B2B")), lineWidth: 3)
                        ctx.stroke(strut, with: .color(Color(hex: "#FF2B2B")), lineWidth: 2)
                        ctx.stroke(Path(ellipseIn: CGRect(x: d.x - 7, y: d.y - 7, width: 14, height: 14)), with: .color(palette.secondary), lineWidth: 2)
                    }

                    // Dual Proton Laser Beams
                    if game.laserFlash {
                        let beams = Path { p in
                            p.move(to: CGPoint(x: 16, y: size.height - 10)); p.addLine(to: game.aimPoint)
                            p.move(to: CGPoint(x: size.width - 16, y: size.height - 10)); p.addLine(to: game.aimPoint)
                        }
                        ctx.stroke(beams, with: .color(Color(hex: "#FF2B2B")), lineWidth: 3.5)
                    }

                    // Aiming Reticle
                    ctx.stroke(Path(ellipseIn: CGRect(x: game.aimPoint.x - 22, y: game.aimPoint.y - 22, width: 44, height: 44)), with: .color(palette.primary), lineWidth: 2)
                    let cross = Path { p in
                        p.move(to: CGPoint(x: game.aimPoint.x - 30, y: game.aimPoint.y)); p.addLine(to: CGPoint(x: game.aimPoint.x + 30, y: game.aimPoint.y))
                        p.move(to: CGPoint(x: game.aimPoint.x, y: game.aimPoint.y - 30)); p.addLine(to: CGPoint(x: game.aimPoint.x, y: game.aimPoint.y + 30))
                    }
                    ctx.stroke(cross, with: .color(palette.secondary), lineWidth: 1.5)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { game.aimPoint = $0.location }
                        .onEnded { v in
                            game.aimPoint = v.location
                            game.bounds = geo.size
                            game.fireLasers()
                        }
                )

                VStack {
                    HStack {
                        Text("TB-12 // SCORE: \(game.score)")
                        Spacer()
                        Text("KILLS: \(game.kills) | SHD: \(game.shields)%")
                    }
                    Spacer()
                    Text("TAP OR DRAG TO FIRE PROTON LASERS")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(palette.secondary.opacity(0.8))
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(palette.primary)
                .padding(10)
                .allowsHitTesting(false)
            }
            .onAppear {
                game.bounds = geo.size
                game.start()
            }
            .onChange(of: geo.size) { newSize in
                game.bounds = newSize
            }
            .onDisappear {
                game.stop()
            }
        }
    }
}
