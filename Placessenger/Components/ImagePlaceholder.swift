import SwiftUI

/// Platzhalter für optionale Bilder (noch kein Upload).
struct ImagePlaceholder: View {
    var body: some View {
        RoundedRectangle(cornerRadius: Brand.cornerRadius, style: .continuous)
            .fill(Brand.forest.opacity(0.12))
            .overlay {
                VStack(spacing: 8) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.largeTitle)
                        .foregroundStyle(Brand.forest)
                    Text("Bildplatzhalter (Demo)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .aspectRatio(4 / 3, contentMode: .fit)
            .accessibilityLabel("Bildplatzhalter")
    }
}
