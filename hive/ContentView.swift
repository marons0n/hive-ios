import SwiftUI

struct ContentView: View {
    @Environment(AuthManager.self) private var authManager

    var body: some View {
        Group {
            if authManager.isLoading {
                ZStack {
                    Color.hiveBackground.ignoresSafeArea()
                    ProgressView()
                }
            } else if authManager.isAuthenticated {
                MainTabView()
            } else {
                SplashView()
            }
        }
        .task {
            await authManager.restoreSession()
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthManager())
}
