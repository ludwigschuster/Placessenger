import SwiftUI

struct MyPeesView: View {
    @Environment(PeeStore.self) private var store

    @State private var path: [Pee] = []
    @State private var showCreate = false
    @State private var pendingRevoke: Pee?
    @State private var showRevokeDialog = false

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
            .navigationTitle("Meine Pees")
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
            .navigationDestination(for: Pee.self) { pee in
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
                    withAnimation(.snappy) {
                        store.revokePee(withID: pee.id)
                    }
                }
            } message: { _ in
                Text("Der Inhalt kann danach nicht mehr geöffnet werden.")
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
    let pee: Pee
    let onOpen: () -> Void
    let onRevoke: () -> Void

    var body: some View {
        let status = pee.status()

        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(pee.title)
                    .font(.headline)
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
