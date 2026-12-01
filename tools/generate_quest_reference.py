#!/usr/bin/env python3
"""Build quest routes and base rewards using pinned world tables and build 12340 data."""

import argparse
from collections import Counter, defaultdict
import hashlib
from pathlib import Path
import struct
import subprocess

from locales.generate_world_locales import SQL_VALUE, dbc, quote, read_sql


ROOT = Path(__file__).resolve().parents[1]
COMMIT = "0cb60ead1d8458f9f00df67d9444e71f29038894"
CHECKSUMS = {
    "creature.sql": "f54ddfe7ee00080b4b0bc970a809d6f947f6fb2627dbcd67e92b402fb34cb701",
    "gameobject.sql": "3e5713c2a0fa480c82b1753bfea6f1b94a4dec4f29a052ba979c049915a90a42",
    "creature_queststarter.sql": "9c9598115adbc69d8c2d152e0fdb92fbbc727a42417837443d1cee5f3eee0a0a",
    "gameobject_queststarter.sql": "5d497aeacadf10c0fa077590a0020ac9048e259445355e74954cb77d7b38d39b",
    "creature_questender.sql": "926b56956cba585f14b9fb2fa9ea5ba52096fc18182b9a3dab02fc9a0462bb72",
    "gameobject_questender.sql": "4e0c371a8f47ee53bac822753389c54d734d9e0aeb0e73b73b1eb124745e7e4b",
    "game_event_creature_quest.sql": "e7e79ae5e8b33f94111ea8e58d08bb56dc1fb66d316b1cd2660c4b7cecdd25fc",
    "game_event_gameobject_quest.sql": "3f4f4a16bfb8235fc9e6e9e7668b3a30696bfac4a3a3bc5c323cfafec348f91f",
    "creature_template.sql": "0066e4fd35b809986dd325487515087f5a95f4ffe50ea03846c8d8bf5196870a",
    "gameobject_template.sql": "5878b10d2ad512f9385be22a44e6f62f45fb59b7cca0187c13a64e2d14c79140",
    "creature_template_locale.sql": "a69dab1fbaefcfbdc453cf64900ed000cb70a6bd9a61453dd689c3918a53b5e2",
    "gameobject_template_locale.sql": "9cfff57b8f278e751e4eacef4012623cbef787aa0f017bb56124d3b00cbe416d",
    "item_template.sql": "bd4859be01946ca1521f7896f558f665e1e1d98890757a3df30e717b62768cc6",
    "item_template_locale.sql": "df7792e44e50627d27ba68151e8c40ab27de8a5ebe7efb145aef75537b13cb27",
    "quest_template.sql": "5dc7e6c92ea6875a5fc68cf5d3e33150e86cda5819a11af0c59217b24c63a37f",
    "WorldMapArea.dbc": "90e1ec678c8226c76f4dd9f7904f05a4cb0a58c8b4d386719b24949bd55925bb",
    "DungeonMap.dbc": "aa31db35a2266694d8318c410712a18540d86469e3d6134eb648a1d9694f21f5",
    "Map.dbc": "261bd7c2c9dbdba1f2966ca21106673ed722c2e3681d227f1eed261b6ce870d5",
    "Spell.dbc": "d5cce1a83550dcfa9eb2f0251dbb11fd24c272534b2b1a9b230924a44d817ab3",
    "Faction.dbc": "74563a2735f5523613c2cc88de97c8bee96c01c174b4f5fbb3d85db1e20c0ad1",
    "QuestXP.dbc": "ae88d842e994dccad08d58983f8c524c0aa51a3557ebbb5aa687098298a7b8d5",
    "QuestFactionReward.dbc": "b77370593e354d6d58f30ede9faf4327fa418931b91a6bc4ccdead5d2a9c6dc5",
}
CATALOGUE_IDS = '''DungeonCodex = {}
dofile("Database/QuestDetails.lua")
for id in pairs(DungeonCodex.QuestDetails) do print(id) end'''
KINDS = {"npc": "creature", "object": "gameobject", "item": "item"}
QUEST_FIELDS = (
    "ID", "QuestLevel", "RewardMoney", "RewardMoneyDifficulty", "RewardXPDifficulty", "RewardDisplaySpell", "RewardSpell",
    *(f"{field}{index}" for field in ("RewardItem", "RewardAmount") for index in range(1, 5)),
    *(f"{field}{index}" for field in ("RewardChoiceItemID", "RewardChoiceItemQuantity") for index in range(1, 7)),
    *(f"{field}{index}" for field in ("RewardFactionID", "RewardFactionValue", "RewardFactionOverride") for index in range(1, 6)),
)


