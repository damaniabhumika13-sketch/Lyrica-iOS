import SwiftUI

struct LyricaPlayerSheet: View {
    @EnvironmentObject private var access: LyricaAccessManager
    @EnvironmentObject private var audio: LyricaAudioEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            if audio.showVoidMode {
                LyricaVoidView(onExitVoid: { audio.showVoidMode = false })
                    .ignoresSafeArea()
            } else {
                standardPlayer
            }
        }
        .preferredColorScheme(.dark)
    }

    private var standardPlayer: some View {
        let track = audio.currentTrack ?? LyricaTrack.sampleTracks[0]
        return ZStack {
            LinearGradient(
                colors: [access.activeTheme.accent.opacity(0.26), access.activeTheme.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Text("NOW PLAYING")
                        .font(.system(size: 11, weight: .black))
                        .tracking(1.6)
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text("LYRICA")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(access.activeTheme.accent)
                }

                Spacer()

                LyricaArtworkView(url: track.artworkURL, size: 280, accent: access.activeTheme.accent)
                    .shadow(color: access.activeTheme.accent.opacity(0.35), radius: 28)

                VStack(spacing: 6) {
                    Text(track.title)
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text(track.artist)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white.opacity(0.72))
                }

                VStack(spacing: 6) {
                    Slider(
                        value: Binding(
                            get: { min(audio.currentTime, max(audio.duration, 1)) },
                            set: { audio.seek(to: $0) }
                        ),
                        in: 0...max(audio.duration, 1)
                    )
                    .tint(access.activeTheme.accent)
                    HStack {
                        Text(formatTime(audio.currentTime))
                        Spacer()
                        Text(formatTime(audio.duration))
                    }
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.white.opacity(0.6))
                }

                HStack(spacing: 42) {
                    Button { audio.skipPrevious() } label: {
                        Image(systemName: "backward.fill").font(.system(size: 28)).foregroundColor(.white)
                    }
                    Button { audio.togglePlayPause() } label: {
                        Image(systemName: audio.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 66))
                            .foregroundColor(access.activeTheme.accent)
                    }
                    Button { audio.skipNext() } label: {
                        Image(systemName: "forward.fill").font(.system(size: 28)).foregroundColor(.white)
                    }
                }

                Spacer()

                // Prominent VOID MODE button near the bottom!
                Button {
                    audio.showVoidMode = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                        Text("VOID MODE · 12 WORLDS")
                            .font(.system(size: 13, weight: .black))
                            .tracking(1.0)
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(access.activeTheme.accent)
                    .clipShape(Capsule())
                }
            }
            .padding(24)
        }
    }

    private func formatTime(_ sec: Double) -> String {
        let total = max(0, Int(sec))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
