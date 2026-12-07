# KickCompass

Kick-Tracker für Mythic+ (WoW Midnight). Dieses Repo enthält das Addon und die Season-Datenbank für die Kick-Liste.

## Wie die Daten-Updates laufen

```
data/season.json  ──(du bearbeitest im Browser)──►  Release-Workflow
                                                     ├─ prüft die Daten
                                                     ├─ baut SeasonData.lua
                                                     ├─ setzt eine neue Version (z. B. 1.2.0-d202612060815)
                                                     └─ lädt sie auf CurseForge hoch
Season-Check (jeden Mittwoch, automatisch)
  ├─ fragt Raider.IO nach den Dungeons der aktuellen Season
  ├─ ergänzt neue Dungeons, archiviert alte
  ├─ ergänzt Mob-Namen (EN/DE) aus wago.tools
  └─ öffnet einen Pull Request → du schaust drüber und klickst „Merge“
```

Die Spieler bekommen die neuen Daten mit dem nächsten Addon-Update über die CurseForge-App. Das Addon selbst lädt im Spiel nichts aus dem Internet, das erlaubt WoW nicht.

**Automatisch:** Season-Wechsel, Dungeon-Liste, Mob-Namen, Prüfung der Zauber-IDs, Version, Upload.
**Von Hand:** welche Zauber auf die Liste kommen und welche Priorität sie haben.

## Einmalige Einrichtung

1. Repo auf GitHub anlegen und alle Dateien hochladen (im Browser: *Add file → Upload files*).
2. In `KickCompass.toc` die Zeile `## X-Curse-Project-ID: 0` auf deine CurseForge-Projekt-ID ändern.
3. CurseForge-API-Token erstellen (CurseForge → Profil → *API Tokens*) und im Repo als Secret `CF_API_KEY` speichern (*Settings → Secrets and variables → Actions*).
4. *Settings → Actions → General*: „Read and write permissions“ und „Allow GitHub Actions to create and approve pull requests“ einschalten.
5. Unter *Actions → Season-Check → Run workflow* einmal von Hand starten. Danach stehen die Dungeons der aktuellen Season in `data/season.json`.

## Einträge hinzufügen

`data/season.json` im Browser öffnen, auf den Stift klicken, Einträge ergänzen, *Commit changes*. Fertig. Ein Fehler (z. B. falsche Klammer) lässt den Workflow mit einer Meldung abbrechen, es geht dann nichts raus.

```json
{
  "id": 1234,
  "name": { "enUS": "Dungeon name" },
  "spells": [
    { "id": 456789, "prio": 1, "npc": 98765 },
    { "id": 456790, "prio": 2, "npc": 98766, "note": { "enUS": "Kick on the 2nd cast", "deDE": "Den 2. Cast kicken" } },
    { "id": 456791, "prio": 3, "npc": 98767, "note": { "deDE": "Nicht kickbar, stunnen" } }
  ]
}
```

| Feld | Bedeutung |
|------|-----------|
| `id` | Zauber-ID (z. B. aus der Wowhead-URL `spell=456789`) |
| `prio` | `1` muss gekickt werden · `2` sollte gekickt werden · `3` mit Stun/CC stoppen |
| `npc` | NPC-ID des Mobs (Wowhead-URL `npc=98765`). Der Season-Check trägt dann den Mob-Namen auf Englisch und Deutsch selbst ein. |
| `mob` | optional, Mob-Name von Hand: `{ "enUS": "...", "deDE": "..." }` |
| `note` | optional, kurzer Hinweis im Tooltip, in beliebig vielen Sprachen; ohne passende Sprache wird Englisch gezeigt |

Zaubername und Icon holt sich das Addon im Spiel selbst, die müssen nicht eingetragen werden.

## Sprachen

KickCompass richtet sich nach der Sprache des WoW-Clients. Jede Sprache hat eine eigene Datei in `Locales/`:
`enUS` (Basis), `deDE`, `frFR`, `esES` (gilt auch für `esMX`), `itIT`, `ptBR`, `ruRU`, `koKR`, `zhCN`, `zhTW`.

- Fehlt ein Text in einer Sprache, zeigt das Addon automatisch den englischen.
- `python tools/check_locales.py` zeigt, was wo fehlt. Kaputte Platzhalter (`%s`, `%.2f`) stoppen das Release.
- In `data/season.json` können Mob-Namen und Hinweise in jeder dieser Sprachen stehen (`"frFR": "..."`). Mob-Namen füllt der Season-Check für alle Sprachen selbst aus wago.tools, sobald eine `npc`-ID eingetragen ist. Zauber- und Dungeonnamen holt sich das Addon ohnehin aus dem Spiel, die sind immer in der Client-Sprache.

## Wichtig: was im Kampf geht und was nicht

In Instanzen versteckt Blizzard Zauber-IDs, Mob-Namen und Mob-IDs vor Addons („Secret Values“). Kein Addon kann einen laufenden Cast im Key mit einer eigenen Datenbank abgleichen. Deshalb:

- **Im Kampf** färbt KickCompass Casts über Blizzards eigene Markierungen: wichtig, unterbrechbar, zielt auf dich. Das ist dieselbe Quelle, die EllesmereUI und Platynator nutzen.
- **Vor und zwischen den Pulls** zeigt die Kick-Liste die Einträge aus dieser Datenbank. Ein Stern markiert Zauber, die Blizzard selbst als wichtig führt und die im Kampf deshalb automatisch rot leuchten.

## Lokal testen

```
python tools/build_data.py          # prüft die Daten und schreibt SeasonData.lua
python tools/check_season.py        # Season-Check wie auf GitHub
python tools/check_locales.py       # Übersetzungen prüfen
```
