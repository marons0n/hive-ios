import SwiftUI

struct LoginView: View {
    @Environment(AuthManager.self) private var authManager

    var onForgotPassword: (() -> Void)? = nil

    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @FocusState private var focusedField: Field?

    enum Field { case email, password }

    private var canSubmit: Bool {
        !email.trimmed.isEmpty && !password.isEmpty && !isLoading
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Sign In")
                        .font(.hiveH2)
                    Text("Use your Lehigh email to continue.")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }

                VStack(spacing: HiveSpacing.sm) {
                    HiveTextField(
                        placeholder: "Lehigh email",
                        text: $email,
                        keyboardType: .emailAddress,
                        autocapitalization: .never,
                        submitLabel: .next
                    ) {
                        focusedField = .password
                    }
                    .focused($focusedField, equals: .email)

                    HiveTextField(
                        placeholder: "Password",
                        text: $password,
                        isSecure: true,
                        submitLabel: .go
                    ) {
                        Task { await submit() }
                    }
                    .focused($focusedField, equals: .password)
                }

                Button("Forgot password?") {
                    onForgotPassword?()
                }
                .font(.hiveSmall)
                .foregroundStyle(Color.hiveAccent)

                if isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                } else {
                    Button("Sign In") {
                        Task { await submit() }
                    }
                    .buttonStyle(HivePrimaryButtonStyle(isEnabled: canSubmit))
                    .disabled(!canSubmit)
                }
            }
            .padding(HiveSpacing.lg)
        }
        .scrollDismissesKeyboard(.interactively)
        .hiveToast($errorMessage, type: .error)
        .navigationTitle("Sign In")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func submit() async {
        guard canSubmit else { return }
        focusedField = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await authManager.signIn(email: email.trimmed, password: password)
        } catch let APIError.httpError(_, msg) {
            errorMessage = msg ?? "Sign in failed. Check your email and password."
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        LoginView()
    }
    .environment(AuthManager())
}
