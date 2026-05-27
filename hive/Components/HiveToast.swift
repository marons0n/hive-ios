import SwiftUI

struct HiveToast: View {
    let message: String
    var type: ToastType = .info

    enum ToastType {
        case success, error, info
        var icon: String {
            switch self {
            case .success: return "checkmark.circle.fill"
            case .error:   return "xmark.circle.fill"
            case .info:    return "info.circle.fill"
            }
        }
        var color: Color {
            switch self {
            case .success: return .green
            case .error:   return .red
            case .info:    return Color.hiveAccent
            }
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: type.icon)
                .foregroundStyle(type.color)
            Text(message)
                .font(.hiveSmall)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: HiveRadius.md))
        .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
    }
}

// MARK: - Toast Overlay Modifier
struct ToastModifier: ViewModifier {
    @Binding var message: String?
    var type: HiveToast.ToastType = .error

    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            if let msg = message {
                HiveToast(message: msg, type: type)
                    .padding(.top, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            withAnimation { message = nil }
                        }
                    }
            }
        }
        .animation(.spring(duration: 0.3), value: message)
    }
}

extension View {
    func hiveToast(_ message: Binding<String?>, type: HiveToast.ToastType = .error) -> some View {
        modifier(ToastModifier(message: message, type: type))
    }
}
