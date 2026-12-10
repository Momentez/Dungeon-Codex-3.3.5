# Qualification de Dungeon Codex 1.3.0-beta.2 dans WoW

Cette checklist vise le client **WoW 3.3.5a, build 12340**. Les tests Lua 5.1 de la préversion s’exécutent avec des API simulées. Les cases ci-dessous correspondent aux essais à réaliser dans le client et restent ouvertes. [Suivi de l’audit](AUDIT.md)

## Préparation

- [ ] Télécharger `DungeonCodex.zip` depuis la préversion à qualifier et noter son tag. Extraire l’archive dans `Interface/AddOns/`. Vérifier `Interface/AddOns/DungeonCodex/DungeonCodex.toc` et l’entrée **Dungeon Codex** à la sélection du personnage. [Préversion](https://github.com/Momentez/Dungeon-Codex-3.3.5/releases/tag/v1.3.0-beta.2)
- [ ] Noter le build du client, le serveur, la langue du client, la langue de l’addon, la résolution et l’échelle UI. Activer les erreurs Lua avec `/console scriptErrors 1`, puis faire `/reload`.
- [ ] Tester sur une installation vierge et sur une copie de sauvegardes. Client fermé, conserver une copie des fichiers du compte et du personnage avant migration. [Instructions de migration](README.fr.md#mises-à-jour-et-migration)

## Suivi et réinitialisation des instances

| À faire | Résultat attendu |
| --- | --- |
| [ ] En donjon, vaincre un boss, sortir puis rentrer avec le même groupe dans la même sauvegarde. Répéter après un décès. | Le boss demeure vaincu. La minicarte, les découvertes et les quêtes sont cohérentes. |
| [ ] Après un donjon normal, faire réinitialiser l’instance via le menu du chef de groupe. Revenir avec le même groupe. | La progression du suivi repart pour cette nouvelle instance après la confirmation du serveur. |
| [ ] Tenter une réinitialisation que le serveur refuse. Tester aussi le message de réinitialisation d’une autre instance. | Le suivi de la sauvegarde en cours conserve ses victoires. |
| [ ] Passer d’un groupe à un autre puis entrer dans un nouveau donjon du même nom et de même difficulté. | Les victoires de l’ancien groupe sont absentes du nouveau suivi. |
| [ ] Vaincre un boss à Naxxramas à 10, entrer dans une sauvegarde à 25, puis revenir à la première. | La sauvegarde à 25 n’hérite pas de la victoire. La sauvegarde déjà suivie à 10 retrouve son état lorsque son identité est confirmée. |
| [ ] Sur une instance aux modes normal et héroïque séparés, comme l’Épreuve du croisé, vérifier les modes de même taille. | Les victoires restent propres à la sauvegarde de chaque mode. |
| [ ] Dans la Citadelle de la Couronne de glace, passer entre normal et héroïque à taille constante au sein de la même sauvegarde dynamique, puis comparer avec l’autre taille. | La progression de la sauvegarde dynamique est partagée entre modes et reste propre à la taille. |
| [ ] Refaire les transitions lorsqu’aucune identité native n’est encore fournie, puis attendre l’actualisation des sauvegardes. | Aucun transfert à une sauvegarde distincte. Noter les cas où le serveur ne permet pas de retrouver une progression. |
| [ ] Vérifier les combats à plusieurs cibles et un événement à victoire scriptée. | Le traqueur retire la bonne rencontre après le crédit attendu. Les découvertes déjà sauvegardées sont toujours visibles. |

## Quêtes et prérequis

- [ ] Suivre une quête quotidienne, par exemple `13190` quand le serveur la propose. Tester les statuts à l’acceptation, à la validation, à la remise confirmée et après la réinitialisation du serveur. Tester `/reload` après la remise et noter les cas où le client fournit uniquement un historique ancien. Une remise ancienne ne suffit pas à afficher « Terminée » pour un nouveau cycle.
- [ ] Tester une quête hebdomadaire et une quête répétable hors quotidien. Vérifier les cas d’historique sans preuve du cycle et les transitions dès qu’une quête est visible dans le journal natif.
- [ ] Pour la quête `1740`, comparer un mage et un démoniste qui ont rempli les autres conditions. Ajouter un cas de race autorisée et refusée, et un cas de faction opposée. Une restriction certaine apparaît comme « Bloquée » si la quête est affichée. Les filtres de faction de la liste continuent de s’appliquer.
- [ ] Tester un niveau inférieur au minimum, le seuil exact et, si la référence en définit un, un niveau supérieur au maximum. Pour une quête qui exige un métier, comparer l’absence certaine du métier, un rang inférieur, le rang requis et des informations de compétence momentanément inaccessibles. Le statut reflète les informations effectivement disponibles.
- [ ] Vérifier les seuils de réputation de `9637` et `6642` sous le minimum et au seuil requis. Vérifier une quête avec chaîne obligatoire, puis une chaîne à branches alternatives. Ouvrir les détails d’un prérequis et vérifier le donneur, les objectifs, le repère et les récompenses déjà décrits.
- [ ] Accepter une quête, replier sa catégorie et accepter une autre quête visible. La quête repliée reste en cours tant que le journal permet de conserver cette observation. Tester ensuite l’abandon et la remise avec la catégorie ouverte et repliée.
- [ ] Comparer les statuts sans réponse du serveur, après actualisation et avec un journal replié. « Inconnu », « À prendre », « Bloquée », « En cours », « À rendre » et « Terminée » correspondent aux signaux observés. Tester une correction manuelle, son retrait et `/reload` avec la même sauvegarde.

## Données de la bêta

- [ ] Ouvrir le Pic Rochenoire. Retrouver les deux ailes dans la même fiche et les découvertes de l’aile basse sauvées avant la mise à jour. Vaincre Rend et Gyth dans le scénario prévu. Relever lequel des acteurs produit le crédit de suivi. Tester une invocation de Valthalak et la présence des rares sur le serveur.
- [ ] Vérifier les stratégies nouvellement renseignées et lire les infobulles pour Empaler (`28783` à 10, `56090` à 25), Infester (`70541` en 10 normal, `73781` en 25 héroïque), et les sorts des boss de l’Épreuve du champion en normal puis en héroïque. Comparer les liens copiés dans le chat. Consigner les variantes propres au serveur.
- [ ] Comparer les sources de départ et de remise pour une quête PNJ, une quête lancée par un objet et une quête enchaînée. Ouvrir les prérequis jusqu’aux nouvelles fiches. Pour un point d’apparition de référence ou un repère approximatif, vérifier le libellé dans la fiche et dans l’infobulle sur la carte. Comparer argent, expérience, gains de réputation et récompenses à ceux du client en notant niveau, taux et bonus.
- [ ] Vérifier le butin selon la faction dans les Salles Gelées, le Caveau d’Archavon et l’Épreuve du croisé. Tester le coffre final de l’Épreuve du champion, le coffre d’Algalon à 25 et les deux factions pour la bataille des canonnières à 10. Chercher le Sang des innocents sur les trois sources indiquées à Scholomance après la remise de `5384`. Observer aussi un personnage qui n’a pas rendu cette quête.
- [ ] Ouvrir les deux repères de Gundrak et les quatre de Naxxramas. Vérifier les points d’approche pour le Cœur du Magma et le Repaire de l’Aile noire, et le comportement de la quête d’accès pour chaque raccourci. Contrôler le continent aux Ruines d’Ahn’Qiraj et l’étage du Fort Pourpre.
- [ ] Relever le temps de chargement, la consommation mémoire à froid, puis l’évolution après les premières ouvertures d’Ulduar, des quêtes du Pic Rochenoire et de nombreuses fiches de quêtes. Répéter après un changement de langue et sur une session longue.

## Traductions, interface et commandes

- [ ] Vérifier l’icône givrée dans l’en-tête, sur les boutons de consultation, sur la minicarte et dans son infobulle. Contrôler son cadrage dans l’anneau à plusieurs échelles UI. Déplacer le bouton, ouvrir et fermer le journal par clic gauche, masquer le bouton par clic droit et le réafficher avec `/dc minimap`.
- [ ] Dans **Options → À propos**, vérifier les proportions carrées du logo, la version, le nom de Momentez et le lien GitHub. Sélectionner et copier le lien, puis vérifier sa destination.
- [ ] Ouvrir Ahn’kahet, sélectionner **Ancien Nadox** et lire sa description dans les neuf langues. La description évoque un nérubien et les créatures de sa couvée. Confirmer le nom natif du boss sur les clients correspondants.
- [ ] Ouvrir l’Épreuve du croisé et contrôler **Incinérer la chair** de Jaraxxus. La description doit expliquer l’absorption des soins et le danger pour le raid en cas de non-dissipation de l’effet à la fin de sa durée. Comparer à l’infobulle native.
- [ ] Vérifier que la fiche de Mar’li indique d’interrompre la canalisation, puis lire les autres passages retouchés indiqués dans le suivi d’audit. Passer par les langues manuelles puis revenir au réglage automatique. Vérifier le rechargement et la conservation des filtres, raccourcis et corrections de quête.
- [ ] Faire un parcours des quatre onglets dans les neuf langues, à plusieurs échelles UI. Vérifier les titres longs, les listes, le défilement, la sélection d’un boss et l’ouverture d’une quête. Essayer `/dc`, `/dungeoncodex`, `/jd`, `/dc options`, le bouton de la minicarte et le raccourci existant.
- [ ] Vérifier sur une installation à cache froid puis chaud l’affichage du butin, les filtres, les liens d’objet et de sort, la cabine, les modèles et les textures. Tester le repère et l’aperçu agrandi des entrées, ainsi que la carte mondiale en mode fenêtre et plein écran. Les défauts de l’audit encore ouverts se consignent séparément. [Constats de l’audit](AUDIT.md)

## Butin de la bêta 2

- [ ] Dans chaque mode du Méchanar, vérifier le coffre de la Cache de la Légion et le butin propre au gardien de porte Capacitus. Confirmer les objets accessibles par la cache, la combinaison des fragments de clé et le badge de justice en héroïque.
- [ ] Vérifier les jetons d’Ulduar à 10 et 25, les conditions des sceaux et les objets des coffres de mode difficile. Relever le coffre, le nombre de gardiens ou de tours et l’objet reçu. Tester aussi la voie normale au même effectif.
- [ ] Contrôler les créatures ordinaires, le dépeçage et les coffres de zone dans les cas indiqués par l’audit. Comparer les tables originales et les personnalisations de votre serveur. Tester en saison les récompenses de recherche de groupe et celles du combat.
- [ ] À cache froid, ouvrir le butin d’un boss, appliquer les filtres d’emplacement, de classe et de rôle et chercher un objet. Survoler cet objet et vérifier le lien natif à cache chaud. Passer par « Toute l’instance », changer de boss, de difficulté et de carte pendant le chargement. Chaque ligne doit rester associée à la sélection active. [Audit du butin](LOOT_AUDIT.md)

## Relevé de test

Pour chaque écart, noter le tag, le serveur, le build, le type et la taille d’instance ou l’ID de quête, le statut avant et après, les étapes de reproduction et le texte de toute erreur Lua. Joindre une capture si le problème dépend du rendu. Conserver les cases non exécutées pour la prochaine session. Les vérifications locales et les résultats GitHub Actions sont consignés dans le suivi de la préversion. [Suivi de l’audit](AUDIT.md)
