import SwiftUI

// MARK: - Primary Button Style
struct HivePrimaryButtonStyle: ButtonStyle {
    var isEnabled: Bool = true
    var background: Color = .hiveAccent
    var foreground: Color = .black

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.hiveBodySemibold)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(isEnabled ? background : background.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Secondary Button Style
struct HiveSecondaryButtonStyle: ButtonStyle {
    var background: Color = .hiveSurface
    var foreground: Color = .hiveTextPrimary
    var border: Color = .hiveBorder

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.hiveBodySemibold)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(background)
            .overlay(
                RoundedRectangle(cornerRadius: HiveRadius.pill)
                    .stroke(border, lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Icon Circle Button
struct CircleIconButton: View {
    let systemName: String
    let action: () -> Void
    var background: Color = .white
    var foreground: Color = .black

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: 40, height: 40)
                .background(background.opacity(0.9))
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
        }
    }
}

// MARK: - Pill Toggle Button
struct HivePillButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.hiveSmall)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(isSelected ? .black : Color.hiveTextMuted)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Color.hiveAccent : Color.hiveSurface)
                .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
                .overlay(
                    RoundedRectangle(cornerRadius: HiveRadius.pill)
                        .stroke(isSelected ? Color.clear : Color.hiveBorder, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}
