import SwiftUI

struct CreatePeeView: View {
    @Environment(PeeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var message = ""
    @State private var validity: ValidityOption = .einTag
    @State private var includeImage = false
    @State private var didSave = false
    @State private var showSaveError = false
    @State private var saveError = ""

    private var canSave: Bool {
        !message.trimmed.isEmpty && !didSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Titel (optional)") {
                    TextField("Ein kurzer Titel", text: $title)
                }

                Section("Nachricht") {
                    TextField("Was möchtest du hinterlassen?", text: $message, axis: .vertical)
                        .lineLimit(4...10)
                }

                Section {
                    Label("\(MockData.demoLocationName) (Demo)", systemImage: "mappin.and.ellipse")
                    Text(String(format: "Demo-Koordinaten: %.4f, %.4f", MockData.demoLatitude, MockData.demoLongitude))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } footer: {
                    Text("Es wird weder dein aktueller Standort ermittelt noch dauerhaft gespeichert.")
                }

                Section {
                    Toggle("Bild anhängen", isOn: $includeImage)
                    if includeImage {
                        ImagePlaceholder()
                    }
                } footer: {
                    Text("Bildupload ist noch nicht implementiert. Der Platzhalter zeigt nur die Funktion.")
                }

                Section {
                    Picker("Dauer", selection: $validity) {
                        ForEach(ValidityOption.allCases) { option in
                            Text(option.label).tag(option)
                        }
                    }
                } header: {
                    Text("Gültigkeit (Demo)")
                } footer: {
                    Text("Die Frist ist simuliert und keine freigegebene Produktregel.")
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
            .navigationTitle("Pee erstellen (Demo)")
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
            .alert("Demo-Pee nicht erstellt", isPresented: $showSaveError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(saveError)
            }
        }
    }

    private func save() {
        do {
            try store.addSimulatedOwnPee(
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
        } catch {
            saveError = "Der Demo-Vorgang ist fehlgeschlagen: \(error)"
            showSaveError = true
        }
    }
}

private struct SavedBanner: View {
    var body: some View {
        Label("Demo-Pee erstellt", systemImage: "checkmark.circle.fill")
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
