# GitHub Copilot – Placessenger

Vor jeder Entwicklungsaufgabe zuerst [`AGENTS.md`](../AGENTS.md), [`docs/PROJECT_STATUS.md`](../docs/PROJECT_STATUS.md) und [`docs/PRODUCT_VISION.md`](../docs/PRODUCT_VISION.md) lesen. Für den konkreten Auftrag außerdem [`docs/ARCHITECTURE_BASELINE.md`](../docs/ARCHITECTURE_BASELINE.md), relevante Architektur- und Sicherheitsdokumentation, den ADR-Index und aufgabenrelevante akzeptierte ADRs sowie [`docs/OPEN_DECISIONS.md`](../docs/OPEN_DECISIONS.md) prüfen.

Akzeptierte Entscheidungen sind verbindlich; offene Technologien sind nicht beschlossen. Implementiert, simuliert, geplant und nur berichtet müssen klar getrennt bleiben. Nur den beauftragten Umfang ändern und die Placessenger-Produktphilosophie berücksichtigen.

Xcode-Projektdateien und Deployment-Konfiguration sind besonders geschützt: Dateiformat erhalten, unnötige Änderungen vermeiden und nach jeder beauftragten Projektkonfigurationsänderung unmittelbar `xcodebuild -list` sowie die betroffene Konfiguration validieren. Benutzeränderungen, Signing, Bundle-ID, Provisioning, Xcode Cloud, App-Icons, Gerätefamilien, Versionen und Export Compliance nicht ohne Auftrag verändern.

Änderungen, tatsächlich ausgeführte Tests/Builds und verbleibende Risiken dokumentieren. Keine nicht ausgeführten Prüfungen behaupten. Vollständige Regeln stehen in `AGENTS.md`.