def verify_inputs(sources):
    for name, checksum in CHECKSUMS.items():
        path = sources / name
        if hashlib.sha256(path.read_bytes()).hexdigest() != checksum:
            raise ValueError(f"{path} does not match the pinned source")


def lua(value):
    if isinstance(value, dict):
        return "{" + ", ".join(f"{key} = {lua(item)}" for key, item in value.items()) + "}"
    if isinstance(value, list):
        return "{" + ", ".join(lua(item) for item in value) + "}"
    if isinstance(value, str):
        return quote(value)
    if isinstance(value, bool):
        return "true" if value else "false"
    return str(value)


def dbc_float(value):
    return struct.unpack("<f", struct.pack("<i", value))[0]


def point_in_rectangle(x, y, bounds):
    left, right, top, bottom = bounds
    if right <= y <= left and bottom <= x <= top and left > right and top > bottom:
        return round((left - y) / (left - right), 5), round((top - x) / (top - bottom), 5)


def read_spawns(path, kind, actor_ids):
    id_fields = ("id1", "id2", "id3") if kind == "npc" else ("id",)
    fields = (*id_fields, "map", "zoneId", "areaId", "phaseMask", "position_x", "position_y", "spawntimesecs")
    if kind == "npc":
        fields += ("MovementType", "wander_distance", "ScriptName")
    columns = []
    with path.open(encoding="utf-8") as source:
        for line in source:
            if line.startswith("  `"):
                columns.append(line.split("`", 2)[1])
            elif line.startswith("("):
                integers = line[1:].split(",", len(id_fields) + 1)
                if not any(int(integers[index + 1]) in actor_ids for index in range(len(id_fields))):
                    continue
                values = SQL_VALUE.findall(line.strip()[1:-2])
                if len(values) != len(columns):
                    raise ValueError(f"SQL row shape mismatch in {path}")
                row = {}
                for field in fields:
                    value = values[columns.index(field)]
                    if field == "ScriptName":
                        row[field] = value[1:-1] if value.startswith("'") else None
                    elif field.startswith("position_") or field == "wander_distance":
                        row[field] = float(value)
                    else:
                        row[field] = int(value)
                for key in id_fields:
                    if row[key] in actor_ids:
                        yield row[key], row


def map_data(sources):
    areas, floors = defaultdict(list), defaultdict(list)
    world, _ = dbc(sources / "WorldMapArea.dbc")
    for area, map_id, area_id, _, left, right, top, bottom, *_ in world:
        if area_id:
            bounds = tuple(map(dbc_float, (left, right, top, bottom)))
            areas[map_id].append((area, area_id, bounds))
    dungeons, _ = dbc(sources / "DungeonMap.dbc")
    for _, map_id, floor, min_x, max_x, min_y, max_y, *_ in dungeons:
        floors[map_id].append((floor, tuple(map(dbc_float, (max_x, min_x, max_y, min_y)))))
    maps, _ = dbc(sources / "Map.dbc")
    return areas, floors, {row[0]: row[2] for row in maps}


def actor_point(records, kind, areas, floors, map_types):
    if len(records) != 1:
        return None
    spawn = records[0]
    if spawn["phaseMask"] != 1 or spawn["spawntimesecs"] <= 0:
        return None
    if kind == "npc" and (spawn["MovementType"] or spawn["wander_distance"] or spawn["ScriptName"]):
        return None

    map_id, x, y = (spawn[key] for key in ("map", "position_x", "position_y"))
    matching = []
    for area, area_id, bounds in areas[map_id]:
        position = point_in_rectangle(x, y, bounds)
        if position:
            if area == 504:  # Dalaran's vertical layers overlap in this coordinate system.
                return None
            priority = 0 if spawn["areaId"] == area_id else 1 if spawn["zoneId"] == area_id else 2
            extent = (bounds[0] - bounds[1]) * (bounds[2] - bounds[3])
            matching.append((priority, extent, area, position))

    if map_types.get(map_id) != 0 and floors[map_id]:
        locations = [(floor, point_in_rectangle(x, y, bounds)) for floor, bounds in floors[map_id]]
        locations = [(floor, position) for floor, position in locations if position]
        if len(areas[map_id]) == 1 and len(locations) == 1:
            (area, _, _), ((floor, (map_x, map_y)),) = areas[map_id][0], locations
            return {"areaID": area, "floor": floor, "x": map_x, "y": map_y, "precision": "spawn"}
        return None
    if matching:
        _, _, area, (map_x, map_y) = min(matching)
        return {"areaID": area, "x": map_x, "y": map_y, "precision": "spawn"}


