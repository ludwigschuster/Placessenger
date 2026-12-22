import SwiftUI

/// Vorläufige Logo-Interpretation: Standort-Pin mit Pfote, Signalstrichen und Ring.
struct PinLogo: View {
    var size: CGFloat = 110

    var body: some View {
        ZStack {
            Ellipse()
                .stroke(Brand.accent, lineWidth: size * 0.05)
                .frame(width: size * 0.9, height: size * 0.3)
                .offset(y: size * 0.55)

            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: size * 0.28, weight: .semibold))
                .foregroundStyle(Brand.accent)
                .offset(x: size * 0.42, y: -size * 0.2)

            Image(systemName: "mappin")
                .font(.system(size: size * 0.8))
                .foregroundStyle(.white)
                .overlay {
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: size * 0.26))
                        .foregroundStyle(Brand.forest)
                        .offset(y: -size * 0.12)
                }
        }
        .frame(width: size, height: size * 1.4)
        .accessibilityHidden(true)
    }
}

/// Wortmarke: „Place“ in Weiß, „ssenger“ in Hellgrün.
struct Wordmark: View {
    private var text: AttributedString {
        var result = AttributedString("Placessenger")
        if let split = result.range(of: "ssenger") {
            result[..<split.lowerBound].foregroundColor = .white
            result[split].foregroundColor = Brand.accent
        }
        return result
    }

    var body: some View {
        Text(text)
            .font(.system(size: 34, weight: .bold, design: .rounded))
            .accessibilityLabel("Placessenger")
    }
}
