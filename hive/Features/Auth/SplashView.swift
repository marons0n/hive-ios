import SwiftUI

struct SplashView: View {
    @State private var showAuthSheet = false
    @State private var authFlow: AuthFlow = .login
    @State private var logoScale: CGFloat = 0.8
    @State private var logoOpacity: Double = 0

    enum AuthFlow {
        case login, signUp, forgotPassword
    }

    var body: some View {
        ZStack {
            Color.hiveAccent.ignoresSafeArea()

            VStack {
                Spacer()

                Image("primary-black")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 280)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                    .onAppear {
                        withAnimation(.spring(duration: 0.6, bounce: 0.3)) {
                            logoScale = 1.0
                            logoOpacity = 1.0
                        }
                    }

                Spacer()

                VStack(spacing: HiveSpacing.sm) {
                    Button("Sign In") {
                        authFlow = .login
                        showAuthSheet = true
                    }
                    .buttonStyle(HivePrimaryButtonStyle(background: .black, foreground: .white))

                    Button("Create Account") {
                        authFlow = .signUp
                        showAuthSheet = true
                    }
                    .buttonStyle(HiveSecondaryButtonStyle(background: .clear, foreground: .black, border: .black))
                }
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

#Preview {
    SplashView()
        .environment(AuthManager())
}