def source_actors(sources, quests):
    routes = {"starts": defaultdict(set), "ends": defaultdict(set)}
    events = defaultdict(set)
    item_rows = list(read_sql(sources / "item_template.sql", ("entry", "name", "startquest")))
    names = {"item": {row["entry"]: row["name"] for row in item_rows}}
    for row in item_rows:
        if row["startquest"] in quests:
            routes["starts"][row["startquest"]].add(("item", row["entry"]))
    for kind in ("npc", "object"):
        table = KINDS[kind]
        for route, relation in (("starts", "queststarter"), ("ends", "questender")):
            filename = sources / f"{table}_{relation}.sql"
            for row in read_sql(filename, ("id", "quest")):
                if row["quest"] in quests:
                    routes[route][row["quest"]].add((kind, row["id"]))
        filename = sources / f"game_event_{table}_quest.sql"
        for row in read_sql(filename, ("id", "quest", "eventEntry")):
            if row["quest"] in quests:
                routes["starts"][row["quest"]].add((kind, row["id"]))
                events[row["quest"]].add(row["eventEntry"])

    actor_ids = defaultdict(set)
    for entries in routes.values():
        for actors in entries.values():
            for kind, id_ in actors:
                actor_ids[kind].add(id_)
    geography = map_data(sources)
    actors_by_kind = {}
    for kind, ids in actor_ids.items():
        table = KINDS[kind]
        if kind != "item":
            source = sources / f"{table}_template.sql"
            names[kind] = {row["entry"]: row["name"] for row in read_sql(source, ("entry", "name"), ids)}
        localizations = defaultdict(dict)
        locale_field = "name" if kind == "object" else "Name"
        id_field = "ID" if kind == "item" else "entry"
        for row in read_sql(sources / f"{table}_template_locale.sql", (id_field, "locale", locale_field), ids):
            if row[locale_field]:
                localizations[row[id_field]][row["locale"]] = row[locale_field]
        spawns = defaultdict(list)
        if kind != "item":
            for actor_id, record in read_spawns(sources / f"{table}.sql", kind, ids):
                spawns[actor_id].append(record)
        actors_by_kind[kind] = {}
        for id_ in sorted(ids):
            actor = {"kind": kind, "id": id_, "name": names[kind][id_]}
            if localizations[id_]:
                actor["names"] = dict(sorted(localizations[id_].items()))
            if point := actor_point(spawns[id_], kind, *geography):
                actor["map"] = point
            actors_by_kind[kind][id_] = actor
    return routes, actors_by_kind, names["item"], events


def reward_data(sources):
    xp, _ = dbc(sources / "QuestXP.dbc")
    reputation, _ = dbc(sources / "QuestFactionReward.dbc")
    spells, _ = dbc(sources / "Spell.dbc")
    factions, faction_name = dbc(sources / "Faction.dbc")
    return ({row[0]: row[1:] for row in xp}, {row[0]: row[1:] for row in reputation},
            {row[0] for row in spells}, {row[0]: faction_name(row[23]) for row in factions})


