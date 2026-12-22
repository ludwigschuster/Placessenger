# Roadmap

Hier sammle ich, was für Placessenger bereits entstanden ist und was noch folgen könnte. Die Reihenfolge und Versionsnummern stehen nicht fest. Ob P2P, mobile Hintergrundkommunikation und die Zusammenarbeit zwischen den Plattformen wie geplant funktionieren, muss früh geprüft werden. Die beschlossenen technischen Grundlagen und offenen Entscheidungen gelten weiterhin.

0. **Grundlagen** – Repository, Dokumentation und Hinweise für KI-Agenten, UI-Prototyp, Xcode Cloud und TestFlight. Die Angaben zu den beiden letzten Abläufen stammen teilweise vom Entwickler und sind anhand des Repositorys nicht vollständig überprüft.
1. **Lokale Pees** – fachliche Modelle, dauerhafte Speicherung, Repository-Abstraktion, Pees erstellen, lesen und verwalten, lokaler Widerruf und automatisierte Tests. iOS-Persistenz und Backup-Ausschluss sind durch ADR-034 entschieden und implementiert; Oberfläche und Standortdienst sind in den lokalen Ablauf integriert.
2. **Standort** – echte Standortbestimmung und Berechtigungen, ortsbezogene Entdeckung, Distanzberechnung und geografische Zuordnung von Pees.
3. **Identität und Sicherheit** – Identitätsmodell, kryptografische Identität und Schlüsselverwaltung, Signaturen, Sicherheitsarchitektur und erneute Export-Compliance-Prüfung.
4. **Gerätewechsel** – spätere bewusste und autorisierte direkte Übertragung lokaler Pee-Daten. Bei Geräteverlust oder Deinstallation können bis dahin lokal gespeicherte Pees verloren gehen; das ist gemäß ADR-034 ausdrücklich akzeptiert. Verschlüsselung und konkrete Übertragungsautorisierung müssen vorher entschieden sein.
5. **Backend und Peer-Verzeichnis** – minimale Metadatenverwaltung, zentrales Peer-Verzeichnis, Discovery und Verwaltungsfunktionen.
6. **Verbindung zwischen Geräten** – Verbindungsaufbau, geschützte Kommunikation, bewusster Inhaltsabruf, dezentrale Bereitstellung und passive Replikation.
7. **Kontrolle über eigene Pees** – Author KeepAlive, Kill Switch, Gültigkeitsnachweise, synchronisierter Widerruf, Löschung ungültiger lokaler Kopien und Offline-Verhalten.
8. **Plattformen verbinden** – Android, Interoperabilität und kompatible Protokolle und Datenformate.
9. **Öffentliche Beta** – Sicherheits- und Datenschutztests, Moderation und Missbrauchsprävention, Stabilität, Performance, Energieverbrauch und Tests mit externen Personen.
10. **Öffentliche Veröffentlichung** – Store-Veröffentlichung, Betrieb, Wartung und Monitoring.

P2P und die Plattformen können auch früher in kleinen Experimenten untersucht werden, ohne produktive Kommunikationsfunktionen vorwegzunehmen. ADR-029 verbietet ungefragte vollständige Hintergrundreplikation fremder Pees.

## Erreichter iOS-Meilenstein

Am 22. Dezember 2026 habe ich auf einem iPhone die Live-Karte ausprobiert und einen lokalen Pee erstellt. Er wurde korrekt angezeigt und war nach vollständigem Beenden und erneutem Start der App noch da. Damit ist der grundlegende lokale Ablauf erstmals praktisch bestätigt. Zuvor bestanden 56 automatisierte Tests auf dem macOS-Testhost; das ist eine andere Prüfung als der manuelle Test auf dem iPhone.

Noch offen sind unter anderem gezielte iPhone-Tests der Standortqualität und von Berechtigungsänderungen, Fehler- und Widerrufsszenarien sowie tatsächlichen Backup- und Restore-Vorgängen. Der Gerätetest belegt nicht, dass Xcode Cloud und TestFlight nach der Projektverschiebung funktionieren. Details stehen im [Projektstatus](PROJECT_STATUS.md).
