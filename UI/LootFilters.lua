local JD = JournalDeDonjon
local LootFilters = {}
JD.LootFilters = LootFilters

LootFilters.Qualities = {
    { key = "all", text = "Toutes les qualités" },
    { key = 0, text = "Médiocre" },
    { key = 1, text = "Commun" },
    { key = 2, text = "Inhabituel" },
    { key = 3, text = "Rare" },
    { key = 4, text = "Épique" },
    { key = 5, text = "Légendaire" },
    { key = 6, text = "Artefact" },
    { key = 7, text = "Héritage" },
}

LootFilters.ArmorTypes = {
    { key = "all", text = "Tous les types" },
    { key = "cloth", text = "Tissu" },
    { key = "leather", text = "Cuir" },
    { key = "mail", text = "Mailles" },
    { key = "plate", text = "Plaques" },
    { key = "shield", text = "Bouclier" },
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
    [0] = "Consommable", [1] = "Conteneur", [2] = "Arme", [3] = "Gemme", [4] = "Armure",
    [5] = "Composant", [6] = "Projectile", [7] = "Artisanat", [9] = "Recette",
    [10] = "Monnaie", [11] = "Carquois", [12] = "Objet de quête", [13] = "Clé",
    [15] = "Divers", [16] = "Glyphe",
}

local weaponNames = {
    [0] = "Hache à une main", [1] = "Hache à deux mains", [2] = "Arc", [3] = "Arme à feu",
    [4] = "Masse à une main", [5] = "Masse à deux mains", [6] = "Arme d’hast", [7] = "Épée à une main",
    [8] = "Épée à deux mains", [10] = "Bâton", [13] = "Arme de pugilat", [14] = "Outil",
    [15] = "Dague", [16] = "Arme de jet", [18] = "Arbalète", [19] = "Baguette", [20] = "Canne à pêche",
}

local armorSubtypes = { [1] = "cloth", [2] = "leather", [3] = "mail", [4] = "plate", [6] = "shield" }
local armorNames = {
    [1] = "Tissu", [2] = "Cuir", [3] = "Mailles", [4] = "Plaques", [6] = "Bouclier",
    [7] = "Libram", [8] = "Idole", [9] = "Totem", [10] = "Cachet",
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
    local icon = metadata.icons[code % metadata.iconStride]
    return profile, icon and ("Interface\\Icons\\" .. icon) or nil
end

function LootFilters.Resolve(entry)
    local clientName, _, quality, level, _, category, subtype, _, slot, texture = GetItemInfo(entry.id)
    local profile, stockIcon = metadataFor(entry.id)
    local name = clientName or entry.name
    local itemClass, subclass, restriction
    if profile then
        itemClass, subclass, restriction = profile[2], profile[3], profile[5]
        quality = quality or profile[1]
        slot = slot or inventorySlots[profile[4]]
        category = category or categoryNames[itemClass]
        if not subtype and itemClass == 2 then
            subtype = weaponNames[subclass]
        elseif not subtype and itemClass == 4 then
            subtype = armorNames[subclass]
        end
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
    return {
        name = name or ("Objet %d"):format(entry.id),
        nameKnown = name ~= nil,
        quality = quality,
        level = level or entry.itemLevel,
        slot = slot,
        texture = texture or stockIcon,
        category = category,
        subtype = subtype,
        armor = armor,
        armorKnown = armor ~= nil or profile ~= nil or (slot ~= nil and not armorSlots[slot]),
        equippable = equippable,
        itemClass = itemClass,
        subclass = subclass,
        restriction = restriction,
        pending = clientName == nil,
    }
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
