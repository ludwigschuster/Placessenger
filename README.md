# Placessenger

**Die Welt ist kein Feed.** Geh raus. Entdecke das Leben.

Placessenger verbindet Menschen mit realen Orten und miteinander. Menschen hinterlassen ortsgebundene Nachrichten – **Pees** –, die andere bewusst entdecken und abrufen können. Das Smartphone ist nur das Werkzeug. Im Mittelpunkt steht das echte Leben.

> Nicht das Telefon ist das Erlebnis, das Erlebnis ist das Erlebnis.

## Wie die Idee entstand

Die Idee zu Placessenger kam mir bei einem Spaziergang mit meinem Hund im Wald. Hunde hinterlassen an Orten ihre Markierungen, die andere später entdecken. Daran angelehnt heißen die Nachrichten **Pee** und **Pees** – ein bewusst gewählter Name mit einer Anspielung auf *Peer*.

Placessenger ist mein persönliches Projekt. Ich entwickle es allein mit Unterstützung von KI-Agenten, und es gibt noch viel zu tun.

## Was Placessenger anders machen soll

Pees gehören zu echten Orten. Wer unterwegs ist, soll sie dort entdecken können, statt durch einen endlosen Feed zu scrollen. Fremde Inhalte sollen erst dann abgerufen werden, wenn man sich bewusst dafür entscheidet.

Die Inhalte sollen auf den Geräten der Beteiligten bleiben. Ein zentrales Backend ist für notwendige Metadaten und die Verwaltung der Gültigkeit vorgesehen, nicht als Speicher für Pee-Inhalte. Wie das zusammenspielt, steht in den [Architekturgrundlagen](docs/ARCHITECTURE_BASELINE.md).

## Warum Open Source?

Wenn ich Menschen bitte, einer App ihre Nachrichten und Standortinformationen anzuvertrauen, möchte ich ihnen auch die Möglichkeit geben, nachzuvollziehen, was die App damit macht.

Deshalb habe ich mich bereits früh in der Entwicklung dafür entschieden, Placessenger als Open-Source-Projekt zu entwickeln. Jeder soll sich den Quellcode ansehen, meine Entscheidungen hinterfragen, Fehler finden und Ideen einbringen können.

Vertrauen soll nicht allein auf einem Versprechen beruhen. Öffentlich einsehbarer Code allein beweist aber weder die Sicherheit der Anwendung noch, dass ein betriebenes Backend diesem Code entspricht.

Placessenger entsteht als persönliches Projekt, das ich mit Unterstützung von KI-Agenten entwickle. Die Entscheidung für Open Source habe ich am 22. Dezember 2026 getroffen, als der erste funktionsfähige iOS-Prototyp existierte und das Backend gerade seine ersten Grundlagen erhielt. Das Repository ist öffentlich zugänglich.

## Lizenz

Für den eigenen Projektcode habe ich die [GNU AGPL v3](LICENSE) (`AGPL-3.0-only`) gewählt. Rechte und Lizenzbedingungen von Drittbestandteilen bleiben unberührt.

## Was bisher funktioniert

Es gibt einen ersten lokalen iOS-Prototyp: Ich kann einen Text-Pee an meinem aktuellen Standort erstellen und auf der Karte und in einer Liste ansehen. Ein lokaler Widerruf ist ebenfalls implementiert. Auf meinem iPhone habe ich geprüft, dass die Karte funktioniert und ein erstellter Pee nach dem vollständigen Beenden und Neustarten der App erhalten bleibt.

Die technische Grundlage für das Backend ist ebenfalls implementiert. Der tatsächliche Betrieb der Container und Datenbank wurde aber noch nicht geprüft. Andere Pees zu entdecken oder Inhalte zwischen Geräten abzurufen, funktioniert noch nicht.

Der Prototyp ist nur für **nicht vertrauliche Testinhalte** gedacht: Die lokale Speicherung hat noch keine eigene gerätegebundene Verschlüsselung, und bei Deinstallation oder Geräteverlust können Pees verloren gehen. Mehr dazu steht unter [Sicherheit](docs/SECURITY.md).

## Was ich als Nächstes baue

<!-- placessenger-roadmap:summary:start -->
Ich entwickle Placessenger mit Unterstützung von KI. Hier zeige ich, was schon klappt und was ich als Nächstes baue.

Noch zu prüfen: **Die Regeln einbauen**.

[![Placessenger: was schon klappt, woran ich arbeite und was danach kommt.](docs/assets/placessenger-roadmap.svg)](docs/ROADMAP.md)

Die [Roadmap](docs/ROADMAP.md) zeigt auch, was ich noch prüfen muss. Einen festen Veröffentlichungstermin gibt es noch nicht.
<!-- placessenger-roadmap:summary:end -->

## Wie es weitergeht

Als Nächstes stehen weitere Tests auf dem iPhone und die Prüfung von Backend und Datenbank an. Später sollen unter anderem die sichere Speicherung, das Entdecken und der bewusste Abruf fremder Pees sowie eine Android-App hinzukommen. Die [Roadmap](docs/ROADMAP.md) zeigt die Ideen und offenen Schritte; sie ist kein fester Zeitplan.

## Technik und Dokumentation

Die iOS-App entsteht mit Swift und SwiftUI und nutzt Apple MapKit für die Karte. Für Android sind Kotlin und Android Studio vorgesehen. Das Backend nutzt Go, PostgreSQL mit PostGIS, REST/JSON und OpenAPI; Docker Compose ist für die Container vorgesehen.

Das Repository enthält die [iOS-App](ios/), den [Android-Platzhalter](android/), das [Backend](backend/) und die [Infrastruktur](infra/). Anleitungen zum Bauen und Testen stehen unter [Entwicklung](docs/DEVELOPMENT.md) sowie in den jeweiligen Backend- und Infrastrukturverzeichnissen.

Wenn du tiefer einsteigen möchtest:

- [Produktvision](docs/PRODUCT_VISION.md) und [Roadmap](docs/ROADMAP.md)
- [Architektur](docs/ARCHITECTURE.md), [technische Entscheidungen](docs/adr/README.md) und [offene Fragen](docs/OPEN_DECISIONS.md)
- [Projektstatus](docs/PROJECT_STATUS.md), [Sicherheit](docs/SECURITY.md) und [Changelog](CHANGELOG.md)
- [Hinweise für KI-Agenten](AGENTS.md) und [Repository-Struktur](docs/REPOSITORY_STRUCTURE.md)

Die [Versionsstrategie](docs/DEVELOPMENT.md#versionsmanagement) beschreibt, wie die fachlichen Versionen für iOS und Android vergeben werden.
