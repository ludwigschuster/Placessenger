import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            DiscoverView()
                .tabItem { Label("Entdecken", systemImage: "map") }

            MyPeesView()
                .tabItem { Label("Meine Pees", systemImage: "pawprint") }

            ProfileView()
                .tabItem { Label("Profil", systemImage: "person.crop.circle") }
        }
        .tint(Brand.forest)
    }
}

#Preview {
    MainTabView()
        .environment(PeeStore())
}
