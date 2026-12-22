import SwiftUI

struct DiscoverView: View {
    let isActive: Bool
    @Environment(\.scenePhase) private var scenePhase
    @Environment(LocalPeeApplication.self) private var application
    @State private var controller: LiveMapController
    @State private var showCreate = false
    @State private var creationSucceeded = false

    init(
        isActive: Bool,
        repositoryFactory: @escaping @MainActor () throws -> any PeeRepository = {
            try SwiftDataPeeRepository(directoryURL: SwiftDataPeeRepository.applicationStoreDirectory())
        }
    ) {
        self.isActive = isActive
        _controller = State(initialValue: LiveMapController(
            location: MapLocationService(),
            repositoryFactory: repositoryFactory
        ))
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                NativeMapView(controller: controller)
                    .ignoresSafeArea(edges: .bottom)

                Button {
                    creationSucceeded = false
                    showCreate = true
                } label: {
                    Label("Pee lokal erstellen", systemImage: "plus")
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 48)
                .padding(.bottom, 16)
            }
            .overlay(alignment: .topTrailing) {
                Button {
                    controller.recenter()
                } label: {
                    Image(systemName: "location.fill")
                        .padding(12)
                        .background(.regularMaterial, in: Circle())
                }
                .disabled(controller.state.currentLocation == nil)
                .accessibilityLabel("Auf meinen Standort zentrieren")
                .padding()
            }
            .safeAreaInset(edge: .top) {
                VStack(spacing: 4) {
                    if creationSucceeded {
                        Text("Pee lokal gespeichert")
                            .foregroundStyle(Brand.forest)
                    }
                    Text("Lokale Test-Pees · Gültigkeit ungeprüft")
                    Text(locationMessage)
                    if controller.mapLoadFailed {
                        Text("Kartendaten konnten nicht geladen werden. Bitte prüfe deine Verbindung.")
                    }
                    if controller.repositoryError {
                        Text("Lokale Pees konnten nicht geladen werden.")
                        Button("Erneut versuchen") { controller.refresh() }
                    }
                }
                .font(.caption.weight(.semibold))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.top, 4)
            }
            .navigationTitle("Entdecken")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showCreate) {
                CreatePeeView(application: application) { creationSucceeded = true }
            }
            .sheet(item: $controller.selectedPeeID) { peeID in
                NavigationStack {
                    LocalPeeDetailView(peeID: peeID)
                }
            }
            .onAppear { updateActivity() }
            .onDisappear { controller.stop() }
            .onChange(of: isActive) { _, _ in updateActivity() }
            .onChange(of: scenePhase) { _, _ in updateActivity() }
            .onChange(of: showCreate) { _, _ in updateActivity() }
            .onChange(of: controller.selectedPeeID) { _, _ in updateActivity() }
        }
    }

    private var locationMessage: String {
        switch controller.location.status {
        case .inactive:
            "Standortanzeige nicht aktiv"
        case .locating:
            "Standort wird ermittelt. Die Karte ist auch ohne Standort nutzbar."
        case .available(let isApproximate):
            isApproximate ? "Ungefährer Standort" : "Aktueller Standort"
        case .denied:
            "Standortzugriff verweigert. Du kannst ihn in den Einstellungen erlauben."
        case .restricted:
            "Standortzugriff ist eingeschränkt."
        case .servicesDisabled:
            "Die Ortungsdienste sind deaktiviert."
        case .unavailable:
            "Standort derzeit nicht verfügbar."
        }
    }

    private func updateActivity() {
        if isActive && scenePhase == .active && !showCreate && controller.selectedPeeID == nil {
            controller.start()
        } else {
            controller.stop()
        }
    }
}

#Preview {
    DiscoverView(isActive: false, repositoryFactory: { try InMemoryPeeRepository() })
        .environment(LocalPeeApplication(
            repositoryFactory: { try InMemoryPeeRepository() },
            identityFactory: { _ in AuthorID() },
            pendingStoreFactory: { InMemoryPendingCreationStore() }
        ))
}
