import SwiftUI

struct PinLogo: View {
    var size: CGFloat = 110

    var body: some View {
        Image("WelcomePin")
            .resizable()
            .aspectRatio(contentMode: .fit)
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
