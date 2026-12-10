# Dungeon Codex

<img src="docs/DungeonCodex_Logo.png" alt="Logo officiel de Dungeon Codex" width="240" height="240">

[English documentation](README.md)

Dungeon Codex **1.2.0** est un guide en jeu multilingue pour les donjons et raids de **Classic**, **Burning Crusade** et **Wrath of the Lich King** présents dans le client **3.3.5a**. Cette version cible l’interface **30300** et fonctionne sans bibliothèque d’addon externe.

La préversion **1.3.0-beta.2** est disponible pour qualification dans WoW. [Préversion](https://github.com/Momentez/Dungeon-Codex-3.3.5/releases/tag/v1.3.0-beta.2) · [Audit du butin](LOOT_AUDIT.md) · [Couverture du catalogue](DATA_COVERAGE.md) · [Checklist de test](TESTING.md)

## Installation

1. Quittez complètement WoW et ouvrez le dossier du client 3.3.5a que vous lancez.
2. Téléchargez l’archive de la version publiée et décompressez-la dans `Interface/AddOns/`. Vérifiez que le manifeste se trouve à l’emplacement `Interface/AddOns/DungeonCodex/DungeonCodex.toc`. [Télécharger DungeonCodex.zip](https://github.com/Momentez/Journal-de-donjon-3.3.5/releases/latest/download/DungeonCodex.zip)
3. Relancez WoW. À la sélection du personnage, ouvrez **Add-ons** et cochez **Dungeon Codex**.
4. En jeu, saisissez `/dc` ou cliquez sur l’icône de la minicarte.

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

Si Dungeon Codex est absent de la liste, vérifiez ce chemin depuis le dossier qui contient l’exécutable de WoW. Sous Windows, affichez les extensions de fichiers pour vérifier que le manifeste se termine bien par `.toc`. Si l’addon est activé et que `/dc` reste sans effet, saisissez `/console scriptErrors 1` puis `/reload` pour afficher une éventuelle erreur Lua au chargement.

## Mises à jour et migration

Pour mettre à jour Dungeon Codex, quittez WoW, sauvegardez votre dossier `WTF/` et remplacez `Interface/AddOns/DungeonCodex/` par le dossier de la dernière archive publiée. Conservez votre dossier `WTF/` pour retrouver vos réglages et votre progression. [Télécharger DungeonCodex.zip](https://github.com/Momentez/Journal-de-donjon-3.3.5/releases/latest/download/DungeonCodex.zip)

Si vous utilisiez **Journal de Donjon**, son dossier d’installation était `Interface/AddOns/Journal-de-donjon-3.3.5/`. WoW charge `DungeonCodex.lua` pour le nouvel addon. Copiez vos anciens fichiers sous ce nom pour retrouver vos réglages et votre progression.

1. Quittez complètement WoW et sauvegardez votre dossier `WTF/`.
2. Dans chaque dossier concerné ci-dessous, copiez `Journal-de-donjon-3.3.5.lua` vers `DungeonCodex.lua` dans le même dossier. Conservez le fichier d’origine. Passez les dossiers où l’ancien fichier est absent. Si `DungeonCodex.lua` existe déjà, sauvegardez les deux fichiers et passez ce dossier pour préserver les réglages déjà utilisés par Dungeon Codex.

   | Données | Dossier |
   | --- | --- |
   | Préférences et découvertes du compte | `WTF/Account/<compte>/SavedVariables/` |
   | Filtres et corrections de quêtes de chaque personnage | `WTF/Account/<compte>/<royaume>/<personnage>/SavedVariables/` |

3. Installez Dungeon Codex. Désactivez l’ancien addon dans la liste **Add-ons** à la sélection du personnage. Vous pouvez aussi sauvegarder puis retirer uniquement son dossier `Interface/AddOns/Journal-de-donjon-3.3.5/`. Conservez les sauvegardes d’origine dans `WTF/`.

Dungeon Codex reconnaît les anciennes tables de données dans les fichiers copiés. Votre raccourci est conservé automatiquement grâce au même identifiant de raccourci. Laissez `bindings-cache.wtf` à son emplacement.

## Langue du journal

À l’installation, **Langue du jeu** suit la langue du client lorsqu’elle est prise en charge. Pour choisir une autre langue, ouvrez **Options → Langue** avec `/dc options`. Le choix est enregistré pour le compte et l’interface se recharge automatiquement. Sélectionnez **Langue du jeu** pour revenir au réglage automatique.

Dungeon Codex propose neuf langues. Choisissez le français, l’anglais, l’espagnol, l’allemand, le russe, le chinois simplifié, le chinois traditionnel, le coréen ou le portugais brésilien. Le réglage automatique reconnaît aussi l’anglais britannique et l’espagnol du Mexique. Quand un libellé manque dans la langue choisie, le journal utilise l’anglais lorsqu’il est disponible.

Les infobulles natives d’objets et de sorts, les liens du jeu et la carte du monde affichent le texte fourni par le client WoW. Ils peuvent donc apparaître dans une autre langue que le journal.

## Navigation

- Choisissez l’extension, le type d’instance et la difficulté. **Classic** couvre 19 cartes de donjon en Normal à cinq joueurs, dont la partie inférieure du Pic Rochenoire. **Burning Crusade** couvre 16 donjons en Normal et en Héroïque. Les cartes indiquent le niveau de personnage conseillé et la moyenne des niveaux d’objet des pièces de butin répertoriées pour la difficulté choisie.
- La recherche du catalogue trouve des instances et des quêtes dans les trois extensions. Sélectionnez une quête trouvée pour ouvrir directement sa fiche. Le filtre **À mon niveau** utilise la plage conseillée pour la difficulté et le niveau actuel du personnage.
- Pour les **raids Classic**, choisissez 20 ou 40 joueurs selon l’instance. Les **raids Burning Crusade** se jouent à 10 ou 25 joueurs. Le catalogue suit les versions disponibles en 3.3.5a, où Onyxia et Naxxramas figurent dans **Wrath of the Lich King**.
- Dans **Boss et compétences**, sélectionnez une rencontre pour voir son portrait ou son modèle lorsqu’il est disponible, ses phases et les sorts documentés. Survolez un sort pour afficher son infobulle et utilisez **Maj+clic** pour insérer son lien dans le chat.
- Dans **Butin**, choisissez un boss ou l’ensemble de l’instance. Combinez la recherche par nom et les filtres par qualité, armure, emplacement et rôle. **Ma classe** utilise les restrictions de classe et les types d’équipement connus. **Objets équipables** limite la liste aux pièces d’équipement. Utilisez **Ctrl+clic** sur une pièce essayable pour ouvrir la cabine.
- Dans **Quêtes et prérequis**, la liste à gauche indique l’état des quêtes de votre faction. Cliquez sur une quête pour consulter son état, son niveau requis, son point de départ, ses objectifs, ses récompenses et ses prérequis documentés. Le sélecteur d’état de la fiche enregistre une correction pour le personnage actuel. Choisissez **Automatique** dans ce menu pour reprendre l’état calculé à partir du journal de quêtes, de l’historique du serveur et des prérequis connus.
- Dans la section **Prérequis**, cliquez sur une quête pour déplier son donneur, ses objectifs et son repère de carte lorsqu’ils sont renseignés. Ses propres prérequis peuvent être ouverts de la même façon. Cliquez à nouveau sur la quête pour replier sa fiche.
- Le bouton **Voir sur la carte**, sur une vignette, dans l’onglet d’entrée ou sur une quête, place une épingle lorsque la position est renseignée. Dans **Entrée et carte**, chaque accès a sa propre fiche avec sa zone, ses coordonnées et un aperçu du repère. **Agrandir** ouvre une vue détaillée de cet aperçu dans le journal. Les conditions connues sont indiquées selon la difficulté et la faction. Les ailes qui partagent une carte figurent dans la même fiche d’instance. Quand l’emplacement précis d’un donneur intérieur ne peut pas être déterminé, l’épingle indique l’entrée de l’instance et le précise dans son infobulle.

## Commandes et raccourcis

| Commande | Action |
| --- | --- |
| `/dc` ou `/dungeoncodex` | Ouvrir ou fermer Dungeon Codex |
| `/dc options` | Ouvrir les réglages, dont la langue, le mode Découverte et le raccourci |
| `/dc minimap` | Afficher ou masquer le bouton de la minicarte |
| `/dc tracker` | Activer ou désactiver le suivi en instance |

Les alias `/jd` et `/journaldedonjon` acceptent toujours les mêmes commandes et options.

Déplacez le journal par sa barre supérieure et fermez-le avec **Échap**. Faites glisser le bouton autour de la minicarte. Le clic droit le masque, et `/dc minimap` le réaffiche. Le journal assigne **Maj+J** à la première initialisation du jeu de raccourcis si cette combinaison est libre et si le journal n’a pas déjà de touche. Vous pouvez modifier l’affectation depuis **Options** ou les raccourcis Blizzard.

## Découverte et suivi

Le **mode Découverte**, désactivé par défaut, masque les rencontres, leurs compétences et leurs butins jusqu’à ce que le journal de combat signale une interaction avec le personnage, son groupe ou son raid. Les découvertes sont mémorisées pour le compte, y compris les rencontres observées pendant que le mode est désactivé.

Le **suivi en instance** affiche les boss restants et les états de quêtes dans une instance reconnue. Il se fonde sur les combats observés pendant la session, en s’appuyant sur la carte de l’instance ou les noms connus du journal et du client. Certains événements de victoire scriptés dépendent des signaux envoyés par le serveur. Le traqueur peut découvrir Skeram, dont les illusions partagent l’identifiant de créature, et laisse sa défaite à confirmer en jeu. Après une reconnexion, le suivi repart des combats observés dans la nouvelle session.

## Données et compatibilité

Le catalogue décrit les instances et les rencontres du client 3.3.5a. Les stratégies et les résumés de quête sont rédigés en français. Le journal fournit des traductions automatiques préliminaires de ces textes dans les autres langues. Les objectifs structurés utilisent les libellés de référence lorsque leur identifiant, leur type et leur quantité ont pu être vérifiés. Les descriptions sont affichées lorsqu’elles sont documentées. Le butin répertorie les objets des rencontres et de leurs coffres, ainsi que certains objets de zone, selon la difficulté. Le classement par rôle reste indicatif pour les pièces polyvalentes. L’état des quêtes dépend de la réponse du serveur et des entrées visibles du journal. Si l’état d’une quête reste inconnu, développez les catégories repliées du journal de quêtes.

Les identifiants de créatures, de sorts, d’objets et de quêtes ainsi que les positions ont été recoupés avec les tables et scripts Wrath d’AzerothCore et les données de carte du client 3.3.5a. Les implémentations de serveurs peuvent varier. [Tables de référence](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/data/sql/base/db_world) · [Scripts d’instances](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894/src/server/scripts) · [Données de carte 12340](https://github.com/wowgaming/client-data/releases/tag/v20.0)

[Couverture des traductions](Locales/COVERAGE.md) · [Guide de contribution](CONTRIBUTING.md) · [Journal des modifications](CHANGELOG.md)
