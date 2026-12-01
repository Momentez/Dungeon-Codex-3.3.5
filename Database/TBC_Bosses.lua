-- Rencontres des donjons de Burning Crusade dans le client 3.3.5a.
-- Identifiants de créatures et de sorts issus des données 3.3.5a et des rencontres AzerothCore.
local journal = DungeonCodex
journal.BossData = journal.BossData or {}
local bosses = journal.BossData

local heroic = {"h5"}
local normal = {"n5"}

local function spell(id, description, difficulties)
    return {id = id, description = description, difficulties = difficulties}
end

local function encounter(name, id, displayID, description, phases, spells, extra)
    local boss = {
        name = name,
        npcIDs = {id},
        displayID = displayID,
        description = description,
        phases = phases,
        spells = spells,
    }
    for key, value in pairs(extra or {}) do
        boss[key] = value
    end
    return boss
end

-- Remparts des Flammes infernales
bosses[543] = {
    encounter("Gardien des guetteurs Gargolmar", 17306, 18236,
        "Le surveillant gangr’orc patrouille avec deux soigneurs.",
        {"Éliminez ou contrôlez les guetteurs avant de concentrer vos dégâts sur Gargolmar. Surveillez la baisse des soins reçus par le tank."},
        {
            spell(30641, "Les coups de Gargolmar infligent une blessure qui réduit les soins sur sa cible.", normal),
            spell(36814, "Les coups de Gargolmar infligent une blessure qui réduit les soins sur sa cible.", heroic),
            spell(34645, "Le gardien charge un joueur à distance."),
            spell(22857, "Il réplique aux coups de mêlée reçus de face. Frappez-le dans le dos."),
        }),
    encounter("Omor l’Intouché", 17308, 18237,
        "Un garde funeste s’appuie sur des molosses et des malédictions.",
        {"Dispersez-vous pour isoler le joueur maudit et interceptez les molosses avant qu’ils ne gênent les lanceurs de sorts."},
        {
            spell(30695, "La malédiction inflige des dégâts aux alliés proches de sa cible.", normal),
            spell(37566, "La malédiction inflige des dégâts aux alliés proches de sa cible.", heroic),
            spell(30707, "Un molosse gangrené rejoint le combat."),
            spell(31901, "Son bouclier réduit les dégâts physiques et magiques qu’il subit."),
        }),
    encounter("Vazruden et Nazan", 17537, 18407,
        "Un cavalier gangr’orc et son drake défendent la terrasse des Remparts.",
        {
            "Au début, combattez Vazruden au sol et sortez des flaques de feu que Nazan dépose depuis les airs.",
            "Quand Nazan se pose, orientez son souffle loin du groupe. Remettez-vous à distance du bord avant son cri en héroïque.",
        }, {
            spell(33793, "Une boule de feu vise un joueur et enflamme le sol à son point d’impact.", normal),
            spell(33794, "Une boule de feu vise un joueur et enflamme le sol à son point d’impact.", heroic),
            spell(30926, "Nazan souffle du feu devant lui après son atterrissage.", normal),
            spell(36921, "Nazan souffle du feu devant lui après son atterrissage.", heroic),
            spell(39427, "Les joueurs proches de Nazan sont apeurés.", heroic),
        }, {
            npcIDs = {17537, 17536, 17307},
            killNPCIDs = {17537, 17536},
        }),
}

-- La Fournaise du sang
bosses[542] = {
    encounter("Le Faiseur", 17381, 18369,
        "L’alchimiste gangr’orc emploie des réactifs explosifs et retourne un joueur contre le groupe.",
        {"Espacez-vous pour réduire les dégâts des fioles. Neutralisez temporairement un allié dominé si sa classe menace le groupe."},
        {
            spell(30925, "Une fiole explose près de l’impact et repousse les cibles touchées.", normal),
            spell(40059, "Une fiole explose près de l’impact et repousse les cibles touchées.", heroic),
            spell(30923, "Un joueur perd temporairement le contrôle de son personnage."),
        }),
    encounter("Broggok", 17380, 19372,
        "Ce rejeton toxique attend derrière quatre cellules pleines de prisonniers.",
        {
            "Actionnez le levier puis éliminez les groupes libérés devant chaque cellule.",
            "Déplacez Broggok en suivant un trajet dégagé. Restez derrière lui sans traverser ses nuages.",
        }, {
            spell(30913, "Projette du poison sur les joueurs qui font face à Broggok.", normal),
            spell(38458, "Projette du poison sur les joueurs qui font face à Broggok.", heroic),
            spell(30916, "Un nuage toxique subsiste à l’endroit où le boss se trouvait."),
            spell(30917, "Un projectile empoisonne un joueur éloigné.", normal),
            spell(38459, "Un projectile empoisonne un joueur éloigné.", heroic),
        }),
    encounter("Keli’dan le Briseur", 17377, 17153,
        "Cinq canalistes protègent le démoniste qui entretient la corruption de la Fournaise.",
        {
            "Éliminez les canalistes pour libérer Keli’dan.",
            "Dès qu’il se prépare à exploser, éloignez-vous du centre de la salle. En héroïque, repartez aussitôt après l’attraction.",
        }, {
            spell(28599, "Une volée de traits d’ombre frappe le groupe.", normal),
            spell(40070, "Une volée de traits d’ombre frappe le groupe.", heroic),
            spell(33132, "Une nova de feu frappe les joueurs restés près de Keli’dan.", normal),
            spell(37371, "Une nova de feu frappe les joueurs restés près de Keli’dan.", heroic),
            spell(37370, "Le vortex ramène les joueurs au contact avant la nova.", heroic),
        }),
}

