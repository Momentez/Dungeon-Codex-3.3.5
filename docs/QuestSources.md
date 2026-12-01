# Références de quête de Dungeon Codex

Les fiches distinguent l’instance associée à une quête, son lieu de départ et son lieu de remise. Les deux derniers peuvent se situer dans des zones différentes. Les étapes extérieures des chaînes gardent leur rôle de prérequis. Une relation en base constitue une référence vérifiable pour le serveur source. La disponibilité en jeu dépend aussi de la phase, de l’événement et de l’implémentation du serveur.

## Sources et rapprochements

- Les identifiants, les relations d’offre et de remise, les déclencheurs par objet et les valeurs de base viennent des exports AzerothCore épinglés à `0cb60ead1d8458f9f00df67d9444e71f29038894`. Ce lot reprend des faits et des libellés courts. Les résumés d’objectifs sont rédigés pour Dungeon Codex. [Tables SQL](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world) · [Licence GPL-2.0](../Locales/Data/Licenses/GPL-2.0.txt)
- Les tables DBC `Map`, `WorldMapArea` et `DungeonMap` du client build 12340 servent à projeter les positions. `QuestXP`, `QuestFactionReward`, `Faction` et `Spell` fournissent les valeurs de référence, noms et identifiants. Le générateur vérifie chaque fichier par SHA-256. Les fichiers DBC eux-mêmes sont absents de l’archive de l’addon. [Jeu de données du client](https://github.com/wowgaming/client-data/releases/tag/v20.0) · [Générateur des références](../tools/generate_quest_reference.py)
- La comparaison avec TrinityCore `TDB335.26091` retrouve les 1 365 identifiants. Elle confirme 1 354 des 1 358 liens de départ de créatures et 1 325 des 1 329 liens de remise de créatures de la référence AzerothCore. Les 36 départs et 40 remises liés à des objets du monde concordent. Les liens événementiels proviennent de tables séparées. Sur 63 colonnes comparables d’objectifs, d’éligibilité et de récompenses de `quest_template`, 1 330 des 1 365 lignes sont identiques. [Version TrinityCore](https://github.com/TrinityCore/TrinityCore/releases/tag/TDB335.26091)

### Divergences conservées dans le suivi

| Quêtes | Écart entre sources |
| --- | --- |
| `9524`, `9525` | TrinityCore prévoit deux insignes de justice. La référence AzerothCore n’en prévoit aucun. |
| `10976`, `10977`, `10981` | TrinityCore ajoute des liens de départ et de remise vers le PNJ `20482`, absents d’AzerothCore. |
| `11691` | Les deux références associent l’étape à la Pierre de glace et au festival. TrinityCore exige le totem `34953`. La référence AzerothCore décrit le totem dans le texte sans l’exiger comme objet dans la table. Le résumé du journal indique la destination du totem. |
| `24594`, `24596` | Les masques de classe des variantes de Quel’Delar diffèrent dans `quest_template_addon`. |
| `24819` à `24822`, `25247` | Le seuil de réputation configuré est de 6 000 dans AzerothCore et de 3 000 dans TrinityCore. |

Le journal reprend les relations et les seuils attribués à sa référence. Un serveur peut proposer un autre PNJ, une autre condition ou un autre montant. Les entrées `unverified` maintiennent une indication d’incertitude quand l’historique disponible côté client ne permet pas de confirmer l’offre.

## Bilan chiffré

| Champ | Version précédente | Ce lot |
| --- | ---: | ---: |
| Associations quête–instance | 837 | 887 |
| Fiches de quête, étapes de chaîne comprises | 1 136 | 1 365 |
| Fiches dont l’éligibilité est structurée | 1 136 | 1 365 |
| Fiches avec départ structuré | — | 1 363 |
| Fiches avec remise structurée | — | 1 364 |
| Au moins un repère de départ issu d’une apparition de référence | — | 939 |
| Au moins un repère de remise issu d’une apparition de référence | — | 990 |
| Fiches avec récompenses en objets structurées | — | 679 |
| Fiches avec expérience de base renseignée | — | 1 144 |
| Fiches avec argent de base renseigné | — | 426 |
| Fiches avec coût en argent renseigné | — | 61 |
| Fiches avec gain ou perte de réputation de base renseigné | — | 759 |

Le parcours récursif des prérequis obligatoires et des groupes alternatifs couvre les 1 365 fiches et ne contient aucun cycle. La mise à jour apporte 229 fiches, dont des maillons situés hors instance. Des 229 nouvelles fiches, 168 ont au moins un objectif qui a pu être résumé. Les autres conservent leurs liens de chaîne et leurs relations disponibles. Les notes comprennent 186 nouvelles chaînes traduites, dont 167 par gabarits contrôlés et 19 résumés rédigés et traduits. Les noms vérifiés sont repris selon leur identifiant. En l’absence d’un nom localisé, le libellé de la référence anglaise sert de repli. [Détails](../Database/QuestDetails.lua) · [Éligibilité](../Database/QuestEligibility.lua) · [Couverture linguistique](../Locales/Data/NarrativeCoverage.json)

Le balayage d’associations a recherché les donneurs, remises et cibles situés exclusivement dans une instance. Outre le Pic Rochenoire supérieur, le lot ajoute vingt liens, dont le contrat de Lokhtos aux Profondeurs de Rochenoire, les trois volumes de thorium à Hache-Tripes, le Codex de sang au Labyrinthe des ombres et sept anciens de la Fête lunaire. La quête `1048` reproduit les quatre cibles et les trois récompenses à choisir de la fiche `14355` déjà disponible au Monastère écarlate. Les variantes d’anciens quotidiens de Timear dépourvues de donneur dans la référence et l’étape technique `11116` restent hors catalogue. La disponibilité de l’ancienne quête de Naxxramas `9033`, des quêtes de la Foire de Sombrelune et des chaînes saisonnières liées à l’outil Donjons demande un contrôle supplémentaire.

## Repères, récompenses et validation

Un repère de référence représente une apparition unique et fixe dans les données épinglées, puis une projection dans le plan du client. L’addon laisse les coordonnées vides pour les points fixes non établis, dont certaines créatures invoquées, les points multiples et les étages de Dalaran qui se chevauchent sur la carte. Les anciens repères d’entrée sont conservés comme approximations lorsqu’ils peuvent aider à trouver une source intérieure. L’étape `10737` n’a ni donneur ni remise structurée dans ces tables. `6804` a une remise sans donneur établi.

L’expérience est calculée au niveau nominal de la quête d’après `QuestXP` et l’arrondi de `Quest::XPValue`, hors multiplicateurs. Les fiches à niveau variable restent sans montant d’expérience. L’argent exclut les montants progressifs dont la valeur finale dépend du niveau et le bonus de conversion à niveau maximal. La réputation reprend la valeur de base avant modification par le personnage, les scripts ou le serveur. Un sort d’affichage de récompense est distingué d’un sort lancé à la remise. [Calcul de l’expérience et de l’argent](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/src/server/game/Quests/QuestDef.cpp) · [Calcul de la réputation](https://github.com/azerothcore/azerothcore-wotlk/blob/0cb60ead1d8458f9f00df67d9444e71f29038894/src/server/game/Entities/Player/Player.cpp)

Le test structurel utilise Lua 5.1 et le manifeste réel. Il valide les niveaux, les références, les bornes, les doublons, les groupes alternatifs et des cas de chaque extension. Le chargement isolé de `QuestReference.lua` retient environ 2,2 Mio dans le tas Lua 5.1 après collecte. Les mesures de rendu, l’apparition des donneurs saisonniers et les conditions propres aux royaumes restent à vérifier dans WoW. [Tests des données de quête](../tools/tests/quest_reference.lua)
