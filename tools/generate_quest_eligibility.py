#!/usr/bin/env python3
"""Build structured eligibility for the journal's quest details from pinned world data."""

import argparse
from collections import Counter, defaultdict
import hashlib
from itertools import product
from pathlib import Path
import subprocess

from locales.generate_world_locales import read_sql

ROOT = Path(__file__).resolve().parents[1]
COMMIT = "0cb60ead1d8458f9f00df67d9444e71f29038894"
CHECKSUMS = {
    "quest_template": "5dc7e6c92ea6875a5fc68cf5d3e33150e86cda5819a11af0c59217b24c63a37f",
    "quest_template_addon": "ca1081203af9dc5ab9b948d94652a66674d116ce387f629595ec38f89c4af5d2",
    "conditions": "1a40806e454211118e0b459e09eb70e0e09807987ead6b321bbd371b93ffeb7d",
    "disables": "59615f7d15a5c4155efd6d6947136fba0ed6a42fb15e905a953f4cbff6d6f4d0",
}
ALLIANCE_RACES, HORDE_RACES = 1101, 690
SEASONAL_SORTS = {-22, -284, -366, -369, -370, -374, -376}
PROFESSION_SPELLS = {164: 2018, 171: 2259, 186: 2575}
CATALOGUE_IDS = '''DungeonCodex = {}
dofile("Database/QuestDetails.lua")
for id in pairs(DungeonCodex.QuestDetails) do print(id) end'''


def repeatability(quest, addon):
    flags, special = quest["Flags"], addon["SpecialFlags"]
    if flags & 0x1000:
        return "daily"
    if flags & 0x8000:
        return "weekly"
    if special & 0x10:
        return "monthly"
    if special & 1:
        return "repeatable"
    if quest["QuestSortID"] in SEASONAL_SORTS:
        return "seasonal"
    return "once"


def source_data(sources):
    for table, checksum in CHECKSUMS.items():
        path = sources / f"{table}.sql"
        if hashlib.sha256(path.read_bytes()).hexdigest() != checksum:
            raise ValueError(f"{path} does not match AzerothCore {COMMIT}")

    quest_fields = ("ID", "MinLevel", "AllowableRaces", "Flags", "QuestSortID", "TimeAllowed",
                    "RewardNextQuest", "RequiredFactionId2", "RequiredFactionValue2")
    addon_fields = ("ID", "MaxLevel", "AllowableClasses", "PrevQuestID", "NextQuestID", "ExclusiveGroup",
                   "BreadcrumbForQuestId", "RequiredSkillID", "RequiredSkillPoints", "RequiredMinRepFaction",
                   "RequiredMinRepValue", "RequiredMaxRepFaction", "RequiredMaxRepValue", "SpecialFlags")
    quests = {row["ID"]: row for row in read_sql(sources / "quest_template.sql", quest_fields)}
    addons = {row["ID"]: row for row in read_sql(sources / "quest_template_addon.sql", addon_fields)}
    disabled = {row["entry"] for row in read_sql(sources / "disables.sql", ("sourceType", "entry"), {1})}
    condition_fields = ("SourceGroup", "SourceEntry", "ElseGroup", "ConditionTypeOrReference", "ConditionTarget",
                        "ConditionValue1", "ConditionValue2", "NegativeCondition", "ScriptName")
    # SourceType 19 is the offer condition set tested by Player::CanTakeQuest.
    offers = defaultdict(lambda: defaultdict(list))
    for row in read_sql(sources / "conditions.sql", condition_fields, {19}):
        if row["SourceGroup"] == 0:
            offers[row["SourceEntry"]][row["ElseGroup"]].append(row)
    return quests, addons, disabled, offers


