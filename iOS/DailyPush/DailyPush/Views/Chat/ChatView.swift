import SwiftUI

struct ChatView: View {
    let content: PushContent
    @Environment(\.dismiss) private var dismiss
    @State private var messages: [ChatMessage] = []
    @State private var inputText = ""
    @State private var isLoading = false

    struct ChatMessage: Identifiable {
        let id = UUID()
        let role: String // "user" or "assistant"
        let text: String
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Original content header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: content.icon)
                            .foregroundStyle(.blue)
                        Text(content.title)
                            .font(.headline)
                    }
                    Text(content.contentText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
                .padding()
                .background(.ultraThinMaterial)

                Divider()

                // Messages
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages) { msg in
                            HStack {
                                if msg.role == "user" { Spacer(minLength: 60) }

                                Text(msg.text)
                                    .font(.subheadline)
                                    .padding(12)
                                    .background(msg.role == "user" ? .blue : Color(.systemGray5))
                                    .foregroundStyle(msg.role == "user" ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))

                                if msg.role == "assistant" { Spacer(minLength: 60) }
                            }
                        }

                        if isLoading {
                            HStack {
                                ProgressView()
                                    .padding(12)
                                    .background(Color(.systemGray5))
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                Spacer(minLength: 60)
                            }
                        }
                    }
                    .padding()
                }

                Divider()

                // Input
                HStack(spacing: 12) {
                    TextField("继续问...", text: $inputText)
                        .textFieldStyle(.roundedBorder)

                    Button(action: sendMessage) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                            .foregroundStyle(inputText.isEmpty ? .gray : .blue)
                    }
                    .disabled(inputText.isEmpty || isLoading)
                }
                .padding()
            }
            .navigationTitle("AI 对话")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        messages.append(ChatMessage(role: "user", text: text))
        inputText = ""
        isLoading = true

        Task {
            do {
                let reply = try await APIService.shared.chat(contentId: content.id, message: text)
                messages.append(ChatMessage(role: "assistant", text: reply))
            } catch {
                messages.append(ChatMessage(role: "assistant", text: "抱歉，暂时无法回答。"))
            }
            isLoading = false
        }
    }
}
