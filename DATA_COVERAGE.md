# Couverture et fiabilité du catalogue de Dungeon Codex

Les tableaux suivants décrivent la bêta 1. Le comparatif du butin de la bêta 2 répertorie les nouveaux changements. [Audit du butin](LOOT_AUDIT.md)

Ce rapport compare la bêta `1.3.0-beta.1` avec `1.2.1-rc.2` (`8a5c04d3510b3b5a548b3dd2ef6b39ccc80cb4e8`). Le test charge les données déclarées dans le TOC sous Lua 5.1. Les rapprochements ciblent le build 12340 et les bases WotLK référencées. La simulation ne mesure pas ce que le client ou un serveur précis fera en jeu. [Audit](AUDIT.md) · [Qualification dans WoW](TESTING.md)

## Lecture du rapport

- **Vérifié en source.** Identifiant, relation ou projection vérifiés avec les données du client ou deux références concordantes. Une position de portail extérieure vient du centre du déclencheur et reste arrondie dans l’interface.
- **Partiel.** Fiche présente, avec certaines relations encore incertaines ou absentes. Une position d’apparition de référence est issue de la base serveur. Elle est présentée comme telle. Un accès intérieur représenté par une autre entrée porte un libellé d’approche et des coordonnées approximatives.
- **Non vérifié en jeu.** Déclenchement, disponibilité, comportement réel, ordre des événements, accessibilité des portails et taux de butin. Ce statut concerne toutes les instances de la bêta.
- **Comptage.** Une carte peut contenir plusieurs ailes. Une compétence ou une ligne de butin peut couvrir plusieurs modes. Une quête liée à plusieurs cartes compte sur chaque carte. La colonne Départs / remises compte les quêtes de la carte qui ont au moins un repère de chaque type. Un zéro signale une absence de donnée dans le catalogue. Certains événements utilisent le butin d’un coffre ou d’un autre acteur de rencontre.
- **Langues.** Chaque cellule indique `noms livrés / noms attendus · textes livrés / textes attendus`. Les noms comprennent la carte, les rencontres, les zones des repères, les titres de quête, les objets affichés et les sorts des fiches. Chaque texte distinct compte une fois par instance. Les tableaux précèdent la résolution native et le repli anglais. Une chaîne source française ou une traduction automatique compte dans la couverture tout en restant séparée de la vérification éditoriale. [Couverture par langue](Locales/COVERAGE.md)

## Sources et périmètre de comparaison

