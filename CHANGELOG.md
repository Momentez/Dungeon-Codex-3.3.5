# Dungeon Codex · Journal des modifications

## 1.3.0

### Bêta 2 · Tables de butin

- Nouveau rapprochement des sources de butin pour les 74 instances et leurs modes répertoriés. Les variantes de créature, coffres, groupes de référence et conditions de chaque moteur sont examinés séparément.
- Corrections des attributions par boss, des tables générales et des récompenses conditionnelles. Les biens temporaires, coffres et autres sources confirmées sont indiqués dans la fiche avec les infobulles natives.
- Contrôles de l’onglet Butin étendus aux filtres, à la faction, aux transitions de boss et de difficulté et au passage du cache froid aux données natives.
- Les comparaisons par rencontre listent les modifications, les différences entre les sources et les vérifications restantes. [Audit du butin](https://github.com/Momentez/Dungeon-Codex-3.3.5/blob/v1.3.0-beta.2/LOOT_AUDIT.md) · [Checklist dans WoW](https://github.com/Momentez/Dungeon-Codex-3.3.5/blob/v1.3.0-beta.2/TESTING.md)

### Bêta 1 · Catalogue

La bêta 1.3.0-beta.1 est destinée à la qualification dans WoW 3.3.5a, build 12340.

- Les deux ailes du Pic Rochenoire sont réunies dans l’instance existante. Les rencontres scriptées, rares et invoquées documentées portent un libellé distinct.
- Les compétences documentées utilisent leur variante de sort pour la taille et la difficulté correspondantes, quand le client 12340 ou des sources concordantes établissent cette relation.
- Les fiches de quête indiquent les sources de départ et les destinations de remise documentées, les récompenses de référence et les positions d’apparition exploitables. Les repères approximatifs sont signalés.
- Les tables de butin tiennent compte de restrictions de faction et de conditions confirmées. Des objets manquants de coffres et de rencontres ont été ajoutés.
- Les entrées secondaires documentées de Gundrak et de Naxxramas sont consultables sur la carte. Le Cœur du Magma et le Repaire de l’Aile noire affichent aussi leurs voies d’accès alternatives.
- L’inventaire par instance, la couverture des neuf langues et les limites de validation sont détaillés dans le rapport de données. [Rapport de couverture](https://github.com/Momentez/Dungeon-Codex-3.3.5/blob/v1.3.0-beta.1/DATA_COVERAGE.md) · [Checklist en jeu](https://github.com/Momentez/Dungeon-Codex-3.3.5/blob/v1.3.0-beta.1/TESTING.md)

## 1.2.1

Préversion pour qualification dans WoW 3.3.5a. La release stable reste disponible via le lien de téléchargement habituel. [Checklist dans WoW](https://github.com/Momentez/Dungeon-Codex-3.3.5/blob/v1.2.1-rc.2/TESTING.md)

- Le grimoire givré officiel apparaît dans l’en-tête du journal, sur la minicarte, dans l’infobulle de la minicarte et sur les boutons de consultation. Le bloc **À propos** réunit le logo officiel, la version, l’auteur et l’adresse du dépôt GitHub.
- Suivi de progression par taille de raid et groupe de sauvegarde, avec prise en compte des modes dynamiques et des réinitialisations.
- Statuts des quêtes répétables et restrictions connues mieux pris en compte. Les corrections manuelles par personnage sont conservées.
- Corrections des descriptions de Nadox, Jaraxxus et d’autres passages signalés lors de la relecture des traductions.
- Les tests Lua 5.1, de catalogue et de localisation bloquent la création de l’archive de publication en cas d’échec.

## 1.2.0

- Le journal devient **Dungeon Codex**. L’archive `DungeonCodex.zip` contient le dossier `DungeonCodex/` et son manifeste `DungeonCodex.toc`. [Version publiée](https://github.com/Momentez/Journal-de-donjon-3.3.5/releases/latest/download/DungeonCodex.zip)
- Les commandes principales sont `/dc` et `/dungeoncodex`. Les alias `/jd` et `/journaldedonjon` et les raccourcis déjà attribués restent valides. La migration des réglages et de la progression se fait en copiant les anciennes sauvegardes. [Guide de migration](https://github.com/Momentez/Journal-de-donjon-3.3.5/blob/main/README.fr.md#mises-%C3%A0-jour-et-migration)
- Interface du journal traduite en français, anglais, espagnol, allemand, russe, chinois simplifié et traditionnel, coréen et portugais brésilien.
- Réglage **Langue** dans `/dc options`, avec détection de la langue du client par défaut, choix enregistré pour le compte et rechargement automatique.
- Libellés localisés pour les instances, rencontres, sorts, quêtes et objets selon les données disponibles. Repli anglais pour les libellés manquants et conservation de la langue du client dans les infobulles natives.
- Traductions automatiques préliminaires des stratégies et des résumés de quête, avec libellés de référence pour les objectifs structurés vérifiés.
- Recherche adaptée aux caractères cyrilliques, chinois et coréens, avec des polices de secours et des ajustements pour les libellés longs.
- Documentation d’installation en anglais et en français, couverture par langue, guide de contribution et outil de contrôle des traductions.

## 1.1.0

- Nouveau thème bleu nuit et or sur le catalogue et les quatre onglets, avec textures originales, boutons, onglets et défilement personnalisés.
- Recherche d’instances et de quêtes dans les trois extensions, ouverture directe des fiches de quête et filtre **À mon niveau**.
- Portraits natifs et modèles pour les rencontres lorsque le client peut les afficher. La fiche récupère cet espace quand le portrait est indisponible.
- Recherche de butin et filtres de qualité, d’armure, de classe et d’équipement. Les lignes mettent en évidence la rareté et le niveau d’objet.
- Fiches de quête réorganisées avec récompenses illustrées et prérequis dépliables. Ajout des états **À rendre** et **Bloquée** selon les informations disponibles et d’une correction manuelle par personnage.
- Agrandissement des aperçus de carte et affichage des conditions d’accès documentées selon la faction et la difficulté.
