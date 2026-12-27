import SwiftUI
import Foundation

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

struct LyricaTrack: Identifiable, Codable, Equatable, Hashable {
    var id: String
    var title: String
    var artist: String
    var album: String
    var artworkURLString: String?
    var streamURLString: String?
    var localFileName: String?
    var durationSec: Double

    var artworkURL: URL? {
        guard let raw = artworkURLString else { return nil }
        return URL(string: raw.replacingOccurrences(of: "100x100bb", with: "600x600bb"))
    }

    var playableURL: URL? {
        if let fileName = localFileName {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            if let local = docs?.appendingPathComponent("LyricaAudio").appendingPathComponent(fileName),
               FileManager.default.fileExists(atPath: local.path) {
                return local
            }
        }
        guard let stream = streamURLString else { return nil }
        return URL(string: stream)
    }

    static let sampleTracks: [LyricaTrack] = [
        LyricaTrack(
            id: "demo-1",
            title: "Midnight Void",
            artist: "LYRICA Studio",
            album: "Starfield Sessions",
            artworkURLString: nil,
            streamURLString: nil,
            localFileName: nil,
            durationSec: 185
        ),
        LyricaTrack(
            id: "demo-2",
            title: "Liquid Crystal",
            artist: "LYRICA Studio",
            album: "Glass Echoes",
            artworkURLString: nil,
            streamURLString: nil,
            localFileName: nil,
            durationSec: 172
        ),
        LyricaTrack(
            id: "demo-3",
            title: "Doomsday Overture",
            artist: "LYRICA Studio",
            album: "Latveria Beats",
            artworkURLString: nil,
            streamURLString: nil,
            localFileName: nil,
            durationSec: 210
        )
    ]
}

struct LyricaLyricLine: Identifiable, Equatable {
    let id: Int
    let timeSec: Double
    let text: String
}

enum LyricaLRCParser {
    static func parse(_ raw: String) -> [LyricaLyricLine] {
        var result: [LyricaLyricLine] = []
        let lines = raw.components(separatedBy: .newlines)
        var counter = 0
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.hasPrefix("["), let closeIdx = trimmed.firstIndex(of: "]") else { continue }
            let stamp = String(trimmed[trimmed.index(after: trimmed.startIndex)..<closeIdx])
            let text = String(trimmed[trimmed.index(after: closeIdx)...]).trimmingCharacters(in: .whitespaces)
            guard !text.isEmpty else { continue }
            let parts = stamp.split(separator: ":")
            guard parts.count == 2,
                  let mins = Double(parts[0]),
                  let secs = Double(parts[1]) else { continue }
            result.append(LyricaLyricLine(id: counter, timeSec: mins * 60.0 + secs, text: text))
            counter += 1
        }
        return result.sorted { $0.timeSec < $1.timeSec }
    }

    static func fallbackLyrics(for track: LyricaTrack) -> [LyricaLyricLine] {
        let lines = [
            "Welcome to \(track.title)",
            "Turning up the night with \(track.artist)",
            "Floating deeper through the obsidian room",
            "Every single beat drops into swirling light",
            "Sculpted crystal letters shimmer in the liquid",
            "Writing out the rhythm on the midnight paper",
            "Shadows rising higher near the castle spires",
            "Doomsday thunder breaking through the emerald sky",
            "Hold the line together till the final verse",
            "Red hot sparks erupting right across the stage",
            "Golden lightning crashing down from up above",
            "Hands up in the air until the final drop",
            "Made by Shivaansh Parikh · LYRICA"
        ]
        let step = max(2.6, (track.durationSec > 10 ? track.durationSec : 42.0) / Double(lines.count))
        return lines.enumerated().map { idx, text in
            LyricaLyricLine(id: idx, timeSec: Double(idx) * step, text: text)
        }
    }
}

struct LyricaPlaylist: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var tracks: [LyricaTrack]
    var createdByNirav: Bool = false
}

enum LyricaTheme: String, CaseIterable, Identifiable {
    case obsidian = "Obsidian"
    case cyberpunk = "Cyberpunk"
    case aurora = "Aurora"
    case crimson = "Crimson"
    case monochrome = "Monochrome"

    var id: String { rawValue }

    var accent: Color {
        switch self {
        case .obsidian: return Color(hex: 0xB9A7FF)
        case .cyberpunk: return Color(hex: 0x00F0FF)
        case .aurora: return Color(hex: 0x00FFAA)
        case .crimson: return Color(hex: 0xFF3366)
        case .monochrome: return Color.white
        }
    }

    var surface: Color {
        switch self {
        case .obsidian: return Color(hex: 0x100E1B)
        case .cyberpunk: return Color(hex: 0x0A1220)
        case .aurora: return Color(hex: 0x071815)
        case .crimson: return Color(hex: 0x1A0910)
        case .monochrome: return Color(hex: 0x141414)
        }
    }

    var background: Color {
        switch self {
        case .obsidian: return Color(hex: 0x06050B)
        case .cyberpunk: return Color(hex: 0x04070E)
        case .aurora: return Color(hex: 0x030B09)
        case .crimson: return Color(hex: 0x0B0306)
        case .monochrome: return Color(hex: 0x000000)
        }
    }
}

struct LyricaWorldPreset: Identifiable, Equatable {
    let id: Int
    let name: String
    let tagline: String
    let swatch: Color
    let isLightBackground: Bool
    let requiresBadge: Bool

