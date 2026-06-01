import SwiftUI

// MARK: - ViewModel
@Observable
final class SignUpViewModel {
    var step = 0
    var isLoading = false
    var error: String?
    var showCommunityInfo = false

    // Step 2
    var email = ""
    // Step 3
    var firstName = ""
    var lastName  = ""
    var graduationYear = ""
    // Step 4
    var password = ""
    var confirmPassword = ""
    // Step 5
    var otpCode = ""
    var needsOTP = false

    var canAdvance: Bool {
        switch step {
        case 1: return email.isValidLehighEmail
        case 2: return !firstName.trimmed.isEmpty && !lastName.trimmed.isEmpty
        case 3: return password.isValidPassword && password == confirmPassword
        case 4: return otpCode.count == 6
        default: return false
        }
    }
}

// MARK: - View
struct SignUpView: View {
    @Environment(AuthManager.self) private var authManager
    @State private var vm = SignUpViewModel()

    var body: some View {
        Group {
            if vm.showCommunityInfo {
                CommunityInfoView()
            } else {
                mainFlow
            }
        }
    }

    @ViewBuilder
    private var mainFlow: some View {
        VStack(spacing: 0) {
            // Progress bar (hidden on step 0 — yes/no handles its own nav)
            if vm.step > 0 {
                ProgressStepBar(current: vm.step - 1, total: vm.needsOTP ? 5 : 4)
                    .padding(.horizontal, HiveSpacing.lg)
                    .padding(.vertical, HiveSpacing.md)
            }

            // Step content
            TabView(selection: $vm.step) {
                StudentConfirmStep(
                    onYes: { withAnimation { vm.step = 1 } },
                    onNo:  { withAnimation { vm.showCommunityInfo = true } }
                ).tag(0)
                EmailStep(vm: vm).tag(1)
                PersonalInfoStep(vm: vm).tag(2)
                PasswordStep(vm: vm).tag(3)
                if vm.needsOTP {
                    OTPStep(vm: vm).tag(4)
                    WelcomeStep().tag(5)
                } else {
                    WelcomeStep().tag(4)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: vm.step)

            // Navigation buttons (hidden on step 0 — yes/no handles its own nav)
            if vm.step > 0 && vm.step < (vm.needsOTP ? 5 : 4) {
                Divider()
                HStack(spacing: HiveSpacing.sm) {
                    if vm.step > 1 {
                        Button("Back") { withAnimation { vm.step -= 1 } }
                            .buttonStyle(HiveSecondaryButtonStyle())
                    }
                    Button(nextButtonTitle) {
                        Task { await handleAdvance() }
                    }
                    .buttonStyle(HivePrimaryButtonStyle(isEnabled: vm.canAdvance && !vm.isLoading))
                    .disabled(!vm.canAdvance || vm.isLoading)
                    .overlay(vm.isLoading ? ProgressView().tint(.black) : nil)
                }
                .padding(HiveSpacing.md)
            }
        }
        .navigationTitle("Create Account")
        .navigationBarTitleDisplayMode(.inline)
        .hiveToast($vm.error, type: .error)
    }

    private var nextButtonTitle: String {
        let lastStep = vm.needsOTP ? 4 : 3
        if vm.step == lastStep { return "Verify" }
        if vm.step == 3 && !vm.needsOTP { return "Create Account" }
        return "Continue"
    }

    private func handleAdvance() async {
        let lastActionStep = vm.needsOTP ? 4 : 3
        if vm.step == 3 && !vm.needsOTP {
            // Submit sign-up
            await performSignUp()
        } else if vm.step == 4 && vm.needsOTP {
            // Verify OTP
            await performOTPVerification()
        } else {
            withAnimation { vm.step += 1 }
        }
    }

    private func performSignUp() async {
        vm.isLoading = true
        defer { vm.isLoading = false }
        do {
            let needsOTP = try await authManager.signUp(email: vm.email.trimmed, password: vm.password)
            vm.needsOTP = needsOTP
            if needsOTP {
                withAnimation { vm.step = 4 }
            } else {
                // Auto-confirmed — update profile and go to welcome
                try await authManager.finalizeSignUp(
                    firstName: vm.firstName.trimmed,
                    lastName: vm.lastName.trimmed,
                    graduationYear: Int(vm.graduationYear)
                )
                withAnimation { vm.step = 4 }
            }
        } catch let APIError.httpError(_, msg) {
            vm.error = msg ?? "Sign up failed. Please try again."
        } catch {
            vm.error = error.localizedDescription
        }
    }

    private func performOTPVerification() async {
        vm.isLoading = true
        defer { vm.isLoading = false }
        do {
            try await authManager.verifySignUpOTP(email: vm.email.trimmed, token: vm.otpCode)
            try await authManager.finalizeSignUp(
                firstName: vm.firstName.trimmed,
                lastName: vm.lastName.trimmed,
                graduationYear: Int(vm.graduationYear)
            )
            withAnimation { vm.step = 5 }
        } catch let APIError.httpError(_, msg) {
            vm.error = msg ?? "Invalid code. Please try again."
        } catch {
            vm.error = error.localizedDescription
        }
    }
}

// MARK: - Steps

struct StudentConfirmStep: View {
    let onYes: () -> Void
    let onNo: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Are you an active student?")
                        .font(.hiveH2)
                    Text("Hive is currently available to active university students. Community accounts are coming soon.")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }

