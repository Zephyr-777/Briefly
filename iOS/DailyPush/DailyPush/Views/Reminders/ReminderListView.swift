import SwiftUI

struct ReminderListView: View {
    @StateObject private var viewModel = ReminderViewModel()
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("加载中...")
                } else {
                    List {
                        Section {
                            RecommendedReminderBanner {
                                Task { await viewModel.importRecommendedReminders() }
                            }
                        }

                        if viewModel.reminders.isEmpty {
                            ContentUnavailableView {
                                Label("暂无提醒", systemImage: "bell.slash")
                            } description: {
                                Text("点击右上角添加，或一键加入推荐方案")
                            }
                            .listRowSeparator(.hidden)
                        } else {
                            ForEach(viewModel.reminders) { reminder in
                                ReminderRow(reminder: reminder) {
                                    Task { await viewModel.toggleReminder(reminder) }
                                }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        Task { await viewModel.deleteReminder(reminder) }
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("我的提醒")
            .alert("提醒同步失败", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("知道了", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingAdd = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddReminderView { title, body, type, hour, minute, repeatType in
                    Task {
                        await viewModel.addReminder(
                            title: title, body: body, type: type,
                            hour: hour, minute: minute, repeatType: repeatType
                        )
                    }
                }
            }
            .task { await viewModel.fetchReminders() }
        }
    }
}

struct RecommendedReminderBanner: View {
    let onImport: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .foregroundStyle(.blue)
                Text("推荐提醒方案")
                    .font(.headline)
                Spacer()
                Button("一键加入", action: onImport)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }

            Text("包含早睡放下手机、早起晨读、mimo 每日播报、AI 研究简报、科技新闻、午间复盘和晚间收束。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }
}

struct ReminderRow: View {
    let reminder: Reminder
    let onToggle: () -> Void

    var body: some View {
        HStack {
            Image(systemName: reminder.reminderType.icon)
                .font(.title2)
                .foregroundStyle(reminder.isActive ? .blue : .gray)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(.headline)
                    .strikethrough(!reminder.isActive)
                if !reminder.body.isEmpty {
                    Text(reminder.body)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack {
                    Text(reminder.timeString)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(reminder.repeatType.displayName)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.blue.opacity(0.1))
                        .clipShape(Capsule())
                }
            }

            Spacer()

            Toggle("", isOn: Binding(
                get: { reminder.isActive },
                set: { _ in onToggle() }
            ))
            .labelsHidden()
        }
        .padding(.vertical, 4)
        .opacity(reminder.isActive ? 1 : 0.6)
    }
}
