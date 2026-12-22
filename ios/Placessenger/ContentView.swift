import SwiftUI
import Playgrounds

struct ContentView: View {
    @State private var application: LocalPeeApplication
    @State private var showWelcome = true
    @AppStorage("appearance") private var appearance = AppAppearance.system.rawValue

    init(application: LocalPeeApplication? = nil) {
        _application = State(initialValue: application ?? LocalPeeApplication(
            repositoryFactory: {
                try SwiftDataPeeRepository(directoryURL: SwiftDataPeeRepository.applicationStoreDirectory())
            },
            identityFactory: { repository in
                let directory = try SwiftDataPeeRepository.applicationStoreDirectory()
                return try LocalAuthorIdentityStore(directoryURL: directory)
                    .loadOrCreate(existingReplicas: repository.all())
            },
            pendingStoreFactory: {
                try LocalPendingCreationStore(directoryURL: SwiftDataPeeRepository.applicationStoreDirectory())
            }
        ))
    }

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
        .environment(application)
        .preferredColorScheme(AppAppearance(rawValue: appearance)?.colorScheme)
    }
}

#Preview {
    ContentView(application: LocalPeeApplication(
        repositoryFactory: { try InMemoryPeeRepository() },
        identityFactory: { _ in AuthorID() },
        pendingStoreFactory: { InMemoryPendingCreationStore() }
    ))
}

#Playground {
    _ = 1 + 2
}
