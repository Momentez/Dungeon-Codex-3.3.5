-- Rencontres des donjons de Wrath of the Lich King, client 3.3.5a.
-- Identifiants vérifiés dans les scripts et tables de référence d’AzerothCore.
-- Les descriptions et conseils tactiques sont rédigés pour ce journal.
DungeonCodex.BossData = DungeonCodex.BossData or {}
local bosses = DungeonCodex.BossData

-- Donjon d’Utgarde
bosses[574] = {
    {
        name = "Prince Keleseth",
        npcIDs = {23953},
        displayID = 25338,
        description = "Le prince san’layn attaque à distance et relève des squelettes qui gênent la progression du groupe.",
        phases = {
            "Maintenez les squelettes près du tank et brisez les tombes pour libérer les joueurs prisonniers.",
        },
        spells = {
            {id = 42672, description = "Un tombeau de givre emprisonne un joueur. Détruisez le bloc pour le libérer."},
            {id = 43667, description = "Un projectile d’ombre frappe la cible principale.", difficulties = {"n5"}},
            {id = 59389, description = "Un projectile d’ombre frappe la cible principale.", difficulties = {"h5"}},
        },
    },
    {
        name = "Skarvald et Dalronn",
        npcIDs = {24200, 24201},
        displayID = 22194,
        description = "Un guerrier vrykul et un lanceur de sorts combattent ensemble.",
        phases = {
            "Rapprochez leurs points de vie : le premier vaincu revient sous forme de fantôme et continue d’attaquer jusqu’à la défaite du second.",
        },
        spells = {
            {id = 43651, description = "Skarvald charge une cible à distance."},
            {id = 43649, description = "Dalronn lance des traits d’ombre. Interrompez-les si possible.", difficulties = {"n5"}},
            {id = 59575, description = "Dalronn lance des traits d’ombre. Interrompez-les si possible.", difficulties = {"h5"}},
            {id = 48612, description = "Dalronn revient sous forme spectrale s’il tombe le premier."},
        },
        killNPCIDs = {24200, 24201},
    },
    {
        name = "Ingvar le Pilleur",
        npcIDs = {23954, 23980},
        displayID = 21953,
        description = "Le chef vrykul reprend le combat sous forme de mort-vivant après sa première chute.",
        phases = {
            "Vivant : orientez ses attaques frontales hors du groupe et arrêtez les incantations avant son rugissement.",
            "Réanimé : reprenez l’aggro et esquivez la hache qu’il lance dans la salle.",
        },
        spells = {
            {id = 42669, description = "Un coup frontal puissant, à éviter même près du tank.", difficulties = {"n5"}},
            {id = 59706, description = "Un coup frontal puissant, à éviter même près du tank.", difficulties = {"h5"}},
            {id = 42708, description = "Le rugissement interrompt les incantations en cours.", difficulties = {"n5"}},
            {id = 59708, description = "Le rugissement interrompt les incantations en cours.", difficulties = {"h5"}},
            {id = 42729, description = "Le rugissement du mort-vivant interrompt les incantations et augmente les dégâts d’ombre subis."},
            {id = 42730, description = "Soigner la cible de la frappe inflige des dégâts d’ombre au soigneur."},
            {id = 42723, description = "La version réanimée de son attaque frontale inflige des dégâts d’ombre.", difficulties = {"n5"}},
            {id = 59709, description = "La version réanimée de son attaque frontale inflige des dégâts d’ombre.", difficulties = {"h5"}},
            {id = 42749, description = "La hache lancée inflige des dégâts près de son point d’arrivée."},
        },
    },
}

-- Le Nexus
bosses[576] = {
    {
        name = "Commandant Rudebarbe / Kolurg",
        npcIDs = {26796, 26798},
        displayID = 24366,
        description = "Le Nexus abrite un commandant de la faction adverse, accompagné de soldats.",
        phases = {
            "Maîtrisez les renforts, reculez dès le tourbillon et évitez d’attirer les autres groupes si vous êtes apeuré.",
        },
        spells = {
            {id = 38618, description = "Le commandant tourbillonne au corps à corps."},
            {id = 19134, description = "Un cri apeure les personnages proches."},
            {id = 60067, description = "Il charge une cible éloignée."},
        },
        difficulties = {"h5"},
        optional = true,
    },
    {
        name = "Grand magus Telestra",
        npcIDs = {26731},
        displayID = 24066,
        description = "Une magicienne du vol bleu capable de se diviser en trois doubles élémentaires.",
        phases = {
            "Combat direct : répartissez-vous pour limiter les dégâts de zone.",
            "Dédoublement : contrôlez les doubles, interrompez-les et éliminez-les. En héroïque, elle se dédouble une deuxième fois.",
        },
        spells = {
            {id = 47756, description = "Un puits retient et projette le groupe."},
            {id = 47772, description = "La nova de givre immobilise ses cibles.", difficulties = {"n5"}},
            {id = 56935, description = "La nova de givre immobilise ses cibles.", difficulties = {"h5"}},
            {id = 47773, description = "Une bombe de feu éclate près d’un joueur.", difficulties = {"n5"}},
            {id = 56934, description = "Une bombe de feu éclate près d’un joueur.", difficulties = {"h5"}},
        },
    },
    {
        name = "Anomalus",
        npcIDs = {26763},
        displayID = 26259,
        description = "Cette anomalie arcanique ouvre des failles qui menacent le groupe.",
        phases = {
            "Quand le bouclier apparaît, cessez de frapper Anomalus et détruisez la faille chargée pour reprendre le combat.",
        },
        spells = {
            {id = 47743, description = "Ouvre une faille chaotique."},
            {id = 47748, description = "Le bouclier protège le boss pendant qu’il charge la faille."},
            {id = 47751, description = "Une étincelle arcanique frappe une cible.", difficulties = {"n5"}},
            {id = 57062, description = "Une étincelle arcanique frappe une cible.", difficulties = {"h5"}},
        },
    },
    {
        name = "Ormorok le Sculpte-arbre",
        npcIDs = {26794},
        displayID = 26298,
        description = "Ce géant fait jaillir des rangées de cristaux et renvoie la magie.",
        phases = {
            "Écartez-vous des lignes de cristaux et suspendez vos sorts offensifs pendant le renvoi.",
            "En héroïque, débarrassez rapidement le groupe du flagellant cristallin.",
        },
        spells = {
            {id = 47958, description = "Des lignes de pointes partent du boss et se soulèvent après un délai.", difficulties = {"n5"}},
            {id = 57082, description = "Des lignes de pointes partent du boss et se soulèvent après un délai.", difficulties = {"h5"}},
            {id = 47981, description = "Renvoie les sorts offensifs suivants."},
            {id = 61564, description = "Invoque un flagellant qui peut immobiliser un joueur.", difficulties = {"h5"}},
        },
    },
    {
        name = "Keristrasza",
        npcIDs = {26723},
        displayID = 24307,
        description = "Un dragon rouge emprisonné dans la glace. Activez les orbes alentour pour l’affronter.",
        phases = {
            "Le tank garde sa tête loin du groupe. Placez-vous sur les flancs et bougez régulièrement pour dissiper le froid.",
        },
        spells = {
            {id = 48094, description = "Le froid s’accumule tant que vous restez immobile."},
            {id = 48096, description = "Un souffle frontal inflige des dégâts et laisse un effet de froid.", difficulties = {"n5"}},
            {id = 57091, description = "Un souffle frontal inflige des dégâts et laisse un effet de froid.", difficulties = {"h5"}},
            {id = 50155, description = "Un coup de queue frappe les personnages derrière le dragon."},
            {id = 48179, description = "Le groupe est emprisonné dans les cristaux. Dissipez les entraves pour reprendre le mouvement.", difficulties = {"h5"}},
        },
    },
}

