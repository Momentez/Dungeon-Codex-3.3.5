#!/usr/bin/env python3
"""Compare each Dungeon Codex loot scope with AzerothCore and TrinityCore 3.3.5a dumps."""

import argparse
from collections import Counter, defaultdict
from functools import lru_cache
import json
from pathlib import Path
import subprocess
import sys
from typing import NamedTuple

from routes import (CHEST_CONTAINERS, CHEST_ONLY, CHESTS, CORPSES, CORPSE_CONDITIONS, EVENT_QUEUES, HARD_MASKS,
                    SKINNING, TEMPORARY_WEAPONS, ZONE_CREATURES, ZONE_MODE_OBJECTS, ZONE_OBJECTS)
from sources import LOOT_TYPES, dbc, digest, display_icons, load_tables


ROOT = Path(__file__).resolve().parents[2]
MODE_INDEX = {"n5": 0, "h5": 1, "n10": 0, "n25": 1, "h10": 2, "h25": 3, "n20": 0, "n40": 0}


def load_catalogue(tree, lua):
    report = subprocess.run([lua, str(Path(__file__).with_name("catalogue.lua"))], cwd=tree,
                            text=True, capture_output=True)
    if report.returncode:
        raise ValueError(f"Could not load loot catalogue from {tree}:\n{report.stderr.rstrip()}")
    instances = []
    for tag, *parts in (row.split("\t") for row in report.stdout.splitlines()):
        if tag == "map":
            id, slug, expansion, kind, name, modes = parts
            instance = {"map_id": int(id), "instance_id": slug, "expansion": expansion, "kind": kind,
                        "name": name, "modes": modes.split(","), "encounters": [], "loot": []}
            instances.append(instance)
            scope = instance
        elif tag == "boss":
            id, name, actors, aliases, modes, wing, kind, variant_group, kill_spells, source_spells = parts
            scope = {"npc_id": int(id), "name": name, "npc_ids": integers(actors), "aliases": integers(aliases),
                     "modes": modes.split(","), "wing": wing, "kind": kind, "variant_group": variant_group,
                     "kill_spell_ids": integers(kill_spells), "kill_source_spell_ids": integers(source_spells),
                     "loot": []}
            instance["encounters"].append(scope)
        elif tag == "item":
            id, modes, faction, rewarded_quest, control_zone, item_level, source_kind, temporary = parts
            scope["loot"].append({"id": int(id), "modes": modes.split(","), "faction": faction or None,
                                  "rewarded_quest_id": int(rewarded_quest) if rewarded_quest else None,
                                  "control_zone_id": int(control_zone) if control_zone else None,
                                  "item_level": int(item_level), "source_kind": source_kind or None,
                                  "temporary": temporary == "true"})
        else:
            raise ValueError(f"Unknown catalogue row {tag}")
    return instances


def integers(field):
    return list(map(int, field.split(","))) if field else []


def grouped(rows, key):
    result = defaultdict(list)
    for row in rows:
        result[row[key]].append(row)
    return result


def indexed(rows, key):
    return {row[key]: row for row in rows}


class Step(NamedTuple):
    table: str
    entry: int
    item: int
    reference: int
    group: int
    mask: int
    quest_required: int
    minimum: int
    maximum: int
    generic: bool


class Route(NamedTuple):
    table: str
    actor_id: int
    template_id: int
    loot_id: int
    condition: str
    masks: dict
    allowed_items: frozenset | None = None


def is_generic_reference(row):
    reference = abs(row["Reference"])
    text = (row["Comment"] or "").lower()
    return (1000000 <= reference < 1300000 or 24000 <= reference <= 24093
            or "world loot" in text or "world drop" in text)


