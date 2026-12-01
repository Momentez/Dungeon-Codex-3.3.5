#!/usr/bin/env python3
"""Build a sparse, sourced 3.3.5a catalogue name dictionary."""
import argparse
from collections import defaultdict
import json
from pathlib import Path
import re
import struct
import subprocess
import unicodedata

ROOT = Path(__file__).resolve().parents[2]
HELPER = Path(__file__).with_name("world_inputs.lua")
LOCALES = ("frFR", "enUS", "deDE", "esES", "esMX", "ruRU", "koKR", "zhCN", "zhTW", "ptBR")
TABLES = ("instanceNames", "zoneNames", "npcNames", "objectNames", "encounterNames", "spellNames")
SQL_VALUE = re.compile(r"'(?:[^'\\]|\\.)*'|[^,']+")
SQL_ESCAPE = re.compile(r"\\(.)")
DUNGEON_ALIASES = {
    34: ("The Stockade", "Stormwind Stockade"),
    36: ("The Deadmines",),
    109: ("The Temple of Atal'Hakkar", "Sunken Temple"),
    229: ("Blackrock Spire",),
    249: ("Onyxia's Lair",),
    269: ("The Black Morass", "Opening of the Dark Portal"),
    409: ("Molten Core",),
    509: ("Ruins of Ahn'Qiraj",),
    531: ("Temple of Ahn'Qiraj", "Ahn'Qiraj"),
    534: ("Hyjal Summit", "The Battle for Mount Hyjal"),
    540: ("The Shattered Halls",),
    542: ("The Blood Furnace",),
    543: ("Hellfire Ramparts",),
    545: ("The Steamvault", "Steamvault"),
    546: ("The Underbog", "Underbog"),
    547: ("The Slave Pens", "Slave Pens"),
    548: ("Serpentshrine Cavern",),
    550: ("The Eye", "Tempest Keep"),
    552: ("The Arcatraz", "Arcatraz"),
    553: ("The Botanica", "Botanica"),
    554: ("The Mechanar", "Mechanar"),
    555: ("Shadow Labyrinth",),
    556: ("Sethekk Halls",),
    557: ("Mana-Tombs",),
    558: ("Auchenai Crypts",),
    560: ("Old Hillsbrad Foothills",),
    580: ("Sunwell Plateau",),
    585: ("Magisters' Terrace",),
    595: ("The Culling of Stratholme",),
    608: ("The Violet Hold",),
    615: ("The Obsidian Sanctum",),
    616: ("The Eye of Eternity",),
    619: ("Ahn'kahet: The Old Kingdom",),
    624: ("Vault of Archavon",),
    632: ("The Forge of Souls",),
    658: ("Pit of Saron",),
    668: ("Halls of Reflection",),
    724: ("The Ruby Sanctum",),
}
CONTINENT_NAMES = {"Kalimdor": "Kalimdor", "Azeroth": "Eastern Kingdoms",
                   "Expansion01": "Outland", "Northrend": "Northrend"}

# These records deliberately name a full encounter rather than its first creature.
ENCOUNTER_ALIASES = {
    (230, 9039): ("The Seven Dwarves",),
    (532, 16816): ("Chess Event",),
    (532, 17534): ("Romulo & Julianne",),
    (532, 18168): ("The Wizard of Oz", "The Crone"),
    (547, 25740): ("Ahune",),
    (564, 23420): ("Reliquary of Souls",),
    (565, 18831): ("High King Maulgar",),
    (580, 25166): ("The Eredar Twins",),
    (585, 24560): ("Priestess Delrissa",),
    (599, 28070): ("The Tribunal of Ages",),
    (603, 32867): ("Assembly of Iron", "The Iron Council"),
    (649, 34496): ("The Twin Val'kyr",),
    (650, 35572): ("Grand Champions",),
}
COMPOSITE_ENCOUNTERS = {
    (33, 36296): (36296, 36565, 36272),
    (36, 642): (643, 642),
    (70, 6906): (6906, 6907, 6908),
    (90, 7361): (7361, 6215),
    (109, 5710): (5710, 5711),
    (189, 3976): (3976, 3977),
    (209, 7267): (7267, 7797),
    (209, 7796): (7796, 7275),
    (229, 10220): (10220, 10268),
    (229, 10429): (10429, 10339),
    (230, 9019): (9019, 8929),
    (230, 9041): (9041, 9042),
    (329, 10813): (10812, 10813),
    (329, 16101): (16101, 16102),
    (429, 14327): (14327, 14349),
    (531, 15275): (15275, 15276),
    (531, 15511): (15511, 15543, 15544),
    (543, 17537): (17537, 17536),
    (574, 24200): (24200, 24201),
    (576, 26796): (26796, 26798),
    (580, 24850): (24850, 24892),
    (580, 25741): (25741, 25840),
}

