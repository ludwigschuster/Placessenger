# ADR-002 – Zielplattformen

- **ID:** ADR-002
- **Status:** Accepted
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert.

## Kontext
Soziale Vernetzung soll nicht dauerhaft einem einzelnen mobilen Betriebssystem vorbehalten sein.

## Entscheidung
Zielplattformen sind iOS und Android. Der bestehende Client ist nativ mit Swift und SwiftUI implementiert; dies entscheidet nicht über eine gemeinsame Core-Technologie oder Android-Stack.

## Begründung
Plattformzugänglichkeit und Interoperabilität sind Produktziele.

## Konsequenzen
Protokolle und Fachformate sollen keine unnötigen iOS-Annahmen enthalten. Plattformübergreifende technische Lösung bleibt offen.

## Offene Fragen
Android-Technologie, gemeinsamer Core und Interoperabilitätsumfang.

## Verwandte ADRs
ADR-011, ADR-010.

**Nachtrag vom 22. Dezember 2026:** Die spätere Entscheidung für eigenständige native Implementierungen mit Swift/SwiftUI und Kotlin ist in [ADR-031](ADR-031-monorepo-development-environment.md) dokumentiert.
