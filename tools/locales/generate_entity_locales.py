#!/usr/bin/env python3
"""Generate catalogue quest and item labels from pinned 3.3.5a world tables."""

import argparse
from collections import Counter, defaultdict
import hashlib
import json
from pathlib import Path
import re
import subprocess
import unicodedata

from generate_world_locales import read_sql, SQL_ESCAPE

ROOT = Path(__file__).resolve().parents[2]
HELPER = Path(__file__).with_name("entity_inputs.lua")
REPOSITORY = "https://github.com/azerothcore/azerothcore-wotlk"
COMMIT = "0cb60ead1d8458f9f00df67d9444e71f29038894"
TRINITY_RELEASE = "TDB335.26091"
TRINITY_COMMIT = "fbd20a3cd829617a64c27cdf65ed6cfb5f304a8a"
TRINITY_ASSET = "TDB_full_world_335.26091_2026_09_09"
TRINITY_ARCHIVE_SHA256 = "ed0c50177da912b50c9f386ba8a26254cecfb997ca7fd2e992c25b344e11274f"
TRINITY_SQL_SHA256 = "1a6cc61f52ae9e5022a8b91758abc23183297ebd0d7ff24f3a30ceb49c72252e"
TRINITY_QUEST_ROWS = b"INSERT INTO `quest_template_locale` VALUES "
MYSQL_TEXT = rb"(?:'(?:[^'\\]|\\.)*'|NULL)"
TRINITY_ZH_TITLES = re.compile(rb"\((\d+),'zhTW',(" + MYSQL_TEXT + rb")(?:," + MYSQL_TEXT + rb"){8},(-?\d+|NULL)\)")
LOCALES = ("enUS", "frFR", "deDE", "esES", "esMX", "ruRU", "koKR", "zhCN", "zhTW")
CHECKSUMS = {
    "creature_queststarter": "9c9598115adbc69d8c2d152e0fdb92fbbc727a42417837443d1cee5f3eee0a0a",
    "creature_template": "0066e4fd35b809986dd325487515087f5a95f4ffe50ea03846c8d8bf5196870a",
    "creature_template_locale": "a69dab1fbaefcfbdc453cf64900ed000cb70a6bd9a61453dd689c3918a53b5e2",
    "gameobject_queststarter": "5d497aeacadf10c0fa077590a0020ac9048e259445355e74954cb77d7b38d39b",
    "gameobject_template": "5878b10d2ad512f9385be22a44e6f62f45fb59b7cca0187c13a64e2d14c79140",
    "gameobject_template_locale": "9cfff57b8f278e751e4eacef4012623cbef787aa0f017bb56124d3b00cbe416d",
    "item_template": "bd4859be01946ca1521f7896f558f665e1e1d98890757a3df30e717b62768cc6",
    "item_template_locale": "df7792e44e50627d27ba68151e8c40ab27de8a5ebe7efb145aef75537b13cb27",
    "quest_template": "5dc7e6c92ea6875a5fc68cf5d3e33150e86cda5819a11af0c59217b24c63a37f",
    "quest_template_locale": "d4c7705fecc34f329416364daf23384060069a48af43aa2362bbc235d634d577",
}
ITEM_START_LABELS = {
    "enUS": "Quest-starting item: {}", "frFR": "Objet de départ « {} »",
    "deDE": "Questgegenstand zum Start: {}", "esES": "Objeto que inicia la misión: {}",
    "esMX": "Objeto que inicia la misión: {}", "ruRU": "Предмет, начинающий задание: {}",
    "koKR": "퀘스트 시작 아이템: {}", "zhCN": "任务起始物品：{}", "zhTW": "任務起始物品：{}",
}
OBJECTIVE_PATTERN = re.compile(r"^([A-Za-zÀ-ÿ ]+) « (.*?) »(?: \(×(\d+)\))?(?: à .+?)?\.$")
ITEM_START_PATTERN = re.compile(r"^Objet (?:déclencheur\s*:\s*|de départ\s*«\s*)(.+?)(?:\s*»)?$")