-- Azjol-Nérub
bosses[601] = {
    {
        name = "Krik’thir le Gardien de porte",
        npcIDs = {28684},
        displayID = 27394,
        description = "Le gardien défend une entrée des tunnels d’Azjol-Nérub avec trois groupes de guetteurs.",
        phases = {
            "Éliminez les guetteurs avant de concentrer vos attaques sur Krik’thir. Éliminez les essaims qui gênent le soigneur.",
        },
        spells = {
            {id = 52586, description = "Une canalisation d’ombre ralentit sa cible.", difficulties = {"n5"}},
            {id = 59367, description = "Une canalisation d’ombre ralentit sa cible.", difficulties = {"h5"}},
            {id = 52592, description = "Une malédiction gêne les joueurs affectés.", difficulties = {"n5"}},
            {id = 59368, description = "Une malédiction gêne les joueurs affectés.", difficulties = {"h5"}},
            {id = 52440, description = "Des insectes viennent prêter main-forte au gardien."},
        },
    },
    {
        name = "Hadronox",
        npcIDs = {28921},
        displayID = 26776,
        description = "Cette araignée géante remonte les galeries en combattant le Fléau.",
        phases = {
            "Attendez qu’elle scelle les accès. Éloignez-vous des nuages d’acide, et dissipez le poison pour limiter ses soins.",
        },
        spells = {
            {id = 53400, description = "Le nuage inflige des dégâts aux joueurs qui y restent.", difficulties = {"n5"}},
            {id = 59419, description = "Le nuage inflige des dégâts aux joueurs qui y restent.", difficulties = {"h5"}},
            {id = 53030, description = "Hadronox se soigne en drainant ses victimes empoisonnées.", difficulties = {"n5"}},
            {id = 59417, description = "Hadronox se soigne en drainant ses victimes empoisonnées.", difficulties = {"h5"}},
            {id = 53406, description = "La toile attire les cibles vers elle.", difficulties = {"n5"}},
            {id = 59420, description = "La toile attire les cibles vers elle.", difficulties = {"h5"}},
        },
    },
    {
        name = "Anub’arak",
        npcIDs = {29120},
        displayID = 27856,
        description = "L’ancien roi nérubien alterne des attaques au sol et des embuscades sous terre.",
        phases = {
            "En surface : tournez-le hors du groupe et éliminez ses scarabées.",
            "Sous terre : combattez les renforts et sortez des zones où surgissent les pointes.",
        },
        spells = {
            {id = 53472, description = "Une attaque de zone frontale, annoncée par une incantation.", difficulties = {"n5"}},
            {id = 59433, description = "Une attaque de zone frontale, annoncée par une incantation.", difficulties = {"h5"}},
            {id = 53467, description = "Un essaim draine le groupe.", difficulties = {"n5"}},
            {id = 59430, description = "Un essaim draine le groupe.", difficulties = {"h5"}},
            {id = 53456, description = "Des pointes frappent la zone ciblée pendant l’enfouissement."},
        },
    },
}

-- Ahn’kahet : l’Ancien royaume
bosses[619] = {
    {
        name = "Ancien Nadox",
        npcIDs = {29309},
        displayID = 27407,
        description = "Le doyen nérubien est protégé par des créatures de sa couvée.",
        phases = {
            "Regroupez les essaims et éliminez le gardien dès son arrivée pour enlever l’immunité de Nadox et des créatures voisines.",
        },
        spells = {
            {id = 56130, description = "Une maladie inflige des dégâts répétés à sa cible.", difficulties = {"n5"}},
            {id = 59467, description = "Une maladie inflige des dégâts répétés à sa cible.", difficulties = {"h5"}},
            {id = 56120, description = "Appelle un gardien dont l’aura protège les ennemis proches."},
            {id = 59465, description = "Renforce un membre de la couvée.", difficulties = {"h5"}},
        },
    },
    {
        name = "Prince Taldaram",
        npcIDs = {29308},
        displayID = 27406,
        description = "Le prince se libère après activation des deux dispositifs qui l’entourent.",
        phases = {
            "Évitez le trajet des sphères. S’il agrippe un joueur après sa disparition, concentrez rapidement les dégâts sur le prince.",
        },
        spells = {
            {id = 55931, description = "Des sphères de feu traversent la salle en blessant les joueurs proches."},
            {id = 55964, description = "Le prince se dérobe avant de fondre sur une cible."},
            {id = 55959, description = "Le prince saisit un joueur. Infliger assez de dégâts l’oblige à le lâcher.", difficulties = {"n5"}},
            {id = 59513, description = "Le prince saisit un joueur. Infliger assez de dégâts l’oblige à le lâcher.", difficulties = {"h5"}},
        },
    },
    {
        name = "Jedoga Cherchelombre",
        npcIDs = {29310},
        displayID = 26777,
        description = "La prêtresse du Marteau du crépuscule puise sa force dans le sacrifice de ses adeptes.",
        phases = {
            "Au sol, évitez le tourbillon et les zones électriques. Lorsqu’elle s’élève, tuez le volontaire désigné avant son arrivée à l’autel.",
        },
        spells = {
            {id = 56855, description = "Une attaque tournoyante frappe les joueurs proches.", difficulties = {"n5"}},
            {id = 60030, description = "Une attaque tournoyante frappe les joueurs proches.", difficulties = {"h5"}},
            {id = 56926, description = "Une zone électrique frappe le sol.", difficulties = {"n5"}},
            {id = 60029, description = "Une zone électrique frappe le sol.", difficulties = {"h5"}},
            {id = 56219, description = "Une offrande réussie augmente les dégâts de Jedoga."},
        },
    },
    {
        name = "Amanitar",
        npcIDs = {30258},
        displayID = 28133,
        description = "Ce géant des champignons est accessible dans la version héroïque.",
        phases = {
            "Distinguez les champignons sains des vénéneux. Tuez un champignon sain à proximité pour contrer la réduction de taille.",
        },
        spells = {
            {id = 57055, description = "Réduit la taille et la puissance des joueurs."},
            {id = 56648, description = "Un champignon sain peut dissiper la miniaturisation des joueurs proches."},
            {id = 57088, description = "Une volée de traits de venin frappe le groupe."},
        },
        difficulties = {"h5"},
        optional = true,
    },
    {
        name = "Héraut Volazj",
        npcIDs = {29311},
        displayID = 27408,
        description = "Une créature sans-visage qui force le groupe à affronter ses propres reflets.",
        phases = {
            "En combat direct, espacez-vous pour limiter la propagation du frisson.",
            "Quand l’aliénation débute, éliminez les copies hostiles avant de retrouver vos alliés.",
        },
        spells = {
            {id = 57949, description = "Le frisson d’ombre peut ricocher entre joueurs proches.", difficulties = {"n5"}},
            {id = 59978, description = "Le frisson d’ombre peut ricocher entre joueurs proches.", difficulties = {"h5"}},
            {id = 57496, description = "Sépare le groupe en visions peuplées de doubles ennemis."},
            {id = 57941, description = "Une canalisation d’ombre frappe sa cible.", difficulties = {"n5"}},
            {id = 59974, description = "Une canalisation d’ombre frappe sa cible.", difficulties = {"h5"}},
        },
    },
}

