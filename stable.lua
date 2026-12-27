local options = ... if type(options) == "table" and options.documentation == true then if not game:IsLoaded() then game.Loaded:Wait() end game:GetService("Players").LocalPlayer:Kick("[ Morbity ] This function in beta, soon release.") return end

local CONFIG = {
    Name = "Morbity", ID = 06102025,
    Version = "v2.0.0", Subscription = "",
    Developer = "onexlib",
    Folder = "Morbity/Hub", VerifyUrl = "https://oxygen.onexlib.workers.dev/api/verify",
    TimeZone = 2,
    KeyFile = "key.txt",
    LegacyFolders = { "flowed.cats", "Wastflow.lol" },
    MenuKey = "KeyCode:RightAlt",
    Style = "Compact",
    IconAssetID = "rbxassetid://104712231706086",
    IconColor = Color3.fromRGB(229, 255, 176),
    BgAssetID = "rbxassetid://120009664416253",
    BgColor = Color3.fromRGB(229, 255, 176),
}
local NonServer = true
local _Icons = { ["Icon"] = CONFIG.IconAssetID }
local TAB_ICONS = {}

local MODULES = {
    [4480809144] = {
        Name = "Granny",
        Releases = {
            { Version = "1.1.1", Source = [==[ return loadstring(__morModule("Granny", "1.1.1"))() ]==] },
        },
    },

    [130878180532794] = {
        Name = "RoChess", TabName = "Assistant",
        Releases = {
            { Version = "1.1.1", Source = [==[ return loadstring(__morModule("RoChess", "1.1.1"))() ]==] },
        },
    },

    [14044547200] = {
        Name = "Untitled Tag Game", TabName = "ESP", Columns = true,
        Releases = {
            { Version = "1.1.1", Source = [==[ return loadstring(__morModule("UntitledTagGame", "1.1.1"))() ]==] },
        },
    },
    --[[ Voice Server ]]    [17588217277] = { Name = "Untitled Tag Game", TabName = "ESP", Columns = true, Releases = {{ Version = "1.1.1", Source = [==[ return loadstring(__morModule("UntitledTagGame", "1.1.1"))() ]==] },},},
        [14044547200] = {
            Name = "Untitled Tag Game", TabName = "ESP", Columns = true,
            Releases = {
                { Version = "1.1.1", Docs = "", Source = [==[ return loadstring(__morModule("UntitledTagGame", "1.1.1"))() ]==] },
            },
        },
    --[[ Infinity Crown ]] 
        [1] = {
            Name = "Untitled Tag Game", TabName = "ESP", Columns = true,
            Releases = {
                { Version = "1.1.1", Docs = "", Source = [==[ return loadstring(__morModule("UntitledTagGame", "1.1.1"))() ]==] },
            },
        },

    [116800853527473] = {
        Name = "Kat Infection", TabName = "Combat",
        Releases = {
            { Version = "1.1.0", Source = [==[ return loadstring(__morModule("KatInfection", "1.1.0"))() ]==] },
        },
    },

    [79393329652220] = {
        Name = "Defusal", TabName = "ESP", NativeUI = true,
        Releases = {
            { Version = "1.2.0", Source = [==[ return loadstring(__morModule("Defusal", "1.2.0"))() ]==] },
        --[[
              Unlock = {                                      -- [тариф] = "ЧЧ:ММ ДД/ММ/ГГГГ" (GMT+2)
                  [0] = "12:00 20/12/2026",                   -- DEVELOPER
                  [3] = "18:00 20/12/2026",                   -- BETA
                  [2] = "12:00 22/12/2026",                   -- LIFETIME
                  [1] = "12:00 25/12/2026",                   -- FREE
              }]]
        },
    },

    [192800] = {
        Name = "Work at pizza place", TabName = "Main",
        Releases = {
            { Version = "1.1.0", Source = [==[ return loadstring(__morModule("WorkAtPizzaPlace", "1.1.0"))() ]==] },
        },
    },

    [132631375778013] = {
        Name = "ZeroLine", TabName = "ESP",
        Releases = {
            { Version = "1.0.1", Source = [==[ return loadstring(__morModule("ZeroLine", "1.0.1"))() ]==] },
        },
    },

    [1240123653] = {
        Name = "Zombie Attack", TabName = "Farm",
        Releases = {
            { Version = "1.1.0", Source = [==[ return loadstring(__morModule("ZombieAttack", "1.1.0"))() ]==] },
        },
    },

    [2629642516] = {
        Name = "Bitcoin Miner", TabName = "",
        Releases = {
            { Version = "1.1.0", Source = [==[ return loadstring(__morModule("BitcoinMiner", "1.1.0"))() ]==] },
        },
    },

    [17887390746] = {
        Name = "Unnamed Shooter", TabName = "ESP",
        Releases = {
            { Version = "1.1.0", Source = [==[ return loadstring(__morModule("UnnamedShooter", "1.1.0"))() ]==] },
        },
    },

    [13822889]={Name='Lumber Tycoon 2',tabname='',NativeUI=true,module={version='1.1.0',source=[==[return loadstring(__morModule("LumberTycoon2","1.1.0"))()]==]},wmodule={version='1.0.0',source=[==[return loadstring(__morWModule("LumberTycoon2","1.0.0"))()]==]}},
}

if type(MODULES) ~= "table" then
    error("Morbity: MODULES table not found", 0)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
    or (function()
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        return Players.LocalPlayer
    end)()

local mouserel = mousemoverel
local loadstr = loadstring
local hasDrawing = Drawing ~= nil and pcall(function()
    return Drawing.new
end) and type(Drawing.new) == "function"
local fs = {
    write = writefile,
    read = readfile,
    isfile = isfile,
    isfolder = isfolder,
    mk = makefolder,
    list = listfiles,
    del = delfile,
}
local fsOk = fs.write and fs.read and fs.isfile and fs.isfolder and fs.mk and fs.list and fs.del and true or false
local genv = (getgenv and getgenv()) or _G

-- NonServer (объявлен выше): true: файлы из #/Morbity, false: сервер
local SERVER = "https://raw.githubusercontent.com/onexlib/Morbity/main"
local URL = {
    Module = SERVER .. "/modules/", -- + name/version
    Library = SERVER .. "/library/latest.lua",
    Esp = SERVER .. "/esp.lua", -- проверь: замени на свою ссылку
}

local function fetch(path, url)
    if NonServer then
        if not (isfile and isfile(path)) then
            error("NonServer: нет локального файла " .. path, 0)
        end
        return readfile(path)
    end
    local ok, body = pcall(game.HttpGet, game, url)
    if not ok or type(body) ~= "string" or body == "" then
        error("не удалось скачать " .. url .. ": " .. tostring(body), 0)
    end
    return body
end

genv.__morModule = function(name, ver)
    local tail = name .. "/" .. ver
    return fetch("#/Morbity/nonObfuscated-modules/" .. tail, URL.Module .. tail)
end
genv.__morWModule = function(name, ver)
    local tail = name .. "/" .. ver
    return fetch("#/Morbity/wmodules/" .. tail, SERVER .. "/wmodules/" .. tail)
end

local OXY = {
    Path = genv.FlowedOxygenPath or "#/Morbity/lib.lua",
    Scale = 0.95,
    GuiName = "v2",
}

if UIS.TouchEnabled and not UIS.KeyboardEnabled then
    local msg = "Morbity\nHub does not support mobile devices\nPC executors only"
    warn("[ Morbity ] " .. msg:gsub("\n", " | "))
    pcall(function()
        LocalPlayer:Kick(msg)
    end)
    return
end

local setId = setthreadidentity or setidentity or set_thread_identity
local getId = getthreadidentity or getidentity or get_thread_identity
local realRequire = require
genv.__flowedRequire = function(m)
    if not (setId and getId) then return realRequire(m) end
    local prev = getId()
    pcall(setId, 2)
    local ok, res = pcall(realRequire, m)
    pcall(setId, prev)
    if not ok then error(res, 0) end
    return res
end
local PLACE_ID = tonumber(genv.FlowedPlaceId) or game.PlaceId

local function safeFileName(s)
    s = tostring(s or "Module"):gsub("[^%w%._%-]+", "_")
    return s ~= "" and s or "Module"
end
local function configPath(moduleName, configName)
    return CONFIG.Folder .. "/" .. tostring(PLACE_ID) .. "/" .. safeFileName(moduleName) .. "/" .. safeFileName(configName or "default") .. ".cfg"
end
local function log(msg)
    print("[ Morbity ] " .. tostring(msg))
end

for _, k in ipairs({ "flowedwtf", "flowedcats", "Morbity" }) do
    if genv[k] and genv[k].Unload then
        pcall(genv[k].Unload)
    end
    genv[k] = nil
end

