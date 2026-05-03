import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("今日", systemImage: "sun.max")
                }

            HistoryListView()
                .tabItem {
                    Label("历史", systemImage: "clock")
                }

            ReminderListView()
                .tabItem {
                    Label("提醒", systemImage: "bell")
                }

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gear")
                }
        }
    }
}