-- Donjon de Drak’Tharon
bosses[600] = {
    {
        name = "Trollétripe",
        npcIDs = {26630},
        displayID = 26352,
        description = "Cette abomination se renforce en dévorant les trolls qui descendent l’escalier.",
        phases = {
            "Terminez rapidement le combat et éloignez-vous des cadavres qui risquent d’exploser.",
        },
        spells = {
            {id = 49380, description = "Consume les créatures proches et renforce Trollétripe.", difficulties = {"n5"}},
            {id = 59803, description = "Consume les créatures proches et renforce Trollétripe.", difficulties = {"h5"}},
            {id = 49555, description = "Annonce l’explosion d’un cadavre voisin.", difficulties = {"n5"}},
            {id = 59807, description = "Annonce l’explosion d’un cadavre voisin.", difficulties = {"h5"}},
            {id = 49637, description = "Une plaie infectée affaiblit la cible touchée."},
        },
    },
    {
        name = "Novos l’Invocateur",
        npcIDs = {26631},
        displayID = 26292,
        description = "Un troll mort-vivant se retranche derrière une barrière alimentée par des cristaux.",
        phases = {
            "Barrière : défendez l’escalier et éliminez les manieurs de cristal.",
            "Combat direct : sortez des blizzards et interrompez les incantations que vous pouvez.",
        },
        spells = {
            {id = 47346, description = "La barrière rend Novos inaccessible pendant la défense des cristaux."},
            {id = 49179, description = "Fait venir un manieur de cristal."},
            {id = 49034, description = "Le blizzard couvre une partie de la salle.", difficulties = {"n5"}},
            {id = 59854, description = "Le blizzard couvre une partie de la salle.", difficulties = {"h5"}},
        },
    },
    {
        name = "Roi Dred",
        npcIDs = {27483},
        displayID = 5240,
        description = "Ce raptor massif règne sur un enclos de raptors du Fléau.",
        phases = {
            "Dégagez l’enclos si vous souhaitez isoler Dred. Le soigneur doit remonter sa cible blessée à pleine vie.",
        },
        spells = {
            {id = 48920, description = "Le saignement persiste jusqu’au retour à pleine vie."},
            {id = 48878, description = "Une entaille rend l’armure de la cible moins efficace."},
            {id = 22686, description = "Un rugissement apeure les joueurs proches."},
            {id = 59416, description = "En héroïque, Dred appelle un raptor à l’aide. Le tank peut le reprendre.", difficulties = {"h5"}},
        },
        optional = true,
    },
    {
        name = "Le prophète Tharon’ja",
        npcIDs = {26632},
        displayID = 27072,
        description = "Le prophète passe de sa forme squelettique à une forme de chair en transformant le groupe.",
        phases = {
            "Face au squelette, évitez les attaques de zone. Sous forme squelettique, utilisez les nouvelles techniques de votre barre jusqu’au retour à votre forme habituelle.",
        },
        spells = {
            {id = 49528, description = "Une volée de traits d’ombre frappe le groupe.", difficulties = {"n5"}},
            {id = 59973, description = "Une volée de traits d’ombre frappe le groupe.", difficulties = {"h5"}},
            {id = 49356, description = "Le prophète change de forme. Les joueurs combattent provisoirement en squelettes."},
            {id = 49548, description = "Un nuage de poison demeure au sol.", difficulties = {"n5"}},
            {id = 59969, description = "Un nuage de poison demeure au sol.", difficulties = {"h5"}},
        },
        killSpellIDs = {61863},
    },
}

-- Le Fort Pourpre
bosses[608] = {
    {
        name = "Erekem",
        npcIDs = {29315},
        displayID = 27488,
        description = "Un arakkoa chaman accompagné de deux gardes. Il fait partie des prisonniers libérés au hasard.",
        phases = {
            "Gardez les gardes sous contrôle et concentrez-vous sur Erekem : la mort d’un garde déclenche des attaques supplémentaires.",
        },
        spells = {
            {id = 54516, description = "Accélère les attaques de ses alliés."},
            {id = 54481, description = "Un soin rebondit d’un ennemi à l’autre. Interrompez-le.", difficulties = {"n5"}},
            {id = 59473, description = "Un soin rebondit d’un ennemi à l’autre. Interrompez-le.", difficulties = {"h5"}},
            {id = 54479, description = "Le bouclier de terre soigne lorsqu’un porteur encaisse des coups.", difficulties = {"n5"}},
            {id = 59471, description = "Le bouclier de terre soigne lorsqu’un porteur encaisse des coups.", difficulties = {"h5"}},
        },
        variantGroup = "violet-prisoner",
    },
    {
        name = "Moragg",
        npcIDs = {29316},
        displayID = 20590,
        description = "Un observateur emprisonné qui affaiblit le tank et focalise des rayons sur ses cibles.",
        phases = {
            "Surveillez les victimes des rayons et préparez des soins pour le tank lorsque sa protection diminue.",
        },
        spells = {
            {id = 54396, description = "Le lien optique inflige des dégâts croissants à la cible suivie."},
            {id = 54527, description = "La salive réduit la protection de la cible du tank."},
            {id = 54442, description = "Un rayon blesse la cible choisie.", difficulties = {"n5"}},
            {id = 59524, description = "Un rayon blesse la cible choisie.", difficulties = {"h5"}},
        },
        variantGroup = "violet-prisoner",
    },
    {
        name = "Ichoron",
        npcIDs = {29313},
        displayID = 27487,
        description = "Cet élémentaire d’eau se disperse en globules lorsqu’il perd sa protection.",
        phases = {
            "Quand il éclate, interceptez les globules avant qu’ils ne reviennent vers lui. Les cristaux de défense peuvent vous aider à les éliminer.",
        },
        spells = {
            {id = 54306, description = "Une bulle protège Ichoron avant son éclatement."},
            {id = 54268, description = "Les globules rejoignent le boss pour le régénérer."},
            {id = 54312, description = "Ichoron devient plus dangereux en fin de combat.", difficulties = {"n5"}},
            {id = 59522, description = "Ichoron devient plus dangereux en fin de combat.", difficulties = {"h5"}},
        },
        variantGroup = "violet-prisoner",
    },
    {
        name = "Lavanthor",
        npcIDs = {29312},
        displayID = 10193,
        description = "Un chien du magma prisonnier qui embrase les joueurs devant lui.",
        phases = {
            "Tournez Lavanthor loin du groupe et quittez les zones brûlantes.",
        },
        spells = {
            {id = 54282, description = "Un souffle de flammes frappe un cône devant le boss.", difficulties = {"n5"}},
            {id = 59469, description = "Un souffle de flammes frappe un cône devant le boss.", difficulties = {"h5"}},
            {id = 54249, description = "Un effet de lave rend la zone ciblée dangereuse.", difficulties = {"n5"}},
            {id = 59594, description = "Un effet de lave rend la zone ciblée dangereuse.", difficulties = {"h5"}},
            {id = 59466, description = "Des flammes augmentent la vulnérabilité aux dégâts de feu.", difficulties = {"h5"}},
        },
        variantGroup = "violet-prisoner",
    },
    {
        name = "Xevozz",
        npcIDs = {29266},
        displayID = 27486,
        description = "Un éthérien qui déploie des sphères pour amplifier ses attaques.",
        phases = {
            "Déplacez Xevozz autour de la salle en laissant les sphères derrière lui. Reprenez vos distances si elles rapprochent le groupe.",
        },
        spells = {
            {id = 54102, description = "Invoque une sphère éthérienne."},
            {id = 54160, description = "Une sphère proche augmente les dégâts arcaniques du boss.", difficulties = {"n5"}},
            {id = 59474, description = "Une sphère proche augmente les dégâts arcaniques du boss.", difficulties = {"h5"}},
            {id = 54202, description = "Une volée de projectiles arcaniques frappe le groupe.", difficulties = {"n5"}},
            {id = 59483, description = "Une volée de projectiles arcaniques frappe le groupe.", difficulties = {"h5"}},
        },
        variantGroup = "violet-prisoner",
    },
    {
        name = "Zuramat l’Oblitérateur",
        npcIDs = {29314},
        displayID = 27855,
        description = "Une créature du Vide qui fait apparaître des sentinelles visibles depuis une autre phase.",
        phases = {
            "Les joueurs affectés par le passage dans le Vide peuvent éliminer les sentinelles. Suspendez les attaques pendant le voile si les dégâts deviennent trop élevés.",
        },
        spells = {
            {id = 54361, description = "La victime passe temporairement dans la phase des sentinelles.", difficulties = {"n5"}},
            {id = 59743, description = "La victime passe temporairement dans la phase des sentinelles.", difficulties = {"h5"}},
            {id = 54369, description = "Invoque une sentinelle qui attaque le groupe."},
            {id = 54524, description = "Les attaquants touchant Zuramat accumulent une vulnérabilité à l’ombre.", difficulties = {"n5"}},
            {id = 59745, description = "Les attaquants touchant Zuramat accumulent une vulnérabilité à l’ombre.", difficulties = {"h5"}},
        },
        variantGroup = "violet-prisoner",
    },
    {
        name = "Cyanigosa",
        npcIDs = {31134},
        displayID = 27508,
        description = "La dragonne bleue arrive après les vagues et les deux prisonniers de la prison.",
        phases = {
            "Tenez-vous sur ses flancs, quittez le blizzard et laissez au tank le temps de reprendre sa place après l’aspiration.",
        },
        spells = {
            {id = 58694, description = "Aspire les joueurs au contact et perturbe l’aggro."},
            {id = 58693, description = "Un blizzard frappe au sol.", difficulties = {"n5"}},
            {id = 59369, description = "Un blizzard frappe au sol.", difficulties = {"h5"}},
            {id = 58688, description = "Une attaque arcanique frappe devant la dragonne.", difficulties = {"n5"}},
            {id = 59281, description = "Une attaque arcanique frappe devant la dragonne.", difficulties = {"h5"}},
            {id = 58690, description = "La queue repousse les joueurs derrière elle.", difficulties = {"n5"}},
            {id = 59283, description = "La queue repousse les joueurs derrière elle.", difficulties = {"h5"}},
            {id = 59374, description = "Une attaque draine le mana de la cible visée.", difficulties = {"h5"}},
        },
    },
}

