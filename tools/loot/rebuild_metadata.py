#!/usr/bin/env python3
"""Check every shipped loot item's fields and update sparse cold-cache metadata."""

import argparse
from collections import Counter
import json
from pathlib import Path
import re
import struct

from reconcile import load_catalogue
from sources import ITEM_FIELDS, digest, display_icons, load_tables


PROFILE_FIELDS = ("Quality", "class", "subclass", "InventoryType", "AllowableClass")
COMPARE_FIELDS = (*PROFILE_FIELDS, "name", "displayid", "ItemLevel", "RequiredLevel", "FlagsExtra", "AllowableRace")
CLIENT_FIELDS = {"class": 1, "subclass": 2, "displayid": 5, "InventoryType": 6}
ITEM_ROW = re.compile(r"^        \[(\d+)\] = (\d+),$", re.M)


def client_entries(path):
    with path.open("rb") as source:
        magic, count, columns, width, strings = struct.unpack("<4s4I", source.read(20))
        if magic != b"WDBC" or columns != 8 or width != 32 or path.stat().st_size != 20 + count * width + strings:
            raise ValueError(f"Unexpected 12340 Item.dbc format at {path}")
        return {row[0]: row for row in struct.iter_unpack("<8i", source.read(count * width))}


def source_entries(path):
    tables, hashes = load_tables(path, {"item_template": ITEM_FIELDS})
    return {row["entry"]: row for row in tables["item_template"]}, hashes


def loot_rows(catalogue):
    for instance in catalogue:
        for source in (instance, *instance["encounters"]):
            yield from source["loot"]


def preserve_sequence(body, start, end):
    prefix, tail = body.split(start, 1)
    content, suffix = tail.split(end, 1)
    return prefix, content, suffix


def string(value):
    return json.dumps(value, ensure_ascii=False)