def normalize(text):
    text = unicodedata.normalize("NFKD", text).casefold().replace("œ", "oe")
    return "".join(char for char in text if char.isalnum())

def quote(value):
    clean = re.sub(r"[\x00-\x1f\x7f]", " ", value).strip()
    return json.dumps(clean, ensure_ascii=False)

def get_inputs(lua, *arguments):
    result = subprocess.run([lua, str(HELPER), *map(str, arguments)], cwd=ROOT, check=True,
                            capture_output=True, text=True, encoding="utf-8")
    return [line.split("\t") for line in result.stdout.splitlines()]

def dbc(path):
    contents = path.read_bytes()
    signature, count, field_count, width, strings_size = struct.unpack_from("<4s4I", contents)
    if signature != b"WDBC" or width != field_count * 4 or len(contents) != 20 + count * width + strings_size:
        raise ValueError(f"Unexpected DBC shape: {path}")
    end = 20 + count * width
    data = struct.iter_unpack("<" + "i" * field_count, memoryview(contents)[20:end])
    strings = contents[end:]

    def string_at(offset):
        return strings[offset:strings.index(0, offset)].decode("utf-8") if offset > 0 else ""

    return data, string_at

def read_sql(path, fields, accepted_ids=None):
    """Read only the fields needed from one AzerothCore world-table dump."""
    columns = []
    with path.open(encoding="utf-8") as source:
        for line in source:
            if line.startswith("  `"):
                columns.append(line.split("`", 2)[1])
            elif line.startswith("("):
                if accepted_ids is not None and int(line.split(",", 1)[0][1:]) not in accepted_ids:
                    continue
                values = SQL_VALUE.findall(line.strip()[1:-2])
                if len(values) != len(columns):
                    raise ValueError(f"SQL row shape mismatch in {path}")
                output = {}
                for field in fields:
                    value = values[columns.index(field)]
                    if value.startswith("'"):
                        output[field] = SQL_ESCAPE.sub(r"\1", value[1:-1])
                    else:
                        output[field] = None if value == "NULL" else int(value)
                yield output

def translated_lookup(lua, directory, source, locale):
    if locale == "ptBR":
        return {}
    return {entry: value for _, entry, value in get_inputs(lua, directory / f"{source}.lua", locale)
            if value.strip()}

def add_name(target, key, value):
    if value and value.strip():
        target[key] = value.strip()

def supplement_npc_names(results, creature_dictionary):
    base = results["enUS"]["npcNames"]
    for locale in LOCALES:
        if locale == "enUS":
            continue
        names = results[locale]["npcNames"]
        by_name = defaultdict(set)
        for id, name in names.items():
            english = base.get(id)
            if english:
                root_name = re.sub(r"\s*\(\d+\)$", "", english)
                by_name[normalize(root_name)].add(re.sub(r"\s*\(\d+\)$", "", name))
        for id, english in base.items():
            if id in names:
                continue
            root_name = re.sub(r"\s*\(\d+\)$", "", english)
            exact = creature_dictionary[locale].get(root_name)
            equivalent = by_name[normalize(root_name)]
            add_name(names, id, exact or (next(iter(equivalent)) if len(equivalent) == 1 else None))

