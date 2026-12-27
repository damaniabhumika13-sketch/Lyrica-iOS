import SwiftUI

struct LyricaHomeView: View {
    @EnvironmentObject private var access: LyricaAccessManager
    @EnvironmentObject private var audio: LyricaAudioEngine
    let onOpenNirav: () -> Void

    @State private var recommended: [LyricaTrack] = []
    @State private var isLoading: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                heroBanner

                VStack(alignment: .leading, spacing: 10) {
                    Text("Featured Lyric Worlds")
                        .font(.system(size: 18, weight: .extrabold))
                        .foregroundColor(.white)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach([0, 11, 2, 3, 1, 8, 9, 10], id: \.self) { id in
                                if let preset = LyricaWorldPreset.all.first(where: { $0.id == id }) {
                                    let locked = preset.requiresBadge && !access.hasSecretVipAccess
                                    Button {
                                        if !locked {
                                            access.setWorld(preset.id)
                                            audio.showPlayerSheet = true
                                            audio.showVoidMode = true
                                        }
                                    } label: {
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                Circle().fill(preset.swatch).frame(width: 10, height: 10)
                                                Spacer()
                                                if locked {
                                                    Image(systemName: "lock.fill").font(.system(size: 10)).foregroundColor(Color(hex: 0xFFD166))
                                                }
                                            }
                                            Text(preset.name)
                                                .font(.system(size: 14, weight: .black))
                                                .foregroundColor(.white)
                                            Text(preset.tagline)
                                                .font(.system(size: 10))
                                                .foregroundColor(.white.opacity(0.68))
                                                .lineLimit(2)
                                        }
                                        .padding(12)
                                        .frame(width: 162, height: 102, alignment: .topLeading)
                                        .background(access.activeTheme.surface)
                                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(preset.swatch.opacity(locked ? 0.25 : 0.6), lineWidth: 1))
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Tuned For Your Taste")
                            .font(.system(size: 18, weight: .extrabold))
                            .foregroundColor(.white)
                        Spacer()
                        if isLoading {
                            ProgressView().tint(access.activeTheme.accent)
                        }
                    }
                    let list = recommended.isEmpty ? LyricaTrack.sampleTracks : recommended
                    ForEach(list) { track in
                        Button {
                            audio.playTrack(track, in: list)
                            audio.showPlayerSheet = true
                        } label: {
                            HStack(spacing: 12) {
                                LyricaArtworkView(url: track.artworkURL, size: 50, accent: access.activeTheme.accent)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(track.title)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                    Text(track.artist)
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.65))
                                        .lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(access.activeTheme.accent)
                            }
                            .padding(10)
                            .background(access.activeTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
        }
        .task {
            if recommended.isEmpty {
                isLoading = true
                let query = access.buildQuizQueries().first ?? "pop hits"
                recommended = await audio.searchSongs(query: query, limit: 12)
                isLoading = false
            }
        }
    }

    private var heroBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(access.tier == .none ? "CREATIVE EDITION" : access.tier.badgeTitle.uppercased())
                    .font(.system(size: 10, weight: .black))
                    .tracking(1.4)
                    .foregroundColor(access.tier == .none ? access.activeTheme.accent : access.tier.badgeColor)
                Spacer()
                Text("12 Worlds")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white.opacity(0.75))
            }
            Text("Experience Music in 12 Kinetic Worlds")
                .font(.system(size: 22, weight: .black))
                .foregroundColor(.white)
            HStack(spacing: 10) {
                Button {
                    audio.showPlayerSheet = true
                    audio.showVoidMode = true
                } label: {
                    Text("Open Void Mode")
                        .font(.system(size: 13, weight: .extrabold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(access.activeTheme.accent)
                        .clipShape(Capsule())
                }
                Button {
                    onOpenNirav()
                } label: {
                    Text("Ask Nirav")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Color.white.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [access.activeTheme.accent.opacity(0.28), access.activeTheme.surface],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(access.activeTheme.accent.opacity(0.4), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
