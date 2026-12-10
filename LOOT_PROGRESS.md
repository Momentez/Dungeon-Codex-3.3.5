# Progression de la vérification du butin

La base de comparaison est `v1.3.0-beta.1` (`dad6d1298e9db0d0d9ab670bfe425e0c49b8f471`). Le périmètre couvre les 74 cartes du catalogue WoW 3.3.5a. Les lots sont traités séparément et leurs commits permettent de reprendre le travail sans recalculer les résultats déjà confirmés.

| Lot | Périmètre | Dernier point de reprise | État |
| --- | --- | --- | --- |
| 1 | Donjons Classic | Stratholme, baron Vaillefendre (10440), normal 5. Toutes les lignes de donjon relues, Cavalier sans tête, Hel’nurath et récompenses saisonnières compris | Recoupement terminé, essais en jeu ouverts |
| 2 | Raids Classic | Temple d’Ahn’Qiraj, C’Thun (15727), normal 40. Coffres, dépeçage et sources générales recoupés | Recoupement terminé, essais en jeu ouverts |
| 3 | Donjons Burning Crusade | Terrasse des Magistères, Kael’thas (24664), normal et héroïque 5. Gardiens, caches et Ahune recoupés | Recoupement terminé, essais en jeu ouverts |
| 4 | Raids Burning Crusade | Plateau du Puits de soleil, Kil’jaeden (25315), normal 25. Armes temporaires et sources générales recoupées | Recoupement terminé, essais en jeu ouverts |
| 5 | Donjons Wrath | Salles des Reflets, Fuite du roi-liche (36954), normal et héroïque 5. Coffres et récompenses de recherche vérifiés en source | Recoupement terminé, essais en jeu ouverts |
| 6 | Raids Wrath | Sanctum Rubis, Halion (39863), quatre modes. Jetons, sceaux et modes difficiles d’Ulduar recoupés | Recoupement terminé, essais en jeu ouverts |
| 7 | Onglet Butin | Boss, instance, mode, faction, recherche, filtres, cache et infobulles simulés. Dernier cas de transition, Forge des âmes h5 vers n5 | Contrôles automatisés terminés, essais en jeu ouverts |

## Sources de reprise

- AzerothCore WotLK révision `0cb60ead1d8458f9f00df67d9444e71f29038894` et TrinityCore 3.3.5 `TDB335.26091`. Les dumps SQL restent externes au dépôt. [AzerothCore](https://github.com/azerothcore/azerothcore-wotlk/tree/0cb60ead1d8458f9f00df67d9444e71f29038894) · [TrinityCore](https://github.com/TrinityCore/TrinityCore/releases/tag/TDB335.26091)
- Les requêtes directes vers Wowhead anglais et français, ainsi que vers une fiche PNJ et un guide de raid, sont refusées par le proxy avec un code 403 à la connexion. Les fiches sont listées comme références à consulter. La vérification continue avec les tables, les scripts 3.3.5 et les références d’époque utilisées dans le dépôt. [Provenance existante](docs/LootSources.md)

## Points de reprise Git

- Donjons Classic `19c082c`, complétés par l’invocation de Hel’nurath dans `12328c2`.
- Raids Classic `76bf505`.
- Donjons et raids Burning Crusade `8a6a539` et `222629a`.
- Donjons et raids Wrath `9d1b9d6` et `a3c4d5c`, puis le coffre scellé dans `aebedff`.

Les tableaux par rencontre et difficulté contiennent les attributions et leurs références. Pour une nouvelle reprise, partir d’une ligne signalée partielle et du mode concerné. Les cas scriptés explicitement ouverts sont `45897` à Ulduar, `18538` à Hache-Tripes et `31716` aux Salles brisées. Les fiches Wowhead portent les liens EN et FR pour un contrôle ultérieur depuis un environnement qui autorise leur consultation. [Audit par table](LOOT_AUDIT.md)
