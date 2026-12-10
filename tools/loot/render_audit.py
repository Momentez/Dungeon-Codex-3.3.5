#!/usr/bin/env python3
"""Write the per-instance and per-mode portion of the loot audit."""

import argparse
from collections import Counter
import json
from pathlib import Path

from reconcile import load_catalogue


EXPANSIONS = {"classic": "Classic", "tbc": "Burning Crusade", "wotlk": "Wrath"}
ORDER = [(name, kind) for name in EXPANSIONS for kind in ("dungeon", "raid")]
LABELS = {"dungeon": "Donjons", "raid": "Raids"}


def load(path):
    return json.loads(path.read_bytes())


def md(value):
    return str(value).replace("|", "\\|").replace("\n", " ")


def table(headers, rows):
    return "\n".join("| " + " | ".join(map(md, row)) + " |" for row in
                     [headers, ["---"] * len(headers), *rows])


def item_ids(ids):
    return ", ".join(map(str, sorted(ids))) or "—"


def items_by_mode(source, modes):
    result = {mode: set() for mode in modes}
    for row in source.get("loot", []):
        for mode in row["modes"]:
            if mode in result:
                result[mode].add(row["id"])
    return result


def sources_by_id(instance):
    return {0: instance, **{boss["npc_id"]: boss for boss in instance["encounters"]}}


def summarize(instance):
    sources = sources_by_id(instance)
    ids = {row["id"] for source in sources.values() for row in source["loot"]}
    rows = sum(len(source["loot"]) for source in sources.values())
    combinations = sum(len(row["modes"]) for source in sources.values() for row in source["loot"])
    return len(ids), rows, combinations


def delta_cells(before, after):
    return f"{len(before)} → {len(after)}", item_ids(after - before), item_ids(before - after)


def status(mode, shipped, direct=False):
    ac, tc = mode.get("ac_routes", []), mode.get("tc_routes", [])
    if direct and shipped and shipped == set(mode.get("common", [])) and not (mode["ac_only"] or mode["tc_only"]):
        if len(ac) == len(tc) == 1:
            left, right = ac[0], tc[0]
            if (left["kind"] == right["kind"] == "creature" and left["template_id"] == right["template_id"]
                and all(not (route["source_condition"] or route["conditional_ids"] or route["generic_ids"])
                        and set(route["item_ids"]) == shipped for route in (left, right))):
                return "Vérifiée"
    if ac or tc:
        return "Partiellement vérifiée"
    return "Non vérifiée"


def reference_links(npc_id):
    return (f"[EN](https://www.wowhead.com/wotlk/npc={npc_id}#drops) · "
            f"[FR](https://www.wowhead.com/wotlk/fr/npc={npc_id}#drops)")


def divergences(mode):
    left, right = mode.get("ac_only", []), mode.get("tc_only", [])
    return f"A {len(left)} · T {len(right)}" if left or right else "—"


def route_labels(comparison):
    def routes(core):
        return {f"{route['kind']} {route['template_id']}" for route in comparison.get(f"{core}_routes", [])
                if route.get("template_id")}

    ac, tc = routes("ac"), routes("tc")
    parts = []
    for label, entries in (("A+T", ac & tc), ("A", ac - tc), ("T", tc - ac)):
        if entries:
            parts.append(f"{label} {', '.join(sorted(entries))}")
    return " · ".join(parts) or "—"


def mode_metadata(source, mode):
    fields = ("source_kind", "temporary", "faction", "rewarded_quest_id", "control_zone_id")
    return {row["id"]: tuple(row.get(field) for field in fields) for row in source.get("loot", []) if mode in row["modes"]}


