import SwiftUI

/// Runder Avatar mit Initialen.
struct AvatarView: View {
    let name: String
    var size: CGFloat = 44

    private var initials: String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map { String($0) }
            .joined()
            .uppercased()
    }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.38, weight: .semibold, design: .rounded))
            .foregroundStyle(Brand.accent)
            .frame(width: size, height: size)
            .background(Brand.forest, in: Circle())
            .accessibilityHidden(true)
    }
}