                Spacer()

                VStack(spacing: HiveSpacing.sm) {
                    Button("Yes") { onYes() }
                        .buttonStyle(HivePrimaryButtonStyle())

                    Button("No") { onNo() }
                        .buttonStyle(HiveSecondaryButtonStyle())
                }
            }
            .padding(HiveSpacing.lg)
        }
    }
}

struct CommunityInfoView: View {
    @State private var notifyEmail = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Coming Soon")
                        .font(.hiveH2)
                    Text("Community accounts are currently under development. Check back soon or enter your email to receive a notification when community accounts go live!")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }

                HiveTextField(
                    placeholder: "Your email",
                    text: $notifyEmail,
                    keyboardType: .emailAddress,
                    autocapitalization: .never
                )

                Button("Notify Me") { }
                    .buttonStyle(HivePrimaryButtonStyle(isEnabled: !notifyEmail.isEmpty))
                    .disabled(notifyEmail.isEmpty)
            }
            .padding(HiveSpacing.lg)
        }
        .navigationTitle("Community Accounts")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EmailStep: View {
    @Bindable var vm: SignUpViewModel
    @FocusState private var focused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Your Lehigh email")
                        .font(.hiveH2)
                    Text("Enter your @lehigh.edu email address.")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }

                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    HiveTextField(
                        placeholder: "you@lehigh.edu",
                        text: $vm.email,
                        keyboardType: .emailAddress,
                        autocapitalization: .never
                    )
                    .focused($focused)

                    if !vm.email.isEmpty && !vm.email.isValidLehighEmail {
                        Text("Must be a valid @lehigh.edu address")
                            .font(.hiveCaption)
                            .foregroundStyle(Color.hiveError)
                    }
                }
            }
            .padding(HiveSpacing.lg)
        }
        .onAppear { focused = true }
    }
}

struct PersonalInfoStep: View {
    @Bindable var vm: SignUpViewModel
    @FocusState private var focused: Field?
    enum Field { case first, last, year }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("About you")
                        .font(.hiveH2)
                    Text("Tell us a bit about yourself.")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }

                VStack(spacing: HiveSpacing.sm) {
                    HiveTextField(placeholder: "First name", text: $vm.firstName, submitLabel: .next) {
                        focused = .last
                    }
                    .focused($focused, equals: .first)

                    HiveTextField(placeholder: "Last name", text: $vm.lastName, submitLabel: .next) {
                        focused = .year
                    }
                    .focused($focused, equals: .last)

                    HiveTextField(
                        placeholder: "Graduation year (e.g. 2026)",
                        text: $vm.graduationYear,
                        keyboardType: .numberPad
                    )
                    .focused($focused, equals: .year)
                }
            }
            .padding(HiveSpacing.lg)
        }
        .onAppear { focused = .first }
    }
}

struct PasswordStep: View {
    @Bindable var vm: SignUpViewModel
    @FocusState private var focused: Field?
    enum Field { case password, confirm }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Choose a password")
                        .font(.hiveH2)
                    Text("At least 7 characters.")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }

                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    HiveTextField(
                        placeholder: "Password",
                        text: $vm.password,
                        isSecure: true,
                        submitLabel: .next
                    ) {
                        focused = .confirm
                    }
                    .focused($focused, equals: .password)

                    HiveTextField(
                        placeholder: "Confirm password",
                        text: $vm.confirmPassword,
                        isSecure: true,
                        submitLabel: .go
                    )
                    .focused($focused, equals: .confirm)

                    if !vm.confirmPassword.isEmpty && vm.password != vm.confirmPassword {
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

struct OTPStep: View {
    @Bindable var vm: SignUpViewModel
    @FocusState private var focused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Check your email")
                        .font(.hiveH2)
                    Text("We sent a 6-digit code to \(vm.email.trimmed). Enter it below.")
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

struct WelcomeStep: View {
    @Environment(AuthManager.self) private var authManager

    var body: some View {
        VStack(spacing: HiveSpacing.lg) {
            Spacer()
            VStack(spacing: HiveSpacing.md) {
                Text("🎉")
                    .font(.system(size: 64))
                Text("Welcome to Hive!")
                    .font(.hiveH1)
                    .multilineTextAlignment(.center)
                Text("Your account is ready. Start exploring listings from your fellow Lehigh students.")
                    .font(.hiveBody)
                    .foregroundStyle(Color.hiveTextMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            Spacer()
            // Auth manager will detect the user and transition ContentView automatically
            // But we provide a button as a fallback:
            Button("Start Shopping") {
                Task { await authManager.refreshUser() }
            }
            .buttonStyle(HivePrimaryButtonStyle())
            .padding(.horizontal, HiveSpacing.lg)
            .padding(.bottom, HiveSpacing.xl)
        }
    }
}

#Preview {
    NavigationStack {
        SignUpView()
    }
    .environment(AuthManager())
}
