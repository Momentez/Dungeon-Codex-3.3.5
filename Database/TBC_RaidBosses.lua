-- Rencontres des raids de Burning Crusade dans le client 3.3.5a.
-- Identifiants recoupés avec les données du client et les rencontres AzerothCore.
local journal = DungeonCodex
journal.BossData = journal.BossData or {}
local bosses = journal.BossData

local function spell(id, description)
    return {id = id, description = description}
end

local function encounter(name, npcIDs, displayID, description, phases, spells, extra)
    local boss = {
        name = name,
        npcIDs = npcIDs,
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

-- Le repaire de Gruul
bosses[565] = {
    encounter("Haut Roi Maulgar et son conseil", {18831, 18834, 18835, 18832, 18836}, 18649,
        "Maulgar combat avec un démoniste, un chaman, un mage et un prêtre.",
        {
            "Attribuez une personne à chacun des cinq ogres avant de les engager. Faites voler le bouclier de Krosh par un mage pour encaisser ses boules de feu.",
            "Interrompez les soins d’Œillaveugle et séparez les conseillers. Éloignez les combattants de mêlée du tourbillon de Maulgar.",
            "À mi-vie, préparez une réponse à la peur et reprenez Maulgar après ses charges.",
        }, {
            spell(33054, "Le bouclier de Krosh réduit les dégâts magiques et peut être volé."),
            spell(33152, "La prière d’Œillaveugle soigne plusieurs ogres."),
            spell(33130, "Olm terrorise une cible avec son voile mortel."),
            spell(33238, "Le tourbillon de Maulgar frappe les joueurs autour de lui."),
            spell(39144, "Le coup en arc frappe les joueurs placés devant Maulgar."),
            spell(16508, "Maulgar effraie les joueurs proches en fin de combat."),
            spell(26561, "Maulgar charge un joueur pendant sa seconde phase."),
        }, {killNPCIDs = {18831, 18834, 18835, 18832, 18836}}),
    encounter("Gruul le Tue-dragon", {19044}, 18698,
        "Le gronn devient de plus en plus puissant à mesure que le combat se prolonge.",
        {
            "Maintenez un second tank au contact, en deuxième position de menace. Sortez des zones d’éboulement.",
            "Quand le choc vous projette, éloignez-vous les uns des autres avant d’être pétrifiés. Regroupez-vous ensuite pour reprendre le combat.",
        }, {
            spell(36300, "Chaque croissance augmente les dégâts de Gruul."),
            spell(33813, "La frappe douloureuse vise un joueur au contact autre que sa cible principale."),
            spell(33525, "Le choc au sol disperse le raid et annonce la pétrification."),
            spell(33654, "Les joueurs pétrifiés infligent des dégâts à leurs voisins lorsqu’ils se libèrent."),
            spell(36240, "Des débris tombent sur une zone fixe. Sortez de cette zone."),
            spell(36297, "Gruul réduit brièvement les joueurs au silence. Anticipez les soins sur les tanks."),
        }),
}

-- Le repaire de Magtheridon
bosses[544] = {
    encounter("Magtheridon", {17257, 17256}, 18527,
        "Le seigneur des abîmes commence prisonnier des canalistes des Flammes infernales.",
        {
            "Éliminez les canalistes et interrompez leurs soins avant la libération de Magtheridon.",
            "Assignez des joueurs aux cinq cubes. Activez-les ensemble dès que commence son incantation de nova, puis utilisez un autre groupe au prochain cycle.",
            "Vers la fin du combat, soignez le raid après l’effondrement et quittez les zones de débris.",
        }, {
            spell(30616, "La nova inflige de lourds dégâts au raid si les cubes ne l’interrompent pas."),
            spell(30410, "Les cinq cubes canalisés simultanément emprisonnent Magtheridon."),
            spell(30657, "Le sol tremble et bouscule les joueurs à plusieurs reprises."),
            spell(36449, "L’effondrement de la salle touche tous les joueurs."),
            spell(44032, "Après avoir canalisé un cube, son utilisateur doit attendre avant d’en activer un autre."),
            spell(30541, "Une flamme persiste là où elle apparaît. Quittez la zone avant de reprendre votre placement."),
        }, {killNPCIDs = {17257}}),
}

-- La caverne du sanctuaire du Serpent
bosses[548] = {
    encounter("Hydross l’Instable", {21216}, 20162,
        "Cet élémentaire alterne une forme d’eau et une forme empoisonnée selon son emplacement.",
        {"Préparez un tank pour chaque forme. Traversez la limite avant que les marques ne deviennent trop lourdes. Laissez le nouveau tank reprendre la menace et récupérez les quatre élémentaires apparus pendant la transition."},
        {
            spell(38215, "La marque de l’eau augmente les dégâts de Givre subis."),
            spell(38219, "La marque corrompue augmente les dégâts de Nature subis."),
            spell(38235, "La tombe d’eau étourdit sa cible et peut atteindre ses voisins."),
            spell(38246, "La vase infecte un joueur et réduit les dégâts et soins qu’il prodigue."),
        }),
    encounter("Le Rôdeur d’En bas", {21217}, 20216,
        "Le rôdeur surgit de l’eau après qu’un pêcheur l’a attiré hors de son bassin.",
        {
            "Placez-vous autour du bassin. Évitez le jet rotatif en tournant devant lui ou en plongeant jusqu’à son passage.",
            "Lorsqu’il s’immerge, contrôlez et éliminez les nagas qui apparaissent sur les plateformes.",
        }, {
            spell(37429, "Un jet d’eau balaie l’arène lors de la rotation du rôdeur."),
            spell(37660, "Un tourbillon frappe et repousse les joueurs autour de lui."),
            spell(37478, "Un geyser frappe un joueur et peut projeter ses voisins."),
        }, {encounterType = "summoned"}),
    encounter("Leotheras l’Aveugle", {21215, 21875}, 20514,
        "Cet elfe de sang emprisonné alterne entre sa forme d’elfe et celle d’un démon.",
        {
            "Éliminez les canalistes pour le libérer. Écartez-vous pendant ses tourbillons et reprenez le boss après chacun d’eux.",
            "En forme démoniaque, isolez sa cible et terrassez votre propre démon intérieur si vous en recevez un.",
            "En fin de combat, gardez son ombre occupée pendant que le raid achève Leotheras.",
        }, {
            spell(37640, "Leotheras tourbillonne et fait saigner les joueurs atteints."),
            spell(37674, "Sous forme démoniaque, ses explosions renforcent la vulnérabilité au Feu."),
            spell(37676, "Certains joueurs affrontent un démon que leurs alliés ne peuvent tuer à leur place."),
            spell(37749, "Un joueur qui n’a pas vaincu son démon intérieur à temps se retourne contre le raid."),
        }, {killNPCIDs = {21215}}),
    encounter("Seigneur des fonds Karathress", {21214, 21964, 21965, 21966}, 20662,
        "Le chef naga combat avec trois gardes dont il récupère les pouvoirs à leur mort.",
        {"Attribuez une cible à chaque tank. Interrompez les soins de Caribdis, détruisez les totems de Marevess et gardez les bêtes de Squallis à l’écart avant de terminer Karathress."},
        {
            spell(38441, "Un éclair de Karathress frappe un joueur qui utilise du mana."),
            spell(38330, "Caribdis tente de soigner un naga proche."),
            spell(38236, "Le totem de Marevess inflige de lourds dégâts de Feu aux joueurs qui l’entourent."),
            spell(38449, "Karathress devient plus dangereux s’il est affaibli avant la mort de ses gardes."),
            spell(38358, "Caribdis projette et gèle les joueurs proches. Placez les autres tanks à distance de son groupe."),
        }, {killNPCIDs = {21214}}),
    encounter("Morogrim Marcheur-des-flots", {21213}, 20739,
        "Le géant appelle des murlocs et enferme des joueurs dans des tombes d’eau.",
        {
            "Orientez la vague loin du raid et préparez les soins sur les cibles emportées par les tombes.",
            "Après le tremblement de terre, récupérez les deux groupes de murlocs. En fin de combat, évitez les globules d’eau qui poursuivent les joueurs.",
        }, {
            spell(37730, "La vague de marée frappe dans le cône devant le boss."),
            spell(38023, "Une tombe d’eau entraîne un joueur vers une mare puis éclate."),
            spell(37764, "Le tremblement de terre annonce les vagues de murlocs."),
            spell(37854, "En fin de combat, les globules d’eau poursuivent des joueurs. Écartez-vous de leur trajectoire."),
        }),
    encounter("Dame Vashj", {21212}, 20748,
        "La commandante naga protège sa plateforme avec quatre générateurs.",
        {
            "Répartissez le raid pour isoler les charges statiques et libérez les joueurs entravés.",
            "Quand Vashj monte sur la plateforme, éliminez les élémentaires souillés et passez leurs noyaux jusqu’aux générateurs. Interceptez les élémentaires qui avancent vers Vashj et gardez les trotteurs loin du groupe.",
            "Après la chute de la barrière, reprenez Vashj et déplacez-vous dès que les sporoptères empoisonnent le sol.",
        }, {
            spell(38280, "Une charge statique blesse son porteur et les joueurs à proximité."),
            spell(38112, "La barrière rend Vashj insensible tant que les générateurs fonctionnent."),
            spell(38574, "Les sporoptères contaminent des zones au sol en fin de combat."),
            spell(38509, "Une décharge étourdit la cible de Vashj. Les tanks anticipent une perte temporaire de contrôle."),
            spell(38316, "Des racines immobilisent les joueurs proches et leur infligent des dégâts de Nature."),
            spell(38145, "Pendant la barrière, Vashj lance des éclairs dans un cône devant elle."),
        }),
}

-- L’Œil du Donjon de la Tempête
bosses[550] = {
    encounter("Al’ar", {19514}, 18945,
        "Le phénix vole de plateforme en plateforme, puis renaît au centre de la salle.",
        {
            "Répartissez les tanks pour qu’Al’ar trouve une cible au contact quand il change de perchoir. Quittez les plateformes pendant ses plumes de flammes.",
            "Après sa renaissance, échangez les tanks lorsque l’armure fond. Regroupez-vous pour partager l’impact du plongeon, puis éloignez-vous des braises sur le point d’exploser.",
        }, {
            spell(34229, "Les plumes de flammes menacent les plateformes supérieures."),
            spell(35410, "L’armure de la cible principale fond pendant la deuxième phase."),
            spell(35181, "Le plongeon répartit ses dégâts entre les joueurs proches de l’impact."),
            spell(34341, "La mort d’une braise libère une explosion autour d’elle."),
            spell(34121, "Lorsqu’aucun joueur n’est au contact en phase de perchoirs, Al’ar frappe le raid et accroît sa vulnérabilité au Feu."),
        }),
    encounter("Saccageur du Vide", {19516}, 18951,
        "Un colosse mécanique tire des orbes sur les joueurs éloignés.",
        {"Déplacez-vous quand un orbe se dirige vers votre position. Gardez plusieurs tanks en tête de menace pour reprendre le colosse après ses coups de recul."},
        {
            spell(34172, "Un orbe explose à destination et réduit au silence les joueurs touchés."),
            spell(34162, "Le saccageur martèle le sol et blesse les joueurs proches."),
            spell(25778, "Un coup projette le tank et réduit sa menace."),
        }),
    encounter("Grande astromancienne Solarian", {18805}, 18239,
        "Solarian déchaîne les Arcanes et appelle des renforts avant de prendre une forme du Vide.",
        {
            "Éloignez-vous du raid si vous êtes marqué par sa colère. Quand elle disparaît, regroupez les agents et interrompez les prêtres.",
            "En forme du Vide, gardez la cible principale soignée et préparez-vous à son cri de peur.",
        }, {
            spell(42783, "La colère finit par projeter sa cible et les joueurs proches."),
            spell(33031, "Solarian canalise des projectiles arcaniques sur un joueur."),
            spell(39117, "Solarian se transforme en créature du Vide."),
            spell(34322, "Sous forme du Vide, elle disperse les joueurs proches par la peur."),
            spell(39329, "Sous forme du Vide, Solarian inflige de lourds dégâts d’Ombre à sa cible principale."),
        }),
    encounter("Kael’thas Haut-Soleil", {19622}, 20023,
        "Le prince rassemble ses quatre conseillers et des armes enchantées.",
        {
            "Éliminez les conseillers en prévoyant leurs emplacements de réveil. Détruisez les armes animées, équipez-les, puis affrontez la cour revenue à la vie.",
            "Au sol, détruisez les phénix et leurs œufs. Brisez rapidement le bouclier pour interrompre l’explosion pyrotechnique.",
            "En apesanteur, espacez-vous et éloignez-vous des vapeurs du Néant pour réduire les dégâts des rayons.",
        }, {
            spell(36450, "Kael’thas rend la vie à ses quatre conseillers."),
            spell(36815, "La barrière absorbe les dégâts et empêche les interruptions tant qu’elle tient."),
            spell(36819, "L’explosion pyrotechnique inflige d’énormes dégâts à sa cible."),
            spell(35941, "La gravité s’inverse et le raid peut se déplacer en trois dimensions."),
            spell(36797, "Kael’thas prend temporairement le contrôle de joueurs. Libérez les victimes avec la dague enchantée récupérée sur les armes."),
            spell(36735, "Une zone annonce un choc de flammes. Éloignez-vous avant qu’il ne frappe."),
        }),
}

-- Le Temple noir
bosses[564] = {
    encounter("Grand seigneur de guerre Naj’entus", {22887}, 21174,
        "Le seigneur naga projette des épines et se protège derrière un bouclier de marée.",
        {"Retirez l’épine du joueur empalé et conservez-la. Remontez les points de vie du raid avant de lancer l’épine contre le bouclier, car sa rupture blesse tout le groupe."},
        {
            spell(39837, "Une épine empale un joueur jusqu’à ce qu’un allié la retire."),
            spell(39872, "Le bouclier protège Naj’entus et lui rend des points de vie."),
            spell(39878, "La rupture du bouclier inflige de lourds dégâts de Givre au raid."),
            spell(39835, "Les épines blessent leurs cibles et les joueurs à proximité. Espacez le raid."),
        }),
    encounter("Supremus", {22898}, 21145,
        "Cet infernal alterne entre un combat au contact et la poursuite de cibles isolées.",
        {
            "Au contact, gardez un second tank en bonne santé pour encaisser la frappe haineuse. Évitez les traînées de flammes.",
            "Pendant la poursuite, éloignez-vous du boss lorsqu’il vous fixe et contournez les volcans. Les tanks reprennent Supremus à la fin de la phase.",
        }, {
            spell(41926, "La frappe haineuse privilégie une cible au contact avec beaucoup de points de vie. Préparez un tank supplémentaire pour l’encaisser."),
            spell(40980, "Des flammes traversent le sol sur une ligne."),
            spell(40276, "Un volcan crée une zone dangereuse pendant la poursuite."),
        }),
    encounter("Ombre d’Akama", {22841, 23421, 23215}, 21357,
        "Des membres des Cendrelangues retiennent l’ombre captive et envoient des renforts.",
        {
            "Tenez les entrées pendant que le raid élimine les canalistes et les sorciers qui entretiennent les liens.",
            "Une fois l’ombre libérée, abattez-la avant qu’elle ne terrasse Akama.",
        }, {
            spell(40401, "Les canalistes entretiennent le lien qui immobilise l’ombre."),
            spell(40607, "Quand elle est libre, l’ombre fixe Akama et se dirige vers lui."),
        }, {killNPCIDs = {22841}}),
    encounter("Teron Fielsang", {22871}, 21254,
        "Le chevalier de la mort transforme périodiquement un joueur en esprit vengeur.",
        {"Éloignez-vous du raid si vous êtes marqué par l’ombre de la mort. Sous forme d’esprit, enchaînez le contrôle et les attaques de zone pour détruire les assemblages avant leur arrivée dans le groupe."},
        {
            spell(40251, "La marque tue sa cible après un délai et la fait revenir sous forme d’esprit."),
            spell(40175, "L’esprit vengeur immobilise les assemblages proches."),
            spell(40314, "L’esprit projette une volée contre les assemblages."),
            spell(40239, "Un effet de Feu blesse lourdement un joueur au fil du temps."),
            spell(40157, "L’esprit ralentit un assemblage à distance, en attendant de pouvoir l’immobiliser à nouveau."),
            spell(40243, "Les cibles affectées subissent davantage de dégâts d’Ombre."),
        }),
    encounter("Gurtogg Fièvresang", {22948}, 21443,
        "Le gangr’orc alterne des saignements sur le raid et une fixation sur un joueur.",
        {
            "Faites alterner les groupes à distance pour répartir le saignement. Échangez les tanks quand la blessure acide se cumule.",
            "Pendant la rage gangrenée, concentrez les soins sur le joueur fixé et éloignez-vous des attaques frontales.",
        }, {
            spell(42005, "Le sang bouillonnant frappe les joueurs les plus éloignés."),
            spell(40484, "La blessure acide se cumule sur la cible principale."),
            spell(40604, "La rage gangrenée renforce un joueur que Gurtogg pourchasse."),
            spell(40593, "Au début de la rage, un geyser acide blesse les joueurs près de la cible choisie."),
        }),
    encounter("Reliquaire des âmes", {23420, 23418, 23419, 22856}, 21484,
        "Trois essences se succèdent dans le reliquaire, chacune avec une aura différente.",
        {
            "Souffrance : alternez les joueurs les plus proches pour répartir les fixations. Les soins directs sont alors supprimés.",
            "Désir : dissipez le bouclier runique pour pouvoir interrompre les chocs spirituels. Gardez une marge de vie face aux dégâts renvoyés par l’aura.",
            "Colère : écartez-vous des cibles de la rancune et terminez l’essence avant que les dégâts croissants ne submergent les soigneurs.",
        }, {
            spell(41292, "L’aura de souffrance empêche les soins et réduit les protections physiques."),
            spell(41350, "L’aura de désir réduit progressivement le mana disponible et renvoie des dégâts."),
            spell(41426, "Un choc spirituel perturbe les incantations."),
            spell(41337, "L’aura de colère devient plus dangereuse avec le temps."),
            spell(41431, "Le bouclier absorbe des dégâts et protège l’essence de Désir des interruptions."),
        }, {killNPCIDs = {23420}}),
    encounter("Mère Shahraz", {22947}, 21252,
        "La shivarra combine des rayons d’ombre, une attaque partagée entre les tanks et des téléportations.",
        {"Gardez les tanks groupés pour partager le coup de sabre. Si l’attraction vous téléporte auprès d’autres joueurs, éloignez-vous d’eux dans des directions différentes."},
        {
            spell(40810, "Le coup de sabre répartit de lourds dégâts entre les cibles proches du tank."),
            spell(40869, "L’attraction téléporte plusieurs joueurs ensemble."),
            spell(40871, "Les joueurs téléportés s’infligent des dégâts tant qu’ils restent proches."),
        }),
    encounter("Conseil illidari", {22949, 22950, 22951, 22952, 23426}, 21416,
        "Quatre conseillers elfes de sang se partagent les dégâts et se soutiennent mutuellement.",
        {"Séparez les conseillers et gardez un mage à distance sur Zerevor. Interrompez les soins de Malande, sortez des zones de magie et surveillez les protections que Gathios pose sur ses alliés."},
        {
            spell(41455, "Le cercle de soins de Malande rend des points de vie aux conseillers."),
            spell(41481, "Zerevor enflamme une zone que le raid doit quitter."),
            spell(41451, "Gathios peut protéger un allié contre les sorts."),
            spell(41485, "Le poison de Veras blesse une cible avant son attaque suivante."),
        }, {killNPCIDs = {22949, 22950, 22951, 22952}}),
    encounter("Illidan Hurlorage", {22917}, 21135,
        "Illidan projette ses glaives, prend une forme démoniaque et retrouve Maiev au cours du combat.",
        {
            "Au sol, placez-vous derrière lui. Évitez les marques de feu et éloignez les joueurs parasités avant l’arrivée de leurs ombrefiels.",
            "Dans les airs, répartissez les tanks sur les deux flammes d’Azzinoth près de leurs glaives et quittez le passage du rayon.",
            "Sous forme démoniaque, espacez-vous et éliminez les démons d’ombre. Au retour d’Illidan au sol, profitez des pièges de Maiev pour le maîtriser.",
        }, {
            spell(40904, "Illidan draine la vie des joueurs placés devant lui pour se soigner."),
            spell(39908, "Le rayon oculaire laisse une traînée dangereuse sur sa trajectoire."),
            spell(41078, "Sous forme démoniaque, Illidan projette de l’ombre sur sa cible et ses voisins."),
            spell(40693, "Les pièges de Maiev peuvent enfermer temporairement Illidan."),
            spell(41917, "Un parasite inflige des dégâts d’Ombre, puis libère des ombrefiels. Éloignez-vous avant qu’ils apparaissent."),
            spell(41126, "Sous forme démoniaque, Illidan déclenche un éclat de flammes autour des joueurs. Espacez-vous pour limiter le recouvrement."),
        }),
}

-- Le plateau du Puits de soleil
bosses[580] = {
    encounter("Kalecgos et Sathrovarr", {24850, 24892, 24891}, 23345,
        "Le raid affronte le dragon dans un monde et le démon qui le corrompt dans l’autre.",
        {
            "Répartissez des équipes avec tanks et soigneurs pour franchir les portails spectraux à tour de rôle. Les joueurs récemment revenus doivent attendre avant de pouvoir y retourner.",
            "Équilibrez les dégâts infligés au dragon et au démon. Dans le monde spectral, soignez Kalec et gérez les malédictions avant de conclure.",
        }, {
            spell(44869, "L’explosion spectrale transporte sa cible et crée un portail pour les joueurs proches."),
            spell(45018, "La rafale arcanique accroît les dégâts arcaniques reçus dans la salle du dragon."),
            spell(44799, "Le souffle de givre frappe les cibles devant Kalecgos."),
            spell(45032, "La malédiction de Sathrovarr inflige des dégâts qui augmentent avec le temps."),
        }, {killNPCIDs = {24892}}),
    encounter("Brutallus", {24882}, 22711,
        "Le seigneur des abîmes éprouve les tanks et inflige des brûlures contagieuses.",
        {"Divisez le raid en deux équipes devant le boss. Alternez les équipes qui partagent les dégâts du météore. Les joueurs brûlés s’écartent et les tanks échangent Brutallus autour des piétinements."},
        {
            spell(45150, "Le météore répartit ses dégâts devant Brutallus et augmente les dégâts de Feu subis."),
            spell(45141, "La brûlure s’aggrave avec le temps et se transmet aux joueurs trop proches."),
            spell(45185, "Le piétinement réduit fortement l’armure de la cible principale."),
        }),
    encounter("Gangrebrume", {25038}, 22838,
        "La dragonne alterne des phases au sol et des passages aériens au-dessus du raid.",
        {
            "Au sol, espacez-vous pour limiter l’encapsulation. Dissipez la nova de gaz et protégez le tank quand il est corrodé.",
            "En vol, éloignez les traînées de vapeur avant d’éliminer leurs squelettes. Repérez la bande que la dragonne s’apprête à survoler et quittez-la avant la brume.",
        }, {
            spell(45855, "La nova applique un effet néfaste au raid, à dissiper rapidement."),
            spell(45661, "L’encapsulation immobilise un joueur et blesse ceux qui l’entourent."),
            spell(45866, "La corrosion augmente temporairement les dégâts physiques reçus par le tank."),
            spell(45717, "La brume de corruption retourne les joueurs touchés contre le raid."),
        }),
    encounter("Jumelles érédars", {25166, 25165}, 23334,
        "Alythess et Sacrocingle combinent des attaques de Feu et d’Ombre.",
        {
            "Séparez les jumelles et organisez une prise de menace à distance sur Alythess. Écartez-vous des joueurs visés par la conflagration.",
            "Les dégâts de Feu dissipent la marque d’Ombre, et les dégâts d’Ombre dissipent la marque de Feu. Une fois la première jumelle vaincue, la survivante récupère certaines de ses attaques et porte le butin de la rencontre.",
        }, {
            spell(45342, "La conflagration désoriente sa cible et enflamme les joueurs proches."),
            spell(45329, "La nova d’ombre frappe autour de sa cible."),
            spell(45347, "L’empreinte d’ombre gêne de plus en plus les soins sur son porteur."),
            spell(45348, "L’empreinte de flammes inflige des dégâts croissants."),
        }, {killNPCIDs = {25166, 25165}}),
    encounter("M’uru et Entropius", {25741, 25840}, 23404,
        "M’uru ouvre des portails puis cède la place à Entropius.",
        {
            "Tenez les deux entrées contre les elfes de sang et éliminez les sentinelles. Dissipez l’aura des démons sombres avant qu’ils n’atteignent leur cible.",
            "Face à Entropius, évitez les trous noirs et éloignez-vous des zones de ténèbres. Accélérez les dégâts pour limiter le nombre de salves d’énergie négative.",
        }, {
            spell(46009, "L’énergie négative blesse plusieurs joueurs du raid."),
            spell(46282, "Un trou noir se déplace et attire les joueurs à proximité."),
            spell(46269, "Les ténèbres créent une zone à quitter et annoncent de nouveaux démons sombres."),
        }, {killNPCIDs = {25840}}),
    encounter("Kil’jaeden", {25315}, 23200,
        "Le chef de la Légion surgit du Puits de soleil et invoque des reflets des joueurs.",
        {
            "Détruisez les orbes agressives et rassemblez les reflets pour les éliminer. Les porteurs de floraison de feu s’éloignent du raid.",
            "Désignez les joueurs qui prendront le contrôle des drakes bleus. Regroupez-vous brièvement sous leur protection à la fin de l’incantation des ténèbres.",
            "À mesure que le combat s’intensifie, évitez les impacts d’Armageddon et conservez les protections pour le prochain passage des ténèbres.",
        }, {
            spell(45641, "La floraison inflige des dégâts de Feu autour de plusieurs joueurs."),
            spell(45892, "Kil’jaeden fait apparaître des reflets hostiles qui imitent un joueur."),
            spell(46605, "L’incantation des ténèbres annonce un impact mortel sans protection."),
            spell(45909, "Un projectile d’Armageddon frappe la zone marquée au sol."),
            spell(45848, "Le pilote d’un drake bleu protège les alliés proches. Rassemblez-vous sous le bouclier pour encaisser les ténèbres."),
        }),
}

-- Sommet d’Hyjal
bosses[534] = {
    encounter("Rage Froidhiver", {17767}, 17444,
        "La liche arrive après les vagues à la base de l’Alliance. Ne laissez pas ses effets de givre vous immobiliser dans une zone dangereuse.",
        {
            "Pendant les vagues, rassemblez les monstres près des défenseurs pour profiter de leur soutien avant de vous écarter pour le boss.",
            "Évacuez Mort et décomposition aussitôt. Anticipez les soins sur un joueur étourdi par le Trait de glace.",
        }, {
            spell(31258, "Une zone d’ombre persiste au sol. Sortez de son rayon."),
            spell(31249, "Le trait étourdit sa cible et lui inflige des dégâts de givre immédiats puis périodiques."),
            spell(31250, "La nova immobilise les personnages proches."),
        }),
    encounter("Anetheron", {17808}, 21069,
        "Le seigneur de l’effroi perturbe les soigneurs et appelle des infernaux imposants. Répartissez les soigneurs entre plusieurs secteurs.",
        {
            "Séparez-vous pour limiter l’Essaim putride et le sommeil. Les soigneurs indemnes couvrent ceux dont les soins sont affaiblis.",
            "Le joueur ciblé par le météore s’écarte. Un tank intercepte l’infernal loin du boss et des autres joueurs.",
        }, {
            spell(31306, "L’Essaim putride frappe les joueurs devant Anetheron et réduit les soins qu’ils prodiguent."),
            spell(31298, "Le sommeil touche les ennemis dans une petite zone."),
            spell(31299, "Un infernal imposant descend sur le joueur ciblé."),
            spell(31304, "L’infernal brûle les joueurs à proximité tant qu’il reste en vie."),
            spell(31317, "Les attaques de mêlée d’Anetheron lui rendent des points de vie."),
        }),
    encounter("Kaz’rogal", {17888}, 17886,
        "Le garde funeste attaque le camp de la Horde. Sa marque rend le mana aussi important que la vie de chaque lanceur de sorts.",
        {
            "À l’arrivée du boss, désignez les personnages qui partagent son attaque frontale avec le tank. Les autres restent sur les flancs.",
            "Économisez et restaurez votre mana avant chaque marque. Si vous risquez l’explosion, écartez-vous des autres joueurs.",
        }, {
            spell(31436, "L’enchaînement malveillant répartit les dégâts entre les cibles touchées."),
            spell(31447, "La marque draine le mana et provoque une explosion autour de toute cible dont la réserve est insuffisante."),
            spell(31480, "Le piétinement étourdit les joueurs proches."),
        }),
    encounter("Azgalor", {17842}, 18526,
        "Le seigneur des abîmes menace le camp de la Horde avec ses pluies de feu et les gardes funestes qui remplacent ses victimes.",
        {
            "Gardez le tank et le boss tournés hors du raid. Sortez des pluies de feu et anticipez le silence avec des effets de soins persistants.",
            "Si vous recevez Funeste destin, rejoignez le tank chargé des gardes funestes pour qu’il puisse saisir le renfort dès son apparition.",
        }, {
            spell(31340, "Une pluie de feu inflige des dégâts répétés dans une zone."),
            spell(31344, "Le hurlement réduit au silence les joueurs atteints. Posez les soins persistants avant cette interruption."),
            spell(31347, "Funeste destin tue sa cible à l’expiration et fait apparaître un garde funeste inférieur."),
        }),
    encounter("Archimonde", {17968}, 20939,
        "Le démon attaque près de l’Arbre-Monde. Une mort peut donner à Archimonde une charge d’âme dangereuse pour le raid.",
        {
            "Quittez la trajectoire des traînées de feu avant la peur et dissipez les malédictions. Gardez un combattant au contact d’Archimonde.",
            "Après une projection en l’air, ralentissez votre chute avec les Larmes de la déesse offertes à proximité.",
            "À faible vie, les feux follets interviennent et la protection d’Élune couvre le raid pendant la fin du combat.",
        }, {
            spell(31969, "Le feu funeste se déplace et brûle les joueurs sur son trajet."),
            spell(31972, "Une malédiction inflige des dégâts d’ombre périodiques. Dissipez-la."),
            spell(32014, "La déflagration d’air projette en hauteur les joueurs proches de sa cible."),
            spell(31970, "La peur peut faire courir le raid dans les feux encore actifs."),
            spell(38528, "La protection d’Élune protège les joueurs à l’arrivée des feux follets."),
            spell(32053, "Une charge d’âme libère des dégâts de Feu et réduit les joueurs au silence."),
            spell(32054, "Une charge d’âme blesse le raid et augmente les dégâts que les joueurs subissent."),
            spell(32057, "Une charge d’âme draine du mana et inflige des dégâts de Nature périodiques."),
        }),
}

-- Zul’Aman
bosses[568] = {
    encounter("Nalorakk", {23576}, 21631,
        "L’avatar de l’ours alterne entre sa forme de troll et celle d’ours. Les tanks se relaient pour que le saignement ne soit pas amplifié.",
        {
            "En troll, faites partager le balayage entre les deux tanks. Les autres joueurs évitent de se regrouper avec la cible la plus éloignée.",
            "Au passage en ours, échangez les tanks pour éviter de cumuler Mutilation et saignements. Anticipez les soins avant le rugissement.",
        }, {
            spell(42384, "Le balayage brutal répartit les dégâts entre les cibles touchées."),
            spell(42389, "La mutilation rend les saignements beaucoup plus dangereux pour sa cible."),
            spell(42402, "Nalorakk charge, blesse et repousse les joueurs autour de sa cible."),
            spell(42397, "En forme d’ours, une attaque fait saigner le tank."),
            spell(42398, "Le rugissement blesse et réduit au silence les joueurs proches."),
        }),
    encounter("Akil’zon", {23574}, 21630,
        "L’avatar de l’aigle alterne entre des attaques qui punissent le regroupement et un orage qui impose de se rassembler.",
        {
            "Écartez-vous en temps normal pour limiter les dégâts statiques. Quand un joueur est soulevé au centre de l’orage, rejoignez l’abri sous lui.",
            "Répartissez-vous de nouveau après la tempête et éliminez les aigles qui interrompent les lanceurs de sorts.",
        }, {
            spell(43622, "La perturbation statique frappe autour de sa cible et rend plus vulnérable aux dégâts de nature."),
            spell(43648, "L’orage frappe les joueurs hors de son œil. L’abri se trouve sous la cible soulevée."),
            spell(43621, "Une rafale projette un joueur en l’air."),
            spell(44732, "Un aigle plonge sur sa cible et la frappe."),
        }),
    encounter("Jan’alai", {23578}, 21633,
        "L’avatar du faucon-dragon transforme son plateau en champ de mines et fait éclore les œufs de part et d’autre.",
        {
            "Laissez un éleveur faire éclore une partie des œufs, puis ramenez les jeunes faucons près d’un tank. Réduisez le nombre d’œufs avant l’éclosion finale.",
            "Dès que Jan’alai replace le raid au centre, repérez les espaces libres entre les bombes et rejoignez-les avant la détonation.",
        }, {
            spell(43140, "Son souffle de flammes brûle dans un cône."),
            spell(42630, "Les bombes de feu explosent après un court délai."),
            spell(43144, "À faible vie, Jan’alai fait éclore tous les œufs restants."),
            spell(43299, "Les jeunes faucons infligent des dégâts et cumulent une vulnérabilité au feu."),
        }),
    encounter("Halazzi", {23577, 24144, 24143}, 21632,
        "L’avatar du lynx se sépare périodiquement en troll et esprit. Gardez le combat sous contrôle lorsqu’il change de forme.",
        {
            "En forme fusionnée, les tanks se placent ensemble devant le boss pour partager le coup de sabre. Les autres attaquent des flancs.",
            "Pendant la séparation, le second tank s’occupe de l’esprit. Concentrez les dégâts sur une seule cible et détruisez les totems de foudre.",
        }, {
            spell(43267, "Le coup de sabre répartit de lourds dégâts entre les cibles touchées."),
            spell(44054, "Le changement de forme inflige des dégâts de nature au raid."),
            spell(43302, "Un totem de foudre attaque périodiquement les joueurs proches."),
            spell(43303, "L’horion de flammes laisse une brûlure que vous pouvez dissiper."),
            spell(43305, "L’horion de terre interrompt l’incantation du personnage touché."),
        }, { killNPCIDs = {23577} }),
    encounter("Seigneur des maléfices Malacrass", {24239}, 22332,
        "Malacrass est accompagné de quatre auxiliaires et emprunte les pouvoirs des classes qui l’affrontent.",
        {
            "Contrôlez les auxiliaires compatibles avec vos sorts et éliminez les autres dans l’ordre prévu avant de concentrer les dégâts sur Malacrass.",
            "Préparez les soins de groupe pour les Traits spirituels. Quand il copie un joueur, surveillez les soins, les contrôles et les zones de dégâts qu’il obtient.",
        }, {
            spell(43383, "Les traits spirituels infligent une série de dégâts d’ombre à tout le groupe."),
            spell(44131, "Le drain de puissance réduit les dégâts infligés par le raid et augmente ceux de Malacrass."),
            spell(43501, "Malacrass emprunte les pouvoirs de la classe du joueur ciblé."),
        }),
    encounter("Zul’jin", {23863}, 21899,
        "Le chef amani absorbe successivement quatre esprits animaux. Anticipez chaque transition et adaptez votre placement à la forme active.",
        {
            "Troll : quittez le tourbillon et soignez entièrement les victimes du lancer sanglant.",
            "Ours : dissipez la paralysie du tank et des soigneurs avant qu’elle ne provoque un étourdissement.",
            "Aigle : évitez les vortex et limitez les sorts non essentiels, car les incantations déclenchent des décharges.",
            "Lynx : soignez en priorité le joueur pris pour cible par la rafale de griffes.",
            "Faucon-dragon : évitez les piliers au sol et ne restez jamais devant le souffle.",
        }, {
            spell(17207, "En troll, le tourbillon blesse les joueurs proches."),
            spell(43093, "Le lancer provoque un saignement jusqu’à ce que sa cible soit entièrement soignée."),
            spell(43095, "En ours, la paralysie progressive étourdit sa cible si elle persiste."),
            spell(43983, "En aigle, la tempête inflige une décharge à chaque incantation."),
            spell(43149, "En lynx, Zul’jin charge puis frappe rapidement une cible."),
            spell(43213, "En faucon-dragon, le tourbillon de flammes augmente la vulnérabilité au feu."),
            spell(43216, "Un pilier de feu apparaît au sol."),
            spell(43153, "En lynx, Zul’jin se rue sur plusieurs cibles et leur laisse un saignement."),
            spell(43215, "En faucon-dragon, Zul’jin souffle des flammes dans un cône devant lui."),
        }),
}

-- Karazhan
bosses[532] = {
    encounter("Attumen le Veneur", {16152, 15550, 16151}, 16040,
        "Minuit attend dans l’écurie. Son cavalier le rejoint dès qu’il perd ses premiers points de vie.",
        {
            "Nettoyez l’écurie avant d’engager Minuit, puis utilisez deux tanks pour tenir le cavalier et sa monture séparément.",
            "Quand Attumen remonte à cheval, laissez le tank reprendre la menace et tournez le cavalier loin du raid.",
        }, {
            spell(29832, "Frappe sa cible et les personnages proches."),
            spell(29833, "Une malédiction diminue les chances de toucher. Dissipez-la."),
            spell(29847, "Attumen monté charge un personnage."),
        }, {optional = true, killNPCIDs = {16152}}),
    encounter("Hyakiss la Rôdeuse", {16179}, 15938,
        "Un des trois adversaires possibles du quartier des domestiques. Hyakiss se dissimule parmi les araignées.",
        {"Débarrassez le sous-sol de ses habitants pour faire apparaître un des trois adversaires. Surveillez le tank quand le venin fragilise son armure."}, {
            spell(29901, "La morsure applique un poison qui réduit l’armure et inflige des dégâts de Nature."),
            spell(29896, "La toile étourdit un personnage."),
        }, {optional = true, variantGroup = "karazhan-basement", encounterType = "rare"}),
    encounter("Shadikith le glisseur", {16180}, 16053,
        "Un des trois adversaires possibles du quartier des domestiques. Cette chauve-souris perturbe les soigneurs et repousse les personnages proches.",
        {"Éloignez les lanceurs de sorts de sa zone de silence et donnez au tank une paroi contre laquelle se placer."}, {
            spell(29904, "La décharge sonore interrompt les incantations autour de Shadikith."),
            spell(29905, "Le battement d’ailes inflige des dégâts et repousse en cône."),
            spell(29903, "Shadikith fond sur un personnage."),
        }, {optional = true, variantGroup = "karazhan-basement", encounterType = "rare"}),
    encounter("Rodak le ravageur", {16181}, 16054,
        "Un des trois adversaires possibles du quartier des domestiques. Ce prédateur entaille sa cible à plusieurs reprises.",
        {"Éloignez Rodak des groupes encore en vie pour éviter de les attirer lorsque la peur disperse les joueurs. Les soigneurs compensent le saignement."}, {
            spell(29906, "Porte un coup puissant et inflige des dégâts de saignement sur la durée."),
            spell(29321, "Effraie les joueurs qui se trouvent près de Rodak."),
        }, {optional = true, variantGroup = "karazhan-basement", encounterType = "rare"}),
    encounter("Moroes", {15687}, 16540,
        "L’intendant du banquet combat accompagné de quatre invités choisis parmi les morts-vivants de la salle.",
        {
            "Contrôlez une partie des invités et éliminez les autres en donnant la priorité aux soins dangereux.",
            "Prévoyez un second tank pour reprendre Moroes quand il surine sa cible. Gardez les personnages victimes du garrot en vie jusqu’à la fin du combat.",
        }, {
            spell(29425, "Surine la cible actuelle et force les tanks à se relayer."),
            spell(34694, "Aveugle un personnage avec un poison dissipable."),
            spell(37066, "Après sa disparition, Moroes garrotte un personnage. Le saignement persiste longtemps."),
            spell(37023, "À faible santé, Moroes entre en frénésie. Anticipez les dégâts sur les tanks."),
        }),
    encounter("Damoiselle de vertu", {16457}, 16198,
        "La Damoiselle combine des dégâts sacrés autour d’elle et une incapacité qui touche le raid.",
        {"Répartissez les personnages à distance, dissipez le feu sacré et prévoyez un moyen de tenir le tank pendant la repentance."}, {
            spell(29522, "Brûle un personnage et laisse un effet magique persistant."),
            spell(29511, "Neutralise les personnages touchés jusqu’à ce qu’ils subissent des dégâts ou que l’effet expire."),
            spell(32445, "Inflige des dégâts sacrés croissants aux cibles proches atteintes successivement."),
        }, {optional = true}),
    encounter("Opéra : Le Grand Méchant Loup", {17521}, 17053,
        "L’une des trois représentations de l’Opéra. Le loup choisit une proie et la poursuit autour de la scène.",
        {"Le personnage transformé longe les bords de la scène sans couper devant le loup. Les autres s’écartent du trajet et le tank se tient prêt à reprendre le boss."}, {
            spell(30768, "Transforme un personnage en Petit Chaperon rouge et en fait la cible du loup."),
            spell(30752, "Effraie les personnages proches."),
            spell(30761, "Étourdit les personnages dans un arc frontal."),
        }, {variantGroup = "karazhan-opera", encounterType = "event"}),
    encounter("Opéra : Le Magicien d’Oz", {18168, 17535, 17546, 17543, 17547, 17548}, 17550,
        "L’une des trois représentations de l’Opéra. La Mégère entre en scène après la défaite de Dorothée et de ses compagnons.",
        {
            "Contrôlez Graou avec la peur et brûlez l’Homme de paille pour interrompre ses attaques. Faites courir Tête de fer-blanc à mesure qu’il rouille.",
            "Quand la Mégère entre, espacez les personnages et contournez les cyclones qui traversent la scène.",
        }, {
            spell(31075, "L’Homme de paille panique lorsqu’il prend feu."),
            spell(31086, "La rouille ralentit progressivement Tête de fer-blanc."),
            spell(32334, "Le cyclone projette périodiquement les personnages proches."),
            spell(32337, "La chaîne d’éclairs de la Mégère rebondit de cible en cible."),
        }, {variantGroup = "karazhan-opera", killNPCIDs = {18168}, encounterType = "event"}),
    encounter("Opéra : Romulo et Julianne", {17534, 17533}, 17068,
        "L’une des trois représentations de l’Opéra. Les deux acteurs combattent successivement, puis ensemble.",
        {
            "Interrompez les soins de Julianne. Dissipez les effets qui renforcent les adversaires lorsque votre groupe en a la possibilité.",
            "Dans le dernier acte, baissez les points de vie des deux acteurs en parallèle et achevez-les presque simultanément.",
        }, {
            spell(30878, "Julianne rend des points de vie à un allié."),
            spell(30887, "Julianne gagne en vitesse et en dégâts physiques."),
            spell(30841, "Romulo gagne en vitesse d’attaque et en puissance physique."),
            spell(30951, "Permet aux acteurs de récupérer leurs points de vie s’ils ne sont pas vaincus ensemble."),
        }, {variantGroup = "karazhan-opera", killNPCIDs = {17534, 17533}, encounterType = "event"}),
    encounter("Le Conservateur", {15691}, 16958,
        "Le gardien de la Ménagerie dépense son mana pour invoquer des étincelles, puis le récupère avec Évocation.",
        {
            "Éliminez les étincelles à mesure qu’elles apparaissent et écartez-vous pour limiter leurs dégâts.",
            "Conservez vos techniques offensives pour Évocation. À faible santé, le Conservateur passe en frénésie.",
        }, {
            spell(30383, "Frappe lourdement un personnage qui génère beaucoup de menace."),
            spell(30254, "Récupère du mana en subissant davantage de dégâts."),
            spell(30403, "Le Conservateur accélère ses attaques en fin de combat."),
        }),
    encounter("Terestian Malsabot", {15688, 17229}, 11343,
        "Le satyre combat avec Kil’rek et ouvre des portails qui laissent passer des diablotins.",
        {
            "Regroupez les diablotins autour de Terestian pour les éliminer avec des attaques de zone.",
            "Le raid se tourne immédiatement vers les chaînes à chaque sacrifice. La mort de Kil’rek affaiblit brièvement Terestian.",
        }, {
            spell(30115, "Immobilise un personnage sacrifié et draine sa vie."),
            spell(30120, "Invoque les chaînes à détruire pour interrompre le sacrifice."),
            spell(30065, "Terestian subit davantage de dégâts quand son pacte est rompu."),
        }, {optional = true, killNPCIDs = {15688}}),
    encounter("Ombre d’Aran", {16524}, 16621,
        "L’esprit du père de Medivh alterne les sorts de feu, de givre et d’arcanes dans sa bibliothèque.",
        {
            "Interrompez ses sorts directs et sortez du blizzard. Éloignez-vous du centre lorsqu’Aran attire le raid.",
            "Quand les couronnes de flammes apparaissent, restez immobile jusqu’à leur disparition. Contrôlez ou tuez les élémentaires d’eau lorsqu’ils arrivent.",
            "S’il est à court de mana, la métamorphose de masse annonce une attaque de feu sur le raid. Préparez les soins.",
        }, {
            spell(30004, "Les anneaux de feu explosent si quelqu’un en traverse le bord."),
            spell(29969, "Déclenche un blizzard qui se déplace dans la salle."),
            spell(29973, "Provoque une explosion arcanique près du centre."),
            spell(29962, "Invoque des élémentaires d’eau."),
            spell(29963, "Métamorphose le raid en moutons pendant qu’Aran reprend du mana."),
        }, {optional = true}),
    encounter("Dédain-du-Néant", {15689}, 15363,
        "Le dragon alterne une phase de portails et un bannissement pendant lequel il souffle vers le raid.",
        {
            "Assignez un tank au rayon rouge, un intercepteur au vert et un DPS au bleu. Prévoyez des remplaçants pour le tour suivant.",
            "Durant le bannissement, éloignez-vous du point de souffle. Sortez des zones de vide pendant tout le combat.",
        }, {
            spell(30421, "Le rayon rouge aide le tank à tenir le dragon et modifie ses points de vie."),
            spell(30422, "Le rayon vert améliore les soins de son intercepteur. S’il atteint le dragon, il le soigne."),
            spell(30423, "Le rayon bleu augmente les dégâts du personnage qui l’intercepte et le fragilise à la magie."),
            spell(37063, "La zone de vide inflige des dégâts d’ombre au sol."),
            spell(38523, "Le souffle du dragon inflige des dégâts arcaniques dans un cône."),
        }, {optional = true}),
    encounter("Partie d’échecs", {16816, 21752, 21684}, 18720,
        "Cette rencontre scriptée oppose les figurines de l’Alliance à celles de la Horde. La prise du roi adverse ouvre le coffre poussiéreux.",
        {"Contrôlez des pièces complémentaires, protégez votre roi et faites sortir les pièces des cases incendiées par Medivh."}, {
            spell(30019, "Permet de prendre le contrôle d’une pièce de l’échiquier."),
            spell(39345, "Medivh triche en incendiant des cases. Déplacez les pièces qui s’y trouvent."),
        }, {killNPCIDs = {}, killNPCIDsByFaction = {Alliance = {21752}, Horde = {21684}}, encounterType = "event"}),
    encounter("Prince Malchezaar", {15690}, 19274,
        "Le prince combat sur la terrasse et fait tomber des infernaux qui condamnent temporairement des zones.",
        {
            "Gardez une voie de retrait face aux infernaux. Sortez de la portée de la nova si Affaiblissement vous a laissé sans points de vie.",
            "À 60 %, préparez les soins et les techniques défensives du tank pendant que le prince manie ses haches.",
            "À 30 %, les haches poursuivent leurs propres cibles et les infernaux deviennent plus fréquents.",
        }, {
            spell(30843, "Ramène temporairement les points de vie de plusieurs personnages à un et empêche de les soigner."),
            spell(30852, "La nova d’ombre blesse et repousse les personnages proches."),
            spell(30859, "Les infernaux brûlent la zone qui les entoure."),
            spell(30891, "Anime les haches qui attaquent des personnages indépendamment du prince."),
            spell(39095, "Augmente les dégâts subis par la cible."),
        }),
    encounter("Plaie-de-nuit", {17225}, 18062,
        "Interagissez avec l’urne de la terrasse du Maître pour invoquer le dragon squelettique.",
        {
            "Au sol, placez le raid sur un flanc. Quittez la terre calcinée et préparez une réponse à la peur du rugissement.",
            "À 75 %, 50 % et 25 % de vie, le dragon décolle. Regroupez les squelettes invoqués et préparez le tank pour l’atterrissage.",
        }, {
            spell(30210, "Le souffle frappe de feu les personnages placés devant le dragon."),
            spell(30129, "Une zone au sol s’embrase."),
            spell(36922, "Le rugissement effraie les personnages proches."),
            spell(37098, "Une pluie d’os blesse sa cible et invoque des squelettes."),
            spell(30128, "En vol, le dragon frappe une cible puis la brûle sur la durée."),
        }, {optional = true, encounterType = "summoned"}),
    encounter("Prince Tenris Bourbassang", {28194}, 25541,
        "Ce prince san’layn est lié à l’invasion du Fléau. Sa présence dépend de l’activation de l’événement.",
        {"Ralentissez vos attaques quand un personnage est lié au prince et gardez vos distances avec les esprits sanguins."}, {
            spell(50844, "Le lien de sang partage les dégâts avec le personnage lié."),
            spell(50922, "Porte une attaque sanglante qui laisse un effet périodique."),
            spell(51135, "Draine des points de vie pour soigner Tenris."),
        }, {optional = true, encounterType = "event"}),
}
