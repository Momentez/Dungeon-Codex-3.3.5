# Translation coverage

Each value describes the text bundled for that locale before client lookup or English fallback. The `esMX` interface and journal notes use the Spanish dictionaries. The counts for game data are independent of the interface coverage. Names common to multiple languages are counted in each locale when supported by the source.

| Locale | UI / 280 | Journal notes / 5,356 | Instances / 74 | Map zones / 75 | Encounters / 515 | Quest titles / 1,365 | Quest starters / 1,361 | Items / 8,971 | Spell names / 1,638 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| enUS | 100% | 100% | 100% | 100% | 100% | 100% | 99.8% (1358) | 100% | 100% |
| frFR | 100% | 100% | 100% | 100% | 100% | 100% | 100% | 99.7% (8945) | 0.0% (0) |
| deDE | 100% | 95.9% (5138) | 100% | 100% | 99.4% (512) | 100% | 78.9% (1074) | 99.8% (8953) | 0.0% (0) |
| esES | 100% | 95.9% (5138) | 100% | 100% | 98.8% (509) | 100% | 79.7% (1085) | 99.9% (8959) | 0.0% (0) |
| esMX | 100% | 95.9% (5138) | 98.6% (73) | 100% | 98.6% (508) | 100% | 79.8% (1086) | 99.9% (8959) | 0.0% (0) |
| ruRU | 100% | 95.9% (5138) | 100% | 100% | 100% | 100% | 99.8% (1358) | 100% | 0.0% (0) |
| zhCN | 100% | 95.9% (5138) | 100% | 100% | 100% | 100% | 99.8% (1358) | 100% | 0.0% (0) |
| zhTW | 100% | 95.9% (5138) | 100% | 100% | 100% | 100% | 99.8% (1358) | 100% | 0.0% (0) |
| koKR | 100% | 95.9% (5138) | 100% | 100% | 100% | 0.0% (0) | 99.8% (1358) | 100% | 0.0% (0) |
| ptBR | 100% | 95.9% (5138) | 0.0% (0) | 0.0% (0) | 0.0% (0) | 0.0% (0) | 0.0% (0) | 0.0% (0) | 0.0% (0) |

## Sources and gaps

- **Game data.** The client build 12340 and period community dictionaries supply world labels. AzerothCore supplies title, creature and item labels. The 3.3.5 TrinityCore supplement fills 935 Chinese Traditional quest titles. The supplement uses the published 3.3.5 database release and its title rows carry `VerifiedBuild=0`. Data supplied by community projects is attributed to those projects. Only short names and ID associations were imported. [World sources](Data/WorldSources.md) · [Quest and item counts and source hashes](Data/Coverage.json) · [GPL text for the database sources](Data/Licenses/GPL-2.0.txt) · [MIT notice for LibBabble](Data/Licenses/LibBabble-MIT.txt)
- **Native client labels.** Matching locales can use the client's spell and item names and titles for quests seen in the quest log. Available data varies by client and server. An English spell label is shown when a matching localized label is unavailable. Item and spell tooltips, chat links, and map textures are provided by the game and use the game's locale.
- **Korean and Brazilian Portuguese.** The dataset lacks verified Korean quest titles beyond the live quest log. The 3.3.5 data sources used here contain no Brazilian Portuguese game names. Brazilian Portuguese is selectable manually, with the translated interface and journal notes. Missing game names are shown in English. Some source sets have gaps in German and Spanish quest starter labels and in item translations.
- **Journal notes.** Boss strategies, ability explanations, quest objective summaries and related notes are based on the journal's French source. The other versions are preliminary machine-assisted translations and may need editing. Quest objectives use localized item and creature names when the source ID, verb and quantity can be matched. The journal includes authored quest summaries, with prose descriptions where documented. These notes are separate from the game's original quest dialogue. [Counts for authored text](Data/NarrativeCoverage.json) · [Guide to contributing translations](../CONTRIBUTING.md)
- **Catalogue beta.** The new quest notes include 167 structured or actor-based templates and 19 authored lines. New encounter notes are authored in French and English. Additional translations are bundled for a subset of TBC notes. Newly written tactics without a translation use the English fallback. The per-instance report counts both sets of notes and records language coverage before fallback. [New encounter notes](Data/CatalogueText.lua) · [Catalogue breakdown](../DATA_COVERAGE.md)

## Translation tooling credits

Journal notes were translated offline with Argos/OPUS models distributed by the pinned language-pack release. The French–English, English–Portuguese and English–Chinese packages credit Jörg Tiedemann and Santhosh Thottingal for OPUS-MT, with original models licensed CC BY 4.0. Russian uses Mozilla's Bergamot English–Russian model under MPL 2.0. Traditional Chinese conversion uses OpenCC with further corrections. The repository ships the translated notes. [Argos model notices and release](https://github.com/20KRUST/RustTranslator-LanguagePacks/releases/tag/packs-2026-09-09) · [OPUS-MT](https://github.com/Helsinki-NLP/Opus-MT) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) · [Bergamot model sources and notice](https://github.com/Dobryev-qa/lexio-models/tree/lexio-models-v1) · [OpenCC](https://github.com/BYVoid/OpenCC)
