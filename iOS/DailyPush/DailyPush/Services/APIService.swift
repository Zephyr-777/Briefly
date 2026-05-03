import Foundation

class APIService {
    static let shared = APIService()
    private let baseURL = "http://localhost:3000/api"

    private var authToken: String? {
        UserDefaults.standard.string(forKey: "auth_token")
    }

    private var headers: [String: String] {
        var h = ["Content-Type": "application/json"]
        if let token = authToken {
            h["Authorization"] = "Bearer \(token)"
        }
        return h
    }

    // MARK: - Auth

    func login(email: String, password: String) async throws -> (String, UserProfile) {
        let body = ["email": email, "password": password]
        let result: AuthResponse = try await post("/auth/login", body: body)
        return (result.token, result.user)
    }

    func register(email: String, password: String) async throws -> (String, UserProfile) {
        let body = ["email": email, "password": password]
        let result: AuthResponse = try await post("/auth/register", body: body)
        return (result.token, result.user)
    }

    // MARK: - Content

    func fetchTodayContent() async throws -> [PushContent] {
        let result: ContentResponse = try await get("/content/today")
        return result.contents
    }

    func generateTodayReport(force: Bool = false) async throws -> [PushContent] {
        let result: ContentResponse = try await post("/content/generate", body: GenerateReportBody(force: force))
        return result.contents
    }

    func fetchContent(date: String) async throws -> [PushContent] {
        let result: ContentResponse = try await get("/content/date/\(date)")
        return result.contents
    }

    func fetchHistory(limit: Int = 30, offset: Int = 0) async throws -> [PushContent] {
        let result: ContentResponse = try await get("/content/history?limit=\(limit)&offset=\(offset)")
        return result.contents
    }

    func fetchFavorites() async throws -> [PushContent] {
        let result: ContentResponse = try await get("/content/favorites")
        return result.contents
    }

    func markRead(id: Int) async throws {
        let _: EmptyResponse = try await post("/content/\(id)/read", body: EmptyBody())
    }

    func toggleFavorite(id: Int) async throws {
        let _: EmptyResponse = try await post("/content/\(id)/favorite", body: EmptyBody())
    }

    // MARK: - Reminders

    func fetchReminders() async throws -> [Reminder] {
        let result: ReminderResponse = try await get("/reminders")
        return result.reminders
    }

    func createReminder(_ reminder: CreateReminderBody) async throws -> Reminder {
        let result: SingleReminderResponse = try await post("/reminders", body: reminder)
        return result.reminder
    }

    func deleteReminder(id: Int) async throws {
        let _: EmptyResponse = try await delete("/reminders/\(id)")
    }

    func toggleReminder(id: Int) async throws -> Reminder {
        let result: SingleReminderResponse = try await post("/reminders/\(id)/toggle", body: EmptyBody())
        return result.reminder
    }

    func importRecommendedReminders() async throws -> RecommendedReminderImportResponse {
        try await post("/reminders/recommended/import", body: EmptyBody())
    }

    // MARK: - Chat

    func chat(contentId: Int?, message: String) async throws -> String {
        let body = ChatBody(contentId: contentId, message: message)
        let result: ChatResponse = try await post("/chat", body: body)
        return result.reply
    }

    // MARK: - Device Token

    func updateDeviceToken(_ token: String) {
        struct TokenBody: Encodable { let deviceToken: String }
        Task {
            let _: EmptyResponse = try await post("/auth/device-token", body: TokenBody(deviceToken: token))
        }
    }

    // MARK: - Generic Request

    private func get<T: Decodable>(_ path: String) async throws -> T {
        let url = URL(string: baseURL + path)!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        let (data, response) = try await URLSession.shared.data(for: request)
        try checkResponse(response, data: data)
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func post<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        let url = URL(string: baseURL + path)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = headers
        request.httpBody = try JSONEncoder().encode(body)
        let (data, response) = try await URLSession.shared.data(for: request)
        try checkResponse(response, data: data)
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func delete<T: Decodable>(_ path: String) async throws -> T {
        let url = URL(string: baseURL + path)!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.allHTTPHeaderFields = headers
        let (data, response) = try await URLSession.shared.data(for: request)
        try checkResponse(response, data: data)
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func checkResponse(_ response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        if http.statusCode >= 400 {
            let errorBody = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError.serverError(errorBody?.error ?? "Unknown error (\(http.statusCode))")
        }
    }
}

// MARK: - Request/Response Types

struct AuthResponse: Codable {
    let token: String
    let user: UserProfile
}

struct ErrorResponse: Codable {
    let error: String
}

struct EmptyResponse: Codable {}
struct EmptyBody: Encodable {}

struct GenerateReportBody: Encodable {
    let force: Bool
}

struct SingleReminderResponse: Codable {
    let reminder: Reminder
}

struct ChatBody: Encodable {
    let contentId: Int?
    let message: String
}

struct ChatResponse: Codable {
    let reply: String
}

struct CreateReminderBody: Encodable {
    let title: String
    let body: String?
    let reminderType: String
    let hour: Int
    let minute: Int
    let repeatType: String
}

enum APIError: LocalizedError {
    case invalidResponse
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "Invalid response"
        case .serverError(let msg): return msg
        }
    }
}