-- Gundrak
bosses[604] = {
    {
        name = "Slad’ran",
        npcIDs = {29304},
        displayID = 27422,
        description = "Le prophète des serpents attire des vipères et des constricteurs pour vous submerger.",
        phases = {
            "Éliminez les constricteurs avant qu’ils n’entravent un joueur. Éloignez-vous du boss lorsqu’il incante sa nova.",
        },
        spells = {
            {id = 55081, description = "Un nuage de poison frappe les joueurs proches de Slad’ran.", difficulties = {"n5"}},
            {id = 59842, description = "Un nuage de poison frappe les joueurs proches de Slad’ran.", difficulties = {"h5"}},
            {id = 55126, description = "Les attaques répétées des constricteurs peuvent enfermer leur victime."},
            {id = 48287, description = "Une morsure puissante affaiblit l’armure de la cible.", difficulties = {"n5"}},
            {id = 59840, description = "Une morsure puissante affaiblit l’armure de la cible.", difficulties = {"h5"}},
        },
    },
    {
        name = "Colosse drakkari",
        npcIDs = {29307, 29573},
        displayID = 26588,
        description = "Le colosse de pierre et son élémentaire de mojo partagent une même rencontre.",
        phases = {
            "Quand le colosse se fige, basculez sur l’élémentaire. Écartez-vous de sa trajectoire et des flaques qu’il laisse derrière lui.",
        },
        spells = {
            {id = 54719, description = "Le colosse porte un coup puissant à sa cible."},
            {id = 54850, description = "L’élémentaire quitte le colosse et devient attaquable."},
            {id = 54801, description = "L’élémentaire fonce dans une direction et frappe sur son passage."},
        },
        killNPCIDs = {29573},
    },
    {
        name = "Moorabi",
        npcIDs = {29305},
        displayID = 27059,
        description = "Le prophète mammouth lance des attaques sismiques et tente de se métamorphoser.",
        phases = {
            "Interrompez sa métamorphose si possible. Son temps d’incantation diminue à mesure que sa vie baisse.",
        },
        spells = {
            {id = 55098, description = "Transforme Moorabi en mammouth et renforce ses attaques."},
            {id = 55142, description = "Un tremblement frappe les joueurs autour de Moorabi."},
            {id = 55163, description = "Ses incantations s’accélèrent lorsque sa vie diminue."},
        },
    },
    {
        name = "Eck le Féroce",
        npcIDs = {29932},
        displayID = 26644,
        description = "Empruntez le passage derrière Moorabi en héroïque pour trouver cette créature vorace.",
        phases = {
            "Prévoyez de reprendre l’aggro lorsqu’Eck saute et tuez-le avant qu’il ne devienne incontrôlable.",
        },
        spells = {
            {id = 55814, description = "Un crachat frontal blesse les joueurs devant Eck et brûle leur mana."},
            {id = 55815, description = "Eck saute sur un autre joueur. Le tank doit le reprendre."},
            {id = 55816, description = "Son enrage augmente fortement la pression sur le tank."},
        },
        difficulties = {"h5"},
        optional = true,
    },
    {
        name = "Gal’darah",
        npcIDs = {29306},
        displayID = 27061,
        description = "Le prophète d’Akali alterne sa forme troll et celle d’un rhinocéros.",
        phases = {
            "Troll : quittez la zone de son attaque tournoyante.",
            "Rhinocéros : préparez-vous à sa charge et gardez le tank en vie pendant son enrage.",
        },
        spells = {
            {id = 55250, description = "Une attaque tournoyante frappe les joueurs proches.", difficulties = {"n5"}},
            {id = 59824, description = "Une attaque tournoyante frappe les joueurs proches.", difficulties = {"h5"}},
            {id = 54956, description = "Une charge empale la cible choisie.", difficulties = {"n5"}},
            {id = 59827, description = "Une charge empale la cible choisie.", difficulties = {"h5"}},
            {id = 55285, description = "Augmente la cadence et la violence des coups du rhinocéros.", difficulties = {"n5"}},
            {id = 59828, description = "Augmente la cadence et la violence des coups du rhinocéros.", difficulties = {"h5"}},
        },
    },
}

