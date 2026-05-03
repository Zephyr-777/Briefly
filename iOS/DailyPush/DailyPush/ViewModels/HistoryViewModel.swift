import Foundation

@MainActor
class HistoryViewModel: ObservableObject {
    @Published var contents: [PushContent] = []
    @Published var favorites: [PushContent] = []
    @Published var isLoading = false
    @Published var showFavorites = false

    func fetchHistory() async {
        isLoading = true
        do {
            contents = try await APIService.shared.fetchHistory()
        } catch { /* ignore */ }
        isLoading = false
    }

    func fetchFavorites() async {
        do {
            favorites = try await APIService.shared.fetchFavorites()
        } catch { /* ignore */ }
    }

    func toggleFavorite(_ content: PushContent) async {
        do {
            try await APIService.shared.toggleFavorite(id: content.id)
        } catch { /* ignore */ }
    }
}
