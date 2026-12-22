import SwiftUI

struct MainTabView: View {
    @Environment(LocalPeeApplication.self) private var application
    private enum Tab {
        case discover, myPees, profile
    }

    @State private var selection = Tab.discover

    var body: some View {
        TabView(selection: $selection) {
            DiscoverView(
                isActive: selection == .discover,
                repositoryFactory: { try application.repository() }
            )
                .tabItem { Label("Entdecken", systemImage: "map") }
                .tag(Tab.discover)

            MyPeesView()
                .tabItem { Label("Meine Pees", systemImage: "pawprint") }
                .tag(Tab.myPees)

            ProfileView()
                .tabItem { Label("Profil", systemImage: "person.crop.circle") }
                .tag(Tab.profile)
        }
        .tint(Brand.forest)
    }
}

#Preview {
    MainTabView()
        .environment(LocalPeeApplication(
            repositoryFactory: { try InMemoryPeeRepository() },
            identityFactory: { _ in AuthorID() },
            pendingStoreFactory: { InMemoryPendingCreationStore() }
        ))
}
