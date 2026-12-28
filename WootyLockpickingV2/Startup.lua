local addonName, addon = ...
local events = CreateFrame("Frame")
local bar
local rogue = false
local interacted = false
local ownsCommand = false

local function available(value)
    if issecretvalue and issecretvalue(value) then
        return false
    end
    return type(value) == "string" and value:find("%S") ~= nil
end

local function versions()
    local version = C_AddOns.GetAddOnMetadata(addonName, "Version")
    local game, build = GetBuildInfo()
    local addonLabel = available(version) and ("v" .. version) or "Version unavailable"
    local gameLabel = available(game) and ("WoW " .. game) or "WoW version unavailable"
    local buildLabel = available(build) and ("Build " .. build) or "Build unavailable"
    return addonLabel, gameLabel .. "   " .. buildLabel
end

local function close()
    interacted = true
    bar:Hide()
end

local function show()
    if not bar then
        local version, client = versions()
        bar = addon.CreateBar(version, client, ownsCommand, close)
    end
    bar:SetView(rogue and "Rogue" or "Personal")
    bar:Show()
end

local function command(message)
    if message and message:find("%S") then
        print("Wooty Lockpicking   /wlp to hide or show")
        return
    end
    interacted = true
    if bar and bar:IsShown() then
        close()
    else
        show()
    end
end

local function commandTaken()
    if C_AddOns.IsAddOnLoaded("WootyLockpicking") or IsSecureCmd("/WLP") then
        return true
    end
    -- The client indexes commands by uppercase alias after importing them.
    if hash_SlashCmdList["/WLP"] or hash_ChatTypeInfoList["/WLP"]
        or SlashCmdList.WOOTYLOCKPICKINGV2 or SLASH_WOOTYLOCKPICKINGV21 then
        return true
    end

    -- Pending handlers still have their aliases in the numbered globals.
    for key in pairs(SlashCmdList) do
        local index = 1
        local alias = _G["SLASH_" .. key .. index]
        while type(alias) == "string" do
            if alias:upper() == "/WLP" then
                return true
            end
            index = index + 1
            alias = _G["SLASH_" .. key .. index]
        end
    end
    return false
end

local function checkClass()
    local _, token = UnitClass("player")
    if not available(token) then
        return false
    end
    rogue = token == "ROGUE"
    return true
end

local function onLogin(self, event)
    self:UnregisterEvent(event)
    if event == "PLAYER_LOGIN" then
        if commandTaken() then
            print("Wooty Lockpicking V2   /wlp is in use. Disable the other copy or addon and reload.")
        else
            SLASH_WOOTYLOCKPICKINGV21 = "/wlp"
            SlashCmdList.WOOTYLOCKPICKINGV2 = command
            ownsCommand = true
        end
        if not checkClass() then
            self:RegisterEvent("PLAYER_ENTERING_WORLD")
        end
    else
        -- A late class result may change the label, but never undo a close.
        checkClass()
    end

    if rogue then
        if interacted then
            bar:SetView("Rogue")
        else
            show()
        end
    end
end

events:SetScript("OnEvent", onLogin)
events:RegisterEvent("PLAYER_LOGIN")
