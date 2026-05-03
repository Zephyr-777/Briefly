import SwiftUI

struct ContentCardView: View {
    let content: PushContent
    let onTap: () -> Void
    let onFavorite: () -> Void

    @State private var isExpanded = false

    private var accentColor: Color {
        switch content.contentType {
        case "news": return .blue
        case "weather": return .cyan
        case "history": return .orange
        case "quote": return .purple
        case "health": return .green
        case "zodiac": return .yellow
        case "finance": return .red
        case "research": return .indigo
        case "tech": return .blue
        default: return .gray
        }
    }

    private var typeLabel: String {
        switch content.contentType {
        case "news": return "新闻"
        case "weather": return "天气"
        case "history": return "历史今天"
        case "quote": return "每日一句"
        case "health": return "健康"
        case "zodiac": return "星座"
        case "finance": return "财经"
        case "research": return "AI研究"
        case "tech": return "科技"
        default: return "播报"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: content.icon)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(accentColor.gradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    Text(typeLabel)
                        .font(.caption2.bold())
                        .foregroundStyle(accentColor)
                        .textCase(.uppercase)

                    Text(content.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Button(action: onFavorite) {
                    Image(systemName: content.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(content.isFavorite ? .red : .gray)
                }
                .buttonStyle(.plain)
            }

            Text(content.contentText)
                .font(.body)
                .foregroundStyle(.primary.opacity(0.82))
                .lineSpacing(4)
                .lineLimit(isExpanded ? nil : 4)

            HStack {
                Button(action: onTap) {
                    Label("追问", systemImage: "bubble.left.and.bubble.right")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .tint(accentColor)
                .controlSize(.small)

                Spacer()

                if content.contentText.count > 90 {
                    Button(action: { isExpanded.toggle() }) {
                        Label(isExpanded ? "收起" : "展开", systemImage: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.regularMaterial)
                .shadow(color: accentColor.opacity(0.12), radius: 18, y: 8)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.34), lineWidth: 1)
        }
    }
}