def clean(text):
    return " ".join(text.split()) if text else None


def normalized_label(text):
    return unicodedata.normalize("NFC", clean(text.replace("’", "'"))).casefold()


def catalog_inputs(lua):
    result = subprocess.run([lua, str(HELPER)], cwd=ROOT, capture_output=True, check=True,
                            text=True, encoding="utf-8")
    quests, items = set(), set()
    titles, givers = {}, {}
    objectives = defaultdict(list)
    for line in result.stdout.splitlines():
        kind, raw_id, *fields = line.split("\t")
        id_ = int(raw_id)
        if kind == "item":
            items.add(id_)
        elif kind == "objective":
            objectives[id_].append(fields[0])
        else:
            quests.add(id_)
            if fields[0] and (kind != "prerequisite" or id_ not in titles):
                titles[id_] = fields[0]
            if kind != "prerequisite" and fields[1]:
                givers[id_] = fields[1]
    return quests, items, titles, givers, objectives


def load_names(source, table, index, field, locale_index, locale_field, ids):
    names = {locale: {} for locale in LOCALES}
    for row in read_sql(source / f"{table}.sql", (index, field), ids):
        if value := clean(row[field]):
            names["enUS"][row[index]] = value
    for row in read_sql(source / f"{table}_locale.sql", (locale_index, "locale", locale_field), ids):
        locale = row["locale"]
        if locale in names and (value := clean(row[locale_field])):
            names[locale][row[locale_index]] = value
    return names


def load_trinity_zh_titles(path, missing_ids):
    checksum = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            checksum.update(block)
    if checksum.hexdigest() != TRINITY_SQL_SHA256:
        raise ValueError(f"{path} does not match the extracted {TRINITY_RELEASE} SQL")

    titles = {}
    with path.open("rb") as stream:
        for line in stream:
            if line.startswith(TRINITY_QUEST_ROWS):
                for id_, raw_title, build in TRINITY_ZH_TITLES.findall(line):
                    id_ = int(id_)
                    if id_ in missing_ids and raw_title.startswith(b"'"):
                        if build != b"0":
                            raise ValueError(f"Unexpected source build marker for quest {id_}")
                        title = clean(SQL_ESCAPE.sub(r"\1", raw_title[1:-1].decode("utf-8")))
                        if title:
                            titles[id_] = title
            elif titles:
                break
    return titles


def matching_ids(candidates, original, names):
    original = normalized_label(original)
    return {
        (kind, id_) for kind, id_ in candidates
        if any(value and normalized_label(value) == original
               for value in (names[kind]["frFR"].get(id_), names[kind]["enUS"].get(id_)))
    }


def unique_name(candidates, locale, names):
    labels = {value for kind, id_ in candidates if (value := names[kind][locale].get(id_))}
    return labels.pop() if len(labels) == 1 else None


def localized_giver(original, routes, locale, names):
    if not original:
        return None
    if locale == "frFR":
        return clean(original)
    item = ITEM_START_PATTERN.fullmatch(original)
    if item:
        routes = ((kind, id_) for kind, id_ in routes if kind == "item")
        if name := unique_name(matching_ids(routes, item[1], names), locale, names):
            return ITEM_START_LABELS[locale].format(name)
        return None
    return unique_name(matching_ids(routes, original, names), locale, names)