-- Les Salles brisées
bosses[540] = {
    encounter("Grand démoniste Néanathème", 16807, 16628,
        "Un démoniste gangr’orc surveille les prisonniers dans la première grande salle.",
        {
            "Éliminez les adeptes devant lui. En combat, quittez les fissures sombres dès qu’elles s’ouvrent.",
            "En fin de combat, écartez-vous de sa rotation et soignez les joueurs touchés à distance.",
        }, {
            spell(30496, "Ouvre au sol une fissure qui inflige des dégâts d’ombre."),
            spell(30500, "Un voile mortel effraie sa cible et soigne le démoniste.", normal),
            spell(35954, "Un voile mortel effraie sa cible et soigne le démoniste.", heroic),
            spell(30502, "Néanathème tournoie et frappe les joueurs proches."),
        }),
    encounter("Garde de sang Porung", 20923, 17725,
        "En héroïque, Porung commande les renforts au bout du couloir d’archers.",
        {"Progressez jusqu’au garde sans rester sur les zones incendiées par les archers. Gardez les renforts près du tank et combattez Porung de dos."},
        {
            spell(30952, "La volée des archers enflamme une zone du couloir."),
            spell(15496, "Porung frappe sa cible et un allié proche."),
        }, {difficulties = heroic}),
    encounter("Porteguerre O’mrogg", 16809, 18031,
        "Les deux têtes de cet ogre se disputent la conduite du combat.",
        {"Le tank reprend l’ogre quand il change de cible. Sortez de sa portée si sa masse s’embrase et préparez-vous à dissiper ou résister à la peur."},
        {
            spell(30584, "Un cri de peur disperse les joueurs proches."),
            spell(30598, "La masse enflammée renforce ses attaques et annonce l’explosion de feu.", normal),
            spell(36056, "La masse enflammée renforce ses attaques et annonce l’explosion de feu.", heroic),
            spell(30600, "Une vague de feu frappe les joueurs autour du boss."),
            spell(30633, "Le coup de tonnerre ralentit les attaques des joueurs proches."),
        }),
    encounter("Chef de guerre Kargath Lamepoing", 16808, 19799,
        "Kargath bondit à travers l’arène pendant que ses soldats entrent de tous côtés.",
        {"Espacez-vous pendant la danse des lames et éliminez les renforts avant qu’ils ne s’accumulent."},
        {
            spell(30739, "Les bonds de Kargath frappent les joueurs sur sa trajectoire."),
            spell(30751, "Kargath charge une nouvelle cible au cours de la danse."),
        }),
}

-- Les enclos aux esclaves
bosses[547] = {
    encounter("Mennu le Traître", 17941, 17728,
        "Ce roué a rejoint les nagas et se bat en invoquant des totems.",
        {"Détruisez en priorité le totem de soins et écartez-vous du totem explosif. Libérez les joueurs immobilisés au besoin."},
        {
            spell(34980, "Le totem de soins restaure les points de vie de Mennu."),
            spell(31981, "Le totem de lien terrestre gêne les déplacements autour de lui."),
            spell(31991, "Un totem de nova menace les joueurs proches de son emplacement."),
            spell(31985, "Un totem de peau de pierre réduit les dégâts de mêlée que Mennu subit."),
        }),
    encounter("Rokmar le Crépitant", 17991, 17729,
        "Une créature des marais inflige des blessures persistantes au tank.",
        {"Remontez la cible de la blessure à pleine vie pour interrompre le saignement. Gardez une réserve de soins pour la frénésie de fin de combat."},
        {
            spell(31956, "Le saignement persiste jusqu’à ce que sa cible soit entièrement soignée.", normal),
            spell(38801, "Le saignement persiste jusqu’à ce que sa cible soit entièrement soignée.", heroic),
            spell(31948, "Rokmar entrave les joueurs proches avec de la mousse."),
            spell(34970, "Rokmar accélère ses attaques en fin de combat."),
        }),
    encounter("Bourbierreux", 17942, 18224,
        "Ce géant des marais combine crachats d’acide et poison de groupe.",
        {"Placez-vous derrière lui en gardant de l’espace pour éviter son aspersion. Le soigneur prépare les antidotes et les soins de groupe."},
        {
            spell(38153, "Le boss asperge d’acide les joueurs placés devant lui."),
            spell(34780, "Une volée de poison touche plusieurs membres du groupe.", normal),
            spell(39340, "Une volée de poison touche plusieurs membres du groupe.", heroic),
            spell(32055, "Un coup violent projette la cible principale."),
        }),
    encounter("Ahune, le seigneur du Givre", 25740, 23344,
        "Cette rencontre saisonnière du solstice d’été est accessible lors de la Fête du Feu.",
        {
            "À la surface, gérez les élémentaires et quittez les pointes de glace.",
            "Lorsque le seigneur du Givre s’enfonce, concentrez les dégâts sur son noyau gelé avant qu’il ne remonte.",
        }, {
            spell(45954, "Le bouclier d’Ahune protège sa forme de surface."),
            spell(46176, "Un grand élémentaire de glace rejoint le combat."),
            spell(46360, "Une pointe de glace jaillit et projette les joueurs touchés."),
        }, {optional = true, encounterType = "event", npcIDs = {25740, 25865}}),
}

