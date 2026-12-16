# ADR-011 – Mobile Implementierungstechnologie

- **ID:** ADR-011
- **Status:** Open; iOS teilweise durch Implementierung konkretisiert
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert.

## Kontext
iOS und Android sind Zielplattformen; derzeit existiert nur ein nativer iOS-Prototyp.

## Entscheidung
Für iOS verwendet der aktuelle Stand Swift und SwiftUI. Android-Stack und gemeinsame plattformübergreifende Core-Technologie sind nicht entschieden.

## Begründung
Der Prototyp entstand nativ für iOS; dies ist keine abschließende Multi-Platform-Entscheidung.

## Konsequenzen
Fachmodelle und Protokolle sollten unnötige iOS-Annahmen vermeiden. Diese ADR entscheidet nicht über spätere Frameworks.

## Offene Fragen
Android-Technologie, gemeinsamer Core, native UI je Plattform und Wartungs-/Testmodell.

## Verwandte ADRs
ADR-002, ADR-010, ADR-012.
