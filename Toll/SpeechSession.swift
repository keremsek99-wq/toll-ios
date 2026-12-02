import AVFoundation
import CoreMedia
import Foundation
import Speech
import TollKit

enum SpeechPhase: Equatable {
    case idle
    case preparing
    case listening
    case unavailable
    case denied
    case failed(String)
}

@MainActor
final class SpeechSession: ObservableObject {
    @Published var finalized = ""
    @Published var volatileTail = ""
    @Published var speechSeconds: TimeInterval = 0
    @Published var phase: SpeechPhase = .idle

    var transcript: String {
        let combined = (finalized + " " + volatileTail).trimmingCharacters(in: .whitespacesAndNewlines)
        return combined
    }

    private var analyzer: SpeechAnalyzer?
    private var transcriber: SpeechTranscriber?
    private var inputContinuation: AsyncStream<AnalyzerInput>.Continuation?
    private var tasks: [Task<Void, Never>] = []
    private var engine: AVAudioEngine?
    private var detectorSeconds: TimeInterval = 0
    private var energySeconds: TimeInterval = 0
    private var detectorSawFinal = false
    private let meter = SpeechMeter()
    private var generation = 0

    func start() async {
        generation += 1
        let token = generation
        phase = .preparing
        finalized = ""
        volatileTail = ""
        speechSeconds = 0
        detectorSeconds = 0
        energySeconds = 0
        detectorSawFinal = false

        let allowed = await Self.requestMicrophone()
        guard token == generation else { return }
        guard allowed else {
            phase = .denied
            return
        }

        let locale = await Self.preferredLocale()
        guard let locale else {
            phase = .unavailable
            return
        }

        let transcriber = SpeechTranscriber(
            locale: locale,
            transcriptionOptions: [],
            reportingOptions: [.volatileResults],
            attributeOptions: [.audioTimeRange]
        )
        let detector = SpeechDetector()
        self.transcriber = transcriber

        do {
            try await Self.ensureModel(transcriber, locale: locale)
        } catch {
            phase = .failed(Copy.modelMissing)
            DiagnosticLog.append("speech model unavailable", subsystem: "speech")
            return
        }
        guard token == generation else { return }

        let analyzer = SpeechAnalyzer(modules: [detector, transcriber])
        self.analyzer = analyzer
        guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [transcriber]) else {
            phase = .failed(Copy.speechUnavailable)
            return
        }

        let (stream, continuation) = AsyncStream<AnalyzerInput>.makeStream()
        inputContinuation = continuation
        do {
            try await analyzer.start(inputSequence: stream)
        } catch {
            phase = .failed(Copy.speechUnavailable)
            DiagnosticLog.append("speech analyzer failed to start", subsystem: "speech")
            return
        }

