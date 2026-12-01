# Références du catalogue Classic

Le catalogue couvre 19 cartes de donjon et cinq cartes de raid du client 3.3.5a. La comparaison de `Map.dbc`, `LFGDungeons.dbc` et `DungeonEncounter.dbc` porte sur le type de carte, la taille du raid, le niveau conseillé et les crédits de rencontre. Pour les donjons, le niveau cible du client sert lorsque la plage de recommandation est absente. Les raids Classic gardent le niveau 60, leur niveau cible, même lorsque le DBC propose une plage plus large. [Données du client 12340](https://github.com/wowgaming/client-data/releases/tag/v20.0) · [Crédits des rencontres AzerothCore](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world/instance_encounters.sql)

| Carte | Instance | Mode | Niveau conseillé | Crédits client reliés à un acteur |
| --- | --- | --- | --- | ---: |
| 33 | Donjon d’Ombrecroc | Normal, 5 | 18–21 | 8/8 |
| 34 | La Prison de Hurlevent | Normal, 5 | 22–25 | 5/5 |
| 36 | Les Mortemines | Normal, 5 | 17–20 | 7/7 |
| 43 | Cavernes des Lamentations | Normal, 5 | 17–20 | 8/8 |
| 47 | Kraal de Tranchebauge | Normal, 5 | 24–27 | 6/6 |
| 48 | Profondeurs de Brassenoire | Normal, 5 | 21–24 | 7/7 |
| 70 | Uldaman | Normal, 5 | 37–40 | 7/7 |
| 90 | Gnomeregan | Normal, 5 | 25–28 | 5/5 |
| 109 | Temple englouti | Normal, 5 | 47–50 | 8/8 |
| 129 | Souilles de Tranchebauge | Normal, 5 | 34–37 | 4/4 |
| 189 | Monastère écarlate | Normal, 5 | 29–40 | 7/7 |
| 209 | Zul’Farrak | Normal, 5 | 43–46 | 8/8 |
| 229 | Pic Rochenoire | Normal, carte de 10 au maximum | 57–63 | 14/14 |
| 230 | Profondeurs de Rochenoire | Normal, 5 | 49–56 | 18/19 |
| 289 | Scholomance | Normal, 5 | 60 | 13/13 |
| 329 | Stratholme | Normal, 5 | 60 | 13/13 |
| 349 | Maraudon | Normal, 5 | 41–48 | 8/8 |
| 389 | Gouffre de Ragefeu | Normal, 5 | 15–16 | 4/4 |
| 429 | Hache-Tripes | Normal, 5 | 55–60 | 16/16 |
| 309 | Zul’Gurub | Raid, 20 | 60 | 10/10 |
| 409 | Cœur du Magma | Raid, 40 | 60 | 10/10 |
| 469 | Repaire de l’Aile noire | Raid, 40 | 60 | 8/8 |
| 509 | Ruines d’Ahn’Qiraj | Raid, 20 | 60 | 6/6 |
| 531 | Temple d’Ahn’Qiraj | Raid, 40 | 60 | 9/9 |

Le rapprochement direct couvre 209 des 210 crédits Classic. Le dernier crédit concerne le Cercle de la loi. AzerothCore y indique l’annonceur `10096`, tandis que le Codex référence les adversaires que le groupe peut affronter. Les rencontres hors registre, comme les rares et les invocations de quête, demandent une vérification par script ou par apparition. [Donjons Classic](../Database/Classic_Bosses.lua) · [Raids Classic](../Database/Classic_RaidBosses.lua) · [Scripts des Profondeurs de Rochenoire](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/src/server/scripts/EasternKingdoms/BlackrockMountain/BlackrockDepths)

## Pic Rochenoire

Les fiches `32` et `44` du LFG désignent respectivement les ailes basse et haute. Elles partagent la carte `229`, une difficulté normale et la même entrée. Le LFG recommande les niveaux 57–58 en bas et 57–63 en haut. L'aile basse est proposée à cinq dans la recherche de groupe. La carte admet dix joueurs et l’aile haute n’a pas de file LFG. La clé interne du Codex reste `lower-blackrock-spire` pour conserver les découvertes. [Données des deux ailes](../Database/Legacy_Reference.lua)

Les 16 rencontres de l’aile basse restent en place. L’aile haute ajoute huit fiches, 28 lignes de compétences et 93 lignes de butin de rencontre. Les cinq crédits client ajoutés correspondent au Pyrogarde, à Solakar, à Rend avec Gyth, à la Bête et à Drakkisath. Deux rares, Jed et Goraluk, ainsi que l’invocation du seigneur Valthalak complètent le lot. Rend et Gyth partagent une fiche et le suivi contrôle leurs deux identifiants. Les vagues de Solakar, l’autel du Pyrogarde et l’arène de Rend sont signalés comme événements. Les effets des nouveaux sorts ont été comparés aux entrées correspondantes du client. L’identifiant alternatif du coup de tonnerre de Drakkisath reste à confirmer et la fiche l’omet. [Scripts du Pic Rochenoire](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/src/server/scripts/EasternKingdoms/BlackrockMountain/BlackrockSpire) · [Rares et actions SQL](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world/smart_scripts.sql)

Le butin passe de 93 à 198 lignes sur la carte. Les deux plans déjà listés au niveau de la zone sont désormais rattachés à Goraluk. Quatorze lignes de zone identifient des objets de quête, des contenants et une sélection de butin des ennemis ordinaires. La carapace chromatique est attachée à Gyth et la peau en parfait état au dépeçage de la Bête. AzerothCore utilise la table de dépeçage `10430` et TrinityCore TDB335.26091 utilise `60111` pour la même relation vers l’objet `12731`. Les tirages génériques du monde et les taux de butin restent hors de ce relevé. [Butin des créatures](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world/creature_loot_template.sql) · [Groupes référencés](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world/reference_loot_template.sql) · [Dépeçage](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world/skinning_loot_template.sql) · [TrinityCore TDB](https://github.com/TrinityCore/TrinityCore/releases/tag/TDB335.26091)

Le Pic passe de 19 à 49 associations de quête dans le catalogue. Le lot vérifie notamment l’événement de la Bête et de Pépin Preste-Jugeote, la marque de Drakkisath, la quête de Rend et l’invocation de Valthalak. Les deux serveurs de référence concordent sur les acteurs contrôlés de ces chaînes. Pour les donneurs invoqués sans position fixe exploitable sur la carte du client, le repère indique l’entrée et précise que le donneur apparaît dans l’instance. Les coordonnées du quartier-maître qui fournit les ordres de Main-noire désignent son point d’apparition extérieur. Les anciennes quêtes de la lignée d’Onyxia ne constituent pas une condition d’entrée du raid Wrath. [Donneurs PNJ](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world/creature_queststarter.sql) · [Remises aux objets du monde](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world/gameobject_questender.sql)

Neuf anciennes fiches facultatives ou rares restent sans compétence confirmée. Certains scripts, la position des PNJ invoqués, les conditions d’obtention et les crédits du journal de combat restent à vérifier en jeu. Les tests Lua 5.1 chargent le catalogue via le manifeste et exercent la clé sauvegardée, les deux ailes, les identifiants et les relations de butin et de quête du Pic. Les tables et scripts serveur bruts restent externes à l’addon. [Tests du catalogue Classic](../tools/tests/classic_catalogue.lua) · [Couverture par instance](../DATA_COVERAGE.md)
