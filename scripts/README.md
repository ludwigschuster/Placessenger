# Skripte

`update_roadmap.py` erzeugt `docs/assets/placessenger-roadmap.svg` und aktualisiert die markierten Übersichten in `README.md` und `docs/ROADMAP.md` aus `docs/roadmap.json`.

```sh
python3 scripts/update_roadmap.py
python3 scripts/update_roadmap.py --check
```

Benötigt wird Python 3; zusätzliche Pakete sind nicht erforderlich. Das Skript rendert den eingetragenen Status, entscheidet aber nicht selbst, ob ein Meilenstein abgeschlossen ist.