class World:
    def __init__(self, path, core, map_ids):
        tables, self.hashes = load_tables(path)
        self.core = core
        self.npcs = indexed(tables["creature_template"], "entry")
        self.objects = indexed(tables["gameobject_template"], "entry")
        self.items = indexed(tables["item_template"], "entry")
        self.encounter_credits = indexed(tables.get("instance_encounters", []), "entry")
        self.tables = {kind: grouped(tables.get(f"{kind}_loot_template", []), "Entry") for kind in LOOT_TYPES}
        self.queues = grouped(tables.get("lfg_dungeon_rewards", []), "dungeonId")
        self.tables["quest"] = defaultdict(list)
        for quest in tables.get("quest_template", []):
            for index in range(1, 5):
                id = quest[f"RewardItem{index}"]
                if id:
                    reward = quest[f"RewardAmount{index}"]
                    self.tables["quest"][quest["ID"]].append({"Item": id, "MinCount": reward, "MaxCount": reward,
                            "Reference": 0, "QuestRequired": 0, "LootMode": 1, "GroupId": 0, "Comment": None})
        self.conditions = defaultdict(list)
        self.condition_templates = defaultdict(list)
        for row in tables["conditions"]:
            source_type = row["SourceTypeOrReferenceId"]
            if source_type < 0:
                self.condition_templates[-source_type].append(row)
            elif source_type in LOOT_TYPES.values():
                self.conditions[source_type, row["SourceGroup"], row["SourceEntry"]].append(row)
        self.spawns = {kind: grouped((row for row in tables.get(kind, []) if row["map"] in map_ids), "map")
                       for kind in ("creature", "gameobject")}
        self.events = {kind: grouped(tables.get(f"game_event_{kind}", []), "guid") for kind in self.spawns}
        self.anomalies = set()
        self.table_counts = {name: len(rows) for name, rows in tables.items()}

    def npc_variant(self, id, index, raid):
        npc = self.npcs.get(id)
        if npc is None:
            return None
        while index:
            variant = npc[f"difficulty_entry_{index}"]
            if variant in self.npcs:
                return self.npcs[variant]
            index -= 2 if raid and index >= 2 else 1
        return npc

    @lru_cache(maxsize=None)
    def flatten(self, kind, entry, group=0, ancestors=()):
        key = (kind, entry, group)
        if key in ancestors:
            self.anomalies.add(("reference_cycle", *key))
            return ()
        rows = self.tables[kind].get(entry)
        if rows is None:
            self.anomalies.add(("missing_table", *key))
            return ()
        if group and not any(row["GroupId"] == group and not row["Reference"] for row in rows):
            self.anomalies.add(("missing_target_group", *key))
        paths = []
        for row in rows:
            if not row["LootMode"]:
                continue
            reference = abs(row["Reference"])
            if group and (row["GroupId"] != group or reference):
                continue
            step = Step(kind, entry, row["Item"], reference, row["GroupId"], row["LootMode"], row["QuestRequired"],
                        row["MinCount"], row["MaxCount"], is_generic_reference(row))
            if reference:
                # AC groups the reference in the current template and evaluates the whole target.
                # TC puts references outside the current group and uses GroupId in the target.
                next_group = row["GroupId"] if self.core == "tc" else 0
                for tail in self.flatten("reference", reference, next_group, (*ancestors, key)):
                    paths.append((step, *tail))
            elif row["Item"] in self.items:
                paths.append((step,))
            else:
                self.anomalies.add(("unknown_item", kind, entry, row["Item"]))
        return tuple(paths)

    def expanded_condition(self, row, ancestors=()):
        entry = row["ConditionTypeOrReference"]
        record = {
            "else_group": row["ElseGroup"], "type": entry, "target": row["ConditionTarget"],
            "negative": bool(row["NegativeCondition"]), "script": row["ScriptName"] or None,
            "values": [row[f"ConditionValue{i}"] for i in range(1, 4)], "source_id": row["SourceId"],
        }
        if entry < 0:
            reference = -entry
            if reference in ancestors:
                self.anomalies.add(("condition_cycle", "conditions", reference, 0))
            elif reference in self.condition_templates:
                record["reference_conditions"] = [self.expanded_condition(child, (*ancestors, reference))
                                                  for child in self.condition_templates[reference]]
            else:
                self.anomalies.add(("missing_condition", "conditions", reference, 0))
        return record

    def path_conditions(self, path):
        conditions = []
        for index, step in enumerate(path):
            rows = self.conditions.get((LOOT_TYPES.get(step.table), step.entry, step.item), ())
            if rows:
                conditions.append({"path_index": index, "rules": [self.expanded_condition(row) for row in rows]})
        return conditions

    def chest(self, entry, condition=""):
        row = self.objects.get(entry)
        if row and row["type"] in (3, 25) and row["Data1"]:
            return Route("gameobject", entry, entry, row["Data1"], condition, {1: "Default"})
        self.anomalies.add(("unavailable_chest", "gameobject", entry, 0))
        return None

    def corpse(self, id, index, raid, condition="", masks=None, kind="creature"):
        row = self.npc_variant(id, index, raid)
        if row is None:
            self.anomalies.add(("unknown_npc", kind, id, 0))
            return None
        field = {"creature": "lootid", "skinning": "skinloot", "pickpocketing": "pickpocketloot"}[kind]
        if row[field]:
            return Route(kind, id, row["entry"], row[field], condition, masks or {1: "Default"})
        return None