- **C** désigne les tables du client WoW 3.3.5a build 12340. `Map`, `LFGDungeons`, `DungeonEncounter`, `Spell` et `SpellDifficulty` éclairent le périmètre, les modes et les compétences. `AreaTrigger`, `WorldMapArea` et `DungeonMap` permettent de projeter des repères. Aucun fichier DBC ou MPQ n’est distribué. [Archive d’origine](https://github.com/wowgaming/client-data/releases/tag/v20.0) · [Sources des libellés historiques](Locales/Data/WorldSources.md)
- **A/T** désigne AzerothCore à la révision `0cb60ead1d8458f9f00df67d9444e71f29038894` et des rapprochements ciblés avec TrinityCore 3.3.5 et sa base `TDB335.26091`. Les tables et scripts serveur couvrent les crédits, les listes de butin, les acteurs de quête, les conditions et les téléportations. Les scripts reconstruisent le comportement côté serveur. Les écarts signalés peuvent refléter une interprétation, une correction de projet ou une personnalisation du serveur. [AzerothCore épinglé](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894) · [TDB 3.3.5](https://github.com/TrinityCore/TrinityCore/releases/tag/TDB335.26091) · [Notice GPLv2](Locales/Data/Licenses/GPL-2.0.txt)
- **Libellés et rédaction.** Les noms courts s’appuient sur les sources documentées et les dictionnaires historiques LibBabble, sous licence MIT. Les nouvelles descriptions rédigées pour le journal n’incorporent pas le dialogue des quêtes ni le texte de guides externes. Le code et les créations d’origine de Dungeon Codex attendent toujours une décision de licence du mainteneur. Un import de textes intégraux ou d’une base externe demande des droits explicites. [Avis MIT](Locales/Data/Licenses/LibBabble-MIT.txt) · [Suivi de la licence dans l’audit](AUDIT.md#sources-licences-et-provenance)

Les 74 cartes sont inventoriées. Naxxramas du niveau 60, l’ancien Repaire d’Onyxia et les cartes de test ou non ouvertes ne forment pas des instances jouables supplémentaires dans ce catalogue 3.3.5a. Les ailes du Pic Rochenoire utilisent la carte `229`. Les situations saisonnières dépendent du calendrier et des règles serveur.

Les notes de vérification détaillent les rapprochements par carte, les corrections et les différences entre les sources. [Classic](docs/ClassicSources.md) · [Burning Crusade](docs/BurningCrusadeSources.md) · [Wrath](docs/WrathSources.md) · [Butin](docs/LootSources.md) · [Quêtes](docs/QuestSources.md)

Sur les 94 repères d’accès, 90 proviennent de la projection des déclencheurs du build 12340, y compris les Ruines d’Ahn’Qiraj sur la carte du continent et le Fort Pourpre au premier étage du plan de Dalaran. Les quatre autres représentent les deux voies d’approche et les raccourcis par Lothos et par l’orbe. L’ouverture et les conditions réelles de ces accès restent à vérifier dans le client.

<!-- BEGIN CATALOGUE COUNTS -->

## Comparatif avant et après

| Extension | Mesure | 1.2.1-rc.2 | 1.3.0-beta.1 | Écart |
| --- | --- | --- | --- | --- |
| Classic | Cartes d’instance | 24 | 24 | +0 |
| Classic | Couples carte et difficulté | 24 | 24 | +0 |
| Classic | Fiches de rencontre | 266 | 274 | +8 |
| Classic | Lignes de compétences | 621 | 649 | +28 |
| Classic | Associations quête–instance | 482 | 520 | +38 |
| Classic | Lignes de butin | 3840 | 3948 | +108 |
| Classic | Repères d’entrée ou d’approche | 36 | 39 | +3 |
| Classic | Fiches de quête en instance avec repère de départ | 482 | 514 | +32 |
| Classic | Fiches de quête en instance avec repère de remise | 0 | 353 | +353 |
| Classic | Fiches de rencontre sans compétence renseignée | 9 | 9 | +0 |
| Classic | Fiches de rencontre sans butin propre renseigné | 1 | 0 | -1 |
| The Burning Crusade | Cartes d’instance | 25 | 25 | +0 |
| The Burning Crusade | Couples carte et difficulté | 41 | 41 | +0 |
| The Burning Crusade | Fiches de rencontre | 114 | 114 | +0 |
| The Burning Crusade | Lignes de compétences | 422 | 472 | +50 |
| The Burning Crusade | Associations quête–instance | 190 | 195 | +5 |
| The Burning Crusade | Lignes de butin | 2314 | 2314 | +0 |
| The Burning Crusade | Repères d’entrée ou d’approche | 26 | 26 | +0 |
| The Burning Crusade | Fiches de quête en instance avec repère de départ | 190 | 191 | +1 |
| The Burning Crusade | Fiches de quête en instance avec repère de remise | 0 | 128 | +128 |
| The Burning Crusade | Fiches de rencontre sans compétence renseignée | 0 | 0 | +0 |
| The Burning Crusade | Fiches de rencontre sans butin propre renseigné | 0 | 0 | +0 |
| Wrath of the Lich King | Cartes d’instance | 25 | 25 | +0 |
| Wrath of the Lich King | Couples carte et difficulté | 56 | 56 | +0 |
| Wrath of the Lich King | Fiches de rencontre | 125 | 125 | +0 |
| Wrath of the Lich King | Lignes de compétences | 467 | 479 | +12 |
| Wrath of the Lich King | Associations quête–instance | 165 | 172 | +7 |
| Wrath of the Lich King | Lignes de butin | 5093 | 5133 | +40 |
| Wrath of the Lich King | Repères d’entrée ou d’approche | 25 | 29 | +4 |
| Wrath of the Lich King | Fiches de quête en instance avec repère de départ | 165 | 168 | +3 |
| Wrath of the Lich King | Fiches de quête en instance avec repère de remise | 0 | 66 | +66 |
| Wrath of the Lich King | Fiches de rencontre sans compétence renseignée | 0 | 0 | +0 |
| Wrath of the Lich King | Fiches de rencontre sans butin propre renseigné | 0 | 0 | +0 |
| Toutes | Cartes d’instance | 74 | 74 | +0 |
| Toutes | Couples carte et difficulté | 121 | 121 | +0 |
| Toutes | Fiches de rencontre | 505 | 513 | +8 |
| Toutes | Lignes de compétences | 1510 | 1600 | +90 |
| Toutes | Associations quête–instance | 837 | 887 | +50 |
| Toutes | Lignes de butin | 11247 | 11395 | +148 |
| Toutes | Repères d’entrée ou d’approche | 87 | 94 | +7 |
| Toutes | Fiches de quête en instance avec repère de départ | 837 | 873 | +36 |
| Toutes | Fiches de quête en instance avec repère de remise | 0 | 547 | +547 |
| Toutes | Fiches de rencontre sans compétence renseignée | 9 | 9 | +0 |
| Toutes | Fiches de rencontre sans butin propre renseigné | 1 | 0 | -1 |

## Inventaire par instance

### Classic

| Instance | Type | Modes | Rencontres | Compétences | Quêtes | Butin | Repères d’accès | Départs / remises | Sources | Limites visibles |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Donjon d’Ombrecroc (`33`) | Donjon | 1 | 10 (+0) | 21 (+0) | 9 (+3) | 38 (+0) | 1 | 8/5 | C, A/T | 4 remises sans repère |
| La Prison de Hurlevent (`34`) | Donjon | 1 | 6 (+0) | 9 (+0) | 6 (+0) | 138 (+0) | 1 | 6/5 | C, A/T | 1 sans sort, 1 remises sans repère |
| Les Mortemines (`36`) | Donjon | 1 | 8 (+0) | 13 (+0) | 7 (+0) | 30 (+0) | 1 | 7/7 | C, A/T | Voir limites communes |
| Cavernes des Lamentations (`43`) | Donjon | 1 | 9 (+0) | 13 (+0) | 9 (+0) | 35 (+0) | 1 | 9/9 | C, A/T | 2 sans sort |
| Kraal de Tranchebauge (`47`) | Donjon | 1 | 8 (+0) | 15 (+0) | 9 (+0) | 65 (+0) | 1 | 9/8 | C, A/T | 1 remises sans repère |
| Profondeurs de Brassenoire (`48`) | Donjon | 1 | 8 (+0) | 12 (+0) | 13 (+0) | 52 (+0) | 1 | 13/12 | C, A/T | 1 sans sort, 1 remises sans repère |
| Uldaman (`70`) | Donjon | 1 | 8 (+0) | 18 (+0) | 18 (+0) | 53 (+0) | 2 | 18/14 | C, A/T | 4 remises sans repère |
| Gnomeregan (`90`) | Donjon | 1 | 6 (+0) | 10 (+0) | 25 (+0) | 60 (+0) | 2 | 25/15 | C, A/T | 1 sans sort, 10 remises sans repère |
| Temple englouti (`109`) | Donjon | 1 | 15 (+0) | 32 (+0) | 22 (+0) | 126 (+0) | 1 | 22/17 | C, A/T | 5 remises sans repère |
| Souilles de Tranchebauge (`129`) | Donjon | 1 | 7 (+0) | 14 (+0) | 7 (+0) | 45 (+0) | 1 | 7/5 | C, A/T | 2 remises sans repère |
| Monastère écarlate (`189`) | Donjon | 1 | 11 (+0) | 24 (+0) | 8 (+0) | 97 (+0) | 4 | 8/8 | C, A/T | Voir limites communes |
| Zul’Farrak (`209`) | Donjon | 1 | 11 (+0) | 26 (+0) | 8 (+0) | 404 (+0) | 1 | 8/7 | C, A/T | 1 remises sans repère |
| Pic Rochenoire (`229`) | Donjon | 1 | 24 (+8) | 58 (+28) | 49 (+30) | 198 (+105) | 1 | 49/40 | C, A/T | 3 sans sort, 9 remises sans repère |
| Profondeurs de Rochenoire (`230`) | Donjon | 1 | 29 (+0) | 63 (+0) | 48 (+1) | 310 (+0) | 1 | 47/30 | C, A/T | 1 sans sort, 18 remises sans repère |
| Scholomance (`289`) | Donjon | 1 | 16 (+0) | 37 (+0) | 15 (+0) | 265 (+3) | 1 | 15/14 | C, A/T | 1 remises sans repère |
| Stratholme (`329`) | Donjon | 1 | 20 (+0) | 40 (+0) | 24 (+0) | 230 (+0) | 2 | 24/19 | C, A/T | 5 remises sans repère |
| Maraudon (`349`) | Donjon | 1 | 9 (+0) | 21 (+0) | 12 (+0) | 45 (+0) | 2 | 12/8 | C, A/T | 4 remises sans repère |
| Gouffre de Ragefeu (`389`) | Donjon | 1 | 4 (+0) | 7 (+0) | 7 (+0) | 50 (+0) | 1 | 7/6 | C, A/T | 1 remises sans repère |
| Hache-Tripes (`429`) | Donjon | 1 | 19 (+0) | 44 (+0) | 43 (+4) | 309 (+0) | 6 | 39/11 | C, A/T | 32 remises sans repère |
| Zul’Gurub (`309`) | Raid | 1 | 13 (+0) | 50 (+0) | 86 (+0) | 224 (+0) | 1 | 86/74 | C, A/T | 12 remises sans repère |
| Cœur du Magma (`409`) | Raid | 1 | 10 (+0) | 34 (+0) | 11 (+0) | 380 (+0) | 3 dont 2 approx. | 11/6 | C, A/T | 5 remises sans repère |
| Repaire de l’Aile noire (`469`) | Raid | 1 | 8 (+0) | 30 (+0) | 3 (+0) | 257 (+0) | 2 dont 2 approx. · Orbe et accès intérieur | 3/2 | C, A/T | 1 remises sans repère |
| Ruines d’Ahn’Qiraj (`509`) | Raid | 1 | 6 (+0) | 21 (+0) | 29 (+0) | 328 (+0) | 1 · Carte du continent | 29/29 | C, A/T | Voir limites communes |
| Temple d’Ahn’Qiraj (`531`) | Raid | 1 | 9 (+0) | 37 (+0) | 52 (+0) | 209 (+0) | 1 | 52/2 | C, A/T | 50 remises sans repère |

#### Langues · Classic

| Instance | frFR | enUS | esES | deDE | ruRU | zhCN | zhTW | koKR | ptBR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Donjon d’Ombrecroc (`33`) | 71/92 · 60/60 | 92/92 · 58/60 | 71/92 · 58/60 | 71/92 · 58/60 | 71/92 · 58/60 | 71/92 · 58/60 | 71/92 · 58/60 | 71/92 · 58/60 | 0/92 · 58/60 |
| La Prison de Hurlevent (`34`) | 111/121 · 33/33 | 121/121 · 33/33 | 111/121 · 33/33 | 111/121 · 33/33 | 112/121 · 33/33 | 112/121 · 33/33 | 112/121 · 33/33 | 112/121 · 33/33 | 0/121 · 33/33 |
| Les Mortemines (`36`) | 60/73 · 45/45 | 73/73 · 45/45 | 60/73 · 45/45 | 60/73 · 45/45 | 60/73 · 45/45 | 60/73 · 45/45 | 60/73 · 45/45 | 60/73 · 45/45 | 0/73 · 45/45 |
| Cavernes des Lamentations (`43`) | 62/72 · 53/53 | 72/72 · 53/53 | 62/72 · 53/53 | 62/72 · 53/53 | 62/72 · 53/53 | 62/72 · 53/53 | 62/72 · 53/53 | 62/72 · 53/53 | 0/72 · 53/53 |
| Kraal de Tranchebauge (`47`) | 78/95 · 54/54 | 95/95 · 54/54 | 77/95 · 54/54 | 79/95 · 54/54 | 80/95 · 54/54 | 80/95 · 54/54 | 80/95 · 54/54 | 80/95 · 54/54 | 0/95 · 54/54 |
| Profondeurs de Brassenoire (`48`) | 84/97 · 58/58 | 97/97 · 58/58 | 83/97 · 58/58 | 84/97 · 58/58 | 85/97 · 58/58 | 85/97 · 58/58 | 85/97 · 58/58 | 85/97 · 58/58 | 0/97 · 58/58 |
| Uldaman (`70`) | 82/100 · 67/67 | 100/100 · 67/67 | 81/100 · 67/67 | 82/100 · 67/67 | 82/100 · 67/67 | 82/100 · 67/67 | 82/100 · 67/67 | 82/100 · 67/67 | 0/100 · 67/67 |
| Gnomeregan (`90`) | 92/103 · 64/64 | 103/103 · 64/64 | 92/103 · 64/64 | 92/103 · 64/64 | 93/103 · 64/64 | 93/103 · 64/64 | 93/103 · 64/64 | 93/103 · 64/64 | 0/103 · 64/64 |
| Temple englouti (`109`) | 151/175 · 103/103 | 175/175 · 103/103 | 151/175 · 103/103 | 151/175 · 103/103 | 151/175 · 103/103 | 151/175 · 103/103 | 151/175 · 103/103 | 151/175 · 103/103 | 0/175 · 103/103 |
| Souilles de Tranchebauge (`129`) | 54/68 · 44/44 | 68/68 · 44/44 | 53/68 · 44/44 | 53/68 · 44/44 | 54/68 · 44/44 | 54/68 · 44/44 | 54/68 · 44/44 | 54/68 · 44/44 | 0/68 · 44/44 |
| Monastère écarlate (`189`) | 101/124 · 67/67 | 124/124 · 67/67 | 101/124 · 67/67 | 101/124 · 67/67 | 101/124 · 67/67 | 101/124 · 67/67 | 101/124 · 67/67 | 101/124 · 67/67 | 0/124 · 67/67 |
| Zul’Farrak (`209`) | 189/215 · 62/62 | 215/215 · 62/62 | 190/215 · 62/62 | 190/215 · 62/62 | 190/215 · 62/62 | 190/215 · 62/62 | 190/215 · 62/62 | 190/215 · 62/62 | 0/215 · 62/62 |
| Pic Rochenoire (`229`) | 308/362 · 217/217 | 362/362 · 209/217 | 308/362 · 147/217 | 308/362 · 147/217 | 308/362 · 147/217 | 308/362 · 147/217 | 308/362 · 147/217 | 308/362 · 147/217 | 0/362 · 147/217 |
| Profondeurs de Rochenoire (`230`) | 359/421 · 210/210 | 421/421 · 210/210 | 360/421 · 210/210 | 360/421 · 210/210 | 362/421 · 210/210 | 362/421 · 210/210 | 362/421 · 210/210 | 362/421 · 210/210 | 0/421 · 210/210 |
| Scholomance (`289`) | 164/199 · 95/95 | 199/199 · 95/95 | 164/199 · 95/95 | 164/199 · 95/95 | 164/199 · 95/95 | 164/199 · 95/95 | 164/199 · 95/95 | 164/199 · 95/95 | 0/199 · 95/95 |
| Stratholme (`329`) | 262/302 · 116/116 | 302/302 · 116/116 | 261/302 · 116/116 | 261/302 · 116/116 | 262/302 · 116/116 | 262/302 · 116/116 | 262/302 · 116/116 | 262/302 · 116/116 | 0/302 · 116/116 |
| Maraudon (`349`) | 78/99 · 62/62 | 99/99 · 62/62 | 78/99 · 62/62 | 78/99 · 62/62 | 78/99 · 62/62 | 78/99 · 62/62 | 78/99 · 62/62 | 78/99 · 62/62 | 0/99 · 62/62 |
| Gouffre de Ragefeu (`389`) | 57/64 · 37/37 | 64/64 · 37/37 | 57/64 · 37/37 | 57/64 · 37/37 | 57/64 · 37/37 | 57/64 · 37/37 | 57/64 · 37/37 | 57/64 · 37/37 | 0/64 · 37/37 |
| Hache-Tripes (`429`) | 251/291 · 162/162 | 291/291 · 162/162 | 251/291 · 162/162 | 251/291 · 162/162 | 251/291 · 162/162 | 251/291 · 162/162 | 251/291 · 162/162 | 251/291 · 162/162 | 0/291 · 162/162 |
| Zul’Gurub (`309`) | 322/372 · 182/182 | 372/372 · 182/182 | 322/372 · 182/182 | 322/372 · 182/182 | 322/372 · 182/182 | 322/372 · 182/182 | 322/372 · 182/182 | 322/372 · 182/182 | 0/372 · 182/182 |
| Cœur du Magma (`409`) | 275/310 · 79/79 | 310/310 · 79/79 | 275/310 · 79/79 | 275/310 · 79/79 | 276/310 · 79/79 | 276/310 · 79/79 | 276/310 · 79/79 | 276/310 · 79/79 | 0/310 · 79/79 |
| Repaire de l’Aile noire (`469`) | 244/270 · 57/57 | 270/270 · 57/57 | 244/270 · 57/57 | 244/270 · 57/57 | 245/270 · 57/57 | 245/270 · 57/57 | 245/270 · 57/57 | 245/270 · 57/57 | 0/270 · 57/57 |
| Ruines d’Ahn’Qiraj (`509`) | 212/233 · 91/91 | 233/233 · 91/91 | 212/233 · 91/91 | 212/233 · 91/91 | 212/233 · 91/91 | 212/233 · 91/91 | 212/233 · 91/91 | 212/233 · 91/91 | 0/233 · 91/91 |
| Temple d’Ahn’Qiraj (`531`) | 255/293 · 124/124 | 293/293 · 124/124 | 255/293 · 124/124 | 255/293 · 124/124 | 256/293 · 124/124 | 256/293 · 124/124 | 256/293 · 124/124 | 256/293 · 124/124 | 0/293 · 124/124 |

### The Burning Crusade

| Instance | Type | Modes | Rencontres | Compétences | Quêtes | Butin | Repères d’accès | Départs / remises | Sources | Limites visibles |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Le Noir Marécage (`269`) | Donjon | 2 | 3 (+0) | 13 (+2) | 8 (+0) | 53 (+0) | 1 | 8/5 | C, A/T | 3 remises sans repère |
| Les Salles brisées (`540`) | Donjon | 2 | 4 (+0) | 13 (+1) | 11 (+0) | 66 (+0) | 1 | 11/9 | C, A/T | 2 remises sans repère |
| La Fournaise du sang (`542`) | Donjon | 2 | 3 (+0) | 13 (+0) | 5 (+0) | 61 (+0) | 1 | 5/5 | C, A/T | Voir limites communes |
| Remparts des Flammes infernales (`543`) | Donjon | 2 | 3 (+0) | 13 (+0) | 5 (+0) | 69 (+0) | 1 | 5/5 | C, A/T | Voir limites communes |
| Le Caveau de la vapeur (`545`) | Donjon | 2 | 3 (+0) | 10 (+1) | 8 (+0) | 60 (+0) | 1 | 8/8 | C, A/T | Voir limites communes |
| La Basse-tourbière (`546`) | Donjon | 2 | 4 (+0) | 15 (+2) | 6 (+0) | 85 (+0) | 1 | 6/6 | C, A/T | Voir limites communes |
| Les Enclos aux esclaves (`547`) | Donjon | 2 | 4 (+0) | 15 (+1) | 8 (+4) | 76 (+0) | 1 | 4/2 | C, A/T | 6 remises sans repère |
| L’Arcatraz (`552`) | Donjon | 2 | 4 (+0) | 22 (+2) | 8 (+0) | 62 (+0) | 1 | 8/7 | C, A/T | 1 remises sans repère |
| La Botanica (`553`) | Donjon | 2 | 5 (+0) | 17 (+0) | 5 (+0) | 80 (+0) | 1 | 5/4 | C, A/T | 1 remises sans repère |
| Le Méchanar (`554`) | Donjon | 2 | 5 (+0) | 22 (+2) | 4 (+0) | 63 (+0) | 1 | 4/4 | C, A/T | Voir limites communes |
| Labyrinthe des ombres (`555`) | Donjon | 2 | 4 (+0) | 17 (+2) | 10 (+1) | 74 (+0) | 1 | 10/8 | C, A/T | 2 remises sans repère |
| Les salles des Sethekk (`556`) | Donjon | 2 | 3 (+0) | 16 (+2) | 5 (+0) | 59 (+0) | 1 | 5/5 | C, A/T | Voir limites communes |
| Tombes-mana (`557`) | Donjon | 2 | 4 (+0) | 14 (+1) | 6 (+0) | 90 (+0) | 1 | 6/5 | C, A/T | 1 remises sans repère |
| Cryptes Auchenaï (`558`) | Donjon | 2 | 2 (+0) | 7 (+0) | 4 (+0) | 46 (+0) | 1 | 4/3 | C, A/T | 1 remises sans repère |
| Contreforts de Hautebrande d’antan (`560`) | Donjon | 2 | 3 (+0) | 10 (+0) | 6 (+0) | 69 (+0) | 1 | 6/3 | C, A/T | 3 remises sans repère |
| Terrasse des Magistères (`585`) | Donjon | 2 | 4 (+0) | 20 (+0) | 5 (+0) | 86 (+0) | 1 | 5/3 | C, A/T | 2 remises sans repère |
| Karazhan (`532`) | Raid | 1 | 17 (+0) | 59 (+2) | 42 (+0) | 217 (+0) | 2 | 42/34 | C, A/T | 8 remises sans repère |
| Bataille du mont Hyjal (`534`) | Raid | 1 | 5 (+0) | 22 (+4) | 17 (+0) | 125 (+0) | 1 | 17/1 | C, A/T | 16 remises sans repère |
| Repaire de Magtheridon (`544`) | Raid | 1 | 1 (+0) | 6 (+2) | 3 (+0) | 22 (+0) | 1 | 3/3 | C, A/T | Voir limites communes |
| Caverne du sanctuaire du Serpent (`548`) | Raid | 1 | 6 (+0) | 26 (+6) | 3 (+0) | 189 (+0) | 1 | 3/1 | C, A/T | 2 remises sans repère |
| L’Œil (`550`) | Raid | 1 | 4 (+0) | 19 (+4) | 3 (+0) | 131 (+0) | 1 | 3/2 | C, A/T | 1 remises sans repère |
| Temple noir (`564`) | Raid | 1 | 9 (+0) | 37 (+7) | 5 (+0) | 259 (+0) | 1 | 5/2 | C, A/T | 3 remises sans repère |
| Repaire de Gruul (`565`) | Raid | 1 | 2 (+0) | 13 (+5) | 1 (+0) | 32 (+0) | 1 | 1/0 | C, A/T | 1 remises sans repère |
| Zul’Aman (`568`) | Raid | 1 | 6 (+0) | 30 (+3) | 9 (+0) | 86 (+0) | 1 | 9/1 | C, A/T | 8 remises sans repère |
| Plateau du Puits de soleil (`580`) | Raid | 1 | 6 (+0) | 23 (+1) | 8 (+0) | 154 (+0) | 1 | 8/2 | C, A/T | 6 remises sans repère |

#### Langues · The Burning Crusade

| Instance | frFR | enUS | esES | deDE | ruRU | zhCN | zhTW | koKR | ptBR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Le Noir Marécage (`269`) | 61/74 · 40/40 | 74/74 · 40/40 | 61/74 · 40/40 | 61/74 · 40/40 | 61/74 · 40/40 | 61/74 · 40/40 | 61/74 · 40/40 | 61/74 · 40/40 | 0/74 · 40/40 |
| Les Salles brisées (`540`) | 77/90 · 49/49 | 90/90 · 49/49 | 77/90 · 49/49 | 77/90 · 49/49 | 77/90 · 49/49 | 77/90 · 49/49 | 77/90 · 49/49 | 77/90 · 49/49 | 0/90 · 49/49 |
| La Fournaise du sang (`542`) | 70/83 · 26/26 | 83/83 · 26/26 | 70/83 · 26/26 | 70/83 · 26/26 | 70/83 · 26/26 | 70/83 · 26/26 | 70/83 · 26/26 | 70/83 · 26/26 | 0/83 · 26/26 |
| Remparts des Flammes infernales (`543`) | 78/91 · 31/31 | 91/91 · 31/31 | 78/91 · 31/31 | 78/91 · 31/31 | 78/91 · 31/31 | 78/91 · 31/31 | 78/91 · 31/31 | 78/91 · 31/31 | 0/91 · 31/31 |
| Le Caveau de la vapeur (`545`) | 66/76 · 39/39 | 76/76 · 39/39 | 66/76 · 39/39 | 66/76 · 39/39 | 66/76 · 39/39 | 66/76 · 39/39 | 66/76 · 39/39 | 66/76 · 39/39 | 0/76 · 39/39 |
| La Basse-tourbière (`546`) | 86/101 · 36/36 | 101/101 · 36/36 | 86/101 · 36/36 | 86/101 · 36/36 | 86/101 · 36/36 | 86/101 · 36/36 | 86/101 · 36/36 | 86/101 · 36/36 | 0/101 · 36/36 |
| Les Enclos aux esclaves (`547`) | 85/100 · 40/40 | 100/100 · 40/40 | 85/100 · 40/40 | 85/100 · 40/40 | 85/100 · 40/40 | 85/100 · 40/40 | 85/100 · 40/40 | 82/100 · 40/40 | 0/100 · 40/40 |
| L’Arcatraz (`552`) | 70/92 · 44/44 | 92/92 · 44/44 | 70/92 · 44/44 | 70/92 · 44/44 | 70/92 · 44/44 | 70/92 · 44/44 | 70/92 · 44/44 | 70/92 · 44/44 | 0/92 · 44/44 |
| La Botanica (`553`) | 77/94 · 44/44 | 94/94 · 44/44 | 77/94 · 44/44 | 77/94 · 44/44 | 77/94 · 44/44 | 77/94 · 44/44 | 77/94 · 44/44 | 77/94 · 44/44 | 0/94 · 44/44 |
| Le Méchanar (`554`) | 66/87 · 39/39 | 87/87 · 39/39 | 66/87 · 39/39 | 66/87 · 39/39 | 67/87 · 39/39 | 67/87 · 39/39 | 67/87 · 39/39 | 67/87 · 39/39 | 0/87 · 39/39 |
| Labyrinthe des ombres (`555`) | 78/96 · 50/50 | 96/96 · 49/50 | 79/96 · 49/50 | 79/96 · 49/50 | 79/96 · 49/50 | 79/96 · 49/50 | 79/96 · 49/50 | 79/96 · 49/50 | 0/96 · 49/50 |
| Les salles des Sethekk (`556`) | 66/82 · 41/41 | 82/82 · 41/41 | 66/82 · 41/41 | 66/82 · 41/41 | 66/82 · 41/41 | 66/82 · 41/41 | 66/82 · 41/41 | 66/82 · 41/41 | 0/82 · 41/41 |
| Tombes-mana (`557`) | 94/108 · 39/39 | 108/108 · 39/39 | 94/108 · 39/39 | 94/108 · 39/39 | 94/108 · 39/39 | 94/108 · 39/39 | 94/108 · 39/39 | 94/108 · 39/39 | 0/108 · 39/39 |
| Cryptes Auchenaï (`558`) | 53/60 · 24/24 | 60/60 · 24/24 | 53/60 · 24/24 | 53/60 · 24/24 | 53/60 · 24/24 | 53/60 · 24/24 | 53/60 · 24/24 | 53/60 · 24/24 | 0/60 · 24/24 |
| Contreforts de Hautebrande d’antan (`560`) | 74/84 · 30/30 | 84/84 · 30/30 | 74/84 · 30/30 | 74/84 · 30/30 | 74/84 · 30/30 | 74/84 · 30/30 | 74/84 · 30/30 | 74/84 · 30/30 | 0/84 · 30/30 |
| Terrasse des Magistères (`585`) | 90/110 · 43/43 | 110/110 · 43/43 | 90/110 · 43/43 | 90/110 · 43/43 | 90/110 · 43/43 | 90/110 · 43/43 | 90/110 · 43/43 | 90/110 · 43/43 | 0/110 · 43/43 |
| Karazhan (`532`) | 252/311 · 159/159 | 311/311 · 159/159 | 251/311 · 153/159 | 251/311 · 153/159 | 252/311 · 153/159 | 252/311 · 153/159 | 252/311 · 153/159 | 252/311 · 153/159 | 0/311 · 153/159 |
| Bataille du mont Hyjal (`534`) | 118/140 · 60/60 | 140/140 · 60/60 | 118/140 · 55/60 | 118/140 · 55/60 | 118/140 · 55/60 | 118/140 · 55/60 | 118/140 · 55/60 | 118/140 · 55/60 | 0/140 · 55/60 |
| Repaire de Magtheridon (`544`) | 34/40 · 17/17 | 40/40 · 17/17 | 34/40 · 15/17 | 34/40 · 15/17 | 34/40 · 15/17 | 34/40 · 15/17 | 34/40 · 15/17 | 34/40 · 15/17 | 0/40 · 15/17 |
| Caverne du sanctuaire du Serpent (`548`) | 107/133 · 58/58 | 133/133 · 58/58 | 107/133 · 50/58 | 107/133 · 50/58 | 107/133 · 50/58 | 107/133 · 50/58 | 107/133 · 50/58 | 107/133 · 50/58 | 0/133 · 50/58 |
| L’Œil (`550`) | 90/109 · 42/42 | 109/109 · 42/42 | 90/109 · 38/42 | 90/109 · 38/42 | 90/109 · 38/42 | 90/109 · 38/42 | 90/109 · 38/42 | 90/109 · 38/42 | 0/109 · 38/42 |
| Temple noir (`564`) | 158/195 · 75/75 | 195/195 · 75/75 | 158/195 · 66/75 | 158/195 · 66/75 | 158/195 · 66/75 | 158/195 · 66/75 | 158/195 · 66/75 | 158/195 · 66/75 | 0/195 · 66/75 |
| Repaire de Gruul (`565`) | 35/48 · 27/27 | 48/48 · 27/27 | 35/48 · 21/27 | 35/48 · 21/27 | 35/48 · 21/27 | 35/48 · 21/27 | 35/48 · 21/27 | 35/48 · 21/27 | 0/48 · 21/27 |
| Zul’Aman (`568`) | 95/126 · 73/73 | 126/126 · 73/73 | 96/126 · 70/73 | 96/126 · 70/73 | 96/126 · 70/73 | 96/126 · 70/73 | 96/126 · 70/73 | 96/126 · 70/73 | 0/126 · 70/73 |
| Plateau du Puits de soleil (`580`) | 145/169 · 53/53 | 169/169 · 53/53 | 145/169 · 49/53 | 145/169 · 49/53 | 146/169 · 49/53 | 146/169 · 49/53 | 146/169 · 49/53 | 146/169 · 49/53 | 0/169 · 49/53 |

### Wrath of the Lich King

| Instance | Type | Modes | Rencontres | Compétences | Quêtes | Butin | Repères d’accès | Départs / remises | Sources | Limites visibles |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Donjon d’Utgarde (`574`) | Donjon | 2 | 3 (+0) | 16 (+2) | 6 (+1) | 45 (-19) | 1 | 5/5 | C, A/T | 1 remises sans repère |
| Cime d’Utgarde (`575`) | Donjon | 2 | 4 (+0) | 18 (+0) | 3 (+1) | 65 (+0) | 1 | 2/2 | C, A/T | 1 remises sans repère |
| Le Nexus (`576`) | Donjon | 2 | 5 (+0) | 21 (+0) | 6 (+1) | 62 (+0) | 1 | 6/6 | C, A/T | Voir limites communes |
| L’Oculus (`578`) | Donjon | 2 | 4 (+0) | 17 (+0) | 4 (+0) | 60 (+0) | 1 | 4/1 | C, A/T | 3 remises sans repère |
| L’Épuration de Stratholme (`595`) | Donjon | 2 | 5 (+0) | 20 (+0) | 2 (+0) | 67 (+0) | 1 | 2/1 | C, A/T | 1 remises sans repère |
| Les salles de Pierre (`599`) | Donjon | 2 | 4 (+0) | 23 (+1) | 2 (+1) | 51 (+0) | 1 | 2/2 | C, A/T | Voir limites communes |
| Donjon de Drak’Tharon (`600`) | Donjon | 2 | 4 (+0) | 18 (+1) | 4 (+1) | 56 (+0) | 1 | 3/1 | C, A/T | 3 remises sans repère |
| Azjol-Nérub (`601`) | Donjon | 2 | 3 (+0) | 16 (+0) | 3 (+1) | 45 (+0) | 1 | 2/2 | C, A/T | 1 remises sans repère |
| Les salles de Foudre (`602`) | Donjon | 2 | 4 (+0) | 18 (+0) | 2 (+0) | 64 (+0) | 1 | 2/0 | C, A/T | 2 remises sans repère |
| Gundrak (`604`) | Donjon | 2 | 5 (+0) | 20 (+0) | 4 (+1) | 61 (+0) | 2 | 4/4 | C, A/T | Voir limites communes |
| Le fort Pourpre (`608`) | Donjon | 2 | 7 (+0) | 36 (+0) | 2 (+0) | 63 (+0) | 1 · Plan de Dalaran | 2/2 | C, A/T | Voir limites communes |
| Ahn’kahet : l’Ancien royaume (`619`) | Donjon | 2 | 5 (+0) | 21 (+0) | 3 (+0) | 63 (+0) | 1 | 3/3 | C, A/T | Voir limites communes |
| La Forge des âmes (`632`) | Donjon | 2 | 2 (+0) | 8 (+0) | 8 (+0) | 54 (+0) | 1 | 8/1 | C, A/T | 7 remises sans repère |
| Épreuve du champion (`650`) | Donjon | 2 | 4 (+0) | 15 (+0) | 0 (+0) | 97 (+31) | 1 | 0/0 | C, A/T | quêtes non renseignées |
| Fosse de Saron (`658`) | Donjon | 2 | 3 (+0) | 9 (+0) | 10 (+0) | 67 (+0) | 1 | 10/1 | C, A/T | 9 remises sans repère |
| Salles des Reflets (`668`) | Donjon | 2 | 3 (+0) | 10 (+2) | 8 (+0) | 64 (+0) | 1 | 8/2 | C, A/T | 6 remises sans repère |
| Repaire d’Onyxia (`249`) | Raid | 2 | 1 (+0) | 3 (+0) | 2 (+0) | 75 (+0) | 1 | 2/2 | C, A/T | Voir limites communes |
| Naxxramas (`533`) | Raid | 2 | 15 (+0) | 41 (+0) | 6 (+0) | 735 (+0) | 4 | 6/6 | C, A/T | Voir limites communes |
| Ulduar (`603`) | Raid | 2 | 14 (+0) | 44 (+0) | 22 (+0) | 716 (+16) | 1 | 22/12 | C, A/T | 10 remises sans repère |
| Le sanctum Obsidien (`615`) | Raid | 2 | 4 (+0) | 12 (+0) | 1 (+0) | 49 (+0) | 1 | 1/1 | C, A/T | Voir limites communes |
| L’Œil de l’éternité (`616`) | Raid | 2 | 1 (+0) | 4 (+0) | 5 (+0) | 32 (+0) | 1 | 5/5 | C, A/T | Voir limites communes |
| Caveau d’Archavon (`624`) | Raid | 2 | 4 (+0) | 10 (+0) | 0 (+0) | 1003 (+0) | 1 | 0/0 | C, A/T | quêtes non renseignées |
| Citadelle de la Couronne de glace (`631`) | Raid | 4 | 12 (+0) | 49 (+6) | 65 (+0) | 641 (+12) | 1 | 65/3 | C, A/T | 62 remises sans repère |
| Épreuve du croisé (`649`) | Raid | 4 | 5 (+0) | 18 (+0) | 1 (+0) | 827 (+0) | 1 | 1/1 | C, A/T | Voir limites communes |
| Le sanctum Rubis (`724`) | Raid | 4 | 4 (+0) | 12 (+0) | 3 (+0) | 71 (+0) | 1 | 3/3 | C, A/T | Voir limites communes |

#### Langues · Wrath of the Lich King

| Instance | frFR | enUS | esES | deDE | ruRU | zhCN | zhTW | koKR | ptBR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Donjon d’Utgarde (`574`) | 67/83 · 28/28 | 83/83 · 28/28 | 67/83 · 26/28 | 67/83 · 26/28 | 67/83 · 26/28 | 67/83 · 26/28 | 67/83 · 26/28 | 67/83 · 26/28 | 0/83 · 26/28 |
| Cime d’Utgarde (`575`) | 76/94 · 32/32 | 94/94 · 31/32 | 76/94 · 31/32 | 76/94 · 31/32 | 76/94 · 31/32 | 76/94 · 31/32 | 76/94 · 31/32 | 76/94 · 31/32 | 0/94 · 31/32 |
| Le Nexus (`576`) | 82/103 · 40/40 | 103/103 · 39/40 | 82/103 · 39/40 | 82/103 · 39/40 | 82/103 · 39/40 | 82/103 · 39/40 | 82/103 · 39/40 | 82/103 · 39/40 | 0/103 · 39/40 |
| L’Oculus (`578`) | 72/89 · 31/31 | 89/89 · 31/31 | 72/89 · 31/31 | 72/89 · 31/31 | 72/89 · 31/31 | 72/89 · 31/31 | 72/89 · 31/31 | 72/89 · 31/31 | 0/89 · 31/31 |
| L’Épuration de Stratholme (`595`) | 69/89 · 28/28 | 89/89 · 28/28 | 69/89 · 28/28 | 69/89 · 28/28 | 69/89 · 28/28 | 69/89 · 28/28 | 69/89 · 28/28 | 69/89 · 28/28 | 0/89 · 28/28 |
| Les salles de Pierre (`599`) | 59/82 · 29/29 | 82/82 · 27/29 | 59/82 · 26/29 | 59/82 · 26/29 | 59/82 · 26/29 | 59/82 · 26/29 | 59/82 · 26/29 | 59/82 · 26/29 | 0/82 · 26/29 |
| Donjon de Drak’Tharon (`600`) | 70/88 · 32/32 | 88/88 · 32/32 | 70/88 · 31/32 | 70/88 · 31/32 | 70/88 · 31/32 | 70/88 · 31/32 | 70/88 · 31/32 | 70/88 · 31/32 | 0/88 · 31/32 |
| Azjol-Nérub (`601`) | 56/72 · 22/22 | 72/72 · 22/22 | 56/72 · 22/22 | 56/72 · 22/22 | 56/72 · 22/22 | 56/72 · 22/22 | 56/72 · 22/22 | 56/72 · 22/22 | 0/72 · 22/22 |
| Les salles de Foudre (`602`) | 72/90 · 26/26 | 90/90 · 26/26 | 72/90 · 26/26 | 72/90 · 26/26 | 72/90 · 26/26 | 72/90 · 26/26 | 72/90 · 26/26 | 72/90 · 26/26 | 0/90 · 26/26 |
| Gundrak (`604`) | 76/96 · 34/34 | 96/96 · 33/34 | 76/96 · 33/34 | 76/96 · 33/34 | 76/96 · 33/34 | 76/96 · 33/34 | 76/96 · 33/34 | 76/96 · 33/34 | 0/96 · 33/34 |
| Le fort Pourpre (`608`) | 61/97 · 44/44 | 97/97 · 44/44 | 61/97 · 44/44 | 61/97 · 44/44 | 61/97 · 44/44 | 61/97 · 44/44 | 61/97 · 44/44 | 61/97 · 44/44 | 0/97 · 44/44 |
| Ahn’kahet : l’Ancien royaume (`619`) | 65/86 · 35/35 | 86/86 · 35/35 | 65/86 · 35/35 | 65/86 · 35/35 | 65/86 · 35/35 | 65/86 · 35/35 | 65/86 · 35/35 | 65/86 · 35/35 | 0/86 · 35/35 |
| La Forge des âmes (`632`) | 67/75 · 34/34 | 75/75 · 34/34 | 67/75 · 34/34 | 67/75 · 34/34 | 67/75 · 34/34 | 67/75 · 34/34 | 67/75 · 34/34 | 67/75 · 34/34 | 0/75 · 34/34 |
| Épreuve du champion (`650`) | 82/97 · 27/27 | 97/97 · 27/27 | 82/97 · 27/27 | 82/97 · 27/27 | 82/97 · 27/27 | 82/97 · 27/27 | 82/97 · 27/27 | 82/97 · 27/27 | 0/97 · 27/27 |
| Fosse de Saron (`658`) | 80/89 · 37/37 | 89/89 · 37/37 | 80/89 · 37/37 | 80/89 · 37/37 | 80/89 · 37/37 | 80/89 · 37/37 | 80/89 · 37/37 | 80/89 · 37/37 | 0/89 · 37/37 |
| Salles des Reflets (`668`) | 77/87 · 36/36 | 87/87 · 35/36 | 77/87 · 33/36 | 77/87 · 33/36 | 77/87 · 33/36 | 77/87 · 33/36 | 77/87 · 33/36 | 77/87 · 33/36 | 0/87 · 33/36 |
| Repaire d’Onyxia (`249`) | 85/88 · 13/13 | 88/88 · 13/13 | 85/88 · 13/13 | 85/88 · 13/13 | 85/88 · 13/13 | 85/88 · 13/13 | 85/88 · 13/13 | 85/88 · 13/13 | 0/88 · 13/13 |
| Naxxramas (`533`) | 398/441 · 96/96 | 441/441 · 96/96 | 400/441 · 96/96 | 399/441 · 96/96 | 400/441 · 96/96 | 400/441 · 96/96 | 400/441 · 96/96 | 400/441 · 96/96 | 0/441 · 96/96 |
| Ulduar (`603`) | 464/512 · 129/129 | 512/512 · 126/129 | 466/512 · 126/129 | 467/512 · 126/129 | 468/512 · 126/129 | 468/512 · 126/129 | 468/512 · 126/129 | 468/512 · 126/129 | 0/512 · 126/129 |
| Le sanctum Obsidien (`615`) | 56/64 · 27/27 | 64/64 · 27/27 | 56/64 · 27/27 | 56/64 · 27/27 | 56/64 · 27/27 | 56/64 · 27/27 | 56/64 · 27/27 | 56/64 · 27/27 | 0/64 · 27/27 |
| L’Œil de l’éternité (`616`) | 54/58 · 18/18 | 58/58 · 18/18 | 54/58 · 18/18 | 54/58 · 18/18 | 54/58 · 18/18 | 54/58 · 18/18 | 54/58 · 18/18 | 54/58 · 18/18 | 0/58 · 18/18 |
| Caveau d’Archavon (`624`) | 813/823 · 20/20 | 823/823 · 20/20 | 813/823 · 20/20 | 813/823 · 20/20 | 813/823 · 20/20 | 813/823 · 20/20 | 813/823 · 20/20 | 813/823 · 20/20 | 0/823 · 20/20 |
| Citadelle de la Couronne de glace (`631`) | 691/746 · 167/167 | 746/746 · 162/167 | 695/746 · 156/167 | 691/746 · 156/167 | 697/746 · 156/167 | 697/746 · 156/167 | 697/746 · 156/167 | 697/746 · 156/167 | 0/746 · 156/167 |
| Épreuve du croisé (`649`) | 682/704 · 42/42 | 704/704 · 42/42 | 685/704 · 42/42 | 683/704 · 42/42 | 686/704 · 42/42 | 686/704 · 42/42 | 686/704 · 42/42 | 686/704 · 42/42 | 0/704 · 42/42 |
| Le sanctum Rubis (`724`) | 80/92 · 33/33 | 92/92 · 32/33 | 80/92 · 32/33 | 80/92 · 32/33 | 80/92 · 32/33 | 80/92 · 32/33 | 80/92 · 32/33 | 80/92 · 32/33 | 0/92 · 32/33 |

<!-- END CATALOGUE COUNTS -->

## Limites communes et vérifications à reprendre

- **Rencontres et stratégies.** Les identifiants de crédit rapprochés avec le registre du client ne couvrent pas tous les événements, les rares, les invocations ou les combats sans entrée au registre. Les variantes de compétences qui divergent entre sources restent en attente. Tester les déclenchements, les conseils par rôle et le scénario de victoire dans le client.
- **Butin.** Les relations directes, les groupes de références et des coffres ont été comparés. La liste des objets de monstres ordinaires et les conditions propres à certains scripts restent partielles. Les probabilités des émulateurs et celles observées sur un serveur ne sont pas publiées comme taux universels.
- **Quêtes.** Les chaînes numériques et les relations aux acteurs ne suffisent pas à confirmer l’apparition d’un PNJ, les quêtes à embranchements, les étapes de groupe, les conditions événementielles ou la répétabilité sur un serveur. Certaines fiches n’ont pas de repère de remise. Les valeurs d’expérience, d’argent et de réputation sont des valeurs de référence avant les modificateurs du personnage et du serveur.
- **Accès.** Un seul repère est conservé pour les deux déclencheurs proches de la porte principale de Stratholme (`2216` et `2217`), qui partagent la destination. Le repère des Ruines d’Ahn’Qiraj utilise la carte continentale, le point dépassant le rectangle de Silithus. Le Fort Pourpre utilise le premier étage du plan de Dalaran. Les voies via BRD et UBRS renvoient à leur portail d’approche extérieur. Observer en jeu le choix de zone, les étages, les portes, les clés et les déverrouillages.
- **Localisation.** Les libellés de jeu absents se replient vers l’anglais ou le client natif. Le portugais brésilien garde une couverture faible pour les noms des données de jeu. Les nouvelles descriptions sans relecture dans une langue suivent le repli anglais. Vérifier la lisibilité et la terminologie sur les neuf langues. [Rapport linguistique](Locales/COVERAGE.md)

## Régénération des compteurs

Depuis la racine du dépôt, fournir un dossier extrait du tag de référence à `python3 tools/catalogue_coverage.py --baseline /chemin/vers/1.2.1-rc.2`. Le script utilise Lua 5.1 et recalcule les tableaux à partir des deux TOC. Les entrées DBC et SQL ne sont pas nécessaires pour reproduire les compteurs. Les contrôles automatisés vérifient les relations et les cas corrigés. [Tests du catalogue](tools/tests/catalogue_data.lua)

## Coût du chargement

Sur cinq processus Lua 5.1 par version, le chargement des tables déclarées au TOC suivi d’une collecte complète retient 20 340 Kio en 1.2.1-rc.2 et 23 550 Kio avec la bêta. Le temps CPU médian passe de 92,6 à 102,8 ms sur cette machine. Cette mesure couvre le chargement du catalogue et des tables de localisation. Le rendu, les caches du client et le comportement pendant une session de jeu restent à mesurer. [Qualification en jeu](TESTING.md#données-de-la-bêta)
