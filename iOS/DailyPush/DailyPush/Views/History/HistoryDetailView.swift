import SwiftUI

struct HistoryDetailView: View {
    let content: PushContent

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: content.icon)
                        .font(.title)
                        .foregroundStyle(.blue)
                    Text(content.title)
                        .font(.title2.bold())
                }

                Text(content.date)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Divider()

                Text(content.contentText)
                    .font(.body)
                    .lineSpacing(6)
            }
            .padding()
        }
        .navigationTitle(content.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
