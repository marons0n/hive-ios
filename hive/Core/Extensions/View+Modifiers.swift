import SwiftUI

// MARK: - Card Style
struct HiveCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.hiveSurface)
            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

extension View {
    func hiveCard() -> some View {
        modifier(HiveCardModifier())
    }

    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Error Alert
extension View {
    func errorAlert(error: Binding<String?>) -> some View {
        alert("Error", isPresented: Binding(
            get: { error.wrappedValue != nil },
            set: { if !$0 { error.wrappedValue = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            if let msg = error.wrappedValue {
                Text(msg)
            }
        }
    }
}
