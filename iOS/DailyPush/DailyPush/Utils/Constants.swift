import Foundation

enum AppConstants {
    static let appName = "每日简报"
    static let baseURL = "http://localhost:3000/api"

    enum StorageKey {
        static let authToken = "auth_token"
        static let deviceToken = "device_token"
    }
}
