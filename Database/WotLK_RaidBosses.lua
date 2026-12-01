-- Identifiants recoupés avec les scripts de rencontres d'AzerothCore pour Wrath.
local journal = DungeonCodex
journal.BossData = journal.BossData or {}
local bosses = journal.BossData

local function spell(id, description, difficulties)
    return { id = id, description = description, difficulties = difficulties }
end

local function encounter(name, npcIDs, description, phases, spells, completion)
    local boss = {
        name = name,
        npcIDs = npcIDs,
        description = description,
        phases = phases,
        spells = spells,
    }
    if completion then
        boss.killNPCIDs = completion.kills
        boss.killSpellIDs = completion.spells
        boss.killSourceSpellIDs = completion.sourceSpells
        boss.optional = completion.optional
    end
    return boss
end

-- Naxxramas
bosses[533] = {
    encounter("Anub'Rekhan", {15956}, "Le nérubien ouvre le quartier des Arachnides.", {
        "Écartez-vous pour limiter le nombre de cibles touchées par l'empalement.",
        "Lorsque l'essaim débute, le tank entraîne Anub'Rekhan le long du mur. Le raid élimine les gardiens et les scarabées.",
    }, {
        spell(28783, "Projette les joueurs situés sur une ligne vers sa cible."),
        spell(28785, "Le nuage suit le boss. Restez hors de sa portée."),
    }),
    encounter("Grande veuve Faerlina", {15953}, "Une prêtresse du Culte des damnés entourée de ses adorateurs.", {
        "Sortez de la pluie de feu et soignez les dégâts de poison.",
        "Gardez des adorateurs pour neutraliser la frénésie. En 25, le contrôle mental permet d'employer leur capacité.",
    }, {
        spell(28794, "Inflige des dégâts de feu dans une zone au sol."),
        spell(28798, "Augmente fortement les dégâts et la vitesse d'attaque de Faerlina."),
        spell(28732, "Le sacrifice d'un adorateur calme la frénésie."),
    }),
    encounter("Maexxna", {15952}, "Une araignée géante tend ses toiles dans le repaire du quartier des Arachnides.", {
        "Libérez les joueurs plaqués contre le mur et éliminez les petites araignées.",
        "Anticipez la toile de groupe avec des soins sur la durée. Préparez des défensifs pour la frénésie finale.",
    }, {
        spell(28622, "Immobilise la cible dans un cocon que le raid peut briser."),
        spell(29484, "Neutralise brièvement le raid."),
        spell(54121, "Réduit les soins reçus et doit être dissipé rapidement sur le tank."),
    }),
    encounter("Noth le Porte-peste", {15954}, "Le nécromancien anime les morts du quartier de la Peste.", {
        "Au sol, le raid contrôle ses guerriers et dissipe la malédiction sans attendre.",
        "Au balcon, Noth devient inaccessible. Gérez les vagues jusqu'à son retour.",
    }, {
        spell(29213, "Maudit des joueurs. À expiration, la malédiction inflige des dégâts aux alliés proches."),
        spell(29237, "Invoque des guerriers à reprendre par les tanks."),
    }),
    encounter("Heigan l'Impur", {15936}, "Le sol de cette salle alterne entre quatre bandes de danger.", {
        "Le tank déplace Heigan entre les bandes sûres pendant que les lanceurs de sorts restent sur l'estrade.",
        "Lorsque Heigan se téléporte sur l'estrade, tout le raid rejoint le sol et suit les éruptions accélérées.",
    }, {
        spell(29310, "Ralentit les incantations des joueurs proches de Heigan."),
        spell(29998, "Infecte les joueurs proches et réduit leurs points de vie maximum."),
        spell(29350, "Rend l'estrade dangereuse pendant la danse."),
    }),
    encounter("Horreb", {16011}, "Cette créature fongique réduit fortement le temps disponible pour soigner.", {
        "Coordonnez les soins sur les courtes fenêtres libérées par l'aura.",
        "Éliminez les spores près des groupes à renforcer en laissant au tank la possibilité de produire de la menace.",
    }, {
        spell(55593, "Empêche presque continuellement les soins. Préparez les incantations pour la fin de l'effet."),
        spell(29234, "Invoque une spore qui renforce les chances de coup critique des joueurs proches à sa mort."),
        spell(29865, "Inflige des dégâts d'Ombre récurrents au raid."),
    }),
    encounter("Instructeur Razuvious", {16061}, "Le maître d'armes du quartier Militaire frappe trop fort pour être encaissé longtemps par un joueur.", {
        "Alternez les doublures contrôlées pour maintenir leur provocation et leur protection. En 10, utilisez les cristaux de la salle.",
        "Le raid protège les contrôleurs et soigne les doublures actives.",
    }, {
        spell(55470, "Coup très puissant qui réduit la défense de la cible."),
        spell(55543, "Cri de dégâts physiques sur le raid."),
        spell(55520, "Le cristal permet de commander une doublure en raid à 10.", {"n10"}),
    }),
    encounter("Gothik le Moissonneur", {16060}, "Gothik envoie ses recrues et leurs esprits de part et d'autre d'une grille.", {
        "Répartissez tanks, soins et dégâts entre les vivants et les morts. Les ennemis tués du côté vivant ressurgissent de l'autre.",
        "Après les vagues, Gothik descend et se téléporte entre les deux camps. Achevez-le avant que les affaiblissements s'accumulent.",
    }, {
        spell(28679, "Réduit progressivement les caractéristiques du raid."),
        spell(29317, "Trait d'Ombre utilisé lorsqu'il rejoint le combat."),
    }),
    encounter("Les quatre cavaliers", {30549,16064,16065,16063}, "Quatre chevaliers de la mort occupent les coins de la salle.", {
        "Placez des joueurs à portée des deux cavaliers du fond dès le début. Gardez les cavaliers avant séparés.",
        "Changez de coin pour laisser retomber les marques. Partagez le météore de Korth'azz et gardez vos distances autour de Zeliek.",
    }, {
        spell(28832, "Une des quatre marques cumulables. Changez de cavalier avant de subir trop de charges."),
        spell(28884, "Le météore répartit ses dégâts entre les joueurs proches de l'impact."),
        spell(28883, "Le sort de Zeliek rebondit de plus en plus fort entre les joueurs proches."),
    }, {kills = {30549,16064,16065,16063}, spells = {59450}}),
    encounter("Le Recousu", {16028}, "Ce colosse met à l'épreuve le débit de soins sur les tanks.", {
        "Maintenez les tanks en tête de la menace et à haut niveau de vie pour encaisser les frappes haineuses.",
        "Planifiez vos défensifs pour sa frénésie en fin de combat.",
    }, {
        spell(28308, "Frappe un joueur de mêlée parmi les cibles haut placées en menace."),
        spell(28131, "Accélère et renforce les attaques du boss en fin de combat."),
    }),
    encounter("Grobbulus", {15931}, "Une abomination qui remplit progressivement sa salle de gaz toxique.", {
        "Déplacez-le sur le bord de la salle avec le raid derrière lui.",
        "Les joueurs injectés déposent leur nuage à l'écart, en dehors du trajet prévu pour le groupe.",
    }, {
        spell(28169, "L'expiration ou la dissipation de l'injection crée un nuage autour de la cible."),
        spell(28157, "Arrose l'avant du boss et fait apparaître des limons sur les joueurs touchés."),
        spell(28240, "Laisse un nuage de poison qui s'étend."),
    }),
    encounter("Gluth", {15932}, "Ce chien de la peste tente de dévorer les zombies qui envahissent la salle.", {
        "Alternez les tanks à cause de la blessure mortelle. Ralentissez et promenez les zombies à distance du boss.",
        "Juste après Décimer, soignez les tanks et détruisez les zombies avant qu'ils atteignent Gluth.",
    }, {
        spell(25646, "Chaque charge réduit les soins reçus par le tank."),
        spell(28374, "Fait chuter les points de vie des joueurs et des zombies."),
    }),
    encounter("Thaddius", {15928,15929,15930}, "Le colosse est alimenté par Feugen et Stalagg.", {
        "Répartissez le raid sur les deux plateformes et tuez les deux gardiens presque simultanément.",
        "Rejoignez Thaddius. Regroupez-vous par polarité et empruntez le trajet convenu quand les charges changent.",
    }, {
        spell(28337, "Échange les tanks entre les deux gardiens sur les plateformes."),
        spell(28089, "Attribue des polarités. Deux joueurs de charges opposées doivent se séparer."),
    }, {kills = {15928}}),
    encounter("Saphiron", {15989}, "Le dragon de givre défend l'accès à la salle de Kel'Thuzad.", {
        "Au sol, sortez des blizzards, dissipez le drain et soignez les dégâts continus de givre.",
        "En vol, repérez les joueurs transformés en blocs de glace et utilisez un bloc comme abri contre le souffle.",
    }, {
        spell(28531, "Aura de dégâts de givre qui touche tout le raid."),
        spell(28542, "Malédiction qui draine la vie et soigne Saphiron."),
        spell(28526, "Enferme une cible dans un bloc de glace qui pourra abriter le raid."),
        spell(28524, "L'explosion de givre punit les joueurs sans abri."),
    }),
    encounter("Kel'Thuzad", {15990}, "Le maître de Naxxramas fait d'abord marcher ses troupes sur le raid.", {
        "Tenez le centre pendant les vagues puis prenez le boss avec le raid dispersé.",
        "Interrompez les traits de givre ciblés. En fin de combat, les tanks prennent aussi les gardiens nérubiens.",
    }, {
        spell(28478, "Un trait de givre puissant, interrompable, visant le tank."),
        spell(27808, "Gèle une cible et ses alliés proches. Soignez immédiatement les joueurs touchés."),
        spell(27810, "La fissure explose si le joueur reste dans sa zone."),
        spell(28410, "Contrôle des joueurs en raid à 25.", {"n25"}),
    }),
}