def report(before, after, evidence):
    before = {instance["map_id"]: instance for instance in before}
    after = {instance["map_id"]: instance for instance in after}
    evidence = {instance["map_id"]: instance for instance in evidence["instances"]}
    if set(before) != set(after) or set(after) != set(evidence):
        raise ValueError("The baseline, current catalogue and evidence must cover the same maps")
    results, details = [], []
    modes_totals = Counter()
    for expansion, kind in ORDER:
        group = [i for i in after.values() if (i["expansion"], i["kind"]) == (expansion, kind)]
        name = f"{LABELS[kind]} {EXPANSIONS[expansion]}"
        previous, current = [summarize(before[i["map_id"]]) for i in group], [summarize(i) for i in group]
        results.append([name, len(group), sum(len(i["encounters"]) for i in group),
                        *(f"{sum(old)} → {sum(new)}" for old, new in zip(zip(*previous), zip(*current)))])
        details += [f"## {name}"]
        for instance in group:
            map_id = instance["map_id"]
            modes = instance["modes"]
            prior = sources_by_id(before[map_id])
            after_sources = sources_by_id(instance)
            sources = {i["npc_id"]: i["modes"] for i in evidence[map_id]["encounters"]}
            output = []
            for id_, source in after_sources.items():
                included = source.get("modes") or modes
                old = items_by_mode(prior.get(id_, {}), included)
                new = items_by_mode(source, included)
                for mode in included:
                    count, added, removed = delta_cells(old[mode], new[mode])
                    previous_meta = mode_metadata(prior.get(id_, {}), mode)
                    current_meta = mode_metadata(source, mode)
                    adjusted = item_ids(id_ for id_ in old[mode] & new[mode] if previous_meta[id_] != current_meta[id_])
                    if id_:
                        comparison = sources[id_][mode]
                        state = status(comparison, new[mode], direct=True)
                        modes_totals[state] += 1
                        delta = divergences(comparison)
                        references = route_labels(comparison)
                        raw_common = len(set(comparison.get("common", [])) - new[mode])
                        union = set(comparison.get("common", [])) | set(comparison.get("ac_only", [])) | set(comparison.get("tc_only", []))
                        untraced = len(new[mode] - union)
                        gap = f"Candidats communs hors fiche {raw_common}, lignes hors routes analysées {untraced}"
                        label = f"{source['name']} (`{id_}`) · {reference_links(id_)}"
                    else:
                        if not (old[mode] or new[mode]):
                            continue
                        ordinary = evidence[map_id]["instance_modes"][mode]
                        state = status(ordinary, new[mode])
                        delta = divergences(ordinary)
                        references = "Spawns et coffres généraux comparés"
                        gap = "Sources ordinaires ou coffres de zone. Couverture des spawns et conditions partielle."
                        label = "Sources générales de l’instance"
                        comparison = ordinary
                    outside = set(comparison.get("outside_known_masks", [])) & new[mode]
                    if outside:
                        gap += f" Conditions de script à vérifier en jeu pour {item_ids(outside)}."
                    output.append([label, mode, state, references, count, added, removed, adjusted, delta, gap])
            old_ids, old_rows, old_modes = summarize(before[map_id])
            ids, rows, modes_count = summarize(instance)
            details += [f"### {instance['name']} · carte {map_id}",
                        f"{len(instance['encounters'])} fiches de rencontre. Modes examinés {', '.join(modes)}. "
                        f"Objets distincts {old_ids} → {ids}. Lignes {old_rows} → {rows}. "
                        f"Associations source–mode–objet {old_modes} → {modes_count}. Sources A et T.",
                        table(["Source et fiches Wowhead à consulter", "Mode", "État", "Routes résolues", "Objets",
                               "Ajoutés", "Retirés", "Source ou condition corrigée", "Divergences brutes",
                               "Écarts à examiner"], output)]
    total_before = list(zip(*(summarize(i) for i in before.values())))
    total_after = list(zip(*(summarize(i) for i in after.values())))
    results.append(["Total", len(after), sum(len(i["encounters"]) for i in after.values()),
                    *(f"{sum(old)} → {sum(new)}" for old, new in zip(total_before, total_after))])
    counts = table(["Lot", "Cartes", "Rencontres", "Objets distincts par carte", "Lignes",
                    "Associations source–mode–objet"], results)
    states = ", ".join(f"{modes_totals[status_]} {status_.lower()}s" for status_ in
                       ("Vérifiée", "Partiellement vérifiée", "Non vérifiée"))
    return "\n\n".join(["## Comparatif chiffré", counts, f"Tables rencontre–mode dans le comparatif automatisé. {states}.", *details])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline-tree", type=Path, required=True)
    parser.add_argument("--tree", type=Path, default=Path.cwd())
    parser.add_argument("--lua", default="lua5.1")
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--output", type=Path, default=Path("LOOT_AUDIT.md"))
    args = parser.parse_args()
    start, end = "<!-- BEGIN LOOT TABLES -->", "<!-- END LOOT TABLES -->"
    body, rest = args.output.read_text(encoding="utf-8").split(start)
    _, footer = rest.split(end)
    tables = report(load_catalogue(args.baseline_tree.resolve(), args.lua),
                    load_catalogue(args.tree.resolve(), args.lua), load(args.evidence))
    args.output.write_text(f"{body}{start}\n\n{tables}\n\n{end}{footer}", encoding="utf-8")


if __name__ == "__main__":
    main()