def add_encounter_names(results, bosses, creature_names, source_dictionary, dbc_encounters, encounters_sql):
    normalized_sources = defaultdict(set)
    for name in source_dictionary["enUS"]:
        normalized_sources[normalize(name)].add(name)
    for name, localized in source_dictionary["frFR"].items():
        normalized_sources[normalize(localized)].add(name)

    encounter_by_credit = defaultdict(set)
    for row in encounters_sql:
        if row["creditType"] == 0 and row["entry"] in dbc_encounters:
            map_id, name = dbc_encounters[row["entry"]]
            encounter_by_credit[map_id, row["creditEntry"]].add(name)

    for map_id, primary_id, source_name, npc_ids in bosses:
        encounter = (map_id, primary_id)
        records = {locale: results[locale]["encounterNames"].setdefault(map_id, {}) for locale in LOCALES}
        add_name(records["frFR"], primary_id, source_name)
        composite = COMPOSITE_ENCOUNTERS.get(encounter)
        if composite:
            for locale in LOCALES:
                if locale != "frFR":
                    names = [creature_names[locale].get(id) for id in composite]
                    if all(names):
                        separator = " / " if encounter in ((329, 10813), (576, 26796)) else " + "
                        add_name(records[locale], primary_id, separator.join(names))
            continue
        english = creature_names["enUS"].get(primary_id)
        french = creature_names["frFR"].get(primary_id)
        named_npc = (english and normalize(source_name) == normalize(english)) or (
            french and normalize(source_name) == normalize(french)
        )
        candidates = normalized_sources[normalize(source_name)]
        credit = encounter_by_credit[map_id, primary_id]
        explicit = ENCOUNTER_ALIASES.get(encounter)
        if explicit:
            key = next((name for name in explicit if name in source_dictionary["enUS"]), None)
        elif len(credit) == 1 and (named_npc or len(npc_ids) == 1):
            key = next(iter(credit))
        elif len(candidates) == 1:
            key = next(iter(candidates))
        elif named_npc or len(npc_ids) == 1:
            key = english
        else:
            key = None
        if key:
            add_name(records["enUS"], primary_id, key)
            for locale in LOCALES:
                if locale in ("enUS", "frFR"):
                    continue
                name = next((source_dictionary[locale][name] for name in explicit or (key,)
                             if name in source_dictionary[locale]), None)
                if named_npc or (english and normalize(key) == normalize(english)):
                    name = creature_names[locale].get(primary_id) or name
                add_name(records[locale], primary_id, name)

def count(value):
    if value and isinstance(next(iter(value.values())), dict):
        return sum(len(group) for group in value.values())
    return len(value)

def write_lua_name_table(stream, data, depth):
    indentation = "    " * depth
    for key, value in sorted(data.items()):
        if isinstance(value, dict):
            if not value:
                continue
            stream.write(f"{indentation}[{key}] = {{\n")
            write_lua_name_table(stream, value, depth + 1)
            stream.write(f"{indentation}}},\n")
        else:
            stream.write(f"{indentation}[{key}] = {quote(value)},\n")

