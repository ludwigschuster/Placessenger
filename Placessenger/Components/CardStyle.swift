import SwiftUI

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Brand.cardBackground, in: RoundedRectangle(cornerRadius: Brand.cornerRadius, style: .continuous))
    }
}

extension View {
    /// Abgerundete Karte im Placessenger-Stil.
    func cardStyle() -> some View {
        modifier(CardModifier())
    }
}
