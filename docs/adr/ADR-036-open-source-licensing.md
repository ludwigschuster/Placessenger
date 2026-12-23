# ADR-036 – Open Source und Lizenzierung

- **Status:** Accepted (Beschlossen)
- **Entscheidungsdatum:** 22. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ausdrücklicher Beschluss des Projektinhabers.

## Kontext

Placessenger ist ein persönliches Projekt in einer frühen Entwicklungsphase. Ein lokaler nativer iOS-Prototyp funktioniert; der Projektinhaber berichtet außerdem von ersten erfolgreichen praktischen TestFlight-Tests. Die Backend-Foundation ist implementiert, ihre Container- und Datenbankvalidierung steht aus. Android ist noch nicht implementiert.

Menschen sollen nachvollziehen können, wie die Anwendung Nachrichten, Standortinformationen und Metadaten behandelt. Transparenz unterstützt unabhängige Prüfung und Vertrauen, beweist aber weder Sicherheit noch, dass ein betriebenes Backend dem veröffentlichten Quellcode entspricht. Die Produktphilosophie und die bisherigen Architekturentscheidungen bleiben unverändert.

## Entscheidung

Placessenger soll als Open-Source-Projekt unter der GNU Affero General Public License Version 3, ausschließlich dieser Version (`AGPL-3.0-only`), entwickelt werden. Die Entscheidung gilt grundsätzlich für den eigenen Projektcode im gesamten Monorepo, soweit die erforderlichen Rechte bestehen. Die Veröffentlichung von iOS, Android, Backend, Infrastruktur, Dokumentation und Historie ist vorgesehen, setzt aber die Prüfung von Schutzbedarf und Rechten Dritter voraus.

Der unveränderte offizielle Lizenztext ist in [`LICENSE`](../../LICENSE) zur Freigabe vorbereitet. Die Entscheidung erteilt keine Rechte an Bestandteilen Dritter, für die solche Rechte nicht vorliegen, und behauptet keine ausschließliche Urheberschaft. Vorhandene Drittanbieterhinweise und deren Lizenzbedingungen bleiben bestehen.

Das Entscheidungsdatum ist der 22. Dezember 2026. Die Lizenzdatei wurde am 22. Dezember 2026 auf einem noch nicht freigegebenen Arbeitsbranch vorbereitet; die tatsächliche Lizenzierung beziehungsweise Weitergabe ist davon zu unterscheiden. Ein Datum für die öffentliche Freigabe steht nicht fest. Für frühere Entwicklungsstände wird keine rückwirkende öffentliche Verfügbarkeit oder frühere AGPL-Lizenzierung behauptet.

## Konsequenzen

- Lizenzpflichten bei Verbreitung und bei relevanter Netzwerknutzung müssen für den konkreten Fall geprüft und erfüllt werden; die AGPL ist keine Datenschutzerklärung oder Sicherheitsgarantie.
- Neue Abhängigkeiten und übernommene Inhalte sind vor Aufnahme auf Herkunft, Rechte, Lizenzkompatibilität und erforderliche Hinweise zu prüfen. Rechte an Grafiken, Marken und KI-unterstützt erstellten Bestandteilen sind gesondert zu klären. Der vorläufige Bestand steht in [`THIRD_PARTY_NOTICES.md`](../../THIRD_PARTY_NOTICES.md).
- Lizenzänderungen, zusätzliche Erlaubnisse oder Doppellizenzierung benötigen eine eigene Freigabe und gegebenenfalls die Zustimmung weiterer Rechteinhaber. Sie werden hier nicht eingeführt.
- Geheimnisse, personenbezogene Testdaten und private Infrastrukturinformationen dürfen nicht in künftige Commits gelangen. Bereits erreichbare Historie und externe Artefakte sind vor Veröffentlichung zu prüfen.

## Offene Fragen und Freigabevoraussetzungen

Die Vereinbarkeit mit Apple App Store, TestFlight und Google Play ist für den konkreten Vertriebsweg rechtlich und technisch zu prüfen. Insbesondere sind zusätzliche Erlaubnisse nach Abschnitt 7 eine mögliche, nicht beschlossene Option und können nur von den jeweiligen Rechteinhabern für ihre Beiträge erteilt werden. Weitere Optionen sind ein geeigneter anderer Vertriebsweg oder eine separat freizugebende andere Lizenzierung; keine Option ist hier beschlossen. Siehe [`OPEN_SOURCE_READINESS.md`](../OPEN_SOURCE_READINESS.md).

Am 24. Dezember 2026 bestätigte der Projektinhaber, dass seine persönlichen Freigaben und die verbleibenden manuellen Prüfungen zur öffentlichen Freigabe abgeschlossen sind. Die Angaben wurden nicht unabhängig rechtlich oder durch Einsicht in sämtliche externen Einstellungen verifiziert. Der Readiness-Check ist keine Freigabe zur Änderung der Repository-Sichtbarkeit; diese erfolgt nur durch den Projektinhaber.
