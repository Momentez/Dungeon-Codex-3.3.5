#!/usr/bin/env python3
"""Refresh the comparison and per-instance tables in DATA_COVERAGE.md."""

import argparse
from pathlib import Path
import subprocess


ROOT = Path(__file__).resolve().parents[1]
TEST = ROOT / "tools/tests/catalogue_data.lua"
LANGUAGES = "frFR enUS esES deDE ruRU zhCN zhTW koKR ptBR".split()
METRICS = "modes encounters spells quests loot entrances approximate starts ends no_spells no_loot".split()
EXPANSIONS = {"classic": "Classic", "tbc": "The Burning Crusade", "wotlk": "Wrath of the Lich King"}
# Exact build-12340 projection checked for the other catalogue pins. These specific
# points use an alternate source or map geometry as explained in the report.
PORTAL_EXCEPTIONS = {469: "Orbe et accès intérieur", 509: "Carte du continent", 608: "Plan de Dalaran"}


def catalogue(lua, tree):
    report = subprocess.run([lua, str(TEST), "--coverage"], text=True, capture_output=True, check=True, cwd=tree)
    results = {}
    for line in report.stdout.splitlines():
        expansion, kind, map_id, slug, name, *cells = line.split("\t")
        row_counts, localized_cells = cells[: len(METRICS)], cells[len(METRICS) :]
        if len(localized_cells) != len(LANGUAGES):
            raise ValueError(f"Invalid locale summary for {slug}")
        results[int(map_id)] = (expansion, kind, slug, name, dict(zip(METRICS, map(int, row_counts))), localized_cells)
    return results


def table(columns, rows):
    separator = "| " + " | ".join(["---"] * len(columns)) + " |"
    return "\n".join(["| " + " | ".join(columns) + " |", separator,
                      *("| " + " | ".join(map(str, row)) + " |" for row in rows)])


def total(rows, field):
    return sum(row[4][field] for row in rows)


def comparison(before, after):
    fields = {
        "modes": "Couples carte et difficulté",
        "encounters": "Fiches de rencontre",
        "spells": "Lignes de compétences",
        "quests": "Associations quête–instance",
        "loot": "Lignes de butin",
        "entrances": "Repères d’entrée ou d’approche",
        "starts": "Fiches de quête en instance avec repère de départ",
        "ends": "Fiches de quête en instance avec repère de remise",
        "no_spells": "Fiches de rencontre sans compétence renseignée",
        "no_loot": "Fiches de rencontre sans butin propre renseigné",
    }
    rows = []
    groups = [*EXPANSIONS, "total"]
    for group in groups:
        old = [row for row in before.values() if group == "total" or row[0] == group]
        new = [row for row in after.values() if group == "total" or row[0] == group]
        rows.append([EXPANSIONS.get(group, "Toutes"), "Cartes d’instance", len(old), len(new), f"{len(new) - len(old):+}"])
        for field, title in fields.items():
            earlier, current = total(old, field), total(new, field)
            rows.append([EXPANSIONS.get(group, "Toutes"), title, earlier, current, f"{current - earlier:+}"])
    return table(["Extension", "Mesure", "1.2.1-rc.2", "1.3.0-beta.1", "Écart"], rows)


def per_instance(before, after):
    blocks = []
    fields = {"encounters": "Rencontres", "spells": "Compétences", "quests": "Quêtes", "loot": "Butin"}
    for expansion, title in EXPANSIONS.items():
        contents, localized = [], []
        for map_id, (group, kind, slug, name, data, locales) in sorted(after.items(), key=lambda entry: (entry[1][1], entry[0])):
            if group != expansion:
                continue
            old = before[map_id][4]
            cells = [f"{data[metric]} ({data[metric] - old[metric]:+})" for metric in fields]
            label = f"{name} (`{map_id}`)"
            pins = str(data["entrances"])
            if data["approximate"]:
                pins += f" dont {data['approximate']} approx."
            sources = "C, A/T"
            if map_id in PORTAL_EXCEPTIONS:
                pins += f" · {PORTAL_EXCEPTIONS[map_id]}"
            gaps = []
            if data["no_spells"]:
                gaps.append(f"{data['no_spells']} sans sort")
            if data["no_loot"]:
                gaps.append(f"{data['no_loot']} sans butin propre")
            if data["quests"] == 0:
                gaps.append("quêtes non renseignées")
            if data["quests"] > data["ends"]:
                gaps.append(f"{data['quests'] - data['ends']} remises sans repère")
            contents.append([label, "Donjon" if kind == "dungeon" else "Raid", data["modes"], *cells, pins,
                             f"{data['starts']}/{data['ends']}", sources, ", ".join(gaps) or "Voir limites communes"])
            localized.append([label, *[cell.replace(";", " · ") for cell in locales]])
        blocks += [f"### {title}", table(["Instance", "Type", "Modes", *fields.values(), "Repères d’accès",
                   "Départs / remises", "Sources", "Limites visibles"], contents),
                   f"#### Langues · {title}", table(["Instance", *LANGUAGES], localized)]
    return "\n\n".join(blocks)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline", required=True, type=Path, help="checkout or git archive of 1.2.1-rc.2")
    parser.add_argument("--lua", default="lua5.1")
    args = parser.parse_args()
    document = ROOT / "DATA_COVERAGE.md"
    start = "<!-- BEGIN CATALOGUE COUNTS -->"
    end = "<!-- END CATALOGUE COUNTS -->"
    previous, rest = document.read_text(encoding="utf-8").split(start)
    _, following = rest.split(end)
    before, after = catalogue(args.lua, args.baseline), catalogue(args.lua, ROOT)
    counts = "\n\n".join(["## Comparatif avant et après", comparison(before, after),
                           "## Inventaire par instance", per_instance(before, after)])
    document.write_text(previous + start + "\n\n" + counts + "\n\n" + end + following, encoding="utf-8")


if __name__ == "__main__":
    main()
