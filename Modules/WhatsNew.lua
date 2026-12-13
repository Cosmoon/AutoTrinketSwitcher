-- "What's new" pop-up shown once per account after an update.
-- Account-wide state lives in AutoTrinketSwitcherDB (SavedVariables). Forever clients
-- don't read SavedVariables back, so the state is also kept in an account-wide CVar.
local ATS = AutoTrinketSwitcherFrame
local ADDON_NAME = "AutoTrinketSwitcher"
local CVAR = "AutoTrinketSwitcherWhatsNew"

-- Notes for the current release. Update these with every version bump.
local NOTES = {
    "Keybinds for the trinket slots. Set them in Options > Keybinds: click the slot's keybind button, then press a key (right-click clears it). They are also listed under AddOns in the game's Key Bindings menu.",
    "The keybind is shown in the top-right corner of each slot, shortened like action-bar hotkeys (for example SM4 for Shift + Mouse Button 4). Turn it off with \"Show keybinds on slots\".",
    "A refreshed options window that matches the game's own Options window. Sliders now have a box where you can type the exact value.",
    "This window. Tick \"Don't show this after future updates\" to turn it off, or change it later in Options.",
}

local function GetVersion()
    local getter = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    return (getter and getter(ADDON_NAME, "Version")) or "?"
end

local function CVarApi()
    local api = C_CVar
    if api and api.RegisterCVar and api.GetCVar and api.SetCVar then return api end
end

local cvarRegistered
local function ReadCVar()
    local api = CVarApi()
    if not api then return nil end
    if not cvarRegistered then
        cvarRegistered = pcall(api.RegisterCVar, CVAR, "")
        if not cvarRegistered then return nil end
    end
    local text = api.GetCVar(CVAR)
    if type(text) ~= "string" or text == "" then return nil end
    local seen, enabled = text:match("^([^;]*);([01])$")
    if not enabled then return nil end
    return { whatsNewSeen = seen ~= "" and seen or nil, whatsNewEnabled = enabled == "1" }
end

local function WriteCVar(db)
    if not cvarRegistered or not CVarApi() then return end
    pcall(C_CVar.SetCVar, CVAR, (db.whatsNewSeen or "") .. ";" .. (db.whatsNewEnabled and "1" or "0"))
end

local function AccountDB()
    AutoTrinketSwitcherDB = AutoTrinketSwitcherDB or {}
    local db = AutoTrinketSwitcherDB
    if db.whatsNewEnabled == nil then db.whatsNewEnabled = true end
    return db
end

local function SaveAccount()
    WriteCVar(AccountDB())
end

function ATS:IsWhatsNewEnabled()
    return AccountDB().whatsNewEnabled ~= false
end

function ATS:SetWhatsNewEnabled(enabled)
    AccountDB().whatsNewEnabled = enabled and true or false
    SaveAccount()
    if self.whatsNewFrame and self.whatsNewFrame.dontShow then
        self.whatsNewFrame.dontShow:SetChecked(not enabled)
    end
    if self.optionCheckboxes and self.optionCheckboxes.whatsNew then
        self.optionCheckboxes.whatsNew:SetChecked(enabled and true or false)
    end
end

function ATS:ResetWhatsNew()
    local db = AccountDB()
    db.whatsNewSeen = nil
    db.whatsNewEnabled = true
    SaveAccount()
    self:SetWhatsNewEnabled(true)
end

local function CreateWindow()
    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local f = CreateFrame("Frame", "ATSWhatsNewFrame", UIParent, template)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetWidth(440)
    f:SetPoint("CENTER", 0, 120)
    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile = "Interface/Tooltips/UI-Tooltip-Background",
            edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        f:SetBackdropColor(0, 0, 0, 0.9)
    end
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:Hide()
    table.insert(UISpecialFrames, "ATSWhatsNewFrame")

    local logo = f:CreateTexture(nil, "ARTWORK")
    logo:SetSize(32, 32)
    logo:SetPoint("TOPLEFT", 14, -12)
    logo:SetTexture("Interface\\AddOns\\AutoTrinketSwitcher\\Media\\AutoTrinketSwitche_Logo")

    f.title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    f.title:SetPoint("LEFT", logo, "RIGHT", 10, 0)
    f.title:SetPoint("RIGHT", f, "RIGHT", -36, 0)
    f.title:SetJustifyH("LEFT")

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)

    f.body = f:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    f.body:SetPoint("TOPLEFT", logo, "BOTTOMLEFT", 4, -14)
    f.body:SetWidth(440 - 40)
    f.body:SetJustifyH("LEFT")
    f.body:SetJustifyV("TOP")
    if f.body.SetSpacing then f.body:SetSpacing(3) end

    f.dontShow = CreateFrame("CheckButton", nil, f, "InterfaceOptionsCheckButtonTemplate")
    f.dontShow:SetPoint("BOTTOMLEFT", 12, 10)
    f.dontShow.Text:SetText("Don't show this after future updates")
    f.dontShow:SetScript("OnClick", function(self)
        ATS:SetWhatsNewEnabled(not self:GetChecked())
    end)

    local ok = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    ok:SetSize(90, 22)
    ok:SetPoint("BOTTOMRIGHT", -14, 14)
    ok:SetText(OKAY or "Okay")
    ok:SetScript("OnClick", function() f:Hide() end)

    local hint = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("BOTTOMLEFT", f.dontShow, "TOPLEFT", 4, 2)
    hint:SetText("You can turn this back on in Options. /ats whatsnew shows it again.")

    return f
end

function ATS:ShowWhatsNew()
    local f = self.whatsNewFrame or CreateWindow()
    self.whatsNewFrame = f
    f.title:SetText("What's new in " .. GetVersion())
    local lines = {}
    for _, note in ipairs(NOTES) do lines[#lines + 1] = "|cffffd100•|r " .. note end
    f.body:SetText(table.concat(lines, "\n\n"))
    f.dontShow:SetChecked(not self:IsWhatsNewEnabled())
    local bodyHeight = f.body:GetStringHeight() or 120
    f:SetHeight(12 + 32 + 14 + bodyHeight + 20 + 14 + 26 + 14)
    f:Show()
end

-- Show once per account for each new version.
local pendingAfterCombat
local function MaybeShow()
    local db = AccountDB()
    if not ATS:IsWhatsNewEnabled() then return end
    local version = GetVersion()
    if db.whatsNewSeen == version then return end
    if InCombatLockdown and InCombatLockdown() then
        pendingAfterCombat = true
        return
    end
    db.whatsNewSeen = version
    SaveAccount()
    ATS:ShowWhatsNew()
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        local hasSaved = type(AutoTrinketSwitcherDB) == "table" and next(AutoTrinketSwitcherDB) ~= nil
        local fromCVar = ReadCVar()
        if not hasSaved and fromCVar then
            AutoTrinketSwitcherDB = fromCVar
        end
        AccountDB()
        SaveAccount()
    elseif event == "PLAYER_LOGIN" then
        if C_Timer and C_Timer.After then
            C_Timer.After(4, MaybeShow)
        else
            MaybeShow()
        end
    elseif event == "PLAYER_REGEN_ENABLED" and pendingAfterCombat then
        pendingAfterCombat = false
        MaybeShow()
    end
end)
