-- Rencontres des donjons classiques dans le client 3.3.5a.
-- Identifiants recoupés avec les tables de créatures et scripts d’AzerothCore et le client 12340.
DungeonCodex.BossData = DungeonCodex.BossData or {}
local bosses = DungeonCodex.BossData

local function encounter(ids, name, description, abilities, options)
    local boss = options or {}
    boss.npcIDs = type(ids) == "table" and ids or { ids }
    boss.name = name
    boss.description = description
    boss.spells = {}
    for _, ability in ipairs(abilities or {}) do
        boss.spells[#boss.spells + 1] = { id = ability[1], description = ability[2] }
    end
    return boss
end

-- Gouffre de Ragefeu
bosses[389] = {
    encounter(11517, "Lorgnesilex", "Le trogg campe dans une impasse de la partie inférieure. Nettoyez les abords avant de l’attirer.",
        {{40505, "Son coup touche aussi le personnage le plus proche de sa cible."}}, { optional = true }),
    encounter(11520, "Taragaman l’Affameur", "Ce gangregarde défend un promontoire au-dessus de la lave. Placez le tank dos à la paroi.",
        {{18072, "Un uppercut repousse sa cible."}, {11970, "La nova brûle les joueurs proches."}}),
    encounter(11518, "Jergosh l’Invocateur", "Ce démoniste de la Lame brûlante se bat avec des cultistes. Contrôlez ses alliés et interrompez ses incantations.",
        {{18267, "Une malédiction affaiblit les attaques physiques."}, {20800, "La cible continue de brûler après l’impact."}}),
    encounter(11519, "Bazzalan", "Le satyre combat à deux armes. Le tank l’éloigne des groupes qui occupent les passages voisins.",
        {{2818, "Ses attaques peuvent accumuler un poison sur la cible."}, {14873, "Un coup d’arme frappe sa cible principale."}}),
}

-- Les Mortemines
bosses[36] = {
    encounter(644, "Rhahk’Zor", "L’ogre surveille la première porte. Écartez-le des surveillants avant d’engager le combat.",
        {{6304, "Un coup puissant étourdit sa cible."}}),
    encounter(3586, "Mineur Johnson", "Ce mineur défias apparaît rarement dans le passage entre la première salle et la scierie.",
        {{12097, "L’attaque réduit fortement l’armure de la cible."}}, { optional = true }),
    encounter({642, 643}, "Sneed et son déchiqueteur", "Le contremaître défend la scierie depuis le cockpit de son déchiqueteur.",
        {{7399, "La machine fait fuir une cible prise de terreur."}, {5141, "Sneed est éjecté à la destruction du déchiqueteur."},
         {6713, "À pied, Sneed peut désarmer sa cible."}},
        { killNPCIDs = {643}, phases = {"Détruisez la machine puis reprenez immédiatement Sneed lorsqu’il retombe au sol."} }),
    encounter(1763, "Gilnid", "Le maître de la fonderie défias se bat au milieu de ses ouvriers. Approchez par une zone dégagée.",
        {{5213, "Le métal liquide brûle sa cible et ralentit ses attaques ainsi que ses déplacements."}}),
    encounter(646, "M. Châtiment", "Le tauren défend la rampe du navire. Il ouvre son coffre pour changer d’armes deux fois au cours du combat.",
        {{6432, "Il étourdit le groupe pendant ses changements d’arme."}, {6435, "Il assène un coup violent à sa cible."}},
        { phases = {"Laissez le tank reprendre le tauren après chaque étourdissement, en particulier lorsqu’il revient avec sa masse."} }),
    encounter(647, "Capitaine Vertepeau", "Le capitaine patrouille sur le pont supérieur. Laissez passer les autres patrouilles avant de l’attirer.",
        {{40505, "Le coup de taille peut atteindre un deuxième adversaire."}, {5208, "Son harpon laisse un poison sur la cible."}}),
    encounter(639, "Edwin VanCleef", "Le chef défias attend près du sommet du navire. Surveillez les renforts qu’il appelle pendant le combat.",
        {{5200, "VanCleef appelle des alliés défias."}},
        { phases = {"Récupérez les renforts dès leur apparition et éliminez-les si le tank ne peut plus encaisser leurs coups."} }),
    encounter(645, "Macaron", "Le cuisinier murloc se tient sur le navire. Les lanceurs de sorts peuvent se tenir hors de portée de ses éclaboussures.",
        {{6306, "Une éclaboussure acide inflige des dégâts de nature aux joueurs proches."},
         {5174, "Macaron se soigne en pleine bataille."}}, { optional = true }),
}

-- Cavernes des lamentations
bosses[43] = {
    encounter(3671, "Dame Anacondra", "La première druidesse du Croc peut se trouver à plusieurs endroits autour des grottes d’entrée.",
        {{8040, "Endort un personnage jusqu’à ce qu’il soit blessé."}, {5187, "Elle tente de soigner un allié blessé."}}),
    encounter(3653, "Kresh", "La grande tortue suit le cours d’eau. Longez les berges et laissez le tank la maintenir à l’écart des autres créatures.",
        nil, { optional = true }),
    encounter(3669, "Seigneur Cobrahn", "Ce druide du Croc défend le bout du sentier supérieur. Interrompez ses soins avant qu’il ne change de forme.",
        {{5187, "Il se soigne ou apporte des soins à un allié."}, {7965, "Il prend la forme d’un serpent lorsque ses points de vie baissent."}}),
    encounter(3670, "Seigneur Pythas", "Le druide mêle la magie du sommeil à des attaques de proximité. Tenez les lanceurs de sorts derrière le tank.",
        {{8040, "Plonge un personnage dans le sommeil."}, {8147, "Le choc ralentit les attaques et les déplacements alentour."}}),
    encounter(3674, "Skum", "Le kodo erre dans une caverne peuplée de rampants. Espacez les joueurs pour limiter ses dégâts.",
        {{6254, "L’éclair rebondit d’une cible à l’autre."}}, { optional = true }),
    encounter(3673, "Seigneur Serpentis", "Ce druide du Croc garde le dernier passage avant Verdan. Conservez une interruption pour ses soins.",
        {{8040, "Il endort un personnage."}, {6778, "Il lance un soin de la nature."}}),
    encounter(5775, "Verdan l’Immortel", "Cet immense élémentaire frappe fort et bloque les déplacements près de lui. Le tank doit l’engager seul au contact.",
        {{8142, "Les lianes renversent et immobilisent les joueurs proches."}}, { optional = true }),
    encounter(3654, "Mutanus le Dévoreur", "Le murloc apparaît à la fin de l’escorte du disciple de Naralex, après la défaite des quatre druides du Croc.",
        {{7967, "Le cauchemar endort un personnage."}, {7399, "Une cible s’enfuit sous l’effet de la terreur."},
         {8150, "Une décharge étourdit les joueurs proches."}},
        { phases = {"Protégez le disciple des vagues de créatures, puis récupérez Mutanus dès son apparition."} }),
    encounter(5912, "Dragon féerique déviant", "Ce dragon rare peut apparaître dans les passages où nichent les créatures déviantes.",
        nil, { optional = true }),
}

-- Donjon d’Ombrecroc
bosses[33] = {
    encounter(3914, "Rethiltripe", "Le worgen surveille les prisonniers. Neutralisez-le avant de libérer l’allié qui ouvre l’accès à la cour.",
        {{7295, "Il immobilise sa cible et lui vole des points de vie."}}),
    encounter(3886, "Tranchegriffe le Boucher", "Le boucher occupe la cuisine du donjon. Attirez-le loin des couloirs encombrés.",
        {{7485, "Le boucher brûle le mana de sa cible."}}),
    encounter(3887, "Baron d’Argelaine", "Le baron hante la salle du banquet. Les soigneurs doivent guetter l’affaiblissement des soins sur le tank.",
        {{7068, "Un voile d’ombre réduit les soins reçus par sa cible."}}),
    encounter(4278, "Commandant Printeval", "Le commandant utilise ses anciens pouvoirs de paladin. Interrompez son soin et contenez ses gardes.",
        {{5588, "Le marteau étourdit sa cible."}, {1026, "Le commandant incante un soin."}, {33581, "Le bouclier le rend temporairement insensible aux attaques."}}),
    encounter(4279, "Odo l’Aveugle", "Odo se tient avec ses chauves-souris. Éliminez-les avant que ses accès de rage se succèdent.",
        {{7481, "Odo commence à se déchaîner à mesure qu’il perd des points de vie."},
         {7483, "Sa rage augmente de nouveau au milieu du combat."}, {7484, "Sa dernière rage renforce la fin du combat."}}),
    encounter(3872, "Capitaine Ligemort", "Le capitaine spectral est un adversaire rare. Groupez-vous derrière lui pour éviter son enchaînement.",
        {{15496, "Un coup de taille touche des adversaires proches."}, {9080, "Il ralentit sa cible avec une attaque aux jambes."}}, { optional = true }),
    encounter(4274, "Fenrus le Dévoreur", "Le loup d’Arugal garde la bibliothèque. Préparez-vous à combattre les créatures qui apparaissent après sa mort.",
        {{7125, "La salive empoisonne la cible et draine son mana."}}),
    encounter(3927, "Maître-loup Nandos", "Nandos combat au milieu de sa meute. Le tank doit intercepter les loups qu’il appelle.",
        {{7487, "Il appelle un worg au combat."}, {7489, "Il appelle une horreur lupine."}}),
    encounter(4275, "Archimage Arugal", "Arugal change de position dans la tour. Gardez une ligne de vue entre les joueurs, même lorsqu’il se téléporte.",
        {{7588, "Un projectile inflige des dégâts d’ombre."}, {7621, "Il transforme temporairement un personnage en serviteur."},
         {7803, "Une décharge étourdit les joueurs proches."}}),
    encounter({36296, 36565, 36272}, "Apothicaires Hummel, Baxter et Frye",
        "Pendant De l’amour dans l’air, trois apothicaires de la Compagnie de Chimie La Royale se relaient dans la cour. Munissez-vous des protections contre leurs parfums.",
        {{68607, "Hummel vaporise du parfum dans une zone frontale."}, {68948, "Baxter vaporise de l’eau de Cologne."},
         {68798, "Frye répand du parfum au sol."}, {68614, "Frye répand de l’eau de Cologne au sol."}},
        { optional = true, killNPCIDs = {36296, 36565, 36272} }),
}

-- Profondeurs de Brassenoire
bosses[48] = {
    encounter(4887, "Ghamoo-ra", "La tortue patrouille dans les eaux peu profondes près des premiers sanctuaires. Laissez le tank seul à portée du piétinement.",
        {{5568, "Le piétinement touche les adversaires proches."}}),
    encounter(4831, "Dame Sarevess", "Cette naga occupe une grotte avec un garde. Orientez ses attaques frontales loin des autres joueurs.",
        {{8435, "Un éclair touche les personnages devant elle."}, {865, "La nova de givre immobilise les personnages proches."}}),
    encounter(6243, "Gelihast", "Le seigneur murloc surveille son sanctuaire au milieu d’autres murlocs. Dégagez les passages latéraux avant de l’attaquer.",
        {{6533, "Un filet immobilise brièvement un personnage."}}),
    encounter(12902, "Lorgus Jett", "Le sectateur peut apparaître à différents emplacements, parmi les adeptes du Crépuscule.",
        {{12550, "Son bouclier électrique riposte aux attaques."}, {12167, "Il projette un éclair sur sa cible."}}, { optional = true }),
    encounter(12876, "Baron Aquanis", "Cet élémentaire surgit lorsqu’un personnage de la Horde tente de récupérer le noyau de la Pierre de Fathom.",
        {{15043, "L’éclair de givre ralentit sa cible."}, {14907, "Une nova immobilise les joueurs proches."}}, { optional = true }),
    encounter(4830, "Vieux Serra’kis", "La créature se cache sous l’eau. Éloignez-la des autres bêtes aquatiques et gardez un accès à la surface.",
        nil, { optional = true }),
    encounter(4832, "Seigneur du Crépuscule Kelris", "Kelris veille devant l’autel. Après sa défaite, allumez les braseros pour ouvrir l’accès à la dernière salle.",
        {{8399, "Le sommeil neutralise temporairement une cible."}, {15587, "Il frappe l’esprit d’un personnage avec des dégâts d’ombre."}},
        { phases = {"Allumez les braseros un à un si votre groupe souhaite traiter les vagues séparément."} }),
    encounter(4829, "Aku’mai", "L’hydre se dissimule derrière les portes du sanctuaire. Éloignez les combattants du nuage de poison.",
        {{3815, "Un nuage inflige des dégâts de nature périodiques au contact."}, {3490, "Sa rage accélère ses attaques."}}),
}

-- La Prison de Hurlevent
bosses[34] = {
    encounter(1696, "Targorr le Terrifiant", "L’ogre occupe une cellule proche de l’entrée. Évitez de le faire venir avec ses voisins.",
        {{8599, "Targorr s’enrage en fin de combat."}}),
    encounter(1666, "Kam Furie-du-fond", "Le nain défend sa cellule avec des prisonniers. Les attaques physiques sont moins efficaces lorsqu’il lève son bouclier.",
        {{8242, "Il étourdit sa cible avec son bouclier."}, {3419, "Il augmente temporairement ses chances de bloquer."}}),
    encounter(1717, "Hamhock", "L’ogre chaman renforce ses compagnons. Écartez-vous les uns des autres et interrompez ses éclairs.",
        {{421, "La foudre se propage aux cibles proches."}, {6742, "Il accélère les attaques d’un allié."}}),
    encounter(1663, "Dextren Ward", "Dextren peut faire fuir le groupe vers des cellules voisines. Combattez dans un couloir déjà nettoyé.",
        {{19134, "Son cri fait fuir les joueurs proches."}, {11976, "Il frappe durement sa cible principale."}}),
    encounter(1716, "Bazil Thredd", "Le chef de la révolte défias se terre dans les cellules de la prison. Gardez les soigneurs hors de portée de ses grenades.",
        {{7964, "Sa bombe étourdit les joueurs proches."}, {9128, "Il renforce les attaques physiques de ses alliés."}}),
    encounter(1720, "Bruegal Poing-de-fer", "Ce prisonnier apparaît rarement dans une cellule. Nettoyez le couloir avant de l’affronter.",
        nil, { optional = true }),
}

-- Gnomeregan
bosses[90] = {
    encounter({7361, 6215}, "Grubbis et Mâchouilleur", "Aidez la technicienne à faire sauter les tunnels. Grubbis et son basilic attaquent pendant l’événement.",
        nil, { killNPCIDs = {7361, 6215}, phases = {"Récupérez les troggs pendant la pose des charges, puis maîtrisez les deux adversaires de la dernière vague."} }),
    encounter(7079, "Retombée visqueuse", "Cet amas radioactif patrouille près des salles contaminées. Éloignez les lanceurs de sorts de sa zone de rayonnement.",
        {{10341, "Son aura inflige des dégâts aux joueurs proches."}, {21687, "Il projette des matières toxiques."}}),
    encounter(6235, "Électrocuteur 6000", "Le robot garde l’étage supérieur. Écartez-vous et orientez sa décharge frontale hors du groupe.",
        {{11082, "Le mégavolt frappe les cibles devant lui."}, {11085, "Un éclair rebondit entre les personnages rapprochés."}}),
    encounter(6229, "Faucheur de foule 9-60", "Le robot patrouille dans les ateliers. Évitez de combattre près d’une autre patrouille.",
        {{10887, "Son coup interrompt les incantations des joueurs proches."}, {8374, "Un large coup balaie la zone devant lui."}}),
    encounter(6228, "Ambassadeur Sombrefer", "Le nain rare se cache dans les ateliers. Interrompez ses boules de feu et éliminez les serviteurs qu’il invoque.",
        {{9053, "Il lance un projectile de feu."}, {10870, "Il appelle un serviteur ardent."}}, { optional = true }),
    encounter(7800, "Mekgénieur Thermojoncteur", "Le mécanicien commande six distributeurs de bombes. Répartissez les joueurs pour atteindre rapidement leurs commandes.",
        {{11511, "Le mécanisme active un distributeur de bombe."}, {10101, "Un coup violent repousse la cible."}},
        { phases = {"Appuyez sur les commandes des distributeurs actifs. Éloignez-vous des bombes déjà sorties."} }),
}

-- Zul’Farrak
bosses[209] = {
    encounter(8127, "Antu’sul", "Le troll se bat avec ses basilics et en appelle d’autres pendant le combat. Gardez une interruption pour son soin.",
        {{8376, "Un totem immobilise les personnages à portée."}, {11894, "Il fait venir un serviteur."},
         {11899, "Une balise soigne ses alliés proches."}, {11895, "Une vague de soins restaure ses points de vie."}}),
    encounter(7272, "Theka le Martyr", "Theka rôde parmi les scarabées. Gardez suffisamment de place pour éviter d’en attirer plusieurs groupes.",
        {{8600, "Sa peste inflige des dégâts périodiques."}, {11089, "Il change de forme quand ses points de vie sont bas."}}, { optional = true }),
    encounter(7795, "Hydromancienne Velratha", "Velratha patrouille près du bassin. Écartez-la des autres trolls et interrompez ses soins.",
        {{10180, "Un éclair de givre ralentit sa cible."}, {12491, "Elle soigne un allié blessé."}}),
    encounter(7271, "Féticheur Zum’rah", "Le féticheur garde le cimetière. L’ouverture des tombes attire des morts-vivants supplémentaires.",
        {{11086, "Une balise invoque des squelettes tant qu’elle reste active."}, {15245, "Une volée frappe plusieurs personnages."},
         {12491, "Il tente de se soigner."}}),
    encounter(7273, "Gahz’rilla", "Activez le gong pour faire sortir l’hydre du bassin. Écartez les lanceurs de sorts.",
        {{11131, "Un projectile de glace ralentit sa cible."}, {11836, "La cible gèle sur place."}, {11902, "Un slam projette les joueurs proches."}},
        { optional = true }),
    encounter({7796, 7275}, "Nekrum et Sezz’ziz", "Les deux trolls apparaissent pendant la défense de la pyramide, après la libération des prisonniers.",
        {{19471, "Nekrum charge et repousse un personnage."}, {13704, "Sezz’ziz effraie les joueurs proches."},
         {12039, "Sezz’ziz soigne un allié."}},
        { killNPCIDs = {7796, 7275}, phases = {"Repoussez les vagues en haut des marches, puis séparez les deux chefs pour interrompre les soins de Sezz’ziz."} }),
    encounter(7604, "Sergent Bly", "Après l’événement de la pyramide, défiez Bly pour récupérer sa baguette lorsque le groupe est prêt.",
        {{11972, "Le coup de bouclier interrompt une incantation."}, {12170, "Il contre-attaque au corps à corps."}}, { optional = true }),
    encounter({7267, 7797}, "Chef Ukorz Scalpessable et Ruuzlu", "Le chef affronte le groupe aux côtés de son garde Ruuzlu, derrière la porte près de la pyramide.",
        {{15496, "Les deux trolls frappent les personnages proches de leur cible."}, {8269, "Ukorz se déchaîne lorsqu’il est gravement blessé."}},
        { killNPCIDs = {7267, 7797} }),
    encounter(10080, "Sandarr Ravadune", "Cette patrouille rare peut surprendre les lanceurs de sorts dans les rues de Zul’Farrak.",
        {{13730, "Son cri réduit la puissance d’attaque du groupe."}, {15615, "Il interrompt une incantation au corps à corps."}}, { optional = true }),
    encounter(10081, "Âme en peine poudreuse", "Ce fantôme rare hante la zone du cimetière. Dissipez son poison si vous le pouvez.",
        {{12251, "Le poison inflige des dégâts de nature périodiques."}}, { optional = true }),
    encounter(10082, "Zerillis", "Ce tireur rare utilise des filets pour maintenir ses adversaires à distance.",
        {{6533, "Un filet immobilise sa cible."}, {12551, "Un tir de givre ralentit sa cible."}}, { optional = true }),
}

-- Profondeurs de Rochenoire
local detention = "Bloc de détention"
local arena = "Cercle de la loi"
local garrison = "Garnison"
local tavern = "Sinistre Écluseur"
local upperCity = "Ville haute"
bosses[230] = {
    encounter(9018, "Grande interrogatrice Gerstahn", "Gerstahn garde les cellules. Nettoyez les pièces contiguës pour que sa peur ne provoque pas un second combat.",
        {{13704, "Un cri fait fuir les joueurs proches."}, {14033, "La brûlure retire du mana à sa cible."},
         {12040, "Un bouclier absorbe une partie des dégâts."}}, { wing = detention }),
    encounter(9025, "Seigneur Roccor", "Cet élémentaire parcourt les couloirs de la prison. Engagez-le à distance des groupes de nains.",
        {{13728, "Un horion interrompt une incantation."}, {6524, "Une secousse étourdit les joueurs proches."}},
        { wing = detention, optional = true }),
    encounter(9319, "Maître-chien Grebmar", "Grebmar et ses chiens patrouillent près des geôles. Écartez le combat des cellules encore occupées.",
        {{13730, "Son cri affaiblit les attaquants physiques."}, {15615, "Il interrompt une incantation au corps à corps."}},
        { wing = detention, optional = true }),
    encounter(9027, "Gorosh le Derviche", "Un des champions possibles de l’arène. Reculez pendant ses tourbillons et anticipez les soins réduits sur le tank.",
        {{15589, "Il tourbillonne au milieu des joueurs proches."}, {15708, "Sa frappe réduit les soins reçus par la cible."}},
        { wing = arena, variantGroup = "ring-of-law" }),
    encounter(9028, "Grison", "Cet élémentaire peut être choisi comme champion de l’arène. Les soigneurs restent hors de portée de son étourdissement de zone.",
        {{6524, "Sa secousse étourdit les personnages proches."}, {8269, "Il frappe plus vite et plus fort pendant sa frénésie."}},
        { wing = arena, variantGroup = "ring-of-law" }),
    encounter(9029, "Éviscérateur", "Ce champion de l’arène combine saignements et projectiles d’ombre.",
        {{15245, "Une volée frappe plusieurs personnages."}, {14331, "Sa cible saigne après le coup."}},
        { wing = arena, variantGroup = "ring-of-law" }),
    encounter(9030, "Ok’thor le Briseur", "Ce champion de l’arène mêle magie des arcanes et contrôle. Interrompez ses incantations quand il prend le soigneur pour cible.",
        {{13748, "Un éclair des arcanes frappe sa cible."}, {1467, "Une explosion frappe les joueurs proches."},
         {15534, "Il transforme temporairement un personnage en mouton."}}, { wing = arena, variantGroup = "ring-of-law" }),
    encounter(9031, "Anub’shiah", "Ce champion de l’arène immobilise les joueurs et gêne leurs incantations. Dissipez sa malédiction en priorité sur le soigneur.",
        {{15470, "La malédiction ralentit les incantations."}, {15471, "Une toile emprisonne sa cible."}},
        { wing = arena, variantGroup = "ring-of-law" }),
    encounter(9032, "Hedrum le Rampant", "Cette araignée peut sortir des grilles de l’arène après les premières vagues.",
        {{3609, "Son poison paralyse un personnage."}, {15474, "Une explosion de toile affecte les joueurs proches."}},
        { wing = arena, variantGroup = "ring-of-law" }),
    encounter(16059, "Theldren", "La Bannière de provocation permet de défier Theldren et son équipe à la place du champion habituel de l’arène.",
        {{27577, "Il intercepte un personnage et l’étourdit."}, {27580, "Sa frappe diminue les soins reçus."},
         {19134, "Son cri fait fuir les personnages proches."}},
        { wing = arena, variantGroup = "ring-of-law" }),
    encounter(9024, "Pyromancien Blé-du-savoir", "Ce nain rare garde un passage près du Cercle de la loi. Détruisez son totem dès qu’il le pose.",
        {{15038, "Un totem lance des traits de feu sur le groupe."}, {15041, "Sa protection absorbe des dégâts de feu."}},
        { wing = garrison, optional = true }),
    encounter(9016, "Bael’Gar", "Le géant de lave défend l’extrémité de la grande chaussée. Éliminez ses rejetons à mesure qu’il les invoque.",
        {{13880, "Il asperge sa cible de magma brûlant."}, {13895, "Un rejeton se matérialise dans une explosion de feu."}},
        { wing = garrison, optional = true }),
    encounter({9041, 9042}, "Gardien Stilgiss et Verek", "Stilgiss et son chien gardent les coffres. Écartez les lanceurs de sorts de sa nova de givre.",
        {{12674, "Stilgiss immobilise les personnages proches."}, {15042, "La malédiction de Verek accroît les dégâts physiques subis."}},
        { wing = garrison, optional = true, killNPCIDs = {9041, 9042} }),
    encounter(9476, "Sentinelle Ruinepoigne", "La sentinelle apparaît après l’ouverture des coffres des reliques. Les golems voisins s’éveillent alors au combat.",
        {{11971, "Les coups successifs réduisent l’armure de la cible."}, {15504, "Une potion restaure une partie de ses points de vie."}},
        { wing = garrison, optional = true }),
    encounter(8923, "Panzor l’Invincible", "Ce golem rare patrouille près des ateliers. Attirez-le dans une zone où vous avez déjà éliminé les autres automates.",
        nil, { wing = garrison, optional = true }),
    encounter(9033, "Général Forgehargne", "Le général garde son poste avec des réservistes. Gardez une interruption pour les soigneurs qui arrivent en renfort.",
        {{14099, "Un coup violent repousse sa cible."}, {20691, "Un large coup frappe plusieurs joueurs."}},
        { wing = garrison, phases = {"Lorsque les renforts entrent dans la salle, contrôlez-les ou éliminez leurs soigneurs d’abord."} }),
    encounter(8983, "Seigneur golem Argelmach", "Argelmach combat près de ses gardiens. Répartissez les joueurs et gardez les automates sous contrôle.",
        {{15507, "Son bouclier électrique riposte aux attaques."}, {15305, "Sa chaîne d’éclairs rebondit de cible en cible."}},
        { wing = garrison }),
    encounter(9537, "Hurley Soufflenoir", "Brisez les tonneaux de la réserve pour attirer Hurley et ses compagnons. Orientez-le loin du groupe.",
        {{9573, "Le souffle brûle les joueurs placés devant lui."}, {14872, "Sa rage d’ivrogne accroît ses dégâts et sa vitesse."}},
        { wing = tavern, optional = true }),
    encounter(9543, "Ribbly Fermevanne", "Provoquez Ribbly si vous voulez récupérer sa tête. Lui et ses acolytes vous attaquent ensemble.",
        {{12540, "Il neutralise brièvement un personnage."}, {9080, "Il ralentit sa cible par une attaque aux jambes."}},
        { wing = tavern, optional = true }),
    encounter(9499, "Lanfiche Brouillecircuit", "Le tavernier maîtrise la magie démoniaque. Préparez-vous à combattre les clients si vous l’affrontez.",
        {{13338, "Sa malédiction ralentit les incantations."}, {12742, "Son immolation laisse une brûlure sur sa cible."}},
        { wing = tavern, optional = true }),
    encounter(9502, "Phalange", "Le videur peut devenir hostile pendant les événements de la taverne. Éloignez les combattants du gros des clients.",
        {{15588, "Sa secousse ralentit les attaques des joueurs proches."}, {15285, "Une volée de feu menace le groupe en fin de combat."}},
        { wing = tavern, optional = true }),
    encounter(23872, "Coren Navrebière", "Pendant la fête des Brasseurs, Coren se bat dans la taverne avec ses renforts et les barmaids Navrebière.",
        {{47310, "Coren désarme les joueurs qui restent près de lui quand il boit."},
         {47442, "Une barmaid peut enfermer un personnage dans un tonneau."}},
        { wing = tavern, optional = true }),
    encounter(9017, "Seigneur Incendius", "L’élémentaire défend l’enclume noire. Combattez dos à la roche pour éviter une chute dans la lave.",
        {{13899, "Une colonne de feu brûle une zone au sol."}, {14099, "Le coup de l’élémentaire repousse sa cible."}},
        { wing = upperCity }),
    encounter(9056, "Fineous Sombrevire", "Le maître architecte patrouille près des ateliers. Ses soins deviennent plus fréquents à mesure qu’il perd des points de vie.",
        {{15493, "Fineous incante un soin."}, {11978, "Son coup de pied interrompt une incantation."},
         {15346, "Son sceau lui rend des points de vie lorsqu’il frappe."}}, { wing = upperCity, optional = true }),
    encounter(9026, "Grand seigneur Pyron", "Cet élémentaire patrouille dans le passage vers la carrière et la forge. Espacez les joueurs au contact.",
        {{12470, "Une nova brûle les personnages proches."}, {13341, "Une décharge de feu frappe sa cible."}},
        { wing = upperCity, optional = true }),
    encounter(9156, "Ambassadeur Cinglefouet", "L’élémentaire attire des esprits ardents. Empêchez-les de le rejoindre pour éviter qu’ils augmentent sa puissance.",
        {{13342, "Une décharge de feu frappe un personnage."}, {14744, "Un esprit ardent qui rejoint l’ambassadeur augmente ses dégâts."}},
        { wing = upperCity }),
    encounter({9039, 9034, 9035, 9036, 9037, 9038, 9040}, "Les Sept", "Les nains du tombeau rejoignent le combat successivement. Préservez vos ressources pour Tragi’rel, le dernier.",
        {{15585, "Ignobl’rel tente un soin de groupe."}, {12674, "Fulmi’rel immobilise les personnages proches."},
         {15245, "Tragi’rel projette une volée de traits d’ombre."}, {15092, "Tragi’rel appelle des marcheurs du Vide."}},
        { wing = upperCity, killNPCIDs = {9039}, phases = {"Éliminez chaque spectre avant l’arrivée du suivant et interceptez les marcheurs du Vide au dernier combat."} }),
    encounter(9938, "Magmus", "Ce géant garde la salle du trône. Éloignez-vous des jets de flammes qui traversent la salle.",
        {{15668, "Une explosion embrase une zone proche."}, {15593, "Le piétinement étourdit les personnages proches."}},
        { wing = upperCity }),
    encounter({9019, 8929}, "Empereur Dagran Thaurissan et Moira", "Dagran combat avec la princesse Moira, qui le soigne. Laissez Moira en vie si votre quête demande de la libérer.",
        {{17492, "L’empereur inflige des dégâts de feu à sa cible."}, {15636, "L’empereur s’enveloppe de flammes."},
         {15586, "Moira incante un soin sur un allié."}},
        { wing = upperCity, killNPCIDs = {9019}, phases = {"Gardez Moira occupée ou interrompez ses soins. Concentrez les dégâts sur Dagran."} }),
}

-- Kraal de Tranchebauge
bosses[47] = {
    encounter(4842, "Implorateur de la terre Halmgar",
        "Ce chaman rare est accompagné d’un élémentaire terrestre. Gardez-le à portée d’interruption.",
        {{8270, "Invoque un élémentaire."}, {2484, "Pose un totem qui ralentit le groupe."}}, {optional = true}),
    encounter(4424, "Aggem Malépine",
        "Aggem appelle des sangliers spirituels pour submerger le groupe. Éliminez-les avant qu’ils ne s’accumulent.",
        {{8286, "Appelle un esprit de sanglier."}}),
    encounter(4428, "Nécrorateur Jargba",
        "Ce lanceur de sorts peut retourner un membre du groupe contre ses alliés. Interrompez son contrôle mental.",
        {{9613, "Lance un trait d’ombre."}, {14515, "Prend temporairement le contrôle d’un personnage."}}),
    encounter(4420, "Seigneur Brusquebroche",
        "Ce chef de guerre renforce ses troupes. Éliminez ses gardes pour réduire la pression sur le tank.",
        {{9128, "Augmente la puissance d’attaque de ses alliés proches."}, {15548, "Ralentit les personnages proches et leurs attaques."}}),
    encounter(4422, "Agathelos le Déchaîné",
        "Le sanglier frappe d’autant plus fort en fin de combat. Éloignez les lanceurs de sorts de sa zone d’étourdissement.",
        {{8285, "Frappe et étourdit les personnages proches."}, {8555, "Force la cible à feindre la mort."}, {30485, "Augmente ses dégâts et sa vitesse d’attaque à faible santé."}}),
    encounter(4425, "Chasseur aveugle",
        "Cette chauve-souris rare peut surgir dans les tunnels. Engagez-la à distance des autres groupes.",
        {{12553, "Inflige instantanément des dégâts de Nature."}}, {optional = true}),
    encounter(6168, "Roogug",
        "Ce lanceur de sorts est lié à une quête de guerrier. Protégez le groupe de ses traits de foudre.",
        {{9532, "Lance un éclair sur sa cible."}}, {optional = true}),
    encounter(4421, "Charlga Trancheflanc",
        "Charlga alterne la foudre et les soins. Espacez-vous et dissipez son soin si vous le pouvez.",
        {{8292, "Un éclair rebondit entre personnages proches."}, {8361, "Immunise temporairement Charlga aux attaques."}, {6077, "Rend des points de vie au fil du temps."}}),
}

-- Souilles de Tranchebauge
bosses[129] = {
    encounter(7355, "Tuten’kash",
        "Frappez le gong à plusieurs reprises pour affronter les vagues d’araignées puis leur chef.",
        {{12255, "Ralentit les attaques et les incantations du groupe."}, {12252, "Immobilise les personnages dans un cône frontal."}}, {optional = true}),
    encounter(7356, "Pestegueule le Pourrissant",
        "Belnistrasz attire ce mort-vivant en tentant de neutraliser l’idole. Défendez le prisonnier pendant le rituel.",
        {{12946, "Réduit la Force et l’Agilité des personnages proches et les empêche d’incanter."}}, {optional = true}),
    encounter(7354, "Groinfendu",
        "Ce rare préfère la magie d’ombre et tente de récupérer ses points de vie en fin de combat.",
        {{7645, "Contrôle un personnage et le retourne contre son groupe."}, {12039, "Soigne Groinfendu lorsqu’il est affaibli."}}, {optional = true}),
    encounter(7357, "Mordresh Œil-de-feu",
        "Mordresh règne sur un cercle de squelettes. Nettoyez les abords avant d’engager ce lanceur de sorts.",
        {{12466, "Projette une boule de feu."}, {12470, "Brûle les personnages proches."}}),
    encounter(8567, "Glouton",
        "L’abomination longe la rampe dans un nuage pestilentiel. Tenez le groupe à distance et préparez les soins pour sa frénésie.",
        {{12627, "Le nuage inflige régulièrement des dégâts de Nature autour de Glouton."}, {12795, "Augmente ses dégâts et sa vitesse d’attaque à faible santé."}}),
    encounter(7358, "Amnennar le Porte-froid",
        "La liche repousse le tank et invoque des spectres à mesure que sa santé baisse. Évitez les bords de la plateforme.",
        {{13009, "Projette la cible en arrière."}, {15531, "Immobilise les personnages proches."}, {12642, "Invoque des spectres de givre."}},
        {phases = {"Lorsque les spectres apparaissent, le tank les rassemble loin des soigneurs. Le groupe peut les éliminer ou achever Amnennar si sa santé le permet."}}),
    encounter(14686, "Dame Falther’ess",
        "Cette banshee est liée à l’événement de l’invasion du Fléau et sa présence dépend de son activation.",
        {{22743, "Inflige des dégâts d’ombre."}, {16838, "Réduit au silence les personnages proches."}}, {optional = true}),
}

-- Monastère écarlate
bosses[189] = {
    encounter(3983, "Interrogateur Vislar",
        "L’interrogateur garde la salle des prisonniers. Dissipez son affliction d’ombre si le groupe prend du retard.",
        {{2767, "Inflige des dégâts d’ombre sur la durée."}}, {wing = "Cimetière"}),
    encounter(6488, "Champion déchu",
        "Ce guerrier rare hante les tombes. Laissez le tank seul à proximité immédiate.",
        {{19642, "Frappe la cible et les personnages proches."}, {21949, "Applique un saignement."}}, {wing = "Cimetière", optional = true}),
    encounter(6489, "Échine-de-fer",
        "Ce mort-vivant rare affaiblit ses ennemis et répand du poison autour de lui.",
        {{702, "Maudit la cible et réduit sa puissance d’attaque."}, {3815, "Inflige des dégâts de Nature près du boss."}}, {wing = "Cimetière", optional = true}),
    encounter(6490, "Azshir le Sans-sommeil",
        "Ce rare absorbe la vie et fait fuir des personnages. Dégagez les alentours avant le combat.",
        {{7399, "Fait fuir un personnage."}, {9373, "Vole des points de vie pour soigner Azshir."}}, {wing = "Cimetière", optional = true}),
    encounter(4543, "Mage de sang Thalnos",
        "Thalnos couvre les cryptes de flammes. Éloignez-vous de lui et de la zone qu’il embrase.",
        {{8814, "Embrase une zone et continue d’y infliger des dégâts."}, {12470, "Brûle les personnages proches de Thalnos."}}, {wing = "Cimetière"}),
    encounter(14693, "Dédain",
        "Cette liche peut apparaître après Thalnos pendant l’invasion du Fléau, selon l’événement actif.",
        {{15531, "Immobilise les personnages proches."}, {8398, "Frappe plusieurs cibles avec des traits de givre."}}, {wing = "Cimetière", optional = true}),
    encounter({23682, 23775}, "Cavalier sans tête",
        "Pendant la Sanssaint, attaquez la tête lorsque le corps du cavalier se régénère.",
        {{42587}, {42380}, {43116}}, {wing = "Cimetière", optional = true, encounterType = "event", killNPCIDs = {23682}}),
    encounter(3974, "Maître-chien Loksey",
        "Les chiens accompagnent Loksey dès l’engagement. Contrôlez-les ou éliminez-les avant de vous concentrer sur leur maître.",
        {{6742, "Accélère les attaques d’un allié."}}, {wing = "Bibliothèque"}),
    encounter(6487, "Arcaniste Doan",
        "Doan garde la clé écarlate. Écartez-vous dès que sa bulle annonce la détonation.",
        {{8988, "Réduit au silence les personnages proches."}, {13323, "Transforme un personnage en mouton."}, {9435, "Provoque une forte explosion autour de Doan."}},
        {wing = "Bibliothèque", phases = {"À mi-vie, Doan se protège sous une bulle arcanique et prépare une explosion. Reculez jusqu’à la fin de la détonation."}}),
    encounter(3975, "Hérode",
        "Hérode garde la salle d’armes. Un groupe de recrues intervient après sa chute.",
        {{8989, "Tourbillonne au corps à corps et devient temporairement insensible à la magie."}, {8269, "Augmente sa vitesse d’attaque et ses dégâts en fin de combat."}}, {wing = "Armurerie"}),
    encounter(4542, "Grand Inquisiteur Fairbanks",
        "Cet inquisiteur se cache dans une salle secrète. Interrompez ses soins et surveillez la malédiction sur le tank.",
        {{8282, "Augmente les dégâts physiques subis."}, {11647, "Absorbe une partie des dégâts avec un bouclier."}, {12039, "Soigne Fairbanks."}}, {wing = "Cathédrale", optional = true}),
    encounter({3976, 3977}, "Mograine et Blanchetête",
        "Le commandant écarlate protège la grande inquisitrice. Éliminez les groupes dans la nef avant de l’engager.",
        {{5589, "Mograine étourdit sa cible."}, {9256, "Blanchetête endort le groupe avant de relever Mograine."}, {9232, "Ranime Mograine."}, {12039, "Blanchetête lance un soin interruptible."}},
        {wing = "Cathédrale", killNPCIDs = {3976, 3977}, phases = {
            "Mograine combat seul avant que Blanchetête n’entre dans la salle.",
            "À mi-vie, Blanchetête plonge le groupe dans le sommeil et ranime Mograine. Après le réveil, interrompez les soins et concentrez-vous sur l’inquisitrice.",
        }}),
}

-- Uldaman
bosses[70] = {
    encounter(6910, "Revelosh",
        "Ce trogg détient une partie du bâton permettant d’accéder à Ironaya. Espacez-vous pour limiter les rebonds de foudre.",
        {{15801, "Frappe la cible avec un éclair."}, {16006, "La foudre rebondit entre des personnages proches."}}),
    encounter({6906, 6907, 6908}, "Baelog, Éric et Olaf",
        "Les trois nains perdus constituent une rencontre pour la Horde. L’Alliance peut parler à Baelog et récupérer l’autre pièce du bâton.",
        {{15620, "Baelog tire sur un personnage à distance."}, {6268, "Éric accélère avant de charger."}, {8242, "Olaf étourdit sa cible avec son bouclier."}},
        {optional = true, killNPCIDs = {6906, 6907, 6908}}),
    encounter(7228, "Ironaya",
        "Le bâton reconstruit ouvre la salle d’Ironaya. Le tank la tourne vers un mur pour limiter les risques liés aux projections.",
        {{8374, "Frappe les personnages devant elle."}, {11876, "Repousse et étourdit les personnages proches."}}),
    encounter(7023, "Sentinelle d’obsidienne",
        "La sentinelle se détache en fragments au fil du combat. Éliminez les éclats et interrompez vos sorts offensifs si elle les renvoie.",
        {{9906, "Peut renvoyer les sorts hostiles."}, {10061, "Fait apparaître un éclat d’obsidienne."}}),
    encounter(7291, "Galgann Martel-de-feu",
        "Galgann brûle les personnages proches et rend sa cible plus vulnérable au feu. Éliminez les compagnons qui l’entourent.",
        {{9482, "Augmente les dégâts de feu subis."}, {11969, "Inflige des dégâts de feu autour de Galgann."}}),
    encounter(7206, "Ancien gardien des pierres",
        "Le gardien emplit la salle de tourbillons. Laissez de la place au groupe pour contourner les tempêtes.",
        {{10132, "Invoque une tempête de sable."}}),
    encounter(4854, "Grimelok",
        "Le chef des troggs affaiblit le groupe et renforce ses alliés. Espacez-vous et détruisez son totem.",
        {{8292, "L’éclair rebondit sur les cibles proches."}, {11892, "Réduit la Force et l’Endurance des cibles proches."}, {8143, "Le totem dissipe certains contrôles sur ses alliés."}}),
    encounter(2748, "Archaedas",
        "Activez l’autel pour réveiller Archaedas. Les statues rejoignent progressivement le combat.",
        {{6524, "Étourdit les personnages proches."}, {10252, "Réveille les gardiens terrestres."}, {10258, "Réveille les gardiens de la chambre forte."}},
        {phases = {"Regroupez les petites statues dès leur réveil. Les gardiens plus puissants s’animent quand Archaedas perd des points de vie."}}),
}

-- Maraudon
bosses[349] = {
    encounter(13282, "Noxcion",
        "L’élémentaire se fractionne en petits rejetons. Le tank peut s’appuyer contre un mur pour éviter les projections.",
        {{21687, "Inflige des dégâts de Nature."}, {10966, "Repousse sa cible."}, {21707, "Fait apparaître cinq rejetons."}},
        {wing = "Orange", phases = {"À mi-vie, éliminez les rejetons pour reprendre le combat contre Noxcion."}}),
    encounter(12258, "Tranchefouet",
        "Cette plante géante frappe de front et sur les côtés proches de sa cible. Le groupe se place derrière elle.",
        {{40504, "Frappe la cible et ses alliés les plus proches."}}, {wing = "Orange"}),
    encounter(12236, "Seigneur Vylelangue",
        "Ce satyre armé d’un arc se téléporte et lance des bombes fumigènes. Éliminez les gardes et dispersez-vous.",
        {{21390, "Tire sur une cible et ses alliés proches."}, {21655, "Se téléporte brièvement vers l’avant."}, {7964, "Une bombe étourdit les personnages proches."}}, {wing = "Violette"}),
    encounter(12237, "Meshlok le Moissonneur",
        "Cette sentinelle végétale rare patrouille dans les tunnels. Le tank l’éloigne des groupes voisins.",
        {{13446, "Inflige un coup de mêlée puissant."}, {15593, "Repousse et étourdit les personnages proches."}}, {wing = "Violette", optional = true}),
    encounter(12225, "Celebras le Maudit",
        "Ce gardien corrompu ralentit le groupe tout en appelant des tréants. Sa défaite libère l’esprit associé à la quête du sceptre.",
        {{21793, "Inflige des dégâts de Nature et ralentit les personnages pris dans la zone."}, {21968, "Invoque des tréants corrompus."}, {12747, "Immobilise un personnage avec des racines."}}, {wing = "Intérieure"}),
    encounter(12203, "Glissement de terrain",
        "Ce colosse de pierre projette le tank et fait surgir de petits élémentaires. Éloignez-le des bords.",
        {{21808, "Étourdit les personnages proches et invoque des élémentaires."}, {10101, "Projette sa cible en arrière."}}, {wing = "Intérieure"}),
    encounter(13601, "Bricoleur Kadenaz",
        "Ce gobelin utilise des bombes et un lance-flammes. Le tank dirige le cône loin du groupe.",
        {{9143, "Fait exploser une bombe dans une zone ciblée."}, {21833, "Brûle les personnages dans un cône frontal."}}, {wing = "Intérieure"}),
    encounter(13596, "Grippe-charogne",
        "Ce crocilisque se cache dans les eaux de la partie inférieure de Maraudon. Engagez-le depuis un emplacement stable et gardez le tank en bonne santé.",
        {{21911, "Les attaques provoquent des blessures perçantes."}, {16495, "Mord une cible très affaiblie et rend des points de vie au crocilisque."}}, {wing = "Intérieure"}),
    encounter(12201, "Princesse Theradras",
        "La princesse projette et effraie le groupe sur une plateforme entourée d’eau. Le tank se place dos à une paroi solide.",
        {{21832, "Lance un rocher sur un personnage."}, {21909, "Repousse et blesse les personnages proches."}, {21869, "Paralyse sa cible et effraie les personnages voisins."}}, {wing = "Intérieure"}),
}

-- Temple d’Atal’Hakkar
bosses[109] = {
    encounter(8580, "Atal’alarion",
        "Résolvez l’énigme des statues de l’étage inférieur pour faire apparaître ce gardien. Le tank garde le groupe hors de son arc frontal.",
        {{12887, "Repousse les personnages devant lui."}, {6524, "Étourdit les personnages proches."}}, {optional = true}),
    encounter(5708, "Rejeton d’Hakkar",
        "Ce serpent rare peut être rencontré dans le temple. Surveillez ses dégâts périodiques de Nature.",
        {{12280, "Applique des dégâts de Nature périodiques."}}, {optional = true}),
    encounter(5712, "Zolo",
        "Un des six protecteurs des balcons qui bloquent l’accès au prophète. Détruisez son totem dès sa pose.",
        {{12058, "La foudre devient plus puissante à chaque rebond."}, {12506, "Le totem invoque régulièrement des squelettes."}}),
    encounter(5713, "Balafreur",
        "Ce protecteur des balcons frappe surtout le tank. Éliminez-le pour lever la barrière du prophète.",
        {{15580, "Porte un coup de mêlée renforcé."}}),
    encounter(5714, "Loro",
        "Ce protecteur des balcons utilise son bouclier contre les lanceurs de sorts. Laissez le tank engager le premier.",
        {{15655, "Étourdit sa cible avec un coup de bouclier."}}),
    encounter(5715, "Hukku",
        "Ce protecteur des balcons appelle des démons. Rassemblez les serviteurs et soignez les dégâts d’ombre.",
        {{12790, "Invoque des serviteurs démoniaques."}, {14887, "Projette des traits d’ombre sur les personnages proches."}}),
    encounter(5716, "Zul’Lor",
        "Ce protecteur des balcons affaiblit les personnages proches. Le groupe se disperse derrière lui.",
        {{40505, "Frappe plusieurs personnages proches."}, {12530, "Réduit les caractéristiques du groupe."}}),
    encounter(5717, "Mijan",
        "Ce protecteur des balcons prolonge le combat avec ses soins. Interrompez sa vague de soins et détruisez son totem.",
        {{11899, "Le totem soigne les alliés proches."}, {12492, "Rend des points de vie à une cible alliée."}}),
    encounter(5721, "Fauche-rêve",
        "Ce drake est sensible à un placement qui laisse le tank seul devant sa gueule.",
        {{12882, "Repousse les personnages dans un cône frontal."}, {12884, "Inflige des dégâts de Nature sur la durée aux personnages devant lui."}}),
    encounter(5720, "Tisserand",
        "Ce drake menace les personnages placés devant lui. Anticipez les projections si vous combattez près d’autres groupes.",
        {{12882, "Repousse les personnages dans un cône frontal."}, {12884, "Inflige des dégâts de Nature à l’avant du drake."}}),
    encounter({5710, 5711}, "Jammal’an et Ogom",
        "Ogom accompagne le prophète. Dissipez les afflictions, sortez des flammes et assignez une interruption aux soins de Jammal’an.",
        {{8376, "Le totem immobilise les personnages proches."}, {12468, "Enflamme une zone."}, {12492, "Soigne une cible alliée."}, {12479, "Retourne un personnage contre le groupe après un court délai."}, {11639, "Ogom inflige des dégâts périodiques d’ombre."}},
        {killNPCIDs = {5710, 5711}}),
    encounter(5719, "Morphaz",
        "Ce drake patrouille près d’Hazzas. Tournez-le à l’écart du groupe et gardez de la place derrière le tank.",
        {{12882, "Repousse les personnages placés devant le boss."}, {12884, "Le souffle acide frappe devant le boss."}}),
    encounter(5722, "Hazzas",
        "Ce drake patrouille près de Morphaz. Si les deux rejoignent le combat, le tank dirige les deux souffles hors du groupe.",
        {{12882, "Projette les personnages dans l’arc frontal."}, {12884, "Le souffle acide inflige des dégâts de Nature."}}),
    encounter(8443, "Avatar d’Hakkar",
        "Le rituel d’invocation attire des vagues de créatures. Utilisez le sang hakkari sur les flammes pour matérialiser l’avatar.",
        {{6607, "Étourdit et peut désarmer la cible."}, {12889, "Ralentit les incantations des personnages proches."}, {12888, "Retourne un personnage contre ses alliés."}},
        {optional = true, phases = {"Pendant le rituel, éliminez en priorité les suppresseurs qui tentent de l’interrompre. Une fois l’avatar présent, gardez les personnages contrôlés à distance du groupe."}}),
    encounter(5709, "Ombre d’Eranikus",
        "L’ombre du dragon devient accessible après Jammal’an. Éliminez les draconiens voisins avant d’engager Eranikus.",
        {{12890, "Plonge un personnage dans un sommeil profond et le rend temporairement invulnérable."}, {12884, "Inflige des dégâts de Nature dans un cône frontal."}, {11876, "Repousse et étourdit les personnages proches."}}),
}

-- Hache-Tripes
bosses[429] = {
    encounter(14354, "Pusillin", "Suivez le diablotin et nettoyez le chemin entre ses arrêts. Une fois acculé, il vous attaque avec d’autres diablotins.", {
        {15228, "Interrompez sa boule de feu."},
        {22424, "Une explosion de feu frappe les personnages proches."},
    }, { wing = "Est", optional = true }),
    encounter({14327, 14349}, "Lethtendris et Pimgib", "Maîtrisez le familier pendant que vous interrompez la démoniste, puis achevez le second adversaire.", {
        {14887, "Lethtendris lance une volée de traits de l’ombre."},
        {13338, "Dissipez la malédiction qui ralentit les incantations du soigneur."},
        {22713, "Les attaques de feu de Pimgib rendent leurs cibles plus vulnérables au feu."},
    }, { wing = "Est", killNPCIDs = {14327, 14349} }),
    encounter(13280, "Hydrogénos", "Écartez-vous des gerbes d’eau et ramenez les petits élémentaires au tank avant de reprendre le combat sur le boss.", {
        {22419, "Le contre-courant désarme la cible."},
        {22714, "Hydrogénos appelle un élémentaire d’eau."},
        {22421, "L’élémentaire fait jaillir un énorme geyser."},
    }, { wing = "Est" }),
    encounter(11490, "Zevrim Sabot-de-ronce", "Le satyre immobilise un joueur sur l’autel. Maintenez cette cible en vie pendant le sacrifice.", {
        {22478, "Une aura inflige des dégâts d’ombre périodiques à proximité."},
        {22651, "Le sacrifice étourdit sa victime et lui draine des points de vie."},
    }, { wing = "Est" }),
    encounter(11492, "Alzzin le Modeleur", "Anticipez les changements de forme du satyre et éliminez les diablotins qui arrivent en fin de combat.", {
        {22689, "Sa forme de loup attaque durement au corps à corps."},
        {22691, "Alzzin désarme temporairement sa cible."},
        {7948, "Interrompez sa régénération."},
    }, { wing = "Est" }),
    encounter(16097, "Isalien", "Cette rencontre invoquée pendant la suite d’armure de donjon attire aussi un familier. Interrompez les soins d’Isalien et éloignez les renforts des soigneurs.", {
        {27637, "Un sort de soins que le groupe peut interrompre."},
        {27639, "Isalien appelle son familier."},
    }, { wing = "Est", optional = true }),
    encounter(11489, "Tendris Crochebois", "Dégagez la zone avant le combat et laissez le tank l’isoler. Les racines empêchent de s’éloigner de ses attaques de proximité.", {
        {22924, "Des lianes entravent les personnages proches."},
        {5568, "Le piétinement touche les cibles au corps à corps."},
    }, { wing = "Ouest" }),
    encounter(11488, "Illyanna Corvichêne", "Regroupez le familier et la chasseuse près du tank tout en laissant les combattants à distance s’écarter les uns des autres.", {
        {22908, "Une volée couvre une zone à distance."},
        {22910, "Un piège d’immolation brûle un joueur qui le déclenche."},
    }, { wing = "Ouest" }),
    encounter(11487, "Magistère Kalendris", "Préférez les interruptions à la simple course aux dégâts. Surveillez le joueur contrôlé pour éviter qu’il ne s’en prenne au groupe.", {
        {22919, "Un canal d’ombre blesse et ralentit sa victime."},
        {7645, "Le magistère prend le contrôle d’un joueur."},
    }, { wing = "Ouest" }),
    encounter(11467, "Tsu’zee", "Cette satyre rare gêne le tank par ses contrôles. Laissez-lui reprendre la menace avant de relancer vos dégâts.", {
        {12540, "Surine et désoriente la cible."},
        {21060, "Aveugle une cible et l’écarte temporairement du combat."},
    }, { wing = "Ouest", optional = true }),
    encounter(11496, "Immol’thar", "Coupez l’alimentation des cinq pylônes pour lever la barrière, puis détruisez les yeux qu’Immol’thar invoque pendant le combat.", {
        {22899, "Le démon invoque un œil."},
        {16128, "Une morsure infecte la cible principale."},
        {8269, "La frénésie accroît la pression sur le tank."},
    }, { wing = "Ouest" }),
    encounter(11486, "Prince Tortheldrin", "Le prince devient accessible après la chute d’Immol’thar. Les combattants de mêlée prennent leurs distances pendant son tourbillon.", {
        {13736, "Le prince tourbillonne au corps à corps."},
        {20537, "Le contre-sort interrompt une incantation."},
    }, { wing = "Ouest" }),
    encounter(14506, "Seigneur Hel'nurath", nil, {
        {17146}, {23224}, {18670}, {20989},
    }, { wing = "Ouest", optional = true, encounterType = "summoned" }),
    encounter(14326, "Garde Mol’dar", "Passez sans tuer le garde si vous visez le tribut. En combat, les cibles fragiles doivent anticiper sa charge.", {
        {15749, "Le garde charge une cible à distance."},
        {11972, "Un coup de bouclier interrompt les incantations."},
    }, { wing = "Nord", optional = true }),
    encounter(14322, "Kreeg le Marteleur", "Contournez le brasseur pour le tribut. Si vous l’affrontez, dispersez-vous autour du tank et reculez pour son tourbillon.", {
        {22833, "Kreeg crache sa boisson sur ses adversaires et réduit leurs chances de toucher."},
        {15577, "Le tourbillon frappe au corps à corps."},
    }, { wing = "Nord", optional = true }),
    encounter(14321, "Garde Fengus", "Pour conserver le tribut complet, profitez de la patrouille du garde pour atteindre le coffre sans l’engager.", {
        {15749, "Une charge punit les joueurs à distance."},
        {8269, "Fengus entre en frénésie en fin de combat."},
    }, { wing = "Nord", optional = true }),
    encounter(14323, "Garde Slip’kik", "Réparez le piège du couloir pour neutraliser le garde lors d’une tentative de tribut.", {
        {15749, "Le garde bondit sur une cible distante."},
        {11972, "Son coup de bouclier interrompt un sort."},
    }, { wing = "Nord", optional = true }),
    encounter(14325, "Capitaine Kromcrush", "Un déguisement ogre permet de détourner le capitaine pour le tribut. S’il combat, contenez ses renforts et évitez les groupes voisins en cas de peur.", {
        {19134, "Un cri apeure les personnages proches."},
        {22860, "Le capitaine appelle des renforts."},
    }, { wing = "Nord", optional = true }),
    encounter(11501, "Roi Gordok", "Pendant la bataille du trône, interrompez les soins de Cho’Rush et gardez-le vivant si vous souhaitez un tribut complet.", {
        {22886, "Le roi lance une charge berserker à distance."},
        {15708, "La frappe mortelle réduit les soins reçus par sa cible."},
        {16727, "Le piétinement étourdit les cibles autour du roi."},
    }, { wing = "Nord" }),
    encounter(14324, "Cho’Rush l’Observateur", "Le conseiller peut se comporter comme un mage, un prêtre ou un chaman. Ajustez vos interruptions aux sorts qu’il lance dans votre tentative.", {
        {38209, "Dans le rôle de prêtre, il soigne ses alliés."},
        {15982, "Dans le rôle de chaman, il lance une vague de soins."},
        {15531, "Dans le rôle de mage, il immobilise les cibles proches avec le givre."},
    }, { wing = "Nord", optional = true }),
}

-- Stratholme
bosses[329] = {
    encounter(10558, "Chanteloge Forrestin", "Ce chanteur rare peut apparaître dans les rues. Le tank peut s’abriter des tirs pour l’obliger à se rapprocher.", {
        {16798, "Une berceuse met temporairement ses victimes hors de combat."},
        {14443, "Un tir multiple menace plusieurs cibles."},
    }, { wing = "Ville", optional = true }),
    encounter(10393, "Krân", "Ce squelette lanceur de sorts peut apparaître dans la ville. Quittez la zone de son blizzard et interrompez ses traits de givre.", {
        {8364, "Un blizzard inflige des dégâts répétés dans une zone."},
        {16799, "Un trait de givre ralentit la cible touchée."},
    }, { wing = "Ville", optional = true }),
    encounter(10516, "Le Condamné", "L’esprit est accompagné d’autres fantômes. Éliminez-les rapidement et dispersez-vous pour limiter les immobilisations.", {
        {14907, "Une nova de givre immobilise les cibles proches."},
    }, { wing = "Ville" }),
    encounter(11058, "Fras Siabi", "Ouvrir sa boîte de tabac peut provoquer l’apparition du marchand. Repoussez-le loin des joueurs qui récupèrent les fournitures.", {
        {7964, "Une bombe fumigène perturbe les cibles proches."},
        {17294, "Un souffle de feu frappe devant Fras."},
    }, { wing = "Ville", optional = true }),
    encounter(11143, "Postier Malown", "Les boîtes aux lettres peuvent libérer des postiers et provoquer l’arrivée de Malown. Nettoyez les groupes alentour et ouvrez les boîtes une par une.", {
        {12542, "La cible prend la fuite sous l’effet de la peur."},
        {13338, "La malédiction ralentit l’incantation des sorts."},
    }, { wing = "Ville", optional = true }),
    encounter(10808, "Timmy le Cruel", "La goule surgit lorsque les défenseurs de la cour sont éliminés. Laissez le tank la fixer avant sa montée en rage.", {
        {17470, "La goule lacère sa cible avec ses griffes."},
        {8599, "La rage augmente la pression sur sa cible."},
    }, { wing = "Ville" }),
    encounter(11032, "Malor le Zélé", "Cet officier de la Croisade se trouve dans le bastion. Interrompez ses soins et tenez-vous hors de portée de ses coups de zone.", {
        {12734, "Un coup au sol frappe les cibles au corps à corps."},
        {15493, "Malor tente de se soigner avec la Lumière."},
    }, { wing = "Ville", optional = true }),
    encounter(11120, "Forgeur de marteaux cramoisi", "La forge de la Croisade peut faire apparaître cet adversaire lié aux plans de forge. Éloignez-le des autres défenseurs du bastion.", {
        {17445, "Cette attaque inflige des dégâts de feu et réduit l’armure de la cible."},
    }, { wing = "Ville", optional = true }),
    encounter(10997, "Maître canonnier Willey", "Éliminez les fusiliers qui affluent. Les canons de la salle permettent de contrer les renforts.", {
        {17279, "Willey appelle un fusilier cramoisi."},
        {15615, "Willey interrompt une incantation au corps à corps."},
    }, { wing = "Ville" }),
    encounter(10811, "Archiviste Galford", "Séparez-vous dans la bibliothèque et interrompez la pyro-explosion. Le soigneur doit pouvoir se déplacer librement.", {
        {17274, "Galford incante une pyro-explosion à forts dégâts."},
        {17366, "Une nova de feu frappe autour de l’archiviste."},
    }, { wing = "Ville" }),
    encounter({10813, 10812}, "Grand croisé Dathrohan / Balnazzar", "Le chef de la Croisade commence sous son apparence humaine. Lorsqu’il révèle sa forme de démon, surveillez les peurs, sommeils et prises de contrôle.", {
        {17286, "Dathrohan frappe avec son marteau de croisé."},
        {17288, "Le croisé révèle sa forme de Balnazzar."},
        {13704, "Un cri psychique fait fuir les cibles proches."},
        {15690, "Balnazzar prend le contrôle d’un joueur."},
    }, { wing = "Ville" }),
    encounter({16101, 16102}, "Jarien et Sothos", "Le brasero de la suite d’armure de donjon invoque ces deux adversaires dans le bastion. Le tank garde les deux esprits à portée pendant que le groupe concentre ses attaques.", {
        {16856, "Jarien réduit les soins reçus par sa cible avec une frappe mortelle."},
        {27641, "Sothos effraie un joueur."},
        {27650, "Le survivant devient plus dangereux lorsque son partenaire tombe."},
    }, { wing = "Ville", optional = true, killNPCIDs = {16101, 16102} }),
    encounter(10435, "Magistrat Barthilas", "En entrant par la porte de service, vous pouvez voir le magistrat courir vers la place. Évitez les murs de renforts et gardez une marge pour le recul.", {
        {14099, "Un coup puissant repousse la cible."},
        {10887, "Un coup brutal frappe les joueurs proches."},
    }, { wing = "Mort-vivants" }),
    encounter(10436, "Baronne Anastari", "La baronne disparaît quand elle possède un joueur. Ramenez ce joueur sous la moitié de ses points de vie pour le libérer et faire réapparaître la baronne.", {
        {17244, "Possède temporairement un membre du groupe."},
        {18327, "Les lanceurs de sorts peuvent être réduits au silence."},
    }, { wing = "Mort-vivants" }),
    encounter(10437, "Nerub’enkan", "Ramassez les scarabées au fur et à mesure. Les joueurs entravés ne doivent pas rester hors de portée du soigneur.", {
        {4962, "Un cocon de toile entrave le déplacement."},
        {17235, "Le nérubien relève un scarabée mort-vivant."},
    }, { wing = "Mort-vivants" }),
    encounter(10438, "Maleki le Blafard", "Interrompez le drain de vie pour empêcher Maleki de se soigner, puis surveillez les cibles emprisonnées dans la glace.", {
        {17238, "Maleki draine la vie d’un joueur au profit de la sienne."},
        {16869, "Un tombeau de glace neutralise provisoirement sa victime."},
    }, { wing = "Mort-vivants" }),
    encounter(10809, "Échine-de-pierre", "Cette gargouille rare patrouille près des ziggourats. Isolez-la pour que son saignement ne s’ajoute pas aux dégâts des groupes voisins.", {
        {14331, "Une déchirure cause des dégâts périodiques."},
    }, { wing = "Mort-vivants", optional = true }),
    encounter(11121, "Fabricant d’épées de la Garde noire", "Les plans de forge de la ville peuvent attirer ce défenseur. Nettoyez les alentours avant de les examiner.", {
        {16867, "La malédiction réduit les chances de toucher de sa victime."},
    }, { wing = "Mort-vivants", optional = true }),
    encounter(10439, "Ramstein Grandgosier", "Après l’ouverture de la place, éliminez les abominations pour le faire sortir. Le tank se place dos à un obstacle afin de limiter les déplacements imposés.", {
        {17307, "Un coup violent neutralise la cible principale."},
        {5568, "Ramstein piétine les joueurs proches."},
    }, { wing = "Mort-vivants" }),
    encounter(10440, "Baron Vaillefendre", "Gardez le baron écarté du groupe et éliminez les squelettes qu’il relève avant qu’ils ne renforcent sa survie.", {
        {15708, "La frappe mortelle affaiblit les soins reçus par le tank."},
        {17467, "L’aura impie inflige des dégâts périodiques aux joueurs proches."},
        {17473, "Le baron relève des squelettes."},
    }, { wing = "Mort-vivants" }),
}

-- Scholomance
bosses[289] = {
    encounter(14861, "Régisseuse sanglante de Kirtonos", "La régisseuse détient du sang d’innocents pour l’invocation sur le balcon. Isolez-la et dissipez le poison si possible.", {
        {3609, "Le poison peut paralyser sa cible."},
        {22371, "Une malédiction affaiblit sa cible."},
    }, { optional = true }),
    encounter(10506, "Kirtonos le Héraut", "Invoquez-le au brasero du balcon avec du sang d’innocents. Dégagez le bord du balcon avant ses attaques d’ailes et interrompez sa volée lorsqu’il change de forme.", {
        {12882, "Un battement d’ailes repousse les cibles proches."},
        {17228, "Dans son autre forme, Kirtonos lance une volée de traits de l’ombre."},
        {14515, "Il peut prendre le contrôle d’un joueur."},
    }, { optional = true }),
    encounter(10503, "Jandice Barov", "Repérez la véritable Jandice lorsque les illusions apparaissent. Faites récupérer les doubles par le tank si vous ne pouvez pas l’identifier immédiatement.", {
        {17773, "Jandice invoque plusieurs illusions."},
        {16098, "La malédiction augmente les dégâts physiques subis."},
    }, { optional = true }),
    encounter(11622, "Cliquettripes", "Tirez le squelette à distance des autres groupes de la fosse. Placez le tank dos à un mur pour garder le combat sur place.", {
        {10101, "Un coup projette la cible en arrière."},
        {16727, "Le piétinement étourdit les cibles qui l’entourent."},
    }),
    encounter(14516, "Chevalier de la mort Ravassombre", "Cette invocation de la quête de monture de chaman arrive après les vagues d’esprits. Gardez le groupe rassemblé près du tank tout en évitant ses attaques frontales.", {
        {22644, "Le chevalier dérobe de la vie à sa cible."},
        {15284, "Un enchaînement frappe devant lui."},
    }, { optional = true }),
    encounter(10433, "Marduk Noirétang", "Espacez-vous lorsque ce garde du laboratoire lance des sorts d’ombre. Les combattants de mêlée restent hors de son attaque frontale.", {
        {17695, "Son aura profanatrice menace les joueurs proches."},
        {17228, "Une volée blesse plusieurs cibles."},
    }, { optional = true }),
    encounter(10432, "Vectus", "Les étudiants de l’amphithéâtre peuvent submerger un groupe qui engage trop vite. Placez-vous hors de la zone de feu et interrompez les incantations.", {
        {18399, "Une colonne de flammes frappe une zone ciblée."},
        {17277, "Une vague explosive touche les joueurs proches."},
    }, { optional = true }),
    encounter(10508, "Ras Murmegivre", "La liche utilise le givre et la peur. Nettoyez le laboratoire avant d’engager et préparez les dissipations d’effets de mouvement.", {
        {8398, "Une volée de traits de givre blesse plusieurs cibles."},
        {18763, "Un gel immobilise sa cible."},
        {12096, "Ras fait fuir un joueur."},
    }),
    encounter(16118, "Kormok", "Le brasero du laboratoire appelle cet ogre pour la suite d’armure de donjon. Les combattants à distance se concentrent sur les mages et les serviteurs lorsqu’il les invoque.", {
        {20741, "Une volée de traits d’ombre menace le groupe."},
        {27688, "Un bouclier d’os protège Kormok."},
        {27695, "L’ogre invoque des mages squelettes."},
    }, { optional = true }),
    encounter(10505, "Instructrice Malicia", "Interrompez ses soins directs et dissipez sa régénération si vous le pouvez. Restez à portée de votre soigneur pendant les effets de corruption.", {
        {17843, "Malicia lance un soin rapide."},
        {8362, "Un effet de soins persiste sur sa cible."},
        {18376, "La corruption inflige des dégâts sur la durée."},
    }),
    encounter(11261, "Docteur Theolen Krastinov", "Le docteur accumule du saignement sur sa cible et accélère ses attaques en fin de combat.", {
        {16509, "La lacération entraîne un saignement."},
        {8269, "La frénésie renforce les attaques du docteur."},
    }),
    encounter(10901, "Gardien du savoir Polkelt", "Écartez les joueurs fragiles et surveillez les effets d’infection. Sortez de leur rayon si plusieurs joueurs sont exposés.", {
        {18149, "Une infection volatile menace les joueurs qui se regroupent."},
        {8245, "Un acide corrosif atteint la cible."},
    }),
    encounter(10504, "Seigneur Alexei Barov", "Dégagez la salle puis laissez le tank tenir Barov à l’écart. Dissipez le voile lorsqu’il compromet les soins sur sa cible.", {
        {17467, "Une aura impie touche les joueurs proches."},
        {17820, "Un voile d’ombre réduit les soins reçus."},
    }),
    encounter(10507, "Le Voracien", "Cette abomination frappe et repousse les joueurs autour d’elle. Gardez les cibles fragiles à distance et le tank adossé à un mur.", {
        {25174, "Un enchaînement affaiblit l’armure des cibles touchées."},
        {10101, "Un coup envoie la cible en arrière."},
    }),
    encounter(10502, "Dame Illucia Barov", "Nettoyez l’accès à sa chambre pour que les joueurs apeurés n’attirent aucun ennemi. Interrompez ses sorts lorsque le soigneur est sous silence.", {
        {12542, "Une peur éloigne temporairement la cible."},
        {15487, "Un silence empêche d’incanter."},
    }),
    encounter(1853, "Sombre Maître Gandling", "Le directeur apparaît après la défaite des six gardiens. Si un portail vous isole, éliminez les squelettes de la pièce pour revenir auprès du groupe.", {
        {17950, "Un portail d’ombre envoie un joueur dans une pièce latérale."},
        {18702, "La malédiction du directeur affaiblit sa cible."},
        {15790, "Gandling canalise des projectiles des Arcanes."},
    }),
}

-- Pic Rochenoire, ailes basse et haute (carte 229 du client 12340).
bosses[229] = {
    encounter(9219, "Boucher Pierre-du-pic", "Cet ogre rare peut se trouver parmi les gardes de l’entrée. Isolez-le avec son groupe et laissez le tank reprendre la menace avant d’attaquer.", {
    }, { optional = true, encounterType = "rare" }),
    encounter(9218, "Seigneur de bataille Pierre-du-pic", "Cet ogre rare peut rejoindre un groupe des casernes. Nettoyez les patrouilles avant de l’engager pour éviter un combat sur plusieurs fronts.", {
    }, { optional = true, encounterType = "rare" }),
    encounter(9217, "Seigneur magus Pierre-du-pic", "Le magus rare peut transformer un joueur et améliorer les attaques de ses alliés. Interrompez ses incantations en priorité.", {
        {13323, "Transforme provisoirement sa cible en mouton."},
        {6742, "Une soif de sang accélère les attaques de la cible."},
    }, { optional = true, encounterType = "rare" }),
    encounter(9196, "Généralissime Omokk", "Laissez le tank s’adosser à un mur. Préparez des soins plus soutenus lorsque l’ogre entre en frénésie.", {
        {10101, "Un coup projette sa cible en arrière."},
        {8269, "Omokk entre en frénésie."},
    }),
    encounter(9236, "Chasseresse des ombres Vosh’gajin", "Écartez les ennemis proches puis surveillez la cible de son maléfice. Le tank secondaire ou un contrôle peut gagner du temps pendant l’effet.", {
        {16097, "Un maléfice neutralise provisoirement sa cible."},
        {16098, "Sa malédiction amplifie les dégâts physiques subis."},
    }),
    encounter(9237, "Maître de guerre Voone", "Évitez son enchaînement frontal et gardez le tank à portée du soigneur lorsqu’un uppercut le repousse.", {
        {16856, "La frappe mortelle réduit les soins reçus."},
        {10966, "Un uppercut projette sa cible."},
        {16075, "Voone lance une hache sur une cible à distance."},
    }),
    encounter(9596, "Bannok Hache-sinistre", "Cet orc rare occupe la partie basse du pic. Tuez ses alliés et anticipez les jets de hache qui perturbent les joueurs à distance.", {
        {6466, "Bannok lance une hache sur une cible."},
    }, { optional = true, encounterType = "rare" }),
    encounter(9718, "Ghok Bounnebaffe", "Repérez ce rare parmi les groupes du pic. Laissez le tank contrôler l’ensemble du groupe avant de concentrer vos dégâts sur lui.", {
    }, { optional = true, encounterType = "rare" }),
    encounter(10596, "Matriarche Couveuse", "Anticipez les petites araignées et dissipez le lait de la mère. Les joueurs cristallisés auront besoin d’un groupe bien réparti pour tenir la salle.", {
        {16468, "Le lait de la mère empoisonne sa cible."},
        {16104, "La cristallisation immobilise un personnage."},
        {16103, "La matriarche invoque une petite araignée."},
    }),
    encounter(10376, "Croc cristallin", "Cette araignée rare peut se trouver dans les tunnels. Rassemblez les jeunes araignées près du tank.", {
        {16103, "L’araignée fait appel à sa progéniture."},
    }, { optional = true, encounterType = "rare" }),
    encounter(10584, "Urok Hurleruine", "La tête d’Omokk et la pique du défi déclenchent des vagues d’ogres. Défendez la zone pendant les vagues et éloignez les cibles apeurées des patrouilles.", {
        {16508, "Un rugissement intimidant effraie les ennemis proches."},
        {16509, "Une lacération fait saigner la cible."},
    }, { optional = true, encounterType = "summoned" }),
    encounter(9736, "Intendant Zigris", "Approchez-le à couvert pour que le tank obtienne sa menace. Surveillez le filet et les étourdissements lorsque Zigris prend ses distances.", {
        {16497, "Une bombe étourdit les cibles touchées."},
        {15609, "Un filet entrave le déplacement de sa victime."},
        {15504, "L’intendant récupère des points de vie avec une potion."},
    }),
    encounter({10220, 10268}, "Halycon et Gizrul l’esclavagiste", "Après Halycon, Gizrul arrive pour prendre le relais. Terminez les derniers loups et laissez le tank intercepter Gizrul avant de vider vos ressources.", {
        {13738, "Halycon ouvre un saignement sur sa cible."},
        {16495, "Gizrul porte une morsure puissante."},
        {8269, "Gizrul entre en frénésie."},
    }, { killNPCIDs = {10220, 10268} }),
    encounter(9568, "Seigneur Wyrmthalak", "Tournez le draconide à l’opposé du groupe et conservez de quoi contrôler les renforts qu’il appelle pendant le combat.", {
        {20691, "Un enchaînement frappe les joueurs devant Wyrmthalak."},
        {11130, "Une vague explosive touche les personnages proches."},
        {20686, "Le draconide projette sa cible."},
    }),
    encounter(16080, "Mor Sabot-gris", "Le brasero de la suite d’armure de donjon permet d’invoquer ce druide. Interrompez ses soins en forme humanoïde et adaptez votre placement lorsqu’il se transforme.", {
        {27527, "Mor lance un toucher guérisseur."},
        {27530, "Un ouragan balaie une zone."},
        {27564, "Sous forme de dragon féerique, Mor peut renvoyer les sorts."},
    }, { optional = true, encounterType = "summoned" }),
    encounter(10263, "Gangregarde ardent", "Ce démon rare peut apparaître près du laboratoire. Écartez-vous pendant ses explosions, surtout si les autres groupes sont encore actifs.", {
        {16046, "Une vague explosive frappe et ralentit les cibles proches."},
        {15548, "Un coup de tonnerre ralentit les déplacements et les attaques des joueurs proches."},
    }, { optional = true, encounterType = "rare" }),

    -- Aile haute : scripts BlackrockSpire et crédits DungeonEncounter 276–280.
    encounter(9816, "Pyrogarde Prophète ardent", "L’élémentaire reste prisonnier au début du rituel. Éliminez les geôliers et laissez le tank prendre l’élémentaire quand il se libère.", {
        {23462, "Une nova de Feu touche les joueurs proches de l’élémentaire."},
        {23341, "Le souffle rend ses cibles plus vulnérables aux dégâts de Feu."},
        {17274, "Une pyro-explosion inflige des dégâts de Feu à sa cible et continue de la brûler."},
    }, { wingID = "upper", encounterType = "event", phases = {
        "Rassemblez le groupe avant de lancer le rituel à l’autel. Les geôliers sont la première priorité.",
        "Quand l’élémentaire se libère, les joueurs à distance laissent de l’espace autour du tank.",
    } }),
    encounter(10264, "Solakar Voluteflamme", "Le défi de la colonie commence par des vagues de draconides. Empêchez les renforts de faire éclore les œufs et gardez le groupe réuni jusqu’à l’arrivée de Solakar.", {
        {15746, "Les draconides ouvrent les œufs proches pendant les vagues."},
        {16727, "Le piétinement de Solakar étourdit les joueurs proches."},
    }, { wingID = "upper", optional = true, encounterType = "event" }),
    encounter(10509, "Jed Guette-runes", "Ce guetteur rare peut apparaître dans les passages de l’aile haute. Dégagez les patrouilles avant de l’engager.", {
        {14516, "Une attaque d’arme frappe sa cible principale."},
        {11972, "Le coup de bouclier peut interrompre l’incantation de sa cible."},
        {15749, "Une charge peut repousser un adversaire à distance."},
    }, { wingID = "upper", optional = true, encounterType = "rare" }),
    encounter({10429, 10339}, "Chef de guerre Rend Main-noire et Gyth", "Survivez aux vagues de l’arène. Gyth entre ensuite avec Rend, qui rejoint le combat à pied lorsque sa monture faiblit.", {
        {16390, "Gyth souffle du Feu devant lui. Le tank l’oriente loin du groupe."},
        {16359, "Le souffle acide de Gyth réduit l’armure des joueurs devant lui."},
        {16350, "Gyth lance un cône de Givre qui étourdit ses cibles."},
        {13736, "Rend tourbillonne. Écartez les combattants de mêlée pendant l’attaque."},
        {16856, "La frappe de Rend réduit les soins reçus par sa cible."},
    }, { wingID = "upper", encounterType = "event", killNPCIDs = {10429, 10339}, phases = {
        "Le tank récupère les vagues à leur arrivée. Gardez une zone libre pour la phase montée.",
        "Après la descente de Rend, séparez les deux ennemis pour garder leurs attaques frontales hors du groupe.",
    } }),
    encounter(10899, "Goraluk Brisenclume", "Ce forgeron de l’aile haute sert de cible à La forge des démons. Si vous faites cette quête, utilisez la pique sur son cadavre avant de partir.", {
        {15580, "Un coup d’arme frappe la cible de Goraluk."},
        {16172, "Un coup à la tête réduit l’Endurance de la cible."},
        {6253, "Un revers étourdit la cible."},
    }, { wingID = "upper", optional = true, encounterType = "rare" }),
    encounter(10430, "La Bête", "Le chien du magma garde le fond de l’aile haute. Éloignez-le des groupes voisins pour éviter que sa peur et ses projections vous y entraînent.", {
        {16785, "Une explosion de Feu touche et repousse les joueurs proches."},
        {14100, "Un rugissement terrifie les joueurs proches."},
        {15570, "Une immolation continue de brûler sa cible."},
        {16636, "La Bête peut charger un adversaire à distance."},
    }, { wingID = "upper", phases = {
        "Après le combat, le dépeçage de la Bête peut faire apparaître Pépin Preste-Jugeote.",
    } }),
    encounter(16042, "Seigneur Valthalak", "Utilisez le brasero de la suite d’armure de donjon dans la salle de la Bête pour invoquer Valthalak. Les combattants à distance éliminent les assassins spectraux dès leur arrivée.", {
        {27249, "Le seigneur invoque un assassin spectral."},
        {27382, "Une volée de traits d’Ombre blesse plusieurs joueurs."},
        {27286, "Une attaque d’Ombre frappe sa cible."},
        {8269, "Valthalak accélère ses attaques en fin de combat."},
    }, { wingID = "upper", optional = true, encounterType = "summoned" }),
    encounter(10363, "Général Drakkisath", "Le général se tient avec deux gardes chromatiques. Contrôlez ou éloignez les gardes et prévoyez un autre tank si Déflagration détourne le général de sa cible principale.", {
        {16419, "Une colonne de Feu frappe la zone visée. Sortez de son rayon."},
        {15284, "Un enchaînement peut atteindre un autre joueur près du tank."},
        {16805, "Le joueur en flammes panique et brûle ses alliés proches. Le général peut changer de cible."},
        {12097, "Une attaque réduit l’armure de sa cible."},
    }, { wingID = "upper" }),
}

local spireWings = { lower = "Pic de Rochenoire inférieur", upper = "Pic de Rochenoire supérieur" }
for _, boss in ipairs(bosses[229]) do
    boss.wingID = boss.wingID or "lower"
    boss.wing = spireWings[boss.wingID]
end
