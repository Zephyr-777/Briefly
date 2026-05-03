import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var email = ""
    @State private var password = ""
    @State private var isRegistering = false
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "bell.badge.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue)

                Text("每日简报")
                    .font(.largeTitle.bold())

                Text("每天为你推送个性化内容")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                VStack(spacing: 16) {
                    TextField("邮箱", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)

                    SecureField("密码", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(isRegistering ? .newPassword : .password)
                }
                .padding(.horizontal, 32)

                if let error = errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                Button(action: { Task { await handleSubmit() } }) {
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text(isRegistering ? "注册" : "登录")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 32)
                .disabled(email.isEmpty || password.isEmpty || isLoading)

                Button(isRegistering ? "已有账号？去登录" : "没有账号？去注册") {
                    isRegistering.toggle()
                    errorMessage = nil
                }
                .font(.subheadline)

                Spacer()
            }
            .navigationBarHidden(true)
        }
    }

    private func handleSubmit() async {
        isLoading = true
        errorMessage = nil
        do {
            let (token, _) = isRegistering
                ? try await APIService.shared.register(email: email, password: password)
                : try await APIService.shared.login(email: email, password: password)
            appState.authToken = token
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
