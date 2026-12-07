#!/usr/bin/env python3
"""Semi-automatic upkeep of data/season.json. Runs weekly on GitHub.

What it does on its own:
  1. asks Raider.IO which dungeons are in the current M+ season
     - new dungeons are added with an empty spell list
     - dungeons that left the season move to data/archive/<season>.json
  2. fills missing mob names (English + German) from wago.tools,
     for every spell entry that has an "npc" ID
  3. checks every spell ID against wago.tools and reports unknown ones

What stays manual (on purpose): WHICH spells go on the list and their priority.
The workflow opens a pull request with the changes, so nothing reaches players
without a look from you.
"""
import csv
import datetime as dt
import io
import json
import os
import pathlib
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA = ROOT / "data" / "season.json"
ARCHIVE = ROOT / "data" / "archive"
UA = {"User-Agent": "KickCompass-data-bot (github actions)"}
# all WoW client languages; mob names are filled in for each of them
LOCALES = ("enUS", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR", "ruRU", "koKR", "zhCN", "zhTW")

report = []


def say(msg):
    print(msg)
    report.append(msg)


def get(url, timeout=60):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8")


def parse_time(s):
    if not s:
        return None
    return dt.datetime.fromisoformat(s.replace("Z", "+00:00"))


# ---------------------------------------------------------------- Raider.IO
def current_season(expansion_id):
    # also look one expansion ahead, so a new expansion is picked up without a code change
    seasons = []
    for exp in (expansion_id, expansion_id + 1):
        try:
            raw = json.loads(get(f"https://raider.io/api/v1/mythic-plus/static-data?expansion_id={exp}"))
            seasons.extend(raw.get("seasons", []))
        except Exception:
            if exp == expansion_id:
                raise
    now = dt.datetime.now(dt.timezone.utc)
    best = None
    for s in seasons:
        start = parse_time((s.get("starts") or {}).get("eu"))
        if not start or start > now or not s.get("dungeons"):
            continue
        if best is None or start > parse_time(best["starts"]["eu"]):
            best = s
    return best


def sync_dungeons(data):
    exp = data.get("raiderio_expansion_id", 11)
    try:
        season = current_season(exp)
    except Exception as e:  # network or format problem: keep data as it is
        say(f"⚠️ Raider.IO nicht erreichbar ({e}), Dungeon-Liste unverändert.")
        return
    if not season:
        say("⚠️ Raider.IO kennt keine laufende Season, Dungeon-Liste unverändert.")
        return

    slug = season.get("slug")
    prev = data.get("season_slug")
    if prev != slug:
        say(f"🆕 Neue Season erkannt: **{season.get('name')}** ({slug})")
        data["season_slug"] = slug
        data["season"] = {"enUS": season.get("name")}

    wanted = {}
    for d in season["dungeons"]:
        cid = d.get("challenge_mode_id")
        if cid:
            wanted[cid] = d

    keep, gone = [], []
    for d in data.get("dungeons", []):
        (keep if d["id"] in wanted else gone).append(d)

    if gone:
        ARCHIVE.mkdir(parents=True, exist_ok=True)
        path = ARCHIVE / f"{prev or 'old'}.json"
        old = json.loads(path.read_text(encoding="utf-8")) if path.exists() else []
        old.extend(gone)
        path.write_text(json.dumps(old, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        for d in gone:
            say(f"📦 Nicht mehr in der Season, archiviert: {d['name'].get('enUS', d['id'])}")

    have = {d["id"] for d in keep}
    for cid, d in wanted.items():
        if cid not in have:
            keep.append({"id": cid, "name": {"enUS": d.get("name")}, "spells": []})
            say(f"➕ Neuer Dungeon in der Season: **{d.get('name')}** (ID {cid}) – Zauber eintragen!")
    order = list(wanted)
    keep.sort(key=lambda d: order.index(d["id"]) if d["id"] in order else 999)
    data["dungeons"] = keep


# ---------------------------------------------------------------- wago.tools
def wago_table(table, locale):
    """id -> name from a wago.tools DB2 table (CSV)."""
    text = get(f"https://wago.tools/db2/{table}/csv?locale={locale}", timeout=180)
    out = {}
    for row in csv.DictReader(io.StringIO(text)):
        name = row.get("Name_lang") or row.get("Name")
        if row.get("ID") and name:
            out[int(row["ID"])] = name
    return out


def fill_names(data):
    entries = [sp for d in data["dungeons"] for sp in d.get("spells", [])]
    if not entries:
        return
    try:
        spells_en = wago_table("SpellName", "enUS")
    except Exception as e:
        say(f"⚠️ wago.tools nicht erreichbar ({e}), Namen nicht geprüft.")
        return
    for d in data["dungeons"]:
        for sp in d.get("spells", []):
            if sp["id"] not in spells_en:
                say(f"❌ {d['name'].get('enUS')}: Zauber-ID {sp['id']} gibt es nicht (Tippfehler?)")

    def missing(sp):
        mob = sp.get("mob") or {}
        if isinstance(mob, str):
            mob = {"enUS": mob}
        return [loc for loc in LOCALES if not mob.get(loc)]

    need = [sp for sp in entries if sp.get("npc") and missing(sp)]
    if not need:
        return
    wanted = sorted({loc for sp in need for loc in missing(sp)})
    names = {}
    for loc in wanted:
        try:
            names[loc] = wago_table("Creature", loc)
        except Exception as e:
            say(f"⚠️ Mob-Namen ({loc}) nicht geladen ({e}).")
    for sp in need:
        mob = sp.get("mob") or {}
        if isinstance(mob, str):
            mob = {"enUS": mob}
        added = []
        for loc in missing(sp):
            n = names.get(loc, {}).get(sp["npc"])
            if n:
                mob[loc] = n
                added.append(loc)
        sp["mob"] = mob
        if added:
            say(f"✏️ Mob-Namen für NPC {sp['npc']} ({mob.get('enUS')}) ergänzt: {', '.join(added)}")


def main():
    data = json.loads(DATA.read_text(encoding="utf-8"))
    before = json.dumps(data, sort_keys=True)
    sync_dungeons(data)
    fill_names(data)
    empty = [d["name"].get("enUS") for d in data["dungeons"] if not d.get("spells")]
    if empty:
        say("📝 Ohne Einträge: " + ", ".join(empty))
    if json.dumps(data, sort_keys=True) != before:
        DATA.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        say("Änderungen geschrieben.")
    else:
        say("Keine Änderungen.")

    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as f:
            f.write("## KickCompass Season-Check\n\n" + "\n".join(f"- {r}" for r in report) + "\n")
    pr_body = ROOT / ".pr-body.md"
    pr_body.write_text("Automatischer Season-Check:\n\n" + "\n".join(f"- {r}" for r in report) +
                       "\n\nBitte prüfen und mergen. Nach dem Merge baut GitHub automatisch eine neue"
                       " Version und lädt sie auf CurseForge hoch.\n", encoding="utf-8")


if __name__ == "__main__":
    main()
