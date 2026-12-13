-- Keybinds for the two trinket slot buttons.
-- Bindings use the standard "CLICK <button>:LeftButton" command, so they are the same
-- bindings that appear under AddOns > AutoTrinketSwitcher in the game's Key Bindings menu.
local ATS = AutoTrinketSwitcherFrame

ATS.SLOT_BUTTON_NAMES = {
    [13] = "AutoTrinketSwitcherSlot13",
    [14] = "AutoTrinketSwitcherSlot14",
}

_G.BINDING_HEADER_AUTOTRINKETSWITCHER = "AutoTrinketSwitcher"
_G["BINDING_NAME_CLICK AutoTrinketSwitcherSlot13:LeftButton"] = "Use trinket slot 13 (top)"
_G["BINDING_NAME_CLICK AutoTrinketSwitcherSlot14:LeftButton"] = "Use trinket slot 14 (bottom)"

local function BindingCommand(slot)
    return "CLICK " .. ATS.SLOT_BUTTON_NAMES[slot] .. ":LeftButton"
end

function ATS:GetSlotBindingKey(slot)
    if not GetBindingKey then return nil end
    return GetBindingKey(BindingCommand(slot))
end

-- Short action-bar style text, e.g. SHIFT-BUTTON4 -> SM4, CTRL-NUMPAD1 -> CN1
local KEY_SHORT = {
    MOUSEWHEELUP = "MwU", MOUSEWHEELDOWN = "MwD",
    BUTTON1 = "M1", BUTTON2 = "M2", BUTTON3 = "M3",
    SPACE = "Spc", BACKSPACE = "Bs", ESCAPE = "Esc", ENTER = "Ent", TAB = "Tab",
    INSERT = "Ins", DELETE = "Del", HOME = "Hm", END = "End",
    PAGEUP = "PU", PAGEDOWN = "PD", CAPSLOCK = "Cap",
    UP = "Up", DOWN = "Dn", LEFT = "Lt", RIGHT = "Rt",
    NUMPADPLUS = "N+", NUMPADMINUS = "N-", NUMPADMULTIPLY = "N*",
    NUMPADDIVIDE = "N/", NUMPADDECIMAL = "N.",
}

function ATS:FormatBindingKey(key)
    if not key or key == "" then return "" end
    local mods, base = "", key
    while true do
        local mod, rest = base:match("^(%u+)%-(.+)$")
        if not mod or rest == "" then break end
        if mod == "SHIFT" then mods = mods .. "S"
        elseif mod == "CTRL" then mods = mods .. "C"
        elseif mod == "ALT" then mods = mods .. "A"
        elseif mod == "META" then mods = mods .. "Cmd"
        else break end
        base = rest
    end
    local short = KEY_SHORT[base]
    if not short then
        local n = base:match("^BUTTON(%d+)$")
        if n then short = "M" .. n end
    end
    if not short then
        local n = base:match("^NUMPAD(%d)$")
        if n then short = "N" .. n end
    end
    return mods .. (short or base)
end

function ATS:UpdateKeybindTexts()
    if not self.buttons then return end
    local db = AutoTrinketSwitcherCharDB or {}
    local show = db.showKeybinds ~= false
    local kc = db.colors and db.colors.keybind
    for slot, btn in pairs(self.buttons) do
        if btn.hotkey then
            local key = show and self:GetSlotBindingKey(slot) or nil
            if key then
                btn.hotkey:SetText(self:FormatBindingKey(key))
                if kc then btn.hotkey:SetTextColor(kc.r, kc.g, kc.b, 1) end
                btn.hotkey:Show()
            else
                btn.hotkey:SetText("")
                btn.hotkey:Hide()
            end
        end
    end
    if self.keybindCaptureButtons then
        for _, b in pairs(self.keybindCaptureButtons) do
            if b.Refresh then b:Refresh() end
        end
    end
end

local function SaveCurrentBindings()
    if not SaveBindings then return end
    local set = GetCurrentBindingSet and GetCurrentBindingSet() or 2
    SaveBindings(set)
end

