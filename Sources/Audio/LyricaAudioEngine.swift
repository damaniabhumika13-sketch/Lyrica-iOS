import Foundation
import AVFoundation
import Combine

private struct ITunesSearchResponse: Decodable {
    let results: [ITunesTrackDTO]
}

private struct ITunesTrackDTO: Decodable {
    let trackId: Int?
    let trackName: String?
    let artistName: String?
    let collectionName: String?
    let artworkUrl100: String?
    let previewUrl: String?
    let trackTimeMillis: Double?
}

private struct LrcLibResponse: Decodable {
    let syncedLyrics: String?
    let plainLyrics: String?
}

@MainActor
final class LyricaAudioEngine: ObservableObject {
    @Published var queue: [LyricaTrack] = LyricaTrack.sampleTracks
    @Published var currentTrack: LyricaTrack? = LyricaTrack.sampleTracks.first
    @Published var isPlaying: Bool = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 185
    @Published var lyrics: [LyricaLyricLine] = LyricaLRCParser.fallbackLyrics(for: LyricaTrack.sampleTracks[0])
    @Published var activeLineIndex: Int = 0
    @Published var bassPulse: Double = 0
    @Published var isBeatDrop: Bool = false
    @Published var dropProgress: Double = 0
    @Published var showPlayerSheet: Bool = false
    @Published var showVoidMode: Bool = false

    private var player: AVPlayer?
    private var timeObserver: Any?
    private var simulatedTimer: Timer?

    init() {
        startSimulatedBeatClock()
    }

