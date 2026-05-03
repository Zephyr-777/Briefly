import SwiftUI

struct HistoryListView: View {
    @StateObject private var viewModel = HistoryViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("加载中...")
                } else if viewModel.showFavorites {
                    favoritesList
                } else {
                    historyList
                }
            }
            .navigationTitle("推送历史")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(viewModel.showFavorites ? "全部" : "收藏") {
                        viewModel.showFavorites.toggle()
                    }
                }
            }
            .task {
                await viewModel.fetchHistory()
                await viewModel.fetchFavorites()
            }
        }
    }

    private var historyList: some View {
        List {
            ForEach(viewModel.contents) { content in
                NavigationLink {
                    HistoryDetailView(content: content)
                } label: {
                    ContentRow(content: content)
                }
            }
        }
        .listStyle(.plain)
    }

    private var favoritesList: some View {
        Group {
            if viewModel.favorites.isEmpty {
                ContentUnavailableView("暂无收藏", systemImage: "heart.slash")
            } else {
                List {
                    ForEach(viewModel.favorites) { content in
                        NavigationLink {
                            HistoryDetailView(content: content)
                        } label: {
                            ContentRow(content: content)
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}

struct ContentRow: View {
    let content: PushContent

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: content.icon)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 4) {
                Text(content.title)
                    .font(.subheadline.bold())
                Text(content.contentText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            if content.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(.vertical, 4)
    }
}
