import SwiftUI

extension PeeStatus {
    var symbol: String {
        switch self {
        case .gueltig: return "checkmark.seal.fill"
        case .abgelaufen: return "clock"
        case .widerrufen: return "xmark.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .gueltig: return .green
        case .abgelaufen: return .gray
        case .widerrufen: return .red
        }
    }
}

/// Kleine Kapsel für den Gültigkeitsstatus eines Pees.
struct StatusBadge: View {
    let status: PeeStatus

    var body: some View {
        Label(status.label, systemImage: status.symbol)
            .font(.caption.weight(.semibold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(status.tint.opacity(0.15), in: Capsule())
            .accessibilityLabel("Status: \(status.label)")
    }
}
