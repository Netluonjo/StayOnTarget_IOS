import SwiftUI

enum ColorPalette: String, CaseIterable, Identifiable {
    case amber = "AMBER"
    case phosphorGreen = "PHOSPHOR GREEN"
    case imperialRed = "RED ALERT"
    case vectorCyan = "BLUEPRINT CYAN"

    var id: String { rawValue }

    var primary: Color {
        switch self {
        case .amber: return Color(hex: "#FFB000")
        case .phosphorGreen: return Color(hex: "#33FF33")
        case .imperialRed: return Color(hex: "#FF2B2B")
        case .vectorCyan: return Color(hex: "#00E5FF")
        }
    }

    var secondary: Color {
        switch self {
        case .amber: return Color(hex: "#FFD54F")
        case .phosphorGreen: return Color(hex: "#80FF80")
        case .imperialRed: return Color(hex: "#FF8585")
        case .vectorCyan: return Color(hex: "#80D8FF")
        }
    }

    var glow: Color {
        switch self {
        case .amber: return Color(hex: "#FF9100").opacity(0.45)
        case .phosphorGreen: return Color(hex: "#00E676").opacity(0.45)
        case .imperialRed: return Color(hex: "#FF1744").opacity(0.45)
        case .vectorCyan: return Color(hex: "#00B0FF").opacity(0.45)
        }
    }

    var background: Color {
        switch self {
        case .amber: return Color(hex: "#0A0700")
        case .phosphorGreen: return Color(hex: "#000D02")
        case .imperialRed: return Color(hex: "#0F0002")
        case .vectorCyan: return Color(hex: "#000D14")
        }
    }

    var crtBezel: Color {
        switch self {
        case .amber: return Color(hex: "#1E1708")
        case .phosphorGreen: return Color(hex: "#091F0C")
        case .imperialRed: return Color(hex: "#240A0D")
        case .vectorCyan: return Color(hex: "#091E2B")
        }
    }
}

enum TargetingMode: String, CaseIterable, Identifiable {
    case anq36 = "ANq 3.6"
    case ts7b = "T-s7b"
    case ds1 = "DS-1"
    case yv4 = "YV-4"
    case tb12 = "TB-12"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .anq36: return "THE TUNNEL"
        case .ts7b: return "THE RANGE GRID"
        case .ds1: return "THE ORBITAL APPROACH"
        case .yv4: return "THE BASE TRACKER"
        case .tb12: return "TRENCH DOGFIGHT"
        }
    }

    var subtitle: String {
        switch self {
        case .anq36: return "TRENCH TARGETING COMPUTER"
        case .ts7b: return "SPATIAL VECTOR RANGEFINDER"
        case .ds1: return "PLANETARY ASSAULT TELEMETRY"
        case .yv4: return "TACTICAL RADAR SCOPE"
        case .tb12: return "COMBAT INTERCEPTOR SIMULATOR"
        }
    }
}

struct FitnessData {
    var steps: Int = 7420
    var restingHeartRate: Int = 64
    var sleepHours: Double = 7.5
    var moveKcal: Double = 460
    var moveGoal: Double = 600
    var exerciseMinutes: Double = 24
    var exerciseGoal: Double = 30
    var standHours: Double = 9
    var standGoal: Double = 12

    var moveProgress: Double { min(1.0, moveKcal / max(1, moveGoal)) }
    var exerciseProgress: Double { min(1.0, exerciseMinutes / max(1, exerciseGoal)) }
    var standProgress: Double { min(1.0, standHours / max(1, standGoal)) }
}

struct MissionItem: Identifiable {
    let id = UUID()
    let time: String
    let code: String
    let title: String
    let sector: String
}

extension MissionItem {
    static let sampleMissions: [MissionItem] = [
        MissionItem(time: "07:00", code: "RED-01", title: "PRE-FLIGHT TELEMETRY & SENSOR CALIBRATION", sector: "YAVIN HANGAR BAY 4"),
        MissionItem(time: "09:30", code: "ANQ-36", title: "TRENCH APPROACH VECTOR ALIGNMENT", sector: "MERIDIAN TRENCH"),
        MissionItem(time: "11:38", code: "DS1-OP", title: "THERMAL EXHAUST PORT TARGET LOCK", sector: "EQUATORIAL GRID"),
        MissionItem(time: "14:00", code: "TB-12", title: "INTERCEPT IMPERIAL PATROL DRONES", sector: "OUTER PERIMETER"),
        MissionItem(time: "17:15", code: "YV-4", title: "WAR ROOM RADAR SWEEP & DEBRIEF", sector: "COMMAND CENTER"),
        MissionItem(time: "21:00", code: "STANDBY", title: "NIGHT CYCLE BIOMETRIC RECOVERY", sector: "BASE QUARTERS")
    ]
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 255, 176, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
