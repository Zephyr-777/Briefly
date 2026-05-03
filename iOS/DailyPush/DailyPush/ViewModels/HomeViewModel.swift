import Foundation

@MainActor
class HomeViewModel: ObservableObject {
    @Published var todayContents: [PushContent] = []
    @Published var isLoading = false
    @Published var isGenerating = false
    @Published var errorMessage: String?

    func fetchTodayContent() async {
        isLoading = true
        errorMessage = nil
        do {
            todayContents = try await APIService.shared.fetchTodayContent()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func generateTodayReport(force: Bool = true) async {
        isGenerating = true
        errorMessage = nil
        do {
            todayContents = try await APIService.shared.generateTodayReport(force: force)
        } catch {
            errorMessage = error.localizedDescription
        }
        isGenerating = false
    }

    func toggleFavorite(_ content: PushContent) async {
        do {
            try await APIService.shared.toggleFavorite(id: content.id)
            if let index = todayContents.firstIndex(where: { $0.id == content.id }) {
                todayContents[index] = PushContent(
                    id: content.id, userId: content.userId, date: content.date,
                    contentType: content.contentType, title: content.title,
                    contentText: content.contentText, isRead: content.isRead,
                    isFavorite: !content.isFavorite, createdAt: content.createdAt
                )
            }
        } catch { /* ignore */ }
    }

    func markRead(_ content: PushContent) async {
        do {
            try await APIService.shared.markRead(id: content.id)
        } catch { /* ignore */ }
    }
}