def prerequisite_paths(quests, addons, disabled, offers):
    previous, exclusive = defaultdict(set), defaultdict(set)
    for id_, addon in addons.items():
        if abs(addon["PrevQuestID"]) in quests:
            previous[id_].add(addon["PrevQuestID"])
        if addon["NextQuestID"] in quests:
            previous[addon["NextQuestID"]].add(id_)
        if addon["ExclusiveGroup"] < 0:
            exclusive[addon["ExclusiveGroup"]].add(id_)

    stable_history = {
        id_ for id_, quest in quests.items() if id_ in addons and id_ not in disabled
        and repeatability(quest, addons[id_]) == "once"
    }
    paths, unresolved = {}, defaultdict(set)
    for id_ in quests:
        quest_paths = []
        for candidate in sorted(previous[id_]):
            if candidate <= 0 or candidate not in addons:
                unresolved[id_].add("nonrewarded prerequisite")
                quest_paths.append(set())
                continue
            group = addons[candidate]["ExclusiveGroup"]
            members = exclusive[group] if group < 0 else {candidate}
            if not members <= stable_history:
                unresolved[id_].add("reset-sensitive or disabled prerequisite")
            if group < 0 and len(previous[id_]) > 1:
                # The server may reject an incomplete negative exclusive group before testing other routes.
                unresolved[id_].add("ordered exclusive prerequisite paths")
            quest_paths.append(members & stable_history)

        condition_paths = []
        for conditions in offers[id_].values():
            branch = set()
            for row in conditions:
                kind = row["ConditionTypeOrReference"]
                subject = row["ConditionValue1"]
                rewarded = kind == 8 or kind == 47 and row["ConditionValue2"] == 64
                if row["ConditionTarget"] == 0 and not row["NegativeCondition"] and not row["ScriptName"]:
                    if rewarded and subject in stable_history:
                        branch.add(subject)
                        continue
                    if kind == 0:
                        continue
                unresolved[id_].add(f"offer condition {kind}")
            condition_paths.append(branch)

        combined = {frozenset(ancestor_path | offer) for ancestor_path, offer in
                    product(quest_paths or [set()], condition_paths or [set()])}
        mandatory = set.intersection(*(set(branch) for branch in combined))
        remaining = {branch - mandatory for branch in combined}
        extras = [branch for branch in remaining if not any(other < branch for other in remaining)]
        paths[id_] = (sorted(mandatory), sorted([sorted(branch) for branch in extras if branch]))
    return paths, unresolved


def eligibility_row(id_, quests, addons, paths, unresolved, previous_chain, reverse_breadcrumbs, disabled):
    quest, addon = quests[id_], addons[id_]
    required, alternative = paths[id_]
    record = {"minLevel": quest["MinLevel"], "repeatability": repeatability(quest, addon)}
    if addon["MaxLevel"]:
        record["maxLevel"] = addon["MaxLevel"]
    if addon["AllowableClasses"]:
        record["classMask"] = addon["AllowableClasses"]
    races = quest["AllowableRaces"]
    if races and races != (ALLIANCE_RACES | HORDE_RACES):
        record["raceMask"] = races
        if races & ~ALLIANCE_RACES == 0:
            record["faction"] = "Alliance"
        elif races & ~HORDE_RACES == 0:
            record["faction"] = "Horde"

    if skill := addon["RequiredSkillID"]:
        rank = addon["RequiredSkillPoints"]
        record["skill"] = {"id": skill, "rank": rank}
        if skill == 762 and rank == 300:
            record["skill"].update(spellID=34091, rankSpell=True)
        elif skill in PROFESSION_SPELLS:
            record["skill"]["spellID"] = PROFESSION_SPELLS[skill]
        else:
            unresolved[id_].add("native skill identity unavailable")

    reputation = defaultdict(dict)
    if faction := addon["RequiredMinRepFaction"]:
        reputation[faction]["min"] = addon["RequiredMinRepValue"]
    if faction := addon["RequiredMaxRepFaction"]:
        reputation[faction]["max"] = addon["RequiredMaxRepValue"]
    if faction := quest["RequiredFactionId2"]:
        ceiling = quest["RequiredFactionValue2"]
        reputation[faction]["max"] = min(ceiling, reputation[faction].get("max", ceiling))
    if reputation:
        record["reputation"] = [{"id": faction, **bounds} for faction, bounds in sorted(reputation.items())]

    if required:
        record["prerequisites"] = required
    if alternative:
        record["previousAny"] = [{"finished": branch} for branch in alternative]
    if id_ in disabled:
        unresolved[id_].add("disabled in source")
    if quest["QuestSortID"] in SEASONAL_SORTS:
        unresolved[id_].add("seasonal event state")
    if addon["ExclusiveGroup"] > 0:
        unresolved[id_].add("exclusive offer state")
    if addon["BreadcrumbForQuestId"] or id_ in reverse_breadcrumbs:
        unresolved[id_].add("breadcrumb offer state")
    if quest["TimeAllowed"]:
        unresolved[id_].add("timed quest journal state")
    if previous_chain[id_] - set(required):
        unresolved[id_].add("previous chain active exclusion")
    successor = quest["RewardNextQuest"]
    if successor in paths and id_ not in paths[successor][0]:
        unresolved[id_].add("next chain active/completed exclusion")
    if unresolved[id_]:
        record["unverified"] = True
    return record