def generate(lua, sources, babble, output_path):
    records = defaultdict(list)
    for category, *row in get_inputs(lua, "catalogue"):
        records[category].append(row)
    instances = {int(id): (label, english) for id, label, english, _ in records["instance"]}
    bosses = [(int(map_id), int(id), label, tuple(map(int, npc_ids.split(","))))
              for map_id, id, label, npc_ids in records["boss"]]
    spell_ids = {int(id) for id, _ in records["spell"]}
    quest_ids = {int(id) for id, in records["quest"]}
    area_ids = {int(id) for id, in records["area"]}
    npc_ids = {id for _, _, _, ids in bosses for id in ids}
    npc_ids.update(row["id"] for row in read_sql(sources / "creature_queststarter.sql", ("id", "quest"))
                   if row["quest"] in quest_ids)
    object_ids = {row["id"] for row in read_sql(sources / "gameobject_queststarter.sql", ("id", "quest"))
                  if row["quest"] in quest_ids}

    results = {locale: {table: {} for table in TABLES} for locale in LOCALES}
    for namespace, file_name, sql_key, sql_name, ids in (
        ("npcNames", "creature_template", "entry", "name", npc_ids),
        ("objectNames", "gameobject_template", "entry", "name", object_ids),
    ):
        for row in read_sql(sources / (file_name + ".sql"), (sql_key, sql_name), ids):
            add_name(results["enUS"][namespace], row[sql_key], row[sql_name])
        localized_name = "Name" if namespace == "npcNames" else "name"
        for row in read_sql(sources / (file_name + "_locale.sql"), (sql_key, "locale", localized_name), ids):
            if row["locale"] in LOCALES:
                add_name(results[row["locale"]][namespace], row[sql_key], row[localized_name])

    map_rows, map_name = dbc(sources / "Map.dbc")
    names_by_map = {r[0]: map_name(r[5]) for r in map_rows if r[0] in instances}
    lfg_rows, lfg_name = dbc(sources / "LFGDungeons.dbc")
    lfg_aliases = defaultdict(list)
    for row in lfg_rows:
        if row[23] in instances and row[26] in (1, 2, 5):
            lfg_aliases[row[23]].append(lfg_name(row[1]))

    zone_dictionary = {locale: translated_lookup(lua, babble, "Zone", locale) for locale in LOCALES}
    subzone_dictionary = {locale: translated_lookup(lua, babble, "SubZone", locale) for locale in LOCALES}
    boss_dictionary = {locale: translated_lookup(lua, babble, "Boss", locale) for locale in LOCALES}
    supplement_npc_names(results, boss_dictionary)
    for map_id, (french, english) in instances.items():
        map_name = names_by_map.get(map_id, "")
        choices = (*DUNGEON_ALIASES.get(map_id, ()), english, map_name, *lfg_aliases[map_id])
        add_name(results["frFR"]["instanceNames"], map_id, french)
        add_name(results["enUS"]["instanceNames"], map_id, choices[0] or map_name)
        for locale in LOCALES:
            if locale not in ("frFR", "enUS"):
                translated = zone_dictionary[locale]
                if map_id == 650 and locale in ("esES", "esMX"):
                    # The 2010 dictionary distinguishes the dungeon from raid 649.
                    translated = subzone_dictionary[locale]
                name = next((translated[key] for key in choices if key in translated), None)
                add_name(results[locale]["instanceNames"], map_id, name)

    area_rows, area_name = dbc(sources / "AreaTable.dbc")
    areas_by_id = {r[0]: area_name(r[11]) for r in area_rows}
    world_rows, token = dbc(sources / "WorldMapArea.dbc")
    for record in world_rows:
        area_id, map_id, zone_id = record[:3]
        if area_id not in area_ids:
            continue
        english = areas_by_id.get(zone_id) or CONTINENT_NAMES.get(token(record[3]))
        if english:
            for locale in LOCALES:
                localized = english if locale == "enUS" else zone_dictionary[locale].get(english)
                localized = localized or subzone_dictionary[locale].get(english)
                if not localized and zone_id == 0:
                    localized = results[locale]["instanceNames"].get(map_id)
                add_name(results[locale]["zoneNames"], area_id, localized)

    dbc_rows, encounter_name = dbc(sources / "DungeonEncounter.dbc")
    dbc_encounters = {r[0]: (r[1], encounter_name(r[5])) for r in dbc_rows}
    names = {locale: results[locale]["npcNames"] for locale in LOCALES}
    encounters = read_sql(sources / "instance_encounters.sql", ("entry", "creditType", "creditEntry"))
    add_encounter_names(results, bosses, names, boss_dictionary, dbc_encounters, encounters)

    spell_rows, spell_name = dbc(sources / "Spell.dbc")
    for row in spell_rows:
        if row[0] in spell_ids:
            add_name(results["enUS"]["spellNames"], row[0], spell_name(row[136]))
    spell_fields = [f"Name_Lang_{locale}" for locale in LOCALES]
    for row in read_sql(sources / "spell_dbc.sql", ("ID", *spell_fields), spell_ids):
        for locale, field in zip(LOCALES, spell_fields):
            if row["ID"] not in results[locale]["spellNames"]:
                add_name(results[locale]["spellNames"], row["ID"], row[field])

    denominators = (len(instances), len(area_ids), len(npc_ids), len(object_ids), len(bosses), len(spell_ids))
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("w", encoding="utf-8") as stream:
        stream.write("-- Généré par tools/locales/generate_world_locales.py. Sources et couverture dans WorldSources.md.\n")
        stream.write("local journal = DungeonCodex\n")
        stream.write("journal.PublishedWorldLocales = {\n")
        for locale in LOCALES:
            stream.write(f"    {locale} = {{\n")
            for table, rows in results[locale].items():
                if count(rows):
                    stream.write(f"        {table} = {{\n")
                    write_lua_name_table(stream, rows, 3)
                    stream.write("        },\n")
            stream.write("    },\n")
        stream.write("}\n\n")
        stream.write("journal.PublishedWorldLocaleCoverage = {\n")
        stream.write("    totals = { " + ", ".join(f"{key} = {total}" for key, total in zip(TABLES, denominators)) + " },\n")
        for locale in LOCALES:
            counts = {table: count(rows) for table, rows in results[locale].items()}
            stream.write(f"    {locale} = {{ " + ", ".join(f"{key} = {total}" for key, total in counts.items()) + " },\n")
            print(locale, " ".join(f"{counts[key]}/{total}" for key, total in zip(TABLES, denominators)))
        stream.write("}\n")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lua", default="lua5.1", help="Lua 5.1 executable")
    parser.add_argument("--sources", type=Path, required=True, help="directory with client 12340 DBCs and AzerothCore SQL dumps")
    parser.add_argument("--babble", type=Path, required=True, help="directory with historical Boss.lua, Zone.lua and SubZone.lua dictionaries")
    parser.add_argument("--output", type=Path, default=ROOT / "Locales" / "Data" / "World.lua")
    args = parser.parse_args()
    generate(args.lua, args.sources, args.babble, args.output)

if __name__ == "__main__":
    main()
