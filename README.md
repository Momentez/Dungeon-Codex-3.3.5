# Dungeon Codex

<img src="docs/DungeonCodex_Logo.png" alt="Official Dungeon Codex logo" width="240" height="240">

[Documentation française](README.fr.md)

Dungeon Codex **1.2.0** is an in-game guide to **Classic**, **Burning Crusade**, and **Wrath of the Lich King** dungeons and raids available in World of Warcraft **3.3.5a**. The addon targets interface version **30300** and requires no external addon libraries.

The **1.3.0-beta.2** prerelease is available for testing in WoW. [Prerelease](https://github.com/Momentez/Dungeon-Codex-3.3.5/releases/tag/v1.3.0-beta.2) · [Loot audit](LOOT_AUDIT.md) · [Catalogue coverage](DATA_COVERAGE.md) · [Test checklist](TESTING.md)

## Installation

1. Exit WoW completely and open the installation folder for the 3.3.5a client you play.
2. Download the packaged release and extract it into `Interface/AddOns/`. Verify that the manifest is at `Interface/AddOns/DungeonCodex/DungeonCodex.toc`. [Download DungeonCodex.zip](https://github.com/Momentez/Journal-de-donjon-3.3.5/releases/latest/download/DungeonCodex.zip)
3. Launch WoW, open **AddOns** on the character selection screen, and enable **Dungeon Codex**.
4. In game, enter `/dc` or click the minimap button.

```text
Interface/AddOns/DungeonCodex/
├── DungeonCodex.toc
├── Bindings.xml
├── Core.lua
├── Assets/
├── Database/
├── Locales/
└── UI/
```

If Dungeon Codex is missing from the AddOns list, check the path from the folder that contains the WoW executable. On Windows, show file extensions and check that the manifest ends in `.toc`. If the addon is enabled but `/dc` does nothing, enter `/console scriptErrors 1` followed by `/reload` to display any Lua error that occurs during loading.

## Updates and migration

To update Dungeon Codex, exit WoW, back up your `WTF/` folder, and replace `Interface/AddOns/DungeonCodex/` with the folder from the latest packaged release. Keep your `WTF/` folder so the game retains your settings and progress. [Download DungeonCodex.zip](https://github.com/Momentez/Journal-de-donjon-3.3.5/releases/latest/download/DungeonCodex.zip)

If you are upgrading from **Journal de Donjon**, the previous installation folder was `Interface/AddOns/Journal-de-donjon-3.3.5/`. WoW loads `DungeonCodex.lua` for the new addon. Copy your old files into that name so Dungeon Codex can read your settings and progress.

1. Close WoW completely and back up your `WTF/` folder.
2. In each applicable folder below, copy `Journal-de-donjon-3.3.5.lua` to `DungeonCodex.lua` in the same folder. Keep the original file. Skip any folder without the old file. If `DungeonCodex.lua` is already present, back up both files and skip the copy so you preserve the settings already used by Dungeon Codex.

   | Settings | Folder |
   | --- | --- |
   | Account preferences and discoveries | `WTF/Account/<account>/SavedVariables/` |
   | Filters and quest overrides for each character | `WTF/Account/<account>/<realm>/<character>/SavedVariables/` |

3. Install Dungeon Codex. Disable the previous addon in the character selection screen's **AddOns** list. You can also back up and remove only its `Interface/AddOns/Journal-de-donjon-3.3.5/` folder. Keep the original saves in `WTF/`.

Dungeon Codex recognizes the legacy data tables in the copied files. Your existing shortcut carries over automatically because Dungeon Codex uses the same binding identifier. Leave `bindings-cache.wtf` in place.

## Language

**Use game language** follows the client language when supported. To override it, open **Options → Language** or enter `/dc options`. The addon saves your selection for the account and reloads the interface automatically. Select **Use game language** to follow the client again.

Dungeon Codex supports nine languages. Choose English, French, Spanish, German, Russian, Simplified Chinese, Traditional Chinese, Korean, or Brazilian Portuguese. Automatic selection also recognizes British English and Mexican Spanish clients. Where a label is unavailable in your selected language, the journal uses an English label when available.

Native item and spell tooltips, game links, and the world map display text supplied by your WoW client. They may appear in a different language from the journal.

## Browse the journal

- **Catalogue.** Filter by expansion, instance type, and difficulty. Classic has 19 five-player dungeon maps, including Lower Blackrock Spire. Burning Crusade has 16 dungeons with Normal and Heroic modes. Classic raids use 20- or 40-player modes. Burning Crusade raids use 10- or 25-player modes. The 3.3.5a versions of Onyxia and Naxxramas appear under Wrath. Instance cards show the recommended character level and average item level of the listed gear for the selected mode.
- **Search.** Find instances and quests across all three expansions. Open a quest result to go directly to its details. **At my level** checks your level against the recommended range for the selected difficulty.
- **Bosses and abilities.** Select an encounter to see its portrait or model when available, documented phases, and abilities. Hover over a spell for the native tooltip and **Shift-click** to link it in chat.
- **Loot.** Choose an encounter or view all instance loot. Combine name search with filters for quality, armor, slot, and role. **My class** uses known equipment types and class restrictions. **Equippable items** hides items such as materials and recipes. **Ctrl-click** eligible gear to preview it in the dressing room.
- **Quests and prerequisites.** Select a quest for its status, level requirement, starting point, documented objectives and prerequisites, and rewards. The status menu saves an override on the current character. Select **Automatic** to return to the status derived from the quest log, server history, and known prerequisites. Click a prerequisite to expand its details and any earlier steps. Click it again to collapse it.
- **Entrance and map.** **View on map** places a pin when a location is documented. Each entrance has its own area, coordinates, and map preview. **Enlarge** opens a larger preview inside the journal. Known access requirements appear by difficulty and faction. Wings sharing a map appear under the same instance. When an indoor quest giver’s precise location is unavailable, the pin may mark the instance entrance and identify it as such.

## Commands and shortcuts

| Command | Action |
| --- | --- |
| `/dc` or `/dungeoncodex` | Open or close Dungeon Codex |
| `/dc options` | Open language, discovery, shortcut, and other settings |
| `/dc minimap` | Toggle the minimap button |
| `/dc tracker` | Toggle the instance tracker |

The aliases `/jd` and `/journaldedonjon` still accept the same commands and options.

Drag the title bar to move the journal and press **Esc** to close it. Drag the minimap button around the minimap. Right-click it to hide it and use `/dc minimap` to restore it. The journal assigns **Shift+J** the first time bindings are initialized if that combination is free and the journal has no binding. Change it in **Options** or the game’s key binding settings.

## Discovery and tracking

**Discovery mode** is off by default. When enabled, it hides encounters, their abilities, and their loot until the combat log records interaction with the encounter by you or your party or raid. Discoveries are saved for the account, including encounters observed with Discovery mode off.

The **instance tracker** shows remaining bosses and quest statuses in a recognized instance. It uses combat events observed during the current session, and scripted victories depend on the events sent by your server. It can discover Skeram, whose illusions share his creature ID. Confirm his defeat in game. After a reconnect, the tracker starts with combat events from the new session.

## Data and compatibility

Loot lists include encounter and chest drops plus selected items found elsewhere in the instance, grouped by difficulty. Role tags are guidance for items useful to multiple roles. Quest status depends on the server’s response and the visible quest log. Expand any collapsed quest log categories if a quest status remains unknown.

Encounter strategies and quest summaries were written in French. Other languages use preliminary machine translations for these texts. Structured objectives use reference labels where the ID, objective type, and quantity could be verified. Descriptions appear where documented.

Creature, spell, item, and quest IDs and map positions were cross-checked against AzerothCore’s Wrath tables and scripts and 3.3.5a client map data. Behavior can vary between servers. [Reference tables](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world) · [Instance scripts](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/src/server/scripts) · [Client 12340 map data](https://github.com/wowgaming/client-data/releases/tag/v20.0)

[Translation coverage](Locales/COVERAGE.md) · [Contributing translations](CONTRIBUTING.md) · [Changelog](CHANGELOG.md)
