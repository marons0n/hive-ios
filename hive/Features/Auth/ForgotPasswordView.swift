import SwiftUI

@Observable
final class ForgotPasswordViewModel {
    var step = 0
    var email = ""
    var otpCode = ""
    var newPassword = ""
    var confirmPassword = ""
    var isLoading = false
    var error: String?
    var recoveryToken: String?

    var canAdvance: Bool {
        switch step {
        case 0: return email.isValidLehighEmail
        case 1: return otpCode.count == 6
        case 2: return newPassword.isValidPassword && newPassword == confirmPassword
        default: return false
        }
    }
}

struct ForgotPasswordView: View {
    @Environment(AuthManager.self) private var authManager

    var onBack: (() -> Void)? = nil
    @State private var vm = ForgotPasswordViewModel()

    var body: some View {
        VStack(spacing: 0) {
            ProgressStepBar(current: vm.step, total: 3)
                .padding(.horizontal, HiveSpacing.lg)
                .padding(.vertical, HiveSpacing.md)

            TabView(selection: $vm.step) {
                FPEmailStep(vm: vm).tag(0)
                FPOTPStep(vm: vm).tag(1)
                FPNewPasswordStep(vm: vm).tag(2)
                FPSuccessStep(onBack: onBack).tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: vm.step)

            if vm.step < 3 {
                Divider()
                HStack(spacing: HiveSpacing.sm) {
                    if vm.step > 0 {
                        Button("Back") { withAnimation { vm.step -= 1 } }
                            .buttonStyle(HiveSecondaryButtonStyle())
                    }
                    Button(vm.step == 2 ? "Update Password" : "Continue") {
                        Task { await handleAdvance() }
                    }
                    .buttonStyle(HivePrimaryButtonStyle(isEnabled: vm.canAdvance && !vm.isLoading))
                    .disabled(!vm.canAdvance || vm.isLoading)
                    .overlay(vm.isLoading ? ProgressView().tint(.black) : nil)
                }
                .padding(HiveSpacing.md)
            }
        }
        .navigationTitle("Reset Password")
        .navigationBarTitleDisplayMode(.inline)
        .hiveToast($vm.error, type: .error)
    }

    private func handleAdvance() async {
        vm.isLoading = true
        defer { vm.isLoading = false }
        do {
            switch vm.step {
            case 0:
                try await authManager.requestPasswordReset(email: vm.email.trimmed)
                withAnimation { vm.step = 1 }
            case 1:
                let token = try await authManager.verifyPasswordResetOTP(
                    email: vm.email.trimmed,
                    token: vm.otpCode
                )
                vm.recoveryToken = token
                withAnimation { vm.step = 2 }
            case 2:
                guard let token = vm.recoveryToken else { return }
                try await authManager.updatePassword(newPassword: vm.newPassword, accessToken: token)
                withAnimation { vm.step = 3 }
            default:
                break
            }
        } catch let APIError.httpError(_, msg) {
            vm.error = msg ?? "Something went wrong. Please try again."
        } catch {
            vm.error = error.localizedDescription
        }
    }
}

// MARK: - Steps

struct FPEmailStep: View {
    @Bindable var vm: ForgotPasswordViewModel
    @FocusState private var focused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Forgot your password?")
                        .font(.hiveH2)
                    Text("Enter your Lehigh email and we'll send you a reset code.")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }
                HiveTextField(
                    placeholder: "you@lehigh.edu",
                    text: $vm.email,
                    keyboardType: .emailAddress,
                    autocapitalization: .never
                )
                .focused($focused)
            }
            .padding(HiveSpacing.lg)
        }
        .onAppear { focused = true }
    }
}

struct FPOTPStep: View {
    @Bindable var vm: ForgotPasswordViewModel
    @FocusState private var focused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Check your email")
                        .font(.hiveH2)
                    Text("We sent a 6-digit code to \(vm.email.trimmed).")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }
                HiveTextField(
                    placeholder: "6-digit code",
                    text: $vm.otpCode,
                    keyboardType: .numberPad
                )
                .focused($focused)
            }
            .padding(HiveSpacing.lg)
        }
        .onAppear { focused = true }
    }
}

struct FPNewPasswordStep: View {
    @Bindable var vm: ForgotPasswordViewModel
    @FocusState private var focused: Field?
    enum Field { case password, confirm }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("New password")
                        .font(.hiveH2)
                    Text("Choose a new password with at least 7 characters.")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    HiveTextField(placeholder: "New password", text: $vm.newPassword, isSecure: true, submitLabel: .next) {
                        focused = .confirm
                    }
                    .focused($focused, equals: .password)

                    HiveTextField(placeholder: "Confirm password", text: $vm.confirmPassword, isSecure: true)
                    .focused($focused, equals: .confirm)

                    if !vm.confirmPassword.isEmpty && vm.newPassword != vm.confirmPassword {
                        Text("Passwords don't match")
                            .font(.hiveCaption)
                            .foregroundStyle(Color.hiveError)
                    }
                }
            }
            .padding(HiveSpacing.lg)
        }
        .onAppear { focused = .password }
    }
}

struct FPSuccessStep: View {
    var onBack: (() -> Void)?

    var body: some View {
        VStack(spacing: HiveSpacing.lg) {
            Spacer()
            VStack(spacing: HiveSpacing.md) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.green)
                Text("Password Updated!")
                    .font(.hiveH2)
                Text("You can now sign in with your new password.")
                    .font(.hiveBody)
                    .foregroundStyle(Color.hiveTextMuted)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button("Sign In") { onBack?() }
                .buttonStyle(HivePrimaryButtonStyle())
                .padding(.horizontal, HiveSpacing.lg)
                .padding(.bottom, HiveSpacing.xl)
        }
    }
}

#Preview {
    NavigationStack {
        ForgotPasswordView()
    }
    .environment(AuthManager())
}
