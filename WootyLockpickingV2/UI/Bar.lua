local _, addon = ...

local function fill(parent, layer, red, green, blue)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetColorTexture(red, green, blue, 1)
    return texture
end

local function label(parent, font, text, red, green, blue)
    local line = parent:CreateFontString(nil, "OVERLAY", font)
    line:SetWordWrap(false)
    line:SetTextColor(red, green, blue)
    line:SetText(text)
    return line
end

local function closeButton(bar, hint, onClose)
    local close = CreateFrame("Button", nil, bar)
    close:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -3, -2)
    local hover = fill(close, "ARTWORK", 0.29, 0.23, 0.16)
    hover:SetAllPoints()
    hover:Hide()
    local cross = label(close, "GameFontNormalLarge", "×", 0.85, 0.82, 0.78)
    cross:SetPoint("CENTER")
    close:SetScript("OnClick", onClose)
    close:SetScript("OnEnter", function(self)
        hover:Show()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(hint)
        GameTooltip:Show()
    end)

    local function clearHover(self)
        hover:Hide()
        if GameTooltip:IsOwned(self) then
            GameTooltip:Hide()
        end
    end
    close:SetScript("OnLeave", clearHover)
    close:SetScript("OnHide", clearHover)
    return close, cross
end

function addon.CreateBar(version, client, canToggle, onClose)
    local bar = CreateFrame("Frame", nil, UIParent)
    bar:Hide()
    bar:SetPoint("TOP", UIParent, "TOP", 0, -72)
    bar:SetClampedToScreen(true)

    local edge = fill(bar, "BACKGROUND", 0.063, 0.055, 0.063)
    edge:SetAllPoints()
    local body = fill(bar, "BORDER", 0.09, 0.078, 0.09)
    body:SetPoint("TOPLEFT", 1, -1)
    body:SetPoint("BOTTOMRIGHT", -1, 1)
    local header = fill(bar, "ARTWORK", 0.153, 0.137, 0.149)
    header:SetPoint("TOPLEFT", 1, -2)
    header:SetPoint("TOPRIGHT", -1, -2)
    local rule = fill(bar, "OVERLAY", 1, 0.96, 0.41)
    rule:SetPoint("TOPLEFT")
    rule:SetPoint("TOPRIGHT")
    rule:SetHeight(1)

    local title = label(bar, "GameFontNormalLarge", "|cfffff569Wooty|r Lockpicking", 1, 1, 1)
    local release = label(bar, "GameFontHighlightSmall", version, 0.76, 0.73, 0.69)
    local view = label(bar, "GameFontNormal", "", 1, 0.96, 0.41)
    local details = label(bar, "GameFontHighlight", client, 0.96, 0.95, 0.93)
    local hint = label(bar, "GameFontHighlightSmall", "", 0.76, 0.73, 0.69)
    local tooltip = canToggle and "Close   •   /wlp to reopen" or "Close"
    local close, cross = closeButton(bar, tooltip, onClose)

    -- Measure the actual game fonts. Give the close control its own column.
    local function layout()
        local top = math.max(34, title:GetStringHeight() + 10, release:GetStringHeight() + 10,
            cross:GetStringHeight() + 10)
        local bottom = math.max(32, view:GetStringHeight() + 10, details:GetStringHeight() + 10)
        local width = math.min(504, UIParent:GetWidth() - 24)
        local left = 12
        local requiredTop = left + title:GetUnboundedStringWidth() + 8
            + release:GetUnboundedStringWidth() + top + 12
        local requiredBottom = left + view:GetUnboundedStringWidth() + 14
            + details:GetUnboundedStringWidth() + 12

        hint:SetText(canToggle and "/wlp to hide or show" or "")
        if requiredBottom + hint:GetUnboundedStringWidth() + 12 > width then
            hint:SetText(canToggle and "/wlp" or "")
        end
        if requiredBottom + hint:GetUnboundedStringWidth() + 12 > width then
            hint:SetText("")
        end

        local height = top + bottom + 2
        local naturalWidth = math.max(width, requiredTop, requiredBottom)
        bar:SetScale(math.min(1, width / naturalWidth, (UIParent:GetHeight() - 24) / height))
        bar:SetSize(naturalWidth, height)
        header:SetHeight(top)
        close:SetSize(top, top)
        title:SetPoint("LEFT", header, "LEFT", left, 0)
        release:SetPoint("LEFT", title, "RIGHT", 8, 0)
        view:SetPoint("LEFT", bar, "BOTTOMLEFT", left, 1 + bottom / 2)
        details:SetPoint("LEFT", view, "RIGHT", 14, 0)
        hint:SetPoint("RIGHT", bar, "BOTTOMRIGHT", -12, 1 + bottom / 2)
    end

    bar:SetScript("OnEvent", layout)
    bar:RegisterEvent("UI_SCALE_CHANGED")
    bar:RegisterEvent("DISPLAY_SIZE_CHANGED")
    function bar:SetView(name)
        view:SetText(name)
        layout()
    end
    return bar
end
