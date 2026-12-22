import SwiftUI

struct MyPeesView: View {
    @Environment(PeeStore.self) private var store

    @State private var path: [PeePreview] = []
    @State private var showCreate = false
    @State private var pendingRevoke: PeePreview?
    @State private var showRevokeDialog = false
    @State private var showActionError = false
    @State private var actionError = ""

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.ownPees.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(store.ownPees) { pee in
                            MyPeeRow(
                                pee: pee,
                                onOpen: { path.append(pee) },
                                onRevoke: {
                                    pendingRevoke = pee
                                    showRevokeDialog = true
                                }
                            )
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Meine Pees (Demo)")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCreate = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Pee erstellen")
                }
            }
            .navigationDestination(for: PeePreview.self) { pee in
                PeeDetailView(peeID: pee.id)
            }
            .sheet(isPresented: $showCreate) {
                CreatePeeView()
            }
            .confirmationDialog(
                "Pee widerrufen?",
                isPresented: $showRevokeDialog,
                titleVisibility: .visible,
                presenting: pendingRevoke
            ) { pee in
                Button("Pee widerrufen", role: .destructive) {
                    do {
                        try withAnimation(.snappy) {
                            try store.revokePee(withID: pee.id)
                        }
                    } catch {
                        actionError = "Der simulierte Widerruf ist fehlgeschlagen: \(error)"
                        showActionError = true
                    }
                }
            } message: { _ in
                Text("Der Inhalt kann danach nicht mehr geöffnet werden.")
            }
            .alert("Aktion fehlgeschlagen", isPresented: $showActionError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(actionError)
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Noch keine Pees", systemImage: "pawprint")
        } description: {
            Text("Hinterlasse deinen ersten Pee an einem Ort, den du magst.")
        } actions: {
            Button("Pee erstellen") {
                showCreate = true
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 40)
        }
    }
}

private struct MyPeeRow: View {
    let pee: PeePreview
    let onOpen: () -> Void
    let onRevoke: () -> Void

    var body: some View {
        let status = pee.status()

        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                if let title = pee.title {
                    Text(title)
                        .font(.headline)
                }
                Spacer(minLength: 8)
                StatusBadge(status: status)
            }

            Text("Erstellt \(pee.createdAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(.secondary)

            Label("Author KeepAlive: \(pee.authorKeepAlive.label) (Demo)", systemImage: "waveform.path.ecg")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Button(action: onOpen) {
                    Label("Öffnen", systemImage: "eye")
                }
                .disabled(status == .widerrufen)

                Spacer()

                Button(role: .destructive, action: onRevoke) {
                    Label("Pee widerrufen", systemImage: "arrow.uturn.backward.circle")
                }
                .disabled(status == .widerrufen)
            }
            .buttonStyle(.bordered)
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    MyPeesView()
        .environment(PeeStore())
}
