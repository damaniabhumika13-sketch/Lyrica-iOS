import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var access: LyricaAccessManager
    @EnvironmentObject private var audio: LyricaAudioEngine

    @State private var selectedTab: LyricaTab = .home
    @State private var showNiravOverlay: Bool = false
    @State private var niravStartTutorial: Bool = false
    @State private var showQuizModal: Bool = false
    @State private var showSettingsIcons: Bool = false
    @State private var showSettingsAccess: Bool = false

    private let todayBirthday: LyricaBirthdayPerson? = detectTodayLyricaBirthday()
    @State private var showBirthdayOverlay: Bool = detectTodayLyricaBirthday() != nil

    var body: some View {
        ZStack {
            access.activeTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                TabView(selection: $selectedTab) {
                    LyricaHomeView(onOpenNirav: { openNirav(tutorial: false) })
                        .tag(LyricaTab.home)
                    LyricaSearchView()
                        .tag(LyricaTab.search)
                    LyricaLibraryView()
                        .tag(LyricaTab.library)
                    LyricaSettingsView(
                        openIconsTrigger: $showSettingsIcons,
                        openAccessTrigger: $showSettingsAccess,
                        onRetakeQuiz: { showQuizModal = true }
                    )
                    .tag(LyricaTab.settings)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                if let track = audio.currentTrack {
                    miniPlayerBar(track: track)
                        .padding(.horizontal, 12)
                        .padding(.bottom, 6)
                }

                bottomTabBar
            }

            if !access.brandingShown {
                LyricaBrandingIntroView {
                    access.markBrandingShown()
                }
                .zIndex(50)
            } else if !access.quizCompleted || showQuizModal {
                LyricaGenreQuizView(
                    onComplete: { langs, genres, moods in
                        access.saveQuiz(languages: langs, genres: genres, moods: moods)
                        showQuizModal = false
                        if !access.niravTutorialSeen && !showBirthdayOverlay {
                            access.markNiravTutorialSeen()
                            openNirav(tutorial: true)
                        }
                    },
                    onSkip: {
                        access.skipQuiz()
                        showQuizModal = false
                        if !access.niravTutorialSeen && !showBirthdayOverlay {
                            access.markNiravTutorialSeen()
                            openNirav(tutorial: true)
                        }
                    }
                )
                .zIndex(45)
            } else if showBirthdayOverlay, let person = todayBirthday {
                LyricaBirthdayOverlay(person: person) {
                    showBirthdayOverlay = false
                    if !access.niravTutorialSeen {
                        access.markNiravTutorialSeen()
                        openNirav(tutorial: true)
                    }
                }
                .zIndex(48)
            }

            if showNiravOverlay {
                LyricaNiravOverlay(
                    startInTutorial: niravStartTutorial,
                    onDismiss: { showNiravOverlay = false },
                    onNavigate: { dest in
                        showNiravOverlay = false
                        switch dest {
                        case .home: selectedTab = .home
                        case .search: selectedTab = .search
                        case .library: selectedTab = .library
                        case .settings: selectedTab = .settings
                        case .appIcons:
                            selectedTab = .settings
                            showSettingsIcons = true
                        case .vipAccess:
                            selectedTab = .settings
                            showSettingsAccess = true
                        case .voidMode:
                            audio.showPlayerSheet = true
                            audio.showVoidMode = true
                        case .quiz:
                            showQuizModal = true
                        }
                    }
                )
                .zIndex(40)
            }
        }
        .sheet(isPresented: $audio.showPlayerSheet) {
            LyricaPlayerSheet()
                .environmentObject(access)
                .environmentObject(audio)
        }
    }

    private func openNirav(tutorial: Bool) {
        niravStartTutorial = tutorial
        showNiravOverlay = true
    }

    private var topBar: some View {
        HStack {
            Text("LYRICA")
                .font(.system(size: 22, weight: .black, design: .rounded))
                .tracking(2.5)
                .foregroundStyle(access.activeTheme.accent)
            Spacer()
            Button {
                openNirav(tutorial: false)
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "figure.strengthtraining.traditional")
                        .font(.system(size: 12, weight: .bold))
                    Text("Nirav")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(access.activeTheme.accent)
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private func miniPlayerBar(track: LyricaTrack) -> some View {
        Button {
            audio.showPlayerSheet = true
        } label: {
            HStack(spacing: 12) {
                LyricaArtworkView(url: track.artworkURL, size: 42, accent: access.activeTheme.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(track.artist)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.65))
                        .lineLimit(1)
                }
                Spacer()
                Button {
                    audio.togglePlayPause()
                } label: {
                    Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(access.activeTheme.accent)
                        .frame(width: 36, height: 36)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(access.activeTheme.surface.opacity(0.95))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(access.activeTheme.accent.opacity(0.28), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var bottomTabBar: some View {
        HStack {
            ForEach(LyricaTab.allCases, id: \.rawValue) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 17, weight: .semibold))
                        Text(tab.rawValue)
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(selectedTab == tab ? access.activeTheme.accent : .white.opacity(0.5))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            }
        }
        .background(access.activeTheme.surface.opacity(0.96))
    }
}

struct LyricaArtworkView: View {
    let url: URL?
    let size: CGFloat
    let accent: Color

    var body: some View {
        Group {
            if let url = url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.2))
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(colors: [accent.opacity(0.45), Color(hex: 0x100E1B)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: "waveform")
                .font(.system(size: size * 0.36, weight: .bold))
                .foregroundColor(.white.opacity(0.85))
        }
    }
}
