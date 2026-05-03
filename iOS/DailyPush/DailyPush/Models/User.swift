import Foundation

struct UserProfile: Codable {
    let id: Int
    let email: String
    var city: String?
    var zodiac: String?
    var pushHour: Int?
    var pushMinute: Int?
    var contentPreferences: [String: AnyCodable]?
}

struct UserPreferences: Codable {
    var city: String?
    var zodiac: String?
    var pushHour: Int?
    var pushMinute: Int?
    var contentPreferences: [String: Bool]?
}

struct AnyCodable: Codable {
    let value: Any

    init(_ value: Any) { self.value = value }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let bool = try? container.decode(Bool.self) { value = bool }
        else if let int = try? container.decode(Int.self) { value = int }
        else if let string = try? container.decode(String.self) { value = string }
        else { value = "" }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if let bool = value as? Bool { try container.encode(bool) }
        else if let int = value as? Int { try container.encode(int) }
        else if let string = value as? String { try container.encode(string) }
    }
}