def quest_source(source, quest_ids):
    kinds = {"item": set(), "npc": set(), "object": set()}
    rows = {}
    wanted = ["ID"]
    wanted.extend(f"RequiredItem{field}{index}" for field in ("Id", "Count") for index in range(1, 7))
    wanted.extend(f"RequiredNpcOrGo{field}{index}" for field in ("", "Count") for index in range(1, 5))
    for quest in read_sql(source / "quest_template.sql", wanted, quest_ids):
        rows[quest["ID"]] = quest
        for index in range(1, 7):
            if target := quest[f"RequiredItemId{index}"]:
                kinds["item"].add(target)
        for index in range(1, 5):
            if target := quest[f"RequiredNpcOrGo{index}"]:
                kinds["npc" if target > 0 else "object"].add(abs(target))

    routes = defaultdict(list)
    for table, kind in (("creature_queststarter", "npc"), ("gameobject_queststarter", "object")):
        for row in read_sql(source / f"{table}.sql", ("quest", "id")):
            if row["quest"] in quest_ids:
                routes[row["quest"]].append((kind, row["id"]))
                kinds[kind].add(row["id"])
    for row in read_sql(source / "item_template.sql", ("startquest", "entry")):
        if row["startquest"] in quest_ids:
            routes[row["startquest"]].append(("item", row["entry"]))
            kinds["item"].add(row["entry"])
    return rows, routes, kinds


def objective_identities(objective_lines, quests, names):
    identities = defaultdict(set)
    for id_, lines in objective_lines.items():
        quest = quests.get(id_)
        if not quest:
            continue
        for line in lines:
            match = OBJECTIVE_PATTERN.fullmatch(line)
            if not match:
                continue
            action, label, count = match.groups()
            amount = int(count or 1)
            candidates = []
            if action in ("Récupérer", "Remettre"):
                for index in range(1, 7):
                    target = quest[f"RequiredItemId{index}"]
                    if target and quest[f"RequiredItemCount{index}"] == amount:
                        candidates.append(("item", target))
            elif action in ("Vaincre", "Interagir avec"):
                for index in range(1, 5):
                    target = quest[f"RequiredNpcOrGo{index}"]
                    if quest[f"RequiredNpcOrGoCount{index}"] == amount:
                        if target > 0 and action == "Vaincre":
                            candidates.append(("npc", target))
                        elif target < 0 and action == "Interagir avec":
                            candidates.append(("object", -target))
            identities[label].update(matching_ids(candidates, label, names))
    return {
        label: {locale: value for locale in LOCALES if (value := unique_name(candidates, locale, names))}
        for label, candidates in sorted(identities.items()) if candidates
    }


def save_lua(path, key, payloads, decode, supplement=""):
    with path.open("w", encoding="utf-8") as stream:
        stream.write(f"""-- Généré par tools/locales/generate_entity_locales.py.
-- AzerothCore: {COMMIT} (GPL-2.0). Voir Coverage.json.
{supplement}-- Chargement à la demande du repli anglais et de la dernière autre langue demandée.
local packed = {{
""")
        for locale, lines in payloads.items():
            payload = "\n".join(lines)
            if "]===]" in payload:
                raise ValueError(f"Unexpected Lua string closing delimiter in {locale}")
            stream.write(f"    {locale} = [===[\n{payload}\n]===],\n")
        stream.write(f"""}}

local activeLocale, activeRecords, englishRecords
JournalDeDonjon.{key} = setmetatable({{}}, {{
    __index = function(_, locale)
        local payload = packed[locale]
        if not payload then return end
        if activeLocale == locale then return activeRecords end
        if locale == "enUS" and englishRecords then return englishRecords end
        local records = {{}}
{decode}
        if locale == "enUS" then
            englishRecords = records
        else
            activeLocale, activeRecords = locale, records
        end
        return records
    end,
}})
""")


