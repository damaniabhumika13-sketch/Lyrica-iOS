import SwiftUI

enum NiravDestination {
    case home, search, library, settings, appIcons, vipAccess, voidMode, quiz
}

struct LyricaNiravOverlay: View {
    @EnvironmentObject private var access: LyricaAccessManager
    @EnvironmentObject private var audio: LyricaAudioEngine
    let startInTutorial: Bool
    let onDismiss: () -> Void
    let onNavigate: (NiravDestination) -> Void

    @State private var bubbleText: String = "Hey! I'm Buff Nirav. Tap anything below or ask me where a feature lives!"
    @State private var questionText: String = ""
    @State private var playlistName: String = ""
    @State private var showPlaylistPrompt: Bool = false
    @State private var creationPhase: Int = 0 // 0=idle, 1=scribble/burn/erase, 2=curtains closing, 3=curtains open+bow
    @State private var curtainProgress: CGFloat = 0
    @State private var isFlexing: Bool = false
    @State private var tutorialStep: Int = 0
    @State private var showTutorial: Bool = false
    @State private var startDate: Date = Date()

    private let tutorialSlides: [(title: String, body: String)] = [
        ("Void Mode & 12 Lyric Worlds", "Open any song, tap VOID MODE at the bottom, then hit STYLE to pick Deep Void, Liquid Glass, Paper Ink, Doomsday, or 3 Secret VIP Worlds!"),
        ("10 Custom App Icons & VIP Crown", "Swap icons in Settings → App Icons — unlock the Secret VIP Royal Crown with your Owner, VIP, or Tester badge!"),
        ("Ask Nirav & Red-Curtain Playlists", "Ask me where any setting is, pull Quiz/Wildcard songs, or watch me build a real playlist with a red-curtain bow!")
    ]

    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea().onTapGesture {
                if creationPhase == 0 { onDismiss() }
            }