-- Les salles de Pierre
bosses[599] = {
    {
        name = "Krystallus",
        npcIDs = {27977},
        displayID = 20909,
        description = "Ce gardien de pierre projette le groupe et le pétrifie avant de fracasser les victimes proches.",
        phases = {
            "Après la projection, éloignez-vous des autres joueurs avant de vous figer. À la fragmentation, la proximité aggrave les dégâts.",
        },
        spells = {
            {id = 50827, description = "Projette les joueurs et les ralentit jusqu’à la pétrification."},
            {id = 50810, description = "Fracasse les joueurs pétrifiés et blesse les alliés proches.", difficulties = {"n5"}},
            {id = 61546, description = "Fracasse les joueurs pétrifiés et blesse les alliés proches.", difficulties = {"h5"}},
            {id = 50843, description = "Un rocher frappe un joueur à distance.", difficulties = {"n5"}},
            {id = 59742, description = "Un rocher frappe un joueur à distance.", difficulties = {"h5"}},
        },
        optional = true,
    },
    {
        name = "Damoiselle de peine",
        npcIDs = {27975},
        displayID = 26657,
        description = "Ce titan couvre le sol de zones d’ombre qui peuvent aussi réveiller les joueurs incapacités.",
        phases = {
            "Sortez vite des zones sombres. À l’approche du choc, un bref passage dans une zone peut vous réveiller, si vous pouvez en ressortir aussitôt.",
        },
        spells = {
            {id = 50752, description = "Une zone sombre inflige des dégâts répétés au sol.", difficulties = {"n5"}},
            {id = 59772, description = "Une zone sombre inflige des dégâts répétés au sol.", difficulties = {"h5"}},
            {id = 50760, description = "Un choc incapacite le groupe jusqu’à ce que les joueurs subissent des dégâts.", difficulties = {"n5"}},
            {id = 59726, description = "Un choc incapacite le groupe jusqu’à ce que les joueurs subissent des dégâts.", difficulties = {"h5"}},
            {id = 50761, description = "Inflige des dégâts d’ombre immédiats puis périodiques à la cible."},
            {id = 59723, description = "Inflige un effet d’ombre prolongé à une cible.", difficulties = {"h5"}},
        },
        optional = true,
    },
    {
        name = "Tribunal des Âges",
        npcIDs = {28070, 30898, 30897, 30899},
        displayID = 26353,
        description = "Une défense de Brann Barbe-de-bronze plutôt qu’un duel : les machines du tribunal s’activent pendant son enquête.",
        phases = {
            "Restez près de Brann et interceptez les vagues pour qu’aucun assaillant ne l’atteigne.",
            "Écartez-vous des zones visées par les mécanismes du tribunal jusqu’à la fin du déchiffrage.",
        },
        spells = {
            {id = 50988, description = "Le regard du tribunal attaque les personnages dans la salle.", difficulties = {"n5"}},
            {id = 59870, description = "Le regard du tribunal attaque les personnages dans la salle.", difficulties = {"h5"}},
            {id = 51012, description = "Une masse de matière noire se déplace vers un joueur avant de frapper.", difficulties = {"n5"}},
            {id = 59868, description = "Une masse de matière noire se déplace vers un joueur avant de frapper.", difficulties = {"h5"}},
            {id = 51136, description = "Un rayon brûlant vise une partie du sol.", difficulties = {"n5"}},
            {id = 59867, description = "Un rayon brûlant vise une partie du sol.", difficulties = {"h5"}},
        },
        killNPCIDs = {},
        killSpellIDs = {59046},
    },
    {
        name = "Sjonnir le Sculptefer",
        npcIDs = {27978},
        displayID = 27483,
        description = "Le gardien de la forge attaque pendant que de nouvelles créatures sortent des conduits latéraux.",
        phases = {
            "Espacez-vous pour limiter les éclairs en chaîne. Contrôlez les renforts et éloignez-vous du gardien lorsqu’il libère son anneau.",
        },
        spells = {
            {id = 50830, description = "Les éclairs bondissent d’un joueur à l’autre.", difficulties = {"n5"}},
            {id = 59844, description = "Les éclairs bondissent d’un joueur à l’autre.", difficulties = {"h5"}},
            {id = 50840, description = "L’anneau frappe les joueurs proches du gardien.", difficulties = {"n5"}},
            {id = 59848, description = "L’anneau frappe les joueurs proches du gardien.", difficulties = {"h5"}},
            {id = 50831, description = "Le bouclier d’éclairs punit les attaquants.", difficulties = {"n5"}},
            {id = 59845, description = "Le bouclier d’éclairs punit les attaquants.", difficulties = {"h5"}},
        },
    },
}

-- Les salles de Foudre
bosses[602] = {
    {
        name = "Général Bjarngrim",
        npcIDs = {28586},
        displayID = 27301,
        description = "Le général patrouille d’une plateforme à l’autre avec deux lieutenants et alterne trois postures.",
        phases = {
            "Engagez-le hors de sa charge électrique pour simplifier le combat. Éliminez les lieutenants et éloignez-vous pendant le tourbillon de la posture berserker.",
        },
        spells = {
            {id = 52092, description = "La charge électrique temporaire augmente ses dégâts."},
            {id = 52027, description = "Le général tourbillonne en posture berserker."},
            {id = 36096, description = "En posture défensive, le général peut renvoyer les sorts."},
        },
    },
    {
        name = "Volkhan",
        npcIDs = {28587},
        displayID = 27071,
        description = "Ce maître de forge façonne de nouveaux golems pendant l’affrontement.",
        phases = {
            "Éloignez les golems du groupe quand ils sont encore actifs. Reculez des golems fragilisés dès que Volkhan prépare son piétinement.",
        },
        spells = {
            {id = 52238, description = "Volkhan retourne à l’enclume pour façonner des golems."},
            {id = 52237, description = "Le piétinement fait éclater les golems fragilisés proches.", difficulties = {"n5"}},
            {id = 59529, description = "Le piétinement fait éclater les golems fragilisés proches.", difficulties = {"h5"}},
            {id = 52429, description = "Le golem éclate et blesse les joueurs autour de lui.", difficulties = {"n5"}},
            {id = 59527, description = "Le golem éclate et blesse les joueurs autour de lui.", difficulties = {"h5"}},
        },
    },
    {
        name = "Ionar",
        npcIDs = {28546},
        displayID = 27484,
        description = "Un élémentaire électrique capable de disperser sa charge en plusieurs étincelles.",
        phases = {
            "Écartez-vous si vous portez une surcharge. Lorsque Ionar se disperse, courez pour distancer les étincelles et reprenez le combat quand il se reforme.",
        },
        spells = {
            {id = 52658, description = "La surcharge finit par frapper autour du porteur.", difficulties = {"n5"}},
            {id = 59795, description = "La surcharge finit par frapper autour du porteur.", difficulties = {"h5"}},
            {id = 52780, description = "Une boule de foudre atteint un joueur.", difficulties = {"n5"}},
            {id = 59800, description = "Une boule de foudre atteint un joueur.", difficulties = {"h5"}},
            {id = 52770, description = "Ionar devient temporairement inaccessible et libère des étincelles qui poursuivent les joueurs."},
        },
    },
    {
        name = "Loken",
        npcIDs = {28923},
        displayID = 27485,
        description = "Le titan inflige en continu des dégâts qui augmentent avec l’éloignement.",
        phases = {
            "Restez près de lui entre les novas. À l’incantation de la nova, sortez ensemble du rayon et revenez au contact dès qu’elle est passée.",
        },
        spells = {
            {id = 52960, description = "La nova frappe durement les joueurs proches à la fin de l’incantation.", difficulties = {"n5"}},
            {id = 59835, description = "La nova frappe durement les joueurs proches à la fin de l’incantation.", difficulties = {"h5"}},
            {id = 52961, description = "L’onde de choc inflige davantage de dégâts aux joueurs éloignés.", difficulties = {"n5"}},
            {id = 59836, description = "L’onde de choc inflige davantage de dégâts aux joueurs éloignés.", difficulties = {"h5"}},
            {id = 52921, description = "Un éclair atteint un joueur et peut se propager aux autres."},
        },
    },
}