-- La Basse-tourbière
bosses[546] = {
    encounter("Hungarfen", 17770, 17228,
        "Un seigneur fongique fait pousser des champignons sur l’aire de combat.",
        {"Déplacez le combat à mesure que les champignons poussent. Reculez quand il s’enracine pour éviter les spores qui le soignent."},
        {
            spell(34168, "Les champignons dégagent une zone de spores persistante."),
            spell(31673, "Hungarfen s’enracine et répand des spores autour de lui."),
            spell(38739, "Un geyser d’acide éclabousse un joueur et ses alliés proches.", heroic),
        }),
    encounter("Ghaz’an", 18105, 17528,
        "Cette hydre crache du poison et frappe les joueurs placés derrière sa queue.",
        {"Le tank garde l’hydre tournée vers l’extérieur. Les autres attaquent depuis les flancs pour éviter l’acide et la queue."},
        {
            spell(34268, "Un souffle d’acide frappe devant l’hydre et laisse du poison."),
            spell(34267, "Un balayage de queue repousse les joueurs derrière l’hydre.", normal),
            spell(38737, "Un balayage de queue repousse les joueurs derrière l’hydre.", heroic),
            spell(34290, "L’hydre crache sur une cible et lui inflige des dégâts de Nature."),
        }),
    encounter("Seigneur des marais Musel’ek", 17826, 18570,
        "Un roué chasseur combat aux côtés de Griffe, un druide sous forme d’ours.",
        {"Occupez Griffe pendant que vous combattez Musel’ek. À faible vie, l’ours redevient amical. Gardez son maître au contact après les pièges."},
        {
            spell(31615, "Le chasseur marque un joueur et concentre ses tirs sur lui."),
            spell(31623, "Une visée inflige un tir puissant à un joueur."),
            spell(31946, "Un piège de givre le laisse prendre ses distances pour tirer."),
            spell(39435, "Griffe charge et repousse un joueur."),
        }, {npcIDs = {17826, 17827}, npcAliases = {[20165] = 17827}, killNPCIDs = {17826}}),
    encounter("La Traqueuse noire", 17882, 18194,
        "Cette créature des marais attire ses cibles dans les airs et propage l’électricité entre elles.",
        {"Dispersez-vous pour limiter les dégâts électriques. Gérez les sporoptères supplémentaires en héroïque."},
        {
            spell(31704, "Un joueur est soulevé et temporairement immobilisé."),
            spell(31715, "La charge d’un joueur blesse ses alliés proches."),
            spell(31717, "Un éclair rebondit de cible en cible."),
            spell(38755, "La Traqueuse appelle un sporoptère supplémentaire.", heroic),
        }),
}

-- Le Caveau de la vapeur
bosses[545] = {
    encounter("Hydromancienne Thespia", 17797, 11268,
        "Cette naga est assistée de deux élémentaires d’eau.",
        {"Occupez-vous des élémentaires et quittez les nuages électriques dès leur apparition. Dissipez les effets magiques gênants lorsque possible."},
        {
            spell(25033, "Un nuage de foudre frappe les joueurs qui restent à l’intérieur."),
            spell(31481, "Une magie de l’eau inflige des dégâts périodiques à sa cible."),
            spell(31718, "Des vents enveloppants neutralisent temporairement un joueur."),
        }),
    encounter("Mekgénieur Montevapeur", 17796, 18638,
        "Un ingénieur lépreux compte sur ses outils et sur des équipes de réparation.",
        {"Changez de cible dès que les mécaniciens accourent pour réparer le boss. Soignez les joueurs blessés par ses outils."},
        {
            spell(31485, "Le rayon rétrécissant réduit la puissance de sa cible."),
            spell(31486, "Une lame de scie blesse sa cible à distance."),
            spell(35107, "Un filet électrifié immobilise et inflige des dégâts de Nature."),
        }),
    encounter("Seigneur de guerre Kalithresh", 17798, 20235,
        "Le seigneur naga tente de s’amplifier grâce aux distillateurs de sa salle.",
        {"Détruisez le distillateur qu’il canalise avant la fin du transfert. Attendez la disparition du renvoi avant de reprendre les sorts offensifs."},
        {
            spell(31543, "Kalithresh canalise un distillateur qui peut renforcer ses dégâts."),
            spell(37081, "Un transfert complet accroît durablement sa puissance."),
            spell(31534, "Le renvoi retourne les sorts offensifs contre leurs lanceurs."),
            spell(39061, "Kalithresh empale sa cible et lui inflige des dégâts périodiques."),
        }),
}