        tasks.append(Task { [weak self] in
            do {
                for try await result in transcriber.results {
                    let piece = String(result.text.characters)
                    await MainActor.run {
                        guard let self, token == self.generation else { return }
                        if result.isFinal {
                            self.finalized += piece
                            self.volatileTail = ""
                        } else {
                            self.volatileTail = piece
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    DiagnosticLog.append("speech transcript ended", subsystem: "speech")
                }
            }
        })

        tasks.append(Task { [weak self] in
            do {
                for try await result in detector.results {
                    let seconds = CMTimeGetSeconds(result.range.duration)
                    guard result.speechDetected, seconds.isFinite, seconds > 0 else { continue }
                    await MainActor.run {
                        guard let self, token == self.generation else { return }
                        if result.isFinal {
                            self.detectorSeconds += seconds
                            self.detectorSawFinal = true
                            self.publishSpeech()
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    DiagnosticLog.append("speech detector ended", subsystem: "speech")
                }
            }
        })

        meter.onEnergy = { [weak self] value in
            Task { @MainActor in
                guard let self, token == self.generation else { return }
                self.energySeconds = value
                self.publishSpeech()
            }
        }

        do {
            try startEngine(format: format)
        } catch {
            phase = .failed(Copy.speechUnavailable)
            DiagnosticLog.append("microphone failed", subsystem: "speech")
            return
        }
        phase = .listening
        DiagnosticLog.append("speech listening", subsystem: "speech")
    }

    func stop() async -> (transcript: String, speechSeconds: TimeInterval) {
        generation += 1
        engine?.inputNode.removeTap(onBus: 0)
        engine?.stop()
        engine = nil
        inputContinuation?.finish()
        inputContinuation = nil
        if let analyzer {
            try? await analyzer.finalizeAndFinishThroughEndOfInput()
        }
        tasks.forEach { $0.cancel() }
        tasks.removeAll()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        let outcome = (transcript: transcript, speechSeconds: speechSeconds)
        phase = .idle
        analyzer = nil
        transcriber = nil
        return outcome
    }

    private func publishSpeech() {
        speechSeconds = detectorSawFinal ? detectorSeconds : energySeconds
    }

    private func startEngine(format: AVAudioFormat) throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .spokenAudio)
        try session.setActive(true, options: .notifyOthersOnDeactivation)
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let hardware = input.outputFormat(forBus: 0)
        guard let converter = AVAudioConverter(from: hardware, to: format) else {
            throw SpeechSessionError.convert
        }
        let meter = self.meter
        let continuation = inputContinuation
        input.installTap(onBus: 0, bufferSize: 4096, format: hardware) { buffer, _ in
            guard let converted = Self.convert(buffer, with: converter, to: format) else { return }
            meter.add(converted)
            continuation?.yield(AnalyzerInput(buffer: converted))
        }
        engine.prepare()
        try engine.start()
        self.engine = engine
    }

    nonisolated private static func convert(_ buffer: AVAudioPCMBuffer, with converter: AVAudioConverter, to format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let ratio = format.sampleRate / buffer.format.sampleRate
        let capacity = AVAudioFrameCount((Double(buffer.frameLength) * ratio).rounded(.up)) + 32
        guard let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: capacity) else { return nil }
        var consumed = false
        var error: NSError?
        converter.convert(to: output, error: &error) { _, status in
            if consumed {
                status.pointee = .noDataNow
                return nil
            }
            consumed = true
            status.pointee = .haveData
            return buffer
        }
        if error != nil { return nil }
        return output
    }

    private static func requestMicrophone() async -> Bool {
        if AVAudioApplication.shared.recordPermission == .denied { return false }
        if AVAudioApplication.shared.recordPermission == .granted { return true }
        return await AVAudioApplication.requestRecordPermission()
    }

    private static func preferredLocale() async -> Locale? {
        let supported = await SpeechTranscriber.supportedLocales
        let preferred = Locale(identifier: "en_US")
        if supported.contains(where: { $0.identifier(.bcp47) == preferred.identifier(.bcp47) }) {
            return preferred
        }
        let current = Locale.current
        if supported.contains(where: { $0.identifier(.bcp47) == current.identifier(.bcp47) }) {
            return current
        }
        return supported.first
    }

    private static func ensureModel(_ transcriber: SpeechTranscriber, locale: Locale) async throws {
        let installed = await SpeechTranscriber.installedLocales
        if installed.contains(where: { $0.identifier(.bcp47) == locale.identifier(.bcp47) }) {
            return
        }
        if let request = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
            try await request.downloadAndInstall()
        }
    }
}

private enum SpeechSessionError: Error {
    case convert
}

private final class SpeechMeter: @unchecked Sendable {
    private let lock = NSLock()
    private var energy: TimeInterval = 0
    var onEnergy: ((TimeInterval) -> Void)?

    func add(_ buffer: AVAudioPCMBuffer) {
        guard let channel = buffer.floatChannelData?.pointee else { return }
        let frames = Int(buffer.frameLength)
        guard frames > 0 else { return }
        var sum: Float = 0
        for index in 0..<frames {
            let sample = channel[index]
            sum += sample * sample
        }
        let rms = sqrt(sum / Float(frames))
        guard rms > 0.02 else { return }
        let seconds = Double(frames) / buffer.format.sampleRate
        lock.lock()
        energy += seconds
        let value = energy
        lock.unlock()
        onEnergy?(value)
    }
}
