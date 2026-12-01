local journal = DungeonCodex

journal.WotLKInstances = {
    {
        id = "utgarde-keep", mapID = 574, name = "Donjon d’Utgarde", names = {enUS = "Utgarde Keep"},
        icon = "Interface\\LFGFrame\\LFGIcon-UTGARDE", kind = "dungeon", levels = {69, 72},
        entrance = {areaID = 491, x = 0.57173, y = 0.46129, label = "Entrée : Donjon d’Utgarde"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "nexus", mapID = 576, name = "Le Nexus", names = {enUS = "The Nexus"},
        icon = "Interface\\LFGFrame\\LFGIcon-THENEXUS", kind = "dungeon", levels = {71, 73},
        entrance = {areaID = 486, x = 0.27498, y = 0.25889, label = "Entrée : Le Nexus"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "azjol-nerub", mapID = 601, name = "Azjol-Nérub", names = {enUS = "Azjol-Nerub"},
        icon = "Interface\\LFGFrame\\LFGIcon-AZJOLNERUB", kind = "dungeon", levels = {72, 74},
        entrance = {areaID = 488, x = 0.25898, y = 0.50987, label = "Entrée : Azjol-Nérub"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "ahnkahet", mapID = 619, name = "Ahn’kahet : l’Ancien royaume",
        names = {enUS = "Ahn'kahet: The Old Kingdom", frFR = "Ahn'kahet: l'Ancien royaume"},
        icon = "Interface\\LFGFrame\\LFGIcon-AHNKALET", kind = "dungeon", levels = {73, 75},
        entrance = {areaID = 488, x = 0.28527, y = 0.5176, label = "Entrée : Ahn’kahet : l’Ancien royaume"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "draktharon", mapID = 600, name = "Donjon de Drak’Tharon", names = {enUS = "Drak'Tharon Keep"},
        icon = "Interface\\LFGFrame\\LFGIcon-DRAKTHARON", kind = "dungeon", levels = {74, 76},
        entrance = {areaID = 490, x = 0.17271, y = 0.21181, label = "Entrée : Donjon de Drak’Tharon"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "violet-hold", mapID = 608, name = "Le fort Pourpre", names = {enUS = "Violet Hold"},
        icon = "Interface\\LFGFrame\\LFGIcon-THEVIOLETHOLD", kind = "dungeon", levels = {75, 77},
        entrance = {areaID = 504, x = 0.68865, y = 0.70705, label = "Entrée : Le fort Pourpre", floor = 1},
        difficulties = {"n5", "h5"}
    },
    {
        id = "gundrak", mapID = 604, name = "Gundrak", names = {enUS = "Gundrak"},
        icon = "Interface\\LFGFrame\\LFGIcon-GUNDRAK", kind = "dungeon", levels = {76, 78},
        entrance = {areaID = 496, x = 0.76022, y = 0.20792, labelKey = "North entrance", triggerID = 5206},
        entrances = {
            {areaID = 496, x = 0.76022, y = 0.20792, labelKey = "North entrance", triggerID = 5206},
            {areaID = 496, x = 0.81422, y = 0.29084, labelKey = "South entrance", triggerID = 5205},
        },
        difficulties = {"n5", "h5"}
    },
    {
        id = "halls-of-stone", mapID = 599, name = "Les salles de Pierre", names = {enUS = "Halls of Stone"},
        icon = "Interface\\LFGFrame\\LFGIcon-HALLSOFSTONE", kind = "dungeon", levels = {77, 79},
        entrance = {areaID = 495, x = 0.39439, y = 0.26908, label = "Entrée : Les salles de Pierre"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "halls-of-lightning", mapID = 602, name = "Les salles de Foudre", names = {enUS = "Halls of Lightning"},
        icon = "Interface\\LFGFrame\\LFGIcon-HALLSOFLIGHTNING", kind = "dungeon", levels = {79, 80},
        entrance = {areaID = 495, x = 0.45437, y = 0.21281, label = "Entrée : Les salles de Foudre"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "oculus", mapID = 578, name = "L’Oculus", names = {enUS = "The Oculus"},
        icon = "Interface\\LFGFrame\\LFGIcon-THEOCULUS", kind = "dungeon", levels = {79, 80},
        entrance = {areaID = 486, x = 0.27525, y = 0.26747, label = "Entrée : L’Oculus"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "utgarde-pinnacle", mapID = 575, name = "Cime d’Utgarde", names = {enUS = "Utgarde Pinnacle"},
        icon = "Interface\\LFGFrame\\LFGIcon-UTGARDEPINNACLE", kind = "dungeon", levels = {79, 80},
        entrance = {areaID = 491, x = 0.57292, y = 0.46895, label = "Entrée : Cime d’Utgarde"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "culling-of-stratholme", mapID = 595, name = "L’Épuration de Stratholme",
        names = {enUS = "The Culling of Stratholme", frFR = "L'épuration de Stratholme"},
        icon = "Interface\\LFGFrame\\LFGIcon-CAVERNSOFTIME", kind = "dungeon", levels = {79, 80},
        entrance = {areaID = 161, x = 0.61606, y = 0.62691, label = "Entrée : L’Épuration de Stratholme"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "trial-of-the-champion", mapID = 650, name = "Épreuve du champion",
        names = {enUS = "Trial of the Champion", frFR = "L'épreuve du champion"},
        icon = "Interface\\LFGFrame\\LFGIcon-ARGENTDUNGEON", kind = "dungeon", levels = {79, 80},
        entrance = {areaID = 492, x = 0.74184, y = 0.20675, label = "Entrée : Épreuve du champion"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "forge-of-souls", mapID = 632, name = "La Forge des âmes",
        names = {enUS = "The Forge of Souls", frFR = "Forge des âmes"},
        icon = "Interface\\LFGFrame\\LFGIcon-THEFORGEOFSOULS", kind = "dungeon", levels = {79, 80},
        entrance = {areaID = 492, x = 0.54992, y = 0.89651, label = "Entrée : La Forge des âmes"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "pit-of-saron", mapID = 658, name = "Fosse de Saron", names = {enUS = "Pit of Saron"},
        icon = "Interface\\LFGFrame\\LFGIcon-PITOFSARON", kind = "dungeon", levels = {79, 80},
        entrance = {areaID = 492, x = 0.54867, y = 0.9191, label = "Entrée : Fosse de Saron"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "halls-of-reflection", mapID = 668, name = "Salles des Reflets",
        names = {enUS = "Halls of Reflection", frFR = "Les salles des Reflets"},
        icon = "Interface\\LFGFrame\\LFGIcon-HALLSOFREFLECTION", kind = "dungeon", levels = {79, 80},
        entrance = {areaID = 492, x = 0.55598, y = 0.90874, label = "Entrée : Salles des Reflets"},
        difficulties = {"n5", "h5"}
    },
    {
        id = "naxxramas", mapID = 533, name = "Naxxramas", names = {enUS = "Naxxramas"},
        icon = "Interface\\LFGFrame\\LFGIcon-NAXXRAMAS", kind = "raid", levels = {80, 80},
        entrance = {areaID = 488, x = 0.875, y = 0.5064, labelKey = "East entrance", triggerID = 5191},
        entrances = {
            {areaID = 488, x = 0.875, y = 0.5064, labelKey = "East entrance", triggerID = 5191},
            {areaID = 488, x = 0.87107, y = 0.50657, labelKey = "North entrance", triggerID = 5192},
            {areaID = 488, x = 0.87518, y = 0.51229, labelKey = "West entrance", triggerID = 5193},
            {areaID = 488, x = 0.87122, y = 0.51261, labelKey = "South entrance", triggerID = 5194},
        },
        difficulties = {"n10", "n25"}
    },
    {
        id = "obsidian-sanctum", mapID = 615, name = "Le sanctum Obsidien",
        names = {enUS = "The Obsidian Sanctum", frFR = "Sanctum Obsidien"},
        icon = "Interface\\LFGFrame\\LFGIcon-CHAMBEROFASPECTS", kind = "raid", levels = {80, 80},
        entrance = {areaID = 488, x = 0.6002, y = 0.57022, label = "Entrée : Le sanctum Obsidien"},
        difficulties = {"n10", "n25"}
    },
    {
        id = "eye-of-eternity", mapID = 616, name = "L’Œil de l’éternité",
        names = {enUS = "The Eye of Eternity", frFR = "L'œil de l'éternité", frAlt = "Œil de l'éternité"},
        icon = "Interface\\LFGFrame\\LFGIcon-MALYGOS", kind = "raid", levels = {80, 80},
        entrance = {areaID = 486, x = 0.27524, y = 0.26735, label = "Entrée : L’Œil de l’éternité"},
        difficulties = {"n10", "n25"}
    },
    {
        id = "vault-of-archavon", mapID = 624, name = "Caveau d’Archavon", names = {enUS = "Vault of Archavon"},
        icon = "Interface\\LFGFrame\\LFGIcon-VAULTOFARCHAVON", kind = "raid", levels = {80, 80},
        entrance = {areaID = 501, x = 0.50062, y = 0.11183, label = "Entrée : Caveau d’Archavon"},
        difficulties = {"n10", "n25"}
    },
    {
        id = "ulduar", mapID = 603, name = "Ulduar", names = {enUS = "Ulduar"},
        icon = "Interface\\LFGFrame\\LFGIcon-ULDUAR", kind = "raid", levels = {80, 80},
        entrance = {areaID = 495, x = 0.41548, y = 0.17579, label = "Entrée : Ulduar"},
        difficulties = {"n10", "n25"}
    },
    {
        id = "trial-of-the-crusader", mapID = 649, name = "Épreuve du croisé",
        names = {
            enUS = "Trial of the Crusader", enUSHeroic = "Trial of the Grand Crusader",
            frFR = "L'épreuve du croisé", frFRHeroic = "Épreuve du grand croisé", frAlt = "L'épreuve du grand croisé",
        },
        icon = "Interface\\LFGFrame\\LFGIcon-ARGENTRAID", kind = "raid", levels = {80, 80},
        entrance = {areaID = 492, x = 0.7494, y = 0.21809, label = "Entrée : Épreuve du croisé"},
        difficulties = {"n10", "n25", "h10", "h25"}
    },
    {
        id = "onyxias-lair", mapID = 249, name = "Repaire d’Onyxia", names = {enUS = "Onyxia's Lair"},
        icon = "Interface\\Icons\\INV_Misc_Head_Dragon_Black", kind = "raid", levels = {80, 80},
        entrance = {areaID = 141, x = 0.52897, y = 0.78151, label = "Entrée : Repaire d’Onyxia"},
        difficulties = {"n10", "n25"}
    },
    {
        id = "icecrown-citadel", mapID = 631, name = "Citadelle de la Couronne de glace", names = {enUS = "Icecrown Citadel"},
        icon = "Interface\\LFGFrame\\LFGIcon-ICECROWNCITADEL", kind = "raid", levels = {80, 80},
        entrance = {areaID = 492, x = 0.53908, y = 0.87413, label = "Entrée : Citadelle de la Couronne de glace"},
        difficulties = {"n10", "n25", "h10", "h25"}
    },
    {
        id = "ruby-sanctum", mapID = 724, name = "Le sanctum Rubis",
        names = {enUS = "The Ruby Sanctum", enAlt = "Ruby Sanctum", frFR = "Sanctum Rubis"},
        icon = "Interface\\LFGFrame\\LFGIcon-RUBYSANCTUM", kind = "raid", levels = {80, 80},
        entrance = {areaID = 488, x = 0.61354, y = 0.52594, label = "Entrée : Le sanctum Rubis"},
        difficulties = {"n10", "n25", "h10", "h25"}
    },
}

-- Le mode héroïque des donjons de Wrath est prévu pour le niveau 80 (LFGDungeons.dbc, 12340).
for _, instance in ipairs(journal.WotLKInstances) do
    if instance.kind == "dungeon" then
        instance.levelsByDifficulty = { h5 = {80, 80} }
    end
end