def chest_record(record):
    return (record, "") if isinstance(record, int) else record


def template_index(instance, mode):
    if instance["kind"] == "raid" and instance["expansion"] != "wotlk":
        return 0
    return MODE_INDEX[mode]


def boss_routes(world, instance, boss, index):
    npc = boss["npc_id"]
    raid = instance["kind"] == "raid"
    if npc not in CHEST_ONLY:
        actors = CORPSES.get(npc, [id for id in boss["npc_ids"] if id not in boss["aliases"]])
        for actor in actors:
            yield world.corpse(actor, index, raid, CORPSE_CONDITIONS.get(npc, {}).get(actor, ""), HARD_MASKS.get(npc))
    chests = CHESTS.get(npc, ())
    if index < len(chests):
        for record in chests[index]:
            yield world.chest(*chest_record(record))
    if npc in SKINNING:
        yield world.corpse(npc, index, raid, "Skinning after the fight", kind="skinning")
    if npc == 19622:
        for weapon, item in TEMPORARY_WEAPONS.items():
            route = world.corpse(weapon, index, raid, "Temporary animated weapon")
            if route:
                yield route._replace(allowed_items=frozenset((item,)))
    if reward := CHEST_CONTAINERS.get((npc, index)):
        item, condition = reward
        if item in world.tables["item"]:
            yield Route("item", item, item, item, condition, {1: "Default"})
    if not index and npc in EVENT_QUEUES:
        yield from queue_rewards(world, EVENT_QUEUES[npc])


def queue_rewards(world, queue_id):
    for row in world.queues.get(queue_id, ()):
        quest_id = row["firstQuestId"]
        if quest_id in world.tables["quest"]:
            condition = f"Daily Dungeon Finder event reward (LFG {queue_id}, quest {quest_id})"
            yield Route("quest", queue_id, quest_id, quest_id, condition, {1: "Default"})
            for reward in world.tables["quest"][quest_id]:
                item = reward["Item"]
                if item in world.tables["item"]:
                    yield Route("item", item, item, item, condition + ", after opening the reward", {1: "Default"})


def zone_routes(world, instance, index):
    npc_ids = {npc for boss in instance["encounters"] for npc in boss["npc_ids"]}
    bosses = {boss["npc_id"] for boss in instance["encounters"]}
    object_ids = {chest_record(record)[0] for boss in bosses for entries in CHESTS.get(boss, ()) for record in entries}
    map_id = instance["map_id"]
    zone_objects = (*ZONE_OBJECTS.get(map_id, ()), *ZONE_MODE_OBJECTS.get(map_id, ((), (), (), ()))[index])
    assigned_objects = object_ids | {id for id, _ in zone_objects}
    seen = set()
    for kind, spawns in world.spawns.items():
        for spawn in spawns.get(map_id, ()):
            if not spawn["spawnMask"] & (1 << index):
                continue
            events = sorted({row["eventEntry"] for row in world.events[kind].get(spawn["guid"], ())})
            condition = f"Event IDs {events}" if events else ""
            if kind == "creature":
                for field in ("id", "id1", "id2", "id3"):
                    id = spawn.get(field)
                    if id and id not in npc_ids and (kind, id, condition) not in seen:
                        seen.add((kind, id, condition))
                        yield world.corpse(id, index, instance["kind"] == "raid", condition)
                        yield world.corpse(id, index, instance["kind"] == "raid", condition, kind="skinning")
            elif spawn["id"] not in assigned_objects and world.objects.get(spawn["id"], {}).get("type") in (3, 25):
                id = spawn["id"]
                if (kind, id, condition) not in seen:
                    seen.add((kind, id, condition))
                    if world.objects[id]["Data1"]:
                        yield world.chest(id, condition)
    for object_id, condition in zone_objects:
        yield world.chest(object_id, condition)
    for id, required_index, condition in ZONE_CREATURES.get(map_id, ()):
        if required_index is None or required_index == index:
            yield world.corpse(id, index, instance["kind"] == "raid", condition)


