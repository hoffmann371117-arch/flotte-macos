import AVFoundation
import Foundation
import FlotteTypes

public final class AcousticSoundAdapter: ServicePorts.SoundPort, @unchecked Sendable {
    private static let MODULE_NAME = "AcousticSoundAdapter"
    private static let SAMPLE_RATE: Double = 44_100.0

    private let logger: ServicePorts.LoggerPort
    private var cachedWavBuffers: [ServicePorts.SoundCue: Data] = [:]
    private var activePlayer: AVAudioPlayer?

    public init(logger: ServicePorts.LoggerPort) {
        self.logger = logger
        // PERF: 初始化时一次性在内存预合成三段轻量 16-bit PCM 泛音 WAV，播放时零实时波形计算
        self.cachedWavBuffers[.phaseCompleted] = Self.buildChimeWav(
            frequencies: [432.0, 648.0, 864.0],
            duration: 1.75,
            peakGain: 0.22
        )
        self.cachedWavBuffers[.mindfulDroplet] = Self.buildChimeWav(
            frequencies: [528.0, 1056.0],
            duration: 0.65,
            peakGain: 0.10
        )
        self.cachedWavBuffers[.gentleIdleNudge] = Self.buildChimeWav(
            frequencies: [396.0, 528.0],
            duration: 1.15,
            peakGain: 0.16
        )
    }

    public func playCue(_ cue: ServicePorts.SoundCue) {
        guard let wavData = cachedWavBuffers[cue] else { return }
        do {
            let player = try AVAudioPlayer(data: wavData)
            player.prepareToPlay()
            player.play()
            activePlayer = player
        } catch {
            logger.logEntry(ServicePorts.LogEvent(
                module: Self.MODULE_NAME,
                level: .warn,
                message: "播放温和器物提示音失败",
                context: ["cue": cue.rawValue, "error": "\(error)"]
            ))
        }
    }

    private static func buildChimeWav(
        frequencies: [Double],
        duration: Double,
        peakGain: Double
    ) -> Data {
        let frameCount = Int(SAMPLE_RATE * duration)
        var pcmSamples = [Int16](repeating: 0, count: frameCount)
        let attackSeconds = 0.018
        let harmonicCount = Double(max(1, frequencies.count))

        for index in 0..<frameCount {
            let time = Double(index) / SAMPLE_RATE
            let attackEnv = min(1.0, time / attackSeconds)
            let decayEnv = exp(-3.2 * time / duration)
            var mixed = 0.0
            for (rank, freq) in frequencies.enumerated() {
                let weight = 1.0 / Double(rank + 1)
                mixed += weight * sin(2.0 * Double.pi * freq * time)
            }
            let sampleValue = (mixed / harmonicCount) * attackEnv * decayEnv * peakGain
            let clamped = max(-1.0, min(1.0, sampleValue))
            pcmSamples[index] = Int16(clamped * Double(Int16.max))
        }
        return wrapMonoPcmAsWav(samples: pcmSamples, sampleRate: UInt32(SAMPLE_RATE))
    }

    private static func wrapMonoPcmAsWav(samples: [Int16], sampleRate: UInt32) -> Data {
        let dataByteCount = UInt32(samples.count * 2)
        let riffChunkSize = 36 + dataByteCount
        var wav = Data(capacity: Int(44 + dataByteCount))
        wav.append(contentsOf: "RIFF".utf8)
        appendLittleEndian(riffChunkSize, to: &wav)
        wav.append(contentsOf: "WAVEfmt ".utf8)
        appendLittleEndian(UInt32(16), to: &wav)
        appendLittleEndian(UInt16(1), to: &wav)
        appendLittleEndian(UInt16(1), to: &wav)
        appendLittleEndian(sampleRate, to: &wav)
        appendLittleEndian(sampleRate * 2, to: &wav)
        appendLittleEndian(UInt16(2), to: &wav)
        appendLittleEndian(UInt16(16), to: &wav)
        wav.append(contentsOf: "data".utf8)
        appendLittleEndian(dataByteCount, to: &wav)
        samples.withUnsafeBufferPointer { buffer in
            wav.append(UnsafeBufferPointer(
                start: UnsafeRawPointer(buffer.baseAddress)?.assumingMemoryBound(to: UInt8.self),
                count: Int(dataByteCount)
            ))
        }
        return wav
    }

    private static func appendLittleEndian<T: FixedWidthInteger>(_ value: T, to buffer: inout Data) {
        var little = value.littleEndian
        withUnsafeBytes(of: &little) { rawBytes in
            buffer.append(contentsOf: rawBytes)
        }
    }
}
