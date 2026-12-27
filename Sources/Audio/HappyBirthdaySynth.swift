import Foundation
import AVFoundation

/// Offline polyphonic F-major "Happy Birthday to You" chime synthesizer via AVAudioEngine.
final class HappyBirthdaySynth {
    private var engine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var buffer: AVAudioPCMBuffer?
    private var isLooping = false

    func start() {
        stop()
        isLooping = true
        guard let pcm = buildMelodyBuffer() else { return }
        buffer = pcm

        let newEngine = AVAudioEngine()
        let node = AVAudioPlayerNode()
        newEngine.attach(node)
        newEngine.connect(node, to: newEngine.mainMixerNode, format: pcm.format)
        do {
            try newEngine.start()
            engine = newEngine
            playerNode = node
            node.scheduleBuffer(pcm, at: nil, options: .loops, completionHandler: nil)
            node.play()
        } catch {
            stop()
        }
    }

    func stop() {
        isLooping = false
        playerNode?.stop()
        engine?.stop()
        playerNode = nil
        engine = nil
    }

    private func buildMelodyBuffer() -> AVAudioPCMBuffer? {
        let sampleRate: Double = 44_100
        let fChord: [Double] = [174.61, 220.00, 261.63]
        let c7Chord: [Double] = [130.81, 196.00, 233.08, 261.63]
        let bbChord: [Double] = [116.54, 174.61, 233.08]
        let rest: [Double] = []

        let notes: [(freq: Double, dur: Double, chord: [Double])] = [
            (523.25, 0.32, rest), (523.25, 0.16, rest), (587.33, 0.46, fChord), (523.25, 0.46, fChord), (698.46, 0.46, fChord), (659.25, 0.92, c7Chord),
            (523.25, 0.32, rest), (523.25, 0.16, rest), (587.33, 0.46, c7Chord), (523.25, 0.46, c7Chord), (783.99, 0.46, c7Chord), (698.46, 0.92, fChord),
            (523.25, 0.32, rest), (523.25, 0.16, rest), (1046.50, 0.46, fChord), (880.00, 0.46, fChord), (698.46, 0.46, bbChord), (659.25, 0.46, bbChord), (587.33, 0.88, bbChord),
            (932.33, 0.32, rest), (932.33, 0.16, rest), (880.00, 0.46, fChord), (698.46, 0.46, c7Chord), (783.99, 0.46, c7Chord), (698.46, 1.25, fChord)
        ]

        let totalSec = notes.reduce(0.0) { $0 + $1.dur } + 1.4
        let frameCount = AVAudioFrameCount(totalSec * sampleRate)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let pcm = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channel = pcm.floatChannelData?[0] else {
            return nil
        }
        pcm.frameLength = frameCount
        let twoPi = 2.0 * Double.pi
        var cursor = 0

        for note in notes {
            let nSamples = Int(note.dur * sampleRate)
            let attack = max(Int(sampleRate * 0.012), 1)
            let release = max(Int(sampleRate * 0.025), 1)
            for i in 0..<nSamples where cursor + i < Int(frameCount) {
                let t = Double(i) / sampleRate
                let envA = i < attack ? Double(i) / Double(attack) : 1.0
                let envR = i > nSamples - release ? max(0.0, Double(nSamples - i) / Double(release)) : 1.0
                let envD = exp(-t * 2.8)
                let melEnv = envA * envR * (0.28 + 0.72 * envD)
                let fund = sin(twoPi * note.freq * t)
                let h2 = sin(twoPi * note.freq * 2.0 * t) * 0.28
                let h3 = sin(twoPi * note.freq * 3.0 * t) * 0.10
                var mix = (fund + h2 + h3) * melEnv * 0.40

                if !note.chord.isEmpty {
                    var cSum = 0.0
                    for cf in note.chord { cSum += sin(twoPi * cf * t) }
                    let cEnv = envA * envR * (0.45 + 0.55 * exp(-t * 1.4))
                    mix += (cSum / Double(note.chord.count)) * cEnv * 0.16
                }
                channel[cursor + i] = Float(max(-0.95, min(0.95, mix)))
            }
            cursor += nSamples
        }
        return pcm
    }
}
