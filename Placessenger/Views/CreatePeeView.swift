import SwiftUI

struct CreatePeeView: View {
    @Environment(PeeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var message = ""
    @State private var validity: ValidityOption = .einTag
    @State private var includeImage = false
    @State private var didSave = false

    private var canSave: Bool {
        !title.trimmed.isEmpty && !message.trimmed.isEmpty && !didSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Titel") {
                    TextField("Ein kurzer Titel", text: $title)
                }

                Section("Nachricht") {
                    TextField("Was möchtest du hinterlassen?", text: $message, axis: .vertical)
                        .lineLimit(4...10)
                }

                Section("Ort") {
                    Label(MockData.demoLocationName, systemImage: "mappin.and.ellipse")
                    Text(String(format: "Demo-Koordinaten: %.4f, %.4f", MockData.demoLatitude, MockData.demoLongitude))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Toggle("Bild anhängen", isOn: $includeImage)
                    if includeImage {
                        ImagePlaceholder()
                    }
                } footer: {
                    Text("Bildupload ist noch nicht implementiert. Der Platzhalter zeigt nur die Funktion.")
                }

                Section("Gültigkeit") {
                    Picker("Dauer", selection: $validity) {
                        ForEach(ValidityOption.allCases) { option in
                            Text(option.label).tag(option)
                        }
                    }
                }

                Section {
                    Button {
                        save()
                    } label: {
                        Label("Pee hinterlassen", systemImage: "pawprint.fill")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!canSave)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
            }
            .navigationTitle("Pee erstellen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
            }
            .overlay {
                if didSave {
                    SavedBanner()
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                }
            }
            .animation(.snappy, value: didSave)
        }
    }

    private func save() {
        store.addOwnPee(
            title: title.trimmed,
            message: message.trimmed,
            validity: validity,
            hasImagePlaceholder: includeImage
        )
        didSave = true

        Task {
            try? await Task.sleep(for: .milliseconds(1_200))
            dismiss()
        }
    }
}

private struct SavedBanner: View {
    var body: some View {
        Label("Pee hinterlassen", systemImage: "checkmark.circle.fill")
            .font(.headline)
            .foregroundStyle(Brand.accent)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(Brand.forest, in: Capsule())
            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
    }
}

#Preview {
    CreatePeeView()
        .environment(PeeStore())
}