def reconcile_routes(world, routes, detailed=False):
    raw, supported, specific = set(), set(), set()
    result = []
    for route in routes:
        if route is None:
            continue
        candidate_ids, generic_ids, conditional_ids, path_details = set(), set(), set(), []
        for path in world.flatten(route.table, route.loot_id):
            item = path[-1].item
            if route.allowed_items is not None and item not in route.allowed_items:
                continue
            raw.add(item)
            candidate_ids.add(item)
            contexts = [label for mask, label in route.masks.items() if all(step.mask & mask for step in path)]
            generic = any(step.generic for step in path)
            conditions = world.path_conditions(path)
            gated = (conditions or route.condition or any(step.quest_required or not step.mask & 1 for step in path)
                     or world.items[item]["FlagsExtra"] & 3)
            if contexts:
                supported.add(item)
                if not generic:
                    specific.add(item)
            if generic:
                generic_ids.add(item)
            if gated:
                conditional_ids.add(item)
            if detailed or gated:
                path_details.append({"item_id": item, "path": path, "contexts": contexts, "conditions": conditions})
        proof = {"kind": route.table, "actor_id": route.actor_id, "template_id": route.template_id,
                 "loot_entry": route.loot_id, "source_condition": route.condition or None,
                 "item_ids": sorted(candidate_ids), "generic_ids": sorted(generic_ids),
                 "conditional_ids": sorted(conditional_ids), "paths": path_details}
        result.append(proof)
    return raw, supported, specific, result


def compare(worlds, route_fn, scope, mode, detailed):
    current_rows = [row for row in scope["loot"] if mode in row["modes"]]
    current = {row["id"] for row in current_rows}
    ac, ac_reachable, ac_specific, ac_routes = reconcile_routes(worlds["ac"], route_fn(worlds["ac"]), detailed)
    tc, tc_reachable, tc_specific, tc_routes = reconcile_routes(worlds["tc"], route_fn(worlds["tc"]), detailed)
    common = ac & tc
    data = {"current": current, "common": common, "ac_only": ac - tc, "tc_only": tc - ac,
            "missing_common": common - current, "unmatched_current": current - (ac | tc),
            "outside_known_masks": current - (ac_reachable | tc_reachable),
            "common_script_masks": ac_reachable & tc_reachable, "common_specific": ac_specific & tc_specific,
            "missing_common_specific": (ac_specific & tc_specific) - current}
    duplicates = Counter(row["id"] for row in current_rows)
    return {**{key: sorted(ids) for key, ids in data.items()}, "duplicate_current": sorted(id for id in duplicates if duplicates[id] > 1),
            "current_rows": current_rows, "ac_routes": ac_routes, "tc_routes": tc_routes}


def catalogue_slots(worlds, instance, rows, text_at):
    slots = []
    creatures = {id: boss["npc_id"] for boss in instance["encounters"] for id in boss["npc_ids"]}
    spells = {id: boss["npc_id"] for boss in instance["encounters"]
              for id in boss["kill_spell_ids"] + boss["kill_source_spell_ids"]}
    for dbc_row in rows:
        entry, _, mode, order, idx = dbc_row[:5]
        credits = {}
        for key, world in worlds.items():
            row = world.encounter_credits.get(entry)
            if row:
                actor = (creatures if row["creditType"] == 0 else spells).get(row["creditEntry"])
                credits[key] = {"type": row["creditType"], "id": row["creditEntry"], "journal_actor_id": actor}
        slots.append({"dbc_id": entry, "difficulty_index": mode, "order": order, "index": idx,
                      "name": text_at(dbc_row[5]), "credits": credits})
    return slots


def discover_ranked_creatures(world, instance):
    known = {id for boss in instance["encounters"] for id in boss["npc_ids"]}
    result = set()
    for spawn in world.spawns["creature"].get(instance["map_id"], ()):
        for field in ("id", "id1", "id2", "id3"):
            id = spawn.get(field)
            candidate = world.npcs.get(id)
            if id not in known and candidate and candidate["rank"] in (2, 3, 4) and candidate["lootid"]:
                result.add((id, candidate["rank"], candidate["name"]))
    return sorted(result)