    static let all: [LyricaWorldPreset] = [
        LyricaWorldPreset(id: 0, name: "Deep Void", tagline: "3D obsidian room (walls, floor, ceiling & center) · huge chunks & subtle rainbow", swatch: Color(hex: 0xB9A7FF), isLightBackground: false, requiresBadge: false),
        LyricaWorldPreset(id: 1, name: "Voxel Verse", tagline: "Sector-hopping 3D word cubes & equalizer quake drop", swatch: Color(hex: 0x00F0FF), isLightBackground: false, requiresBadge: false),
        LyricaWorldPreset(id: 2, name: "Liquid Glass", tagline: "Pure naked glass letters in liquid · Nirav hammer shatter, melt & dance drop", swatch: Color(hex: 0x7DD3FC), isLightBackground: false, requiresBadge: false),
        LyricaWorldPreset(id: 3, name: "Paper Ink", tagline: "Buff Nirav writes lyrics with a giant pencil & gold-leaf ink drop", swatch: Color(hex: 0xE8D9BE), isLightBackground: true, requiresBadge: false),
        LyricaWorldPreset(id: 4, name: "Cyber Terminal", tagline: "Radar lock-on HUD, decrypt pulse & redline matrix rain", swatch: Color(hex: 0x00FF88), isLightBackground: false, requiresBadge: false),
        LyricaWorldPreset(id: 5, name: "Sunset Synth", tagline: "3D Outrun highway cruise from sun & starburst drop", swatch: Color(hex: 0xFF2E93), isLightBackground: false, requiresBadge: false),
        LyricaWorldPreset(id: 6, name: "Kinetic Poster", tagline: "Multi-axis Swiss sweeps & brutalist strobe drop", swatch: Color(hex: 0xFFD166), isLightBackground: true, requiresBadge: false),
        LyricaWorldPreset(id: 7, name: "Aurora Sky", tagline: "Arctic wind flight & solar meteor storm drop", swatch: Color(hex: 0x00FFAA), isLightBackground: false, requiresBadge: false),
        LyricaWorldPreset(id: 8, name: "Crown Sanctum", tagline: "Secret VIP · Royal King Nirav, halo orbit & gold-diamond eclipse", swatch: Color(hex: 0xFFD166), isLightBackground: false, requiresBadge: true),
        LyricaWorldPreset(id: 9, name: "Quantum Prism", tagline: "Secret VIP · Hologram Nirav, 4D tesseract & rainbow lasers", swatch: Color(hex: 0x38BDF8), isLightBackground: false, requiresBadge: true),
        LyricaWorldPreset(id: 10, name: "Supernova", tagline: "Secret VIP · Astronaut Nirav, black-hole spiral & plasma jets", swatch: Color(hex: 0xFF7A00), isLightBackground: false, requiresBadge: true),
        LyricaWorldPreset(id: 11, name: "Doomsday", tagline: "Dr. Doom throws green lyrics · Reed slingshot, guns, red-hot claws, Odinforce Thor & finale", swatch: Color(hex: 0x00FF6A), isLightBackground: false, requiresBadge: false)
    ]
}

struct LyricaAppIconOption: Identifiable, Equatable {
    let id: String
    let name: String
    let alternateIconName: String?
    let previewColor: Color
    let requiresVIP: Bool

    static let all: [LyricaAppIconOption] = [
        LyricaAppIconOption(id: "default", name: "Lyrica Default", alternateIconName: nil, previewColor: Color(hex: 0xB9A7FF), requiresVIP: false),
        LyricaAppIconOption(id: "voxel", name: "Lyrica Voxel", alternateIconName: "LyricaVoxel", previewColor: Color(hex: 0x00F0FF), requiresVIP: false),
        LyricaAppIconOption(id: "aurora", name: "Lyrica Aurora", alternateIconName: "LyricaAurora", previewColor: Color(hex: 0x00FFAA), requiresVIP: false),
        LyricaAppIconOption(id: "sunset", name: "Lyrica Sunset", alternateIconName: "LyricaSunset", previewColor: Color(hex: 0xFF2E93), requiresVIP: false),
        LyricaAppIconOption(id: "crimson", name: "Lyrica Crimson", alternateIconName: "LyricaCrimson", previewColor: Color(hex: 0xFF3366), requiresVIP: false),
        LyricaAppIconOption(id: "cosmic", name: "Lyrica Cosmic", alternateIconName: "LyricaCosmic", previewColor: Color(hex: 0x7C3AED), requiresVIP: false),
        LyricaAppIconOption(id: "cyber", name: "Lyrica Cyber", alternateIconName: "LyricaCyber", previewColor: Color(hex: 0x00FF88), requiresVIP: false),
        LyricaAppIconOption(id: "glass", name: "Lyrica Glass", alternateIconName: "LyricaGlass", previewColor: Color(hex: 0x7DD3FC), requiresVIP: false),
        LyricaAppIconOption(id: "paper", name: "Lyrica Paper", alternateIconName: "LyricaPaper", previewColor: Color(hex: 0xE8D9BE), requiresVIP: false),
        LyricaAppIconOption(id: "vip_crown", name: "Lyrica Royal Crown", alternateIconName: "LyricaVipCrown", previewColor: Color(hex: 0xFFD166), requiresVIP: true)
    ]
}

enum LyricaTab: String, CaseIterable {
    case home = "Home"
    case search = "Search"
    case library = "Library"
    case settings = "Settings"

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .search: return "magnifyingglass"
        case .library: return "music.note.list"
        case .settings: return "gearshape.fill"
        }
    }
}