-- L’Oculus
bosses[578] = {
    {
        name = "Drakos l’Interrogateur",
        npcIDs = {27654},
        displayID = 27032,
        description = "Le geôlier des drakes libère des sphères arcaniques instables.",
        phases = {
            "Écartez-vous des sphères. Si Drakos attire le groupe, replacez-vous tout de suite.",
        },
        spells = {
            {id = 51336, description = "Attire les joueurs au contact."},
            {id = 50774, description = "Le piétinement frappe et repousse les cibles proches.", difficulties = {"n5"}},
            {id = 59370, description = "Le piétinement frappe et repousse les cibles proches.", difficulties = {"h5"}},
            {id = 50757, description = "Une sphère pulse avant d’exploser."},
        },
    },
    {
        name = "Varos Arpentenuée",
        npcIDs = {27447},
        displayID = 27033,
        description = "Le capitaine protège la plateforme sous un bouclier alimenté par des assemblages.",
        phases = {
            "Détruisez les assemblages centrifuges pour atteindre le boss. Évitez les secteurs chargés et éloignez le rayon qui vous poursuit du reste du groupe.",
        },
        spells = {
            {id = 50785, description = "Des noyaux reliés signalent un secteur électrique à quitter.", difficulties = {"n5"}},
            {id = 59372, description = "Des noyaux reliés signalent un secteur électrique à quitter.", difficulties = {"h5"}},
            {id = 51019, description = "Le rayon arcanique frappe dans la zone qu’il suit."},
            {id = 51054, description = "La magie amplifiée rend les sorts reçus plus puissants.", difficulties = {"n5"}},
            {id = 59371, description = "La magie amplifiée rend les sorts reçus plus puissants.", difficulties = {"h5"}},
        },
    },
    {
        name = "Seigneur-mage Urom",
        npcIDs = {27655},
        displayID = 25010,
        description = "Urom invoque des groupes de créatures et recule de plateforme en plateforme.",
        phases = {
            "Éliminez les créatures des premières plateformes. Sur la dernière, quittez le givre et cachez-vous derrière une colonne pendant son explosion.",
        },
        spells = {
            {id = 51103, description = "La bombe laisse une zone de givre ralentissante."},
            {id = 51121, description = "Une bombe posée sur un joueur inflige ensuite des dégâts alentour. Écartez-vous.", difficulties = {"n5"}},
            {id = 59376, description = "Une bombe posée sur un joueur inflige ensuite des dégâts alentour. Écartez-vous.", difficulties = {"h5"}},
            {id = 51110, description = "L’explosion arcanique punit les joueurs en ligne de vue.", difficulties = {"n5"}},
            {id = 59377, description = "L’explosion arcanique punit les joueurs en ligne de vue.", difficulties = {"h5"}},
        },
    },
    {
        name = "Gardien-tellurique Eregos",
        npcIDs = {27656},
        displayID = 27034,
        description = "Le dragon bleu se combat en vol sur les drakes libérés plus tôt dans le donjon.",
        phases = {
            "Répartissez les capacités des drakes : le rubis protège le groupe, l’émeraude le soigne, l’ambre exploite les charges et peut arrêter le temps.",
            "En héroïque, éloignez-vous des anomalies pendant le changement de plan et reformez le groupe après leur explosion.",
        },
        spells = {
            {id = 51170, description = "Eregos accélère ses attaques. Un drake d’ambre peut interrompre cette fenêtre avec l’arrêt du temps."},
            {id = 51162, description = "Eregos passe hors d’atteinte et laisse surgir des anomalies.", difficulties = {"h5"}},
            {id = 57976, description = "Les anomalies explosent après un délai. Éloignez-vous.", difficulties = {"h5"}},
        },
    },
}

-- Cime d’Utgarde
bosses[575] = {
    {
        name = "Svala Tristetombe",
        npcIDs = {26668, 29281},
        displayID = 26096,
        description = "Svala se transforme au début de la rencontre et cherche ensuite à sacrifier un joueur.",
        phases = {
            "Lorsque Svala enlève une cible, éliminez les ritualistes autour de l’autel pour la libérer et quittez la zone de la lame.",
        },
        spells = {
            {id = 48258, description = "Des flammes atteignent les joueurs visés."},
            {id = 48276, description = "Le rituel désigne une victime et fait apparaître des ritualistes."},
            {id = 48278, description = "Les ritualistes paralysent la victime jusqu’à ce qu’on les élimine."},
        },
    },
    {
        name = "Gortok Pâle-sabot",
        npcIDs = {26687},
        displayID = 27419,
        description = "Un orbe anime successivement les bêtes de la salle avant de libérer Gortok.",
        phases = {
            "Éliminez les créatures réveillées une par une. Quand Gortok se réveille, placez-vous derrière lui et terminez rapidement le combat.",
        },
        spells = {
            {id = 48260, description = "Une frappe en arc atteint les personnages devant Gortok."},
            {id = 48261, description = "Une attaque empale un joueur et le fait saigner.", difficulties = {"n5"}},
            {id = 59268, description = "Une attaque empale un joueur et le fait saigner.", difficulties = {"h5"}},
            {id = 48256, description = "Le rugissement abaisse progressivement la santé maximale du groupe.", difficulties = {"n5"}},
            {id = 59267, description = "Le rugissement abaisse progressivement la santé maximale du groupe.", difficulties = {"h5"}},
        },
    },
    {
        name = "Skadi le Brutal",
        npcIDs = {26693},
        displayID = 27418,
        description = "Skadi survole le couloir à dos de proto-drake avant de vous affronter au sol.",
        phases = {
            "En vol : récupérez les harpons des assaillants et tirez avec les lanceurs lorsque Grauf passe à portée.",
            "Au sol : reculez dès que Skadi tourbillonne et dissipez le poison de sa lance.",
        },
        spells = {
            {id = 48642, description = "Un harpon tiré avec les lanceurs touche Grauf lorsqu’il passe à portée."},
            {id = 50228, description = "Skadi tourbillonne et frappe les joueurs proches.", difficulties = {"n5"}},
            {id = 59322, description = "Skadi tourbillonne et frappe les joueurs proches.", difficulties = {"h5"}},
            {id = 50255, description = "La lance empoisonnée blesse une cible et lui laisse un poison.", difficulties = {"n5"}},
            {id = 59331, description = "La lance empoisonnée blesse une cible et lui laisse un poison.", difficulties = {"h5"}},
        },
    },
    {
        name = "Roi Ymiron",
        npcIDs = {26861},
        displayID = 28019,
        description = "Le roi vrykul change de tactique en puisant dans les esprits des navires funéraires.",
        phases = {
            "Suspendez vos coups pendant son fléau. Après chaque passage près d’une barque, adaptez votre placement au nouveau pouvoir spirituel.",
        },
        spells = {
            {id = 48294, description = "Le fléau peut déclencher une décharge quand Ymiron est attaqué.", difficulties = {"n5"}},
            {id = 59301, description = "Le fléau peut déclencher une décharge quand Ymiron est attaqué.", difficulties = {"h5"}},
            {id = 48292, description = "Une entaille retire une part importante de la santé courante du tank."},
            {id = 51750, description = "Le cri immobilise le groupe pendant le passage vers une barque."},
            {id = 48386, description = "Un esprit libère une source dont il faut s’éloigner."},
        },
    },
}

