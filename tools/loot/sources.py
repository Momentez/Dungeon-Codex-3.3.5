"""Read factual columns from the pinned 3.3.5a SQL dumps without running SQL."""

from collections import defaultdict
import hashlib
import re
import struct


ITEM_FIELDS = ("entry", "class", "subclass", "name", "displayid", "Quality", "Flags", "FlagsExtra", "InventoryType",
               "AllowableClass", "AllowableRace", "ItemLevel", "RequiredLevel", "RequiredSkill", "RequiredSkillRank",
               "startquest")
LOOT_FIELDS = ("Entry", "Item", "Reference", "QuestRequired", "LootMode", "GroupId", "MinCount", "MaxCount", "Comment")
CONDITION_FIELDS = ("SourceTypeOrReferenceId", "SourceGroup", "SourceEntry", "SourceId", "ElseGroup",
                    "ConditionTypeOrReference", "ConditionTarget", "ConditionValue1", "ConditionValue2",
                    "ConditionValue3", "NegativeCondition", "ScriptName")
LOOT_TYPES = {"creature": 1, "fishing": 3, "gameobject": 4, "item": 5, "pickpocketing": 8, "reference": 10,
              "skinning": 11}
FIELDS = {
    "conditions": CONDITION_FIELDS,
    "creature": ("guid", "id", "id1", "id2", "id3", "map", "spawnMask"),
    "creature_template": ("entry", "difficulty_entry_1", "difficulty_entry_2", "difficulty_entry_3", "lootid",
                          "skinloot", "pickpocketloot", "rank", "name"),
    "gameobject": ("guid", "id", "map", "spawnMask"),
    "gameobject_template": ("entry", "type", "Data1", "name"),
    "item_template": ITEM_FIELDS,
    "instance_encounters": ("entry", "creditType", "creditEntry", "lastEncounterDungeon"),
    "lfg_dungeon_rewards": ("dungeonId", "maxLevel", "firstQuestId", "otherQuestId"),
    "quest_template": ("ID", *(f"{field}{index}" for field in ("RewardItem", "RewardAmount") for index in range(1, 5))),
    "game_event_creature": ("eventEntry", "guid"),
    "game_event_gameobject": ("eventEntry", "guid"),
    **{f"{kind}_loot_template": LOOT_FIELDS for kind in LOOT_TYPES},
}
REQUIRED_TABLES = frozenset(("conditions", "creature", "creature_template", "gameobject", "gameobject_template",
                             "item_template", "creature_loot_template", "gameobject_loot_template",
                             "reference_loot_template", "skinning_loot_template"))
OPTIONAL_COLUMNS = frozenset(("id", "id1", "id2", "id3"))
CREATE = re.compile(r"^CREATE TABLE (?:IF NOT EXISTS )?`([^`]+)`")
INSERT = re.compile(r"^INSERT INTO `([^`]+)` VALUES\s*")
RECORD = re.compile(r"\(((?:[^()'\\]|'(?:[^'\\]|\\.)*')*)\)")
VALUE = re.compile(r"'(?:[^'\\]|\\.)*'|[^,']+")
ESCAPE = re.compile(r"\\(.)")


def value(text):
    if text.startswith("'"):
        return ESCAPE.sub(r"\1", text[1:-1])
    if text == "NULL":
        return None
    return int(text)


def read_tables(path, requested):
    """Handle both AC one-record lines and TC extended INSERT statements."""
    table = None
    active = None
    columns = []
    column_indices = []
    with path.open(encoding="utf-8") as source:
        for line in source:
            if match := CREATE.match(line):
                table = match[1] if match[1] in requested else None
                active = None
                columns = []
                continue
            if table is None:
                continue
            if line.startswith("  `"):
                columns.append(line.split("`", 2)[1])
                continue
            if match := INSERT.match(line):
                active = match[1] == table
                if active:
                    wanted = requested[table]
                    missing = set(wanted) - set(columns) - OPTIONAL_COLUMNS
                    if missing:
                        raise ValueError(f"{path} {table}: missing SQL columns {sorted(missing)}")
                    column_indices = [(key, columns.index(key)) for key in wanted if key in columns]
                line = line[match.end():]
            if not active or not line.startswith("("):
                continue
            offset = 0
            for record in RECORD.finditer(line):
                if line[offset:record.start()].strip(" ,\r\n"):
                    raise ValueError(f"{path} {table}: SQL row separator mismatch")
                cells = VALUE.findall(record[1])
                if len(cells) != len(columns):
                    raise ValueError(f"{path} {table}: expected {len(columns)} columns, found {len(cells)}")
                yield table, {key: value(cells[index]) for key, index in column_indices}
                offset = record.end()
            if line[offset:].strip(" ,;\r\n"):
                raise ValueError(f"{path} {table}: SQL row boundary mismatch")
            if line.rstrip().endswith(";"):
                active = None


def digest(path):
    result = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            result.update(chunk)
    return result.hexdigest()


def load_tables(path, fields=FIELDS):
    tables = defaultdict(list)
    artifacts = {}
    inputs = ((path / f"{name}.sql", {name: columns}) for name, columns in fields.items()) if path.is_dir() else ((path, fields),)
    for dump, requested in inputs:
        if dump.is_file():
            for table, row in read_tables(dump, requested):
                tables[table].append(row)
            artifacts[dump.name] = digest(dump)
    missing = (REQUIRED_TABLES & fields.keys()) - tables.keys()
    if missing:
        raise ValueError(f"{path}: missing required tables {sorted(missing)}")
    return tables, artifacts


def dbc(path):
    raw = path.read_bytes()
    magic, count, columns, width, strings_length = struct.unpack_from("<4s4I", raw)
    if magic != b"WDBC" or width != columns * 4 or len(raw) != 20 + count * width + strings_length:
        raise ValueError(f"{path}: invalid DBC")
    start = 20 + count * width
    rows = struct.iter_unpack("<" + "I" * columns, raw[20:start])

    def string_at(offset):
        if 0 < offset < strings_length:
            begin = start + offset
            return raw[begin:raw.index(b"\0", begin)].decode("utf-8")
        return ""

    return rows, string_at


def display_icons(path):
    rows, string_at = dbc(path)
    icons = {}
    for row in rows:
        token = re.sub(r"\.(?:blp|tga)$", "", string_at(row[5]), flags=re.IGNORECASE).lower()
        if re.fullmatch(r"[a-z0-9_-]+", token):
            icons[row[0]] = "Interface\\Icons\\" + token
    return icons
