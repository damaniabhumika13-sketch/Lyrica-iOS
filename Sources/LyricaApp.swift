import SwiftUI
import AVFoundation

@main
struct LyricaApp: App {
    @StateObject private var accessManager = LyricaAccessManager()
    @StateObject private var audioEngine = LyricaAudioEngine()

    init() {
        configureAudioSession()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(accessManager)
                .environmentObject(audioEngine)
                .preferredColorScheme(.dark)
        }
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
        } catch {
            // Audio session will retry automatically upon playback start.
        }
    }
}
