import Foundation
import AVFoundation
import AudioToolbox
import CoreMotion
import UIKit
import SwiftUI

final class RetroAudioSynthesizer: ObservableObject {
    static let shared = RetroAudioSynthesizer()

    @Published var isMuted: Bool = false
    @Published var lastCallout: String = "RED FIVE STANDING BY"

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var running = false

    let callouts = [
        "RED FIVE STANDING BY",
        "STAY ON TARGET!",
        "ALMOST THERE...",
        "TARGET LOCKED — 1138m",
        "LOCK S-FOILS IN ATTACK POSITION",
        "LOOSEN UP, WE'RE IN THE TRENCH"
    ]

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            try engine.start()
            player.play()
            running = true
        } catch {
            running = false
        }
    }

    private func synthesize(duration: Double, volume: Float = 0.28, sampleAt: (Double) -> Double) {
        guard !isMuted else { return }
        if !engine.isRunning {
            try? AVAudioSession.sharedInstance().setActive(true)
            try? engine.start()
            player.play()
            running = engine.isRunning
        }
        guard running else { return }

        let sr = format.sampleRate
        let count = AVAudioFrameCount(sr * duration)
        guard let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count),
              let data = buf.floatChannelData?[0] else { return }
        buf.frameLength = count

        for i in 0..<Int(count) {
            let t = Double(i) / sr
            data[i] = Float(sampleAt(t)) * volume
        }
        player.scheduleBuffer(buf, at: nil, options: [], completionHandler: nil)
    }

    func playBeep(freq: Double = 880) {
        haptic(.light)
        synthesize(duration: 0.06, volume: 0.25) { t in
            let sq = sin(2 * .pi * freq * t) >= 0 ? 1.0 : -1.0
            return sq * exp(-t * 20)
        }
    }

    func playRadarPing() {
        synthesize(duration: 0.16, volume: 0.22) { t in
            sin(2 * .pi * 1320 * t) * exp(-t * 14)
        }
    }

    func playTargetLockSiren() {
        haptic(.heavy)
        synthesize(duration: 0.36, volume: 0.28) { t in
            let f = Int(t * 14) % 2 == 0 ? 940.0 : 1240.0
            return (sin(2 * .pi * f * t) >= 0 ? 1.0 : -1.0) * exp(-t * 3.5)
        }
    }

    func playRadioCallout() {
        haptic(.medium)
        lastCallout = callouts.randomElement() ?? "STAY ON TARGET!"
        synthesize(duration: 0.18, volume: 0.2) { t in
            let squelch = Double.random(in: -0.6...0.6)
            let carrier = sin(2 * .pi * 640 * t) * 0.4
            return (squelch + carrier) * exp(-t * 9)
        }
    }

    func playLaserBlast() {
        haptic(.rigid)
        synthesize(duration: 0.14, volume: 0.32) { t in
            let freq = max(180, 1600 - t * 9500)
            return sin(2 * .pi * freq * t) * exp(-t * 10)
        }
    }

    func playExplosion() {
        haptic(.heavy)
        synthesize(duration: 0.32, volume: 0.4) { t in
            let noise = Double.random(in: -1...1)
            let sub = sin(2 * .pi * 75 * t)
            return (noise * 0.7 + sub * 0.5) * exp(-t * 7)
        }
    }

    func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.prepare()
        gen.impactOccurred()
    }
}

final class MotionSensorManager: ObservableObject {
    @Published var tiltX: CGFloat = 0
    @Published var tiltY: CGFloat = 0

    private let manager = CMMotionManager()

    func start() {
        UIApplication.shared.isIdleTimerDisabled = true
        guard manager.isAccelerometerAvailable else { return }
        manager.accelerometerUpdateInterval = 1.0 / 30.0
        manager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let acc = data?.acceleration else { return }
            self?.tiltX = CGFloat(max(-1.0, min(1.0, acc.x))) * 24
            self?.tiltY = CGFloat(max(-1.0, min(1.0, acc.y + 0.5))) * 24
        }
    }

    func stop() {
        manager.stopAccelerometerUpdates()
    }
}
