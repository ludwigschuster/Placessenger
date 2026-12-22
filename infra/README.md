# Infrastruktur: private Backend-Foundation

Die Dateien setzen [ADR-035](../docs/adr/ADR-035-backend-technology-and-infrastructure.md) technisch um, sind aber **noch nicht auf einer Container-Runtime, Synology oder einem VPS validiert**. Kein öffentlicher Betrieb, keine produktive Sicherheitsfreigabe und keine fachlichen Backend-Funktionen. Das Netzwerk zwischen Containern ist privat; die Datenbank hat keinen Host-Port. Der unverschlüsselte Datenbanktransport dieser Konfiguration ist nur für ein isoliertes privates Testnetz gedacht. `healthz`/`readyz` enthalten keine Authentifizierung: auch die API niemals öffentlich bereitstellen.

## Versionen und Voraussetzungen

- Go-Buildimage `golang:1.27.5-trixie`, Laufzeitimage `alpine:3.23.3`, PostgreSQL/PostGIS `postgis/postgis:18-3.7`. Keine `latest`-Tags; Tags sind trotzdem veränderlich und werden nicht durch Digests fixiert. Sicherheitsupdates und Kompatibilität vor Aktualisierungen prüfen.
- Das PostGIS-Image war bei der Registry-Prüfung nur für Linux `amd64` verfügbar; Go und Alpine unterstützen auch `arm64`. Ein Apple-Silicon- oder ARM-Synology-Host benötigt für dieses Datenbankimage eine geeignete, noch nicht validierte Emulation oder nach gesonderter Prüfung eine geeignete Alternative. Keine konkrete Synology-Kompatibilität behauptet.
- Docker Engine und Compose; für das Synology-Override ist Compose **mindestens 2.24.4** wegen `!override` erforderlich. Container Manager muss die verwendeten Compose-Funktionen, lokale Builds und Secrets unterstützen. Ein Volume benötigt ausreichend freien Speicher.
- Vor Bereitstellung benötigt: Synology-Modell, DSM- und Container-Manager-/Compose-Version, CPU-Architektur, verfügbarer Speicher und RAM, private Interface-IP, gewünschter privater Testzugriff und Berechtigungen für Secrets/Volume. Nicht eigenmächtig am Host ändern.

## Vorbereitung auf dem jeweiligen Host

1. Repository-Stand einschließlich `backend/` und `infra/` auf den Host bringen. Kein Deployment ohne Freigabe. Ein lokaler Build benötigt Zugriff auf die genannten Basisimages und Go-Abhängigkeiten.
2. In `infra/` eine lokale `.env` als Kopie von `.env.example` anlegen. `DB_PASSWORD_FILE` auf eine lokale Secret-Datei setzen; nur für Synology zusätzlich `PRIVATE_BIND_ADDRESS` auf die **konkrete private Interface-IP** setzen, niemals `0.0.0.0` oder eine öffentliche Adresse. `API_PORT` bei Bedarf anpassen.
3. Ein starkes, zufälliges Testpasswort außerhalb von Git in der angegebenen Secret-Datei speichern, ohne es in Kommandos, Shell-Historie, Tickets oder Logs zu schreiben. Die Datei enthält eine Zeile. Zugriff auf Administratoren, PostgreSQL-Initialisierung und den Backend-Prozess (Container-UID `10001`) beschränken. Compose-Datei-Secrets sind lokale Bind-Mounts; `uid`/`mode` werden dabei nicht zuverlässig umgeschrieben. Dateibesitz und Zugriffsrechte auf dem konkreten Host sicher konfigurieren und testen; nicht pauschal für alle Benutzer lesbar machen. Synology-UID-Abbildung kann abweichen. `.env`, `infra/secrets/` und `infra/data/` sind ausgeschlossen; Secret-Dateien außerhalb dieser Pfade ebenfalls konsequent aus Git und Buildkontext fernhalten.
4. Das benannte Volume `pgdata` wird von Compose angelegt und übersteht Container-Neustarts. Sein Host-Speicherort und dessen Zugriffsrechte sind in Docker/Container Manager zu kontrollieren. Kein Backup- oder Restore-Verfahren ist damit entschieden oder validiert. Ein geändertes Passwort in der Secret-Datei ändert **nicht** das Passwort einer bereits initialisierten Datenbank.

## Lokaler Betrieb

Nach lokaler Einrichtung und ausdrücklicher Freigabe im Verzeichnis `infra/`:

```sh
docker compose -f compose.yaml config --quiet
docker compose -f compose.yaml build
docker compose -f compose.yaml up -d
curl --fail http://127.0.0.1:8080/healthz
curl --fail http://127.0.0.1:8080/readyz
docker compose -f compose.yaml logs --tail=100 backend
docker compose -f compose.yaml stop
```

Den Port bei geändertem `API_PORT` in den URLs entsprechend anpassen. `stop` erhält Container und Volumes; keine Datenlöschung durch `down -v` oder Volume-Entfernung. `healthz` beweist keine Datenbankverbindung; erst `readyz` bestätigt deren technische Initialisierung und die synthetische PostGIS-Abfrage.

## Späteres privates Synology-Deployment

Erst nach Prüfung der oben genannten Voraussetzungen: im Synology Container Manager ein Compose-Projekt mit `compose.yaml` **und** `compose.synology.yaml` verwenden oder auf einer freigegebenen Shell beide Dateien explizit angeben. Falls der Container Manager das Override, Build-Kontext oder Secrets nicht unterstützt, Konfiguration nicht durch öffentliche Bindung umgehen, sondern Vorgehen abstimmen. Vor Start die zusammengeführte Konfiguration prüfen:

```sh
docker compose -f compose.yaml -f compose.synology.yaml config
docker compose -f compose.yaml -f compose.synology.yaml build
docker compose -f compose.yaml -f compose.synology.yaml up -d
```

Prüfen, dass nur die beabsichtigte private IP veröffentlicht und kein Datenbank-Port vorhanden ist. Von einem autorisierten Gerät im privaten Netz `http://<private-ip>:<port>/healthz` und `/readyz` abfragen. Keine Router-Portfreigaben, öffentliche DNS-Einträge oder Firewalländerungen einrichten. Zum Stoppen denselben Dateisatz mit `stop` verwenden. Bei Änderungen Backend-Image neu bauen, mit demselben Dateisatz `up -d` ausführen und beide Endpunkte erneut prüfen. Datenbank-Image- und insbesondere PostgreSQL-Major-Upgrades benötigen ein separat geprüftes Migrationsverfahren; `up -d` allein migriert kein Datenbankformat.

Containerstart, Recovery nach Datenbankausfall, Volume-Persistenz, Secret-Rechte und Synology-Deployment wurden bislang nicht praktisch geprüft. Netzwerkisolation und Zugriffsschutz müssen vor einem Einsatz auf dem konkreten Host geprüft werden.
