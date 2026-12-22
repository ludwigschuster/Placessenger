import SwiftUI
import MapKit

struct DiscoverView: View {
    @Environment(PeeStore.self) private var store

    @State private var path: [PeePreview] = []
    @State private var cameraPosition: MapCameraPosition = .region(MockData.demoRegion)
    @State private var selectedPee: PeePreview?
    @State private var showCreate = false

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .bottom) {
                Map(position: $cameraPosition) {
                    ForEach(store.pees.filter { $0.status() == .gueltig }) { pee in
                        Annotation(pee.title ?? "Ohne Titel", coordinate: pee.coordinate, anchor: .bottom) {
                            Button {
                                selectedPee = pee
                            } label: {
                                PeeMarker(isOwn: pee.isOwn)
                            }
                            .buttonStyle(.plain)
                        }
                        .annotationTitles(.hidden)
                    }
                }
                .mapStyle(.standard)
                .ignoresSafeArea(edges: .bottom)

                Button {
                    showCreate = true
                } label: {
                    Label("Pee hinterlassen", systemImage: "plus")
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 48)
                .padding(.bottom, 16)
            }
            .safeAreaInset(edge: .top) {
                Text("Demo-Karte · \(MockData.demoLocationName)")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.top, 4)
            }
            .navigationTitle("Entdecken")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: PeePreview.self) { pee in
                PeeDetailView(peeID: pee.id)
            }
            .sheet(item: $selectedPee) { pee in
                PeeInfoCard(pee: pee) {
                    selectedPee = nil
                    path.append(pee)
                }
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showCreate) {
                CreatePeeView()
            }
        }
    }
}

#Preview {
    DiscoverView()
        .environment(PeeStore())
}
