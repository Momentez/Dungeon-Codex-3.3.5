-- Run from the repository root with lua5.1 tools/tests/instance_tracking.lua.
local addonName = "DungeonCodex"
local playerGUID = "0x0000000000000001"
local frames, savedInstances = {}, {}
local party, raid = {}, {}
local zone, difficultyIndex, maxPlayers, heroicToggle, dynamic

SlashCmdList = {}
JournalDeDonjonDB = { options = { discovery = true, minimap = false, tracker = false } }
COMBATLOG_OBJECT_AFFILIATION_MINE = 1
COMBATLOG_OBJECT_AFFILIATION_PARTY = 2
COMBATLOG_OBJECT_AFFILIATION_RAID = 4
INSTANCE_RESET_SUCCESS = "%s a été réinitialisée."

-- Combat log stubs use only the three disjoint affiliation bits.
bit = {
    bor = function(a, b, c) return a + b + c end,
    band = function(a, b) assert(b == 7); return a % 8 end,
}

function CreateFrame(kind)
    assert(kind == "Frame")
    local frame = { events = {}, scripts = {} }
    function frame:RegisterEvent(event) self.events[event] = true end
    function frame:UnregisterEvent(event) self.events[event] = nil end
    function frame:SetScript(name, callback) self.scripts[name] = callback end
    frames[#frames + 1] = frame
    return frame
end

local function fire(event, ...)
    local dispatched = false
    for _, frame in ipairs(frames) do
        if frame.events[event] then
            frame.scripts.OnEvent(frame, event, ...)
            dispatched = true
        end
    end
    assert(dispatched, "Unregistered event: " .. event)
end

function GetLocale() return "frFR" end
function GetCurrentBindingSet() return 1 end
function GetBindingKey() return "CTRL-J" end
function GetBindingAction() return "" end
function InCombatLockdown() return false end
function GetTime() return 10 end
function GetNumQuestLogEntries() return 0, 0 end
function UnitLevel() return 80 end
function UnitFactionGroup() return "Alliance" end
function GetNumPartyMembers() return #party end
function GetNumRaidMembers() return #raid end
function GetNumSavedInstances() return #savedInstances end
function GetSavedInstanceInfo(index) return unpack(savedInstances[index], 1, 10) end

function UnitGUID(unit)
    if unit == "player" then return playerGUID end
    local partyIndex = tonumber(unit:match("^party(%d+)$"))
    local raidIndex = tonumber(unit:match("^raid(%d+)$"))
    return party[partyIndex] or raid[raidIndex]
end

function IsInInstance()
    if not zone then return false, "none" end
    return true, zone.kind == "raid" and "raid" or "party"
end

function GetInstanceInfo()
    local _, category = IsInInstance()
    return zone and DungeonCodex:GetInstanceLocaleName(zone, GetLocale()), category,
        difficultyIndex, "", maxPlayers, heroicToggle, dynamic
end

for path in io.lines(addonName .. ".toc") do
    if path:match("%.lua$") then
        assert(loadfile((path:gsub("\\", "/"))))(addonName)
    end
end

local JD = DungeonCodex
for _, method in ipairs({ "CreateMinimapAndTracker", "RefreshMainFrame", "RefreshMinimap", "RefreshTracker" }) do
    JD[method] = function() end
end
fire("ADDON_LOADED", addonName)
fire("PLAYER_LOGIN")

local function encounter(mapID, npcID)
    for _, instance in ipairs(JD.Instances) do
        if instance.mapID == mapID then
            for _, boss in ipairs(instance.bosses) do
                if boss.npcIDs[1] == npcID then return instance, boss end
            end
        end
    end
    error(("Encounter %d is missing from map %d"):format(npcID, mapID))
end

local function checkDifficulty(instance, expected)
    local current, mode = JD:GetCurrentInstance()
    assert(current == instance and mode == expected,
        ("%s: expected %s, got %s"):format(instance.name, expected, tostring(mode)))
end

local function enter(instance, index, size, toggle, isDynamic, expected)
    zone, difficultyIndex, maxPlayers, heroicToggle, dynamic = instance, index, size, toggle, isDynamic
    fire("PLAYER_ENTERING_WORLD")
    checkDifficulty(instance, expected)
end

local function leave()
    zone = nil
    fire("PLAYER_ENTERING_WORLD")
    assert(JD:GetCurrentInstance() == nil, "Leaving the instance must clear the active context")
end

local function kill(instance, boss)
    local bossGUID = ("0xF130%06X000001"):format(boss.npcIDs[1])
    fire("COMBAT_LOG_EVENT_UNFILTERED", GetTime(), "PARTY_KILL", playerGUID, "Tester",
        COMBATLOG_OBJECT_AFFILIATION_MINE, bossGUID, boss.name, 72)
    assert(JD:IsBossDefeated(instance, boss), "Combat log kill did not mark " .. boss.name)
end

local function checkProgress(instance, boss, expected, reason)
    assert(JD:IsBossDefeated(instance, boss) == expected, reason)
end

local naxx, anub = encounter(533, 15956)
local _, noth = encounter(533, 15954)
local trials, jaraxxus = encounter(649, 34780)
local icc, marrowgar = encounter(631, 36612)
local rubySanctum, halion = encounter(724, 39863)
local utgarde, keleseth = encounter(574, 23953)
local nexus, anomalus = encounter(576, 26763)

raid = { playerGUID, "0x0000000000000002", "0x0000000000000003" }
fire("RAID_ROSTER_UPDATE")
enter(naxx, 1, 10, 0, false, "n10")
kill(naxx, anub)
leave()
enter(naxx, 2, 25, 0, false, "n25")
checkProgress(naxx, anub, false, "Naxxramas 25-player run inherited the 10-player kill")
kill(naxx, noth)
leave()
enter(naxx, 1, 10, 0, false, "n10")
checkProgress(naxx, anub, true, "Naxxramas 10-player run was lost on return")
checkProgress(naxx, noth, false, "Naxxramas 10-player run inherited the 25-player kill")

for _, unsupportedIndex in ipairs({ 3, 99 }) do
    difficultyIndex = unsupportedIndex
    fire("PLAYER_DIFFICULTY_CHANGED")
    assert(JD:GetCurrentInstance() == naxx, "Untracked difficulty lost the recognized raid context")
    for _, frame in ipairs(frames) do
        assert(not frame.events.COMBAT_LOG_EVENT_UNFILTERED,
            "Raid difficulty index " .. unsupportedIndex .. " still has a combat log listener")
    end
    checkProgress(naxx, anub, false, "Untracked difficulty inherited the previous run's kill")
end
difficultyIndex = 1
fire("PLAYER_DIFFICULTY_CHANGED")
checkDifficulty(naxx, "n10")
checkProgress(naxx, anub, true, "Untracked difficulties replaced the known 10-player run")
leave()
enter(naxx, 2, 25, 0, false, "n25")
checkProgress(naxx, noth, true, "Naxxramas 25-player run was lost on return")
leave()

enter(trials, 1, 10, 0, false, "n10")
kill(trials, jaraxxus)
leave()
enter(trials, 3, 10, 0, false, "h10")
checkProgress(trials, jaraxxus, false, "Non-dynamic heroic raid inherited normal progress")
leave()
enter(trials, 1, 10, 0, false, "n10")
checkProgress(trials, jaraxxus, true, "Non-dynamic normal raid was lost on return")
leave()

enter(icc, 1, 10, 0, true, "n10")
kill(icc, marrowgar)
heroicToggle = 1
fire("PLAYER_DIFFICULTY_CHANGED")
checkDifficulty(icc, "h10")
checkProgress(icc, marrowgar, true, "Dynamic heroic toggle lost ICC 10-player progress")
leave()
enter(icc, 2, 25, 1, true, "h25")
checkProgress(icc, marrowgar, false, "ICC 25-player run inherited ICC 10-player progress")
leave()
enter(icc, 1, 10, 1, true, "h10")
checkProgress(icc, marrowgar, true, "ICC 10-player dynamic run was lost on return")
leave()

enter(rubySanctum, 1, 10, 0, true, "n10")
kill(rubySanctum, halion)
difficultyIndex, heroicToggle = 3, 1
fire("PLAYER_DIFFICULTY_CHANGED")
checkDifficulty(rubySanctum, "h10")
checkProgress(rubySanctum, halion, true, "A native heroic index must not shift twice in a dynamic raid")
leave()

local savedNaxx = { JD:GetInstanceLocaleName(naxx, GetLocale()), 123, 3600, 1, true, false, 8, true, 10, "Normal" }
savedInstances[1] = savedNaxx
enter(naxx, 1, 10, 0, false, "n10")
kill(naxx, anub)
leave()
raid = { playerGUID, "0x0000000000000004", "0x0000000000000005" }
fire("RAID_ROSTER_UPDATE")
enter(naxx, 1, 10, 0, false, "n10")
checkProgress(naxx, anub, true, "Same saved raid ID lost progress across a complete regroup")
leave()
savedInstances[1] = nil
raid = { playerGUID, "0x0000000000000006", "0x0000000000000007" }
fire("RAID_ROSTER_UPDATE")
enter(naxx, 1, 10, 0, false, "n10")
checkProgress(naxx, anub, true, "Temporarily empty raid info dropped a still-valid lockout")
savedInstances[1] = savedNaxx
fire("UPDATE_INSTANCE_INFO")
checkProgress(naxx, anub, true, "Restored raid info discarded progress for the same lockout")
savedNaxx[2] = 456
fire("UPDATE_INSTANCE_INFO")
checkProgress(naxx, anub, false, "A different saved raid ID inherited the earlier run")
leave()

raid = {}
party = { "0x0000000000000010", "0x0000000000000011" }
fire("PARTY_MEMBERS_CHANGED")
enter(utgarde, 1, 5, 0, false, "n5")
kill(utgarde, keleseth)
leave()
party[2] = "0x0000000000000012"
fire("PARTY_MEMBERS_CHANGED")
enter(utgarde, 1, 5, 0, false, "n5")
checkProgress(utgarde, keleseth, true, "Same dungeon run lost progress after a portal reentry with one roster change")
leave()
enter(utgarde, 2, 5, 0, false, "h5")
checkProgress(utgarde, keleseth, false, "Heroic dungeon inherited normal progress")
kill(utgarde, keleseth)
leave()
enter(nexus, 1, 5, 0, false, "n5")
kill(nexus, anomalus)
leave()

fire("CHAT_MSG_SYSTEM", INSTANCE_RESET_SUCCESS:format(JD:GetInstanceLocaleName(utgarde, GetLocale())))
enter(utgarde, 1, 5, 0, false, "n5")
checkProgress(utgarde, keleseth, false, "Localized confirmed reset failed to clear the named normal dungeon")
leave()
enter(utgarde, 2, 5, 0, false, "h5")
checkProgress(utgarde, keleseth, true, "Confirmed normal reset also cleared heroic progress")
leave()
enter(nexus, 1, 5, 0, false, "n5")
checkProgress(nexus, anomalus, true, "Confirmed reset also cleared a different dungeon")
leave()

local newParty = { "0x0000000000000020", "0x0000000000000021" }
party = newParty
fire("PARTY_MEMBERS_CHANGED")
enter(utgarde, 2, 5, 0, false, "h5")
checkProgress(utgarde, keleseth, false, "A completely different party inherited dungeon progress")
assert(JD:IsBossDiscovered(utgarde, keleseth), "Regrouping cleared boss discovery")
kill(utgarde, keleseth)
leave()
party = {}
fire("PARTY_MEMBERS_CHANGED")
party = newParty
fire("PARTY_MEMBERS_CHANGED")
enter(utgarde, 2, 5, 0, false, "h5")
checkProgress(utgarde, keleseth, false, "An observed party disband followed by reforming inherited dungeon progress")
assert(JournalDeDonjonDB.discovered[utgarde.id][tostring(keleseth.npcIDs[1])], "Saved boss discovery was lost")

print("Instance tracking regressions passed.")