def rebuild(path, rows, ac, tc, client, icons):
    body = path.read_text(encoding="utf-8")
    _, icon_body, _ = preserve_sequence(body, "    icons = {\n", "    },\n")
    icons_by_index = [""] + re.findall(r'^        "([a-z0-9_\-]+)",$', icon_body, re.M)
    icon_indices = {token: i for i, token in enumerate(icons_by_index) if token}
    _, override_body, _ = preserve_sequence(body, "    iconOverrides = {\n", "    },\n")
    overrides = {int(id_): icon for id_, icon in re.findall(r'\[(\d+)\] = "([a-zA-Z0-9_.\-]+)",', override_body)}
    begin, profiles_s, rest = preserve_sequence(body, "    profiles = {\n", "    },\n")
    profiles = [tuple(map(int, row.split(", "))) for row in re.findall(r"\{ ([\d, -]+) \}", profiles_s)]
    indices = {profile: i for i, profile in enumerate(profiles, 1)}
    catalogue_prefix, item_body, after = preserve_sequence(rest, "    items = {\n", "    },\n")
    stride = int(re.search(r"\biconStride = (\d+),", catalogue_prefix)[1])
    if stride != len(icons_by_index):
        raise ValueError("Icon table and stride disagree")
    existing = {int(id_): int(code) for id_, code in ITEM_ROW.findall(item_body)}
    original = existing.copy()
    ids = {row["id"] for row in rows}
    verified = {}
    disagreements = {}
    counts = Counter()
    for id_ in sorted(ids):
        left, right, dbc = ac.get(id_), tc.get(id_), client.get(id_)
        different = []
        if not (left and right and dbc):
            different.append("Source missing: " + ", ".join(name for name, value in (("AC", left), ("TC", right), ("Item.dbc", dbc)) if not value))
        else:
            different += [field for field in COMPARE_FIELDS if left[field] != right[field]]
            different += [f"Item.dbc.{field}" for field, column in CLIENT_FIELDS.items() if left[field] != dbc[column]]
        if different:
            disagreements[id_] = different
            if id_ not in existing:
                raise ValueError(f"New item {id_} has unverified metadata: {different}")
            continue
        verified[id_] = left
        profile = tuple(left[field] for field in PROFILE_FIELDS)
        if profile not in indices:
            profiles.append(profile)
            indices[profile] = len(profiles)
        token = icons.get(dbc[5], "").rsplit("\\", 1)[-1]
        if not token:
            counts["icons_unresolved"] += 1
        if token:
            previous = overrides.get(id_, "")
            index = icon_indices.get(token, 0)
            if previous.lower().removesuffix(".tga").removesuffix(".blp") == token or not index:
                overrides[id_] = previous if previous else token
            else:
                overrides.pop(id_, None)
        else:
            index = existing.get(id_, 0) % stride
        existing[id_] = indices[profile] * stride + index
    counts["items"] = len(ids)
    counts["verified"] = len(verified)
    counts["added_profiles"] = len(existing.keys() - original.keys())
    counts["updated_profiles"] = sum(existing[id_] != code for id_, code in original.items())
    level_differences = sorted({row["id"] for row in rows if row["id"] in verified
                                and row["item_level"] != verified[row["id"]]["ItemLevel"]
                                and (row["item_level"] != 0 or verified[row["id"]]["class"] in (2, 4, 6)
                                     and verified[row["id"]]["InventoryType"] != 0)})
    if level_differences:
        raise ValueError(f"Incorrect or missing equipment item levels in reference rows: {level_differences}")

    profiles_s = "".join("        { " + ", ".join(map(str, profile)) + " },\n" for profile in profiles)
    item_body = "".join(f"        [{id_}] = {existing[id_]},\n" for id_ in sorted(existing))
    rest = catalogue_prefix + "    items = {\n" + item_body + "    },\n" + after
    body = begin + "    profiles = {\n" + profiles_s + "    },\n" + rest
    start, _, end = preserve_sequence(body, "    iconOverrides = {\n", "    },\n")
    overrides_s = "".join(f"        [{id_}] = {string(token)},\n" for id_, token in sorted(overrides.items()))
    body = start + "    iconOverrides = {\n" + overrides_s + "    },\n" + end

    def faction_ids(match):
        label, members = match.groups()
        faction = {"Alliance": 2, "Horde": 1}[label]
        retained = set(map(int, re.findall(r"\d+", members))) - verified.keys()
        values = sorted(retained | {id_ for id_, row in verified.items() if row["FlagsExtra"] & 3 == faction})
        lines = ["            " + ", ".join(map(str, values[i:i + 10])) + "," for i in range(0, len(values), 10)]
        return "\n".join([f"        {label} = {{", *lines, "        },"])

    body = re.sub(r"^        (Alliance|Horde) = \{\n(.*?)^        \},", faction_ids, body, flags=re.M | re.S)
    return body, dict(counts), disagreements


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tree", type=Path, default=Path.cwd(), help="addon tree whose TOC supplies loot rows")
    parser.add_argument("--lua", default="lua5.1")
    parser.add_argument("--ac", type=Path, required=True, help="AzerothCore SQL directory")
    parser.add_argument("--tc", type=Path, required=True, help="TrinityCore 3.3.5 world SQL")
    parser.add_argument("--dbc", type=Path, required=True, help="directory of client build 12340 tables")
    parser.add_argument("--metadata", type=Path, default=Path("Database/ItemMetadata.lua"))
    parser.add_argument("--report", type=Path, required=True)
    parser.add_argument("--write", action="store_true", help="apply the checked profiles and icons")
    args = parser.parse_args()

    catalogue = load_catalogue(args.tree.resolve(), args.lua)
    ac, ac_hashes = source_entries(args.ac)
    tc, tc_hashes = source_entries(args.tc)
    item_dbc = args.dbc / "Item.dbc"
    display_dbc = args.dbc / "ItemDisplayInfo.dbc"
    result, totals, disagreements = rebuild(args.metadata, list(loot_rows(catalogue)), ac, tc,
                                             client_entries(item_dbc), display_icons(display_dbc))
    if args.write:
        args.metadata.write_text(result, encoding="utf-8")
    args.report.write_text(json.dumps({"totals": totals, "disagreements": disagreements,
                                       "ac_sha256": ac_hashes, "tc_sha256": tc_hashes,
                                       "dbc_sha256": {path.name: digest(path) for path in (item_dbc, display_dbc)}},
                                      ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(totals)


if __name__ == "__main__":
    main()
