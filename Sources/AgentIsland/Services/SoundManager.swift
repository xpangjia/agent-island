import AVFoundation
import Foundation

enum SoundEvent: Sendable {
    case sessionStart
    case taskComplete
    case taskError
    case approval
    case confirmation
}

@MainActor
final class SoundManager {
    static let shared = SoundManager()

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private let sampleRate: Double = 44100
    private let settings: SettingsStore

    private init() {
        self.settings = SettingsStore.shared
    }

    // MARK: - Public

    func play(_ event: SoundEvent) {
        guard settings.soundEnabled else { return }

        switch event {
        case .sessionStart:
            guard settings.soundSessionStart else { return }
        case .taskComplete:
            guard settings.soundSessionComplete else { return }
        case .taskError:
            guard settings.soundSessionError else { return }
        case .approval:
            guard settings.soundApproval else { return }
        case .confirmation:
            guard settings.soundConfirmation else { return }
        }

        let buffer = generateBuffer(for: event)
        playBuffer(buffer)
    }

    // MARK: - Sound Synthesis

    private func generateBuffer(for event: SoundEvent) -> AVAudioPCMBuffer {
        switch event {
        case .sessionStart:
            return generateArpeggio(frequencies: [261.63, 329.63, 392.00], noteDuration: 0.08, waveform: .square)
        case .taskComplete:
            return generateArpeggio(frequencies: [880.0], noteDuration: 0.12, waveform: .sine)
        case .taskError:
            return generateArpeggio(frequencies: [220.0, 196.0], noteDuration: 0.15, waveform: .square)
        case .approval:
            return generateArpeggio(frequencies: [660.0, 660.0], noteDuration: 0.06, waveform: .square)
        case .confirmation:
            return generateArpeggio(frequencies: [523.25], noteDuration: 0.1, waveform: .sine)
        }
    }

    private enum Waveform {
        case sine
        case square
    }

    private func generateArpeggio(frequencies: [Double], noteDuration: Double, waveform: Waveform) -> AVAudioPCMBuffer {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let totalSamples = Int(Double(frequencies.count) * noteDuration * sampleRate)
        let gapSamples = Int(0.02 * sampleRate) // 20ms gap between notes
        let totalWithGaps = totalSamples + gapSamples * max(0, frequencies.count - 1)

        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(totalWithGaps))!
        buffer.frameLength = AVAudioFrameCount(totalWithGaps)
        let data = buffer.floatChannelData![0]

        let volume = Float(settings.soundVolume * 0.3) // Scale down to avoid being too loud

        var offset = 0
        for (index, freq) in frequencies.enumerated() {
            let samplesPerNote = Int(noteDuration * sampleRate)
            for i in 0..<samplesPerNote {
                let t = Double(i) / sampleRate
                let envelope = envelopeValue(sample: i, total: samplesPerNote)
                let sample: Float

                switch waveform {
                case .sine:
                    sample = Float(sin(2.0 * .pi * freq * t)) * volume * Float(envelope)
                case .square:
                    let sine = sin(2.0 * .pi * freq * t)
                    sample = Float(sine >= 0 ? 1.0 : -1.0) * volume * 0.5 * Float(envelope)
                }

                data[offset + i] = sample
            }
            offset += samplesPerNote

            // Add gap
            if index < frequencies.count - 1 {
                for i in 0..<gapSamples {
                    data[offset + i] = 0
                }
                offset += gapSamples
            }
        }

        return buffer
    }

    private func envelopeValue(sample: Int, total: Int) -> Double {
        let attackSamples = min(Int(0.005 * sampleRate), total / 4)
        let releaseSamples = min(Int(0.02 * sampleRate), total / 3)

        if sample < attackSamples {
            return Double(sample) / Double(attackSamples)
        } else if sample > total - releaseSamples {
            return Double(total - sample) / Double(releaseSamples)
        }
        return 1.0
    }

    // MARK: - Playback

    private func playBuffer(_ buffer: AVAudioPCMBuffer) {
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: buffer.format)

        do {
            try engine.start()
            player.play()
            player.scheduleBuffer(buffer) {
                DispatchQueue.main.async {
                    engine.stop()
                }
            }
            // Keep references alive until playback completes
            self.audioEngine = engine
            self.playerNode = player
        } catch {
            print("[SoundManager] Failed to play: \(error)")
        }
    }
}
