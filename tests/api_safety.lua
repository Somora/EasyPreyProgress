-- Run with Lua 5.1+ from the repository root. WoW secrets are approximated
-- by opaque sentinels; only an in-client test can validate real secret types.
local source = assert(io.open("EasyPreyProgress.lua", "r")):read("*a")
local secrets = setmetatable({}, { __mode = "k" })
local function secret()
    local value = setmetatable({}, {
        __index = function() error("secret indexed") end,
        __tostring = function() error("secret converted") end,
    })
    secrets[value] = true
    return value
end
issecretvalue = function(value) return secrets[value] == true end
SlashCmdList = {}
CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end
local combat = false
InCombatLockdown = function() return combat end
local loadChunk = loadstring or load
local api = assert(loadChunk(source .. [[
return {
    number = safeToNumber, percent = extractProgressPercentFromInfo,
    trap = extractNearbyTrapText, warning = extractWarningStateFromText,
    objective = extractObjectivePercent, aura = hasPlayerAuraBySpellID,
    read = readPreyFieldsFromFrame, visibility = applyBlizzardWidgetVisibility,
    hook = ensurePreyWidgetHideHook, reset = resetTransientPreyState,
    addon = addon, getDB = getDB, getProgress = getPreyProgress,
    setCache = function(cache) preyWidgetCache = cache end,
}
]], "EasyPreyProgress"))("EasyPreyProgress")
local opaque = secret()
assert(api.number(opaque) == nil)
assert(api.number("42") == 42)
assert(api.number(0/0) == nil)
assert(api.percent(opaque, opaque) == nil)
assert(api.percent({ percent = opaque, barValue = opaque, barMax = opaque }, opaque) == nil)
assert(api.percent({ percent = 0.42 }) == 42)
assert(api.percent({ barValue = 3, barMax = 4 }) == 75)
local pct, kind = api.percent({progress = 0.42})
assert(pct == 42 and kind == "widget")
pct, kind = api.percent({percent = 0.42})
assert(pct == 42 and kind == "live")
pct, kind = api.percent({}, "Tooltip contains 12%")
assert(pct == 12 and kind == "widget")
assert(api.trap(opaque) == nil and api.warning(opaque) == nil)
assert(api.trap("Nearby trap") == "Nearby trap")
assert(api.warning("Kill something!").type == "kill")
C_UnitAuras = { GetPlayerAuraBySpellID = function() return opaque end }
AuraUtil = { FindAuraBySpellID = function() error("legacy scan called") end }
assert(api.aura(123) == false)
C_UnitAuras.GetPlayerAuraBySpellID = function() return {} end
assert(api.aura(123) == true)
GetQuestProgressBarPercent = function() return opaque end
C_QuestLog = { GetQuestObjectives = function() return opaque end }
assert(api.objective(123) == nil)
C_QuestLog.GetQuestObjectives = function()
    return { opaque, { text = opaque, numFulfilled = opaque, numRequired = opaque } }
end
assert(api.objective(123) == nil)
C_QuestLog.GetQuestObjectives = function() return { { numFulfilled = 3, numRequired = 4 } } end
assert(api.objective(123) == 75)
assert(api.read({ progressState = opaque, tooltip = opaque, percent = opaque }) == nil)

local hooks, writes = 0, 0
local frame = {
    alpha = 0.6,
    PlayGainProgressAnim = function() end, PlayTransitionAnim = function() end,
    GetAlpha = function(self) return self.alpha end,
    SetAlpha = function(self, alpha) writes = writes + 1; self.alpha = alpha end,
    HookScript = function() hooks = hooks + 1 end,
}
local unrelated = { GetAlpha = function() error("unrelated widget touched") end }
UIWidgetPowerBarContainerFrame = {
    GetChildren = function() return frame, unrelated end,
    SetAlpha = function() error("shared container touched") end,
}
EasyPreyProgressDB = { hideBlizzardPreyWidget = true }
api.visibility()
assert(frame.alpha == 0 and hooks == 1)
api.reset()
api.visibility()
assert(hooks == 1, "duplicate OnShow hook after hunt reset")
EasyPreyProgressDB.hideBlizzardPreyWidget = false
api.visibility()
assert(frame.alpha == 0.6, "original alpha not restored")
combat = true
local before = writes
EasyPreyProgressDB.hideBlizzardPreyWidget = true
api.visibility()
assert(writes == before, "Blizzard frame modified during combat")
combat = false
frame.IsProtected = function() return true end
api.visibility()
assert(writes == before, "protected frame modified")
frame.IsForbidden = function() return true end
api.visibility()
assert(writes == before, "forbidden frame modified")
print("API safety regression checks passed")

