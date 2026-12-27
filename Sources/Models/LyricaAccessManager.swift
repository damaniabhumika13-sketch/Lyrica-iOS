import SwiftUI
import UIKit

enum LyricaAccessTier: String, Codable {
    case none = "NONE"
    case tester = "TESTER"
    case vip = "VIP"
    case owner = "OWNER"

    var badgeTitle: String {
        switch self {
        case .none: return "Standard"
        case .tester: return "Tester Badge"
        case .vip: return "VIP Badge"
        case .owner: return "Owner · Shivaansh Parikh"
        }
    }

    var badgeColor: Color {
        switch self {
        case .none: return Color.gray
        case .tester: return Color(hex: 0x00F0FF)
        case .vip: return Color(hex: 0xFF7CE5)
        case .owner: return Color(hex: 0xFFD166)
        }
    }
}

@MainActor
final class LyricaAccessManager: ObservableObject {
    @Published var tier: LyricaAccessTier
    @Published var brandingShown: Bool
    @Published var quizCompleted: Bool
    @Published var selectedLanguages: [String]
    @Published var selectedGenres: [String]
    @Published var selectedMoods: [String]
    @Published var niravTutorialSeen: Bool
    @Published var activeTheme: LyricaTheme
    @Published var selectedWorldId: Int
    @Published var selectedIconId: String
    @Published var centerOnlyLyrics: Bool
    @Published var warpSpeedMode: Int
    @Published var playlists: [LyricaPlaylist]

    private let defaults = UserDefaults.standard

    var hasSecretVipAccess: Bool { tier != .none }

    var effectiveWorldId: Int {
        if let preset = LyricaWorldPreset.all.first(where: { $0.id == selectedWorldId }),
           preset.requiresBadge && !hasSecretVipAccess {
            return 0
        }
        return min(max(selectedWorldId, 0), LyricaWorldPreset.all.count - 1)
    }

    init() {
        let savedTier = defaults.string(forKey: "lyrica_access_tier") ?? "NONE"
        self.tier = LyricaAccessTier(rawValue: savedTier) ?? .none
        self.brandingShown = defaults.bool(forKey: "lyrica_branding_shown_v3")
        self.quizCompleted = defaults.bool(forKey: "lyrica_quiz_done")
        self.selectedLanguages = defaults.stringArray(forKey: "lyrica_quiz_langs") ?? []
        self.selectedGenres = defaults.stringArray(forKey: "lyrica_quiz_genres") ?? []
        self.selectedMoods = defaults.stringArray(forKey: "lyrica_quiz_moods") ?? []
        self.niravTutorialSeen = defaults.bool(forKey: "lyrica_nirav_tut_seen")
        let themeRaw = defaults.string(forKey: "lyrica_theme") ?? LyricaTheme.obsidian.rawValue
        self.activeTheme = LyricaTheme(rawValue: themeRaw) ?? .obsidian
        self.selectedWorldId = defaults.integer(forKey: "lyrica_world_id")
        self.selectedIconId = defaults.string(forKey: "lyrica_icon_id") ?? "default"
        self.centerOnlyLyrics = defaults.bool(forKey: "lyrica_center_only")
        self.warpSpeedMode = defaults.object(forKey: "lyrica_warp_speed") == nil ? 1 : defaults.integer(forKey: "lyrica_warp_speed")
        if let data = defaults.data(forKey: "lyrica_playlists"),
           let decoded = try? JSONDecoder().decode([LyricaPlaylist].self, from: data) {
            self.playlists = decoded
        } else {
            self.playlists = [
                LyricaPlaylist(name: "LYRICA Favorites", tracks: LyricaTrack.sampleTracks, createdByNirav: false)
            ]
        }
    }

    func markBrandingShown() {
        brandingShown = true
        defaults.set(true, forKey: "lyrica_branding_shown_v3")
    }

    func saveQuiz(languages: [String], genres: [String], moods: [String]) {
        selectedLanguages = languages
        selectedGenres = genres
        selectedMoods = moods
        quizCompleted = true
        defaults.set(languages, forKey: "lyrica_quiz_langs")
        defaults.set(genres, forKey: "lyrica_quiz_genres")
        defaults.set(moods, forKey: "lyrica_quiz_moods")
        defaults.set(true, forKey: "lyrica_quiz_done")
    }

    func skipQuiz() {
        quizCompleted = true
        defaults.set(true, forKey: "lyrica_quiz_done")
    }

    func markNiravTutorialSeen() {
        niravTutorialSeen = true
        defaults.set(true, forKey: "lyrica_nirav_tut_seen")
    }

    func setTheme(_ theme: LyricaTheme) {
        activeTheme = theme
        defaults.set(theme.rawValue, forKey: "lyrica_theme")
    }