    deinit {
        simulatedTimer?.invalidate()
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
        }
    }

    func playTrack(_ track: LyricaTrack, in newQueue: [LyricaTrack]? = nil) {
        if let newQueue = newQueue, !newQueue.isEmpty {
            queue = newQueue
        } else if !queue.contains(where: { $0.id == track.id }) {
            queue.append(track)
        }

        currentTrack = track
        currentTime = 0
        duration = max(track.durationSec, 30)
        lyrics = LyricaLRCParser.fallbackLyrics(for: track)
        activeLineIndex = 0
        isPlaying = true

        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }

        if let url = track.playableURL {
            let item = AVPlayerItem(url: url)
            let newPlayer = AVPlayer(playerItem: item)
            player = newPlayer
            let interval = CMTime(seconds: 0.05, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
            timeObserver = newPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
                guard let self = self else { return }
                let secs = time.seconds
                if secs.isFinite && secs >= 0 {
                    self.currentTime = secs
                    if let d = self.player?.currentItem?.duration.seconds, d.isFinite && d > 1 {
                        self.duration = d
                    }
                    self.updateActiveLine()
                }
            }
            newPlayer.play()
        } else {
            player?.pause()
            player = nil
        }

        Task {
            let fetched = await fetchSyncedLyrics(title: track.title, artist: track.artist)
            if self.currentTrack?.id == track.id && !fetched.isEmpty {
                self.lyrics = fetched
                self.updateActiveLine()
            }
        }
    }

    func togglePlayPause() {
        isPlaying.toggle()
        if isPlaying {
            player?.play()
        } else {
            player?.pause()
        }
    }

    func seek(to seconds: Double) {
        let clamped = min(max(seconds, 0), max(duration, 1))
        currentTime = clamped
        updateActiveLine()
        let cm = CMTime(seconds: clamped, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player?.seek(to: cm)
    }

    func skipNext() {
        guard !queue.isEmpty else { return }
        if let current = currentTrack, let idx = queue.firstIndex(where: { $0.id == current.id }) {
            let nextIdx = (idx + 1) % queue.count
            playTrack(queue[nextIdx])
        } else {
            playTrack(queue[0])
        }
    }

    func skipPrevious() {
        guard !queue.isEmpty else { return }
        if currentTime > 3 {
            seek(to: 0)
            return
        }
        if let current = currentTrack, let idx = queue.firstIndex(where: { $0.id == current.id }) {
            let prevIdx = (idx - 1 + queue.count) % queue.count
            playTrack(queue[prevIdx])
        } else {
            playTrack(queue[0])
        }
    }

    func importLocalAudio(from sourceURL: URL) -> LyricaTrack? {
        let accessed = sourceURL.startAccessingSecurityScopedResource()
        defer { if accessed { sourceURL.stopAccessingSecurityScopedResource() } }

        do {
            let fm = FileManager.default
            let docs = fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let folder = docs.appendingPathComponent("LyricaAudio", isDirectory: true)
            try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            let destName = "\(UUID().uuidString)-\(sourceURL.lastPathComponent)"
            let destURL = folder.appendingPathComponent(destName)
            try fm.copyItem(at: sourceURL, to: destURL)

            let asset = AVURLAsset(url: destURL)
            let dur = CMTimeGetSeconds(asset.duration)
            let cleanTitle = sourceURL.deletingPathExtension().lastPathComponent
            let track = LyricaTrack(
                id: "local-\(UUID().uuidString)",
                title: cleanTitle,
                artist: "Local Library",
                album: "Imported on iPhone",
                artworkURLString: nil,
                streamURLString: nil,
                localFileName: destName,
                durationSec: (dur.isFinite && dur > 0) ? dur : 180
            )
            playTrack(track)
            return track
        } catch {
            return nil
        }
    }

    func searchSongs(query: String, limit: Int = 18) async -> [LyricaTrack] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://itunes.apple.com/search?term=\(encoded)&entity=song&limit=\(limit)") else {
            return []
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(ITunesSearchResponse.self, from: data)
            return decoded.results.compactMap { dto in
                guard let name = dto.trackName, let artist = dto.artistName else { return nil }
                return LyricaTrack(
                    id: "itunes-\(dto.trackId ?? Int.random(in: 1...999999))",
                    title: name,
                    artist: artist,
                    album: dto.collectionName ?? "Single",
                    artworkURLString: dto.artworkUrl100,
                    streamURLString: dto.previewUrl,
                    localFileName: nil,
                    durationSec: 30.0
                )
            }
        } catch {
            return []
        }
    }

    private func fetchSyncedLyrics(title: String, artist: String) async -> [LyricaLyricLine] {
        guard let tEnc = title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let aEnc = artist.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://lrclib.net/api/get?track_name=\(tEnc)&artist_name=\(aEnc)") else {
            return []
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let res = try JSONDecoder().decode(LrcLibResponse.self, from: data)
            if let synced = res.syncedLyrics, !synced.isEmpty {
                return LyricaLRCParser.parse(synced)
            }
            if let plain = res.plainLyrics, !plain.isEmpty {
                let rawLines = plain.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                let step = max(2.4, duration / Double(max(rawLines.count, 1)))
                return rawLines.enumerated().map { idx, txt in
                    LyricaLyricLine(id: idx, timeSec: Double(idx) * step, text: txt)
                }
            }
        } catch {
            // Fall back smoothly to generated synced lines.
        }
        return []
    }

    private func updateActiveLine() {
        guard !lyrics.isEmpty else { activeLineIndex = 0; return }
        if let idx = lyrics.lastIndex(where: { $0.timeSec <= currentTime }) {
            activeLineIndex = idx
        } else {
            activeLineIndex = 0
        }
    }

    private func startSimulatedBeatClock() {
        simulatedTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self else { return }
                if self.isPlaying && self.player == nil {
                    self.currentTime += 1.0 / 30.0
                    if self.currentTime >= self.duration {
                        self.skipNext()
                    } else {
                        self.updateActiveLine()
                    }
                }
                if self.isPlaying {
                    let phase = self.currentTime * 2.15 * Double.pi
                    let rawPulse = max(0, sin(phase))
                    self.bassPulse = pow(rawPulse, 3.0)
                    let cycle = self.currentTime.truncatingRemainder(dividingBy: 16.0)
                    let dropNow = cycle >= 10.5 && cycle <= 14.2
                    self.isBeatDrop = dropNow
                    let targetDrop = dropNow ? 1.0 : 0.0
                    self.dropProgress += (targetDrop - self.dropProgress) * 0.14
                } else {
                    self.bassPulse *= 0.85
                    self.isBeatDrop = false
                    self.dropProgress *= 0.88
                }
            }
        }
    }
}