-- Le sanctum Obsidien
bosses[615] = {
    encounter("Ténébron", {30452}, "Ce drake fait éclore des dragonnets dans le royaume du Crépuscule.", {
        "Évitez le souffle frontal et les fissures. Interceptez les dragonnets à leur sortie.",
        "Le raid peut choisir de laisser Ténébron en vie pour affronter Sartharion avec un drake supplémentaire.",
    }, {
        spell(57570, "Souffle d'Ombre devant le drake."),
        spell(57579, "Quittez la fissure avant son explosion."),
        spell(58035, "Fait apparaître des dragonnets issus de ses œufs."),
    }, {optional = true}),
    encounter("Obscuron", {30451}, "Ce drake entretient sa protection grâce à un acolyte de l'autre côté du portail.", {
        "Séparez-vous du souffle et des fissures. Traversez le portail pour gérer l'acolyte.",
        "S'il rejoint Sartharion, son acolyte peut protéger le boss jusqu'à sa défaite.",
    }, {
        spell(57570, "Souffle d'Ombre devant le drake."),
        spell(57579, "Quittez la fissure avant son explosion."),
        spell(57835, "Protège le drake sous l'effet de son acolyte."),
    }, {optional = true}),
    encounter("Vespéron", {30449}, "Son acolyte rend les attaques des joueurs dangereuses pour eux-mêmes.", {
        "Évitez les zones au sol et confiez le portail à un groupe chargé de l'acolyte.",
        "Devant Sartharion, anticipez la pression supplémentaire sur les points de vie du raid.",
    }, {
        spell(57570, "Souffle d'Ombre devant le drake."),
        spell(57579, "Quittez la fissure avant son explosion."),
        spell(61251, "La présence de Vespéron réduit les points de vie maximum."),
    }, {optional = true}),
    encounter("Sartharion", {28860}, "Le gardien du sanctum Obsidien bénéficie du soutien des drakes laissés en vie.", {
        "Positionnez le dragon sur le côté, évitez l'avant et la queue puis passez dans les ouvertures des murs de lave.",
        "Les drakes épargnés rejoignent le combat successivement. Attribuez les adds et les portails avant le début.",
    }, {
        spell(56908, "Souffle frontal. Le tank l'oriente à l'écart du raid."),
        spell(57494, "Annonce le passage d'un mur de lave. Cherchez une ouverture."),
        spell(61254, "Renforce Sartharion et les drakes présents quand le combat commence."),
    }),
}

