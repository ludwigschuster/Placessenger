# Drittanbieter – vorläufiger Lizenzbestand

Dieser Bestand dient der Vorbereitung; er ersetzt weder vollständige Lizenztexte und Copyright-Hinweise bei einer konkreten Weitergabe noch eine rechtliche Prüfung. Abhängigkeiten werden nicht durch die Projektlizenz umlizenziert. Maßgeblich sind die Lizenz- und Hinweisdateien der jeweils verwendeten Version sowie alle zusätzlich verwendeten Bestandteile.

## Go-Backend

Die folgenden sechs Module wurden am 22. Dezember 2026 anhand des lokalen Modul-Caches und des von `go list -deps` ermittelten Backend-Abhängigkeitsgraphs erfasst:

| Modul | Version | Lizenz laut lokalem Cache | Lizenzdatei |
|---|---|---|---|
| `github.com/jackc/pgx/v5` | `v5.13.0` | MIT | [LICENSE](https://github.com/jackc/pgx/blob/v5.13.0/LICENSE) |
| `github.com/jackc/pgpassfile` | `v1.0.0` | MIT | [LICENSE](https://github.com/jackc/pgpassfile/blob/v1.0.0/LICENSE) |
| `github.com/jackc/pgservicefile` | `v0.0.0-20240606120523-5a60cdf6a761` | MIT | [LICENSE](https://github.com/jackc/pgservicefile/blob/5a60cdf6a761/LICENSE) |
| `github.com/jackc/puddle/v2` | `v2.2.3` | MIT | [LICENSE](https://github.com/jackc/puddle/blob/v2.2.3/LICENSE) |
| `golang.org/x/sync` | `v0.22.0` | BSD-3-Clause | [LICENSE](https://github.com/golang/sync/blob/v0.22.0/LICENSE), [PATENTS](https://github.com/golang/sync/blob/v0.22.0/PATENTS) |
| `golang.org/x/text` | `v0.41.0` | BSD-3-Clause | [LICENSE](https://github.com/golang/text/blob/v0.41.0/LICENSE), [PATENTS](https://github.com/golang/text/blob/v0.41.0/PATENTS) |

Die vier MIT-Dateien nennen Jack Christensen; die BSD-Dateien nennen The Go Authors. MIT und BSD-3-Clause gelten grundsätzlich als mit der AGPLv3 vereinbare freizügige Lizenzen; Copyright-, Lizenz- und gegebenenfalls weitere Hinweise müssen bei der jeweiligen Weitergabe vollständig erhalten bleiben. Diese Übersicht allein ist kein vollständiges Notice-Paket für Binärdateien oder Container. Die Referenzlinks wurden nicht einzeln auf Erreichbarkeit geprüft.

Auch `go list -deps -test` ergab für die vorhandenen Pakete dieselben sechs externen Module. `go list -m -json all` konnte offline dennoch nicht den vollständigen Modulgraphen auflösen; weitere Werkzeug- und Distributionsabhängigkeiten sind damit nicht abgedeckt. Vor einer Distribution sind der tatsächlich enthaltene Graph, die Go-Toolchain und deren Hinweise sowie mögliche zusätzliche Daten- und Unterverzeichnislizenzen erneut zu prüfen.

## Plattformen, Container und Assets

Das vorhandene Swift-Package deklariert keine externen Swift-Pakete. Apple-Frameworks und -Dienste sowie die jeweiligen Apple-Bedingungen bleiben davon getrennt. Für die verwendeten Container-Basisimages und ihre enthaltenen Pakete sind vor Weitergabe die tatsächlich verwendeten Image-Digests, Komponenten und Lizenzhinweise zu erfassen; Tags allein reichen dafür nicht aus.

Am 23. Dezember 2026 bestätigte der Entwickler, dass `AppIcon.png`, `AppIcon-Dark.png`, `AppIcon-Tinted.png` und `WelcomePin.svg` im Rahmen seiner eigenen KI-unterstützten Projektentwicklung entstanden sind und keine wissentlich übernommenen fremden Grafiken enthalten. Das ist eine Herkunftsbestätigung, kein eigenständiger Nachweis uneingeschränkter Nutzungs- oder Unterlizenzierungsrechte und keine Feststellung, ob oder wem urheberrechtliche Schutzrechte zustehen. Am 24. Dezember bestätigte der Entwickler die persönlichen Freigaben und verbleibenden manuellen Prüfungen zur öffentlichen Freigabe als abgeschlossen; eine unabhängige rechtliche Bewertung ist damit nicht behauptet. Die Nutzungsbedingungen verwendeter Werkzeuge und gegebenenfalls betroffene Rechte Dritter bleiben zu berücksichtigen. Markenrechte werden durch diese Übersicht nicht eingeräumt. Bei künftigen Medien, Schriftarten und Bibliotheken gelten deren eigene Rechte und Lizenzbedingungen.