-- Tombes-mana
bosses[557] = {
    encounter("Pandemonius", 18341, 19338,
        "Un seigneur du Vide alterne salves d’ombre et protection réfléchissante.",
        {"Lorsque sa carapace s’active, cessez les attaques jusqu’à sa disparition. Anticipez les reculs provoqués par ses salves."},
        {
            spell(32325, "Une salve du Vide repousse successivement plusieurs joueurs.", normal),
            spell(38760, "Une salve du Vide repousse successivement plusieurs joueurs.", heroic),
            spell(32358, "La carapace renvoie les sorts et punit les attaques portées contre Pandemonius.", normal),
            spell(38759, "La carapace renvoie les sorts et punit les attaques portées contre Pandemonius.", heroic),
        }),
    encounter("Tavarok", 18343, 19332,
        "Ce géant cristallin isole un joueur et secoue la salle.",
        {"Espacez-vous pour limiter le tremblement de terre. Soignez le joueur prisonnier pendant que le tank maintient le géant orienté à l’écart."},
        {
            spell(33919, "Le sol tremble autour de Tavarok et perturbe les joueurs touchés."),
            spell(32361, "Une prison de cristal immobilise et blesse un joueur."),
            spell(8374, "Un lourd balayage frappe les cibles au contact de face.", normal),
            spell(38761, "Un lourd balayage frappe les cibles au contact de face.", heroic),
        }),
    encounter("Yor", 22930, 14173,
        "Ce boss facultatif se trouve dans une chambre de stase accessible en héroïque avec l’Œil de Haramad.",
        {"Orientez les souffles loin du groupe. Remettez-vous à portée de soins après le piétinement."},
        {
            spell(38361, "Yor enchaîne deux souffles devant lui."),
            spell(36405, "Un piétinement frappe et repousse les joueurs proches."),
        }, {difficulties = heroic, optional = true, encounterType = "summoned"}),
    encounter("Prince-nexus Shaffar", 18344, 19780,
        "Un prince éthérien se téléporte et invoque des balises qui engendrent des apprentis.",
        {"Détruisez les balises avant qu’elles ne se transforment. Reprenez Shaffar après ses téléportations et interrompez ses projectiles."},
        {
            spell(32371, "Une balise éthérienne apparaît et peut devenir un apprenti."),
            spell(32365, "Une nova immobilise les joueurs proches."),
            spell(34605, "Shaffar se téléporte à courte distance."),
            spell(32364, "Un trait de givre blesse et ralentit sa cible."),
        }),
}

-- Cryptes Auchenaï
bosses[558] = {
    encounter("Shirrak le Veillemort", 18371, 18916,
        "Ce gardien ralentit la magie des joueurs qui s’approchent de lui.",
        {"Les lanceurs de sorts restent à distance pour réduire l’effet de son aura. Éloignez-vous du point qu’il fixe avant les explosions."},
        {
            spell(32264, "L’aura ralentit davantage les incantations des joueurs proches de Shirrak."),
            spell(32300, "Shirrak fixe un emplacement avant d’y déclencher des explosions."),
            spell(36383, "Une morsure fait saigner sa cible et peut se cumuler.", normal),
            spell(39382, "Une morsure fait saigner sa cible et peut se cumuler.", heroic),
        }),
    encounter("Exarque Maladaar", 18373, 17715,
        "L’exarque arrache l’âme de joueurs pour dresser des doubles contre le groupe.",
        {
            "Éliminez les copies dès leur apparition et gardez les joueurs éloignés de son cri.",
            "En fin de combat, reprenez l’avatar qu’il invoque et terminez les deux ennemis.",
        }, {
            spell(32346, "Crée un double qui emploie les pouvoirs de la cible."),
            spell(32421, "Un cri apeure les joueurs proches."),
            spell(32424, "L’exarque invoque un avatar du martyr."),
        }),
}

-- Les salles des Sethekk
bosses[556] = {
    encounter("Tisseur d’ombre Syth", 18472, 20599,
        "Ce lanceur de sorts arrakoa appelle quatre élémentaires de différentes écoles.",
        {"Interrompez ses sorts et éliminez chaque vague d’élémentaires avant d’en déclencher une nouvelle."},
        {
            spell(15659, "Un éclair rebondit entre les joueurs, d’où l’intérêt de s’espacer.", normal),
            spell(15305, "Un éclair rebondit entre les joueurs, d’où l’intérêt de s’espacer.", heroic),
            spell(33534, "Un horion inflige des dégâts des Arcanes.", normal),
            spell(38135, "Un horion inflige des dégâts des Arcanes.", heroic),
            spell(33538, "Syth invoque notamment un élémentaire arcanique lors d’une vague."),
        }),
    encounter("Anzu", 23035, 21492,
        "Ce seigneur-corbeau facultatif est lié au rituel druidique des salles héroïques.",
        {
            "Espacez-vous avant son cri et cessez les incantations si la bombe de sorts vous cible.",
            "Quand Anzu se bannit, éliminez les oiseaux. Les soins périodiques réveillent les esprits d’oiseaux alliés.",
        }, {
            spell(40184, "Le cri paralyse brièvement les joueurs proches."),
            spell(40303, "Une cible maudite déclenche des dégâts en lançant un sort."),
            spell(40321, "Un cyclone de plumes rend sa cible invulnérable et l’empêche d’agir."),
            spell(42354, "Anzu s’isole du combat pendant l’arrivée des oiseaux."),
        }, {difficulties = heroic, optional = true, encounterType = "summoned"}),
    encounter("Roi-serre Ikiss", 18473, 18636,
        "Le souverain arrakoa se téléporte avant de libérer une explosion arcanique.",
        {"Choisissez un pilier pour rompre la ligne de vue lorsque le boss se téléporte. Revenez en position après l’explosion."},
        {
            spell(38194, "Ikiss se téléporte et prépare son explosion."),
            spell(38197, "L’explosion frappe les joueurs encore dans sa ligne de vue.", normal),
            spell(40425, "L’explosion frappe les joueurs encore dans sa ligne de vue.", heroic),
            spell(38245, "Un joueur est métamorphosé.", normal),
            spell(43309, "Un joueur est métamorphosé.", heroic),
            spell(35059, "Une volée arcanique atteint plusieurs membres du groupe."),
            spell(35032, "Le ralentissement héroïque gêne les déplacements vers les piliers.", heroic),
        }),
}

