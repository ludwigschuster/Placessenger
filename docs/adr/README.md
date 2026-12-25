# ADR-Index

ADRs halten Architekturentscheidungen nachvollziehbar fest. Historische Beschlüsse unten sind **sinngemäß aus der bisherigen Planung rekonstruiert**, nicht wortgetreue Protokolle; unbekannte Begründungsdetails werden nicht erfunden. Accepted ist fachlicher Beschluss, nicht Implementierungsstatus. Der maßgebliche zusammenhängende Überblick steht in [`../ARCHITECTURE_BASELINE.md`](../ARCHITECTURE_BASELINE.md).

| ID | Titel | Status | Dokument |
|---|---|---|---|
| ADR-001 | Projektname | Accepted | [001](ADR-001-project-name.md) |
| ADR-002 | Zielplattformen | Accepted | [002](ADR-002-target-platforms.md) |
| ADR-003 | Ortsgebundene Kommunikation | Accepted | [003](ADR-003-location-based-messaging.md) |
| ADR-004 | Dezentrale Inhaltspeicherung | Accepted | [004](ADR-004-decentralized-content-storage.md) |
| ADR-005 | Zentrales Metadatenverzeichnis | Accepted | [005](ADR-005-central-metadata-directory.md) |
| ADR-006 | Bewusster Inhaltsabruf | Accepted | [006](ADR-006-intentional-content-retrieval.md) |
| ADR-007 | Soziale Vernetzung | Accepted | [007](ADR-007-social-connections.md) |
| ADR-008 | Standortbasierte Benachrichtigungen | Accepted (konzeptionell) | [008](ADR-008-location-notifications.md) |
| ADR-009 | Ende-zu-Ende-Verschlüsselung | Proposed | [009](ADR-009-end-to-end-encryption.md) |
| ADR-010 | Übertragungsprotokoll | Open | [010](ADR-010-transport-protocol.md) |
| ADR-011 | Mobile Implementierungstechnologie | Historisch Open; durch ADR-031 teilweise konkretisiert | [011](ADR-011-mobile-technology.md) |
| ADR-012 | Backend-Technologie | Historisch Open; durch ADR-035 teilweise konkretisiert | [012](ADR-012-backend-technology.md) |
| ADR-013 | Dezentrale Replikation | Accepted | [013](ADR-013-decentralized-replication.md) |
| ADR-014 | Abruf von anderen Endgeräten | Accepted | [014](ADR-014-peer-content-retrieval.md) |
| ADR-015 | Globaler Kill Switch / Widerruf | Accepted | [015](ADR-015-revocation.md) |
| ADR-016 | Zentrale Gültigkeitsverwaltung | Accepted | [016](ADR-016-central-validity-management.md) |
| ADR-017 | Synchronisierte Löschung lokaler Kopien | Accepted | [017](ADR-017-synchronized-local-deletion.md) |
| ADR-029 | Passive Replikation | Accepted, verbindlich | [029](ADR-029-passive-replication.md) |
| ADR-030 / Product Principle 001 | Real Life | Inhalt Accepted; ID war Vorschlag | [030](ADR-030-real-life-principle.md) |
| ADR-031 | Monorepo und native Entwicklungsumgebung | Accepted | [031](ADR-031-monorepo-development-environment.md) |
| ADR-032 | Pee Domain Model | Accepted | [032](ADR-032-pee-domain-model.md) |
| ADR-033 | Standortfix-Qualität bei Pee-Erstellung | Accepted, vorläufig zu validieren | [033](ADR-033-pee-location-fix-policy.md) |
| ADR-034 | Lokale Persistenz und Backup-Verhalten | Accepted | [034](ADR-034-local-pee-persistence-and-backup.md) |
| ADR-035 | Backend-Technologie und Infrastrukturstrategie | Accepted | [035](ADR-035-backend-technology-and-infrastructure.md) |
| ADR-036 | Open Source und Lizenzierung | Accepted | [036](ADR-036-open-source-licensing.md) |
| ADR-037 | Freiwillige Unterstützung und kosmetische Anerkennung | Accepted | [037](ADR-037-support-model-and-cosmetics.md) |
| ADR-038 | Aggregierte Statistik der Profilgestaltung | Accepted | [038](ADR-038-profile-design-statistics.md) |
| ADR-039 | Räumliche Discovery und ausstehende Abrufe | Accepted | [039](ADR-039-spatial-discovery-and-pending-downloads.md) |
| ADR-040 | Beziehungen, Öffentlichkeit und beidseitige Blockierung | Accepted | [040](ADR-040-social-relations-and-blocking.md) |
| ADR-041 | Autorenlebenszeichen, Gültigkeit und Offline-Prüfung | Accepted | [041](ADR-041-authorship-validity-and-offline.md) |
| ADR-042 | Unterhaltungen, Antwort-Pees, Reaktionen und Aktivität | Accepted | [042](ADR-042-conversations-reactions-and-activity.md) |
| ADR-043 | Erste vernetzte iOS-Nutzungsversion | Accepted | [043](ADR-043-first-ios-connected-version.md) |

## Historische Lücken

ADR-020, ADR-022 und ADR-023 sind als Accepted bekannt; Titel und Inhalte sind im Übergabestand nicht sicher rekonstruierbar. Konkrete Fristen im Zusammenhang mit ADR-028 sind offen. Die ursprüngliche Zuordnung zusätzlicher akzeptierter Grundlagen zu ADR-018 bis ADR-028 ist unvollständig. Keine fehlenden Nummern oder Inhalte werden hier erfunden; siehe `../ARCHITECTURE_BASELINE.md`. Ergänzung erfordert Rückfrage beim Projektinhaber.

## Format und Status

Jede ADR sollte ID, Titel, Status (Proposed, Accepted, Open, Superseded, Deprecated oder Rejected), Kontext, Entscheidung/Vorschlag, Begründung, Konsequenzen, offene Fragen, verwandte ADRs und Herkunft/Rekonstruktionsstatus enthalten. Neue historische IDs nicht eigenmächtig vergeben. Vorschläge ohne sichere historische Zuordnung vorerst in `../OPEN_DECISIONS.md` oder als Proposed ohne vorgetäuschte Historie führen.
