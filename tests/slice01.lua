-- Offline client simulation for the development package, using Lua 5.1.
local name, version, order, sources = ...
local passed = 0

local function test(description, run)
    local ok, problem = pcall(run)
    if not ok then error(description .. " failed: " .. tostring(problem), 0) end
    passed = passed + 1
end

local function client(class, options)
    options = options or {}
    local sim = { class = class, messages = {}, frames = {}, reads = 0,
        registrations = 0, fontScale = 1, width = 1280, height = 720 }
    local env = {
        math = math, type = type, pairs = pairs, string = string,
        SLASH_WOOTYLOCKPICKING1 = options.legacy and "/wlp" or nil,
        hash_SlashCmdList = {}, hash_ChatTypeInfoList = {},
        UIParent = {}, GameTooltip = {}, C_AddOns = {},
    }
    env._G = env
    sim.env = env
    function env.UIParent:GetWidth() return sim.width end
    function env.UIParent:GetHeight() return sim.height end
    function env.GameTooltip:SetOwner(owner) self.owner = owner end
    function env.GameTooltip:IsOwned(owner) return self.owner == owner end
    function env.GameTooltip:SetText(text) self.text = text end
    function env.GameTooltip:Show() self.visible = true end
    function env.GameTooltip:Hide() self.visible = false end

    local methods = {}
    local function widget(parent)
        return setmetatable({ parent = parent, scripts = {}, events = {}, shown = true,
            points = {}, textures = {}, labels = {} }, { __index = methods })
    end
    function methods:SetPoint(point, ...)
        self.points[point] = {...}
    end
    function methods:SetSize(w, h) self.width, self.height = w, h end
    function methods:SetHeight(h) self.height = h end
    function methods:SetClampedToScreen(state) self.clamped = state end
    function methods:SetScale(scale) self.scale = scale end
    function methods:SetScript(key, fn) self.scripts[key] = fn end
    function methods:RegisterEvent(key) self.events[key] = true end
    function methods:UnregisterEvent(key) self.events[key] = nil end
    function methods:Show() self.shown = true end
    function methods:IsShown() return self.shown end
    function methods:Hide()
        self.shown = false
        if self.button and self.button.scripts.OnHide then
            self.button.scripts.OnHide(self.button)
        end
    end
    function methods:CreateTexture()
        local texture = widget(self)
        table.insert(self.textures, texture)
        return texture
    end
    function methods:SetAllPoints() end
    function methods:SetColorTexture(...) self.color = {...} end
    function methods:CreateFontString(_, _, font)
        local label = widget(self)
        label.font = font
        table.insert(self.labels, label)
        return label
    end
    function methods:SetWordWrap(wrap) self.wrap = wrap end
    function methods:SetTextColor(...) self.color = {...} end
    function methods:SetText(text) self.text = text end
    function methods:GetUnboundedStringWidth()
        local plain = self.text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        return #plain * 7 * sim.fontScale
    end
    function methods:GetStringHeight() return 14 * sim.fontScale end
    function methods:has(text)
        for _, label in ipairs(self.labels) do
            if label.text:find(text, 1, true) then return true end
        end
        return false
    end

    function env.CreateFrame(kind, id, parent)
        assert(id == nil, "unexpected global frame")
        local frame = widget(parent)
        table.insert(sim.frames, frame)
        if kind == "Button" then
            assert(parent == sim.bar and not sim.close)
            sim.close, parent.button = frame, frame
        elseif parent == env.UIParent then
            assert(not sim.bar, "second bar")
            sim.bar = frame
        else
            assert(kind == "Frame" and not sim.login)
            sim.login = frame
        end
        return frame
    end
    function env.UnitClass(unit)
        assert(unit == "player")
        sim.reads = sim.reads + 1
        return "Rogue", sim.class
    end
    function env.issecretvalue(value) return value == options.secret and value ~= nil end
    function env.C_AddOns.GetAddOnMetadata(folder, field)
        assert(folder == name and field == "Version")
        return options.version or version
    end
    function env.GetBuildInfo()
        return options.game or "1.60.1", options.build or "71619", "test date", 16001
    end
    function env.C_AddOns.IsAddOnLoaded(folder)
        assert(folder == "WootyLockpicking")
        return options.legacy or false
    end
    function env.IsSecureCmd(cmd)
        assert(cmd:upper() == "/WLP")
        return options.secure
    end
    function env.print(msg) table.insert(sim.messages, msg) end
    env.SlashCmdList = setmetatable({}, { __newindex = function(t, key, handler)
        sim.registrations = sim.registrations + 1
        rawset(t, key, handler)
    end })

    function sim:event(event)
        for _, frame in ipairs(self.frames) do
            if frame.events[event] then frame.scripts.OnEvent(frame, event) end
        end
    end
    function sim:slash(args)
        assert(env.SLASH_WOOTYLOCKPICKINGV21 == "/wlp")
        env.SlashCmdList.WOOTYLOCKPICKINGV2(args or "")
    end
    function sim:click()
        self.close.scripts.OnClick(self.close, "LeftButton")
    end

    local private = {}
    for _, path in ipairs(order) do
        local chunk = assert(loadstring(sources[path], "@" .. path))
        setfenv(chunk, env)(name, private)
    end
    assert(#sim.frames == 1 and sim.login.events.PLAYER_LOGIN)
    assert(sim.reads == 0 and sim.registrations == 0 and #sim.messages == 0)
    return sim
end

test("01-A one rogue view, real metadata and stable visibility", function()
    local s = client("ROGUE", {version = "9.7.3", game = "1.61.0", build = "12345"})
    s:event("PLAYER_ENTERING_WORLD")
    s:event("PLAYER_LOGIN")
    local bar = s.bar
    assert(bar.shown and bar:has("Rogue") and bar:has("v9.7.3"))
    assert(bar:has("1.61.0") and bar:has("12345") and bar:has("/wlp"))
    assert(bar.width == 504 and bar.height == 68 and bar.clamped)
    s:slash()
    s:event("PLAYER_LOGIN")
    s:event("PLAYER_ENTERING_WORLD")
    s:event("PLAYER_ENTERING_WORLD")
    assert(s.bar == bar and not bar.shown and s.registrations == 1 and s.reads == 1)
    assert(#s.messages == 0 and next(s.login.events) == nil)
end)

for _, class in ipairs({"MAGE", "WARRIOR"}) do
    test("01-B quiet personal login on " .. class, function()
        local s = client(class)
        s:event("PLAYER_LOGIN")
        assert(s.registrations == 1 and not s.bar and #s.messages == 0)
        assert(next(s.login.events) == nil)
        s:slash("open")
        assert(not s.bar and #s.messages == 1)
        s:slash()
        assert(s.bar.shown and s.bar:has("Personal") and not s.bar:has("Rogue"))
        assert(s.bar:has("v" .. version) and s.bar:has("71619"))
        s:slash("close")
        assert(s.bar.shown and #s.messages == 2 and s.messages[2]:find("/wlp"))
        s:click()
        assert(not s.bar.shown)
        s:slash()
        assert(s.bar.shown)
    end)
end

for _, result in ipairs({"ROGUE", "MAGE", "unknown"}) do
    test("01-C limited class retry to " .. result, function()
        local s = client(nil)
        s:event("PLAYER_LOGIN")
        assert(not s.bar and s.login.events.PLAYER_ENTERING_WORLD)
        if result ~= "unknown" then s.class = result end
        s:event("PLAYER_ENTERING_WORLD")
        assert((s.bar ~= nil) == (result == "ROGUE"))
        s.class = "ROGUE"
        s:event("PLAYER_ENTERING_WORLD")
        assert(s.reads == 2 and not next(s.login.events))
        if not s.bar then s:slash() end
        assert(s.bar:has(result == "ROGUE" and "Rogue" or "Personal"))
    end)
end

for _, action in ipairs({"show", "close", "toggle"}) do
    test("01-C late rogue respects prior " .. action, function()
        local s = client(nil)
        s:event("PLAYER_LOGIN")
        s:slash()
        local bar = s.bar
        assert(bar:has("Personal"))
        if action == "close" then s:click() end
        if action == "toggle" then s:slash() end
        s.class = "ROGUE"
        s:event("PLAYER_ENTERING_WORLD")
        assert(bar == s.bar and bar.shown == (action == "show"))
        assert(bar:has("Rogue") and s.registrations == 1)
    end)
end

test("01-D mouse, tooltip, slash and local usage", function()
    local s = client("ROGUE")
    s:event("PLAYER_LOGIN")
    local bar, button, tip = s.bar, s.close, s.env.GameTooltip
    button.scripts.OnEnter(button)
    assert(tip.visible and tip.text:find("/wlp") and button.textures[1].shown)
    button.scripts.OnLeave(button)
    assert(not tip.visible and not button.textures[1].shown)
    button.scripts.OnEnter(button)
    s:click()
    assert(not bar.shown and not tip.visible)
    s:slash("  \t ")
    assert(bar.shown)
    s:slash("anything")
    assert(bar.shown and #s.messages == 1 and s.messages[1]:find("/wlp"))
    for i = 1, 10 do
        s:slash()
        assert(s.bar == bar and bar.shown == (i % 2 == 0))
    end
end)

test("01-D constrain enlarged text and restore normal layout", function()
    local s = client("ROGUE")
    s:event("PLAYER_LOGIN")
    s.fontScale, s.width = 2, 420
    s:event("UI_SCALE_CHANGED")
    assert(s.bar.width * s.bar.scale <= 396.01 and s.bar.height > 68)
    assert(not s.bar:has("to hide or show") and s.bar:has("Lockpicking"))
    s.fontScale, s.width = 1, 1280
    s:event("DISPLAY_SIZE_CHANGED")
    assert(s.bar.scale == 1 and s.bar.width == 504 and s.bar:has("/wlp to hide or show"))
end)

test("01-E rogue to mage to rogue across UI sessions", function()
    for _, token in ipairs({"ROGUE", "MAGE", "ROGUE"}) do
        local s = client(token)
        s:event("PLAYER_LOGIN")
        assert((s.bar ~= nil) == (token == "ROGUE"))
        if not s.bar then s:slash() end
        assert(s.bar:has(token == "ROGUE" and "Rogue" or "Personal"))
        s:click()
    end
end)

for _, key in ipairs({"version", "game", "build"}) do
    test("01-E missing " .. key, function()
        local s = client("ROGUE", {[key] = ""})
        s:event("PLAYER_LOGIN")
        assert(s.bar:has("Version unavailable") == (key == "version"))
        assert(s.bar:has("WoW version unavailable") == (key == "game"))
        assert(s.bar:has("Build unavailable") == (key == "build"))
    end)
end

test("01-E restricted fields use the fallback", function()
    local s = client("ROGUE", {secret = "ROGUE", version = "ROGUE"})
    s:event("PLAYER_LOGIN")
    s:event("PLAYER_ENTERING_WORLD")
    assert(not s.bar)
    s:slash()
    assert(s.bar:has("Personal") and s.bar:has("Version unavailable"))
end)

for _, kind in ipairs({"legacy", "secure", "pending", "imported", "chat", "key"}) do
    test("01-E preserve command owner " .. kind, function()
        local s = client("ROGUE", {[kind] = true})
        local env = s.env
        local function other() error("unexpected command") end
        if kind == "pending" then
            env.SLASH_OTHER1, env.SLASH_OTHER2 = "/foo", "/wLp"
            env.SlashCmdList.OTHER = other
        elseif kind == "imported" then
            env.hash_SlashCmdList["/WLP"] = other
        elseif kind == "chat" then
            env.hash_ChatTypeInfoList["/WLP"] = "OTHER"
        elseif kind == "key" then
            env.SlashCmdList.WOOTYLOCKPICKINGV2 = other
        end
        local before = s.registrations
        s:event("PLAYER_LOGIN")
        s:event("PLAYER_LOGIN")
        assert(s.registrations == before and env.SLASH_WOOTYLOCKPICKINGV21 == nil)
        assert(#s.messages == 1 and s.messages[1]:find("/wlp"))
        assert(s.bar.shown and not s.bar:has("/wlp"))
        if kind == "pending" then assert(env.SlashCmdList.OTHER == other) end
        if kind == "imported" then assert(env.hash_SlashCmdList["/WLP"] == other) end
        if kind == "key" then assert(env.SlashCmdList.WOOTYLOCKPICKINGV2 == other) end
    end)
end

print(string.format("%d offline Lua scenarios passed (%s)", passed, _VERSION))
