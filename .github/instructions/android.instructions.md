---
applyTo: "android/**"
---

# Android

- Dieser Bereich ist für eine eigenständige native Android-App mit Kotlin und Android Studio vorgesehen; ein Anwendungsprojekt existiert noch nicht.
- Build-, Test-, Framework- und Mindestversionsentscheidungen erst bei Projektinitialisierung dokumentieren. Keine nicht vorhandenen Befehle behaupten.
- Plattformkonfiguration und spätere Signing-/Deployment-Einstellungen nur im beauftragten Umfang ändern.
- Die gemeinsame Versionsstrategie in `docs/DEVELOPMENT.md` beachten: Bereits unter iOS validierte Meilensteine dürfen schneller nachgeholt und nicht veröffentlichte Zwischenversionen übersprungen werden. Eine Version erst bei auf Android implementiertem und ausreichend getestetem Funktionsumfang vorschlagen und die Freigabe abwarten; Buildnummern plattformspezifisch verwalten und Android-spezifische Änderungen im zentralen Changelog kennzeichnen.
- Gemeinsame fachliche Semantik, Produktprinzipien und akzeptierte Grenzen in `docs/ARCHITECTURE_BASELINE.md` sowie ADR-029 beachten.