def generate(lua, sources, trinity_world, output, objective_output):
    for table, expected in CHECKSUMS.items():
        path = sources / f"{table}.sql"
        if hashlib.sha256(path.read_bytes()).hexdigest() != expected:
            raise ValueError(f"{path} does not match AzerothCore {COMMIT}")

    quest_ids, item_ids, original_titles, original_givers, objectives = catalog_inputs(lua)
    quests, routes, ids = quest_source(sources, quest_ids)
    names = {
        "quest": load_names(sources, "quest_template", "ID", "LogTitle", "ID", "Title", quest_ids),
        "item": load_names(sources, "item_template", "entry", "name", "ID", "Name", item_ids | ids["item"]),
        "npc": load_names(sources, "creature_template", "entry", "name", "entry", "Name", ids["npc"]),
        "object": load_names(sources, "gameobject_template", "entry", "name", "entry", "name", ids["object"]),
    }
    zh_titles = names["quest"]["zhTW"]
    supplemental_titles = load_trinity_zh_titles(trinity_world, quest_ids - zh_titles.keys())
    zh_titles.update(supplemental_titles)
    coverage = {
        "source": {
            "repository": REPOSITORY, "commit": COMMIT, "tables": list(CHECKSUMS), "projectLicense": "GPL-2.0",
        },
        "supplementalSource": {
            "repository": "https://github.com/TrinityCore/TrinityCore",
            "commit": TRINITY_COMMIT,
            "release": TRINITY_RELEASE,
            "asset": f"{TRINITY_ASSET}.7z",
            "archiveSha256": TRINITY_ARCHIVE_SHA256,
            "extractedSqlSha256": TRINITY_SQL_SHA256,
            "projectLicense": "GPL-2.0",
            "table": "quest_template_locale",
            "field": "LogTitle",
            "locale": "zhTW",
            "questTitles": len(supplemental_titles),
            "verifiedBuildMarker": 0,
        },
        "totals": {"quests": len(quest_ids), "questsWithGiver": len(original_givers), "items": len(item_ids)},
        "locales": {},
    }
    quest_payloads, item_payloads = {}, {}
    for locale in LOCALES:
        quests_for_locale, items_for_locale = [], []
        counts = Counter(questTitles=0, questGivers=0, items=0)
        for id_ in sorted(quest_ids):
            title = names["quest"][locale].get(id_)
            if locale == "frFR":
                title = original_titles.get(id_) or title
            giver = localized_giver(original_givers.get(id_), routes[id_], locale, names)
            if title or giver:
                fields = (id_, title or "", giver) if giver else (id_, title)
                quests_for_locale.append("\t".join(map(str, fields)))
                counts["questTitles"] += bool(title)
                counts["questGivers"] += bool(giver)
        for id_ in sorted(item_ids):
            if name := names["item"][locale].get(id_):
                items_for_locale.append(f"{id_}\t{name}")
                counts["items"] += 1
        quest_payloads[locale], item_payloads[locale] = quests_for_locale, items_for_locale
        coverage["locales"][locale] = dict(counts)

    output.mkdir(parents=True, exist_ok=True)
    save_lua(output / "Quests.lua", "PublishedQuestLocales", quest_payloads, r'''        for line in payload:gmatch("[^\n]+") do
            local id, name, giver = line:match("^(%d+)\t([^\t]*)\t?(.*)$")
            records[tonumber(id)] = {
                name = name ~= "" and name or nil,
                giver = giver ~= "" and giver or nil,
            }
        end''', f"-- Titres zhTW manquants: TrinityCore {TRINITY_RELEASE} (GPL-2.0).\n")
    save_lua(output / "Items.lua", "PublishedItemLocales", item_payloads, r'''        for id, name in payload:gmatch("(%d+)\t([^\n]+)") do
            records[tonumber(id)] = name
        end''')
    report = json.dumps(coverage, ensure_ascii=False, indent=2) + "\n"
    (output / "Coverage.json").write_text(report, encoding="utf-8")
    print(report, end="")
    if objective_output:
        identities = objective_identities(objectives, quests, names)
        objective_output.write_text(json.dumps(identities, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"{len(identities)} verified objective labels in {objective_output}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lua", default="lua5.1", help="Lua 5.1 executable")
    parser.add_argument("--sources", type=Path, required=True, help=f"SQL dumps at AzerothCore {COMMIT}")
    parser.add_argument("--trinity-world", type=Path, required=True, help=f"SQL extracted from {TRINITY_ASSET}.7z")
    parser.add_argument("--output", type=Path, default=ROOT / "Locales" / "Data")
    parser.add_argument("--objective-identities", type=Path, help="optional scratch JSON for translating authored objectives")
    args = parser.parse_args()
    generate(args.lua, args.sources, args.trinity_world, args.output, args.objective_identities)


if __name__ == "__main__":
    main()
