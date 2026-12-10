local JD = DungeonCodex
local L = JD.L
local LootFilters = {}
JD.LootFilters = LootFilters

LootFilters.Qualities = {
    { key = "all", text = "All qualities" },
    { key = 0, text = "Poor" },
    { key = 1, text = "Common" },
    { key = 2, text = "Uncommon" },
    { key = 3, text = "Rare" },
    { key = 4, text = "Epic" },
    { key = 5, text = "Legendary" },
    { key = 6, text = "Artifact" },
    { key = 7, text = "Heirloom" },
}

LootFilters.ArmorTypes = {
    { key = "all", text = "All types" },
    { key = "cloth", text = "Cloth" },
    { key = "leather", text = "Leather" },
    { key = "mail", text = "Mail" },
    { key = "plate", text = "Plate" },
    { key = "shield", text = "Shield" },
}

LootFilters.NormalizeSearch = JD.NormalizeSearch

local inventorySlots = {
    [0] = "", "INVTYPE_HEAD", "INVTYPE_NECK", "INVTYPE_SHOULDER", "INVTYPE_BODY", "INVTYPE_CHEST",
    "INVTYPE_WAIST", "INVTYPE_LEGS", "INVTYPE_FEET", "INVTYPE_WRIST", "INVTYPE_HAND", "INVTYPE_FINGER",
    "INVTYPE_TRINKET", "INVTYPE_WEAPON", "INVTYPE_SHIELD", "INVTYPE_RANGED", "INVTYPE_CLOAK", "INVTYPE_2HWEAPON",
    "INVTYPE_BAG", "INVTYPE_TABARD", "INVTYPE_ROBE", "INVTYPE_WEAPONMAINHAND", "INVTYPE_WEAPONOFFHAND",
    "INVTYPE_HOLDABLE", "INVTYPE_AMMO", "INVTYPE_THROWN", "INVTYPE_RANGEDRIGHT", "INVTYPE_QUIVER", "INVTYPE_RELIC",
}

local categoryNames = {
    [0] = "Consumable", [1] = "Container", [2] = "Weapon", [3] = "Gem", [4] = "Armor",
    [5] = "Reagent", [6] = "Projectile", [7] = "Trade Goods", [9] = "Recipe",
    [10] = "Currency", [11] = "Quiver", [12] = "Quest Item", [13] = "Key",
    [15] = "Miscellaneous", [16] = "Glyph",
}

local weaponNames = {
    [0] = "One-Handed Axe", [1] = "Two-Handed Axe", [2] = "Bow", [3] = "Gun",
    [4] = "One-Handed Mace", [5] = "Two-Handed Mace", [6] = "Polearm", [7] = "One-Handed Sword",
    [8] = "Two-Handed Sword", [10] = "Staff", [13] = "Fist Weapon", [14] = "Tool",
    [15] = "Dagger", [16] = "Thrown Weapon", [18] = "Crossbow", [19] = "Wand", [20] = "Fishing Pole",
}

local armorSubtypes = { [1] = "cloth", [2] = "leather", [3] = "mail", [4] = "plate", [6] = "shield" }
local armorNames = {
    [1] = "Cloth", [2] = "Leather", [3] = "Mail", [4] = "Plate", [6] = "Shield",
    [7] = "Libram", [8] = "Idol", [9] = "Totem", [10] = "Sigil",
}
local knownArmorLabels = {
    cloth = "cloth", tissu = "cloth",
    leather = "leather", cuir = "leather",
    mail = "mail", mailles = "mail",
    plate = "plate", plaques = "plate",
    shield = "shield", shields = "shield", bouclier = "shield", boucliers = "shield",
}
local armorSlots = {
    INVTYPE_HEAD = true, INVTYPE_SHOULDER = true, INVTYPE_CHEST = true, INVTYPE_ROBE = true,
    INVTYPE_WRIST = true, INVTYPE_HAND = true, INVTYPE_WAIST = true, INVTYPE_LEGS = true,
    INVTYPE_FEET = true, INVTYPE_SHIELD = true,
}

local classFlags = {
    WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16,
    DEATHKNIGHT = 32, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024,
}

-- Masques construits à partir des compétences de classe du client 12340, toutes races confondues.
-- Le niveau actuel du personnage ou l’apprentissage effectif des compétences n’entre pas dans le filtre.
local weaponProficiency = {
    [0] = 111,  -- Haches à une main
    [1] = 103,  -- Haches à deux mains
    [2] = 13,   -- Arcs
    [3] = 13,   -- Armes à feu
    [4] = 1147, -- Masses à une main
    [5] = 1123, -- Masses à deux mains
    [6] = 1063, -- Armes d’hast
    [7] = 431,  -- Épées à une main
    [8] = 39,   -- Épées à deux mains
    [10] = 1493, -- Bâtons
    [13] = 1101, -- Armes de pugilat
    [14] = 1535, -- Outils
    [15] = 1501, -- Dagues
    [16] = 13,   -- Armes de jet
    [18] = 13,   -- Arbalètes
    [19] = 400,  -- Baguettes
    [20] = 1535, -- Cannes à pêche
}
local armorProficiency = {
    [1] = 1535, -- Tissu
    [2] = 1135, -- Cuir
    [3] = 103,  -- Mailles
    [4] = 35,   -- Plaques
    [6] = 67,   -- Boucliers
    [7] = classFlags.PALADIN,
    [8] = classFlags.DRUID,
    [9] = classFlags.SHAMAN,
    [10] = classFlags.DEATHKNIGHT,
}
local offhandWeaponClasses = classFlags.WARRIOR + classFlags.HUNTER + classFlags.ROGUE
    + classFlags.DEATHKNIGHT + classFlags.SHAMAN

