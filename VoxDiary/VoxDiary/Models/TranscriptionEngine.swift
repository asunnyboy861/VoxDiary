import Foundation

enum TranscriptionEngine: String, Codable {
    case appleSpeech
    case whisperKit
    case speechAnalyzer

    var displayName: String {
        switch self {
        case .appleSpeech: return "Apple Speech"
        case .whisperKit: return "WhisperKit"
        case .speechAnalyzer: return "Speech Analyzer"
        }
    }
}
