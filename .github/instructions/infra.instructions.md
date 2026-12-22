---
applyTo: "infra/**"
---

# Infrastruktur

- Dieser Bereich enthält eine Compose-Konfiguration und eine Anleitung für spätere private Tests. Ein Containerlauf oder Synology-Deployment ist noch nicht validiert.
- ADR-035 – Backend-Technologie und Infrastrukturstrategie beachten: getrennte Backend- und Datenbankcontainer mit Docker Compose; private Synology-Entwicklung und netcup VPS für externe Tests sind vorgesehen. Produktives Hosting, öffentliche Netzwerkarchitektur und nicht entschiedene Betriebs- und Testdetails bleiben offen.
- Datenbank nicht unmittelbar öffentlich erreichbar machen; private Entwicklungsinfrastruktur nicht öffentlich bereitstellen. Persistente Datenbank-Volumes müssen den Containerlebenszyklus überdauern.
- Geheimnisse und Zugangsdaten nicht einchecken; bestehende Deployments, Signing und Cloud-Konfiguration nur auf ausdrücklichen Auftrag verändern.
- Produktprinzipien, Metadatenminimierung und die akzeptierten Grenzen in `docs/ARCHITECTURE_BASELINE.md` einschließlich ADR-029 beachten.
