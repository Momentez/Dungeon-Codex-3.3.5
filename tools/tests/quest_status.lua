-- Run from the repository root with Lua 5.1.
local listeners, scripts, hooks = {}, {}, {}
local mockFrame = {}
function mockFrame:RegisterEvent(event) listeners[event] = true end
function mockFrame:UnregisterEvent(event) listeners[event] = nil end
function mockFrame:SetScript(kind, callback) scripts[kind] = callback end
function CreateFrame(kind)
    assert(kind == "Frame", "The quest test does not render UI widgets")
    return mockFrame
end

local function fire(event, ...)
    assert(listeners[event], "Unregistered event: " .. event)
    scripts.OnEvent(mockFrame, event, ...)
end

local now, dailyResetAt = 0, 100
local playerLevel, playerClass, playerRace, playerFaction = 80, "MAGE", "Human", "Alliance"
local history, reputation, skillRanks = {}, {}, {}
local visibleLog, logCount, selectedQuestIndex = {}, 0, nil
local offeredTitle
local historyQueries, refreshes = 0, 0
local ridingKnown = false
local function noop() end

SlashCmdList = {}
COMBATLOG_OBJECT_AFFILIATION_MINE = 1
COMBATLOG_OBJECT_AFFILIATION_PARTY = 2
COMBATLOG_OBJECT_AFFILIATION_RAID = 4
bit = { bor = function(...) return 7 end }
JournalDeDonjonDB = { bindingInitialized = true }
JournalDeDonjonCharDB = { questStatusOverrides = { [24579] = "unknown" } }
ERR_QUEST_COMPLETE_S = "%s completed."

function GetLocale() return "enUS" end
function GetCurrentBindingSet() return 1 end
function IsInInstance() return false, "none" end
function GetTime() return now end
function GetQuestResetTime() return dailyResetAt and dailyResetAt - now end
function UnitFactionGroup() return playerFaction end
function UnitClass() return nil, playerClass end
function UnitRace() return nil, playerRace end
function UnitLevel() return playerLevel end
function QueryQuestsCompleted() historyQueries = historyQueries + 1 end
function GetQuestsCompleted(output)
    for id, rewarded in pairs(history) do output[id] = rewarded end
end
function GetNumQuestLogEntries() return #visibleLog, logCount end
function GetQuestLogTitle(index)
    local entry = assert(visibleLog[index])
    return entry.title, 80, nil, nil, entry.header, entry.collapsed, entry.result, entry.daily, entry.id
end
function GetNumQuestLeaderBoards() return 2 end
function GetQuestLogLeaderBoard(index) return "Objective", "monster", index == 1 and 1 or 0 end
function GetQuestLogSelection() return selectedQuestIndex end
function GetFactionInfoByID(id) return nil, nil, nil, nil, reputation[id] end
function GetSpellInfo(id) return ({ [2018] = "Blacksmithing", [34091] = "Artisan Riding" })[id] end
function IsSpellKnown(id) return id == 34091 and ridingKnown end
function GetNumSkillLines() return #skillRanks end
function GetSkillLineInfo(index) return unpack(skillRanks[index]) end
function GetTitleText() return offeredTitle end
function SetAbandonQuest() end
function AbandonQuest() end
function GetQuestReward() end
function hooksecurefunc(name, callback)
    assert(type(_G[name]) == "function" and not hooks[name], name)
    hooks[name] = callback
end

for path in io.lines("DungeonCodex.toc") do
    if path:match("%.lua$") then
        assert(loadfile((path:gsub("\\", "/"))))("DungeonCodex")
    end
end

local JD = DungeonCodex
assert(JD.QuestEligibility[13190].repeatability == "daily")
assert(JD.QuestEligibility[24579].repeatability == "weekly")
for id, details in pairs(JD.QuestDetails) do
    local rules = assert(JD.QuestEligibility[id], "Missing eligibility for quest " .. id)
    assert(rules.minLevel == details.level, "Different minimum levels for quest " .. id)
