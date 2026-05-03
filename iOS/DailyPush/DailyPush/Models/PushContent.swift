import Foundation

struct PushContent: Codable, Identifiable {
    let id: Int
    let userId: Int
    let date: String
    let contentType: String
    let title: String
    let contentText: String
    let isRead: Bool
    let isFavorite: Bool
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, title, date
        case userId = "user_id"
        case contentType = "content_type"
        case contentText = "content_text"
        case isRead = "is_read"
        case isFavorite = "is_favorite"
        case createdAt = "created_at"
    }

    var icon: String {
        switch contentType {
        case "news": return "newspaper"
        case "weather": return "cloud.sun"
        case "history": return "clock.arrow.circlepath"
        case "quote": return "text.quote"
        case "health": return "heart.text.square"
        case "zodiac": return "star"
        case "finance": return "chart.line.uptrend.xyaxis"
        case "research": return "atom"
        case "tech": return "newspaper"
        default: return "doc.text"
        }
    }

    var color: String {
        switch contentType {
        case "news": return "blue"
        case "weather": return "cyan"
        case "history": return "orange"
        case "quote": return "purple"
        case "health": return "green"
        case "zodiac": return "yellow"
        case "finance": return "red"
        case "research": return "indigo"
        case "tech": return "blue"
        default: return "gray"
        }
    }
}

struct ContentResponse: Codable {
    let date: String?
    let contents: [PushContent]
}
