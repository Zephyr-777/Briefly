import SwiftUI

struct ContentPreferencesView: View {
    @State private var enabledTypes: [String: Bool] = [
        "news": true,
        "weather": true,
        "history": true,
        "quote": true,
        "health": true,
        "zodiac": true,
        "finance": false,
        "research": true,
        "tech": true,
    ]

    private let typeInfo: [(String, String, String)] = [
        ("news", "每日新闻", "newspaper"),
        ("weather", "天气提醒", "cloud.sun"),
        ("history", "历史今天", "clock.arrow.circlepath"),
        ("quote", "每日一句", "text.quote"),
        ("health", "健康贴士", "heart.text.square"),
        ("zodiac", "星座运势", "star"),
        ("finance", "财经速递", "chart.line.uptrend.xyaxis"),
        ("research", "AI研究简报", "atom"),
        ("tech", "科技新闻", "newspaper"),
    ]

    var body: some View {
        List {
            ForEach(typeInfo, id: \.0) { key, title, icon in
                Toggle(isOn: Binding(
                    get: { enabledTypes[key] ?? false },
                    set: { enabledTypes[key] = $0 }
                )) {
                    Label(title, systemImage: icon)
                }
            }
        }
        .navigationTitle("内容模块")
        .navigationBarTitleDisplayMode(.inline)
    }
}