-- Labyrinthe des ombres
bosses[555] = {
    encounter("Ambassadeur Gueule-d’enfer", 18731, 18821,
        "Ce démon reste prisonnier tant que les ritualistes de sa salle sont en vie.",
        {"Éliminez d’abord les ritualistes. Orientez l’acide loin du groupe et choisissez une position où la peur n’attirera pas de renforts."},
        {
            spell(33551, "L’acide corrosif atteint les joueurs devant le démon."),
            spell(33547, "Un cri apeure les joueurs dans les environs."),
            spell(34970, "La frénésie en héroïque accroît la pression sur le tank.", heroic),
        }),
    encounter("Cœur-noir le Séditieux", 18667, 18058,
        "L’ogre sème périodiquement la discorde et force le groupe à s’affronter.",
        {"Préparez vos défensifs avant la perte de contrôle. Le tank reprend l’ogre et le soigneur stabilise le groupe dès la fin du chaos."},
        {
            spell(33676, "Les membres du groupe perdent le contrôle et s’attaquent entre eux."),
            spell(33707, "Un piétinement désorganise les joueurs proches."),
            spell(33709, "L’ogre charge un joueur à distance."),
        }),
    encounter("Grand maître Vorpil", 18732, 18535,
        "Des marcheurs du Vide rejoignent Vorpil depuis les portails qui entourent sa salle.",
        {"Détruisez les marcheurs avant qu’ils ne l’atteignent. Sortez de la pluie de feu immédiatement après avoir été ramené sur sa plateforme."},
        {
            spell(33563, "Vorpil ramène le groupe à son emplacement de départ."),
            spell(33617, "Une pluie de feu tombe sur la position où le groupe vient d’être téléporté.", normal),
            spell(39363, "Une pluie de feu tombe sur la position où le groupe vient d’être téléporté.", heroic),
            spell(33587, "Un marcheur qui atteint Vorpil se sacrifie pour le renforcer."),
            spell(38791, "Vorpil bannit temporairement un membre du groupe.", heroic),
        }),
    encounter("Marmon", 18708, 18839,
        "Cet élémentaire sonore punit les mauvais placements autour de lui.",
        {"Éloignez les joueurs affectés par son toucher. Sortez de la zone de l’explosion sonique, puis revenez rapidement au contact."},
        {
            spell(33923, "L’incantation annonce une explosion sonique autour de Marmon.", normal),
            spell(38796, "L’incantation annonce une explosion sonique autour de Marmon.", heroic),
            spell(33711, "Le toucher de Marmon fait exploser sa cible et menace ses alliés proches.", normal),
            spell(38794, "Le toucher de Marmon fait exploser sa cible et menace ses alliés proches.", heroic),
            spell(39365, "La tempête héroïque frappe les joueurs restés à l’extérieur.", heroic),
            spell(38797, "Le choc sonique inflige des dégâts immédiats puis périodiques à la cible principale.", heroic),
        }),
}

-- Contreforts de Hautebrande d’antan
bosses[560] = {
    encounter("Lieutenant Drake", 17848, 17386,
        "Le lieutenant intervient quand le groupe met le feu aux bâtiments du fort.",
        {"Combattez dans un espace dégagé. Éloignez-vous du tourbillon et anticipez les soins quand sa frappe affaiblit le tank."},
        {
            spell(31909, "Drake attaque les joueurs proches en tourbillonnant."),
            spell(31911, "La frappe mortelle réduit les soins reçus par le tank."),
            spell(33789, "Le cri effrayant disperse les joueurs proches."),
        }),
    encounter("Capitaine Skarloc", 17862, 17387,
        "Ce capitaine paladin intercepte Thrall avec une escorte.",
        {"Occupez-vous de l’escorte puis interrompez les soins de Skarloc. Quittez la consécration si elle apparaît sous le groupe."},
        {
            spell(29427, "La lumière sacrée rend des points de vie à sa cible."),
            spell(13005, "Le marteau de justice étourdit un joueur."),
            spell(38385, "Une zone consacrée inflige des dégâts aux joueurs qui y restent."),
        }),
    encounter("Chasseur d’époques", 18096, 19135,
        "Le drake du Vol infini tente de mettre fin à la fuite de Thrall.",
        {"Protégez Thrall pendant les vagues. Quand le drake se pose, orientez son souffle loin du groupe et surveillez les affaiblissements."},
        {
            spell(31914, "Le souffle de sable atteint les cibles devant le drake."),
            spell(31916, "Une malédiction inflige des dégâts périodiques à sa cible."),
            spell(31475, "Un coup d’aile repousse les joueurs autour du boss.", normal),
            spell(38593, "Un coup d’aile repousse les joueurs autour du boss.", heroic),
        }),
}

