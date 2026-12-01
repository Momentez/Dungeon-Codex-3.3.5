#!/usr/bin/env python3
"""Check packed journal translations and selected encounter and quest corrections."""

import json
from pathlib import Path
import re


DATA = Path(__file__).resolve().parents[2] / "Locales" / "Data"
BLOCK = re.compile(r"^    ([a-z]{2}[A-Z]{2}) = \[====\[\n(.*?)^\]====\],$", re.M | re.S)


def load_translations():
    text = (DATA / "Narrative.lua").read_text(encoding="utf-8")
    translations = {}
    for locale, block in BLOCK.findall(text):
        assert locale not in translations, f"Duplicate table for {locale}"
        entries = {}
        for line in block.removesuffix("\n").split("\n"):
            parts = line.split("\t")
            assert len(parts) == 2, f"{locale}: malformed entry {line!r}"
            source, translation = parts
            assert source.strip() and translation.strip(), f"{locale}: empty entry {line!r}"
            assert source not in entries, f"{locale}: duplicate entry for {source!r}"
            assert not re.search(r"[\x00-\x1f\ufffd]", translation), f"{locale}: corrupt text for {source!r}"
            assert not re.search(r"原始内容存档|原始內容存檔|ღ♥ღ", translation), f"{locale}: unrelated text for {source!r}"
            entries[source] = translation
        translations[locale] = entries
    return translations


def main():
    translations = load_translations()
    coverage = json.loads((DATA / "NarrativeCoverage.json").read_text(encoding="utf-8"))
    assert set(translations) == coverage["localized"].keys() - {"frFR"}
    expected_sources = translations["enUS"].keys()
    for locale, entries in translations.items():
        assert entries.keys() == expected_sources, f"{locale}: source keys diverge"
        assert len(entries) == coverage["localized"][locale] == coverage["total"]

    sources = (
        "Le doyen nérubien est protégé par des créatures de sa couvée.",
        "Le nérubien ouvre le quartier des Arachnides.",
        "Absorbe un volume de soins. Soignez la cible avant que le raid soit touché.",
        "Draine des points de vie pour soigner Mar’li. Interrompez la canalisation.",
        "Stilgiss et son chien gardent les coffres. Écartez les lanceurs de sorts de sa nova de givre.",
        "Remettre « Souvenir lié » à Leonid Barthalomew le Révéré.",
    )
    fragments = {
        "enUS": (("Elder Nadox", "brood"), ("Anub'Rekhan", "Arachnid"), ("Absorbs", "healing"),
                 ("Mar'li", "Interrupt"), ("casters", "Frost Nova"), ("Soulbound Keepsake", "Leonid Barthalomew")),
        "deDE": (("Urahne Nadox", "Brut"), ("Anub'Rekhan", "Arachnidenviertel"), ("Absorbiert", "Heilung"),
                 ("Mar'li", "Unterbrecht"), ("Zauberwirker", "Frostnova"), ("Seelengebund. Andenken", "Leonidas Bartholomäus")),
        "esES": (("Ancestro Nadox", "prole"), ("Anub'Rekhan", "Arrabal Arácnido"), ("Absorbe", "sanación"),
                 ("Mar'li", "Interrumpe"), ("lanzadores de hechizos", "Nova de Escarcha"), ("Libro de Memorias del Alma", "Leonid Barthalomew")),
        "ruRU": (("Надокса", "выводка"), ("Ануб'Рекан", "Паучьего квартала"), ("Поглощает", "исцеления"),
                 ("Мар'ли", "Прервите"), ("заклинателей", "Кольца льда"), ("Книгу Души", "Леониду Барталомею")),
        "zhCN": (("纳多克斯长老", "同巢"), ("阿努布雷坎", "蜘蛛区"), ("吸收", "治疗"),
                 ("玛尔里", "打断"), ("施法者", "冰霜新星"), ("禁锢灵魂的遗物", "莱尼德·巴萨罗梅")),
        "zhTW": (("老那杜斯", "同巢"), ("阿努比瑞克漢", "蜘蛛區"), ("吸收", "治療"),
                 ("瑪俐", "打斷"), ("施法者", "冰霜新星"), ("禁錮靈魂的遺物", "可敬的萊尼德·巴薩羅梅")),
        "koKR": (("장로 나독스", "보호"), ("아눕레칸", "거미 지구"), ("치유", "흡수"),
                 ("말리", "차단"), ("시전자", "얼음 회오리"), ("영혼이 씐 유품", "리어니드 바돌로매")),
        "ptBR": (("Nadox", "ninhada"), ("Anub'Rekhan", "aracnídeos"), ("Absorve", "cura"),
                 ("Mar'li", "Interrompa"), ("conjuradores", "Nova Congelante"), ("Soulbound Keepsake", "Leonid Barthalomew")),
    }
    assert translations.keys() == fragments.keys()
    for locale, checks in fragments.items():
        for source, terms in zip(sources, checks, strict=True):
            translation = translations[locale][source]
            assert all(term in translation for term in terms), f"{locale}: expected {terms!r} in {translation!r}"

    print(f"{len(translations)} locales × {len(expected_sources)} strings, including {len(sources)} corrected entries per locale.")


if __name__ == "__main__":
    main()