local function metadataFor(id)
    local metadata = JD.ItemMetadata
    local code = metadata and metadata.items[id]
    if not code then
        return nil, nil
    end
    local profile = metadata.profiles[math.floor(code / metadata.iconStride)]
    local icon = metadata.iconOverrides[id] or metadata.icons[code % metadata.iconStride]
    return profile, icon and ("Interface\\Icons\\" .. icon) or nil
end

function LootFilters.Resolve(entry)
    local clientName, _, quality, level, _, category, subtype, _, slot, texture = GetItemInfo(entry.id)
    local profile, stockIcon = metadataFor(entry.id)
    local name, nameKnown = JD:GetLocalizedItem(entry.id, entry.name, clientName or false)
    local itemClass, subclass, restriction
    if profile then
        itemClass, subclass, restriction = profile[2], profile[3], profile[5]
        quality = quality or profile[1]
        slot = slot or inventorySlots[profile[4]]
    end
    slot = slot or entry.slot
    local equippable
    if slot ~= nil then
        equippable = slot:match("^INVTYPE_") ~= nil and slot ~= "INVTYPE_NON_EQUIP"
    end
    local armor
    if slot == "INVTYPE_SHIELD" then
        armor = "shield"
    elseif subtype and armorSlots[slot] then
        armor = knownArmorLabels[LootFilters.NormalizeSearch(subtype)]
    end
    if not armor and itemClass == 4 then
        armor = armorSubtypes[subclass]
    end
    if not JD:UsesClientLocale() then
        category, subtype = nil, nil
    end
    local categoryKey = categoryNames[itemClass]
    local subtypeKey = itemClass == 2 and weaponNames[subclass] or itemClass == 4 and armorNames[subclass] or nil
    return {
        name = name,
        nameKnown = nameKnown,
        quality = quality,
        level = level or entry.itemLevel,
        slot = slot,
        texture = texture or stockIcon,
        category = category or (categoryKey and L[categoryKey]),
        subtype = subtype or (subtypeKey and L[subtypeKey]),
        armor = armor,
        armorKnown = armor ~= nil or profile ~= nil or (slot ~= nil and not armorSlots[slot]),
        equippable = equippable,
        itemClass = itemClass,
        subclass = subclass,
        restriction = restriction,
        pending = clientName == nil,
    }
end

function LootFilters.MatchesSource(entry, difficulty, faction)
    return (not entry.faction or entry.faction == faction) and JD:MatchesDifficulty(entry, difficulty)
end

local function allowsClass(mask, flag)
    return mask < 0 or math.floor(mask / flag) % 2 == 1
end

function LootFilters.ClassUsability(item, playerClass)
    local flag = classFlags[playerClass]
    if not flag or item.restriction == nil then
        return nil
    end
    if not allowsClass(item.restriction, flag) then
        return false
    end
    if not item.equippable then
        return true
    end

    local proficiency
    if item.itemClass == 2 then
        if item.slot == "INVTYPE_WEAPONOFFHAND" and not allowsClass(offhandWeaponClasses, flag) then
            return false
        end
        proficiency = weaponProficiency[item.subclass]
        if not proficiency then
            return nil
        end
    elseif item.itemClass == 4 then
        proficiency = armorProficiency[item.subclass]
        if not proficiency and item.subclass ~= 0 then
            return nil
        end
    elseif item.itemClass == 6 then
        -- Les projectiles sont portés uniquement par les classes sachant manier ces armes.
        proficiency = weaponProficiency[2]
    end
    return not proficiency or allowsClass(proficiency, flag)
end

function LootFilters.Matches(item, filters, playerClass)
    local unknown = false
    local query = filters.normalizedSearch or LootFilters.NormalizeSearch(filters.search)
    if query ~= "" then
        if not item.nameKnown then
            unknown = true
        elseif not LootFilters.NormalizeSearch(item.name):find(query, 1, true) then
            return false, false
        end
    end
    if filters.quality ~= nil and filters.quality ~= "all" then
        if item.quality == nil then
            unknown = true
        elseif item.quality ~= filters.quality then
            return false, false
        end
    end
    if filters.armor ~= nil and filters.armor ~= "all" then
        if not item.armorKnown then
            unknown = true
        elseif item.armor ~= filters.armor then
            return false, false
        end
    end
    if filters.equipmentOnly then
        if item.equippable == nil then
            unknown = true
        elseif not item.equippable then
            return false, false
        end
    end
    if filters.classOnly then
        local usable = LootFilters.ClassUsability(item, playerClass)
        if usable == nil then
            unknown = true
        elseif not usable then
            return false, false
        end
    end
    return not unknown, unknown
end