-- Le Noir Marécage
bosses[269] = {
    encounter("Chronoseigneur Déjà", 17879, 20513,
        "Déjà surgit de la sixième faille pendant la défense de Medivh.",
        {"Continuez d’arrêter les draconiens qui courent vers Medivh. Espacez-vous, puis reprenez vos positions après l’attraction héroïque."},
        {
            spell(31457, "Une décharge arcanique frappe la cible principale.", normal),
            spell(38538, "Une décharge arcanique frappe la cible principale.", heroic),
            spell(31467, "Une altération du temps perturbe les joueurs proches."),
            spell(31472, "Une décharge arcanique frappe les joueurs autour de Déjà."),
            spell(38540, "Déjà attire des joueurs vers lui.", heroic),
        }),
    encounter("Temporus", 17880, 19066,
        "Le draconien de la douzième faille cumule des blessures qui affaiblissent les soins.",
        {"Dissipez sa hâte si possible. Le tank anticipe des soins moins efficaces et les lanceurs de sorts arrêtent leurs attaques pendant le renvoi héroïque."},
        {
            spell(31464, "Chaque blessure supplémentaire réduit la puissance des soins reçus."),
            spell(31458, "Temporus accélère ses attaques."),
            spell(31475, "Un coup d’aile repousse les joueurs autour du boss."),
            spell(38592, "Certains sorts offensifs sont renvoyés vers leur lanceur.", heroic),
        }),
    encounter("Aeonus", 17881, 20510,
        "Le dernier dragon du Vol infini apparaît à la dix-huitième faille.",
        {"Interceptez Aeonus rapidement pour éviter qu’il ne s’en prenne à Medivh. Placez le boss dos au groupe et anticipez les pauses forcées des soigneurs."},
        {
            spell(31422, "Aeonus immobilise temporairement les joueurs en arrêtant le temps."),
            spell(31473, "Un souffle de sable frappe en cône devant le dragon.", normal),
            spell(39049, "Un souffle de sable frappe en cône devant le dragon.", heroic),
            spell(37605, "Aeonus renforce ses attaques sous l’effet de la rage."),
        }),
}

-- Le Méchanar
bosses[554] = {
    encounter("Gardien de porte Gyro-Meurtre", 19218, 18816,
        "Un gardien mécanique verrouille le premier passage latéral.",
        {"Éloignez les joueurs fragiles de son poste. Soignez rapidement les cibles atteintes par les lames."},
        {
            spell(35318, "Le gardien emploie une lame de scie pour blesser un joueur.", normal),
            spell(39192, "Le gardien emploie une lame de scie pour blesser un joueur.", heroic),
            spell(35322, "La puissance de l’ombre accélère les attaques du gardien.", normal),
            spell(39193, "La puissance de l’ombre accélère les attaques du gardien.", heroic),
        }),
    encounter("Gardien de porte Main-en-fer", 19710, 21191,
        "Ce gardien mécanique bloque le second passage et frappe autour de lui.",
        {"Les joueurs de mêlée se replient pendant son martèlement. Gardez le reste du groupe hors de sa portée."},
        {
            spell(35327, "Un martèlement touche les joueurs proches et ralentit leurs attaques.", normal),
            spell(39194, "Un martèlement touche les joueurs proches et ralentit leurs attaques.", heroic),
            spell(35322, "La puissance de l’ombre accélère les attaques du gardien.", normal),
            spell(39193, "La puissance de l’ombre accélère les attaques du gardien.", heroic),
        }),
    encounter("Mécano-seigneur Capacitus", 19219, 19162,
        "Capacitus répand des charges du Néant dans la salle.",
        {
            "Évitez les charges au sol. En normal, identifiez le bouclier actif avant de reprendre vos attaques.",
            "En héroïque, rapprochez-vous des alliés portant le même signe et éloignez-vous du signe opposé.",
        }, {
            spell(35161, "Un coup à la tête réduit l’endurance de la cible principale."),
            spell(35158, "Le bouclier magique renvoie les sorts offensifs.", normal),
            spell(35159, "Le bouclier renvoie les dégâts physiques.", normal),
            spell(39096, "Le changement de polarité attribue un signe à chaque joueur.", heroic),
        }),
    encounter("Néantomancienne Sepethrea", 19221, 19166,
        "La néantomancienne envoie des flammes vivantes poursuivre les joueurs.",
        {"Éloignez les flammes du groupe par un trajet dégagé. Orientez le souffle de Sepethrea loin des autres joueurs."},
        {
            spell(35275, "Sepethrea invoque les flammes ardentes qui poursuivent des cibles.", normal),
            spell(39084, "Sepethrea invoque les flammes ardentes qui poursuivent des cibles.", heroic),
            spell(35268, "Les flammes ardentes brûlent autour d’elles et changent de cible.", normal),
            spell(39346, "Les flammes ardentes brûlent autour d’elles et changent de cible.", heroic),
            spell(35250, "Un souffle de feu désoriente les joueurs devant elle."),
        }),
    encounter("Pathaleon le Calculateur", 19220, 20033,
        "Pathaleon attend au-delà des renforts du pont et invoque des spectres du Néant.",
        {"Éliminez les vagues de trois spectres, ou quatre en héroïque. Contrôlez les alliés dominés et anticipez la frénésie de fin de combat."},
        {
            spell(35285, "Un spectre du Néant rejoint le combat."),
            spell(35280, "Pathaleon prend temporairement le contrôle d’un joueur."),
            spell(36022, "Le torrent des Arcanes réduit au silence les joueurs proches."),
            spell(36992, "La frénésie augmente la vitesse d’attaque et les dégâts physiques de Pathaleon."),
            spell(15453, "Une explosion arcanique frappe autour de Pathaleon.", heroic),
        }),
}

