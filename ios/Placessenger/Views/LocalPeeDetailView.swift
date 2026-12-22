import SwiftUI

struct LocalPeeDetailView: View {
    @Environment(LocalPeeApplication.self) private var application
    @Environment(\.dismiss) private var dismiss
    let peeID: PeeID

    @State private var pee: Pee?
    @State private var unavailableMessage: String?

    var body: some View {
        Group {
            if let pee {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Label("Lokaler Test-Pee · Gültigkeit ungeprüft", systemImage: "externaldrive")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        if let title = pee.metadata.title {
                            Text(title)
                                .font(.largeTitle.bold())
                        }
                        Text(pee.content.text)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("Lokal erstellt \(pee.metadata.publishedAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("Nicht global veröffentlicht. Es gibt keinen Gültigkeitsnachweis oder Author KeepAlive.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                }
            } else if let unavailableMessage {
                ContentUnavailableView(
                    "Pee nicht verfügbar",
                    systemImage: "exclamationmark.circle",
                    description: Text(unavailableMessage)
                )
            } else {
                ProgressView("Lokaler Pee wird geladen …")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Schließen") { dismiss() }
            }
        }
        .onAppear { load() }
        .onChange(of: application.ownReplicas) { _, _ in load() }
    }

    private func load() {
        do {
            pee = try application.read(peeID)
            unavailableMessage = nil
        } catch LocalPeeApplicationError.revoked {
            pee = nil
            unavailableMessage = "Dieser Pee wurde lokal widerrufen."
        } catch {
            pee = nil
            unavailableMessage = "Der lokale Pee konnte nicht geladen werden."
        }
    }
}
