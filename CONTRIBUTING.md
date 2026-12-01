# Contributing to Dungeon Codex

## Interface text

1. Open the appropriate file in `Locales/`. The `enUS.lua` keys identify the original English messages. Save the file as UTF-8 without a BOM.
2. Edit the value of the key on a single line. Keep every Lua 5.1 format token, such as `%s` or `%d`, in the same order. Keep literal `%%` sequences in formatted strings. Independent sentences are preferable to combining fragments whose order varies by language.
3. Run the checks from the repository root.

   ```sh
   python3 tools/locales/check.py
   lua5.1 tools/locales/smoke_locale.lua
   ```

4. In WoW 3.3.5a, open `/dc options`, select the language, and let the interface reload. Check the catalogue, all four tabs, and the tracker at your normal UI scale. Test a long name, a search using the local script, and item and map actions.

For a new interface message, add the English key and reference it through `JD.L` in Lua. If a translation needs to be deferred, let the runtime use the English value. The checker reports that missing entry so contributors can find it. Never use a translated label as an ID, a lookup token, or a SavedVariables key.

To add a language, create its own locale file, add it to the manifest and the language picker, and update the coverage report. Use the language's own name in the picker. Add any actual client-locale alias explicitly in `Locales/Localization.lua`. Use letters and punctuation that the configured font supports. The shipped Cyrillic and CJK fonts can be regenerated when translations introduce additional glyphs. [Font sources and build instructions](Assets/Fonts/SOURCES.md)

## Game names and journal notes

Game names are keyed by existing IDs. Check the client build 12340 first, then use an attributable 3.3.5a data source. Include the ID, locale, source revision, and licensing information in your pull request. Put corrections to reproduced game names into the source-aware generators so that running them again retains your fix. Keep quest progression, flags, coordinates, and the original IDs in their existing tables. [World label sources](Locales/Data/WorldSources.md) · [Quest and item data sources](Locales/Data/Coverage.json)

To rebuild the shipped quest and item tables, gather the pinned AzerothCore SQL dumps and extract the world SQL from the supplementary TrinityCore archive. The generator verifies the source hashes before reading the names.

```sh
python3 tools/locales/generate_entity_locales.py --sources /path/to/azerothcore-sql --trinity-world /path/to/TDB_full_world.sql
```

The French text in `Database/` is the source for journal-authored tactics and quest summaries. To correct a translation, find the equivalent French key in the relevant language block of `Locales/Data/Narrative.lua`. Each row contains an exact French key, one tab, and the translated line. Keep the original meaning of mechanics, numbers, and quest steps, and check proper names against an ID-based source. These notes are community-written translations. [Coverage and translation provenance](Locales/COVERAGE.md)

New catalogue tactics and reviewed translations can go in `Locales/Data/CatalogueText.lua`, keyed by the exact French source text. Keep English available for fallback. For game data changes, record the client or server source and what the source establishes, add a focused regression if needed, and refresh the generated inventory from the baseline named in the report. [Catalogue coverage](DATA_COVERAGE.md)

## Packaging and releases

Run `python3 tools/package.py` with the Lua 5.1 compiler installed to validate the addon and build `dist/DungeonCodex.zip`. To publish a version, set the same version in `DungeonCodex.toc` and `Core.lua`, add its section to `CHANGELOG.md`, and push a matching `vX.Y.Z` tag. The workflow attaches the ZIP and extracts the notes for that version. Ordinary commits run validation. Maintainers can also run the workflow manually in **Actions** with an existing version tag. [Packaging workflow](.github/workflows/package.yml)
