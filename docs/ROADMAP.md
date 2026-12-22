# Vorläufige Roadmap

Dies ist ein **Planungsvorschlag**, keine zugesagte Reihenfolge oder Versionsnummerierung. Machbarkeit von P2P, mobiler Hintergrundkommunikation und plattformübergreifender Interoperabilität früh prüfen. Alle technischen Details bleiben den akzeptierten Grundlagen und offenen Entscheidungen untergeordnet.

0. **Development Foundation** – Repository/Dokumentation/Agentenregeln, UI-Prototyp, Xcode Cloud, TestFlight (letztere Abläufe teilweise durch den Projektinhaber berichtet; nicht vollständig aus Repository verifiziert).
1. **Local Core** – fachliche Modelle, persistente Speicherung, Repository-Abstraktion, Pees erstellen/lesen/verwalten, lokaler Widerruf, automatisierte Tests. iOS-Persistenz und Backup-Ausschluss sind durch ADR-034 entschieden und implementiert; UI und Standortdienst sind in den lokalen Ablauf integriert.
2. **Location Awareness** – echte Standortbestimmung und Berechtigungen, standortbezogene Entdeckung, Distanzberechnung, geografische Pee-Zuordnung.
3. **Identity & Security** – Identitätsmodell, kryptografische Identität und Schlüsselverwaltung, Signaturen, Sicherheitsarchitektur, erneute Export-Compliance-Prüfung.
4. **Device Migration** – wichtiger späterer Meilenstein für eine bewusste und autorisierte direkte Übertragung lokaler Pee-Daten. Geräteverlust oder Deinstallation kann bis dahin lokal gespeicherte Pees kosten; das ist gemäß ADR-034 ausdrücklich akzeptiert. Verschlüsselung und konkrete Übertragungsautorisierung müssen vorher entschieden sein.
5. **Peer Directory & Backend** – minimale Metadatenverwaltung, zentrales Peer-Verzeichnis, Discovery und Verwaltungsfunktionen.
6. **Peer-to-Peer Communication** – Verbindungsaufbau, geschützte Kommunikation, bewusster Inhaltsabruf, dezentrale Bereitstellung und passive Replikation.
7. **Data Sovereignty** – Author KeepAlive, Kill Switch, Gültigkeitsnachweise, synchronisierter Widerruf, Löschung ungültiger lokaler Kopien, Offline-Verhalten.
8. **Cross-Platform** – Android, Interoperabilität und kompatible Protokolle/Datenformate.
9. **Public Beta** – Sicherheits- und Datenschutztests, Moderation/Missbrauchsprävention, Stabilität, Performance, Energieverbrauch und externe Tester.
10. **Public Release** – Store-Veröffentlichung, Betrieb, Wartung und Monitoring.

P2P- und Plattformmachbarkeit kann als Research/Spike früher stattfinden, ohne produktive Kommunikationsfunktionen vorwegzunehmen. ADR-029 verbietet ungefragte vollständige Hintergrundreplikation fremder Inhalte.

## Erreichter iOS-Meilenstein

Am 22. Dezember 2026 bestätigte der Projektinhaber auf einem realen iPhone manuell die Live-Karte sowie die Erstellung und korrekte Anzeige eines lokalen Pee und dessen Erhalt nach vollständigem Beenden und erneutem App-Start. Damit ist der grundlegende lokale Ablauf erstmals praktisch bestätigt. Zuvor bestanden 56 automatisierte Tests auf dem macOS-Testhost; diese sind von der manuellen Geräteprüfung zu unterscheiden.

Weiter offen sind unter anderem gezielte iPhone-Prüfungen der Standortqualität und Berechtigungsänderungen, von Fehler- und Widerrufsszenarien sowie tatsächlicher Backup-/Restore-Vorgänge. Xcode-Cloud- und TestFlight-Abläufe nach der Projektverschiebung sind nicht durch diesen Gerätetest nachgewiesen. Details stehen im [Projektstatus](PROJECT_STATUS.md).
