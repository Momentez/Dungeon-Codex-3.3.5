# Dungeon Journal for WoW 3.3.5a

[Documentation française](README.fr.md)

An in-game guide to **Classic**, **Burning Crusade**, and **Wrath of the Lich King** dungeons and raids available in World of Warcraft **3.3.5a**. The addon targets interface version **30300** and requires no external addon libraries.

## Installation

1. Exit WoW and open the installation folder for the 3.3.5a client you play. Place the addon folder in `Interface/AddOns/`.
2. Name the folder `Journal-de-donjon-3.3.5` and make sure it contains `Journal-de-donjon-3.3.5.toc` directly. If you used **Code → Download ZIP** on GitHub, remove the `-main` suffix from the extracted folder name. If your archive tool added another folder, move the one that contains the `.toc` file.
3. Launch WoW, open **AddOns** on the character selection screen, and enable the Dungeon Journal.
4. In game, enter `/jd` or click the minimap button.

```text
Interface/AddOns/Journal-de-donjon-3.3.5/
├── Journal-de-donjon-3.3.5.toc
├── Bindings.xml
├── Core.lua
├── Assets/
├── Database/
├── Locales/
└── UI/
```

If the journal is missing from the AddOns list, check the path from the folder that contains the WoW executable. On Windows, show file extensions and check that the manifest ends in `.toc`. If the addon is enabled but `/jd` does nothing, enter `/console scriptErrors 1` followed by `/reload` to display any Lua error that occurs during loading.

## Language

**Use game language** follows the client language when supported. To override it, open **Options → Language** or enter `/jd options`. The addon saves your selection for the account and reloads the interface automatically. Select **Use game language** to follow the client again.

The journal offers English, French, Spanish, German, Russian, Simplified Chinese, Traditional Chinese, Korean, and Brazilian Portuguese. Automatic selection also recognizes British English and Mexican Spanish clients. Where a label is unavailable in your selected language, the journal uses an English label when available.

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
| `/jd` or `/journaldedonjon` | Toggle the journal |
| `/jd options` | Open language, discovery, shortcut, and other settings |
| `/jd minimap` | Toggle the minimap button |
| `/jd tracker` | Toggle the instance tracker |

Drag the title bar to move the journal and press **Esc** to close it. Drag the minimap button around the minimap. Right-click it to hide it and use `/jd minimap` to restore it. The journal assigns **Shift+J** the first time bindings are initialized if that combination is free and the journal has no binding. Change it in **Options** or the game’s key binding settings.

## Discovery and tracking

**Discovery mode** is off by default. When enabled, it hides encounters, their abilities, and their loot until the combat log records interaction with the encounter by you or your party or raid. Discoveries are saved for the account, including encounters observed with Discovery mode off.

The **instance tracker** shows remaining bosses and quest statuses in a recognized instance. It uses combat events observed during the current session, and scripted victories depend on the events sent by your server. It can discover Skeram, whose illusions share his creature ID. Confirm his defeat in game. After a reconnect, the tracker starts with combat events from the new session.

## Data and compatibility

Loot lists include encounter and chest drops plus selected items found elsewhere in the instance, grouped by difficulty. Role tags are guidance for items useful to multiple roles. Quest status depends on the server’s response and the visible quest log. Expand any collapsed quest log categories if a quest status remains unknown.

Encounter strategies and quest summaries were written in French. Other languages use preliminary machine translations for these texts. Structured objectives use reference labels where the ID, objective type, and quantity could be verified. Descriptions appear where documented.

Creature, spell, item, and quest IDs and map positions were cross-checked against AzerothCore’s Wrath tables and scripts and 3.3.5a client map data. Behavior can vary between servers. [Reference tables](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world) · [Instance scripts](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/src/server/scripts) · [Client 12340 map data](https://github.com/wowgaming/client-data/releases/tag/v20.0)

[Translation coverage](Locales/COVERAGE.md) · [Contributing translations](CONTRIBUTING.md) · [Changelog](CHANGELOG.md)