-- L'Œil de l'éternité
bosses[616] = {
    encounter("Malygos", {28859}, "Le combat passe de la plateforme du Nexus à un affrontement à dos de drake.", {
        "Au sol, interceptez les étincelles avant qu'elles atteignent Malygos. Profitez de leurs zones de dégâts augmentés.",
        "Au décollage, combattez les seigneurs et scions du Nexus sous les boucliers arcaniques. Utilisez les disques libérés.",
        "Quand la plateforme cède, regroupez les drakes rouges, sortez des champs statiques et protégez le drake ciblé.",
    }, {
        spell(56272, "Souffle frontal d'Arcane. Éloignez le raid de la tête du dragon."),
        spell(56237, "Emporte le groupe dans un vortex. Préparez des soins instantanés."),
        spell(56438, "Le bouclier diminue les dégâts arcaniques reçus à l'intérieur."),
        spell(57430, "Zone dangereuse à quitter à dos de drake."),
    }),
}

-- Le caveau d'Archavon
bosses[624] = {
    encounter("Archavon le Gardien des pierres", {31125}, "Un gardien de pierre qui bondit hors de sa position.", {
        "Restez espacés, sortez des nuages au sol et prévoyez un deuxième tank pour reprendre Archavon après son empoignade.",
    }, {
        spell(58960, "Bondit vers une cible et crée une zone poussiéreuse."),
        spell(58666, "Immobilise le tank saisi pendant que le second reprend le boss."),
    }),
    encounter("Emalon le Guetteur d'orage", {33993}, "Les serviteurs d'Emalon deviennent explosifs lorsqu'ils accumulent des charges.", {
        "Séparez le gardien de ses serviteurs. Dès qu'un serviteur est surchargé, concentrez les dégâts dessus.",
        "Écartez-vous les uns des autres et de la nova centrée sur Emalon.",
    }, {
        spell(64217, "Charge un serviteur. Éliminez-le avant qu'il explose."),
        spell(64216, "Nova d'éclairs autour du gardien."),
    }),
    encounter("Koralon le Veilleur des flammes", {35013}, "Ce gardien de feu devient plus dangereux au fil du combat.", {
        "Les deux tanks restent côte à côte pour partager les coups météoriques. Le raid évite les braises et soigne le souffle.",
    }, {
        spell(66725, "Les coups météoriques se partagent entre les tanks proches."),
        spell(66681, "Crée des braises persistantes près de sa cible."),
        spell(68168, "Augmente les dégâts du veilleur avec le temps."),
    }),
    encounter("Toravon la Sentinelle de glace", {38433}, "Un gardien qui couvre la salle de glace et invoque des orbes.", {
        "Alternez les tanks pour faire tomber leurs charges. Tuez les orbes dès leur apparition et gardez des soins pour le voile blanc.",
    }, {
        spell(71993, "Ses attaques appliquent un affaiblissement de givre cumulable au tank."),
        spell(72091, "Invoque un orbe gelé dangereux à courte distance."),
        spell(72034, "Blesse le raid et augmente les dégâts de givre subis."),
    }),
}

