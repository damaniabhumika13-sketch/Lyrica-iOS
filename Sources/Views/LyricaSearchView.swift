import SwiftUI

struct LyricaSearchView: View {
    @EnvironmentObject private var access: LyricaAccessManager
    @EnvironmentObject private var audio: LyricaAudioEngine

    @State private var query: String = ""
    @State private var results: [LyricaTrack] = []
    @State private var isSearching: Bool = false

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                TextField("Search songs, artists...", text: $query)
                    .foregroundColor(.white)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit { runSearch() }
                if !query.isEmpty {
                    Button {
                        query = ""
                        results = []
                    } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.white.opacity(0.5))
                    }
                }
            }
            .padding(12)
            .background(access.activeTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 16)
            .padding(.top, 8)

            if isSearching {
                ProgressView("Searching...")
                    .tint(access.activeTheme.accent)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.top, 40)
                Spacer()
            } else if results.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "music.magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundColor(access.activeTheme.accent.opacity(0.6))
                    Text("Search any song via iTunes + LRCLIB synced lyrics")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 60)
                .padding(.horizontal, 32)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(results) { track in
                            HStack(spacing: 12) {
                                Button {
                                    audio.playTrack(track, in: results)
                                    audio.showPlayerSheet = true
                                } label: {
                                    HStack(spacing: 12) {
                                        LyricaArtworkView(url: track.artworkURL, size: 50, accent: access.activeTheme.accent)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(track.title)
                                                .font(.system(size: 15, weight: .bold))
                                                .foregroundColor(.white)
                                                .lineLimit(1)
                                            Text("\(track.artist) · \(track.album)")
                                                .font(.system(size: 12))
                                                .foregroundColor(.white.opacity(0.65))
                                                .lineLimit(1)
                                        }
                                        Spacer()
                                    }
                                }
                                .buttonStyle(.plain)

                                if let firstPlaylist = access.playlists.first {
                                    Button {
                                        access.addTrack(track, to: firstPlaylist.id)
                                    } label: {
                                        Image(systemName: "plus.circle")
                                            .font(.system(size: 20))
                                            .foregroundColor(access.activeTheme.accent)
                                    }
                                }
                            }
                            .padding(10)
                            .background(access.activeTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
        }
    }

    private func runSearch() {
        isSearching = true
        let q = query
        Task {
            results = await audio.searchSongs(query: q, limit: 25)
            isSearching = false
        }
    }
}