            VStack(spacing: 14) {
                HStack {
                    Text("BUFF NIRAV")
                        .font(.system(size: 13, weight: .black))
                        .tracking(1.6)
                        .foregroundColor(access.activeTheme.accent)
                    Spacer()
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }

                // Animated hand-drawn Buff Nirav canvas
                TimelineView(.animation) { timeline in
                    let t = timeline.date.timeIntervalSince(startDate)
                    Canvas { context, size in
                        drawBuffNirav(context: &context, feet: CGPoint(x: size.width * 0.5, y: size.height * 0.90), t: t, flexing: isFlexing, bowing: creationPhase == 3, accent: access.activeTheme.accent)
                    }
                    .frame(height: 112)
                }

                // Comic speech bubble
                Text(bubbleText)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                if creationPhase == 1 {
                    ProgressView("Scribbling, burning & erasing tracks into your playlist...")
                        .tint(access.activeTheme.accent)
                        .foregroundColor(.white)
                } else if showTutorial {
                    VStack(spacing: 8) {
                        Text(tutorialSlides[tutorialStep].title)
                            .font(.system(size: 15, weight: .black))
                            .foregroundColor(access.activeTheme.accent)
                        Text(tutorialSlides[tutorialStep].body)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                        Button {
                            if tutorialStep < tutorialSlides.count - 1 {
                                tutorialStep += 1
                            } else {
                                showTutorial = false
                                bubbleText = "Tour done! What do you wanna do next?"
                            }
                        } label: {
                            Text(tutorialStep < tutorialSlides.count - 1 ? "Next Tip" : "Got It!")
                                .font(.system(size: 13, weight: .extrabold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 9)
                                .background(access.activeTheme.accent)
                                .clipShape(Capsule())
                        }
                    }
                } else {
                    // Ask Nirav input
                    HStack(spacing: 8) {
                        TextField("Ask Nirav (e.g. app icon, vip, doomsday)...", text: $questionText)
                            .font(.system(size: 13))
                            .padding(10)
                            .background(Color.white.opacity(0.1))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        Button("Ask") { handleQuestion() }
                            .font(.system(size: 13, weight: .extrabold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(access.activeTheme.accent)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Quick Action Buttons
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        niravBtn("Pull Quiz Songs") { pullQuizSongs() }
                        niravBtn("Wildcard Song") { pullWildcard() }
                        niravBtn("Create Playlist") { playlistName = ""; showPlaylistPrompt = true }
                        niravBtn("Hype & Flex 💪") { hypeAndFlex() }
                        niravBtn("Feature Tour") { tutorialStep = 0; showTutorial = true }
                        niravBtn("Retake Quiz") { onNavigate(.quiz) }
                    }
                }
            }
            .padding(20)
            .background(Color(hex: 0x0E0C18))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(access.activeTheme.accent.opacity(0.55), lineWidth: 1.5))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 20)

            // Red Velvet Theater Curtains for Playlist Creation Reveal!
            if creationPhase >= 2 {
                GeometryReader { geo in
                    let closed = creationPhase == 2
                    let width = geo.size.width * 0.52 * (closed ? curtainProgress : (1.0 - curtainProgress))
                    HStack(spacing: 0) {
                        LinearGradient(colors: [Color(hex: 0x52000E), Color(hex: 0xB3001E)], startPoint: .leading, endPoint: .trailing)
                            .frame(width: max(0, width))
                        Spacer(minLength: 0)
                        LinearGradient(colors: [Color(hex: 0xB3001E), Color(hex: 0x52000E)], startPoint: .leading, endPoint: .trailing)
                            .frame(width: max(0, width))
                    }
                    .ignoresSafeArea()
                }
                .allowsHitTesting(false)
            }
        }
        .onAppear {
            startDate = Date()
            if startInTutorial {
                showTutorial = true
                bubbleText = "Welcome to LYRICA! Let me flex and show you around!"
            }
        }
        .alert("Name Your Nirav Playlist", isPresented: $showPlaylistPrompt) {
            TextField("e.g. Late Night Gains", text: $playlistName)
            Button("Build It!") {
                let clean = playlistName.trimmingCharacters(in: .whitespacesAndNewlines)
                startPlaylistCreation(name: clean.isEmpty ? "Nirav's Mix" : clean)
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func niravBtn(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func handleQuestion() {
        let q = questionText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        questionText = ""
        if q.contains("icon") || q.contains("crown") || q.contains("logo") {
            bubbleText = "Taking you to App Icons! Check out the Secret VIP Royal Crown!"
            onNavigate(.appIcons)
        } else if q.contains("vip") || q.contains("tester") || q.contains("owner") || q.contains("code") || q.contains("badge") {
            bubbleText = "Let's head to Tester & VIP Access!"
            onNavigate(.vipAccess)
        } else if q.contains("void") || q.contains("doom") || q.contains("wolverine") || q.contains("deadpool") || q.contains("reed") || q.contains("glass") || q.contains("paper") || q.contains("lyric") {
            bubbleText = "Launching Void Mode! Tap STYLE to explore all 12 worlds!"
            onNavigate(.voidMode)
        } else if q.contains("playlist") || q.contains("library") || q.contains("import") {
            bubbleText = "Walking you to your Library!"
            onNavigate(.library)
        } else if q.contains("search") || q.contains("song") {
            bubbleText = "Let's find a song in Search!"
            onNavigate(.search)
        } else if q.contains("quiz") || q.contains("genre") {
            bubbleText = "Reopening your Taste Quiz!"
            onNavigate(.quiz)
        } else if q.contains("theme") || q.contains("color") || q.contains("setting") {
            bubbleText = "Opening Settings!"
            onNavigate(.settings)
        } else {
            bubbleText = "Try asking about 'app icon', 'vip code', 'doomsday', 'void mode', 'playlist', or 'quiz'!"
        }
    }

    private func pullQuizSongs() {
        bubbleText = "Pulling fresh songs tuned to your quiz picks..."
        let q = access.buildQuizQueries().first ?? "pop hits"
        Task {
            let tracks = await audio.searchSongs(query: q, limit: 8)
            if let first = tracks.first {
                audio.playTrack(first, in: tracks)
                bubbleText = "Boom! Playing \"\(first.title)\" by \(first.artist)!"
            } else {
                bubbleText = "No network results right now — try playing a track from your Library!"
            }
        }
    }

    private func pullWildcard() {
        let q = access.buildWildcardQuery()
        bubbleText = "Wildcard time! Stepping way outside your taste with \(q)..."
        Task {
            let tracks = await audio.searchSongs(query: q, limit: 6)
            if let first = tracks.first {
                audio.playTrack(first, in: tracks)
                bubbleText = "Surprise pick: \"\(first.title)\" — \(first.artist)!"
            }
        }
    }

    private func hypeAndFlex() {
        isFlexing = true
        let quotes = [
            "One more rep! One more replay! Massive aura today! 💪",
            "Turn that bass up — Nirav approves every single drop! 🔥",
            "Every playlist I build hits 10/10 zero filler! 😎"
        ]
        bubbleText = quotes.randomElement() ?? quotes[0]
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            isFlexing = false
        }
    }

    private func startPlaylistCreation(name: String) {
        creationPhase = 1
        bubbleText = "Hold tight! Scribbling, burning & erasing tracks for \"\(name)\"..."
        Task {
            let query = access.buildQuizQueries().first ?? "electronic pop"
            let found = await audio.searchSongs(query: query, limit: 8)
            let tracks = found.isEmpty ? LyricaTrack.sampleTracks : found
            try? await Task.sleep(nanoseconds: 1_100_000_000)
            access.addPlaylist(LyricaPlaylist(name: name, tracks: tracks, createdByNirav: true))

            // Curtains close -> open while Nirav bows!
            creationPhase = 2
            curtainProgress = 0
            withAnimation(.easeInOut(duration: 0.45)) { curtainProgress = 1 }
            try? await Task.sleep(nanoseconds: 550_000_000)
            creationPhase = 3
            curtainProgress = 0
            withAnimation(.easeInOut(duration: 0.65)) { curtainProgress = 1 }
            bubbleText = "Ta-da! *Bows* \"\(name)\" is saved in your Library with \(tracks.count) tracks!"
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            creationPhase = 0
        }
    }

    private func drawBuffNirav(context: inout GraphicsContext, feet: CGPoint, t: Double, flexing: Bool, bowing: Bool, accent: Color) {
        let bob = CGFloat(abs(sin(t * 3.0)) * 3.0)
        let lean: CGFloat = bowing ? 8.0 : 0.0
        let hip = CGPoint(x: feet.x, y: feet.y - 24 - bob)
        let shoulder = CGPoint(x: hip.x + lean, y: hip.y - 28)
        let head = CGPoint(x: shoulder.x + lean * 0.4, y: shoulder.y - 16)

        var legs = Path()
        legs.move(to: hip); legs.addLine(to: CGPoint(x: feet.x - 10, y: feet.y))
        legs.move(to: hip); legs.addLine(to: CGPoint(x: feet.x + 10, y: feet.y))
        context.stroke(legs, with: .color(.white), lineWidth: 3.6)

        var torso = Path()
        torso.move(to: CGPoint(x: shoulder.x - 16, y: shoulder.y))
        torso.addLine(to: CGPoint(x: shoulder.x + 16, y: shoulder.y))
        torso.addLine(to: CGPoint(x: hip.x + 7, y: hip.y))
        torso.addLine(to: CGPoint(x: hip.x - 7, y: hip.y))
        torso.closeSubpath()
        context.fill(torso, with: .color(Color(hex: 0x161428)))
        context.stroke(torso, with: .color(accent), lineWidth: 2.6)

        var pecs = Path()
        pecs.move(to: CGPoint(x: shoulder.x - 11, y: shoulder.y + 10))
        pecs.addLine(to: CGPoint(x: shoulder.x + 11, y: shoulder.y + 10))
        context.stroke(pecs, with: .color(.white.opacity(0.75)), lineWidth: 1.6)

        var arms = Path()
        if flexing {
            arms.move(to: CGPoint(x: shoulder.x - 16, y: shoulder.y + 2)); arms.addLine(to: CGPoint(x: shoulder.x - 30, y: shoulder.y - 10)); arms.addLine(to: CGPoint(x: shoulder.x - 22, y: shoulder.y - 26))
            arms.move(to: CGPoint(x: shoulder.x + 16, y: shoulder.y + 2)); arms.addLine(to: CGPoint(x: shoulder.x + 30, y: shoulder.y - 10)); arms.addLine(to: CGPoint(x: shoulder.x + 22, y: shoulder.y - 26))
        } else {
            let wave = CGFloat(sin(t * 4.5) * 6.0)
            arms.move(to: CGPoint(x: shoulder.x - 16, y: shoulder.y + 2)); arms.addLine(to: CGPoint(x: shoulder.x - 26, y: shoulder.y + 18))
            arms.move(to: CGPoint(x: shoulder.x + 16, y: shoulder.y + 2)); arms.addLine(to: CGPoint(x: shoulder.x + 28, y: shoulder.y - 10 + wave))
        }
        context.stroke(arms, with: .color(.white), lineWidth: 3.4)

        let hRect = CGRect(x: head.x - 13, y: head.y - 13, width: 26, height: 26)
        context.fill(Path(ellipseIn: hRect), with: .color(Color(hex: 0x161428)))
        context.stroke(Path(ellipseIn: hRect), with: .color(.white), lineWidth: 2.6)
        context.fill(Path(ellipseIn: CGRect(x: head.x - 6, y: head.y - 3, width: 4, height: 4)), with: .color(.white))
        context.fill(Path(ellipseIn: CGRect(x: head.x + 2, y: head.y - 3, width: 4, height: 4)), with: .color(.white))
        var smile = Path()
        smile.move(to: CGPoint(x: head.x - 6, y: head.y + 4))
        smile.addQuadCurve(to: CGPoint(x: head.x + 7, y: head.y + 1), control: CGPoint(x: head.x, y: head.y + 8))
        context.stroke(smile, with: .color(.white), lineWidth: 2.0)
    }
}