-- Ulduar. Les modes difficiles s'activent dans la rencontre.
bosses[603] = {
    encounter("Léviathan des flammes", {33113}, "Un char de siège que le raid affronte à bord des véhicules de l'entrée.", {
        "Les véhicules poursuivis gardent leurs distances. Interrompez les jets de flammes et ravitaillez les démolisseurs en pyrite.",
        "Détruisez les tourelles et surchargez les circuits pour profiter de l'arrêt. Laisser des tours actives ajoute des dangers.",
    }, {
        spell(62374, "Désigne le véhicule poursuivi. Le conducteur doit s'éloigner."),
        spell(62396, "Jet de flammes à interrompre depuis un engin de siège."),
        spell(62475, "L'arrêt des systèmes immobilise le Léviathan et le rend plus vulnérable."),
    }),
    encounter("Ignis le maître de la Fournaise", {33118}, "Le maître de la forge anime des assemblages de fer.", {
        "Maintenez les assemblages dans une zone brûlante, refroidissez-les dans l'eau, puis brisez-les.",
        "Les lanceurs de sorts marquent une pause pendant les jets. Les soigneurs surveillent la cible de la marmite.",
    }, {
        spell(62680, "Interrompt les joueurs pris en train d'incanter."),
        spell(62546, "Brûle le sol devant Ignis. La zone peut chauffer les assemblages."),
        spell(62717, "Enferme un joueur dans la marmite. La cible a besoin de soins."),
    }),
    encounter("Tranchécaille", {33186}, "Une proto-drake de fer qu'il faut ramener au sol à l'aide de harpons.", {
        "Protégez les équipes au sol et sortez des flammes jusqu'à la réparation des harpons.",
        "Tirez les harpons et profitez du temps au sol. À mi-vie, tankez Tranchécaille au sol et changez de tank lorsque l'armure fond.",
    }, {
        spell(63236, "La flamme laisse une zone dangereuse au sol."),
        spell(64821, "Réduit progressivement l'armure et la mobilité du tank."),
    }),
    encounter("Déconstructeur XT-002", {33293}, "L'automate expose son cœur et lance des vagues de robots.", {
        "Éloignez les joueurs ciblés par les bombes et préparez des soins pour le martèlement.",
        "Quand le cœur sort, empêchez les robots de réparation d'atteindre XT. Détruire le cœur déclenche le mode difficile.",
    }, {
        spell(62776, "Martèlement qui inflige des dégâts périodiques au raid."),
        spell(63018, "Inflige des dégâts autour du joueur ciblé : éloignez-vous du groupe."),
        spell(63024, "La cible doit s'isoler avant la détonation."),
        spell(65737, "Détruire le cœur répare et renforce le déconstructeur."),
    }),
    encounter("L'assemblée du Fer", {32867,32927,32857}, "Brise-acier, Molgeim et Brundir se renforcent à chaque mort au sein du conseil.", {
        "Décidez de l'ordre des éliminations avant le combat et séparez les trois adversaires.",
        "Sortez les boss de la rune de puissance. Laisser Brise-acier pour la fin déclenche le mode difficile.",
    }, {
        spell(61903, "Frappe le tank et laisse un effet de Nature à dissiper."),
        spell(61973, "Renforce celui qui se tient dans la rune. Déplacez le boss pour que le raid puisse l'utiliser."),
        spell(61869, "Explosion de proximité autour de Brundir. Éloignez-vous pendant l'incantation."),
    }, {kills = {32867,32927,32857}, spells = {65195}}),
    encounter("Kologarn", {32930}, "Le géant barre le passage et se bat avec deux bras ciblables.", {
        "Frappez le bras droit pour libérer les joueurs saisis et reprenez les débris quand un bras est détruit.",
        "Écartez les rayons du groupe. Gardez un tank au contact et alternez selon les charges du choc.",
    }, {
        spell(62166, "La main droite saisit des joueurs. Infligez assez de dégâts au bras pour les dégager."),
        spell(63347, "Le rayon suit un joueur. Entraînez-le dans une zone dégagée."),
        spell(63356, "Attaque de tank qui réduit l'armure."),
    }),
    encounter("Auriaya", {33515}, "La gardienne patrouille avec des sentinelles félines.", {
        "Prévoyez l'engagement des sentinelles pour amortir leurs bonds. Rassemblez le raid devant Auriaya lors du cri sonique.",
        "Contrôlez les peurs et écartez-vous des zones laissées par le défenseur farouche.",
    }, {
        spell(64386, "Effraie le raid. Anticipez cette peur pour pouvoir interrompre le sort qui suit."),
        spell(64389, "Souffle croissant qui peut être interrompu."),
        spell(64422, "Partage les dégâts du cri entre les joueurs devant elle."),
    }),
    encounter("Hodir", {32845}, "Le gardien impose une lutte contre le froid autour de ses alliés congelés.", {
        "Libérez les PNJ qui aident le raid, restez mobiles ou sous l'effet de leur feu, et utilisez les zones bénéfiques.",
        "Repérez les congères formées par les gros glaçons et montez dessus avant le gel. Terminez vite pour conserver le coffre rare.",
    }, {
        spell(62039, "Le froid s'accumule à l'arrêt. Bougez ou utilisez un feu de camp."),
        spell(61968, "Gèle les joueurs qui n'ont pas rejoint une congère à temps."),
        spell(62478, "Augmente fortement les dégâts de givre pendant une courte période."),
    }, {kills = {}, spells = {64899}, sourceSpells = {62940}}),
    encounter("Thorim", {32865}, "Une équipe tient l'arène pendant qu'une autre traverse le couloir vers Thorim.", {
        "Répartissez tanks, soins et dégâts entre l'arène et le couloir. Battre le chronomètre permet à Sif de rester dans le combat.",
        "Quand Thorim rejoint l'arène, espacez-vous, changez de tank après sa frappe de déséquilibre et évitez les arcs de foudre.",
    }, {
        spell(62131, "La chaîne d'éclairs rebondit de plus en plus fort entre les joueurs proches."),
        spell(62130, "Réduit la défense du tank touché et impose un échange."),
        spell(62466, "Évitez le secteur situé entre la source électrique et Thorim."),
    }, {kills = {}, spells = {64985}, sourceSpells = {62940}}),
    encounter("Freya", {32906}, "Des vagues de plantes protègent la gardienne tant que son lien avec la nature reste actif.", {
        "Tuez rapidement les arbres bénéfiques. Gérez les trois types de vagues, notamment le trio à achever presque simultanément.",
        "Quand Freya devient vulnérable, sortez des bombes de nature. Les anciens laissés en vie renforcent la rencontre.",
    }, {
        spell(62519, "Augmente massivement les soins de Freya. Les vagues vaincues retirent des charges."),
        spell(62623, "Rayon solaire qui blesse aussi les joueurs proches de la cible."),
        spell(64587, "Dégâts de l'explosion d'une bombe de nature. Quittez la zone à temps."),
    }, {kills = {}, spells = {65074,62950,62952,62953,62954,62955,62956,62957,62958}, sourceSpells = {62940}}),
    encounter("Mimiron", {33432,33350,33651,33670}, "L'inventeur teste trois machines avant de les assembler.", {
        "Contre le char, évitez les mines et reculez au début de l'explosion de proximité.",
        "Contre le VX-001, contournez le laser et sortez des cibles de roquettes.",
        "Contre l'unité aérienne, tuez les robots d'assaut et utilisez leur noyau magnétique pour la faire descendre.",
        "À l'assemblage, répartissez les dégâts pour neutraliser simultanément les trois sections. Le bouton rouge active le mode difficile.",
    }, {
        spell(62997, "Le souffle de plasma inflige de très lourds dégâts au tank."),
        spell(63631, "Explosion autour du char. Les joueurs au contact doivent s'écarter."),
        spell(64436, "Le noyau magnétique immobilise l'unité aérienne près du sol."),
        spell(63041, "La roquette frappe une zone signalée au sol."),
    }, {kills = {}, sourceSpells = {64393,62940}}),
    encounter("Général Vezax", {33271}, "Son aura modifie la régénération du mana pendant tout le combat.", {
        "Interrompez les flammes et écartez le joueur marqué. Les lanceurs de sorts peuvent profiter des zones laissées par les projectiles d'Ombre.",
        "Utilisez les vapeurs de saronite avec prudence. Les laisser intactes fait apparaître l'animus du mode difficile.",
    }, {
        spell(62692, "Bloque la plupart des formes de régénération de mana."),
        spell(62661, "Sort de zone à interrompre pour protéger le raid et l'armure des tanks."),
        spell(63276, "La cible marquée doit s'éloigner pour éviter que le boss ne se soigne."),
        spell(62660, "Projectile à esquiver. Sa zone résiduelle change le coût des sorts et leur efficacité."),
    }),
    encounter("Yogg-Saron", {33288,33134,33890}, "Le Dieu très ancien se défend par des visions, des tentacules et l'érosion de la santé mentale.", {
        "Évitez les nuages et tuez les gardiens près de Sara.",
        "Débarrassez la salle des tentacules. Le groupe des portails termine sa vision et attaque le cerveau avant de ressortir.",
        "Attaquez Yogg-Saron, détournez le regard lors de son incantation et gérez les gardiens immortels. Choisir moins de gardiens alliés augmente la difficulté.",
    }, {
        spell(63050, "À zéro santé mentale, le joueur perd le contrôle de son personnage."),
        spell(64059, "La vision doit être quittée avant la fin de l'incantation."),
        spell(64163, "Détournez le regard de Yogg-Saron pour préserver votre santé mentale."),
    }, {kills = {33288}}),
    encounter("Algalon l'Observateur", {32871}, "L'Observateur attaque rapidement et fait apparaître des étoiles qui s'effondrent.", {
        "Alternez les tanks avant trop de frappes phasiques. Échelonnez la destruction des étoiles et soignez leurs explosions.",
        "Entrez dans un trou noir pendant le Big Bang, en laissant dehors un joueur capable d'encaisser l'impact.",
        "En fin de combat, les nouveaux trous noirs font apparaître de la matière noire à contrôler.",
    }, {
        spell(64412, "Une accumulation de frappes expédie le tank dans une autre phase."),
        spell(62301, "Éloignez-vous du point d'impact cosmique."),
        spell(64443, "Les trous noirs servent d'abri contre cette attaque."),
    }, {kills = {}, spells = {65184}, optional = true}),
}

