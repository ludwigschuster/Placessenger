import SwiftUI

/// Kartenmarker im Branding-Stil.
struct PeeMarker: View {
    let isOwn: Bool

    private var fill: Color { isOwn ? Brand.accent : Brand.forest }
    private var symbol: Color { isOwn ? Brand.forest : Brand.accent }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle().fill(fill)
                Circle().stroke(.white, lineWidth: 3)
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(symbol)
            }
            .frame(width: 44, height: 44)
            .shadow(color: .black.opacity(0.25), radius: 4, y: 2)

            Image(systemName: "triangle.fill")
                .font(.system(size: 8))
                .foregroundStyle(fill)
                .rotationEffect(.degrees(180))
                .offset(y: -3)
        }
        .accessibilityLabel(isOwn ? "Eigener Pee" : "Pee")
    }
}
