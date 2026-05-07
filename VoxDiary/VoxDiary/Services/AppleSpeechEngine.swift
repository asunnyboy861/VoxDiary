import Foundation
import Speech

enum TranscriptionError: LocalizedError {
    case engineUnavailable
    case recognitionFailed(String)
    case notAuthorized

    var errorDescription: String? {
        switch self {
        case .engineUnavailable: return "Transcription engine is not available"
        case .recognitionFailed(let msg): return "Recognition failed: \(msg)"
        case .notAuthorized: return "Speech recognition not authorized"
        }
    }
}

struct TranscriptionResult {
    let text: String
    let confidence: Double
    let language: String
    let engine: TranscriptionEngine
}

protocol TranscriptionEngineProtocol {
    var isAvailable: Bool { get async }
    func transcribe(url: URL) async throws -> TranscriptionResult
    func transcribeStream(buffer: AVAudioPCMBuffer) async -> String?
}

final class AppleSpeechEngine: TranscriptionEngineProtocol {
    private var recognitionTask: SFSpeechRecognitionTask?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?

    var isAvailable: Bool {
        get async {
            await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { status in
                    continuation.resume(returning: status == .authorized)
                }
            }
        }
    }

    func transcribe(url: URL) async throws -> TranscriptionResult {
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: Locale.current.language.languageCode?.identifier ?? "en_US")) else {
            throw TranscriptionError.engineUnavailable
        }

        guard await isAvailable else {
            throw TranscriptionError.notAuthorized
        }

        let request = SFSpeechURLRecognitionRequest(url: url)
        request.requiresOnDeviceRecognition = true
        request.addsPunctuation = true
        request.taskHint = .dictation

        return try await withCheckedThrowingContinuation { continuation in
            var fullText = ""
            var bestConfidence: Double = 0

            recognizer.recognitionTask(with: request) { result, error in
                guard let result else {
                    if let error { continuation.resume(throwing: error) }
                    return
                }
                if result.isFinal {
                    fullText = result.bestTranscription.formattedString
                    let segs = result.bestTranscription.segments
                    bestConfidence = Double(segs.map(\.confidence).reduce(Float(0), +)) / Double(max(segs.count, 1))
                    continuation.resume(returning: TranscriptionResult(
                        text: fullText,
                        confidence: bestConfidence,
                        language: Locale.current.language.languageCode?.identifier ?? "en",
                        engine: .appleSpeech
                    ))
                }
            }
        }
    }

    func transcribeStream(buffer: AVAudioPCMBuffer) async -> String? {
        return nil
    }

    func startStreamRecognition(audioEngine: AVAudioEngine) -> AsyncStream<String> {
        AsyncStream { continuation in
            guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: Locale.current.language.languageCode?.identifier ?? "en_US")) else {
                continuation.finish()
                return
            }

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.requiresOnDeviceRecognition = true
            request.addsPunctuation = true
            request.taskHint = .dictation
            self.recognitionRequest = request

            let inputNode = audioEngine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                request.append(buffer)
            }

            recognizer.recognitionTask(with: request) { result, error in
                guard let result else {
                    if let _ = error { continuation.finish() }
                    return
                }
                continuation.yield(result.bestTranscription.formattedString)
                if result.isFinal {
                    continuation.finish()
                }
            }
        }
    }

    func stopStreamRecognition() {
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask = nil
    }
}
