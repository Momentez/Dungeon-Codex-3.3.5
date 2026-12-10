"""Known non-corpse routes and encounter variants for 3.3.5a audits.

This selected route inventory contains script-backed links, not a discovery
rule based on every chest that happens to share a map with a boss.
"""

# Entries are ordered by the true 3.3.5a mode index, using index zero for
# historical raids (including TBC raids whose sole size is 25 players).
# Each value is a tuple of object IDs, or a tuple of (ID, condition) records.
CHESTS = {
    9039: ((169243,),), 16059: (((181074, "Ring of Law replacement encounter"),),),
    11501: (((179564, "Gordok Tribute"),),), 12018: ((179703,),),
    17537: ((185168,), (185169,)), 25740: (((187892, "Midsummer"),), ((188192, "Midsummer"),)),
    18473: ((187372,), (187372,)), 16816: ((185119,),),
    16101: (((181083, "Both Jarien and Sothos defeated"),),),
    15339: (((181068, "Mine after the encounter"),),),
    15340: (((181069, "Mine after the encounter"),),),
    28070: ((190586,), (193996,)), 27656: ((191349,), (193603,)), 26533: ((190663,), (193597,)),
    36954: ((201710,), (202336,)), 35572: ((195709,), (195710,)), 35119: ((195374,), (195375,)),
    34928: ((195323,), (195324,)), 30549: ((181366,), (193426,)),
    28859: ((193905, 194158), (193967, 194159)), 32930: ((195046,), (195047,)),
    32845: ((194307, (194200, "Hard mode")), (194308, (194201, "Hard mode"))),
    32865: ((194312, (194313, "Hard mode")), (194314, (194315, "Hard mode"))),
    32906: ((194330, (194328, "One elder"), (194326, "Two elders"), (194324, "Three elders")),
            (194331, (194329, "One elder"), (194327, "Two elders"), (194325, "Three elders"))),
    33432: ((194789, (194957, "Hard mode")), (194956, (194958, "Hard mode"))),
    32871: ((194821,), (194822,)),
    36948: (((201873, "Alliance armory"), (202178, "Horde armory")),
            ((201874, "Alliance armory"), (202180, "Horde armory")),
            ((201872, "Alliance armory"), (202177, "Horde armory")),
            ((201875, "Alliance armory"), (202179, "Horde armory"))),
    37813: ((202239,), (202240,), (202238,), (202241,)),
    36789: ((201959,), (202339,), (202338,), (202340,)),
    34461: ((195631,), (195632,), (195633,), (195635,)),
    34564: ((), (), ((195668, "Tribute chest"), (195667, "25 attempts remaining"),
                     (195666, "45 attempts remaining"), (195665, "50 attempts remaining")),
                    ((195672, "Tribute chest"), (195671, "25 attempts remaining"),
                     (195670, "45 attempts remaining"), (195669, "50 attempts remaining"))),
}
CHEST_ONLY = frozenset((9039, 12018, 17537, 25740, 16816, 28070, 36954, 35572, 35119, 34928, 30549,
                        32930, 32845, 32865, 32906, 33432, 32871, 36948, 37813, 36789, 34461))
CORPSES = {
    15511: (15511, 15543, 15544), 15275: (15275, 15276), 15341: (15341,), 16152: (16152, 15550), 18168: (18168,),
    17534: (17534, 17533), 23420: (23420,), 25166: (25166, 25165), 23954: (23954, 23980),
    29307: (29307, 29573), 26668: (26668,), 36476: (36476,), 34797: (34797,), 34496: (34496, 34497),
    37970: (37970, 37972, 37973), 15928: (15928,), 33288: (33288,), 39863: (39863, 40142),
}
CORPSE_CONDITIONS = {
    15511: {15511: "Kri last", 15543: "Yauj last", 15544: "Vem last"},
    25166: {25166: "Alythess last", 25165: "Sacrolash last"},
}
ZONE_OBJECTS = {
    230: ((161495, "Secret Safe"), (160836, "Relic Coffer")),
    429: ((179501, "Knot Thimblejack's cache"),),
    309: ((180228, "Scarab coffer"), (180229, "Scarab coffer"), (180369, "Fishing in Muddy Churning Waters")),
    509: ((180691, "Scarab coffer"), (181068, "Mine Obsidian Chunk"), (181069, "Mine Obsidian Chunk")),
    531: ((180690, "Scarab coffer"), (181068, "Mine Obsidian Chunk"), (181069, "Mine Obsidian Chunk")),
    568: ((186648, "One captive rescued"), (186667, "Two captives rescued"),
          (186672, "Three captives rescued"), (187021, "Four captives rescued")),
}
ZONE_MODE_OBJECTS = {554: (((184465, "Both guardian encounters defeated"),),
                           ((184849, "Both guardian encounters defeated"),))}
ZONE_CREATURES = {509: tuple((id, None, "Officer in Rajaxx's waves") for id in (15385, 15386, 15388, 15389, 15390, 15391, 15392)),
                  540: ((17301, 1, "At least one prisoner rescued"),),
                  545: ((22891, None, "Summoned arcane guardian"),),
                  552: ((22892, None, "Summoned arcane guardian"),),
                  555: ((22890, None, "Summoned arcane guardian"),)}
EVENT_QUEUES = {23682: 285, 25740: 286, 23872: 287, 36296: 288}
CHEST_CONTAINERS = {(27656, 1): (52676, "Random Heroic Dungeon Finder reward")}
TEMPORARY_WEAPONS = {21268: 30318, 21269: 30316, 21270: 30317, 21271: 30312, 21272: 30311, 21273: 30314, 21274: 30313}
SKINNING = frozenset((10430, 11982))
HARD_MASKS = {
    28860: {1: "No drake", 3: "One drake", 7: "Two drakes", 15: "Three drakes"},
    33113: {1: "No tower", 3: "One tower", 7: "Two towers", 15: "Three towers", 31: "Four towers"},
    33288: {1: "Four keepers", 3: "Three keepers", 7: "Two keepers", 15: "One keeper", 31: "No keeper"},
    33293: {1: "Normal encounter", 3: "Heart destroyed"},
    33271: {1: "Normal encounter", 3: "Saronite Animus defeated"},
}