-- La Botanica
bosses[553] = {
    encounter("Commandant Sarannis", 17976, 18929,
        "La commandante elfe de sang amplifie progressivement ses coups arcaniques.",
        {"Surveillez les charges de résonance sur le tank. Interceptez les renforts et donnez la priorité à leur soigneur."},
        {
            spell(34794, "La résonance accroît les dégâts arcaniques reçus et peut se cumuler."),
            spell(34799, "Cette frappe exploite les charges de résonance déjà posées."),
            spell(34803, "Sarannis appelle des renforts dans la salle."),
        }),
    encounter("Grand botaniste Freywinn", 17975, 19045,
        "Le botaniste plante des pousses avant de se transformer en arbre.",
        {"En forme d’arbre, éliminez les flagellants pour faire cesser la canalisation de soins. Éloignez les pousses du groupe pendant le reste du combat."},
        {
            spell(34551, "La forme d’arbre annonce sa phase de soins."),
            spell(34550, "Freywinn canalise des soins pour lui et ses alliés proches."),
            spell(34557, "Des flagellants rejoignent le botaniste pendant la transformation."),
        }),
    encounter("Rirépine le Tendre", 17978, 14416,
        "Le satyre immobilise des victimes pour se nourrir de leur vie.",
        {"Soignez les joueurs sacrifiés et sortez du feu autour du satyre. Protégez le tank quand il enrage."},
        {
            spell(34661, "Une victime immobilisée perd des points de vie au profit de Rirépine."),
            spell(34659, "Le feu de l’enfer brûle les joueurs autour du boss.", normal),
            spell(39131, "Le feu de l’enfer brûle les joueurs autour du boss.", heroic),
            spell(34670, "La rage accentue les dégâts du boss en fin de combat."),
        }),
    encounter("Laj", 17980, 13109,
        "Cette plante change de couleur, modifie ses résistances et invoque des créatures.",
        {"Adaptez votre école de magie à sa forme, puis détruisez les flagellants qui apparaissent après sa téléportation."},
        {
            spell(34697, "Une maladie transmissible blesse sa cible et augmente les dégâts qu’elle reçoit."),
            spell(34309, "L’une des formes est immunisée aux sorts d’ombre."),
            spell(34681, "Laj peut faire apparaître un flagellant lors de son retour à la plateforme."),
        }),
    encounter("Brise-dimension", 17977, 19438,
        "L’Ancien se nourrit des jeunes pousses qu’il convoque.",
        {"Détruisez ou ralentissez les pousses avant qu’elles ne rejoignent le boss. Reculez pendant le piétinement, puis revenez en position."},
        {
            spell(34730, "De jeunes pousses apparaissent à distance et avancent vers le boss."),
            spell(34716, "Un piétinement frappe les joueurs proches."),
            spell(36705, "Une volée arcanique atteint plusieurs membres du groupe.", normal),
            spell(39133, "Une volée arcanique atteint plusieurs membres du groupe.", heroic),
        }),
}

