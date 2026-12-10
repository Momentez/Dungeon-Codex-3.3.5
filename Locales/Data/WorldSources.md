# Origine des noms du catalogue

`World.lua` est une table de noms pour les identifiants déjà utilisés dans le journal. Le générateur part des 74 instances et des rencontres, donneurs de quête, zones et sorts associés dans le catalogue. Il conserve les libellés français des instances et des rencontres du journal.

- Les identifiants et les libellés anglais proviennent des tables `Map`, `LFGDungeons`, `WorldMapArea`, `AreaTable`, `DungeonEncounter` et `Spell` du client 3.3.5a, build 12340. [Archive des données client](https://github.com/wowgaming/client-data/releases/tag/v20.0)
- Les noms de créatures et d’objets du monde proviennent des tables `creature_template` et `gameobject_template` d’AzerothCore, avec leurs tables `_locale`. Les associations vérifiées utilisent les entrées de donneurs et les crédits d’instance. Les noms de sorts ajoutés par le serveur utilisent `spell_dbc` quand une entrée du client manque. [Tables AzerothCore épinglées](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world)
- Les noms localisés des instances, des zones et de certaines rencontres sont recoupés avec les dictionnaires communautaires LibBabble-Zone-3.0 et LibBabble-Boss-3.0, crédités à ckknight, nevcairiel et Ackis. Pour les sous-zones, le dictionnaire LibBabble-SubZone-3.0 d’arith est archivé dans sa révision du 6 août 2010. Les dictionnaires indiquent une licence MIT. [LibBabble-Zone et LibBabble-Boss](https://github.com/Gescht/AtlasLoot3.3.5a/tree/f437767f282566abd8424cb4119476c586e3b3a3/AtlasLoot/Libs) · [LibBabble-SubZone](https://github.com/txpeaceofficer09/Atlas-3.3.5/tree/56c102057d5ed9d3b15894783edde2fb896a30ad/Atlas/Libs/LibBabble-SubZone-3.0)
- Les variantes d’une créature peuvent hériter du nom localisé d’une entrée au même nom anglais si toutes les correspondances s’accordent. Certains titres de rencontres collectives assemblent les noms de leurs participants. Ces titres d’affichage sont propres au journal.
- Pour esES et esMX, le nom `Prueba del Campeón` du donjon correspond à LibBabble-SubZone-3.0 et à la quête 14199. La quête 24589 confirme le nom `Prueba del Cruzado` du raid. [Quêtes localisées d’AzerothCore](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world/quest_template_locale.sql)

## Couverture de la table

Ces nombres comptent les entrées présentes pour chaque langue. Des noms propres gardent la même orthographe dans plusieurs langues. Les 1 580 identifiants de créatures incluent les variantes de difficulté et les donneurs de quête.

| Langue | Instances | Zones | Rencontres | Créatures | Objets du monde | Sorts |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| enUS | 74 / 74 | 75 / 75 | 515 / 515 | 1580 / 1580 | 23 / 23 | 1638 / 1638 |
| frFR | 74 / 74 | 75 / 75 | 515 / 515 | 1476 / 1580 | 23 / 23 | 0 / 1638 |
| deDE | 74 / 74 | 75 / 75 | 512 / 515 | 1462 / 1580 | 23 / 23 | 0 / 1638 |
| esES | 74 / 74 | 75 / 75 | 509 / 515 | 1480 / 1580 | 23 / 23 | 0 / 1638 |
| esMX | 73 / 74 | 75 / 75 | 508 / 515 | 1478 / 1580 | 23 / 23 | 0 / 1638 |
| ruRU | 74 / 74 | 75 / 75 | 515 / 515 | 1580 / 1580 | 23 / 23 | 0 / 1638 |
| zhCN | 74 / 74 | 75 / 75 | 515 / 515 | 1580 / 1580 | 23 / 23 | 0 / 1638 |
| zhTW | 74 / 74 | 75 / 75 | 515 / 515 | 1580 / 1580 | 23 / 23 | 0 / 1638 |
| koKR | 74 / 74 | 75 / 75 | 515 / 515 | 1580 / 1580 | 23 / 23 | 0 / 1638 |
| ptBR | 0 / 74 | 0 / 75 | 0 / 515 | 0 / 1580 | 0 / 23 | 0 / 1638 |

L’archive des tables DBC utilisée fournit les noms des sorts en anglais. Le client fournit ses noms localisés quand sa langue correspond à celle du journal. Les noms des sources et les libellés d’interface ont des couvertures différentes. La table conserve la possibilité de repli pour les entrées esMX manquantes et pour les données du catalogue en portugais.

La bêta inclut les noms anglais des nouvelles variantes de sorts et des récompenses de quête visibles. Le titre composite de Rend et Gyth assemble les noms des deux PNJ. Les noms du Pic Rochenoire et de ses ailes utilisent le registre 12340, les dictionnaires historiques et des libellés d’aile explicites lorsque la traduction historique reste ambiguë.

## Régénération

Préparez les six fichiers DBC du build 12340 et les exports SQL épinglés `creature_template`, `creature_template_locale`, `creature_queststarter`, `gameobject_template`, `gameobject_template_locale`, `gameobject_queststarter`, `instance_encounters` et `spell_dbc` dans le même répertoire. Placez les trois fichiers LibBabble dans un autre répertoire sous les noms `Zone.lua`, `Boss.lua` et `SubZone.lua`.

```sh
python3 tools/locales/generate_world_locales.py --sources /chemin/donnees-12340 --babble /chemin/libbabble
```

Le script requiert Lua 5.1 pour lire les tables du catalogue. L’option `--lua` accepte le chemin d’un interpréteur installé sous un autre nom.
