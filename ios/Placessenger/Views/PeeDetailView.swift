import SwiftUI

struct PeeDetailView: View {
    @Environment(PeeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let peeID: PeeID
    @State private var isContentLoaded = false

    var body: some View {
        Group {
            if let pee = store.pee(withID: peeID) {
                detail(for: pee)
            } else {
                ContentUnavailableView("Pee nicht gefunden", systemImage: "questionmark.circle")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Schließen") { dismiss() }
            }
        }
        .task {
            // Simuliert den bewussten, rein lokalen Abruf des Inhalts.
            try? await Task.sleep(for: .milliseconds(700))
            withAnimation(.smooth) { isContentLoaded = true }
        }
    }

    @ViewBuilder
    private func detail(for pee: PeePreview) -> some View {
        let status = pee.status()

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header(for: pee, status: status)

                if let title = pee.title {
                    Text(title)
                        .font(.largeTitle.bold())
                        .fixedSize(horizontal: false, vertical: true)
                }

                content(for: pee, status: status)

                Text("Demo: Der Inhalt wird ausschließlich lokal angezeigt. Es findet keine Netzwerkkommunikation statt.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
    }

    private func header(for pee: PeePreview, status: PeeStatus) -> some View {
        HStack(alignment: .top, spacing: 12) {
            AvatarView(name: pee.authorName, size: 52)

            VStack(alignment: .leading, spacing: 4) {
                Text(pee.authorName)
                    .font(.headline)
                Text("Erstellt \(pee.createdAt.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            StatusBadge(status: status)
        }
    }

    @ViewBuilder
    private func content(for pee: PeePreview, status: PeeStatus) -> some View {
        switch status {
        case .widerrufen:
            ContentUnavailableView(
                "Pee widerrufen",
                systemImage: "xmark.octagon",
                description: Text("Der Autor hat diesen Pee zurückgezogen. Der Inhalt ist nicht mehr abrufbar.")
            )
        case .abgelaufen:
            ContentUnavailableView(
                "Pee abgelaufen",
                systemImage: "clock",
                description: Text("Die Gültigkeitsdauer dieses Pees ist beendet.")
            )
        case .gueltig:
            if isContentLoaded {
                loadedContent(for: pee)
                    .transition(.opacity)
            } else {
                ProgressView("Lokaler Abruf (Demo) …")
                    .frame(maxWidth: .infinity, minHeight: 200)
            }
        }
    }

    private func loadedContent(for pee: PeePreview) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            if pee.hasImagePlaceholder {
                ImagePlaceholder()
            }

            Text(pee.message)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 8) {
                Label(pee.locationName, systemImage: "mappin.and.ellipse")
                    .font(.headline)
                Text(String(format: "Koordinaten (Demo): %.4f, %.4f", pee.latitude, pee.longitude))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label("Gültig bis \(pee.demoValidUntil.formatted(date: .abbreviated, time: .shortened)) (Demo)", systemImage: "clock")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Label("Author KeepAlive: \(pee.authorKeepAlive.label) (Demo)", systemImage: "waveform.path.ecg")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .cardStyle()
        }
    }
}

#Preview {
    NavigationStack {
        PeeDetailView(peeID: MockData.seedPees()[0].id)
    }
    .environment(PeeStore())
}
