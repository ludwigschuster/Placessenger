import SwiftUI

struct ProfileView: View {
    @Environment(PeeStore.self) private var store
    @AppStorage("appearance") private var appearance = AppAppearance.system.rawValue

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 16) {
                        AvatarView(name: "Mara Wanderer", size: 64)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Mara Wanderer")
                                .font(.title3.bold())
                            Text("Demo-Profil")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Aktivität (Demo)") {
                    LabeledContent("Eigene Pees", value: "\(store.ownPees.count)")
                    LabeledContent("Gültig", value: "\(store.ownPees.filter { $0.status() == .gueltig }.count)")
                    LabeledContent("Widerrufen", value: "\(store.ownPees.filter { $0.status() == .widerrufen }.count)")
                }

                Section {
                    Label("Author KeepAlive: aktiv (Demo)", systemImage: "waveform.path.ecg")
                } header: {
                    Text("KeepAlive")
                } footer: {
                    Text("Platzhalter. Ein echter KeepAlive-Nachweis ist noch nicht implementiert.")
                }

                Section {
                    Text("Nachrichteninhalte bleiben auf deinem Gerät. Fremde Pees werden nur nach bewusstem Öffnen angezeigt. Dieses Profil verwendet lokale Beispieldaten.")
                        .font(.footnote)
                    Label("Die Karte verwendet bei Erlaubnis deinen aktuellen Standort. Die Pee-Erstellung ist weiterhin eine Demo.", systemImage: "location")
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
        }
    }
}

#Preview {
    ProfileView()
        .environment(PeeStore())
}