-- L'épreuve du croisé
bosses[649] = {
    encounter("Les bêtes du Norfendre", {34797,34796,34799,35144}, "Trois vagues successives opposent le raid aux bêtes du colisée.", {
        "Gormok : échangez de tank à cause des empalements et délogez les Frigbolds.",
        "Gueule-d'acide et Écaille-d'effroi : le porteur de bile passe près des joueurs empoisonnés pour neutraliser leur paralysie.",
        "Glace-hurlante : quittez la trajectoire de sa charge puis profitez de son étourdissement contre le mur.",
    }, {
        spell(66331, "Le saignement de Gormok se cumule sur son tank."),
        spell(66901, "Le poison de Gueule-d'acide ralentit progressivement jusqu'à la paralysie."),
        spell(66902, "La bile brûlante permet de neutraliser le poison paralysant sur un allié proche."),
        spell(66683, "Projette le raid contre le mur avant une charge en ligne droite."),
    }, {kills = {34797}}),
    encounter("Seigneur Jaraxxus", {34780}, "L'érédar invoque des démons et gagne une puissance magique dissipable.", {
        "Interrompez les boules de feu et dissipez ou volez sa puissance du Néant. Isolez les traînées de flammes.",
        "Soignez les cibles d'Incinérer la chair. En héroïque, détruisez rapidement les portails et les volcans qui produisent les renforts.",
    }, {
        spell(66532, "Boule de feu à interrompre. L'effet persistant peut être dissipé."),
        spell(66228, "Augmente les dégâts magiques de Jaraxxus. Retirez-lui cet effet."),
        spell(66237, "Absorbe un volume de soins. Soignez la cible avant que le raid soit touché."),
        spell(66197, "La cible laisse des flammes derrière elle. Éloignez-la du groupe."),
    }),
    encounter("Champions de faction", {
        34461,34460,34469,34467,34468,34465,34471,34466,34473,34472,34463,34470,34474,34475,
        34458,34451,34459,34448,34449,34445,34456,34447,34441,34454,34455,34444,34450,34453,
    }, "Les champions de la faction adverse alternent leurs cibles et utilisent des compétences de classes.", {
        "Désignez une cible prioritaire et coordonnez contrôles, interruptions et dissipations sur les soigneurs.",
        "Protégez les joueurs ciblés par les mêlées. Adaptez les contrôles à la composition adverse et aux rendements décroissants.",
    }, {
        spell(65547, "En héroïque, les champions peuvent se libérer d'un contrôle.", {"h10", "h25"}),
        spell(66093, "Le druide soigneur applique ce soin périodique lorsqu'il fait partie du groupe adverse."),
        spell(66054, "Le chaman soigneur peut neutraliser brièvement un joueur."),
    }, {kills = {}, spells = {68184}}),
    encounter("Jumelles val'kyr", {34496,34497}, "Les deux val'kyr partagent leurs points de vie et opposent les essences claire et sombre.", {
        "Choisissez votre essence et interceptez les orbes de même couleur. Le raid se répartit autour des jumelles.",
        "Adoptez l'essence du vortex annoncé. Lors du pacte, brisez le bouclier de la sœur qui incante et interrompez son soin.",
    }, {
        spell(65686, "L'essence claire protège des dégâts clairs et permet d'absorber les orbes clairs."),
        spell(65684, "L'essence sombre protège des dégâts sombres et permet d'absorber les orbes sombres."),
        spell(66046, "Le vortex de lumière exige l'essence claire."),
        spell(65875, "Soin à interrompre après destruction du bouclier de la jumelle sombre."),
    }, {kills = {34496,34497}}),
    encounter("Anub'arak", {34564}, "Le roi-traître alterne entre la surface et les galeries sous la glace.", {
        "Abattez des orbes pour créer du gel permanent. Placez les fouisseurs dessus pour empêcher leur enfouissement.",
        "Quand Anub'arak plonge, conduisez ses pointes vers le gel et éliminez les scarabées.",
        "En fin de combat, gardez le raid bas en vie tout en soignant fortement les tanks et les cibles du froid pénétrant.",
    }, {
        spell(66013, "Inflige d'importants dégâts périodiques aux cibles choisies."),
        spell(65919, "Les pointes poursuivent leur cible et sont stoppées par le gel permanent."),
        spell(66118, "Draine une part des points de vie actuels du raid et soigne Anub'arak."),
    }),
}

