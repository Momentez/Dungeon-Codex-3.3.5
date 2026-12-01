DungeonCodex = { Instances = {} }
for path in io.lines("DungeonCodex.toc") do
    if path:match("^Database[\\/]") then
        dofile((path:gsub("\\", "/")))
    end
end

local journal = DungeonCodex
local function emit(kind, ...)
    io.write(kind)
    for index = 1, select("#", ...) do
        local value = select(index, ...)
        io.write("\t", (tostring(value or ""):gsub("[\t\r\n]", " ")))
    end
    io.write("\n")
end

local function emitQuest(id, quest, kind)
    emit(kind, id, quest.name, quest.giver)
    for _, reward in ipairs(quest.rewards or {}) do emit("item", reward.id) end
    for _, prerequisite in ipairs(quest.prerequisites or {}) do
        emit("prerequisite", prerequisite.id, prerequisite.name)
    end
end

for _, instance in ipairs(journal.Instances) do
    for _, quest in ipairs(instance.quests or {}) do emitQuest(quest.id, quest, "quest") end
    for _, loot in ipairs(instance.loot or {}) do emit("item", loot.id) end
    for _, boss in ipairs(instance.bosses or {}) do
        for _, loot in ipairs(boss.loot or {}) do emit("item", loot.id) end
    end
end
for id, quest in pairs(journal.QuestDetails) do
    emitQuest(id, quest, "detail")
    for _, objective in ipairs(quest.objectives or {}) do emit("objective", id, objective) end
end
for _, reference in pairs(journal.QuestReference or {}) do
    for _, reward in ipairs(reference.items or {}) do emit("item", reward.id) end
end
for id in pairs(journal.ItemMetadata.items) do emit("item", id) end
for _, choices in pairs(journal.AccessConditions or {}) do
    for _, conditions in pairs(choices) do
        for _, requirement in ipairs(conditions) do
            if requirement.kind == "item" then
                emit("item", requirement.id)
            elseif requirement.kind == "quest" then
                emit("prerequisite", requirement.id, requirement.name)
            end
        end
    end
end
