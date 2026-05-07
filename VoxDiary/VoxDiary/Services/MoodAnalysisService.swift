import Foundation
import NaturalLanguage

struct MoodAnalysis {
    let mood: MoodType
    let confidence: Double
    let keywords: [String]
}

final class MoodAnalysisService {
    private let tagger = NLTagger(tagSchemes: [.sentimentScore])

    func analyze(text: String) -> MoodAnalysis {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return MoodAnalysis(mood: .neutral, confidence: 0, keywords: [])
        }

        tagger.string = text
        let (tag, _) = tagger.tag(at: text.startIndex, unit: .paragraph, scheme: .sentimentScore)
        let score = Double(tag?.rawValue ?? "0") ?? 0

        let mood: MoodType
        switch score {
        case 0.5...1.0: mood = .joyful
        case 0.2..<0.5: mood = .calm
        case -0.2...0.2: mood = .neutral
        case -0.5..<(-0.2): mood = .anxious
        case -1.0..<(-0.5): mood = .sad
        default: mood = .neutral
        }

        let keywords = extractKeywords(from: text)
        return MoodAnalysis(mood: mood, confidence: abs(score), keywords: keywords)
    }

    private func extractKeywords(from text: String) -> [String] {
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.string = text
        var keywords: [String] = []
        tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
            let word = String(text[range]).lowercased()
            if isEmotionWord(word) { keywords.append(word) }
            return true
        }
        return Array(Set(keywords)).prefix(5).map { $0 }
    }

    private func isEmotionWord(_ word: String) -> Bool {
        let emotionWords: Set<String> = [
            "happy", "sad", "angry", "anxious", "calm", "excited",
            "worried", "grateful", "frustrated", "peaceful", "stressed",
            "joyful", "lonely", "hopeful", "tired", "overwhelmed",
            "love", "hate", "fear", "hope", "pain", "joy",
            "great", "terrible", "awful", "wonderful", "amazing",
            "horrible", "fantastic", "dreadful", "beautiful", "ugly"
        ]
        return emotionWords.contains(word)
    }
}