-- Le repaire d'Onyxia
bosses[249] = {
    encounter("Onyxia", {10184}, "La dragonne alterne entre combat au sol et attaques aériennes.", {
        "Au sol, placez Onyxia dos au raid et évitez sa queue. Ne reculez pas dans les galeries d'œufs.",
        "En vol, gérez les dragonnets et les gardes. Repérez la direction de son souffle profond et quittez sa trajectoire.",
        "Quand elle se repose, reprenez le placement initial. Anticipez les peurs et les éruptions des fissures.",
    }, {
        spell(18435, "Souffle de flammes frontal pendant le combat au sol."),
        spell(17086, "Une variante du souffle profond qui traverse la salle en ligne droite."),
        spell(18431, "Effraie le raid et accompagne les éruptions du sol."),
    }),
}

-- La citadelle de la Couronne de glace
bosses[631] = {
    encounter("Seigneur Gargamoelle", {36612}, "Le gardien de la citadelle empale ses cibles et balaie la salle.", {
        "Tenez les tanks proches les uns des autres pour partager le coup frontal. Libérez les joueurs empalés et esquivez les lignes de flammes.",
        "À la tempête, éloignez-vous du boss et de ses flammes. Regroupez ensuite les tanks avant la reprise des attaques frontales.",
    }, {
        spell(69055, "Partage les lourds dégâts du coup entre les cibles devant le boss."),
        spell(69057, "Invoque des pointes à détruire pour libérer les joueurs."),
        spell(69146, "Inflige des dégâts de givre aux joueurs qui restent dans les lignes de flammes."),
        spell(69076, "La tempête fait plus de dégâts aux joueurs proches de Gargamoelle."),
    }),
    encounter("Dame Murmemort", {36855}, "La liche se protège derrière une réserve de mana et appelle des sectateurs.", {
        "Éliminez les vagues et adaptez vos dégâts aux renforts réanimés. Drainez la barrière entre les vagues.",
        "Une fois la protection brisée, interrompez les traits de givre, évitez les esprits et alternez les tanks.",
    }, {
        spell(70842, "Consomme du mana pour réparer les dégâts subis."),
        spell(71420, "Trait de givre puissant à interrompre."),
        spell(71204, "Réduit la menace produite par le tank touché."),
        spell(71289, "Soumet des joueurs au contrôle de Murmemort.", {"n25", "h10", "h25"}),
    }),
    encounter("Bataille des canonnières", {36948,36939,37540,37215,37116,37117}, "Les équipages de la Horde et de l'Alliance s'affrontent à bord de leurs navires.", {
        "Utilisez les canons pour endommager le navire adverse. Sur votre pont, éliminez les soldats qui viennent à l'abordage.",
        "Si le mage ennemi gèle les canons, traversez avec les fusées pour l'éliminer. Revenez avant que le commandant adverse soit trop renforcé.",
    }, {
        spell(69705, "Le mage ennemi gèle les canons jusqu'à sa défaite."),
        spell(69637, "Le commandant ennemi gagne des charges à mesure qu'il attaque."),
        spell(69660, "Les défenseurs bombardent le navire s'il n'est pas protégé."),
    }, {kills = {}, spells = {72959}}),
    encounter("Porte-mort Saurcroc", {37813}, "Le chevalier de la mort puise sa puissance dans les coups portés au raid.", {
        "Écartez les joueurs à distance. Ralentissez et abattez les bêtes de sang avant qu'elles frappent.",
        "Provoquez à chaque rune de sang et attribuez des soins aux joueurs marqués à mesure qu'ils se multiplient.",
    }, {
        spell(72172, "Invoque des bêtes que les joueurs à distance doivent contrôler."),
        spell(72410, "Changez de tank lorsque la rune s'applique."),
        spell(72380, "La nova inflige des dégâts autour d'un joueur. Espacez les personnages à distance."),
        spell(72769, "En héroïque, les bêtes de sang ralentissent les joueurs proches et frappent plus fort.", {"h10", "h25"}),
        spell(72293, "Le joueur marqué reçoit des dégâts quand Saurcroc frappe sa cible principale."),
    }),
    encounter("Pulentraille", {36626}, "Le gaz de la salle se concentre dans Pulentraille à chacune de ses inhalations.", {
        "Répartissez des joueurs à distance et rendez les spores accessibles à tout le monde.",
        "Après plusieurs inhalations, encaissez l'explosion grâce aux charges obtenues auprès des spores. Échangez les tanks avant l'explosion gastrique.",
    }, {
        spell(69278, "La spore touche les joueurs proches et leur confère une protection contre le chancre."),
        spell(69195, "Libère le chancre accumulé et inflige des dégâts massifs au raid."),
        spell(72219, "Empile un affaiblissement qui finit par faire exploser le tank."),
    }),
    encounter("Trognepus", {36627}, "Les infections du boss donnent naissance à des limons qui fusionnent entre eux.", {
        "Sortez du jet frontal et surveillez les zones inondées. Les joueurs infectés déposent leur limon près du tank chargé de les rassembler.",
        "Une fusion trop importante provoque une explosion : attendez que les projectiles soient lancés puis quittez leurs points d'impact.",
    }, {
        spell(69508, "Jet de gelée en cône à esquiver."),
        spell(69674, "Fait apparaître un petit limon lorsque l'affaiblissement prend fin."),
        spell(69839, "Le grand limon projette sa gelée vers les positions des joueurs."),
    }),
    encounter("Professeur Putricide", {36678}, "Un joueur peut piloter une abomination pendant les premières phases de ce combat.", {
        "Faites absorber les flaques par l'abomination et ralentissez les renforts. Partagez l'impact du limon vert et éloignez le nuage orange.",
        "En deuxième phase, surveillez les bombes au pied du boss et les projectiles vers les joueurs à distance.",
        "En dernière phase, alternez les tanks pour répartir la peste mutée et libérez l'espace en déplaçant Putricide.",
    }, {
        spell(70351, "L'expérience instable produit un limon ou un nuage de gaz."),
        spell(70852, "Esquivez le projectile de gelée et son point d'arrivée."),
        spell(72451, "Peste cumulative sur les tanks pendant la dernière phase."),
        spell(70911, "En héroïque, transmettez la peste avant que ses dégâts deviennent trop élevés.", {"h10", "h25"}),
    }),
    encounter("Conseil des princes de sang", {37970,37972,37973}, "L'invocation de sang désigne lequel des trois princes peut perdre des points de vie.", {
        "Suivez le prince actif. Le tank de Keleseth rassemble les noyaux sombres pour encaisser les lances d'Ombre.",
        "Maintenez les bombes cinétiques en l'air. Espacez-vous avant un vortex renforcé et réduisez la puissance du projectile de feu renforcé en passant près de sa trajectoire.",
    }, {
        spell(71815, "Lance d'Ombre renforcée qui exige la protection des noyaux."),
        spell(72039, "Vortex renforcé : éloignez-vous des autres joueurs."),
        spell(72053, "Invoque une bombe cinétique. Frappez-la avant qu'elle touche le sol."),
    }, {kills = {37970,37972,37973}}),
    encounter("Reine de sang Lana'thel", {37955}, "Les joueurs mordus doivent transmettre leur état vampirique au fil du combat.", {
        "Gardez les tanks ensemble, écartez-vous des autres joueurs et réunissez-vous brièvement si un pacte vous lie.",
        "Planifiez à l'avance l'ordre des morsures. Lorsqu'elle décolle, espacez le raid et anticipez la peur.",
    }, {
        spell(71726, "Mord une cible et lui transmet l'essence vampirique."),
        spell(70877, "La soif exige une nouvelle morsure avant de perdre le contrôle du personnage."),
        spell(71340, "Les joueurs liés doivent se rejoindre pour faire cesser les dégâts."),
        spell(71264, "Dépose des ombres le long du trajet de la cible. Éloignez-vous du raid."),
    }),
    encounter("Valithria Marcherêve", {36789}, "La dragonne doit être ramenée à sa vie maximale pendant que le raid repousse les vagues.", {
        "Éliminez en priorité les squelettes flamboyants et les suppresseurs. Répartissez les renforts entre les tanks.",
        "Attribuez les portails aux soigneurs qui doivent accumuler les charges des nuages. À pleine vie, Valithria met fin au combat.",
    }, {
        spell(71305, "Ouvre un passage vers les nuages du rêve.", {"n10", "n25"}),
        spell(70873, "Augmente les soins et rend du mana à chaque charge.", {"n10", "n25"}),
        spell(71941, "Les nuages héroïques renforcent les soigneurs tout en leur infligeant des dégâts.", {"h10", "h25"}),
    }, {kills = {}, spells = {72706,71189}}),
    encounter("Sindragosa", {36853}, "La reine des couvegivres alterne les phases au sol et les assauts aériens.", {
        "Au sol, surveillez les charges de magie et courez hors de portée après l'attraction.",
        "En vol, espacez les cibles des tombeaux de glace. Utilisez les tombeaux pour vous abriter des bombes avant de les briser.",
        "En fin de combat, les tombeaux permettent de laisser retomber les charges du buffet mystique. Alternez les tanks.",
    }, {
        spell(69762, "Les incantations du joueur affecté accumulent une instabilité qui explose."),
        spell(70123, "Après l'attraction, inflige des dégâts de givre élevés près de Sindragosa."),
        spell(70126, "La cible du guide de givre deviendra un tombeau de glace."),
        spell(70128, "Augmente les dégâts magiques reçus. Interrompez la ligne de vue derrière un tombeau."),
    }),
    encounter("Le roi-liche", {36597}, "Arthas met le raid à l'épreuve sur la plateforme du Trône de glace.", {
        "Conduisez la peste nécrotique près des horreurs et dissipez-la là pour qu'elle s'y propage. Lors des transitions, rejoignez le bord et interceptez les sphères.",
        "Sur la plateforme réduite, contrôlez les val'kyr avant qu'elles emportent leurs cibles. Déposez Profanation loin des joueurs.",
        "En dernière phase, gérez les esprits vils et le passage dans Deuillegivre. Écartez-vous des zones de Profanation jusqu'à la scène de conclusion.",
    }, {
        spell(70337, "La peste saute vers une unité proche quand elle expire ou qu'elle est dissipée."),
        spell(70541, "Soignez les joueurs infestés au-dessus de 90 % de vie pour dissiper l'effet."),
        spell(73539, "En héroïque, écartez-vous des pièges d'ombre qui peuvent vous projeter hors de la plateforme.", {"h10", "h25"}),
        spell(68981, "Le froid du centre de la plateforme oblige à rejoindre le bord durant la transition."),
        spell(72762, "Effet au sol qui s'étend quand il touche un joueur."),
        spell(69037, "Invoque une val'kyr qui saisit un joueur et tente de le lâcher dans le vide.", {"n10", "h10"}),
        spell(74361, "Invoque des val'kyr qui emmènent des joueurs vers le bord.", {"n25", "h25"}),
        spell(69409, "Le tank subit une frappe d'ombre retardée et le roi-liche accélère ses attaques. Prévoyez un échange ou un défensif."),
        spell(70498, "Invoque des esprits qui plongent vers le raid."),
    }),
}

