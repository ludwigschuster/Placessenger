import SwiftUI

struct ProfileView: View {
    @Environment(LocalPeeApplication.self) private var application
    @AppStorage("appearance") private var appearance = AppAppearance.system.rawValue

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 16) {
                        AvatarView(name: "Lokaler Test", size: 64)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Lokales Testprofil")
                                .font(.title3.bold())
                            Text("Kein Account")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Lokale Aktivität") {
                    if application.loadFailed {
                        Text("Lokale Pees konnten nicht geladen werden.")
                    } else {
                        LabeledContent("Eigene Pees", value: "\(application.ownReplicas.count)")
                        LabeledContent("Widerrufen", value: "\(application.ownReplicas.filter { if case .revoked = $0.pee.authorControlState { true } else { false } }.count)")
                    }
                }

                Section {
                    Label("Author KeepAlive: nicht implementiert", systemImage: "waveform.path.ecg")
                } header: {
                    Text("KeepAlive")
                } footer: {
                    Text("Es gibt noch keinen KeepAlive- oder Gültigkeitsnachweis.")
                }

                Section {
                    Text("Lokale Test-Pees bleiben auf deinem Gerät. Verwende keine vertraulichen Inhalte: Eine gerätegebundene Verschlüsselung ist noch nicht implementiert.")
                        .font(.footnote)
                    Label("Die Karte verwendet bei Erlaubnis deinen aktuellen Standort. Für die lokale Erstellung wird der Standort erneut geprüft.", systemImage: "location")
                        .font(.footnote)
                } header: {
                    Text("Datenschutz")
                }

                Section("Darstellung") {
                    Picker("Erscheinungsbild", selection: $appearance) {
                        ForEach(AppAppearance.allCases) { option in
                            Text(option.label).tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Profil")
            .onAppear { application.refresh() }
        }
    }
}

#Preview {
    ProfileView()
        .environment(LocalPeeApplication(
            repositoryFactory: { try InMemoryPeeRepository() },
            identityFactory: { _ in AuthorID() },
            pendingStoreFactory: { InMemoryPendingCreationStore() }
        ))
}