end
for id in pairs(JD.QuestEligibility) do
    assert(JD.QuestDetails[id], "Eligibility for an undocumented quest " .. id)
end
JD.CreateMinimapAndTracker, JD.RefreshMinimap, JD.RefreshTracker = noop, noop, noop
function JD:RefreshMainFrame() refreshes = refreshes + 1 end

local function status(id, expected, manual)
    local actual, isManual = JD:GetQuestDisplayStatus(id)
    assert(actual == expected and isManual == not not manual,
        ("Quest %d expected %s, got %s (manual=%s)"):format(id, expected, actual, tostring(isManual)))
end

local function header(title, collapsed)
    return { title = title, header = true, collapsed = collapsed }
end

local function quest(id, result, daily)
    return { id = id, title = JD:GetQuestName(id), result = result, daily = daily }
end

local function setLog(rows, count, event)
    visibleLog, logCount = rows, count
    fire(event or "QUEST_LOG_UPDATE", "player")
end

local function tick(at)
    now = at
    if scripts.OnUpdate then scripts.OnUpdate(mockFrame) end
end

fire("ADDON_LOADED", "DungeonCodex")
fire("PLAYER_LOGIN")
assert(hooks.GetQuestReward and hooks.SetAbandonQuest and hooks.AbandonQuest)
tick(0)
assert(historyQueries == 1)

status(373, "unknown")
setLog({header("Westfall"), quest(373)}, 1)
status(373, "active")
assert(JD:GetQuestProgress(373) == JD.L["%d/%d objectives"]:format(1, 2))
status(389, "locked")
setLog({header("Westfall", true), header("Stormwind"), quest(214)}, 2)
status(373, "active") -- An unrelated acceptance changes the quest count.
setLog({header("Westfall", true)}, 1)
status(373, "active") -- An unrelated removal changes the quest count.
setLog({header("Westfall"), quest(373, 1)}, 1, "UNIT_QUEST_LOG_CHANGED")
status(373, "ready")
assert(JD:GetQuestStatus(373) == "active" and JD:GetQuestProgress(373) == JD.QuestStatusNames.ready)

selectedQuestIndex = 2
hooks.SetAbandonQuest()
setLog({header("Westfall", true), header("Kalimdor", true)}, 2)
status(373, "ready")
visibleLog, logCount = {header("Kalimdor", true)}, 1
hooks.AbandonQuest()
status(373, "unknown")
assert(JD:GetQuestProgress(373) == nil)
setLog({}, 0)

history[13190], history[24579], history[8619], history[4295] = true, true, true, true
fire("QUEST_QUERY_COMPLETE")
status(13190, "unknown")
status(24579, "unknown", true)
assert(JD:SetQuestStatusOverride(24579, nil))
status(24579, "unknown")
status(8619, "unknown")
status(4295, "available")
status(373, "available")
status(389, "locked")
history[373] = true
fire("QUEST_QUERY_COMPLETE")
status(373, "complete")
status(389, "available")
setLog({header("Westfall"), quest(214, 1)}, 1)
setLog({header("Westfall", true)}, 1)
history[214] = true -- A same-count snapshot can conceal an unrelated acceptance.
fire("QUEST_QUERY_COMPLETE")
status(214, "complete")
setLog({}, 0)

playerLevel = 15
status(389, "locked")
fire("PLAYER_LEVEL_UP", 16)
status(389, "available")
playerLevel = 80
fire("PLAYER_ENTERING_WORLD")
local synthetic = 999999 -- The verified 3.3.5a catalogue has no maximum-level gate.
assert(not JD.QuestEligibility[synthetic])
JD.QuestEligibility[synthetic] = { minLevel = 78, maxLevel = 79, repeatability = "once" }
status(synthetic, "locked")
playerLevel = 79
status(synthetic, "available")
playerLevel = 77
status(synthetic, "locked")
JD.QuestEligibility[synthetic] = nil
playerLevel = 80