    func setWorld(_ id: Int) {
        selectedWorldId = id
        defaults.set(id, forKey: "lyrica_world_id")
    }

    func setCenterOnly(_ value: Bool) {
        centerOnlyLyrics = value
        defaults.set(value, forKey: "lyrica_center_only")
    }

    func setWarpSpeed(_ mode: Int) {
        warpSpeedMode = mode
        defaults.set(mode, forKey: "lyrica_warp_speed")
    }

    func redeemCode(_ raw: String) -> (Bool, String) {
        let code = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let ownerCodes: Set<String> = ["LYRICA-OWNER-SHIVAANSH", "LYRICA-OWNER-00", "LYRICA-OWNER-SHIVANSH"]
        let vipCodes: Set<String> = ["LYRICA-VIP", "LYRICA-VIP-01", "LYRICA-VIP-02"]
        let testerCodes: Set<String> = ["LYRICA-TEST-01", "LYRICA-TEST-02", "LYRICA-TEST-03"]

        if ownerCodes.contains(code) {
            tier = .owner
            defaults.set(tier.rawValue, forKey: "lyrica_access_tier")
            return (true, "Owner Badge unlocked for Shivaansh Parikh! All 3 Secret VIP Worlds & Royal Crown icon enabled.")
        } else if vipCodes.contains(code) {
            tier = .vip
            defaults.set(tier.rawValue, forKey: "lyrica_access_tier")
            return (true, "VIP Badge unlocked! All 3 Secret VIP Worlds & Royal Crown icon enabled.")
        } else if testerCodes.contains(code) {
            tier = .tester
            defaults.set(tier.rawValue, forKey: "lyrica_access_tier")
            return (true, "Tester Badge unlocked! Secret VIP Worlds & Royal Crown icon enabled.")
        }
        return (false, "Invalid access code. Please double-check and try again.")
    }

    func revokeBadge() {
        tier = .none
        defaults.set(tier.rawValue, forKey: "lyrica_access_tier")
        if selectedIconId == "vip_crown" {
            applyAppIcon(LyricaAppIconOption.all[0]) { _ in }
        }
        if let preset = LyricaWorldPreset.all.first(where: { $0.id == selectedWorldId }), preset.requiresBadge {
            setWorld(0)
        }
    }

    func applyAppIcon(_ option: LyricaAppIconOption, completion: @escaping (String?) -> Void) {
        guard UIApplication.shared.supportsAlternateIcons else {
            completion("Alternate app icons are not supported on this device.")
            return
        }
        UIApplication.shared.setAlternateIconName(option.alternateIconName) { error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(error.localizedDescription)
                } else {
                    self.selectedIconId = option.id
                    self.defaults.set(option.id, forKey: "lyrica_icon_id")
                    completion(nil)
                }
            }
        }
    }

    func addPlaylist(_ playlist: LyricaPlaylist) {
        playlists.insert(playlist, at: 0)
        persistPlaylists()
    }

    func addTrack(_ track: LyricaTrack, to playlistId: UUID) {
        guard let idx = playlists.firstIndex(where: { $0.id == playlistId }) else { return }
        if !playlists[idx].tracks.contains(where: { $0.id == track.id }) {
            playlists[idx].tracks.append(track)
            persistPlaylists()
        }
    }

    func deletePlaylist(id: UUID) {
        playlists.removeAll { $0.id == id }
        persistPlaylists()
    }

    func buildQuizQueries() -> [String] {
        var queries: [String] = []
        let langs = selectedLanguages.isEmpty ? ["English", "Hindi"] : selectedLanguages
        let genres = selectedGenres.isEmpty ? ["Pop", "Electronic"] : selectedGenres
        for lang in langs.prefix(2) {
            if let g = genres.first {
                queries.append("\(lang) \(g) hits")
            }
        }
        if let mood = selectedMoods.first {
            queries.append("\(mood) music")
        }
        if queries.isEmpty { queries = ["pop hits", "electronic dance"] }
        return queries
    }

    func buildWildcardQuery() -> String {
        let pool = ["brazilian bossa nova", "japanese city pop", "scottish folk", "ambient jazz", "afrobeats", "classical cello", "synthwave retro", "reggae dub"]
        let lowerPrefs = Set((selectedLanguages + selectedGenres).map { $0.lowercased() })
        let filtered = pool.filter { item in
            !lowerPrefs.contains { item.contains($0) }
        }
        return filtered.randomElement() ?? "japanese city pop"
    }

    private func persistPlaylists() {
        if let encoded = try? JSONEncoder().encode(playlists) {
            defaults.set(encoded, forKey: "lyrica_playlists")
        }
    }
}
