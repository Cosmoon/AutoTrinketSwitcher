local ATS = AutoTrinketSwitcherFrame

-- Re-read every options checkbox from the saved settings, so changes made elsewhere
-- (minimap shortcuts, slash commands) show up in the options window.
function ATS:RefreshOptionCheckboxes()
    local db = AutoTrinketSwitcherCharDB
    if not db then return end
    for key, cb in pairs(self.optionCheckboxesByKey or {}) do
        cb:SetChecked(db[key] and true or false)
    end
    if self.optionCheckboxes then
        local tooltip = self.optionCheckboxes.tooltipMode
        if tooltip then tooltip:SetChecked(db.tooltipMode ~= "OFF") end
        local whatsNew = self.optionCheckboxes.whatsNew
        if whatsNew and self.IsWhatsNewEnabled then whatsNew:SetChecked(self:IsWhatsNewEnabled()) end
    end
    if self.UpdateOptionsAutoCheckbox then self:UpdateOptionsAutoCheckbox() end
end

function ATS:CreateOptions()
    local panel = CreateFrame("Frame")
    panel.name = "AutoTrinketSwitcher"

    local db = AutoTrinketSwitcherCharDB

    local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local version = getMeta and getMeta("AutoTrinketSwitcher", "Version") or nil
    local author = getMeta and getMeta("AutoTrinketSwitcher", "Author") or nil

    local logo = panel:CreateTexture(nil, "ARTWORK")
    logo:SetSize(40, 40)
    logo:SetPoint("TOPLEFT", 16, -12)
    logo:SetTexture("Interface\\AddOns\\AutoTrinketSwitcher\\Media\\AutoTrinketSwitche_Logo")

    local titleText = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
    titleText:SetPoint("TOPLEFT", logo, "TOPRIGHT", 8, -1)
    titleText:SetText("AutoTrinketSwitcher" .. (version and (" (v" .. version .. ")") or ""))

    local byline = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    byline:SetPoint("TOPLEFT", titleText, "BOTTOMLEFT", 0, -4)
    byline:SetText(author and ("by " .. author) or "")

    -- Invisible anchor below the header; the first section hangs off it
    local title = CreateFrame("Frame", nil, panel)
    title:SetSize(1, 1)
    title:SetPoint("TOPLEFT", logo, "BOTTOMLEFT", 0, -4)

    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local function CreateBox(text, anchor, offset)
        local box = CreateFrame("Frame", nil, panel)
        box:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, offset or -8)
        box:SetPoint("RIGHT", panel, -16, 0)

        -- Layout anchor: same place and size as the old box header, kept invisible
        local header = box:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        header:SetPoint("TOPLEFT", 16, -16)
        header:SetText(text)
        header:SetAlpha(0)

        -- Visible heading in the style of the game's addon options
        local label = box:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
        label:SetPoint("CENTER", box, "TOP", 0, -20)
        label:SetText(text)
        local function Line(point, rel)
            local line = box:CreateTexture(nil, "BACKGROUND")
            line:SetHeight(8)
            line:SetTexture("Interface\\Tooltips\\UI-Tooltip-Border")
            line:SetTexCoord(0.81, 0.94, 0.5, 1)
            return line
        end
        local left = Line()
        left:SetPoint("LEFT", box, "TOPLEFT", 16, -20)
        left:SetPoint("RIGHT", label, "LEFT", -6, 0)
        local right = Line()
        right:SetPoint("LEFT", label, "RIGHT", 6, 0)
        right:SetPoint("RIGHT", box, "TOPRIGHT", -16, -20)
        box.heading = label
        return box, header
    end

    local function CreateCheck(parent, label, key, anchor)
        local cb = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
        cb.Text:SetFontObject("GameFontHighlight")
        cb.Text:SetText(label)
        cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -8)
        cb:SetChecked(db[key])
        if key ~= "autoSwitch" then
            ATS.optionCheckboxesByKey = ATS.optionCheckboxesByKey or {}
            ATS.optionCheckboxesByKey[key] = cb
        end
        cb:SetScript("OnClick", function(self)
            if key == "autoSwitch" and ATS and ATS.SetGlobalAutoSwitch then
                ATS:SetGlobalAutoSwitch(self:GetChecked())
                return
            end
            db[key] = self:GetChecked()
            if key == "mountSpeedTrinketsEnabled" then ATS:SetMountSpeedTrinketSwitching(db[key]) end
            if key == "showCooldownNumbers" then
                ATS:UpdateButtons()
                if ATS.UpdateMenuCooldowns then ATS:UpdateMenuCooldowns() end
            end
            if key == "largeNumbers" then ATS:UpdateCooldownFont() end
            if key == "showKeybinds" and ATS.UpdateKeybindTexts then ATS:UpdateKeybindTexts() end
            if key == "lockWindows" then ATS:UpdateLockState() end
            if key == "macroReadyGlowEnabled" then
                ATS:RefreshMacroButtons()
                ATS:UpdateReadyAlerts()
            end
            if key == "readySoundEnabled" then
                ATS.readyAlertState = nil
                ATS:UpdateReadyAlerts()
            end
            if key == "readyGlowEnabled" then
                if ATS.UpdateButtons then ATS:UpdateButtons() end
            end
            if key == "mountSpeedWeaponsEnabled" and ATS.OnMountSpeedWeaponsOptionChanged then
                ATS:OnMountSpeedWeaponsOptionChanged(db[key])
            end
            if key == "useMountSpeedManager" and ATS.OnMountSpeedManagerOptionChanged then
                ATS:OnMountSpeedManagerOptionChanged(db[key])
            end
            if key == "useDefaultTooltipAnchor" then -- nothing immediate besides tooltip placement
                -- no-op; placement applied next time tooltips show
            end
            if key == "tinyTooltips" or key == "altFullTooltips" or key == "cleanTooltips" or key == "useDefaultTooltipAnchor" then
                if ATS.HideTooltip then ATS:HideTooltip() end
                if ATS.RefreshTooltip then ATS:RefreshTooltip() end
            end
        end)
        return cb
    end

    local function CreateTooltipCheck(parent, label, anchor)
        local cb = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
        cb.Text:SetFontObject("GameFontHighlight")
        cb.Text:SetText(label)
        cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -8)
        cb:SetChecked(db.tooltipMode ~= "OFF")
        cb:SetScript("OnClick", function(self)
            db.tooltipMode = self:GetChecked() and "ON" or "OFF"
            if ATS.HideTooltip then ATS:HideTooltip() end
            if ATS.RefreshTooltip then ATS:RefreshTooltip() end
        end)
        return cb
    end

    -- The game's own settings slider (MinimalSliderTemplate) with arrow buttons on both ends.
    -- Falls back to the classic thin slider when a client doesn't have that template.
    -- Creates <name>Text, <name>Low and <name>High font strings like OptionsSliderTemplate did.
    local function AddStepper(slider, parent, forward)
        local btn = CreateFrame("Button", nil, parent)
        btn:SetSize(forward and 9 or 11, forward and 18 or 19)
        if forward then
            btn:SetPoint("LEFT", slider, "RIGHT", 4, 0)
        else
            btn:SetPoint("RIGHT", slider, "LEFT", -4, 0)
        end
        local tex = btn:CreateTexture(nil, "BACKGROUND")
        tex:SetAllPoints(btn)
        if not tex:SetAtlas(forward and "Minimal_SliderBar_Button_Right" or "Minimal_SliderBar_Button_Left") then
            return nil
        end
        btn.tex = tex
        btn:SetScript("OnClick", function()
            local step = slider:GetValueStep() or 1
            local minV, maxV = slider:GetMinMaxValues()
            local v = slider:GetValue() + (forward and step or -step)
            slider:SetValue(math.max(minV, math.min(maxV, v)))
            if PlaySound and SOUNDKIT and SOUNDKIT.U_CHAT_SCROLL_BUTTON then
                PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
            end
        end)
        return btn
    end

    local function CreateSlider(name, parent)
        local ok, slider = pcall(CreateFrame, "Slider", name, parent, "MinimalSliderTemplate")
        local gameSlider = ok and slider and slider.Thumb ~= nil
        if gameSlider then
            slider.Back = AddStepper(slider, parent, false)
            slider.Forward = AddStepper(slider, parent, true)
            slider:SetObeyStepOnDrag(true)
        else
            slider = _G[name] or CreateFrame("Slider", name, parent, template)
        end
        slider:SetOrientation("HORIZONTAL")
        if not gameSlider then
            slider:SetHeight(15)
            slider:SetHitRectInsets(0, 0, -10, 0)
        end
        if not gameSlider and slider.SetBackdrop then
            slider:SetBackdrop({
                bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
                edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
                tile = true, tileSize = 8, edgeSize = 8,
                insets = { left = 3, right = 3, top = 6, bottom = 6 },
            })
        end
        if not gameSlider then
            slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        end
        -- No mouse wheel on sliders: the wheel scrolls the options page instead
        slider:EnableMouseWheel(false)

        local text = slider:CreateFontString(name .. "Text", "ARTWORK", "GameFontNormal")
        text:SetPoint("BOTTOM", slider, "TOP", 0, 2)
        local low = slider:CreateFontString(name .. "Low", "ARTWORK", "GameFontHighlightSmall")
        low:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 2, gameSlider and 0 or 3)
        local high = slider:CreateFontString(name .. "High", "ARTWORK", "GameFontHighlightSmall")
        high:SetPoint("TOPRIGHT", slider, "BOTTOMRIGHT", -2, gameSlider and 0 or 3)
        slider.Text, slider.Low, slider.High = text, low, high
        return slider
    end

    -- Slider look from the game's addon options: gold title above, value box below
    local styledSliders = {}
    local function StyleSlider(slider, titleText, minV, maxV, step, onSet)
        local name = slider:GetName()
        local text = _G[name .. "Text"]
        text:SetFontObject("GameFontNormal")
        text:SetText(titleText)
        local box = CreateFrame("EditBox", nil, slider, template)
        box:SetSize(70, 14)
        box:SetPoint("TOP", slider, "BOTTOM", 0, 0)
        box:SetAutoFocus(false)
        box:EnableMouse(true)
        if box.SetBackdrop then
            box:SetBackdrop({
                bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
                edgeFile = "Interface\\ChatFrame\\ChatFrameBackground",
                tile = true, tileSize = 5, edgeSize = 1,
            })
            box:SetBackdropColor(0, 0, 0, 0.5)
            box:SetBackdropBorderColor(0.3, 0.3, 0.3, 0.8)
        end
        box:SetJustifyH("CENTER")
        box:SetFontObject("GameFontHighlightSmall")
        box:SetMaxLetters(4)
        local function Show(v)
            box:SetText(tostring(math.floor((v or 0) + 0.5)))
            local lo, hi = slider:GetMinMaxValues()
            for _, b in ipairs({ slider.Back or false, slider.Forward or false }) do
                if b then
                    local atEnd = (b == slider.Back and v <= lo) or (b == slider.Forward and v >= hi)
                    b:SetEnabled(not atEnd)
                    if b.tex.SetDesaturated then b.tex:SetDesaturated(atEnd) end
                    b.tex:SetAlpha(atEnd and 0.5 or 1)
                end
            end
        end
        box:SetScript("OnEnterPressed", function(self)
            local v = tonumber(self:GetText())
            if v then
                v = math.max(minV, math.min(maxV, math.floor(v / step + 0.5) * step))
                slider:SetValue(v)
            end
            Show(slider:GetValue())
            self:ClearFocus()
        end)
        box:SetScript("OnEscapePressed", function(self)
            Show(slider:GetValue())
            self:ClearFocus()
        end)
        box:SetScript("OnEditFocusLost", function(self) Show(slider:GetValue()) end)
        -- Hooked later (after each slider sets its own OnValueChanged, which would replace it)
        slider.atsShowValue = Show
        styledSliders[#styledSliders + 1] = slider
        Show(slider:GetValue())
        slider.valueBox = box
        return box
    end

    -- Three-column grid used by the checkbox sections
    local gColLeftX, gColRightX = 16, 268
    local gRowY = -16
    local COLUMN_X = { 16, 268, 520 }
    local function PlaceIn(header, cb, col, row)
        cb:ClearAllPoints()
        cb:SetPoint("TOPLEFT", header, "BOTTOMLEFT", COLUMN_X[col], gRowY - (row - 1) * 28)
    end

    -- General
    local generalBox, gHeader = CreateBox("General", title)
    local g1 = CreateCheck(generalBox, "Enable auto switching", "autoSwitch", gHeader)
    local g4 = CreateCheck(generalBox, "Lock windows", "lockWindows", gHeader)
    local function PlaceCheck(cb, col, row) PlaceIn(gHeader, cb, col, row) end
    PlaceCheck(g1, 1, 1)
    PlaceCheck(g4, 2, 1)

    -- Display
    local displayBox, dHeader = CreateBox("Display", generalBox, -8)
    local g2 = CreateCheck(displayBox, "Show cooldown numbers", "showCooldownNumbers", dHeader)
    local g3 = CreateCheck(displayBox, "Use large cooldown numbers", "largeNumbers", dHeader)
    local g9 = CreateCheck(displayBox, "Trinket ready glow", "readyGlowEnabled", dHeader)
    PlaceIn(dHeader, g2, 1, 1)
    PlaceIn(dHeader, g3, 2, 1)
    PlaceIn(dHeader, g9, 3, 1)

    -- Tooltips
    local tooltipBox, tHeader = CreateBox("Tooltips", displayBox, -8)
    local gTooltip = CreateTooltipCheck(tooltipBox, "Show tooltips", tHeader)
    local g5 = CreateCheck(tooltipBox, "Use default tooltip position", "useDefaultTooltipAnchor", tHeader)
    local g6 = CreateCheck(tooltipBox, "Use tiny tooltips", "tinyTooltips", tHeader)
    local g7 = CreateCheck(tooltipBox, "Hold ALT for full tooltips", "altFullTooltips", tHeader)
    local g8 = CreateCheck(tooltipBox, "Block other addon info in tooltips", "cleanTooltips", tHeader)
    PlaceIn(tHeader, gTooltip, 1, 1)
    PlaceIn(tHeader, g5, 2, 1)
    PlaceIn(tHeader, g6, 3, 1)
    PlaceIn(tHeader, g7, 1, 2)
    PlaceIn(tHeader, g8, 2, 2)

    -- Mount speed (only shown when relevant mount gear is detected)
    local mountBox, mtHeader = CreateBox("Mount speed", tooltipBox, -8)
    local g10 = CreateCheck(mountBox, "Use mount-speed manager", "useMountSpeedManager", mtHeader)
    local g11 = CreateCheck(mountBox, "Swap mount-speed trinkets", "mountSpeedTrinketsEnabled", mtHeader)
    local g12 = CreateCheck(mountBox, "Swap mount-speed two-handers", "mountSpeedWeaponsEnabled", mtHeader)
    g12:Hide()
    PlaceIn(mtHeader, g10, 1, 1)
    PlaceIn(mtHeader, g11, 2, 1)
    PlaceIn(mtHeader, g12, 3, 1)

    -- What's new pop-up (account-wide setting)
    local gWhatsNew = CreateFrame("CheckButton", nil, generalBox, "InterfaceOptionsCheckButtonTemplate")
    gWhatsNew.Text:SetFontObject("GameFontHighlight")
    gWhatsNew.Text:SetText("Show what's new after updates")
    PlaceCheck(gWhatsNew, 3, 1)
    gWhatsNew:SetChecked(ATS:IsWhatsNewEnabled())
    gWhatsNew:SetScript("OnClick", function(self) ATS:SetWhatsNewEnabled(self:GetChecked()) end)
    gWhatsNew:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Show what's new after updates")
        GameTooltip:AddLine("Shows a short summary of the changes once per account after the addon updates. This setting applies to all your characters.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    gWhatsNew:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- What's new button, on the title line at the right
    local whatsNewBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    whatsNewBtn:SetSize(110, 22)
    whatsNewBtn:SetPoint("RIGHT", panel, "TOPRIGHT", -16, -32)
    whatsNewBtn:SetText("What's new")
    whatsNewBtn:SetScript("OnClick", function() ATS:ShowWhatsNew() end)

    -- Keybinds settings box
    local keybindBox, kHeader = CreateBox("Keybinds", mountBox, -8)
    local gKeys = CreateCheck(keybindBox, "Show keybinds on slots", "showKeybinds", kHeader)
    gKeys:ClearAllPoints()
    gKeys:SetPoint("TOPLEFT", kHeader, "BOTTOMLEFT", gColLeftX, gRowY)

    local kb13Label = keybindBox:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    kb13Label:SetPoint("TOPLEFT", kHeader, "BOTTOMLEFT", gColLeftX + 4, gRowY - 28 - 6)
    kb13Label:SetText("Slot 13 keybind")
    local kb13 = ATS:CreateKeybindCaptureButton(keybindBox, 13)
    kb13:SetPoint("LEFT", kb13Label, "LEFT", 120, 0)
    local kb14Label = keybindBox:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    kb14Label:SetPoint("TOPLEFT", kHeader, "BOTTOMLEFT", gColLeftX + 4, gRowY - 2 * 28 - 6)
    kb14Label:SetText("Slot 14 keybind")
    local kb14 = ATS:CreateKeybindCaptureButton(keybindBox, 14)
    kb14:SetPoint("LEFT", kb14Label, "LEFT", 120, 0)

    local kbHint = keybindBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    kbHint:SetPoint("LEFT", kb13, "RIGHT", 12, 0)
    kbHint:SetPoint("RIGHT", keybindBox, "RIGHT", -16, 0)
    kbHint:SetJustifyH("LEFT")
    kbHint:SetText("Click, then press a key. Escape cancels, right-click clears.")
    local kbHint2 = keybindBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    kbHint2:SetPoint("LEFT", kb14, "RIGHT", 12, 0)
    kbHint2:SetPoint("RIGHT", keybindBox, "RIGHT", -16, 0)
    kbHint2:SetJustifyH("LEFT")
    kbHint2:SetText("Also under AddOns in the game's Key Bindings menu.")

    -- menu-only-out-of-combat moved to Menu settings below

    -- Special trinkets settings box; hidden when no supported special trinkets are detected/configured.
    local specialBox, sHeader = CreateBox("Special trinkets", keybindBox, -16)
    local specialRows = {}

    local function CreateSpecialTrinketRow(index)
        local row = {}
        row.name = specialBox:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        row.name:SetPoint("TOPLEFT", sHeader, "BOTTOMLEFT", 16, -12 - (index - 1) * 34)
        row.name:SetWidth(280)
        row.name:SetJustifyH("LEFT")

        row.drop = CreateFrame("Frame", "ATSSpecialTrinketModeDropdown" .. index, specialBox, "UIDropDownMenuTemplate")
        row.drop:SetPoint("LEFT", row.name, "RIGHT", 10, -4)
        UIDropDownMenu_SetWidth(row.drop, 260)

        local function RefreshDropdown()
            if not row.itemID then return end
            local mode = ATS.GetSpecialTrinketMode and ATS:GetSpecialTrinketMode(row.itemID)
            UIDropDownMenu_SetSelectedValue(row.drop, mode)
            if ATS.GetSpecialTrinketModeLabel then
                UIDropDownMenu_SetText(row.drop, ATS:GetSpecialTrinketModeLabel(row.itemID, mode))
            else
                UIDropDownMenu_SetText(row.drop, tostring(mode or ""))
            end
        end

        row.refresh = RefreshDropdown
        UIDropDownMenu_Initialize(row.drop, function(self, level)
            if not row.itemID or not ATS.GetSpecialTrinketModeOrder then return end
            local order = ATS:GetSpecialTrinketModeOrder(row.itemID) or {}
            local mode = ATS.GetSpecialTrinketMode and ATS:GetSpecialTrinketMode(row.itemID)
            for _, value in ipairs(order) do
                local info = UIDropDownMenu_CreateInfo()
                info.text = ATS.GetSpecialTrinketModeLabel and ATS:GetSpecialTrinketModeLabel(row.itemID, value) or tostring(value)
                info.value = value
                info.func = function()
                    if ATS.SetSpecialTrinketMode then
                        ATS:SetSpecialTrinketMode(row.itemID, value)
                    end
                    RefreshDropdown()
                end
                info.checked = mode == value
                UIDropDownMenu_AddButton(info)
            end
        end)

        return row
    end

    local function RefreshSpecialTrinketOptions()
        local ids = {}
        if ATS.GetDetectedSpecialTrinketIDs then
            ids = ATS:GetDetectedSpecialTrinketIDs() or {}
        end

        for _, row in ipairs(specialRows) do
            row.itemID = nil
            row.name:Hide()
            row.drop:Hide()
        end

        if #ids == 0 then
            specialBox:Hide()
            specialBox:SetHeight(1)
            return 0
        end

        specialBox:Show()
        for i, itemID in ipairs(ids) do
            local row = specialRows[i]
            if not row then
                row = CreateSpecialTrinketRow(i)
                specialRows[i] = row
            end
            row.itemID = itemID
            row.name:SetText(ATS.GetSpecialTrinketDisplayName and ATS:GetSpecialTrinketDisplayName(itemID) or ("item:" .. tostring(itemID)))
            row.name:Show()
            row.drop:Show()
            row.refresh()
        end

        specialBox:SetHeight(52 + (#ids * 34))
        return #ids
    end

    local LayoutOptions

    function ATS:RefreshSpecialTrinketOptions()
        if not panel:IsShown() then return end
        if LayoutOptions then
            LayoutOptions()
        else
            RefreshSpecialTrinketOptions()
        end
    end

    -- Menu settings box
    local menuBox, mHeader = CreateBox("Menu settings", specialBox, -16)
    -- First line: Show menu only when out of combat
    local menuOOC = CreateCheck(menuBox, "Show menu only when out of combat", "menuOnlyOutOfCombat", mHeader)
    menuOOC:ClearAllPoints()
    menuOOC:SetPoint("TOPLEFT", mHeader, "BOTTOMLEFT", 16, -8)

    -- Sorting dropdown (second line, next to position)
    local sortLabel = menuBox:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    sortLabel:SetText("Sort by")
    local sortDrop = CreateFrame("Frame", "ATSSortDropdown", menuBox, "UIDropDownMenuTemplate")
    local sortModes = { QUEUED_FIRST = "Queued first", ALPHA = "Name", ILEVEL = "Item level" }
    UIDropDownMenu_SetWidth(sortDrop, 130)
    UIDropDownMenu_Initialize(sortDrop, function(self, level)
        for value, text in pairs(sortModes) do
            local info = UIDropDownMenu_CreateInfo()
            info.text, info.value = text, value
            info.func = function()
                db.menuSortMode = value
                UIDropDownMenu_SetSelectedValue(sortDrop, value)
                if ATS.menu and ATS.menu:IsShown() and ATS.menu.anchor then
                    ATS:ShowMenu(ATS.menu.anchor)
                end
            end
            info.checked = db.menuSortMode == value
            UIDropDownMenu_AddButton(info)
        end
    end)
    UIDropDownMenu_SetSelectedValue(sortDrop, db.menuSortMode)

    -- Second line (more space): position + sort by
    local posLabel = menuBox:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    posLabel:SetPoint("TOPLEFT", mHeader, "BOTTOMLEFT", 16, -50)
    posLabel:SetText("Show menu on")

    local drop = CreateFrame("Frame", "ATSMenuPosDropdown", menuBox, "UIDropDownMenuTemplate")
    drop:SetPoint("LEFT", posLabel, "RIGHT", -10, -4)
    -- Place sort controls to the right of position dropdown
    sortLabel:ClearAllPoints(); sortLabel:SetPoint("LEFT", drop, "RIGHT", 24, 0)
    sortDrop:ClearAllPoints(); sortDrop:SetPoint("LEFT", sortLabel, "RIGHT", -10, -4)
    local positions = {TOP="Top", BOTTOM="Bottom", LEFT="Left", RIGHT="Right"}
    UIDropDownMenu_SetWidth(drop, 100)
    UIDropDownMenu_Initialize(drop, function(self, level)
        for value, text in pairs(positions) do
            local info = UIDropDownMenu_CreateInfo()
            info.text, info.value = text, value
            info.func = function()
                db.menuPosition = value
                UIDropDownMenu_SetSelectedValue(drop, value)
                if ATS.menu and ATS.menu:IsShown() and ATS.menu.anchor then
                    ATS:ShowMenu(ATS.menu.anchor)
                end
            end
            info.checked = db.menuPosition == value
            UIDropDownMenu_AddButton(info)
        end
    end)
    UIDropDownMenu_SetSelectedValue(drop, db.menuPosition)

    -- (wrap direction will be a toggle button next to Wrap at)

    local wrapSlider = CreateSlider("ATSWrapSlider", menuBox)
    wrapSlider:SetPoint("TOPLEFT", posLabel, "BOTTOMLEFT", 15, -40)
    wrapSlider:SetMinMaxValues(1, 30)
    wrapSlider:SetValueStep(1)
    wrapSlider:SetObeyStepOnDrag(true)
    wrapSlider:SetWidth(200)
    wrapSlider:SetValue(db.wrapAt)
    ATSWrapSliderLow:SetText("1")
    ATSWrapSliderHigh:SetText("30")
    StyleSlider(wrapSlider, "Wrap at", 1, 30, 1)
    wrapSlider:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)
        db.wrapAt = value
        if ATS.menu and ATS.menu:IsShown() and ATS.menu.anchor then
            ATS:ShowMenu(ATS.menu.anchor)
        end
    end)

    -- Wrap direction toggle button (third line, near Wrap at)
    local wrapDirBtn = CreateFrame("Button", "ATSWrapDirButton", menuBox, "UIPanelButtonTemplate")
    local function UpdateWrapDirButtonText()
        if db.wrapDirection == "HORIZONTAL" then
            wrapDirBtn:SetText("Vertical")
        else
            wrapDirBtn:SetText("Horizontal")
        end
    end
    UpdateWrapDirButtonText()
    wrapDirBtn:SetPoint("LEFT", wrapSlider, "RIGHT", 60, 0)
    wrapDirBtn:SetWidth(100)
    wrapDirBtn:SetScript("OnClick", function()
        db.wrapDirection = (db.wrapDirection == "HORIZONTAL") and "VERTICAL" or "HORIZONTAL"
        UpdateWrapDirButtonText()
        if ATS.menu and ATS.menu:IsShown() and ATS.menu.anchor then
            ATS:ShowMenu(ATS.menu.anchor)
        end
    end)

    -- Queue font size (third line, next to Wrap At)
    local qSlider = CreateSlider("ATSQueueNumSizeSlider", menuBox)
    qSlider:SetPoint("LEFT", wrapDirBtn, "RIGHT", 60, 0)
    qSlider:SetMinMaxValues(8, 24)
    qSlider:SetValueStep(1)
    qSlider:SetObeyStepOnDrag(true)
    qSlider:SetWidth(200)
    qSlider:SetValue(db.queueNumberSize or 12)
    _G[qSlider:GetName() .. "Low"]:SetText("8")
    _G[qSlider:GetName() .. "High"]:SetText("24")
    StyleSlider(qSlider, "Queue font size", 8, 24, 1)
    qSlider:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)
        db.queueNumberSize = value
        ATS:ApplyMenuQueueFont()
    end)

    -- Colour settings box
    local colorBox, cHeader = CreateBox("Colour settings", menuBox, -16)

    local function CreateColorOption(parent, label, key, anchor, offsetY)
        local swatch = CreateFrame("Button", nil, parent)
        swatch:SetSize(16, 16)
        swatch:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, offsetY or -8)
        swatch.tex = swatch:CreateTexture(nil, "BACKGROUND")
        swatch.tex:SetAllPoints(true)
        swatch.tex:SetTexture("Interface/ChatFrame/ChatFrameColorSwatch")

        local text = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        text:SetPoint("LEFT", swatch, "RIGHT", 4, 0)
        text:SetText(label)

        local function Update()
            local c = db.colors[key]
            swatch.tex:SetVertexColor(c.r, c.g, c.b)
        end

        swatch:SetScript("OnClick", function()
            local c = db.colors[key]
            local function apply(r, g, b)
                c.r, c.g, c.b = r, g, b
                Update()
                ATS:ApplyColorSettings()
                ATS:UpdateReadyAlerts()
                if ATS.UpdateButtons then ATS:UpdateButtons() end
            end
            local function onChange()
                apply(ColorPickerFrame:GetColorRGB())
            end
            local function onCancel(prev)
                prev = prev or ColorPickerFrame.previousValues
                if type(prev) == "table" then
                    apply(prev.r or prev[1], prev.g or prev[2], prev.b or prev[3])
                end
            end

            if ColorPickerFrame.SetupColorPickerAndShow then
                -- Modern API (Retail 10.2.5+, newer Classic clients)
                ColorPickerFrame:SetupColorPickerAndShow({
                    r = c.r, g = c.g, b = c.b,
                    hasOpacity = false,
                    swatchFunc = onChange,
                    cancelFunc = onCancel,
                })
            else
                -- Legacy API
                ColorPickerFrame:Hide()
                ColorPickerFrame.func = onChange
                ColorPickerFrame.swatchFunc = onChange
                ColorPickerFrame.cancelFunc = onCancel
                ColorPickerFrame.opacityFunc = nil
                ColorPickerFrame.hasOpacity = false
                ColorPickerFrame.previousValues = { c.r, c.g, c.b }
                ColorPickerFrame:SetColorRGB(c.r, c.g, c.b)
                ShowUIPanel(ColorPickerFrame)
            end
            -- Keep the picker above the options window (both use DIALOG strata)
            ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")
            ColorPickerFrame:Raise()
        end)

        Update()
        return swatch
    end

    -- Keybind text colour, on the same line as "Show keybinds on slots"
    local keybindColor = CreateColorOption(keybindBox, "Keybind colour", "keybind", kHeader)
    keybindColor:ClearAllPoints()
    keybindColor:SetPoint("LEFT", gKeys, "LEFT", gColRightX - gColLeftX + 6, 0)

    local alertBox, aHeader = CreateBox("Trinket ready alerts", colorBox, -12)
    local macroCheck = CreateCheck(alertBox, "Glow on /use 13 or /use 14 macros", "macroReadyGlowEnabled", aHeader)
    macroCheck:ClearAllPoints()
    macroCheck:SetPoint("TOPLEFT", aHeader, "BOTTOMLEFT", 0, -8)
    local macroColor = CreateColorOption(alertBox, "Both ready", "macroReadyGlow", aHeader, -16)
    macroColor:ClearAllPoints()
    macroColor:SetPoint("TOPLEFT", aHeader, "BOTTOMLEFT", 580, -52)
    local macroColor13 = CreateColorOption(alertBox, "Slot 13 ready", "macroReadyGlow13", aHeader, -52)
    macroColor13:ClearAllPoints()
    macroColor13:SetPoint("TOPLEFT", aHeader, "BOTTOMLEFT", 280, -52)
    local macroColor14 = CreateColorOption(alertBox, "Slot 14 ready", "macroReadyGlow14", aHeader, -52)
    macroColor14:ClearAllPoints()
    macroColor14:SetPoint("TOPLEFT", aHeader, "BOTTOMLEFT", 430, -52)
    local glowWidth = CreateSlider("ATSMacroReadyGlowWidth", alertBox)
    glowWidth:SetPoint("TOPLEFT", macroCheck, "BOTTOMLEFT", 21, -24)
    glowWidth:SetWidth(200)
    glowWidth:SetMinMaxValues(1, 10)
    glowWidth:SetValueStep(1)
    glowWidth:SetObeyStepOnDrag(true)
    glowWidth:SetValue(db.macroReadyGlowWidth)
    _G[glowWidth:GetName() .. "Low"]:SetText("1 px")
    _G[glowWidth:GetName() .. "High"]:SetText("10 px")
    StyleSlider(glowWidth, "Glow border width (px)", 1, 10, 1)
    glowWidth:SetScript("OnValueChanged", function(self, value)
        db.macroReadyGlowWidth = math.max(1, math.min(10, math.floor(value + 0.5)))
        ATS:UpdateReadyAlerts()
    end)
    local styleLabel = alertBox:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    styleLabel:SetPoint("TOPLEFT", glowWidth, "BOTTOMLEFT", 0, -34)
    styleLabel:SetText("Glow style")
    local styleDrop = CreateFrame("Frame", "ATSMacroReadyGlowStyleDropdown", alertBox, "UIDropDownMenuTemplate")
    styleDrop:SetPoint("LEFT", styleLabel, "RIGHT", 0, -4)
    UIDropDownMenu_SetWidth(styleDrop, 140)
    local styles = {{value = "MOVING", text = "Moving"}, {value = "STEADY", text = "Steady"}}
    UIDropDownMenu_Initialize(styleDrop, function()
        for _, style in ipairs(styles) do
            local value, label = style.value, style.text
            local info = UIDropDownMenu_CreateInfo()
            info.text, info.value = label, value
            info.checked = db.macroReadyGlowStyle == value
            info.func = function()
                db.macroReadyGlowStyle = value
                UIDropDownMenu_SetSelectedValue(styleDrop, value)
                ATS:UpdateReadyAlerts()
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    UIDropDownMenu_SetSelectedValue(styleDrop, db.macroReadyGlowStyle)
    local soundCheck = CreateCheck(alertBox, "Play sound when a trinket becomes ready", "readySoundEnabled", glowWidth)
    soundCheck:ClearAllPoints()
    soundCheck:SetPoint("TOPLEFT", styleLabel, "BOTTOMLEFT", -8, -20)
    local soundDrop = CreateFrame("Frame", "ATSReadySoundDropdown", alertBox, "UIDropDownMenuTemplate")
    soundDrop:SetPoint("TOPLEFT", soundCheck, "BOTTOMLEFT", -16, -8)
    UIDropDownMenu_SetWidth(soundDrop, 110)
    UIDropDownMenu_Initialize(soundDrop, function()
        for _, name in ipairs(ATS.readySounds) do
            local info = UIDropDownMenu_CreateInfo()
            info.text, info.value = name, name
            info.checked = db.readySound == name
            info.func = function()
                db.readySound = name
                UIDropDownMenu_SetSelectedValue(soundDrop, name)
                ATS:PlayReadySound()
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    UIDropDownMenu_SetSelectedValue(soundDrop, db.readySound)
    local preview = CreateFrame("Button", nil, alertBox, "UIPanelButtonTemplate")
    preview:SetSize(80, 22)
    preview:SetPoint("LEFT", soundDrop, "RIGHT", 8, 0)
    preview:SetText("Preview")
    preview:SetScript("OnClick", function() ATS:PlayReadySound() end)
    local volume = CreateSlider("ATSReadySoundVolume", alertBox)
    volume:SetPoint("LEFT", preview, "RIGHT", 60, 0)
    volume:SetWidth(180)
    volume:SetMinMaxValues(10, 100)
    volume:SetValueStep(10)
    volume:SetObeyStepOnDrag(true)
    volume:SetValue(db.readySoundVolume)
    _G[volume:GetName() .. "Low"]:SetText("10%")
    _G[volume:GetName() .. "High"]:SetText("100%")
    StyleSlider(volume, "Alert volume (%)", 10, 100, 10)
    volume:SetScript("OnValueChanged", function(self, value)
        db.readySoundVolume = math.floor(value / 10 + 0.5) * 10
    end)
    local soundNote = alertBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    soundNote:SetPoint("TOPLEFT", soundDrop, "BOTTOMLEFT", 16, -20)
    soundNote:SetText("Uses WoW master volume. Alerts once per cooldown; ignores the global cooldown.")
    alertBox:SetHeight(304)

    -- Three columns on first row
    local c1 = CreateColorOption(colorBox, "Slot 13", "slot13", cHeader, -8)
    c1:ClearAllPoints(); c1:SetPoint("TOPLEFT", cHeader, "BOTTOMLEFT", 16, -8)
    local c2 = CreateColorOption(colorBox, "Slot 14", "slot14", cHeader, -8)
    c2:ClearAllPoints(); c2:SetPoint("TOPLEFT", cHeader, "BOTTOMLEFT", 180, -8)
    local c3 = CreateColorOption(colorBox, "Pending swap", "glow", cHeader, -8)
    c3:ClearAllPoints(); c3:SetPoint("TOPLEFT", cHeader, "BOTTOMLEFT", 344, -8)
    -- Place fourth swatch on the same first row (4 columns)
    local c4 = CreateColorOption(colorBox, "Manual", "manualBadge", cHeader, -8)
    c4:ClearAllPoints(); c4:SetPoint("TOPLEFT", cHeader, "BOTTOMLEFT", 508, -8)
    local c5 = CreateColorOption(colorBox, "Ready glow", "readyGlow", cHeader, -48)
    c5:ClearAllPoints(); c5:SetPoint("TOPLEFT", cHeader, "BOTTOMLEFT", 16, -48)
    local c6 = CreateColorOption(colorBox, "Speed off", "speedBadge", cHeader, -48)
    c6:ClearAllPoints(); c6:SetPoint("TOPLEFT", cHeader, "BOTTOMLEFT", 180, -48)

    -- Keep each slider's value box in sync; done now that all OnValueChanged handlers are set
    for _, slider in ipairs(styledSliders) do
        slider:HookScript("OnValueChanged", function(self, v) self.atsShowValue(v) end)
        slider.atsShowValue(slider:GetValue())
    end

    -- Spacer below colour box to guarantee visual padding to the window edge
    local bottomSpacer = CreateFrame("Frame", nil, panel)
    bottomSpacer:SetPoint("TOPLEFT", alertBox, "BOTTOMLEFT", 0, -16)
    bottomSpacer:SetPoint("RIGHT", panel, -16, 0)
    bottomSpacer:SetHeight(16)

    -- Size boxes when shown to avoid anchoring parents to children
    panel:SetScript("OnShow", function()
        ATS:RefreshOptionCheckboxes()
        LayoutOptions = function()
            -- Compute bottom of General box: lowest checkbox
            local function lowestBottom(...)
                local bottom
                for i = 1, select("#", ...) do
                    local obj = select(i, ...)
                    local b = obj and obj.GetBottom and obj:GetBottom() or nil
                    if b and (not bottom or b < bottom) then
                        bottom = b
                    end
                end
                return bottom
            end
            local showMount = ATS:HasRelevantMountGear()
            local showWeapons = showMount and ATS.HasForeverSpeedWeapons and ATS:HasForeverSpeedWeapons() or false
            g12:SetShown(showWeapons)
            local function FitBox(box, header, ...)
                local bottom = lowestBottom(...) or (header:GetBottom() - 40)
                box:SetHeight(box:GetTop() - bottom + 8)
            end
            FitBox(generalBox, gHeader, g1, g4, gWhatsNew)
            FitBox(displayBox, dHeader, g2, g3, g9)
            FitBox(tooltipBox, tHeader, gTooltip, g5, g6, g7, g8)

            -- Mount speed section: hidden (and skipped) without relevant gear
            keybindBox:ClearAllPoints()
            if showMount then
                mountBox:Show()
                FitBox(mountBox, mtHeader, g10, g11, showWeapons and g12)
                keybindBox:SetPoint("TOPLEFT", mountBox, "BOTTOMLEFT", 0, -8)
            else
                mountBox:Hide()
                mountBox:SetHeight(1)
                keybindBox:SetPoint("TOPLEFT", tooltipBox, "BOTTOMLEFT", 0, -8)
            end
            keybindBox:SetPoint("RIGHT", panel, -16, 0)

            local kBottom = lowestBottom(gKeys, kb13, kb14) or (kHeader:GetBottom() - 90)
            keybindBox:SetHeight(keybindBox:GetTop() - kBottom + 16)

            local specialCount = RefreshSpecialTrinketOptions()
            menuBox:ClearAllPoints()
            if specialCount > 0 then
                menuBox:SetPoint("TOPLEFT", specialBox, "BOTTOMLEFT", 0, -16)
            else
                menuBox:SetPoint("TOPLEFT", keybindBox, "BOTTOMLEFT", 0, -16)
            end
            menuBox:SetPoint("RIGHT", panel, -16, 0)

            -- Wrap dir button uses its static anchor next to wrap slider.

            local mBottom = (wrapSlider.valueBox and wrapSlider.valueBox:GetBottom()) or wrapSlider:GetBottom() or 0
            if drop:GetBottom() and drop:GetBottom() < mBottom then mBottom = drop:GetBottom() end
            if qSlider:GetBottom() and qSlider:GetBottom() < mBottom then mBottom = qSlider:GetBottom() end
            if menuOOC:GetBottom() and menuOOC:GetBottom() < mBottom then mBottom = menuOOC:GetBottom() end
            if sortDrop:GetBottom() and sortDrop:GetBottom() < mBottom then mBottom = sortDrop:GetBottom() end
            if wrapDirBtn:GetBottom() and wrapDirBtn:GetBottom() < mBottom then mBottom = wrapDirBtn:GetBottom() end
            if mBottom == 0 then mBottom = (mHeader:GetBottom() - 60) end
            menuBox:SetHeight(menuBox:GetTop() - mBottom + 40)

            local last = c6 or c5 or c4 or c3
            colorBox:SetHeight(colorBox:GetTop() - last:GetBottom() + 24)
            if panel:GetTop() and bottomSpacer:GetBottom() then
                panel:SetHeight(panel:GetTop() - bottomSpacer:GetBottom() + 8)
            end
        end

        -- Run layout now and once next frame to handle initial sizing
        LayoutOptions()
        if C_Timer and C_Timer.After then
            C_Timer.After(0, function() if panel:IsShown() then LayoutOptions() end end)
        end
    end)

    -- Do not register with Blizzard Settings; we use a standalone window

    -- Also create a standalone in-game window for this panel, so users don't need the game main menu
    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    -- Use the frame the game's own Options window uses; fall back to a plain backdrop.
    local ok, win = pcall(CreateFrame, "Frame", "ATSOptionsFrame", UIParent, "SettingsFrameTemplate")
    local gameStyle = ok and win and win.NineSlice ~= nil
    if not gameStyle then
        win = _G.ATSOptionsFrame or CreateFrame("Frame", "ATSOptionsFrame", UIParent, template)
    end
    win:SetFrameStrata("DIALOG")
    win:SetToplevel(true)
    win:SetSize(820, 640)
    local pos = db.optionsPos or {}
    win:SetPoint(pos.point or "CENTER", UIParent, pos.relativePoint or "CENTER", pos.x or 0, pos.y or 0)
    if gameStyle then
        if win.NineSlice.Text then win.NineSlice.Text:SetText("AutoTrinketSwitcher") end
    elseif win.SetBackdrop then
        win:SetBackdrop({
            bgFile = "Interface/Tooltips/UI-Tooltip-Background",
            edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        win:SetBackdropColor(0,0,0,0.85)
    end
    win:Hide()
    table.insert(UISpecialFrames, "ATSOptionsFrame")

    -- DarkMode darkens the game's own windows but doesn't know ours. When it's loaded,
    -- tint our frame with the colour the user picked for windows ("Frames") in DarkMode.
    local DARKMODE_MODES = { "Dark", "More Dark", "Darker", "More Darker", "Black", "ClassColor", "Custom", "Off" }
    local DARKMODE_VALUES = {
        ["Dark"] = { 0.36, 0.36, 0.36, 1 }, ["More Dark"] = { 0.2, 0.2, 0.2, 1 },
        ["Darker"] = { 0.14, 0.14, 0.14, 1 }, ["More Darker"] = { 0.08, 0.08, 0.08, 1 },
        ["Black"] = { 0, 0, 0, 1 },
    }
    local function GetDarkModeFrameColor()
        local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
        if not (isLoaded and isLoaded("DarkMode")) or type(DMTAB) ~= "table" then return nil end
        local values = type(DMTAB.VALUES) == "table" and DMTAB.VALUES or {}
        local mode = DARKMODE_MODES[tonumber(values.COLORMODEF) or 1]
        local desaturate = true
        local profiles = type(DMTAB.PROFILES) == "table" and DMTAB.PROFILES
        local profile = profiles and profiles[DMTAB.CURRENTPROFILE or "DEFAULT"]
        local opt = profile and profile.ELES and profile.ELES.OPTIONS and profile.ELES.OPTIONS.DESATURATE
        if type(opt) == "table" and opt.ENABLED ~= nil then desaturate = opt.ENABLED and true or false end

        if DARKMODE_VALUES[mode] then
            local c = DARKMODE_VALUES[mode]
            return c[1], c[2], c[3], c[4], desaturate
        elseif mode == "ClassColor" then
            local _, class = UnitClass("player")
            local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
            if c then return c.r, c.g, c.b, 1, desaturate end
        elseif mode == "Custom" then
            local r, g, b, a = DMTAB.CUSTOMFRC_r, DMTAB.CUSTOMFRC_g, DMTAB.CUSTOMFRC_b, DMTAB.CUSTOMFRC_a
            if r and g and b then return r, g, b, a or 1, desaturate end
        end
        return nil -- "Off" or unknown: keep the game's default look
    end

    -- ClassicFrames restyles the game's Options window with global helper functions. Our window
    -- uses the same frame template, so apply the same helpers when ClassicFrames is loaded.
    local classicFramesApplied
    local function ApplyClassicFramesSkin()
        if classicFramesApplied or not gameStyle then return end
        local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
        if not (isLoaded and isLoaded("ClassicFrames")) then return end
        if type(ApplyNineSliceNoPortrait) ~= "function" then return end
        classicFramesApplied = true
        if type(ApplyCloseButton) == "function" and win.ClosePanelButton then
            pcall(ApplyCloseButton, win.ClosePanelButton)
        end
        if type(ApplyTitleBg) == "function" then pcall(ApplyTitleBg, win, true) end
        pcall(ApplyNineSliceNoPortrait, win)
    end

    local function ApplyDarkModeTint()
        if not (gameStyle and win.NineSlice and win.NineSlice.GetRegions) then return end
        local r, g, b, a, desaturate = GetDarkModeFrameColor()
        if not r then return end
        local regions = { win.NineSlice:GetRegions() }
        if win.TitleBg then regions[#regions + 1] = win.TitleBg end -- added by ClassicFrames
        for _, region in ipairs(regions) do
            if region.IsObjectType and region:IsObjectType("Texture") then
                if region.SetDesaturated then region:SetDesaturated(desaturate) end
                region:SetVertexColor(r, g, b, a)
            end
        end
    end

    win:SetScript("OnShow", function()
        if ATS and ATS.menu and ATS.menu:IsShown() then ATS.menu:Hide() end
        ApplyClassicFramesSkin()
        ApplyDarkModeTint()
    end)

    -- Make the window movable
    win:EnableMouse(true)
    win:SetMovable(true)
    win:SetClampedToScreen(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if ATS.SaveFramePosition then ATS:SaveFramePosition(self, "optionsPos") end
    end)

    -- Close buttons: red X (from the template, or our own) and a Close button like the game's
    if not (gameStyle and win.ClosePanelButton) then
        local close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", 2, 2)
    end
    local closeBtn = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    closeBtn:SetSize(96, 22)
    closeBtn:SetPoint("BOTTOMRIGHT", -16, 14)
    closeBtn:SetText(CLOSE or "Close")
    closeBtn:SetScript("OnClick", function() win:Hide() end)

    -- Scroll the options so all settings remain reachable in the window.
    local scroll = CreateFrame("ScrollFrame", "ATSOptionsScrollFrame", win, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -26)
    scroll:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -32, 44)
    -- Darker track behind the scrollbar, like the game's addon settings pages
    local scrollBar = scroll.ScrollBar or _G["ATSOptionsScrollFrameScrollBar"]
    if scrollBar and scrollBar.CreateTexture then
        local track = scrollBar:CreateTexture(nil, "BACKGROUND")
        track:SetAllPoints(scrollBar)
        track:SetColorTexture(0, 0, 0, 0.4)
    end
    panel:SetParent(scroll)
    panel:ClearAllPoints()
    panel:SetWidth(780)
    panel:SetHeight(900)
    scroll:SetScrollChild(panel)
    panel:Hide()

    -- Expose a toggle for the minimap button
    self.optionsWindow = win
    self.optionsPanel = panel
    self.optionCheckboxes = self.optionCheckboxes or {}
    self.optionCheckboxes.autoSwitch = g1
    self.optionCheckboxes.useMountSpeedManager = g10
    self.optionCheckboxes.whatsNew = gWhatsNew
    self.optionCheckboxes.tooltipMode = gTooltip

    if ATS and ATS.UpdateOptionsAutoCheckbox then ATS:UpdateOptionsAutoCheckbox() end
end