setLog({header("Raid"), quest(24579, 1)}, 1)
status(24579, "ready")
offeredTitle = JD:GetQuestName(24579)
hooks.GetQuestReward()
setLog({}, 0)
status(24579, "unknown")

status(1740, "locked")
playerClass = "WARLOCK"
status(1740, "available")
playerClass = nil
status(1740, "unknown")
playerClass = "PALADIN"
playerFaction, playerRace = "Horde", "Orc"
status(9690, "locked")
playerRace = "BloodElf"
status(9690, "available")
playerFaction, playerRace = "Alliance", "Human"
status(9690, "locked")

history[10977] = true
fire("QUEST_QUERY_COMPLETE")
status(10981, "unknown")
reputation[933] = 20999
fire("UPDATE_FACTION")
status(10981, "locked")
reputation[933] = 21000
status(10981, "available")
reputation[933] = 42000
status(10981, "locked")

status(5305, "unknown")
skillRanks = { {"Professions", true, false} }
status(5305, "unknown")
skillRanks[1][3] = true
status(5305, "locked")
skillRanks = { {"Professions", true, true}, {"Blacksmithing", false, false, 249, 5, 5} }
fire("SKILL_LINES_CHANGED")
status(5305, "locked")
skillRanks[2][4] = 250
status(5305, "available")
playerClass = "DRUID"
status(10955, "locked")
ridingKnown = true
status(10955, "available")

status(5522, "locked")
history[4735] = true
fire("QUEST_QUERY_COMPLETE")
status(5522, "available")
history[10264] = true
fire("QUEST_QUERY_COMPLETE")
status(10265, "unknown") -- The known alternative is satisfied, but another gate cannot be checked.

setLog({header("Dungeon"), quest(13190, 1, 1)}, 1)
status(13190, "ready")
offeredTitle = JD:GetQuestName(13190)
fire("QUEST_FINISHED")
status(13190, "ready") -- Closing the reward panel does not turn in a quest.
hooks.GetQuestReward()
status(13190, "ready") -- Clicking the reward button does not itself confirm delivery.
setLog({header("Dungeon", true), header("Other"), quest(166)}, 2)
status(13190, "ready")
setLog({header("Other"), quest(166)}, 1)
status(13190, "complete")

tick(99)
status(13190, "complete")
local beforeReset = refreshes
tick(100)
status(13190, "unknown")
assert(refreshes == beforeReset + 1, "An open journal should refresh at the reset")
assert(history[13190])

dailyResetAt = 300
setLog({header("Dungeon"), quest(13190, 1, true)}, 1)
hooks.GetQuestReward()
selectedQuestIndex = 2
hooks.SetAbandonQuest()
visibleLog, logCount = {}, 0
hooks.AbandonQuest()
status(13190, "unknown")

setLog({header("Dungeon"), quest(13190, 1, true)}, 1)
hooks.GetQuestReward()
setLog({header("Dungeon", true)}, 1)
fire("CHAT_MSG_SYSTEM", ERR_QUEST_COMPLETE_S:format(offeredTitle .. " (other)"))
status(13190, "ready")
fire("CHAT_MSG_SYSTEM", ERR_QUEST_COMPLETE_S:format(offeredTitle))
status(13190, "complete")
tick(300)
status(13190, "unknown")

setLog({header("Dungeon"), quest(13190, 1, true)}, 1)
dailyResetAt = nil
hooks.GetQuestReward()
setLog({}, 0)
status(13190, "unknown")

assert(JD:SetQuestStatusOverride(13190, "locked"))
status(13190, "locked", true)
assert(JD:GetQuestStatus(13190) == "unknown") -- The collection has no Locked counter.
assert(JD:SetQuestStatusOverride(13190, "ready"))
status(13190, "ready", true)
assert(JD:GetQuestProgress(13190) == JD.QuestStatusNames.ready)
assert(JD:SetQuestStatusOverride(13190, nil))
status(13190, "unknown")

print("Quest status: eligibility, hidden categories, overrides, and daily reset passed.")
