import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var city = "北京"
    @State private var zodiac = "白羊座"
    @State private var pushHour = 7
    @State private var pushMinute = 0
    @State private var isLoading = false

    private let zodiacs = ["白羊座", "金牛座", "双子座", "巨蟹座", "狮子座", "处女座",
                           "天秤座", "天蝎座", "射手座", "摩羯座", "水瓶座", "双鱼座"]

    var body: some View {
        NavigationStack {
            Form {
                Section("个人信息") {
                    HStack {
                        Text("城市")
                        Spacer()
                        TextField("城市", text: $city)
                            .multilineTextAlignment(.trailing)
                    }

                    Picker("星座", selection: $zodiac) {
                        ForEach(zodiacs, id: \.self) { Text($0) }
                    }
                }

                Section("推送设置") {
                    DatePicker("每日推送时间", selection: Binding(
                        get: {
                            var components = DateComponents()
                            components.hour = pushHour
                            components.minute = pushMinute
                            return Calendar.current.date(from: components) ?? Date()
                        },
                        set: { date in
                            let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                            pushHour = components.hour ?? 7
                            pushMinute = components.minute ?? 0
                        }
                    ), displayedComponents: .hourAndMinute)
                }

                Section("内容偏好") {
                    NavigationLink("内容模块设置") {
                        ContentPreferencesView()
                    }
                }

                Section {
                    Button("保存设置") {
                        Task { await savePreferences() }
                    }
                    .frame(maxWidth: .infinity)
                }

                Section {
                    Button("退出登录", role: .destructive) {
                        appState.authToken = nil
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("设置")
            .task { await loadPreferences() }
        }
    }

    private func loadPreferences() async {
        isLoading = true
        // Load from local or API
        isLoading = false
    }

    private func savePreferences() async {
        isLoading = true
        let prefs = UserPreferences(
            city: city, zodiac: zodiac,
            pushHour: pushHour, pushMinute: pushMinute
        )
        // Save to API
        isLoading = false
    }
}
