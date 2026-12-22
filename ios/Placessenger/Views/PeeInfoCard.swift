import SwiftUI

/// Kleine Informationskarte nach dem Antippen eines Markers. Der Inhalt bleibt bis zum bewussten Öffnen verborgen.
struct PeeInfoCard: View {
    let pee: PeePreview
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                AvatarView(name: pee.authorName, size: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(pee.authorName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let title = pee.title {
                        Text(title)
                            .font(.title3.bold())
                    }
                }

                Spacer(minLength: 8)

                StatusBadge(status: pee.status())
            }

            Label(pee.locationName, systemImage: "mappin.and.ellipse")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Demo: Den Inhalt siehst du erst, wenn du den Pee bewusst öffnest.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Button {
                onOpen()
            } label: {
                Label("Pee öffnen", systemImage: "envelope.open")
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    PeeInfoCard(pee: MockData.seedPees()[0]) {}
}