local conns = {}
local function track(c)
    conns[#conns + 1] = c
    return c
end

local lastErr = {}
local function report(tag, msg, trace)
    msg = tostring(msg)
    local key, now = tag .. "|" .. msg, os.clock()
    if lastErr[key] and now - lastErr[key] < 3 then
        return
    end
    lastErr[key] = now
    warn(("[ Morbity ][%s] %s%s"):format(tag, msg, trace and trace ~= "" and ("\n" .. trace) or ""))
end
local function errHandler(e)
    return { msg = tostring(e), trace = debug.traceback("", 2) }
end
local function try(tag, fn, ...)
    local r = table.pack(xpcall(fn, errHandler, ...))
    if r[1] then
        return true, table.unpack(r, 2, r.n)
    end
    report(tag, r[2].msg, r[2].trace)
    return false, r[2].msg
end
local function guard(tag, fn)
    if type(fn) ~= "function" then
        return fn
    end
    return function(...)
        local r = table.pack(xpcall(fn, errHandler, ...))
        if r[1] then
            return table.unpack(r, 2, r.n)
        end
        report(tag, r[2].msg, r[2].trace)
    end
end

local ACCENT = Color3.fromRGB(125, 142, 64)
local F = {
    esp_enable = false,
    esp_skeleton = true,
    esp_highlight = true,
    esp_box = true,
    esp_team = true,
    esp_names = true,
    esp_dist = true,
    esp_vis_check = false,
    esp_max_dist = 450,
    esp_box_style = 0,
    esp_box_color = ACCENT,
    esp_skel_color = ACCENT,
    esp_text_color = Color3.new(1, 1, 1),
    esp_hl_fill = ACCENT,
    esp_hl_outline = ACCENT,
    aim_enable = false,
    aim_team = true,
    aim_wall = true,
    aim_smooth = 0.35,
    fov_enable = true,
    fov_color = ACCENT,
    fov_size = 120,
    fov_style = 0,
    aim_part = 0,
    aim_type = 0,
    aim_key = "",
    aim_key_type = 2,
    aim_exceptions = {},
    hitbox_enable = false,
    hitbox_size = 10,
    hitbox_part = "HumanoidRootPart",
    hitbox_transp = 1,
    aspect_enable = false,
    aspect_x = 1,
    aspect_y = 1,
    view_fov_enable = false,
    view_fov = 70,
    menu_key = CONFIG.MenuKey,
}
local KEYS, KEYSET = {}, {}
local Controls, Pending = {}, {}
local currentConfigModule = "Global"
local Menu = { open = true, ready = false }

local function reg(key, default)
    if F[key] == nil then
        F[key] = default
    end
    if key:sub(1, 1) ~= "_" and not KEYSET[key] then
        KEYSET[key] = true
        KEYS[#KEYS + 1] = key
    end
end
for k in pairs(F) do
    reg(k)
end

local function bindControl(key, setFn)
    Controls[key] = setFn
    local p = Pending[key]
    if p ~= nil then
        Pending[key] = nil
        pcall(setFn, p)
    end
end

local function enumItem(kind, name)
    local ok, v = pcall(function()
        return Enum[kind][name]
    end)
    return ok and v or nil
end
local function bindDown(s)
    if not s or s == "" then
        return false
    end
    local kind, name = s:match("^(%w+):(%w+)$")
    if kind == "KeyCode" then
        local kc = enumItem("KeyCode", name)
        return kc ~= nil and UIS:IsKeyDown(kc)
    end
    if kind == "UserInputType" then
        local ut = enumItem("UserInputType", name)
        return ut ~= nil and UIS:IsMouseButtonPressed(ut)
    end
    return false
end
local function bindToItem(s)
    if type(s) ~= "string" or s == "" then
        return nil
    end
    local kind, name = s:match("^(%w+):(%w+)$")
    return kind and enumItem(kind, name) or nil
end
local function itemToBind(item)
    if typeof(item) ~= "EnumItem" then
        return ""
    end
    local kind = tostring(item.EnumType)
    if kind ~= "KeyCode" and kind ~= "UserInputType" then
        return ""
    end
    return kind .. ":" .. item.Name
end

local function ensureDirs()
    if not fsOk then
        return false
    end
    for _, p in ipairs({ CONFIG.Folder, CONFIG.Folder .. "/" .. tostring(PLACE_ID) }) do
        local ok, exists = pcall(fs.isfolder, p)
        if ok and not exists then
            pcall(fs.mk, p)
        end
    end
    return true
end
local function copyTree(from, to)
    local okTo, toExists = pcall(fs.isfolder, to)
    if okTo and not toExists then
        pcall(fs.mk, to)
    end
    local ok, items = pcall(fs.list, from)
    if not ok or type(items) ~= "table" then
        return
    end
    for _, p in ipairs(items) do
        local n = p:match("([^/\\]+)$")
        if n then
            local okDir, isDir = pcall(fs.isfolder, p)
            if okDir and isDir then
                copyTree(p, to .. "/" .. n)
            else
                local okFile, exists = pcall(fs.isfile, to .. "/" .. n)
                if okFile and not exists then
                    pcall(function()
                        fs.write(to .. "/" .. n, fs.read(p))
                    end)
                end
            end
        end
    end
end
local function migrateLegacy()
    if not ensureDirs() then
        return
    end
    for _, old in ipairs(CONFIG.LegacyFolders) do
        local from = old .. "/" .. tostring(PLACE_ID)
        local ok, exists = pcall(fs.isfolder, from)
        if ok and exists then
            copyTree(from, CONFIG.Folder .. "/" .. tostring(PLACE_ID))
        end
    end
end

local TIERS = { [0] = "DEVELOPER", [1] = "FREE", [2] = "LIFETIME", [3] = "BETA" }
local Gate = {}

local function trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
local function httpGet(url)
    local ok, body = pcall(game.HttpGet, game, url)
    if ok and type(body) == "string" and body ~= "" then return body end
    if type(request) == "function" then
        local ok2, r = pcall(request, { Url = url, Method = "GET" })
        if ok2 and type(r) == "table" and r.StatusCode == 200 and type(r.Body) == "string" then return r.Body end
    end
end
local function keyPath() return CONFIG.Folder .. "/" .. CONFIG.KeyFile end
local function savedKey()
    if fsOk then
        local ok, e = pcall(fs.isfile, keyPath())
        if ok and e then
            local ok2, r = pcall(fs.read, keyPath())
            if ok2 then return trim(r) end
        end
    end
    return ""
end
local function saveKey(k)
    if fsOk then ensureDirs() pcall(fs.write, keyPath(), k) end
end

local function checkKey(key)
    key = trim(key)
    if key == "" then return false, nil, "Enter a key" end
    if not key:match("^OXYGEN%-%w+%-%x+%-%x+%-%x+%-%x+%-%x+$") then return false, nil, "Invalid key" end
    if CONFIG.VerifyUrl == "" then return false, nil, "VerifyUrl is not configured" end
    if type(gethwid) ~= "function" then return false, nil, "gethwid is unavailable" end
    local okH, hwid = pcall(gethwid)
    if not okH or type(hwid) ~= "string" or hwid == "" then return false, nil, "Cannot read HWID" end
    if type(request) ~= "function" then return false, nil, "executor has no request()" end

    local okR, r = pcall(request, {
        Url = CONFIG.VerifyUrl, Method = "POST", Headers = { ["Content-Type"] = "application/json" },
        Body = HttpService:JSONEncode({ key = key, hwid = hwid, userid = LocalPlayer.UserId }),
    })
    if not (okR and type(r) == "table" and r.StatusCode == 200) then return false, nil, "Server unavailable" end
    local okA, a = pcall(HttpService.JSONDecode, HttpService, r.Body)
    if not (okA and type(a) == "table") then return false, nil, "Bad server response" end
    if a.ok ~= true then return false, nil, tostring(a.error or "Invalid key") end
    local tier = tonumber(a.sub)
    if not (tier and TIERS[tier]) then return false, nil, "Invalid key data" end
    return true, tier
end

local function openKeySystem(Library, opts)
    local saved = ""
    if type(isfile) == "function" and type(readfile) == "function" and opts.SavedKeyPath then
        local okFile, exists = pcall(isfile, opts.SavedKeyPath)
        if okFile and exists then
            local okRead, content = pcall(readfile, opts.SavedKeyPath)
            if okRead and type(content) == "string" then
                saved = content:gsub("^%s+", ""):gsub("%s+$", "")
            end
        end
    end

    if saved ~= "" and type(opts.ValidateSavedKey) == "function" then
        local ok, validOrData = pcall(opts.ValidateSavedKey, saved)
        if ok and validOrData then
            if type(opts.OnSuccess) == "function" then
                opts.OnSuccess(saved, validOrData)
            end
            return
        end
    end

    return Library:CreateKeyWindow(opts)
end--437



local function runKeyGate(lib)
	local result, busy, ui
	local saved = savedKey()

	ui = lib:CreateKeyWindow({
		SavedKeyPath = keyPath(), -- или "Oxygen/key.txt", если хранишь ключ там
		Default = saved,
		ValidateSavedKey = function(key)
			local ok, tier = checkKey(key)
			if ok and tier then
				return true, { tier = tier }
			end
			return false
		end,
		OnSuccess = function(key, metadata)
			result = { tier = metadata and metadata.tier or 1, key = key }
		end,
		OnCheck = function(key)
			if busy then return end
			busy = true
			ui:SetBusy(true)
			ui:SetStatus("checking...", "info")
			local ok, tier, msg = checkKey(key)
			busy = false
			ui:SetBusy(false)
			if ok then
				saveKey(trim(key))
				ui:SetStatus("valid (" .. TIERS[tier] .. ")", "ok")
				task.wait(0.4)
				result = { tier = tier, key = trim(key) }
			else
				ui:SetStatus(msg, "error")
			end
		end,
		OnFree = function() result = { tier = 1 } end,
	})

	if ui and ui.AlreadyAuthorized and result then
		return result
	end

	Gate.ui = ui
	if saved ~= "" and ui and ui.Submit then ui:Submit() end
	repeat task.wait(0.1) until result or Gate.cancel
	pcall(ui.Destroy, ui)
	Gate.ui = nil
	return result
end


local function daysFromCivil(y, m, d)
    if m <= 2 then y -= 1 end
    local era = (y >= 0 and y or y - 399) // 400
    local yoe = y - era * 400
    local doy = (153 * (m > 2 and m - 3 or m + 9) + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468
end
local function parseStamp(s)
    local H, M, d, mo, y = tostring(s):match("^(%d+):(%d+)%s+(%d+)/(%d+)/(%d+)$")
    if not H then return nil end
    return daysFromCivil(tonumber(y), tonumber(mo), tonumber(d)) * 86400
        + tonumber(H) * 3600 + tonumber(M) * 60 - CONFIG.TimeZone * 3600
end
local function serverNow()
    local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
    return ok and t or os.time()
end
local LEGACY = { LIFETIME = { 0, 2, 3 } }
local function releasesOf(entry)
    if entry.Releases then return entry.Releases end
    if entry.module then return { { Version = entry.module.version, Source = entry.module.source } } end
    local unlock
    if LEGACY[entry.RequiredSubscription] then
        unlock = {}
        for _, t in ipairs(LEGACY[entry.RequiredSubscription]) do unlock[t] = "00:00 01/01/2000" end
    end
    return { { Version = entry.Version, Source = entry.Source, Unlock = unlock } }
end
local function pickRelease(entry, tier)
    local now, best = serverNow(), nil
    for _, r in ipairs(releasesOf(entry)) do
        local ok = true
        if r.Unlock then
            local at = r.Unlock[tier] and parseStamp(r.Unlock[tier])
            ok = at ~= nil and now >= at
        end
        if ok then best = r end -- список от старых к новым: берём последний доступный
    end
    return best
end

local Registry = {}
local function compileModule(pid, tier)
    local entry = MODULES[pid]
    if not entry then return nil end
    local rec = { pid = pid, entry = entry, tier = tier }
    Registry[pid] = rec
    local rel = pickRelease(entry, tier)
    if not rel then rec.err = "no release for " .. TIERS[tier] .. " subscription" return rec end
    rec.version = rel.Version
    if not loadstr then rec.err = "executor has no loadstring" return rec end
    local fn, e = loadstr("local require=__flowedRequire;" .. rel.Source, "=" .. entry.Name)
    if not fn then rec.err = "compile error: " .. tostring(e) report(entry.Name, rec.err) return rec end
    local ok, factory = try(entry.Name, fn)
    if ok and type(factory) == "function" then rec.factory = factory
    else rec.err = ok and "module chunk must return function(ctx)" or tostring(factory) end
    return rec
end

local Win
local Tabs = {}
local OX = { warned = {} }
local SET_OPTIONS = { "SetOptions", "Refresh", "SetValues", "UpdateOptions", "SetItems" }
local SET_TEXT = { "SetText", "Set", "SetName" }

local function warnOnce(k, msg)
    if not OX.warned[k] then
        OX.warned[k] = true
        log(msg)
    end
end

local function callAny(obj, names, ...)
    for _, n in ipairs(names) do
        local f = obj[n]
        if type(f) == "function" and pcall(f, obj, ...) then
            return true, n
        end
    end
    return false
end

local function findMenuGui()
    for _, root in ipairs({ gethui and gethui() or nil, CoreGui, LocalPlayer:FindFirstChildOfClass("PlayerGui") }) do
        local g = root and root:FindFirstChild(OXY.GuiName)
        if g and g:IsA("ScreenGui") then
            return g
        end
    end
    return nil
end

local function isWindowOpened()
    if Win then
        for _, m in ipairs({ "IsWindowOpened", "IsOpen", "IsVisible", "GetVisible" }) do
            local f = Win[m]
            if type(f) == "function" then
                local ok, res = pcall(f, Win)
                if ok and type(res) == "boolean" then
                    Menu.open = res
                    return res
                end
            end
        end
        if type(Win.Visible) == "boolean" then
            Menu.open = Win.Visible
            return Win.Visible
        end
        if type(Win.Opened) == "boolean" then
            Menu.open = Win.Opened
            return Win.Opened
        end
    end
    local g = findMenuGui()
    if g then
        Menu.open = g.Enabled
        return g.Enabled
    end
    return Menu.open
end

local function newSignal()
    local ls, sig = {}, {}
    function sig:Connect(fn)
        local c = { Connected = true }
        ls[c] = fn
        function c:Disconnect()
            self.Connected = false
            ls[self] = nil
        end
        return c
    end
    return sig, function(...)
        for _, fn in pairs(table.clone(ls)) do
            task.spawn(fn, ...)
        end
    end
end
local function toHex(c)
    return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function fromHex(s)
    s = tostring(s or ""):gsub("^%s*#?", ""):gsub("%s+$", "")
    if #s == 6 and s:match("^%x+$") then
        return Color3.fromRGB(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16))
    end
    return nil
end

local function textElement(section, text)
    for _, n in ipairs({ "AddLabel", "AddParagraph", "AddText" }) do
        local f = section[n]
        if type(f) == "function" then
            local ok, el = pcall(f, section, { Name = text, Text = text })
            if ok and el then
                return function(t)
                    callAny(el, SET_TEXT, t)
                end
            end
        end
    end
    warnOnce("label", "MorbityLibrary has no AddLabel: labels / info rows fall back to inert buttons (static text)")
    local ok, el = pcall(section.AddButton, section, { Name = text, Callback = function() end })
    return function(t)
        if ok and el then
            callAny(el, SET_TEXT, t)
        end
    end
end

local sharedEsp, espLib
local function makeScope(getContainer, tag, title, opts)
    opts = opts or {}
    local S = { disabled = false, collapsed = opts.collapsed == true }
    local section
    local function sec()
        if not section then
            local container = getContainer()
            local ok, s
            if opts.direct then
                ok, s = true, container
            elseif opts.sub then
                ok, s = pcall(container.AddSubSection, container, { Name = title })
            elseif opts.column then
                ok, s = pcall(container.AddSection, container, { Name = title })
            else
                ok, s = pcall(container.AddCollapsingSection, container, { Name = title, Collapsed = S.collapsed })
            end
            if not ok or not s then
                error("MorbityLibrary " .. (opts.column and "AddSection" or "AddCollapsingSection") .. " failed: " .. tostring(s), 0)
            end
            section = s
            if S.disabled and s.Disabled then
                pcall(s.Disabled, s, true)
            end
        end
        return section
    end
    local function cb(fn)
        return guard(tag, fn)
    end

    function S:Header(text)
        title, section = tostring(text), nil
    end
    function S:Section(text)
        return makeScope(opts.column and getContainer or sec, tag, tostring(text), { column = true })
    end
    function S:CollapsingHeader(text, open)
        return makeScope(opts.column and getContainer or sec, tag, tostring(text), { collapsed = open == false })
    end
    S.Collapsing = S.CollapsingHeader
    function S:Collapsed(state)
        if state == nil then
            state = true
        end
        S.collapsed = state == true
        if section and section.Collapsed then
            pcall(section.Collapsed, section, S.collapsed)
        end
        return S
    end
    function S:Disabled(state)
        S.disabled = state ~= false
        if section and section.Disabled then
            pcall(section.Disabled, section, S.disabled)
        end
        return S
    end
    function S:Separator() end

    function S:SubSection(text)
        return makeScope(sec, tag, tostring(text), { sub = true })
    end
    function S:ToggleDropdown(label, key, default, onChange)
        local t = S:Toggle(label, key, onChange, default)
        local panel = t.el:Dropdown()
        return makeScope(function() return panel end, tag, label, { direct = true })
    end

    function S:Label(text)
        local cur = tostring(text or "")
        local set = textElement(sec(), cur)
        return setmetatable({}, {
            __index = function(_, k)
                if k == "Text" then
                    return cur
                end
            end,
            __newindex = function(_, k, v)
                if k == "Text" then
                    cur = tostring(v)
                    set(cur)
                end
            end,
        })
    end
    function S:Info(titleText, value)
        local set = textElement(sec(), tostring(titleText) .. " " .. tostring(value))
        return function(t)
            set(tostring(titleText) .. " " .. tostring(t))
        end
    end

    function S:Button(text, fn)
        local g, off, el = cb(fn), false, nil
        el = sec():AddButton({
            Name = text,
            Callback = function()
                if off or S.disabled or not g then return end
                task.spawn(g)
            end,
        })
        local obj = {}
        function obj:Disabled(state)
            if state == nil then state = true end
            off = state == true
            if el and el.Disabled then pcall(el.Disabled, el, off) end
            return self
        end
        return obj
    end

    function S:TextBox(placeholder)
        local cur = ""
        local sig, fire = newSignal()
        local el
        el = sec():AddTextbox({
            Name = tostring(placeholder),
            Placeholder = tostring(placeholder),
            Default = "",
            ClearOnFocus = false,
            Callback = function(text)
                text = tostring(text or "")
                if text ~= cur then
                    cur = text
                    fire()
                end
            end,
        })
        return setmetatable({
            GetPropertyChangedSignal = function(_, prop)
                return sig
            end,
        }, {
            __index = function(_, k)
                if k == "Text" then
                    return cur
                end
            end,
            __newindex = function(_, k, v)
                if k == "Text" then
                    cur = tostring(v)
                    pcall(el.Set, el, cur)
                    fire()
                end
            end,
        })
    end

    function S:Toggle(label, key, onChange, default)
        reg(key, default or false)
        local g, off, suppress, el = cb(onChange), false, true, nil
        local function apply(v, fire)
            F[key] = v and true or false
            suppress = true
            if el then
                pcall(el.Set, el, F[key])
            end
            suppress = false
            if fire and g then
                task.spawn(g, F[key])
            end
        end
        el = sec():AddToggle({
            Name = label,
            Flag = key,
            Default = F[key] == true,
            Callback = function(v)
                if suppress then
                    return
                end
                if off or S.disabled then
                    return apply(false, false)
                end
                F[key] = v == true
                if g then
                    task.spawn(g, F[key])
                end
            end,
        })
        suppress = false
        bindControl(key, function(v)
            apply(v == true or v == 1, true)
        end)
        local obj = {}
        obj.el = el
        function obj:Disabled(state)
            if state == nil then state = true end
            off = state == true
            if el and el.Disabled then pcall(el.Disabled, el, off) end
            return self
        end
        return obj
    end

    function S:Slider(label, key, min, max, dec, default, onChange)
        reg(key, default)
        local g, suppress = cb(onChange), true
        local m = 10 ^ dec
        local function norm(v)
            v = math.clamp(tonumber(v) or F[key], min, max)
            return math.floor(v * m + 0.5) / m
        end
        local el = sec():AddSlider({
            Name = label,
            Min = min,
            Max = max,
            Default = norm(F[key]),
            Increment = 1 / m,
            Callback = function(v)
                if suppress or S.disabled then
                    return
                end
                F[key] = norm(v)
                if g then
                    task.spawn(g, F[key])
                end
            end,
        })
        suppress = false
        bindControl(key, function(v)
            F[key] = norm(v)
            suppress = true
            pcall(el.Set, el, F[key])
            suppress = false
            if g then
                task.spawn(g, F[key])
            end
        end)
    end

    function S:Input(label, key, min, max, default, onChange, isInt)
        reg(key, default)
        local g, suppress, el = cb(onChange), true, nil
        local function fmt(v)
            return isInt and string.format("%d", v) or string.format("%.2f", v)
        end
        local function norm(v)
            v = math.clamp(tonumber(v) or F[key], min, max)
            return isInt and math.floor(v + 0.5) or v
        end
        local function put(v, fire)
            F[key] = v
            suppress = true
            pcall(el.Set, el, fmt(v))
            suppress = false
            if fire and g then
                task.spawn(g, v)
            end
        end
        el = sec():AddTextbox({
            Name = label,
            Placeholder = label,
            Default = fmt(F[key]),
            ClearOnFocus = false,
            Callback = function(text)
                if suppress or S.disabled then
                    return
                end
                put(norm(text), true)
            end,
        })
        suppress = false
        bindControl(key, function(v)
            put(norm(v), true)
        end)
    end

    function S:Dropdown(label, key, options, opts)
        opts = opts or {}
        local byName = opts.byName
        local list = table.clone(options)
        local localv = opts.default
        if key then
            reg(key, opts.default or (byName and options[1] or 0))
        end
        local onSelect, suppress, el = cb(opts.onSelect), true, nil
        local function get()
            if key then
                return F[key]
            end
            return localv
        end
        local function store(v)
            if key then
                F[key] = v
            else
                localv = v
            end
        end
        local function shown()
            local v = get()
            local name
            if byName then
                name = (v ~= nil and v ~= "") and tostring(v) or nil
            else
                name = list[(tonumber(v) or 0) + 1]
            end
            for _, n in ipairs(list) do
                if n == name then
                    return name
                end
            end
            return nil
        end
        local function show()
            local s = shown()
            if s ~= nil and el then
                suppress = true
                pcall(el.Set, el, s)
                suppress = false
            end
        end
        el = sec():AddDropdown({
            Name = label,
            Placeholder = label,
            Options = list,
            Default = shown(),
            Callback = function(value)
                if suppress or S.disabled then
                    return
                end
                local v = value
                if not byName then
                    v = 0
                    for i, n in ipairs(list) do
                        if n == value then
                            v = i - 1
                            break
                        end
                    end
                end
                store(v)
                if onSelect then
                    task.spawn(onSelect, v)
                end
            end,
        })
        suppress = false
        local obj = {}
        function obj:SetOptions(o)
            list = table.clone(o)
            suppress = true
            local ok = callAny(el, SET_OPTIONS, list)
            suppress = false
            if ok then
                show()
            else
                warnOnce("dd:" .. label, "MorbityLibrary dropdown has no SetOptions/Refresh, list of '" .. label .. "' is not updated")
            end
        end
        function obj:Get()
            return get()
        end
        function obj:Set(v)
            if byName then
                store(tostring(v or ""))
            else
                store(math.clamp(math.floor(tonumber(v) or 0), 0, math.max(#list - 1, 0)))
            end
            show()
        end
        if key then
            bindControl(key, function(v)
                obj:Set(v)
                if onSelect then
                    task.spawn(onSelect, get())
                end
            end)
        end
        return obj
    end

    function S:Color(label, key, default)
        reg(key, default)
        local s = sec()
        local pf = s.AddColorPicker or s.AddColorpicker or s.AddColor
        local suppress, el = true, nil
        if pf then
            el = pf(s, {
                Name = label,
                Default = F[key],
                Callback = function(c)
                    if not suppress and typeof(c) == "Color3" then
                        F[key] = c
                    end
                end,
            })
        else
            warnOnce("color", "MorbityLibrary has no color picker: colors are edited as #RRGGBB text")
            el = s:AddTextbox({
                Name = label .. " (#RRGGBB)",
                Placeholder = "#RRGGBB",
                Default = toHex(F[key]),
                ClearOnFocus = false,
                Callback = function(text)
                    if suppress then
                        return
                    end
                    F[key] = fromHex(text) or F[key]
                    suppress = true
                    pcall(el.Set, el, toHex(F[key]))
                    suppress = false
                end,
            })
        end
        suppress = false
        bindControl(key, function(c)
            if type(c) == "table" and #c == 3 then
                c = Color3.new(c[1], c[2], c[3])
            end
            if typeof(c) == "Color3" then
                F[key] = c
                suppress = true
                pcall(el.Set, el, pf and c or toHex(c))
                suppress = false
            end
        end)
    end

    function S:Keybind(label, key, onChange, onPress)
        reg(key, "")
        local g, p, suppress = cb(onChange), cb(onPress), true
        local cfg = {
            Name = label,
            Callback = function()
                if p and not suppress then
                    task.spawn(p)
                end
            end,
            Changed = function(k)
                if suppress then
                    return
                end
                F[key] = itemToBind(k)
                if g then
                    task.spawn(g, F[key])
                end
            end,
        }
        cfg.Default = bindToItem(F[key])
        local s = sec()
        local ok, el = pcall(s.AddKeybind, s, cfg)
        if not ok and cfg.Default then
            warnOnce("kb:" .. key, "MorbityLibrary keybind rejected default '" .. tostring(F[key]) .. "' for '" .. label .. "', the flag value is still used")
            cfg.Default = nil
            ok, el = pcall(s.AddKeybind, s, cfg)
        end
        if not ok then
            error("MorbityLibrary AddKeybind failed: " .. tostring(el), 0)
        end
        suppress = false
        bindControl(key, function(v)
            F[key] = type(v) == "string" and v or ""
            suppress = true
            pcall(el.Set, el, bindToItem(F[key]))
            suppress = false
        end)
    end

    function S:PlayerList(key)
        reg(key, {})
        local function names()
            local out = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    out[#out + 1] = p.Name
                end
            end
            table.sort(out, function(a, b)
                return a:lower() < b:lower()
            end)
            return out
        end
        local suppress = true
        local el = sec():AddMultiDropdown({
            Name = "Players",
            Placeholder = "Select players",
            Options = names(),
            Default = {},
            Callback = function(values)
                if suppress then
                    return
                end
                local set = {}
                for _, n in ipairs(values or {}) do
                    set[tostring(n)] = true
                end
                F[key] = set
            end,
        })
        suppress = false
        local function refresh()
            suppress = true
            callAny(el, SET_OPTIONS, names())
            suppress = false
        end
        track(Players.PlayerAdded:Connect(function()
            task.defer(refresh)
        end))
        track(Players.PlayerRemoving:Connect(function()
            task.defer(refresh)
        end))
        bindControl(key, function(arr)
            local set, list = {}, {}
            if type(arr) == "table" then
                for k, v in pairs(arr) do
                    local n = type(k) == "number" and tostring(v) or (v == true and k or nil)
                    if n then
                        set[n] = true
                        list[#list + 1] = n
                    end
                end
            end
            F[key] = set
            suppress = true
            pcall(el.Set, el, list)
            suppress = false
        end)
    end

    return S
end

local function makeTab(name, opts)
    opts = opts or {}
    name = tostring(name or "")
    local key = opts.category and (opts.category .. "/" .. name) or name
    if name == "" or Tabs[key] then
        return nil
    end
    local ok, t = pcall(Win.AddTab, Win, { Name = name, Category = opts.category, Icon = opts.icon or TAB_ICONS[name] })
    if not ok or not t then
        error("MorbityLibrary AddTab failed: " .. tostring(t), 0)
    end
    local tag = opts.tag or name
    local tab = { name = name, obj = t }
    local lc, rc = t, t
    if opts.columns then
        lc, rc = t:AddTwoColumns()
    end
    tab.Left = makeScope(function() return lc end, tag, name, { column = true })
    tab.LeftCenter = makeScope(function() return lc end, tag, name .. " 2", { column = true })
    tab.RightCenter = makeScope(function() return rc end, tag, name .. " 3", { column = true })
    tab.Right = makeScope(function() return rc end, tag, name .. " 4", { column = true })
    tab.Panel1, tab.Panel2, tab.Panel3, tab.Panel4 = tab.Left, tab.LeftCenter, tab.RightCenter, tab.Right
    Tabs[key] = tab
    return tab
end

local Generic = (function()
    local G = {}
    local Camera = workspace.CurrentCamera
    local EDraw, EHigh = {}, {}
    local ALLY = Color3.fromRGB(80, 160, 255)
    local OCCLUDED = Color3.fromRGB(255, 80, 80)
    local CUBE_EDGES = {
        { 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 },
        { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 },
        { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
    }
    local BONES = {
        "Head", "UpperSpine", "LeftShoulder", "LeftUpperArm", "LeftLowerArm",
        "RightShoulder", "RightUpperArm", "RightLowerArm", "LeftHip", "LeftUpperLeg",
        "LeftLowerLeg", "RightHip", "RightUpperLeg", "RightLowerLeg",
    }
    local running = false

    local function vp2(pos)
        local v = Camera:WorldToViewportPoint(pos)
        return Vector2.new(v.X, v.Y), v.Z
    end
    local function drawLine(l, a, b, color)
        l.From, l.To, l.Color, l.Visible = a, b, color, true
    end
    local function hideESP(d, h)
        for _, l in ipairs(d.box) do l.Visible = false end
        for _, l in pairs(d.skel) do l.Visible = false end
        if d.name then d.name.Visible = false end
        if d.dist then d.dist.Visible = false end
        if h then h.Enabled = false end
    end
    local function isTeammate(p)
        return LocalPlayer.Team ~= nil and p.Team == LocalPlayer.Team
    end
    local visParams = RaycastParams.new()
    visParams.FilterType = Enum.RaycastFilterType.Exclude
    local function isVisible(c, camPos)
        local root = c:FindFirstChild("HumanoidRootPart")
        if not root then return false end
        visParams.FilterDescendantsInstances = { LocalPlayer.Character, c }
        return workspace:Raycast(camPos, root.Position - camPos, visParams) == nil
    end
    local function newLine()
        local l = Drawing.new("Line")
        l.Thickness, l.Visible = 1, false
        return l
    end
    local function newText()
        local t = Drawing.new("Text")
        t.Size, t.Center, t.Outline, t.Visible = 13, true, true, false
        return t
    end
    local function createESP(p)
        if p == LocalPlayer or EDraw[p] then return end
        local d = { box = {}, skel = {} }
        if hasDrawing then
            for i = 1, 12 do d.box[i] = newLine() end
            for _, n in ipairs(BONES) do d.skel[n] = newLine() end
            d.name, d.dist = newText(), newText()
        end
        EDraw[p] = d
        local h = Instance.new("Highlight")
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Enabled = false
        EHigh[p] = h
    end
    local function removeESP(p)
        local d, h = EDraw[p], EHigh[p]
        if d then
            for _, l in ipairs(d.box) do pcall(function() l:Remove() end) end
            for _, l in pairs(d.skel) do pcall(function() l:Remove() end) end
            if d.name then pcall(function() d.name:Remove() end) end
            if d.dist then pcall(function() d.dist:Remove() end) end
        end
        if h then pcall(function() h:Destroy() end) end
        EDraw[p], EHigh[p] = nil, nil
    end

    local function updateESP(p)
        local d = EDraw[p]
        if not d then return end
        local h = EHigh[p]
        local c = p.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if not F.esp_enable or not root or not hum or hum.Health <= 0 then
            return hideESP(d, h)
        end
        local camPos = Camera.CFrame.Position
        local _, onScreen = Camera:WorldToViewportPoint(root.Position)
        local dist = (root.Position - camPos).Magnitude
        if not onScreen or dist > F.esp_max_dist then
            return hideESP(d, h)
        end
        local same = isTeammate(p)
        if F.esp_team and same then
            return hideESP(d, h)
        end
        local color = same and ALLY or F.esp_box_color
        if F.esp_vis_check and not isVisible(c, camPos) then
            color = OCCLUDED
        end
        for _, l in ipairs(d.box) do l.Visible = false end
        if d.name then
            d.name.Visible = false
            d.dist.Visible = false
        end
        local size, cf = c:GetExtentsSize(), root.CFrame
        local top, tz = vp2((cf * CFrame.new(0, size.Y / 2, 0)).Position)
        local bot, bz = vp2((cf * CFrame.new(0, -size.Y / 2, 0)).Position)
        local upright = tz > 0 and bz > 0

        if hasDrawing then
            if F.esp_box then
                if F.esp_box_style == 0 then
                    if upright then
                        local hh = math.abs(bot.Y - top.Y)
                        local y0 = math.min(top.Y, bot.Y)
                        local cx = (top.X + bot.X) / 2
                        local w = hh * 0.65
                        local tl = Vector2.new(cx - w / 2, y0)
                        drawLine(d.box[1], tl, tl + Vector2.new(0, hh), color)
                        drawLine(d.box[2], tl + Vector2.new(w, 0), tl + Vector2.new(w, hh), color)
                        drawLine(d.box[3], tl, tl + Vector2.new(w, 0), color)
                        drawLine(d.box[4], tl + Vector2.new(0, hh), tl + Vector2.new(w, hh), color)
                    end
                else
                    local pts, front = {}, true
                    for i = 1, 8 do
                        local bx, by, bz2 = (i - 1) % 2, math.floor((i - 1) / 2) % 2, math.floor((i - 1) / 4)
                        local pt, z = vp2((cf * CFrame.new((bx * 2 - 1) * size.X / 2, (by * 2 - 1) * size.Y / 2, (bz2 * 2 - 1) * size.Z / 2)).Position)
                        pts[i] = pt
                        if z <= 0 then front = false end
                    end
                    if front then
                        for i, e in ipairs(CUBE_EDGES) do
                            drawLine(d.box[i], pts[e[1]], pts[e[2]], color)
                        end
                    end
                end
            end
            if upright and (F.esp_names or F.esp_dist) then
                local y0, y1 = math.min(top.Y, bot.Y), math.max(top.Y, bot.Y)
                local cx = (top.X + bot.X) / 2
                if F.esp_names then
                    d.name.Text = (p.DisplayName ~= "" and p.DisplayName) or p.Name
                    d.name.Position = Vector2.new(cx, y0 - 16)
                    d.name.Color = F.esp_text_color
                    d.name.Visible = true
                end
                if F.esp_dist then
                    d.dist.Text = string.format("[%d]", math.floor(dist + 0.5))
                    d.dist.Position = Vector2.new(cx, y1 + 2)
                    d.dist.Color = F.esp_text_color
                    d.dist.Visible = true
                end
            end
        end

        if F.esp_skeleton and hasDrawing then
            local upper = c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
            local lower = c:FindFirstChild("LowerTorso") or c:FindFirstChild("Torso")
            local head = c:FindFirstChild("Head")
            local function bone(name, a, b)
                local l = d.skel[name]
                if not l then return end
                if not a or not b then l.Visible = false return end
                local pa, za = vp2(a.Position)
                local pb, zb = vp2(b.Position)
                if za <= 0 or zb <= 0 then l.Visible = false return end
                drawLine(l, pa, pb, F.esp_skel_color)
            end
            if c:FindFirstChild("UpperTorso") ~= nil then
                local lu, ll, lh = c:FindFirstChild("LeftUpperArm"), c:FindFirstChild("LeftLowerArm"), c:FindFirstChild("LeftHand")
                local ru, rl, rh = c:FindFirstChild("RightUpperArm"), c:FindFirstChild("RightLowerArm"), c:FindFirstChild("RightHand")
                local lth, lsh, lf = c:FindFirstChild("LeftUpperLeg"), c:FindFirstChild("LeftLowerLeg"), c:FindFirstChild("LeftFoot")
                local rth, rsh, rf = c:FindFirstChild("RightUpperLeg"), c:FindFirstChild("RightLowerLeg"), c:FindFirstChild("RightFoot")
                bone("Head", head, upper)
                bone("UpperSpine", upper, lower)
                bone("LeftShoulder", upper, lu)
                bone("LeftUpperArm", lu, ll)
                bone("LeftLowerArm", ll, lh)
                bone("RightShoulder", upper, ru)
                bone("RightUpperArm", ru, rl)
                bone("RightLowerArm", rl, rh)
                bone("LeftHip", lower, lth)
                bone("LeftUpperLeg", lth, lsh)
                bone("LeftLowerLeg", lsh, lf)
                bone("RightHip", lower, rth)
                bone("RightUpperLeg", rth, rsh)
                bone("RightLowerLeg", rsh, rf)
            else
                local torso = c:FindFirstChild("Torso") or upper
                bone("Head", head, torso)
                bone("LeftShoulder", torso, c:FindFirstChild("Left Arm"))
                bone("RightShoulder", torso, c:FindFirstChild("Right Arm"))
                bone("LeftHip", torso, c:FindFirstChild("Left Leg"))
                bone("RightHip", torso, c:FindFirstChild("Right Leg"))
            end
        else
            for _, l in pairs(d.skel) do l.Visible = false end
        end

        if h then
            if F.esp_highlight then
                if h.Parent ~= c then h.Parent = c end
                h.FillColor = F.esp_hl_fill
                h.OutlineColor = F.esp_hl_outline
                h.Enabled = true
            else
                h.Enabled = false
            end
        end
    end

    local fovCircle
    local function fovCenter()
        if F.fov_style == 0 and not UIS.TouchEnabled then return UIS:GetMouseLocation() end
        return Camera.ViewportSize / 2
    end
    local function aimTargetPart(c)
        if F.aim_part == 1 then
            return c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
        end
        return c:FindFirstChild("Head")
    end
    local function closestTarget()
        local center = fovCenter()
        local best, bestDist
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and not F.aim_exceptions[p.Name] then
                local c = p.Character
                local part = c and aimTargetPart(c)
                local hum = c and c:FindFirstChildOfClass("Humanoid")
                if part and hum and hum.Health > 0
                    and not (F.aim_team and isTeammate(p))
                    and not (F.aim_wall and not isVisible(c, Camera.CFrame.Position))
                then
                    local pos, on = Camera:WorldToViewportPoint(part.Position)
                    if on then
                        local dd = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                        if dd <= F.fov_size and (not bestDist or dd < bestDist) then
                            best, bestDist = part, dd
                        end
                    end
                end
            end
        end
        return best
    end
    local aimSwitchOn, aimPrev = false, false
    local function aimActive()
        local d = (not UIS:GetFocusedTextBox()) and bindDown(F.aim_key)
        local active = true
        if F.aim_key ~= "" and F.aim_key_type == 0 then
            active = d
        elseif F.aim_key ~= "" and F.aim_key_type == 1 then
            if d and not aimPrev then aimSwitchOn = not aimSwitchOn end
            active = aimSwitchOn
        end
        aimPrev = d
        return active
    end
    local function aimStep()
        Camera = workspace.CurrentCamera
        if not Camera then return end
        local aimVisible = F.aim_enable and aimActive() and not isWindowOpened()
        if fovCircle then
            fovCircle.Visible = F.fov_enable and aimVisible
            if fovCircle.Visible then
                fovCircle.Color = F.fov_color
                fovCircle.Position = fovCenter()
                fovCircle.Radius = F.fov_size
            end
        end
        if not aimVisible then return end
        local target = closestTarget()
        if not target then return end
        local alpha = math.clamp(F.aim_smooth, 0.01, 1)
        if F.aim_type == 0 and mouserel then
            local pos = Camera:WorldToViewportPoint(target.Position)
            local delta = (Vector2.new(pos.X, pos.Y) - Camera.ViewportSize / 2) * alpha
            mouserel(delta.X, delta.Y)
        else
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), alpha)
        end
    end

    local aLastBase, aLastOut
    local function camSame(a, b)
        return (a.Position - b.Position).Magnitude < 1e-5
            and (a.LookVector - b.LookVector).Magnitude < 1e-5
            and (a.UpVector - b.UpVector).Magnitude < 1e-5
    end
    local function aspectStep()
        local cam = workspace.CurrentCamera
        if not cam then return end
        if not F.aspect_enable then
            if aLastBase and aLastOut and camSame(cam.CFrame, aLastOut) then
                cam.CFrame = aLastBase
            end
            aLastBase, aLastOut = nil, nil
            return
        end
        local base = cam.CFrame
        if aLastOut and camSame(base, aLastOut) then base = aLastBase end
        aLastBase = base
        local x, y = math.clamp(F.aspect_x, 0.1, 1), math.clamp(F.aspect_y, 0.1, 1)
        aLastOut = base * CFrame.new(0, 0, 0, x, 0, 0, 0, y, 0, 0, 0, 1)
        cam.CFrame = aLastOut
    end
    local viewFovOrig
    local function viewFovStep()
        local cam = workspace.CurrentCamera
        if not cam then return end
        if F.view_fov_enable then
            if viewFovOrig == nil then viewFovOrig = cam.FieldOfView end
            if cam.FieldOfView ~= F.view_fov then cam.FieldOfView = F.view_fov end
        elseif viewFovOrig ~= nil then
            cam.FieldOfView = viewFovOrig
            viewFovOrig = nil
        end
    end

    local hbModified, hbPlayerData, hbEngineConns, hbRunning = {}, {}, {}, false
    local function hbDisconnect(list)
        for _, c in ipairs(list) do
            if typeof(c) == "RBXScriptConnection" and c.Connected then c:Disconnect() end
        end
    end
    local function hbFindLimb(c)
        return c:FindFirstChild(F.hitbox_part)
    end
    local function hbRestoreLimb(limb)
        local d = hbModified[limb]
        if not d then return end
        hbDisconnect(d.conns)
        if limb.Parent then
            limb.Size = d.size
            limb.Transparency = d.transp
            limb.CanCollide = d.collide
        end
        hbModified[limb] = nil
    end
    local function hbApplyLimb(limb)
        if not limb or not limb.Parent or hbModified[limb] then return end
        local sz = Vector3.new(F.hitbox_size, F.hitbox_size, F.hitbox_size)
        local tr = F.hitbox_transp
        local d = { size = limb.Size, transp = limb.Transparency, collide = limb.CanCollide, conns = {} }
        hbModified[limb] = d
        limb.Size = sz
        limb.Transparency = tr
        limb.CanCollide = false
        table.insert(d.conns, limb:GetPropertyChangedSignal("Size"):Connect(function()
            if hbModified[limb] then limb.Size = sz end
        end))
        table.insert(d.conns, limb:GetPropertyChangedSignal("Transparency"):Connect(function()
            if hbModified[limb] then limb.Transparency = tr end
        end))
        table.insert(d.conns, limb:GetPropertyChangedSignal("CanCollide"):Connect(function()
            if hbModified[limb] then limb.CanCollide = false end
        end))
    end
    local function hbRemovePlayer(p)
        local pd = hbPlayerData[p.Name]
        if not pd then return end
        hbDisconnect(pd.conns)
        hbPlayerData[p.Name] = nil
        if p.Character then
            local l = hbFindLimb(p.Character)
            if l then hbRestoreLimb(l) end
        end
    end
    local function hbSetupPlayer(p)
        if p == LocalPlayer then return end
        if isTeammate(p) then
            hbRemovePlayer(p)
            return
        end
        if hbPlayerData[p.Name] then return end
        local pd = { conns = {} }
        hbPlayerData[p.Name] = pd
        local function handleChar(c)
            if not c or isTeammate(p) then return end
            local function tryApply()
                if isTeammate(p) then return end
                if c:FindFirstChildOfClass("ForceField") then
                    local ff
                    ff = c.ChildRemoved:Connect(function(x)
                        if x:IsA("ForceField") then
                            ff:Disconnect()
                            tryApply()
                        end
                    end)
                    table.insert(pd.conns, ff)
                    return
                end
                local hum = c:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then return end
                local limb = hbFindLimb(c)
                if limb then hbApplyLimb(limb) end
                table.insert(pd.conns, c.ChildAdded:Connect(function(x)
                    if x:IsA("BasePart") and x.Name == F.hitbox_part and not isTeammate(p) then hbApplyLimb(x) end
                end))
                table.insert(pd.conns, hum.Died:Connect(function()
                    local l = hbFindLimb(c)
                    if l then hbRestoreLimb(l) end
                end))
            end
            task.delay(0.15, function()
                if hbPlayerData[p.Name] then tryApply() end
            end)
            table.insert(pd.conns, p.CharacterRemoving:Connect(function()
                local l = hbFindLimb(c)
                if l then hbRestoreLimb(l) end
            end))
        end
        table.insert(pd.conns, p:GetPropertyChangedSignal("Team"):Connect(function()
            if isTeammate(p) then
                if p.Character then
                    local l = hbFindLimb(p.Character)
                    if l then hbRestoreLimb(l) end
                end
            elseif p.Character then
                handleChar(p.Character)
            end
        end))
        table.insert(pd.conns, p.CharacterAdded:Connect(handleChar))
        if p.Character then handleChar(p.Character) end
    end
    local function hbStart()
        if hbRunning then return end
        hbRunning = true
        for _, p in ipairs(Players:GetPlayers()) do hbSetupPlayer(p) end
        table.insert(hbEngineConns, Players.PlayerAdded:Connect(function(p)
            if hbRunning then hbSetupPlayer(p) end
        end))
        table.insert(hbEngineConns, Players.PlayerRemoving:Connect(hbRemovePlayer))
        table.insert(hbEngineConns, LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
            if not hbRunning then return end
            for _, p in ipairs(Players:GetPlayers()) do
                if isTeammate(p) then
                    hbRemovePlayer(p)
                else
                    hbSetupPlayer(p)
                end
            end
        end))
    end
    local function hbStop()
        if not hbRunning then return end
        hbRunning = false
        hbDisconnect(hbEngineConns)
        hbEngineConns = {}
        for name, pd in pairs(hbPlayerData) do
            hbDisconnect(pd.conns)
            hbPlayerData[name] = nil
        end
        for limb in pairs(hbModified) do hbRestoreLimb(limb) end
    end
    local hbToken = 0
    local function hbSync()
        hbToken += 1
        local my = hbToken
        task.delay(0.15, function()
            if my ~= hbToken then return end
            hbStop()
            if F.hitbox_enable then hbStart() end
        end)
    end

    function G.start()
        if running then return end
        running = true
        for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
        track(Players.PlayerAdded:Connect(createESP))
        track(Players.PlayerRemoving:Connect(removeESP))
        track(RunService.RenderStepped:Connect(function()
            Camera = workspace.CurrentCamera
            if not Camera then return end
            for p in pairs(EDraw) do
                local ok, e = pcall(updateESP, p)
                if not ok then report("ESP", e) end
            end
        end))
        if hasDrawing then
            fovCircle = Drawing.new("Circle")
            fovCircle.Visible = false
            fovCircle.Thickness = 1
            fovCircle.NumSides = 64
            fovCircle.Filled = false
        end
        local camPrio = Enum.RenderPriority.Camera.Value + 1
        RunService:BindToRenderStep("flowedAim", camPrio, guard("Aimbot", aimStep))
        RunService:BindToRenderStep("flowedAspect", camPrio, guard("Aspect", aspectStep))
        RunService:BindToRenderStep("flowedFov", camPrio + 1, guard("View FOV", viewFovStep))
    end

    function G.stop()
        for _, n in ipairs({ "flowedAim", "flowedAspect", "flowedFov" }) do
            pcall(function() RunService:UnbindFromRenderStep(n) end)
        end
        F.aspect_enable, F.view_fov_enable = false, false
        pcall(aspectStep)
        pcall(viewFovStep)
        pcall(hbStop)
        for p in pairs(table.clone(EDraw)) do pcall(removeESP, p) end
        if fovCircle then
            pcall(function() fovCircle:Remove() end)
            fovCircle = nil
        end
        running = false
    end

    function G.build()
        local tEsp = makeTab("ESP")
        local L, R = tEsp.Left, tEsp.Right
        L:Header("ESP")
        L:Toggle("Enable", "esp_enable")
        L:Toggle("Skeleton", "esp_skeleton")
        L:Toggle("Highlights", "esp_highlight")
        L:Toggle("Box", "esp_box")
        L:Toggle("Names", "esp_names")
        L:Toggle("Distance", "esp_dist")
        L:Toggle("Team check", "esp_team")
        L:Toggle("Tint hidden players", "esp_vis_check")
        R:Header("Customization")
        R:Input("Max distance", "esp_max_dist", 0, 100000, 450, nil, true)
        R:Color("Skeleton color", "esp_skel_color", F.esp_skel_color)
        R:Color("Highlight fill", "esp_hl_fill", F.esp_hl_fill)
        R:Color("Highlight outline", "esp_hl_outline", F.esp_hl_outline)
        R:Color("Box color", "esp_box_color", F.esp_box_color)
        R:Color("Text color", "esp_text_color", F.esp_text_color)
        R:Dropdown("Box style", "esp_box_style", { "2D", "3D" })

        local tAim = makeTab("Aimbot")
        L, R = tAim.Left, tAim.Right
        L:Header("Aimbot")
        L:Toggle("Enable", "aim_enable")
        L:Toggle("Team check", "aim_team")
        L:Toggle("Wall check", "aim_wall")
        L:Slider("Smooth", "aim_smooth", 0, 1, 2, 0.35)
        L:Toggle("FOV", "fov_enable")
        L:Color("FOV color", "fov_color", F.fov_color)
        L:Input("FOV size", "fov_size", 1, 4000, 120, nil, true)
        L:Dropdown("FOV style", "fov_style", { "Mouse", "Center" })
        R:Header("Targeting")
        R:Dropdown("Part to aim", "aim_part", { "Head", "Torso" })
        R:Dropdown("Type", "aim_type", { "Mouse", "Camera" })
        R:Keybind("Aimbot keybind", "aim_key")
        R:Dropdown("Keybind type", "aim_key_type", { "Hold", "Switch", "Always" })
        R:Label("not binded = always on")
        R:Header("Players aimbot exceptions")
        R:PlayerList("aim_exceptions")

        local tUtil = makeTab("Utils")
        R = tUtil.Right
        local ar = R:CollapsingHeader("Aspect Ratio")
        ar:Toggle("Enable", "aspect_enable")
        ar:Slider("X", "aspect_x", 0.1, 1, 1, 1)
        ar:Slider("Y", "aspect_y", 0.1, 1, 1, 1)
        ar:Button("Reset", function()
            Controls.aspect_x(1)
            Controls.aspect_y(1)
        end)
        local fv = R:CollapsingHeader("FOV")
        fv:Toggle("Enable", "view_fov_enable")
        fv:Slider("FOV", "view_fov", 30, 120, 0, 70)
        fv:Button("Reset", function()
            Controls.view_fov(70)
        end)
        local hb = R:CollapsingHeader("Hitbox Extender")
        hb:Toggle("Enable", "hitbox_enable", hbSync)
        local ddPart = hb:Dropdown("Part", "hitbox_part", { "HumanoidRootPart" }, { byName = true, default = "HumanoidRootPart", onSelect = hbSync })
        hb:Input("Size", "hitbox_size", 1, 1024, 10, hbSync, true)
        hb:Slider("Part transparency", "hitbox_transp", 0, 1, 2, 1, hbSync)

        local function refreshParts()
            local names, seen = { "HumanoidRootPart" }, { HumanoidRootPart = true }
            local c = LocalPlayer.Character
            if c then
                for _, p in ipairs(c:GetChildren()) do
                    if p:IsA("BasePart") and not seen[p.Name] then
                        seen[p.Name] = true
                        names[#names + 1] = p.Name
                    end
                end
            end
            ddPart:SetOptions(names)
        end
        track(LocalPlayer.CharacterAdded:Connect(function()
            task.wait(1)
            refreshParts()
        end))
        task.spawn(refreshParts)
        return "ESP"
    end

    return G
end)()

local function configEncode(v, seen)
    local kind = typeof(v)
    if kind == "Color3" then
        return { __type = "Color3", r = v.R, g = v.G, b = v.B }
    end
    if type(v) == "table" then
        seen = seen or {}
        if seen[v] then return nil end
        seen[v] = true
        local out = {}
        for k, x in pairs(v) do
            local ek = type(k) == "string" and k or tostring(k)
            local ev = configEncode(x, seen)
            if ev ~= nil then out[ek] = ev end
        end
        seen[v] = nil
        return out
    end
    if type(v) == "string" or type(v) == "number" or type(v) == "boolean" then return v end
    return nil
end
local function configDecode(v)
    if type(v) ~= "table" then return v end
    if v.__type == "Color3" then return Color3.new(tonumber(v.r) or 1, tonumber(v.g) or 1, tonumber(v.b) or 1) end
    local out = {}
    for k, x in pairs(v) do out[k] = configDecode(x) end
    return out
end
local setCfgStatus = function() end
local function configAction(name, action)
    if not fsOk then setCfgStatus("Filesystem unavailable") return end
    local configName = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if configName == "" then configName = "default" end
    local dir = CONFIG.Folder .. "/" .. tostring(PLACE_ID) .. "/" .. safeFileName(currentConfigModule)
    local okDir, dirExists = pcall(fs.isfolder, dir)
    if okDir and not dirExists then pcall(fs.mk, dir) end
    local path = configPath(currentConfigModule, configName)
    if action == "delete" then
        local okF, fExists = pcall(fs.isfile, path)
        if okF and fExists then pcall(fs.del, path) setCfgStatus("Deleted: " .. configName) else setCfgStatus("Config not found") end
        return
    end
    if action == "load" then
        local okF, fExists = pcall(fs.isfile, path)
        if not (okF and fExists) then setCfgStatus("Config not found") return end
        local ok, raw = pcall(fs.read, path)
        if not ok then setCfgStatus("Read failed") return end
        local parsedOk, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if not parsedOk or type(data) ~= "table" then setCfgStatus("Invalid config") return end
        for key, value in pairs(data.flags or {}) do
            local decoded = configDecode(value)
            F[key] = decoded
            if Controls[key] then pcall(Controls[key], decoded) else Pending[key] = decoded end
        end
        if Win and Win.SetBinds then Win:SetBinds(data.binds) end
        setCfgStatus("Loaded: " .. configName)
        return
    end
    local okF, fExists = pcall(fs.isfile, path)
    if action == "create" and okF and fExists then setCfgStatus("Already exists") return end
    local flags = {}
    for key, value in pairs(F) do flags[key] = configEncode(value) end
    local ok, raw = pcall(function()
        return HttpService:JSONEncode({ version = 1, placeId = PLACE_ID, module = currentConfigModule, flags = flags, binds = Win and Win.GetBinds and Win:GetBinds() or nil })
    end)
    if not ok then setCfgStatus("Encode failed") return end
    local wrote = pcall(fs.write, path, raw)
    setCfgStatus(wrote and ((action == "create" and "Created: " or "Saved: ") .. configName) or "Write failed")
end

local function toggleMenu()
    local target = not isWindowOpened()
    Menu.open = target
    if Win then
        if callAny(Win, { "SetVisible" }, target) then return end
        if callAny(Win, { "Toggle", "ToggleUI", "ToggleVisibility" }) then return end
    end
    local g = findMenuGui()
    if g then
        g.Enabled = target
        return
    end
    warnOnce("menu", "menu hide: no Window:SetVisible/Toggle and no ScreenGui '" .. OXY.GuiName .. "' found")
end

local mounted
local wmounted

local function mountWatermark(entry)
    local wm = entry.wmodule
    if not wm then return end
    try(entry.Name .. " watermark", function()
        local chunk, e = loadstr(wm.source, "=" .. entry.Name .. " watermark")
        assert(chunk, e)
        wmounted = chunk()({ Window = Win, LocalPlayer = LocalPlayer, Track = track })
    end)
end

local function mountModule(rec)
    local entry = rec and rec.entry
    if type(entry) ~= "table" then
        report("Boot", "mountModule: invalid rec.entry")
        return false, "unknown"
    end

    local rawName = entry.Name
    local name = (type(rawName) == "string" and rawName ~= "") and rawName or "Unnamed"
    currentConfigModule = name

    local rawTab = entry.TabName
    local tabName = (type(rawTab) == "string" and rawTab ~= "") and rawTab or name

    local stub = { Header = function() end, Label = function(_, t) warn("[ Morbity ] " .. tostring(t)) end }
        local tab = entry.NativeUI and { Left = stub, Right = stub } or makeTab(tabName, { tag = name, columns = entry.Columns })
    if not tab or not tab.Left then
        report("Boot", ("makeTab failed for module '%s' (tabName=%q, rawTab=%q, rawName=%q)")
            :format(tostring(name), tostring(tabName), tostring(rawTab), tostring(rawName)))
        return false, name
    end


    tab.Left:Header(name .. " " .. tostring(rec.version or entry.Version))
    tab.Left:Header(name .. " " .. tostring(rec.version or entry.Version))
    if not rec.factory then --1900
        tab.Left:Label("Module failed to load:")
        tab.Left:Label(tostring(rec.err))
        return false, name
    end

    local ctx = {
        Tier = rec.tier, TierName = TIERS[rec.tier],
        Players = Players,
        RunService = RunService,
        UserInputService = UIS,
        LocalPlayer = LocalPlayer,
        Window = Win,
        Bind = function(flag, set)
            Controls[flag] = set
            if Pending[flag] ~= nil then pcall(set, Pending[flag]) end
        end,
        Panel = tab.Left,
        Right = tab.Right,
        Panel1 = tab.Left,
        Panel2 = tab.LeftCenter,
        Panel3 = tab.RightCenter,
        Panel4 = tab.Right,
        Columns = { tab.Left, tab.LeftCenter, tab.RightCenter, tab.Right },
        Flags = F,
        ESP = sharedEsp,
        ESPLib = espLib,
        AddTab = function(extraName, opts)
            return makeTab(extraName, opts)
        end,
        SaveConfig = function()
            configAction("__autohop", "overwrite")
        end,
        IsWindowOpened = isWindowOpened,
        Track = track,
        Connect = function(signal, fn)
            return track(signal:Connect(guard(name, fn)))
        end,
        Safe = function(fn)
            return guard(name, fn)
        end,
        Log = function(msg)
            log("[" .. name .. "] " .. tostring(msg))
        end,
    }

    local ok, res = try(name, rec.factory, ctx)
    if not ok or type(res) ~= "table" then
        tab.Right:Label("Module failed to start:")
        tab.Right:Label(ok and "module did not return an API table" or tostring(res))
        return false, name
    end
    if res.setEnabled then
        try(name, res.setEnabled, true)
    end
    mounted = { name = name, api = res }
    return true, tabName
end

local unloadAll = function() end
unloadAll = function()
    Gate.cancel = true
    if Gate.ui then pcall(Gate.ui.Destroy, Gate.ui) end
    Menu.ready = false
    if mounted and mounted.api and mounted.api.destroy then
        try(mounted.name, mounted.api.destroy)
    end
    if wmounted and wmounted.destroy then pcall(wmounted.destroy) end
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(conns)
    pcall(Generic.stop)
    if sharedEsp then pcall(sharedEsp.Destroy, sharedEsp) sharedEsp = nil end
    genv.flowedwtf, genv.flowedcats, genv.Morbity = nil, nil, nil
    if Win then
        pcall(function() Win:Destroy() end)
    end
end
genv.Morbity = {
    Unload = function()
        unloadAll()
    end,
    IsWindowOpened = isWindowOpened,
}

local function loadOxygen()
    if not loadstr then error("executor has no loadstring", 0) end
    local fn, e = loadstr(fetch(OXY.Path, URL.Library), "=MorbityLibrary")
    if not fn then error("MorbityLibrary compile error: " .. tostring(e), 0) end
    local lib = fn()
    if type(lib) ~= "table" or type(lib.CreateWindow) ~= "function" then error("MorbityLibrary did not return a table with CreateWindow", 0) end
    return lib
end

local function winCall(method, ...)
    if not Win then return false end
    local f = Win[method]
    if type(f) ~= "function" then
        warnOnce("win:" .. method, "MorbityLibrary Window has no :" .. method .. ", setting is not applied")
        return false
    end
    local ok, err = pcall(f, Win, ...)
    if not ok then report("Window", method .. ": " .. tostring(err)) end
    return ok
end

    local function listSavedConfigs()
        local out = {}
        if fsOk then
            local dir = CONFIG.Folder .. "/" .. tostring(PLACE_ID) .. "/" .. safeFileName(currentConfigModule)
            local okDir, dirExists = pcall(fs.isfolder, dir)
            if okDir and dirExists then
                local okList, files = pcall(fs.list, dir)
                if okList and type(files) == "table" then
                    for _, p in ipairs(files) do
                        local n = tostring(p):match("([^/\\]+)%.cfg$")
                        if n and n ~= "__autohop" then
                            out[#out + 1] = n
                        end
                    end
                end
            end
        end
        table.sort(out)
        return out
    end

    local function buildSettingsTab()
    currentConfigModule = currentConfigModule or "Global"
    local tab = makeTab("Settings", { tag = "Settings" })
    local menu = tab.Left
    menu:Header("Menu")
    menu:Keybind("Menu key", "menu_key", nil, toggleMenu)
    local cfgNameBox = menu:TextBox("Config name")
    local cfgDrop = menu:Dropdown("Configs", nil, listSavedConfigs(), {
        byName = true,
        onSelect = function(v)
            if v and v ~= "" then
                cfgNameBox.Text = tostring(v)
            end
        end,
    })
    local function refreshConfigs()
        cfgDrop:SetOptions(listSavedConfigs())
    end
    local statusLbl = menu:Label("Config: ready")
    setCfgStatus = function(t)
        statusLbl.Text = "Config: " .. tostring(t)
        winCall("Notify", { Title = "Config", Text = tostring(t), Duration = 2.5 })
    end
    menu:Button("Create config", function() configAction(cfgNameBox.Text, "create"); refreshConfigs() end)
    menu:Button("Overwrite config", function() configAction(cfgNameBox.Text, "overwrite"); refreshConfigs() end)
    menu:Button("Load config", function() configAction(cfgNameBox.Text, "load") end)
    menu:Button("Delete config", function() configAction(cfgNameBox.Text, "delete"); refreshConfigs() end)
    menu:Button("Refresh configs", refreshConfigs)
    menu:Button("Unload", function() unloadAll() end)
    local ui = menu:CollapsingHeader("Interface", true)
    ui:Input("Scale", "ui_scale", 0.3, 2, OXY.Scale, function(v) winCall("SetScale", v) end)
    ui:Separator()
    ui:Slider("Window transparency", "ui_transp", 0, 0.9, 2, 0.2, function(v) winCall("SetTransparency", v) end)
    ui:Separator()
    ui:Dropdown("Theme", "ui_theme", { "Default", "Midnight", "Purple", "Cyan", "Mono" }, {
        byName = true,
        default = "Default",
        onSelect = function(v) winCall("SetTheme", v) end,
    })
    ui:Separator()
    ui:Dropdown("Corner radius", "ui_corner", { "5", "10" }, {
        byName = true,
        default = "5",
        onSelect = function(v) winCall("SetCornerRadius", tonumber(v) or 5) end,
    })
    ui:Separator()
    ui:Toggle("Anonymous mode", "ui_anon", function(v) winCall("SetAnonymous", v) end, false)
    ui:Separator()
    local hud = ui:SubSection("HUD")
    hud:Toggle("Show modules ui", "ui_hud_modules", function(v) winCall("SetHud", "modules", v) end, Win:GetHud("modules"))
    hud:Toggle("Show watermark ui", "ui_hud_watermark", function(v) winCall("SetHud", "watermark", v) end, Win:GetHud("watermark"))
    menu:Label("Version: " .. tostring(CONFIG.Version) .. " | " .. "Developer: " .. tostring(CONFIG.Developer))
    menu:Label("Credit's - Images (Original background, icon): Moondiety, Interface inspiration: Kron")
    return tab
end

local function boot()
    ensureDirs()
    migrateLegacy()
    local okLib, lib = try("Boot", loadOxygen)
    if not okLib then
        warn("[ Morbity ] cannot start the UI: " .. tostring(lib))
        return
    end
    local gate = runKeyGate(lib)
    if not gate then return end
    compileModule(PLACE_ID, gate.tier)
    local okWin, w = try("Boot", function()
        return lib:CreateWindow({
            Name = CONFIG.Name,
            Username = LocalPlayer.DisplayName,
            Subscription = TIERS[gate.tier],
            IconAssetID = CONFIG.IconAssetID,
            IconColor = CONFIG.IconColor,
            BgAssetID = CONFIG.BgAssetID,
            BgColor = CONFIG.BgColor,
            Config = CONFIG,
            Scale = OXY.Scale,
            ResetOnSpawn = false,
            OnUnload = function() unloadAll() end,
        })
    end)
    if not okWin or not w then
        warn("[ Morbity ] MorbityLibrary CreateWindow failed: " .. tostring(w))
        return
    end
    Win = w

    local espPath = "#/Morbity/esp.lua"
    local okEsp, espErr = try("ESP", function()
        local chunk, e = loadstr(fetch(espPath, URL.Esp), "=MorbityESP")
        assert(chunk, e)
        espLib = chunk()
        sharedEsp = espLib.new({ Flags = F })
        sharedEsp:Start()
    end)
    if not okEsp then warn("[ Morbity ] ESP disabled: " .. tostring(espErr)) end

    local rec = Registry[PLACE_ID]
    log(("PlaceId %d -> %s"):format(PLACE_ID, rec and rec.entry.Name or "no module"))

    local modOk, firstTab = false, nil
    if rec and rec.factory then
        if fsOk then
            local hopPath = configPath(rec.entry.Name, "__autohop")
            local okF, exists = pcall(fs.isfile, hopPath)
            if okF and exists then
                local okRead, raw = pcall(fs.read, hopPath)
                if okRead and type(raw) == "string" then
                    local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
                    if okDec and type(data) == "table" and type(data.flags) == "table" then
                        for key, value in pairs(data.flags) do
                            local decoded = configDecode(value)
                            F[key] = decoded
                            Pending[key] = decoded
                        end
                        if Win.SetBinds then Win:SetBinds(data.binds) end
                    end
                end
                pcall(fs.del, hopPath)
            end
        end
        local mountCallOk, mountOk, mountTab = try("Boot", mountModule, rec)
        if mountCallOk then --2130
            modOk, firstTab = mountOk, mountTab
        else
            firstTab = rec.entry.TabName or rec.entry.Name
        end
    end



    if rec and modOk then mountWatermark(rec.entry) end

    local _note
    if not rec then
    	_note = "not supported"
    elseif modOk then
    	_note = rec.entry.Name
    elseif rec.err and rec.err:find("no release", 1, true) then
    	_note = rec.entry.Name .. ": locked"
    else
    	_note = rec.entry.Name .. ": error"
    end

    local _subText = TIERS[gate.tier] or "FREE"

    -- Обновляем только имя пользователя, не перезаписывая подписку.
    pcall(function()
        Win:SetUser(LocalPlayer.Name)
    end)

    local first = firstTab and Tabs[firstTab]
    if first then
        pcall(function() Win:SelectTab(first.obj) end)
    end
    Menu.ready = true
    log("ready")
end

task.spawn(function()
    local ok, err = xpcall(boot, function(e)
        return debug.traceback(tostring(e), 2) --2168
    end)
    if not ok then
        report("Boot", err)
    end
end)