-- Le sanctum Rubis
bosses[724] = {
    encounter("Baltharus l'Enfant de la guerre", {39751}, "Ce commandant crée des copies qui demandent un tank dédié.", {
        "Écartez les cibles de la marque des autres joueurs et reprenez chaque copie avant qu'elle frappe le raid.",
    }, {
        spell(74502, "La cible marquée peut affaiblir des joueurs trop proches et renforcer Baltharus."),
        spell(74511, "Crée une copie à contenir pendant que le raid achève Baltharus."),
    }),
    encounter("Saviana Ragefeu", {39747}, "Saviana se bat au sol et désigne des cibles pendant ses envols.", {
        "Dissipez sa rage si vous le pouvez. Au décollage, les joueurs marqués s'écartent pour isoler leur conflagration.",
    }, {
        spell(74403, "Souffle de flammes dans un cône devant Saviana."),
        spell(74453, "Désigne les joueurs que la conflagration frappera."),
        spell(74452, "Fait brûler la cible et menace ses alliés proches."),
    }),
    encounter("Général Zarithrian", {39746}, "Le général affaiblit l'armure des tanks et appelle des lance-flammes.", {
        "Alternez les tanks à cause de l'armure fendue, reprenez les renforts et interrompez leurs sorts de zone.",
    }, {
        spell(74367, "Réduit l'armure du tank et se cumule."),
        spell(74384, "Peur de zone à anticiper, en particulier pour les tanks."),
        spell(74392, "Nova des renforts, à interrompre."),
    }),
    encounter("Halion", {39863,40142}, "Le combat final se déroule entre le royaume physique et le royaume du Crépuscule.", {
        "Dans le monde physique, éloignez les marques du raid avant leur dissipation et sortez des traînées de météore.",
        "Dans le Crépuscule, restez à l'écart de la ligne qui tourne entre les orbes et isolez les marques.",
        "En phase finale, répartissez les joueurs entre les deux royaumes et ajustez les dégâts pour équilibrer la corporéalité.",
    }, {
        spell(74562, "Dissipez la marque à l'écart : elle laisse une zone de combustion."),
        spell(74637, "Un météore frappe le sol puis propage des lignes de feu."),
        spell(74792, "La marque dissipée crée une zone dans le Crépuscule."),
        spell(74768, "Rayon mortel entre les orbes. Tournez au même rythme que lui."),
    }),
}
