import SwiftUI

struct CompletionView: View {
    let title: String
    let message: String
    var primaryTitle: String
    let primaryAction: () -> Void
    var secondaryTitle: String? = nil
    var secondaryAction: (() -> Void)? = nil
    var tertiaryTitle: String? = nil
    var tertiaryAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)
            Text(title)
                .font(.title.bold())
                .multilineTextAlignment(.center)
                .lineSpacing(6)
            Text(message)
                .font(.title3)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .foregroundStyle(.secondary)
            Spacer()

            VStack(spacing: 10) {
                button(primaryTitle, tint: .green, action: primaryAction)
                if let secondaryTitle, let secondaryAction {
                    button(secondaryTitle, tint: .orange, action: secondaryAction)
                }
                if let tertiaryTitle, let tertiaryAction {
                    button(tertiaryTitle, tint: .gray, action: tertiaryAction)
                }
            }
        }
        .padding()
    }

    private func button(_ title: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 48)
        }
        .buttonStyle(.borderedProminent)
        .tint(tint)
    }
}

#Preview {
    CompletionView(title: Strings.completedTitle,
                   message: Strings.completedMessage,
                   primaryTitle: Strings.goHome,
                   primaryAction: {})
}
