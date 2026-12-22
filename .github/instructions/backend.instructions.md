---
applyTo: "backend/**"
---

# Backend

- Dieser Bereich ist für Metadaten-, Peer-Verzeichnis- und Gültigkeitsverwaltung vorgesehen; ein Backend-Projekt existiert noch nicht.
- ADR-035 – Backend-Technologie und Infrastrukturstrategie beachten: Go, PostgreSQL/PostGIS, modularer Monolith, REST/JSON und OpenAPI sind akzeptiert, aber noch nicht implementiert. Framework, konkrete API-Verträge, Build-/Testverfahren und nicht entschiedene Betriebsdetails bleiben offen.
- Das Backend ist keine dauerhafte oder temporäre Pee-Inhaltsdatenbank; Metadaten minimieren und schützen. Die akzeptierten Grundlagen und ADR-029 in `docs/ARCHITECTURE_BASELINE.md` beachten.
- Zugangsdaten, produktive Konfiguration und Deployment-Einstellungen nicht ohne Auftrag anlegen oder verändern.
