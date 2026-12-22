# Repository-Struktur

Placessenger verwendet das in [ADR-031](adr/ADR-031-monorepo-development-environment.md) beschlossene Monorepo. Implementiert, simuliert und geplant sind getrennt zu betrachten; der aktuelle Stand steht in [PROJECT_STATUS.md](PROJECT_STATUS.md).

| Bereich | Verantwortung und Stand |
|---|---|
| `ios/` | Bestehender nativer Swift-/SwiftUI-UI-Prototyp; Xcode-Projekt `ios/Placessenger.xcodeproj` und Quellen `ios/Placessenger/`. |
| `android/` | Platzhalter für die zukünftige native Kotlin-App; noch kein Anwendungsprojekt. |
| `backend/` | Platzhalter für die zukünftigen Metadaten-, Peer-Verzeichnis- und Gültigkeitsdienste; Technologiewahl gemäß ADR-035 akzeptiert, noch nicht implementiert. |
| `infra/` | Platzhalter für zukünftige Infrastruktur und Deployment; Strategie gemäß ADR-035 akzeptiert, noch nicht implementiert. |
| `scripts/` | Platzhalter für gemeinsame Entwicklungsautomatisierung. |
| `docs/` | Gemeinsame Produkt-, Architektur-, Sicherheits- und Entwicklungsdokumentation einschließlich ADRs. |
| `.github/` | Gemeinsame Copilot-Anweisungen und pfadspezifische Regeln. |
| `.vscode/` | Gemeinsame VS-Code-Aufgaben und optionale Erweiterungsempfehlungen. |
| `AGENTS.md` | Übergreifende Arbeits- und Schutzregeln. |

Der Repository-Stamm und die Git-Historie bleiben erhalten. Entwicklungsabläufe und iOS-Buildbefehle stehen in [DEVELOPMENT.md](DEVELOPMENT.md); fachliche Grundlagen und offene Fragen in [ARCHITECTURE_BASELINE.md](ARCHITECTURE_BASELINE.md) und [OPEN_DECISIONS.md](OPEN_DECISIONS.md).