-- L’Épuration de Stratholme
bosses[595] = {
    {
        name = "Grancrochet",
        npcIDs = {26529},
        displayID = 26579,
        description = "Une abomination surgit dans les rues de Stratholme après les premières vagues.",
        phases = {
            "Écartez-vous des joueurs proches de Grancrochet avant son attaque de maladie et préparez des soins pour le joueur immobilisé par les chaînes.",
        },
        spells = {
            {id = 52696, description = "Les chaînes immobilisent et blessent un joueur.", difficulties = {"n5"}},
            {id = 58823, description = "Les chaînes immobilisent et blessent un joueur.", difficulties = {"h5"}},
            {id = 52666, description = "La maladie frappe autour de Grancrochet.", difficulties = {"n5"}},
            {id = 58824, description = "La maladie frappe autour de Grancrochet.", difficulties = {"h5"}},
        },
    },
    {
        name = "Salramm le Façonneur de chair",
        npcIDs = {26530},
        displayID = 26581,
        description = "Ce nécromancien invoque des goules et s’approprie la force de ses victimes.",
        phases = {
            "Gardez vos distances avec les goules avant leur explosion et reprenez le boss si elles dispersent le groupe.",
        },
        spells = {
            {id = 52708, description = "Canalise un vol de chair qui affaiblit la victime et renforce Salramm."},
            {id = 52480, description = "Une goule explose et frappe à proximité.", difficulties = {"n5"}},
            {id = 58825, description = "Une goule explose et frappe à proximité.", difficulties = {"h5"}},
            {id = 57725, description = "Salramm lance un projectile d’ombre.", difficulties = {"n5"}},
            {id = 58827, description = "Salramm lance un projectile d’ombre.", difficulties = {"h5"}},
        },
    },
    {
        name = "Chronoseigneur Époque",
        npcIDs = {26532},
        displayID = 26580,
        description = "Le dragon du Vol infini manipule le temps pour attaquer plusieurs joueurs de suite.",
        phases = {
            "Remontez la vie des joueurs blessés entre ses rafales et dissipez la malédiction qui pénalise les attaques et sorts.",
        },
        spells = {
            {id = 52766, description = "Le dragon accélère le temps et frappe plusieurs cibles."},
            {id = 52772, description = "Les actions de la cible maudite lui coûtent des ressources supplémentaires."},
            {id = 52771, description = "Une frappe affaiblit les soins reçus par sa cible.", difficulties = {"n5"}},
            {id = 58830, description = "Une frappe affaiblit les soins reçus par sa cible.", difficulties = {"h5"}},
        },
    },
    {
        name = "Corrupteur infini",
        npcIDs = {32273},
        displayID = 19326,
        description = "Ce boss facultatif garde un agent du Vol de bronze. Atteignez-le avant la fin du compte à rebours héroïque.",
        phases = {
            "Dégagez le passage avant d’engager le Corrupteur et préparez des soins pour le joueur pris dans le fléau.",
        },
        spells = {
            {id = 60588, description = "Le fléau inflige au joueur visé des dégâts périodiques."},
            {id = 60590, description = "Une frappe du Vide atteint la cible principale."},
        },
        difficulties = {"h5"},
        optional = true,
    },
    {
        name = "Mal’Ganis",
        npcIDs = {26533},
        displayID = 26582,
        description = "Le seigneur de l’effroi attend Arthas au bout des rues en flammes.",
        phases = {
            "Tournez-le loin du groupe pour réduire l’impact de son essaim. Gardez un moyen de libérer ou de protéger la cible endormie.",
        },
        spells = {
            {id = 52720, description = "Un essaim frappe les joueurs devant Mal’Ganis.", difficulties = {"n5"}},
            {id = 58852, description = "Un essaim frappe les joueurs devant Mal’Ganis.", difficulties = {"h5"}},
            {id = 52721, description = "Endort un joueur temporairement.", difficulties = {"n5"}},
            {id = 58849, description = "Endort un joueur temporairement.", difficulties = {"h5"}},
            {id = 52723, description = "Le seigneur de l’effroi se soigne en infligeant des dégâts."},
        },
        killSpellIDs = {58630},
    },
}

-- L’Épreuve du champion
bosses[650] = {
    {
        name = "Les Grands champions",
        npcIDs = {35572, 35569, 35571, 35570, 35617, 34705, 34702, 34701, 34657, 34703},
        displayID = 28587,
        description = "Trois combattants de la faction adverse sont tirés au sort pour une joute puis un affrontement à pied.",
        phases = {
            "À cheval : équipez la lance, entretenez Défense et retirez les protections adverses avant de charger.",
            "À pied : reprenez les champions, sortez du poison et interrompez les soins ou les métamorphoses.",
        },
        spells = {
            {id = 68504, description = "Brise une protection de la monture ciblée."},
            {id = 66043, description = "Le magicien transforme temporairement une cible."},
            {id = 67528, description = "Le chaman lance un soin interruptible."},
            {id = 67701, description = "Le voleur jette une fiole qui laisse un nuage de poison."},
            {id = 63784, description = "Le guerrier tourbillonne au corps à corps."},
        },
        killNPCIDs = {},
        killSpellIDs = {68572},
    },
    {
        name = "Eadric le Pur",
        npcIDs = {35119},
        displayID = 29616,
        description = "Eadric est l’un des deux adversaires possibles de la Croisade d’argent.",
        phases = {
            "Détournez votre personnage au moment où il rayonne. Avec sa cible libérée de l’étourdissement, renvoyez son marteau s’il vous donne cette possibilité.",
        },
        spells = {
            {id = 66935, description = "Le rayonnement étourdit les joueurs qui font face à Eadric."},
            {id = 66863, description = "Le marteau de justice étourdit la cible avant le lancer suivant."},
            {id = 66867, description = "Projette un marteau sur la cible. Celle-ci peut l’attraper si elle est libre de ses mouvements."},
        },
        killNPCIDs = {},
        killSpellIDs = {68575},
        variantGroup = "argent-challenge",
    },
    {
        name = "Confesseur d’argent Paletress",
        npcIDs = {34928},
        displayID = 29490,
        description = "La prêtresse alterne soins et attaques, puis invoque le souvenir d’un adversaire du passé.",
        phases = {
            "Interrompez ses soins. Quand son bouclier apparaît, éliminez le souvenir avant de reprendre vos attaques sur Paletress.",
        },
        spells = {
            {id = 66537, description = "La rénovation soigne la prêtresse ou son allié invoqué."},
            {id = 66515, description = "Un bouclier protège la prêtresse tant que son souvenir subsiste."},
            {id = 66552, description = "Le souvenir apeure les joueurs proches."},
        },
        killNPCIDs = {},
        killSpellIDs = {68574},
        variantGroup = "argent-challenge",
    },
    {
        name = "Le Chevalier noir",
        npcIDs = {35451},
        displayID = 29837,
        description = "Le chevalier revient deux fois après sa première défaite, avec de nouvelles techniques à chaque forme.",
        phases = {
            "Vivant : surveillez sa goule et ses attaques de chevalier de la mort.",
            "Squelette : contrôlez les goules invoquées et éloignez-vous de celles qui vont exploser.",
            "Fantôme : concentrez les dégâts sur le boss avant que les dégâts magiques augmentent trop pour le groupe.",
        },
        spells = {
            {id = 67761, description = "Le squelette soulève une armée de goules."},
            {id = 67751, description = "Les goules attaquées par ce sort explosent près d’un joueur."},
            {id = 67808, description = "La forme spectrale frappe le groupe et accroît sa vulnérabilité aux dégâts magiques."},
            {id = 67823, description = "Amplifie les dégâts magiques subis par la cible marquée."},
        },
        killSpellIDs = {68663},
    },
}

