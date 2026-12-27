import SwiftUI
import UniformTypeIdentifiers

struct LyricaLibraryView: View {
    @EnvironmentObject private var access: LyricaAccessManager
    @EnvironmentObject private var audio: LyricaAudioEngine

    @State private var showImporter: Bool = false
    @State private var showNewPlaylistAlert: Bool = false
    @State private var newPlaylistName: String = ""
    @State private var importMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 10) {
                    Button {
                        showImporter = true
                    } label: {
                        Label("Import Audio", systemImage: "square.and.arrow.down")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(access.activeTheme.accent)
                            .clipShape(Capsule())
                    }
                    Button {
                        newPlaylistName = ""
                        showNewPlaylistAlert = true
                    } label: {
                        Label("New Playlist", systemImage: "plus")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(access.activeTheme.surface)
                            .clipShape(Capsule())
                    }
                }

                if let msg = importMessage {
                    Text(msg)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(access.activeTheme.accent)
                }

                Text("Your Playlists")
                    .font(.system(size: 18, weight: .extrabold))
                    .foregroundColor(.white)

                ForEach(access.playlists) { playlist in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(playlist.name)
                                        .font(.system(size: 16, weight: .extrabold))
                                        .foregroundColor(.white)
                                    if playlist.createdByNirav {
                                        Text("NIRAV")
                                            .font(.system(size: 9, weight: .black))
                                            .foregroundColor(.black)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(access.activeTheme.accent)
                                            .clipShape(Capsule())
                                    }
                                }
                                Text("\(playlist.tracks.count) tracks")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            Spacer()
                            if let first = playlist.tracks.first {
                                Button {
                                    audio.playTrack(first, in: playlist.tracks)
                                    audio.showPlayerSheet = true
                                } label: {
                                    Image(systemName: "play.fill")
                                        .foregroundColor(access.activeTheme.accent)
                                        .padding(10)
                                        .background(Color.white.opacity(0.08))
                                        .clipShape(Circle())
                                }
                            }
                        }
                        ForEach(playlist.tracks.prefix(4)) { track in
                            Button {
                                audio.playTrack(track, in: playlist.tracks)
                                audio.showPlayerSheet = true
                            } label: {
                                HStack(spacing: 10) {
                                    LyricaArtworkView(url: track.artworkURL, size: 36, accent: access.activeTheme.accent)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(track.title)
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        Text(track.artist)
                                            .font(.system(size: 11))
                                            .foregroundColor(.white.opacity(0.6))
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(14)
                    .background(access.activeTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding(16)
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.audio, .mp3, .mpeg4Audio, .wav],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let first = urls.first, let track = audio.importLocalAudio(from: first) {
                    if let firstPl = access.playlists.first {
                        access.addTrack(track, to: firstPl.id)
                    }
                    importMessage = "Imported \"\(track.title)\" into Library!"
                    audio.showPlayerSheet = true
                }
            case .failure(let error):
                importMessage = "Import failed: \(error.localizedDescription)"
            }
        }
        .alert("New Playlist", isPresented: $showNewPlaylistAlert) {
            TextField("Playlist name", text: $newPlaylistName)
            Button("Create") {
                let name = newPlaylistName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty {
                    access.addPlaylist(LyricaPlaylist(name: name, tracks: [], createdByNirav: false))
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