function ATS:SetSlotBinding(slot, key)
    if InCombatLockdown and InCombatLockdown() then
        print("|cff33ff99AutoTrinketSwitcher|r: Keybinds can't be changed in combat.")
        return false
    end
    -- Clear existing keys for this slot
    local cmd = BindingCommand(slot)
    local old = { GetBindingKey(cmd) }
    for _, k in ipairs(old) do SetBinding(k) end

    if key then
        local previous = GetBindingAction and GetBindingAction(key) or nil
        local ok = SetBindingClick(key, self.SLOT_BUTTON_NAMES[slot], "LeftButton")
        if not ok then
            print("|cff33ff99AutoTrinketSwitcher|r: Could not bind " .. key .. ".")
            return false
        end
        if previous and previous ~= "" and previous ~= cmd then
            local label = (GetBindingName and GetBindingName(previous)) or previous
            print(string.format("|cff33ff99AutoTrinketSwitcher|r: %s was unbound from %s.", key, label))
        end
    end
    SaveCurrentBindings()
    self:UpdateKeybindTexts()
    return true
end

local IGNORED_KEYS = {
    LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true,
    LALT = true, RALT = true, LMETA = true, RMETA = true, UNKNOWN = true,
}

local function ModifierPrefix()
    local p = ""
    if IsAltKeyDown() then p = p .. "ALT-" end
    if IsControlKeyDown() then p = p .. "CTRL-" end
    if IsShiftKeyDown() then p = p .. "SHIFT-" end
    if IsMetaKeyDown and IsMetaKeyDown() then p = p .. "META-" end
    return p
end

local MOUSE_KEYS = {
    MiddleButton = "BUTTON3", Button4 = "BUTTON4", Button5 = "BUTTON5",
}

-- Options-panel button: click, then press a key (or mouse button 3-5 / wheel).
-- Escape cancels, right-click clears the binding.
function ATS:CreateKeybindCaptureButton(parent, slot)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(150, 22)
    b:RegisterForClicks("AnyUp")
    b.slot = slot
    self.keybindCaptureButtons = self.keybindCaptureButtons or {}
    self.keybindCaptureButtons[slot] = b

    function b:Refresh()
        if self.waiting then
            self:SetText("Press a key...")
            return
        end
        local key = ATS:GetSlotBindingKey(slot)
        self:SetText(key and ((GetBindingText and GetBindingText(key)) or key) or "Not bound")
    end

    local function StopWaiting(self)
        self.waiting = false
        self:EnableKeyboard(false)
        self:EnableMouseWheel(false)
        self:UnlockHighlight()
        self:Refresh()
    end

    local function Finish(self, key)
        StopWaiting(self)
        ATS:SetSlotBinding(slot, key)
    end

    b:SetScript("OnClick", function(self, button)
        if self.waiting then
            local mk = MOUSE_KEYS[button]
            if mk then Finish(self, ModifierPrefix() .. mk) return end
            if button == "RightButton" then StopWaiting(self) return end
            StopWaiting(self)
            return
        end
        if button == "RightButton" then
            ATS:SetSlotBinding(slot, nil)
            return
        end
        if InCombatLockdown and InCombatLockdown() then
            print("|cff33ff99AutoTrinketSwitcher|r: Keybinds can't be changed in combat.")
            return
        end
        -- Only one capture button waits at a time
        for _, other in pairs(ATS.keybindCaptureButtons) do
            if other ~= self and other.waiting then StopWaiting(other) end
        end
        self.waiting = true
        self:EnableKeyboard(true)
        self:EnableMouseWheel(true)
        self:LockHighlight()
        self:Refresh()
    end)

    b:SetScript("OnKeyDown", function(self, key)
        if not self.waiting then return end
        if IGNORED_KEYS[key] then return end
        if key == "ESCAPE" then StopWaiting(self) return end
        Finish(self, ModifierPrefix() .. key)
    end)

    b:SetScript("OnMouseWheel", function(self, delta)
        if not self.waiting then return end
        Finish(self, ModifierPrefix() .. (delta > 0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN"))
    end)

    b:SetScript("OnHide", function(self)
        if self.waiting then StopWaiting(self) end
    end)

    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Trinket slot " .. slot .. " keybind")
        GameTooltip:AddLine("Left-click, then press a key or mouse button.", 1, 1, 1, true)
        GameTooltip:AddLine("Escape cancels. Right-click clears the keybind.", 1, 1, 1, true)
        GameTooltip:AddLine("Also available under AddOns in the game's Key Bindings menu.", 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    b:EnableKeyboard(false)
    b:Refresh()
    return b
end

local events = CreateFrame("Frame")
events:RegisterEvent("UPDATE_BINDINGS")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
    ATS:UpdateKeybindTexts()
end)