def build_report(args):
    instances = load_catalogue(args.tree.resolve(), args.lua)
    map_ids = {row["map_id"] for row in instances}
    worlds = {key: World(path, key, map_ids) for key, path in {"ac": args.azerothcore, "tc": args.trinity}.items()}
    report = {"schema": 2, "supported_build": 12340, "instances": []}
    enc_rows, enc_text = dbc(args.encounters) if args.encounters else ([], None)
    diff_rows, _ = dbc(args.map_difficulties) if args.map_difficulties else ([], None)
    slots = defaultdict(list)
    map_modes = defaultdict(list)
    for record in enc_rows:
        slots[record[1]].append(record)
    for record in diff_rows:
        map_modes[record[1]].append({"difficulty_index": record[2], "max_players": record[21]})
    item_ids = set()
    summary = Counter()
    for instance in instances:
        row = {key: value for key, value in instance.items() if key not in ("encounters", "loot")}
        row["encounters"] = []
        row["instance_modes"] = {}
        row["ranked_creature_candidates"] = {key: discover_ranked_creatures(world, instance) for key, world in worlds.items()}
        if args.encounters:
            row["client_encounter_slots"] = catalogue_slots(worlds, instance, slots[instance["map_id"]], enc_text)
        if args.map_difficulties:
            row["client_map_difficulties"] = map_modes.get(instance["map_id"], [])
        report["instances"].append(row)
        for boss in instance["encounters"]:
            encounter = {key: value for key, value in boss.items() if key not in ("modes", "loot")}
            encounter["modes"] = {}
            encounter["wowhead_unconsulted"] = [f"https://www.wowhead.com/wotlk{suffix}/npc={boss['npc_id']}#drops"
                                               for suffix in ("", "/fr")]
            row["encounters"].append(encounter)
            for mode in boss["modes"]:
                index = template_index(instance, mode)
                result = compare(worlds, lambda world: boss_routes(world, instance, boss, index),
                                 boss, mode, args.details)
                encounter["modes"][mode] = result
                for key in ("current", "common", "ac_only", "tc_only", "unmatched_current"):
                    item_ids.update(result[key])
                summary["encounter_modes"] += 1
        for mode in instance["modes"]:
            index = template_index(instance, mode)
            result = compare(worlds, lambda world: zone_routes(world, instance, index), instance, mode, False)
            row["instance_modes"][mode] = result
            for key in ("current", "common", "ac_only", "tc_only", "unmatched_current"):
                item_ids.update(result[key])
            summary["instance_modes"] += 1
        summary["maps"] += 1
        summary["encounters"] += len(row["encounters"])
    report["item_containers"] = {}
    for key, world in worlds.items():
        containers = {}
        for item in sorted(item_ids & world.tables["item"].keys()):
            route = Route("item", item, item, item, "When the container is opened", {1: "Default"})
            raw, _, _, details = reconcile_routes(world, [route], args.details)
            containers[item] = details[0]
            item_ids.update(raw)
        report["item_containers"][key] = containers
    icons = display_icons(args.icons) if args.icons else {}
    report["items"] = {key: {id: {**world.items[id], "icon": icons.get(world.items[id]["displayid"])}
                              for id in sorted(item_ids & world.items.keys())} for key, world in worlds.items()}
    report["sources"] = {key: {"hashes": world.hashes, "row_counts": world.table_counts,
                                "anomalies": sorted(world.anomalies)} for key, world in worlds.items()}
    report["client_artifacts"] = {path.name: digest(path) for path in (args.icons, args.encounters, args.map_difficulties) if path}
    report["summary"] = dict(summary)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--azerothcore", required=True, type=Path, help="directory of world SQL files or combined dump")
    parser.add_argument("--trinity", required=True, type=Path, help="extracted TDB 3.3.5 SQL dump")
    parser.add_argument("--tree", default=ROOT, type=Path, help="repository or unpacked addon to examine")
    parser.add_argument("--lua", default="lua5.1")
    parser.add_argument("--icons", type=Path, help="optional build 12340 ItemDisplayInfo.dbc")
    parser.add_argument("--encounters", type=Path, help="optional build 12340 DungeonEncounter.dbc")
    parser.add_argument("--map-difficulties", type=Path, help="optional build 12340 MapDifficulty.dbc")
    parser.add_argument("--details", action="store_true", help="include reference paths of all boss candidates")
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    report = build_report(args)
    with args.output.open("w", encoding="utf-8") as destination:
        json.dump(report, destination, ensure_ascii=False, separators=(",", ":"))
        destination.write("\n")
    print(", ".join(f"{name}={value}" for name, value in report["summary"].items()), file=sys.stderr)


if __name__ == "__main__":
    main()
