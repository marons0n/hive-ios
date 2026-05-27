import SwiftUI

struct HiveTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var submitLabel: SubmitLabel = .done
    var onSubmit: (() -> Void)? = nil

    @State private var isRevealed = false

    var body: some View {
        HStack(spacing: 0) {
            Group {
                if isSecure && !isRevealed {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .font(.hiveBody)
            .keyboardType(keyboardType)
            .textInputAutocapitalization(autocapitalization)
            .submitLabel(submitLabel)
            .onSubmit { onSubmit?() }
            .autocorrectionDisabled(isSecure)

            if isSecure {
                Button {
                    isRevealed.toggle()
                } label: {
                    Image(systemName: isRevealed ? "eye.slash" : "eye")
                        .foregroundStyle(Color.hiveTextMuted)
                        .frame(width: 24, height: 24)
                }
            }
        }
        .padding(.horizontal, HiveSpacing.md)
        .padding(.vertical, 14)
        .background(Color.hiveSurface)
        .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
        .overlay(
            RoundedRectangle(cornerRadius: HiveRadius.md)
                .stroke(Color.hiveBorder, lineWidth: 1)
        )
    }
}

#Preview {
    VStack(spacing: 12) {
        HiveTextField(placeholder: "Email", text: .constant(""))
        HiveTextField(placeholder: "Password", text: .constant(""), isSecure: true)
    }
    .padding()
    .background(Color.hiveBackground)
}