def base_xp(value):
    if value <= 100:
        return 5 * ((value + 2) // 5)
    if value <= 500:
        return 10 * ((value + 5) // 10)
    if value <= 1000:
        return 25 * ((value + 12) // 25)
    return 50 * ((value + 25) // 50)


def reward_row(quest, item_names, xp, reputation, spells, factions):
    result = {"questLevel": quest["QuestLevel"]}
    rewards = []
    for choice, id_field, amount_field, maximum in ((False, "RewardItem", "RewardAmount", 4),
                                                     (True, "RewardChoiceItemID", "RewardChoiceItemQuantity", 6)):
        for index in range(1, maximum + 1):
            id_, amount = quest[f"{id_field}{index}"], quest[f"{amount_field}{index}"]
            if id_ in item_names and amount:
                reward = {"id": id_, "count": amount, "name": item_names[id_]}
                if choice:
                    reward["choice"] = True
                rewards.append(reward)
    if rewards:
        result["items"] = rewards
    money = quest["RewardMoney"]
    if money < 0:
        result["cost"] = -money
    elif money > 0 and not quest["RewardMoneyDifficulty"]:
        result["money"] = money
    if template := xp.get(quest["QuestLevel"]):
        if amount := base_xp(template[quest["RewardXPDifficulty"]]):
            result["xpBase"] = amount
    reputations = []
    for index in range(1, 6):
        faction = quest[f"RewardFactionID{index}"]
        if faction not in factions:
            continue
        value = quest[f"RewardFactionValue{index}"]
        override = quest[f"RewardFactionOverride{index}"]
        amount = override / 100 if override else reputation[2 if value < 0 else 1][abs(value)]
        if amount:
            reputations.append({"faction": faction, "name": factions[faction], "amount": amount})
    if reputations:
        result["reputation"] = reputations
    display_spell = quest["RewardDisplaySpell"]
    if display_spell in spells:
        result["displaySpell"] = display_spell
    reward_spell = quest["RewardSpell"]
    if reward_spell in spells and reward_spell != display_spell:
        result["rewardSpell"] = reward_spell
    return result


def generate(sources, executable, output):
    verify_inputs(sources)
    process = subprocess.run([executable, "-e", CATALOGUE_IDS], cwd=ROOT, check=True, capture_output=True, text=True)
    ids = set(map(int, process.stdout.split()))
    quests = {row["ID"]: row for row in read_sql(sources / "quest_template.sql", QUEST_FIELDS, ids)}
    if set(quests) != ids:
        raise ValueError(f"Unmatched quest details: {sorted(ids - set(quests))}")
    routes, actor_tables, item_names, events = source_actors(sources, quests)
    rewards = reward_data(sources)
    counts = Counter()
    with output.open("w", encoding="utf-8") as stream:
        stream.write(f"""-- Généré par tools/generate_quest_reference.py.
-- Relations et récompenses de base AzerothCore {COMMIT} (GPL-2.0).
-- Les repères disponibles sont des positions de référence, projetées avec les tables du client 12340.
-- L’expérience, l’argent et la réputation varient selon le niveau et les réglages du serveur.
local actors = {{
""")
        for kind, actors in sorted(actor_tables.items()):
            stream.write(f"    {kind} = {{\n")
            for id_, actor in actors.items():
                stream.write(f"        [{id_}] = {lua(actor)},\n")
                counts["mapped actors"] += "map" in actor
            stream.write("    },\n")
        stream.write("}\n\nDungeonCodex.QuestReference = {\n")
        for id_, quest in sorted(quests.items()):
            record = reward_row(quest, item_names, *rewards)
            if events[id_]:
                record["events"] = sorted(events[id_])
            counts.update(record.keys())
            fields = []
            for key, all_routes in routes.items():
                quest_routes = sorted(all_routes[id_])
                if quest_routes:
                    counts[key] += 1
                    counts[f"mapped {key}"] += any("map" in actor_tables[kind][actor_id] for kind, actor_id in quest_routes)
                    values = ", ".join(f"actors.{kind}[{actor_id}]" for kind, actor_id in quest_routes)
                    fields.append(f"{key} = {{{values}}}")
            fields.extend(f"{key} = {lua(value)}" for key, value in record.items())
            stream.write(f"    [{id_}] = {{{', '.join(fields)}}},\n")
        stream.write("}\n")
    print(len(quests), "quest reference rows;", sum(map(len, actor_tables.values())), "distinct actors")
    print(dict(sorted(counts.items())))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sources", type=Path, required=True, help=f"Pinned AzerothCore {COMMIT} SQL and build 12340 DBC")
    parser.add_argument("--lua", default="lua5.1", help="Lua 5.1 executable")
    parser.add_argument("--output", type=Path, default=ROOT / "Database" / "QuestReference.lua")
    args = parser.parse_args()
    generate(args.sources, args.lua, args.output)


if __name__ == "__main__":
    main()
