---
applyTo: "backend/**"
---

# Backend

- Dieser Bereich enthält eine technische Go-Foundation mit Health-/Readiness-Endpunkten, PostgreSQL-Anbindung und PostGIS-Migration. Datenbank- und Containerbetrieb sind noch nicht praktisch validiert; fachliche Backend-Dienste existieren nicht.
- ADR-035 – Backend-Technologie und Infrastrukturstrategie beachten: Go, PostgreSQL/PostGIS, modularer Monolith, REST/JSON und OpenAPI sind akzeptiert. Nur der technische API-Vertrag ist vorhanden; fachliche API-Verträge und nicht entschiedene Betriebsdetails bleiben offen.
- Das Backend ist keine dauerhafte oder temporäre Pee-Inhaltsdatenbank; Metadaten minimieren und schützen. Die akzeptierten Grundlagen und ADR-029 in `docs/ARCHITECTURE_BASELINE.md` beachten.
- Zugangsdaten, produktive Konfiguration und Deployment-Einstellungen nicht ohne Auftrag anlegen oder verändern.
