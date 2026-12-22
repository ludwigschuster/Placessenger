import SwiftUI

struct MyPeesView: View {
    @Environment(LocalPeeApplication.self) private var application
    @State private var showCreate = false
    @State private var pendingRevoke: PeeID?
    @State private var showRevokeDialog = false
    @State private var revokeFailed = false
    @State private var creationSucceeded = false

    var body: some View {
        NavigationStack {
            Group {
                if application.loadFailed {
                    ContentUnavailableView {
                        Label("Lokale Pees nicht verfügbar", systemImage: "externaldrive.badge.exclamationmark")
                    } actions: {
                        Button("Erneut versuchen") { application.refresh() }
                    }
                } else if application.ownReplicas.isEmpty {
                    ContentUnavailableView {
                        Label("Noch keine lokalen Pees", systemImage: "pawprint")
                    } description: {
                        Text("Erstelle einen lokalen Test-Pee an deinem aktuellen Standort.")
                    } actions: {
                        Button("Pee lokal erstellen") { showCreate = true }
                            .buttonStyle(PrimaryButtonStyle())
                            .padding(.horizontal, 40)
                    }
                } else {
                    List {
                        Section {
                            ForEach(application.ownReplicas, id: \.peeID) { replica in
                                LocalPeeRow(replica: replica) {
                                    pendingRevoke = replica.peeID
                                    showRevokeDialog = true
                                }
                            }
                        } header: {
                            Text("Lokaler Testbetrieb · Gültigkeit ungeprüft")
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Meine Pees")
            .safeAreaInset(edge: .top) {
                if creationSucceeded {
                    Text("Pee lokal gespeichert")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Brand.forest)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCreate = true } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Pee lokal erstellen")
                }
            }
            .navigationDestination(for: PeeID.self) { peeID in
                LocalPeeDetailView(peeID: peeID)
            }
            .sheet(isPresented: $showCreate) {
                CreatePeeView(application: application) { creationSucceeded = true }
            }
            .confirmationDialog(
                "Pee lokal widerrufen?",
                isPresented: $showRevokeDialog,
                titleVisibility: .visible,
                presenting: pendingRevoke
            ) { peeID in
                Button("Lokal widerrufen", role: .destructive) {
                    do {
                        try application.revoke(peeID)
                    } catch {
                        revokeFailed = true
                    }
                    pendingRevoke = nil
                }
            } message: { _ in
                Text("Der Pee wird auf diesem Gerät unzugänglich. Eine globale Widerrufsverteilung ist nicht implementiert.")
            }
            .alert("Widerruf nicht bestätigt", isPresented: $revokeFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Der lokale Widerruf konnte nicht bestätigt werden. Bitte lade die Liste erneut.")
            }
            .onAppear { application.refresh() }
        }
    }
}

private struct LocalPeeRow: View {
    let replica: LocalPeeReplica
    let onRevoke: () -> Void

    private var isRevoked: Bool {
        if case .revoked = replica.pee.authorControlState { return true }
        return false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(replica.pee.metadata.title ?? "Pee ohne Titel")
                    .font(.headline)
                Spacer()
                Text(isRevoked ? "Lokal widerrufen" : "Gültigkeit ungeprüft")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text("Erstellt \(replica.pee.metadata.publishedAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(.secondary)

            if !isRevoked {
                HStack {
                    NavigationLink(value: replica.peeID) {
                        Label("Öffnen", systemImage: "eye")
                    }
                    Spacer()
                    Button(role: .destructive, action: onRevoke) {
                        Label("Lokal widerrufen", systemImage: "arrow.uturn.backward.circle")
                    }
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.vertical, 6)
    }
}
