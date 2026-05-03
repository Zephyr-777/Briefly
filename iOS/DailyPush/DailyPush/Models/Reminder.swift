import Foundation

struct Reminder: Codable, Identifiable {
    let id: Int
    let userId: Int
    var title: String
    var body: String
    var reminderType: ReminderType
    var hour: Int
    var minute: Int
    var repeatType: RepeatType
    var isActive: Bool

    enum CodingKeys: String, CodingKey {
        case id, title, body, hour, minute
        case userId = "user_id"
        case reminderType = "reminder_type"
        case repeatType = "repeat_type"
        case isActive = "is_active"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        userId = try container.decode(Int.self, forKey: .userId)
        title = try container.decode(String.self, forKey: .title)
        body = try container.decodeIfPresent(String.self, forKey: .body) ?? ""
        reminderType = try container.decode(ReminderType.self, forKey: .reminderType)
        hour = try container.decode(Int.self, forKey: .hour)
        minute = try container.decode(Int.self, forKey: .minute)
        repeatType = try container.decode(RepeatType.self, forKey: .repeatType)

        if let boolValue = try? container.decode(Bool.self, forKey: .isActive) {
            isActive = boolValue
        } else {
            isActive = (try container.decode(Int.self, forKey: .isActive)) != 0
        }
    }

    var timeString: String {
        String(format: "%02d:%02d", hour, minute)
    }
}

enum ReminderType: String, Codable, CaseIterable {
    case sleep = "sleep"
    case water = "water"
    case medicine = "medicine"
    case exercise = "exercise"
    case reading = "reading"
    case dailyBrief = "daily_brief"
    case research = "research"
    case techNews = "tech_news"
    case focus = "focus"
    case reflection = "reflection"
    case custom = "custom"

    var icon: String {
        switch self {
        case .sleep: return "moon.zzz"
        case .water: return "drop"
        case .medicine: return "pill"
        case .exercise: return "figure.run"
        case .reading: return "book"
        case .dailyBrief: return "sparkles"
        case .research: return "atom"
        case .techNews: return "newspaper"
        case .focus: return "scope"
        case .reflection: return "checklist"
        case .custom: return "bell"
        }
    }

    var displayName: String {
        switch self {
        case .sleep: return "睡眠"
        case .water: return "喝水"
        case .medicine: return "吃药"
        case .exercise: return "运动"
        case .reading: return "阅读"
        case .dailyBrief: return "每日播报"
        case .research: return "研究简报"
        case .techNews: return "科技新闻"
        case .focus: return "专注复盘"
        case .reflection: return "晚间收束"
        case .custom: return "自定义"
        }
    }
}

enum RepeatType: String, Codable {
    case daily = "daily"
    case weekly = "weekly"
    case custom = "custom"

    var displayName: String {
        switch self {
        case .daily: return "每天"
        case .weekly: return "每周"
        case .custom: return "自定义"
        }
    }
}

struct ReminderResponse: Codable {
    let reminders: [Reminder]
}

struct RecommendedReminderImportResponse: Codable {
    let created: [Reminder]
    let skipped: [Reminder]
    let reminders: [Reminder]
}