-- Entry-point regression: real addon Refresh callback with mocked display
-- regions and actual game-data extraction (no substituted progress function).
C_UnitAuras.GetPlayerAuraBySpellID = function() return nil end
UIWidgetPowerBarContainerFrame = nil
local now, questID, inZone = 100, 1000, true
local objectives, progressBarPct = {}, nil
GetTime = function() return now end
C_QuestLog = {
    GetActivePreyQuest = function() return questID end,
    GetQuestObjectives = function() return objectives end,
    GetLogIndexForQuestID = function() return 1 end,
    GetInfo = function() return {isOnMap=inZone} end,
}
GetQuestProgressBarPercent = function() return progressBarPct end
EasyPreyProgressDB = {}
assert(api.getDB().warningSound == false, "sound must be opt-in")
SlashCmdList.EASYPREYPROGRESS("sound")
assert(api.getDB().warningSound == true)
SlashCmdList.EASYPREYPROGRESS("sound")
assert(api.getDB().warningSound == false)
local function region()
    local t = {shown=false}
    for _, method in ipairs({"SetFontObject","SetSize","SetStatusBarColor","SetShadowColor","SetShadowOffset","SetTextColor","ClearAllPoints","SetPoint"}) do t[method] = function() end end
    function t:SetText(text) self.text = text end
    function t:SetFormattedText(fmt, ...) self.text = string.format(fmt, ...) end
    function t:SetValue(value) self.value = value end
    function t:Show() self.shown = true end
    function t:Hide() self.shown = false end
    function t:IsShown() return self.shown end
    function t:GetStringWidth() return 100 end
    function t:GetWidth() return 200 end
    return t
end
local addon = api.addon
for _, key in ipairs({"frame","bar","text","stageText","trapText","warningText"}) do addon[key]=region() end
local db = api.getDB()
local function refresh(t)
    now = t or now
    addon:Refresh()
end
refresh(100)
assert(addon.text.text == "~0%" and addon.stageText.text:find("stage est.",1,true))
progressBarPct = 40
refresh(101)
assert(addon.text.text == "40%" and not addon.stageText.text:find("est.",1,true))
objectives = {{numFulfilled=3,numRequired=4}}
refresh(102)
assert(addon.text.text == "~75%" and addon.stageText.text:find("objective est.",1,true))
objectives = {}; progressBarPct = nil
api.setCache({progressState=1, questID=questID, seenAt=105, source="widgetInfo"})
refresh(105)
assert(addon.text.text == "~33%" and addon.stageText.text == "Stage 2/4 (stage est.)")
api.setCache({progressState=1, percent=42, percentKind="live", questID=questID, seenAt=106, source="widgetInfo"})
refresh(106)
assert(addon.text.text == "42%" and addon.stageText.text == "Stage 2/4")
api.setCache({progressState=1, percent=42, percentKind="widget", questID=questID, seenAt=106, source="widgetInfo"})
refresh(106)
assert(addon.text.text == "~42%" and addon.stageText.text == "Stage 2/4 (widget est.)")
api.setCache(nil)
local sounds=0
SOUNDKIT={RAID_WARNING=123}
PlaySound=function(kit) assert(kit == 123); sounds=sounds+1; return true end
local function warning(text,t)
    objectives=text and {{text=text}} or {}
    refresh(t)
end
warning("Kill something!",107)
assert(sounds==0 and addon.warningText:IsShown(), "default should be silent")
db.warningSound=true
warning("Kill something!",108)
assert(sounds==0, "enabling should not replay an observed warning")
warning(nil,109); warning(nil,111)
warning("Kill something!",112)
assert(sounds==1)
warning("Kill something!",113)
assert(sounds==1)
warning("Fixated - Kill something!",114)
assert(sounds==2, "new echo component should sound once")
warning("Kill something!",115)
warning("Fixated - Kill something!",115.5)
assert(sounds==2, "brief drop must not repeat sound")
warning(nil,116); warning(nil,118)
warning("Fixated - Kill something!",119)
assert(sounds==3, "combined new warning should sound only once")
warning("Fixated",120)
assert(sounds==3, "removing one component must not beep")
warning(nil,121); warning(nil,123)
db.shown=false
warning("Kill something!",124)
assert(not addon.frame:IsShown() and sounds==3)
db.shown=true
warning("Kill something!",125)
assert(addon.frame:IsShown() and sounds==3, "showing bar must not replay old warning")
warning(nil,126); warning(nil,128)
inZone=false
warning("Fixated",129)
assert(not addon.frame:IsShown() and sounds==3)
inZone=true
warning(nil,130); warning(nil,132)
SOUNDKIT=nil
warning("Kill something!",133)
assert(sounds==3 and addon.warningText:IsShown(), "missing sound kit must preserve warnings")
warning(nil,134); warning(nil,136)
SOUNDKIT={RAID_WARNING=123}
PlaySound=function() error("sound disabled") end
warning("Fixated",137)
assert(addon.warningText:IsShown(), "failed audio must preserve visual alert")
questID=nil
refresh(138)
assert(not addon.frame:IsShown())
print("Progress labels and Nightmare audio regression checks passed")
