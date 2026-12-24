import SwiftUI

struct ErrorView: View {
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
            Text(Strings.errorTitle)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .lineSpacing(6)
            Text(Strings.errorHint)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
            Text(message)
                .font(.footnote.monospaced())
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