-- La Forge des Âmes
bosses[632] = {
    {
        name = "Bronjahm",
        npcIDs = {36497},
        displayID = 30226,
        description = "Le gardien de la forge arrache des fragments d’âme, puis déchaîne une tempête.",
        phases = {
            "Éliminez les fragments avant qu’ils ne regagnent Bronjahm.",
            "Pendant la tempête, regroupez-vous près de lui au centre de la salle et protégez les joueurs apeurés.",
        },
        spells = {
            {id = 68839, description = "Arrache un fragment d’âme qui cherche à revenir vers le boss."},
            {id = 68872, description = "Une tempête recouvre l’extérieur de la salle."},
            {id = 68950, description = "Les victimes de sa peur peuvent courir dans la tempête."},
        },
    },
    {
        name = "Dévoreur d’âmes",
        npcIDs = {36502},
        displayID = 30148,
        description = "Ce gardien alterne les attaques fantomatiques, les âmes libérées et un rayon tournoyant.",
        phases = {
            "Interrompez la déflagration. Suspendez vos attaques pendant le miroir et passez derrière le rayon en suivant son mouvement.",
        },
        spells = {
            {id = 68982, description = "Une déflagration fantomatique peut être interrompue.", difficulties = {"n5"}},
            {id = 70322, description = "Une version héroïque de la déflagration peut être interrompue.", difficulties = {"h5"}},
            {id = 69051, description = "Les dégâts infligés au boss se répercutent sur le joueur lié."},
            {id = 68820, description = "Un puits d’âmes persiste au sol."},
            {id = 68899, description = "Le rayon balaie la salle. Restez hors de son trajet."},
        },
    },
}

-- La fosse de Saron
bosses[658] = {
    {
        name = "Maître-forge Gargivre",
        npcIDs = {36494},
        displayID = 30843,
        description = "Ce forgeron de géants jette des blocs de saronite et se forge de nouvelles armes au cours du combat.",
        phases = {
            "Placez-vous brièvement derrière un bloc de saronite pour perdre les charges de gel, puis revenez quand il change d’arme.",
        },
        spells = {
            {id = 70326, description = "Applique régulièrement l’effet de gel aux joueurs en ligne de vue."},
            {id = 68788, description = "Lance un bloc de saronite. Éloignez-vous de son point d’impact."},
            {id = 70381, description = "Le gel intense menace la cible choisie lorsque Gargivre manie sa masse."},
        },
    },
    {
        name = "Krick et Ick",
        npcIDs = {36476, 36477},
        displayID = 30347,
        description = "Krick dirige son compagnon depuis son dos et sème des bombes dans l’arène.",
        phases = {
            "Éloignez les flaques du groupe. Courez si Ick vous poursuit et quittez chaque zone où une orbe apparaît.",
        },
        spells = {
            {id = 68987, description = "Ick cesse de suivre le tank pour poursuivre un joueur."},
            {id = 68989, description = "Une nova empoisonne les joueurs proches du duo."},
            {id = 69012, description = "Des orbes explosives apparaissent sous les joueurs."},
        },
        killNPCIDs = {36476},
        killSpellIDs = {71308},
    },
    {
        name = "Seigneur du Fléau Tyrannus",
        npcIDs = {36658},
        displayID = 30277,
        description = "Tyrannus combat pendant que son wyrm de givre attaque depuis les airs.",
        phases = {
            "Cessez de frapper ou de soigner si vous portez la marque correspondante. Le tank peut entraîner Tyrannus sur la glace pendant son renforcement.",
        },
        spells = {
            {id = 69172, description = "Les dégâts du joueur marqué sont infligés à la cible de Tyrannus et les soins qu’il lance soignent le boss."},
            {id = 69167, description = "Tyrannus frappe plus fort mais se déplace plus lentement."},
            {id = 69275, description = "Le wyrm vise un joueur. Éloignez-vous de lui avant l’impact."},
        },
    },
}

-- Les salles des Reflets
bosses[668] = {
    {
        name = "Falric",
        npcIDs = {38112},
        displayID = 30972,
        description = "Falric apparaît après les premières vagues de soldats fantomatiques.",
        phases = {
            "Dissipez le désespoir avant l’étourdissement si possible et préparez des soins pour les dégâts de groupe. Sa perte de vie réduit progressivement l’efficacité du groupe.",
        },
        spells = {
            {id = 72426, description = "Si l’effet expire, il étourdit la cible."},
            {id = 72435, description = "Une horreur de zone effraie les joueurs et leur inflige des dégâts."},
            {id = 72422, description = "Frappe la cible principale et réduit ses chances d’esquive."},
            {id = 72395, description = "Réduit progressivement les dégâts et les soins du groupe lorsque Falric perd de la vie."},
        },
    },
    {
        name = "Marwyn",
        npcIDs = {38113},
        displayID = 30973,
        description = "Le second capitaine arrive après de nouvelles vagues de fantômes.",
        phases = {
            "Écartez-vous des puits. Soignez les joueurs dont la santé maximale est abaissée et anticipez les dégâts d’une dissipation de souffrance partagée.",
        },
        spells = {
            {id = 72360, description = "Marwyn frappe brutalement sa cible principale. Anticipez les soins sur le tank."},
            {id = 72362, description = "Un puits corrompt les joueurs qui y pénètrent."},
            {id = 72363, description = "Réduit la santé maximale des cibles touchées."},
            {id = 72368, description = "Inflige des dégâts périodiques. Une dissipation déclenche des dégâts immédiats."},
        },
    },
    {
        name = "Fuite du roi-liche",
        npcIDs = {36954},
        displayID = 30721,
        description = "Le groupe escorte Jaïna ou Sylvanas vers la sortie pendant que le roi-liche progresse dans le tunnel.",
        phases = {
            "À chaque mur, éliminez les poursuivants pour que votre guide puisse vous ouvrir le passage. Avancez dès que le mur cède, sans vous approcher du roi-liche.",
        },
        spells = {
            {id = 69768, description = "Un mur de glace bloque temporairement le passage."},
            {id = 69780, description = "Le froid qui entoure le roi-liche blesse les joueurs qui le laissent approcher."},
        },
        killNPCIDs = {},
        killSpellIDs = {72830},
    },
}
