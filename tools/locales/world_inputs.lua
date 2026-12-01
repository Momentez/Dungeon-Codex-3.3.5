-- Lua 5.1 helper for generate_world_locales.py.
-- Only catalogue rows and localization values are emitted.
local function field(value)
    return tostring(value):gsub("[%z\1-\31]", " ")
end

local function emit(kind, ...)
    local cells = {kind}
    for index = 1, select("#", ...) do
        cells[#cells + 1] = field(select(index, ...))
    end
    io.write(table.concat(cells, "\t"), "\n")
end

if arg[1] == "catalogue" then
    DungeonCodex = { Instances = {} }
    for line in io.lines("DungeonCodex.toc") do
        local path = line:gsub("\\", "/"):match("^%s*(Database/[^\r\n]+%.lua)%s*$")
        if path then
            dofile(path)
        end
    end

    local areas, quests = {}, {}
    local function collectPoint(point)
        if point and point.areaID then
            areas[point.areaID] = true
            collectPoint(point.fallback)
        end
    end
    for _, instance in ipairs(DungeonCodex.Instances) do
        emit("instance", instance.mapID, instance.name,
            instance.names and instance.names.enUS or "", instance.id)
        collectPoint(instance.entrance)
        for _, point in ipairs(instance.entrances or {}) do
            collectPoint(point)
        end
        for _, boss in ipairs(instance.bosses or {}) do
            emit("boss", instance.mapID, boss.npcIDs[1], boss.name, table.concat(boss.npcIDs, ","))
            for _, spell in ipairs(boss.spells or {}) do
                emit("spell", spell.id, spell.name or "")
            end
        end
        for _, quest in ipairs(instance.quests or {}) do
            quests[quest.id] = true
            collectPoint(quest.map)
        end
    end
    for id, quest in pairs(DungeonCodex.QuestDetails or {}) do
        quests[id] = true
        collectPoint(quest.map)
    end
    for _, reference in pairs(DungeonCodex.QuestReference or {}) do
        for _, actor in ipairs(reference.starts or {}) do collectPoint(actor.map) end
        for _, actor in ipairs(reference.ends or {}) do collectPoint(actor.map) end
        if reference.displaySpell then emit("spell", reference.displaySpell, "") end
    end
    for _, variants in pairs(DungeonCodex.SpellModeVariants or {}) do
        for _, modes in pairs(variants) do
            for _, id in pairs(modes) do emit("spell", id, "") end
        end
    end
    for id in pairs(quests) do emit("quest", id) end
    for id in pairs(areas) do emit("area", id) end
else
    local source, locale = arg[1], arg[2]
    -- Only these hooks are available to the historical localization files.
    local translations
    local library = {
        SetBaseTranslations = function(_, rows)
            if locale == "enUS" then translations = rows end
        end,
        SetCurrentTranslations = function(_, rows)
            if type(rows) == "table" then translations = rows end
        end,
    }
    local env = {
        LibStub = function()
            return { New = function() return library end }
        end,
        GetLocale = function() return locale end,
        tonumber = tonumber,
        error = error,
    }
    local file = assert(io.open(source, "rb"))
    local code = file:read("*a"):gsub("^\239\187\191", "")
    file:close()
    local chunk = assert(loadstring(code, "@" .. source))
    setfenv(chunk, env)
    chunk()
    for enUS, localized in pairs(translations or {}) do
        if type(localized) == "string" then emit("translation", enUS, localized) end
    end
end
