# Repository-Struktur

Placessenger verwendet das in [ADR-031](adr/ADR-031-monorepo-development-environment.md) beschlossene Monorepo. Implementiert, simuliert und geplant sind getrennt zu betrachten; der aktuelle Stand steht in [PROJECT_STATUS.md](PROJECT_STATUS.md).

| Bereich | Verantwortung und Stand |
|---|---|
| `ios/` | Nativer iOS-Testprototyp mit Swift und SwiftUI; Xcode-Projekt `ios/Placessenger.xcodeproj` und Quellen `ios/Placessenger/`. |
| `android/` | Platzhalter für die zukünftige native Kotlin-App; noch kein Anwendungsprojekt. |
| `backend/` | Go-Foundation mit technischen Endpunkten, Datenbankadapter, PostGIS-Migration und OpenAPI; noch keine fachlichen Dienste. |
| `infra/` | Compose-Konfiguration für private Backend-Tests und Synology-Anleitung; Containerbetrieb und Deployment noch nicht validiert. |
| `scripts/` | Kleine gemeinsame Hilfen; `update_roadmap.py` erzeugt die Roadmap-Grafik und aktualisiert markierte Textübersichten. |
| `docs/` | Gemeinsame Produkt-, Architektur-, Sicherheits- und Entwicklungsdokumentation einschließlich ADRs. |
| `.github/` | Gemeinsame Copilot-Anweisungen und pfadspezifische Regeln. |
| `.vscode/` | Gemeinsame VS-Code-Aufgaben und optionale Erweiterungsempfehlungen. |
| `AGENTS.md` | Übergreifende Arbeits- und Schutzregeln. |

Der Repository-Stamm und die Git-Historie bleiben erhalten. Entwicklungsabläufe und iOS-Buildbefehle stehen in [DEVELOPMENT.md](DEVELOPMENT.md); fachliche Grundlagen und offene Fragen in [ARCHITECTURE_BASELINE.md](ARCHITECTURE_BASELINE.md) und [OPEN_DECISIONS.md](OPEN_DECISIONS.md).
