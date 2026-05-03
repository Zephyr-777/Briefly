import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedContent: PushContent?

    var body: some View {
        NavigationStack {
            ZStack {
                ReportBackground()

                if viewModel.isLoading {
                    ProgressView("加载今日播报...")
                        .frame(maxHeight: .infinity)
                } else if viewModel.todayContents.isEmpty {
                    EmptyReportView(isGenerating: viewModel.isGenerating) {
                        Task { await viewModel.generateTodayReport() }
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            DailyReportHeroView(
                                contents: viewModel.todayContents,
                                isGenerating: viewModel.isGenerating
                            ) {
                                Task { await viewModel.generateTodayReport() }
                            }

                            ForEach(viewModel.todayContents) { content in
                                ContentCardView(content: content) {
                                    selectedContent = content
                                    Task { await viewModel.markRead(content) }
                                } onFavorite: {
                                    Task { await viewModel.toggleFavorite(content) }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 28)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .navigationTitle("今日播报")
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await viewModel.fetchTodayContent() }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.generateTodayReport() }
                    } label: {
                        Image(systemName: "sparkles")
                    }
                    .disabled(viewModel.isGenerating)
                }
            }
            .alert("报告生成失败", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("知道了", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .sheet(item: $selectedContent) { content in
                ChatView(content: content)
            }
            .task { await viewModel.fetchTodayContent() }
        }
    }
}

struct ReportBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(.systemBackground),
                Color.blue.opacity(0.10),
                Color.green.opacity(0.08),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct DailyReportHeroView: View {
    let contents: [PushContent]
    let isGenerating: Bool
    let onGenerate: () -> Void

    private var todayTitle: String {
        Date().formatted(.dateTime.month(.wide).day().weekday(.wide))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(todayTitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("你的今日播报已就绪")
                        .font(.title2.bold())
                    Text("mimo-2.5-pro 已整理 \(contents.count) 个模块，适合快速扫读，也可以逐条追问。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(.blue.gradient, in: Circle())
            }

            HStack(spacing: 10) {
                ReportMetric(title: "模块", value: "\(contents.count)")
                ReportMetric(title: "未读", value: "\(contents.filter { !$0.isRead }.count)")
                ReportMetric(title: "收藏", value: "\(contents.filter { $0.isFavorite }.count)")
            }

            Button(action: onGenerate) {
                Label(isGenerating ? "生成中..." : "重新生成测试报告", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isGenerating)
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.35), lineWidth: 1)
        }
    }
}

struct ReportMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.headline)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct EmptyReportView: View {
    let isGenerating: Bool
    let onGenerate: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.blue)
                .frame(width: 82, height: 82)
                .background(.regularMaterial, in: Circle())

            VStack(spacing: 8) {
                Text("今日播报还没生成")
                    .font(.title3.bold())
                Text("到达预定时间后，后端会调用 mimo-2.5-pro 生成报告并发送通知。也可以现在生成一份测试报告。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: onGenerate) {
                Label(isGenerating ? "生成中..." : "生成测试报告", systemImage: "sparkles")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isGenerating)
        }
        .padding(24)
        .frame(maxWidth: 360)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding()
    }
}
