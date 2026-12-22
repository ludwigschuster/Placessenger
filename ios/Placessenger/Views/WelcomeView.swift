import SwiftUI

struct WelcomeView: View {
    var onStart: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Brand.forest, Brand.deepForest],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            TopographicLines()
                .stroke(Brand.accent.opacity(0.14), lineWidth: 1)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                PinLogo(size: 110)

                VStack(spacing: 12) {
                    Wordmark()

                    Text("Geh raus. Entdecke das Leben.")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.white.opacity(0.9))
                        .multilineTextAlignment(.center)

                    Text("Hinterlasse digitale Nachrichten – sogenannte Pees – an realen Orten. Andere entdecken sie beim Spazieren, wenn sie bewusst danach suchen.")
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Spacer()

                Button("Welt entdecken", action: onStart)
                    .buttonStyle(PrimaryButtonStyle(fill: Brand.accent, foreground: Brand.deepForest))
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    WelcomeView {}
}
