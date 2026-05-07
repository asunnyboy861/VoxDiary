import Foundation

enum MoodType: String, Codable, CaseIterable {
    case joyful, calm, neutral, anxious, sad, angry

    var emoji: String {
        switch self {
        case .joyful: return "😊"
        case .calm: return "😌"
        case .neutral: return "😐"
        case .anxious: return "😰"
        case .sad: return "😢"
        case .angry: return "😤"
        }
    }

    var colorHex: String {
        switch self {
        case .joyful: return "#FFD700"
        case .calm: return "#87CEEB"
        case .neutral: return "#B8B8B8"
        case .anxious: return "#FFA500"
        case .sad: return "#6495ED"
        case .angry: return "#FF6347"
        }
    }

    var displayName: String {
        switch self {
        case .joyful: return "Joyful"
        case .calm: return "Calm"
        case .neutral: return "Neutral"
        case .anxious: return "Anxious"
        case .sad: return "Sad"
        case .angry: return "Angry"
        }
    }

    var score: Double {
        switch self {
        case .joyful: return 1.0
        case .calm: return 0.7
        case .neutral: return 0.5
        case .anxious: return 0.3
        case .sad: return 0.2
        case .angry: return 0.1
        }
    }
}
