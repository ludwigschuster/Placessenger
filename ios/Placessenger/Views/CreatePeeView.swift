import SwiftUI

struct CreatePeeView: View {
    @Environment(\.dismiss) private var dismiss
    private let application: LocalPeeApplication
    private let onSaved: () -> Void
    @State private var model: PeeEditorModel
    @State private var operation: Task<Void, Never>?

    init(application: LocalPeeApplication, onSaved: @escaping () -> Void) {
        self.application = application
        self.onSaved = onSaved
        _model = State(initialValue: PeeEditorModel(
            application: application,
            location: LocationFixService(provider: CoreLocationFixProvider())
        ))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Titel (optional)") {
                    TextField("Ein kurzer Titel", text: $model.title)
                        .disabled(model.isBusy || model.phase == .saved || application.pendingPeeID != nil)
                }

                Section("Nachricht") {
                    TextField("Was möchtest du hinterlassen?", text: $model.message, axis: .vertical)
                        .lineLimit(4...10)
                        .disabled(model.isBusy || model.phase == .saved || application.pendingPeeID != nil)
                }

                Section {
                    Label("Der Standort wird beim Erstellen ermittelt.", systemImage: "location")
                    Label("Bild, Audio und Video sind noch nicht verfügbar.", systemImage: "photo")
                        .foregroundStyle(.secondary)
                }

                Section {
                    Label("Nur lokaler Testbetrieb", systemImage: "externaldrive")
                    Text("Nur nicht vertrauliche Testinhalte verwenden. Die Daten sind nicht gerätegebunden verschlüsselt, werden nicht global veröffentlicht und ihre Gültigkeit wird nicht geprüft.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if let failure = model.failure {
                    Section {
                        Text(message(for: failure))
                            .foregroundStyle(.red)
                    }
                } else if application.pendingPeeID != nil {
                    Section {
                        Text("Eine frühere Speicherung ist noch nicht bestätigt. Bitte prüfe sie, bevor du einen neuen Pee erstellst.")
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    switch model.phase {
                    case .editing:
                        Button {
                            operation = Task { await model.submit() }
                        } label: {
                            Label(
                                application.pendingPeeID == nil ? "Pee lokal speichern" : "Speicherung prüfen",
                                systemImage: "pawprint.fill"
                            )
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(
                            application.pendingPeeID == nil &&
                            model.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        )
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                    case .locating:
                        ProgressView("Standort wird ermittelt …")
                        Button("Standortermittlung abbrechen") { operation?.cancel() }
                    case .saving:
                        ProgressView("Pee wird lokal gespeichert …")
                    case .saved:
                        Label("Pee lokal gespeichert", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(Brand.forest)
                        Button("Fertig") { dismiss() }
                    }
                }
            }
            .navigationTitle("Pee lokal erstellen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }
                        .disabled(model.isBusy)
                }
            }
            .interactiveDismissDisabled(model.isBusy)
            .onAppear { application.refresh() }
            .onChange(of: model.phase) { _, phase in
                if phase == .saved {
                    onSaved()
                    dismiss()
                }
            }
            .onDisappear { operation?.cancel() }
        }
    }

    private func message(for failure: PeeEditorFailure) -> String {
        switch failure {
        case .emptyText:
            "Bitte gib eine Nachricht ein."
        case .identityOrStorage:
            "Der lokale Speicher oder die Testidentität ist nicht verfügbar. Bitte versuche es erneut."
        case .unconfirmedSave:
            "Die Speicherung konnte nicht bestätigt werden. Der Pee wurde möglicherweise bereits gespeichert. Versuche es erneut, um dies zu prüfen."
        case .location(let error):
            switch error {
            case .permissionDenied:
                "Der Standortzugriff ist verweigert. Erlaube ihn in den Einstellungen und versuche es erneut."
            case .permissionRestricted:
                "Der Standortzugriff ist eingeschränkt."
            case .authorizationNotGranted:
                "Die Standortberechtigung wurde noch nicht erteilt."
            case .reducedAccuracy:
                "Für das Erstellen ist der genaue Standort erforderlich. Aktiviere ihn in den Einstellungen."
            case .locationServicesDisabled:
                "Die Ortungsdienste sind deaktiviert."
            case .insufficientAccuracy:
                "Der Standort war nicht genau genug. Bitte versuche es erneut."
            case .staleFix:
                "Der Standort war nicht aktuell genug. Bitte versuche es erneut."
            case .invalidMeasurement:
                "Die Standortmessung war ungültig. Bitte versuche es erneut."
            case .timedOut:
                "Es konnte rechtzeitig kein geeigneter Standort ermittelt werden. Bitte versuche es erneut."
            case .cancelled:
                "Die Standortermittlung wurde abgebrochen. Deine Eingaben bleiben erhalten."
            case .requestAlreadyInProgress:
                "Eine Standortanfrage läuft bereits. Bitte versuche es erneut."
            case .technicalFailure:
                "Die Standortermittlung ist fehlgeschlagen. Bitte versuche es erneut."
            }
        }
    }
}