def lua(value):
    if isinstance(value, dict):
        return "{" + ", ".join(f"{key} = {lua(item)}" for key, item in value.items()) + "}"
    if isinstance(value, list):
        return "{" + ", ".join(lua(item) for item in value) + "}"
    if isinstance(value, str):
        return '"' + value + '"'
    if isinstance(value, bool):
        return "true" if value else "false"
    return str(value)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sources", type=Path, required=True, help=f"SQL dumps at AzerothCore {COMMIT}")
    parser.add_argument("--lua", default="lua5.1", help="Lua 5.1 executable")
    parser.add_argument("--output", type=Path, default=ROOT / "Database" / "QuestEligibility.lua")
    args = parser.parse_args()

    observed = subprocess.run([args.lua, "-e", CATALOGUE_IDS], cwd=ROOT, check=True, capture_output=True, text=True)
    ids = sorted(map(int, observed.stdout.split()))
    quests, addons, disabled, offers = source_data(args.sources)
    paths, unresolved = prerequisite_paths(quests, addons, disabled, offers)
    previous_chain = defaultdict(set)
    for id_, quest in quests.items():
        if quest["RewardNextQuest"]:
            previous_chain[quest["RewardNextQuest"]].add(id_)
    reverse_breadcrumbs = {row["BreadcrumbForQuestId"] for row in addons.values() if row["BreadcrumbForQuestId"]}
    records = {id_: eligibility_row(id_, quests, addons, paths, unresolved, previous_chain, reverse_breadcrumbs,
                                   disabled) for id_ in ids}
    with args.output.open("w", encoding="utf-8") as output:
        output.write(f"""-- Généré par tools/generate_quest_eligibility.py.
-- AzerothCore {COMMIT} (GPL-2.0), tables quest_template, quest_template_addon, conditions, disables.
-- Sémantique : PlayerQuest.cpp (CanTakeQuest), ObjectMgr.cpp (LoadQuests), ConditionMgr.cpp, QuestDef.h.
-- Les rangs de métier utilisent les sorts du client 12340. Réputation minimale incluse, maximale exclue.
-- Prerequisites exige toutes les remises. PreviousAny exige tous les IDs d’au moins une branche.
-- La périodicité ne prouve pas qu’une quête a été réinitialisée sur le serveur.
DungeonCodex.QuestEligibility = {{
""")
        for id_, record in records.items():
            output.write(f"    [{id_}] = {lua(record)},\n")
        output.write("}\n")
    print(len(records), "quest eligibility records")
    print("Fields:", dict(Counter(key for record in records.values() for key in record)))
    print("Repeatability:", dict(Counter(record["repeatability"] for record in records.values())))
    print("Unchecked cases:", dict(sorted(Counter(case for id_ in ids for case in unresolved[id_]).items())))


if __name__ == "__main__":
    main()