-- L’Arcatraz
bosses[552] = {
    encounter("Zereketh le Délié", 20870, 19882,
        "Un seigneur du Vide remplit le sol de zones d’ombre.",
        {"Déplacez-vous dès qu’apparaît une zone du Vide et espacez-vous pour isoler la cible de la graine."},
        {
            spell(36119, "Une zone du Vide apparaît sous une cible : quittez-la immédiatement."),
            spell(36123, "La graine de corruption peut exploser autour du joueur affecté.", normal),
            spell(39367, "La graine de corruption peut exploser autour du joueur affecté.", heroic),
            spell(36127, "Une nova d’ombre frappe et repousse les joueurs proches.", normal),
            spell(39005, "Une nova d’ombre frappe et repousse les joueurs proches.", heroic),
        }),
    encounter("Dalliah l’Auspice-funeste", 20885, 19888,
        "Cette gangregarde alterne tourbillon et soins personnels.",
        {"Écartez-vous pendant le tourbillon et interrompez son soin dès qu’il se termine. Dissipez le don maudit posé sur le tank."},
        {
            spell(36142, "Le tourbillon inflige de lourds dégâts autour de Dalliah."),
            spell(36144, "Dalliah tente de se soigner à la fin de sa rotation.", normal),
            spell(39013, "Dalliah tente de se soigner à la fin de sa rotation.", heroic),
            spell(36173, "La malédiction peut faire profiter Dalliah des soins reçus par sa cible.", normal),
            spell(39009, "La malédiction peut faire profiter Dalliah des soins reçus par sa cible.", heroic),
            spell(39016, "Une vague d’ombre frappe la cible principale.", heroic),
        }),
    encounter("Scrute-courroux Soccothrates", 20886, 19977,
        "Un démon laisse un sillage de flammes en chargeant à travers sa salle.",
        {"Gardez vos distances avec les autres joueurs. Après son recul forcé, sortez du trajet de la charge et du feu qu’elle laisse."},
        {
            spell(36051, "Les joueurs proches du démon subissent son aura de feu.", normal),
            spell(39007, "Les joueurs proches du démon subissent son aura de feu.", heroic),
            spell(35754, "Soccothrates charge vers une cible."),
            spell(35769, "Les flammes dessinent un sillage qui traverse la salle."),
        }),
    encounter("Messager Cieuriss", 20912, 19943,
        "Le dernier prisonnier libéré crée des illusions et domine l’esprit de ses adversaires.",
        {
            "Survivez à la libération des cellules et préservez l’allié qui vous prête main-forte.",
            "Éliminez les illusions à leur apparition, puis reprenez Cieuriss. Neutralisez si besoin le joueur dominé.",
        }, {
            spell(37162, "Cieuriss prend temporairement le contrôle d’un joueur.", normal),
            spell(39019, "Cieuriss prend temporairement le contrôle d’un joueur.", heroic),
            spell(36931, "La première illusion imite les capacités du boss."),
            spell(36932, "Une seconde illusion rejoint le combat plus tard."),
            spell(36924, "Une attaque mentale étourdit un joueur et lui inflige des dégâts d’ombre périodiques."),
            spell(39415, "Cieuriss effraie un joueur à distance."),
            spell(39020, "Le messager brûle le mana de sa cible en héroïque.", heroic),
        }),
}

-- Terrasse des Magistères
bosses[585] = {
    encounter("Selin Cœur-de-feu", 24723, 22642,
        "Selin siphonne les cristaux de la salle pour reconstituer son mana.",
        {"Détruisez le cristal actif pendant le drain pour limiter les explosions qui suivent. Interrompez ses drains sur les joueurs."},
        {
            spell(44320, "Selin absorbe l’énergie d’un cristal et récupère du mana."),
            spell(44314, "Une explosion gangrenée frappe les joueurs proches."),
            spell(44294, "Le drain vole de la vie à sa cible.", normal),
            spell(46155, "Le drain vole de la vie à sa cible.", heroic),
            spell(46153, "Le drain héroïque prélève le mana d’un joueur.", heroic),
        }),
    encounter("Vexallus", 24744, 22731,
        "Cet élémentaire libère des énergies pures à mesure que sa vie baisse.",
        {
            "Répartissez les éliminations d’énergies pour éviter de cumuler leur contrecoup sur un seul joueur.",
            "En fin de combat, abattez Vexallus rapidement pendant la surcharge.",
        }, {
            spell(44322, "Vexallus libère une énergie pure.", normal),
            spell(46154, "Les vagues héroïques libèrent deux énergies pures.", heroic),
            spell(44335, "Le contrecoup accroît les dégâts infligés et blesse son porteur."),
            spell(44352, "La surcharge inflige des dégâts arcaniques répétés au groupe."),
        }),
    encounter("Prêtresse Delrissa et ses alliés", 24560, 22596,
        "La prêtresse affronte le groupe aux côtés de quatre combattants tirés parmi huit alliés possibles.",
        {"Interrompez les soins, dirigez les contrôles vers les adversaires que vous n’attaquez pas et éliminez les cinq ennemis pour gagner."},
        {
            spell(17843, "Delrissa lance un soin rapide sur un allié blessé."),
            spell(44174, "La rénovation rend progressivement des points de vie à un allié.", normal),
            spell(46192, "La rénovation rend progressivement des points de vie à un allié.", heroic),
            spell(44291, "Un bouclier absorbe des dégâts sur sa cible.", normal),
            spell(46193, "Un bouclier absorbe des dégâts sur sa cible.", heroic),
            spell(46227, "Le médaillon héroïque permet aux adversaires de briser des contrôles.", heroic),
        }),
    encounter("Kael’thas Haut-Soleil", 24664, 22906,
        "Le prince combat au sol avant de renverser la gravité dans sa salle.",
        {
            "Au sol, esquivez les flammes et éliminez le phénix puis son œuf. En héroïque, brisez la barrière pour interrompre l’explosion pyrotechnique.",
            "Dans les airs, évitez les sphères arcaniques. Profitez des retombées pour attaquer le prince quand il est vulnérable.",
        }, {
            spell(44192, "Une colonne de feu vise le sol avant de jaillir."),
            spell(44194, "Kael’thas invoque un phénix qui peut renaître de son œuf."),
            spell(46165, "La barrière héroïque protège la préparation de l’explosion pyrotechnique.", heroic),
            spell(36819, "L’explosion pyrotechnique menace principalement le tank.", heroic),
            spell(44224, "Kael’thas inverse la gravité et les joueurs quittent le sol."),
        }),
}
