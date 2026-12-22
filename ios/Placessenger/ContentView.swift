import SwiftUI
import Playgrounds

struct ContentView: View {
    /// Mockdaten leben für die gesamte App-Sitzung.
    @State private var store = PeeStore()
    @State private var showWelcome = true
    @AppStorage("appearance") private var appearance = AppAppearance.system.rawValue

    var body: some View {
        Group {
            if showWelcome {
                WelcomeView {
                    withAnimation(.smooth) { showWelcome = false }
                }
                .transition(.opacity)
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .environment(store)
        .preferredColorScheme(AppAppearance(rawValue: appearance)?.colorScheme)
    }
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
