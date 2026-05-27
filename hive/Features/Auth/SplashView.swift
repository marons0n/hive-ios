import SwiftUI

struct SplashView: View {
    @State private var showAuthSheet = false
    @State private var authFlow: AuthFlow = .options
    @State private var logoScale: CGFloat = 0.8
    @State private var logoOpacity: Double = 0

    enum AuthFlow {
        case options, login, signUp, forgotPassword
    }

    var body: some View {
        ZStack {
            Color.hiveBackground.ignoresSafeArea()

            VStack {
                Spacer()

                // Logo / Brand area
                VStack(spacing: HiveSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(Color.hiveAccent.opacity(0.15))
                            .frame(width: 120, height: 120)
                        Text("🐝")
                            .font(.system(size: 60))
                    }
                    Text("hive")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.hiveTextPrimary)
                    Text("Lehigh's campus marketplace")
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)
                .onAppear {
                    withAnimation(.spring(duration: 0.6, bounce: 0.3)) {
                        logoScale = 1.0
                        logoOpacity = 1.0
                    }
                }

                Spacer()

                // CTA
                Button("Get Started") { showAuthSheet = true }
                    .buttonStyle(HivePrimaryButtonStyle())
                    .padding(.horizontal, HiveSpacing.lg)
                    .padding(.bottom, HiveSpacing.xl)
            }
        }
        .sheet(isPresented: $showAuthSheet) {
            AuthSheetView(flow: $authFlow)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.hiveSurface)
        }
    }
}

// MARK: - Auth Sheet
struct AuthSheetView: View {
    @Binding var flow: SplashView.AuthFlow

    var body: some View {
        NavigationStack {
            Group {
                switch flow {
                case .options:
                    AuthOptionsView(flow: $flow)
                case .login:
                    LoginView(onForgotPassword: { flow = .forgotPassword })
                case .signUp:
                    SignUpView()
                case .forgotPassword:
                    ForgotPasswordView(onBack: { flow = .login })
                }
            }
        }
    }
}

// MARK: - Auth Options (first sheet view)
struct AuthOptionsView: View {
    @Binding var flow: SplashView.AuthFlow

    var body: some View {
        VStack(spacing: HiveSpacing.md) {
            Text("Welcome to Hive")
                .font(.hiveH2)
                .padding(.top, HiveSpacing.lg)

            Text("Buy, sell, and trade with fellow Lehigh students.")
                .font(.hiveBody)
                .foregroundStyle(Color.hiveTextMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, HiveSpacing.lg)

            Spacer()

            VStack(spacing: HiveSpacing.sm) {
                Button("Sign In") { flow = .login }
                    .buttonStyle(HivePrimaryButtonStyle())

                Button("Create Account") { flow = .signUp }
                    .buttonStyle(HiveSecondaryButtonStyle())
            }
            .padding(.horizontal, HiveSpacing.lg)
            .padding(.bottom, HiveSpacing.xl)
        }
    }
}

#Preview {
    SplashView()
        .environment(AuthManager())
}
