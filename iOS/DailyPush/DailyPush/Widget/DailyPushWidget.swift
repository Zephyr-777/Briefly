import WidgetKit
import SwiftUI

struct DailyPushProvider: TimelineProvider {
    func placeholder(in context: Context) -> DailyPushEntry {
        DailyPushEntry(date: Date(), contents: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (DailyPushEntry) -> Void) {
        let entry = DailyPushEntry(date: Date(), contents: [
            WidgetContent(title: "今日新闻", content: "点击查看今日简报", icon: "newspaper"),
            WidgetContent(title: "天气", content: "晴 25°C", icon: "cloud.sun"),
        ])
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DailyPushEntry>) -> Void) {
        Task {
            let contents = await fetchWidgetContents()
            let entry = DailyPushEntry(date: Date(), contents: contents)
            let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            completion(timeline)
        }
    }

    private func fetchWidgetContents() async -> [WidgetContent] {
        guard let token = UserDefaults(suiteName: "group.com.dailypush")?.string(forKey: "auth_token"),
              let url = URL(string: "http://localhost:3000/api/content/today") else {
            return []
        }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let response = try JSONDecoder().decode(WidgetContentResponse.self, from: data)
            return response.contents.prefix(3).map {
                WidgetContent(title: $0.title, content: String($0.contentText.prefix(50)), icon: $0.icon)
            }
        } catch {
            return []
        }
    }
}

struct DailyPushEntry: TimelineEntry {
    let date: Date
    let contents: [WidgetContent]
}

struct WidgetContent: Identifiable {
    let id = UUID()
    let title: String
    let content: String
    let icon: String
}

private struct WidgetContentResponse: Decodable {
    let contents: [WidgetPushContent]
}

private struct WidgetPushContent: Decodable {
    let title: String
    let contentType: String
    let contentText: String

    enum CodingKeys: String, CodingKey {
        case title
        case contentType = "content_type"
        case contentText = "content_text"
    }

    var icon: String {
        switch contentType {
        case "news": return "newspaper"
        case "weather": return "cloud.sun"
        case "history": return "clock.arrow.circlepath"
        case "quote": return "text.quote"
        case "health": return "heart.text.square"
        case "zodiac": return "star"
        case "finance": return "chart.line.uptrend.xyaxis"
        case "research": return "atom"
        case "tech": return "newspaper"
        default: return "doc.text"
        }
    }
}

struct DailyPushWidgetEntryView: View {
    var entry: DailyPushProvider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "bell.badge.fill")
                    .foregroundStyle(.blue)
                Text("每日简报")
                    .font(.caption.bold())
                Spacer()
                Text(entry.date, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            if entry.contents.isEmpty {
                Spacer()
                Text("暂无内容")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            } else {
                ForEach(entry.contents.prefix(3)) { item in
                    HStack(spacing: 8) {
                        Image(systemName: item.icon)
                            .font(.caption)
                            .foregroundStyle(.blue)
                            .frame(width: 16)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.caption2.bold())
                            Text(item.content)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
            }
        }
        .padding()
    }
}

struct DailyPushWidget: Widget {
    let kind = "DailyPushWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DailyPushProvider()) { entry in
            DailyPushWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("每日简报")
        .description("查看今日推送内容摘要")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    DailyPushWidget()
} timeline: {
    DailyPushEntry(date: .now, contents: [
        WidgetContent(title: "今日新闻", content: "三大热点新闻速览", icon: "newspaper"),
        WidgetContent(title: "天气", content: "北京 晴 25°C", icon: "cloud.sun"),
        WidgetContent(title: "每日一句", content: "每一天都是新的开始", icon: "text.quote"),
    ])
}
