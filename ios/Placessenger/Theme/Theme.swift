import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// Zentrale Markenfarben und Maße.
enum Brand {
    static let forest = Color(hex: 0x1E4D3B)
    static let deepForest = Color(hex: 0x0F2A20)
    static let accent = Color(hex: 0x7EE787)
    #if os(macOS)
    static let cardBackground = Color(nsColor: .controlBackgroundColor)
    #else
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    #endif
    static let cornerRadius: CGFloat = 20
}

/// Erscheinungsbild-Auswahl (Hell/Dunkel), gespeichert über @AppStorage.
enum AppAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Hell"
        case .dark: return "Dunkel"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
