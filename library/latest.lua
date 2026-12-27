--[[
    MorbityLibrary
    V2.5.0
    by onexlib
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")

local Library = {}; Library.__index = Library
local Window = {}; Window.__index = Window
local Tab = {}; Tab.__index = Tab

local CONFIG = {
	Name = "MorbityLibrary",
	ID = 1,
	Version = "v2.4.0",
	Developer = "onexlib",
	Folder = "MorbityLibrary",
	MenuKey = "KeyCode:RightShift",
	IconAssetID = "rbxassetid://136540917148238",
	IconColor = Color3.fromRGB(255, 255, 255),
	BgAssetID = "",
	BgColor = Color3.fromRGB(255, 255, 255),
}
Library.Config = CONFIG

local ROOT_FOLDER = "Morbity"
local SETTINGS_PATH = ROOT_FOLDER .. "/library.cfg"
local IMAGE_CACHE_DIR = ROOT_FOLDER .. "/cache"

local FS = {}
function FS.available()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
		and type(isfolder) == "function" and type(makefolder) == "function"
end
function FS.mkdirs(path)
	local cur = ""
	for seg in path:gmatch("[^/]+") do
		cur = cur == "" and seg or (cur .. "/" .. seg)
		if not isfolder(cur) then
			makefolder(cur)
		end
	end
end
function FS.readJson(path)
	if not FS.available() or not isfile(path) then
		return nil
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if ok and type(data) == "table" then
		return data
	end
	return nil
end
function FS.writeJson(path, data)
	return pcall(function()
		FS.mkdirs(path:match("^(.*)/[^/]*$"))
		writefile(path, HttpService:JSONEncode(data))
	end)
end

local function sanitizeName(s)
	s = tostring(s or ""):gsub('[\\/:*?"<>|%c]', ""):gsub("^%s+", ""):gsub("%s+$", "")
	return s
end

-- у каждого стиля свои сохранённые размер, масштаб и тема
local function settingsKey(conf)
	return tostring(conf.ID) .. (conf.Style == "Compact" and ":compact" or "")
end

local function parseKey(v)
	if typeof(v) == "EnumItem" then
		if v.Name == "None" or v.Name == "Unknown" then return nil end
		return v
	end
	if type(v) ~= "string" then
		return nil
	end
	local name = v:match("^KeyCode:(.+)$") or v
	if name == "None" or name == "Unknown" then return nil end
	local ok, key = pcall(function()
		return Enum.KeyCode[name]
	end)
	return ok and key or nil
end

local function encodeKey(k)
	return typeof(k) == "EnumItem" and ("KeyCode:" .. k.Name) or "KeyCode:None"
end


local function packUDim2(v)
	return { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset }
end
local function unpackUDim2(v)
	if type(v) ~= "table" or #v < 4 then return nil end
	return UDim2.new(tonumber(v[1]) or 0, tonumber(v[2]) or 0, tonumber(v[3]) or 0, tonumber(v[4]) or 0)
end

local placeNameCache
local function getPlaceName()
	if placeNameCache then
		return placeNameCache
	end
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	local name = ok and info and sanitizeName(info.Name) or ""
	placeNameCache = name ~= "" and name or "Place"
	return placeNameCache
end

local L = {
	WindowPosition = UDim2.new(0.104797393, 0, 0.256825954, 0),
	WindowSize = UDim2.new(0.372845829, 0, 0.427361012, 0),
	WindowAspect = 1.551,
	WindowPadding = 15,
	TitlebarHeight = 64,
	PlayerWidth = 0.2,
	-- больше RectSize = меньше картинка; Offset = 256 - RectSize / 2 держит центр
	IconRectOffset = Vector2.new(99, 99),
	IconRectSize = Vector2.new(314, 314),
	TabAnim = 0.45,
	HeaderH = 34,
	CollapseAnim = 0.3,
	Elem1 = 46,
	Elem2 = 70,
	SliderH = 62,
	TitleRow = 24,
	TitlePad = 10,
	ControlRow = 30,
	BarHeight = 20,
	PageGap = 8,
	ItemGap = 6,
	PagePad = 10,
	Radius = 5,
	Text = 18,
	TextSmall = 16,
	TabText = 16,
	TabGap = 5,
	DropPad = 5,
}
L.ButtonH = L.Elem1
L.DropH = L.Elem1
L.TabH = L.TitlebarHeight - 20
L.TabIcon = L.TabH - 10
L.BarInner = L.TitlebarHeight - 10
L.PlayerInner = L.TitlebarHeight - 20

local Themes = {
	Default = {
		Window = Color3.new(0.101960793, 0.113725498, 0.0784313753),
		Titlebar = Color3.new(0.113725491, 0.129411772, 0.0901960805),
		Content = Color3.new(0.113725491, 0.129411772, 0.0901960805),
		Panel = Color3.new(0.137254909, 0.152941182, 0.105882354),
		Element = Color3.new(0.137254909, 0.156862751, 0.0705882385),
		Label = Color3.new(0.137254909, 0.156862751, 0.0705882385),
		TabButton = Color3.new(0.156862751, 0.176470593, 0.121568635),
		Stroke = Color3.new(0.254901975, 0.254901975, 0.254901975),
		Scroll = Color3.new(0.254901975, 0.290196091, 0.129411772),
		Text = Color3.new(1, 1, 1),
		SubText = Color3.new(0.490196079, 0.490196079, 0.490196079),
		Accent = Color3.fromRGB(120, 145, 50),
		Knob = Color3.new(1, 1, 1),
		ActiveText = Color3.new(1, 1, 1),
		IconColor = Color3.fromRGB(229, 255, 176),
		BgColor = Color3.fromRGB(229, 255, 176),
	},
	Midnight = {
		Window = Color3.fromRGB(16, 20, 30),
		Titlebar = Color3.fromRGB(20, 26, 40),
		Content = Color3.fromRGB(20, 26, 40),
		Panel = Color3.fromRGB(25, 32, 48),
		Element = Color3.fromRGB(24, 34, 54),
		Label = Color3.fromRGB(24, 34, 54),
		TabButton = Color3.fromRGB(30, 40, 62),
		Stroke = Color3.fromRGB(64, 82, 118),
		Scroll = Color3.fromRGB(58, 110, 190),
		Text = Color3.fromRGB(240, 244, 255),
		SubText = Color3.fromRGB(130, 145, 175),
		Accent = Color3.fromRGB(70, 140, 255),
		Knob = Color3.new(1, 1, 1),
		ActiveText = Color3.new(1, 1, 1),
		IconColor = Color3.fromRGB(165, 205, 255),
		BgColor = Color3.fromRGB(165, 205, 255),
	},
	Purple = {
		Window = Color3.fromRGB(22, 18, 30),
		Titlebar = Color3.fromRGB(28, 22, 40),
		Content = Color3.fromRGB(28, 22, 40),
		Panel = Color3.fromRGB(34, 26, 48),
		Element = Color3.fromRGB(36, 24, 54),
		Label = Color3.fromRGB(36, 24, 54),
		TabButton = Color3.fromRGB(44, 32, 66),
		Stroke = Color3.fromRGB(92, 72, 128),
		Scroll = Color3.fromRGB(125, 78, 210),
		Text = Color3.fromRGB(248, 242, 255),
		SubText = Color3.fromRGB(150, 132, 178),
		Accent = Color3.fromRGB(155, 95, 255),
		Knob = Color3.new(1, 1, 1),
		ActiveText = Color3.new(1, 1, 1),
		IconColor = Color3.fromRGB(215, 180, 255),
		BgColor = Color3.fromRGB(215, 180, 255),
	},
	Cyan = {
		Window = Color3.fromRGB(14, 24, 28),
		Titlebar = Color3.fromRGB(18, 30, 36),
		Content = Color3.fromRGB(18, 30, 36),
		Panel = Color3.fromRGB(22, 38, 46),
		Element = Color3.fromRGB(20, 40, 48),
		Label = Color3.fromRGB(20, 40, 48),
		TabButton = Color3.fromRGB(26, 48, 58),
		Stroke = Color3.fromRGB(58, 108, 122),
		Scroll = Color3.fromRGB(40, 170, 190),
		Text = Color3.fromRGB(235, 252, 255),
		SubText = Color3.fromRGB(120, 165, 178),
		Accent = Color3.fromRGB(45, 200, 220),
		Knob = Color3.new(1, 1, 1),
		ActiveText = Color3.new(1, 1, 1),
		IconColor = Color3.fromRGB(160, 240, 250),
		BgColor = Color3.fromRGB(160, 240, 250),
	},
	Mono = {
		Window = Color3.fromRGB(18, 18, 18),
		Titlebar = Color3.fromRGB(24, 24, 24),
		Content = Color3.fromRGB(24, 24, 24),
		Panel = Color3.fromRGB(30, 30, 30),
		Element = Color3.fromRGB(32, 32, 32),
		Label = Color3.fromRGB(32, 32, 32),
		TabButton = Color3.fromRGB(42, 42, 42),
		Stroke = Color3.fromRGB(85, 85, 85),
		Scroll = Color3.fromRGB(120, 120, 120),
		Text = Color3.fromRGB(245, 245, 245),
		SubText = Color3.fromRGB(140, 140, 140),
		Accent = Color3.fromRGB(105, 105, 105),
		Knob = Color3.fromRGB(245, 245, 245),
		SliderKnob = Color3.fromRGB(245, 245, 245),
		ActiveText = Color3.new(1, 1, 1),
		IconColor = Color3.fromRGB(205, 205, 205),
		BgColor = Color3.fromRGB(195, 195, 195),
	},
}
Library.Themes = Themes
for _, t in pairs(Themes) do -- контейнер элементов: Element + 5 по каждому каналу
	local c, d = t.Element, 5 / 255
	t.Raised = Color3.new(math.min(1, c.R + d), math.min(1, c.G + d), math.min(1, c.B + d))
end

local Theme = {}
for k, v in pairs(Themes.Default) do
	Theme[k] = v
end
Theme.SliderKnob = Theme.SliderKnob or Theme.Knob

local FONT_MAIN = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
local FONT_TAB = FONT_MAIN
local FONT_ARROW = Font.new("rbxasset://fonts/families/SourceSansPro.json")

Library.AnimTime = 0.25
Library.EasingStyle = Enum.EasingStyle.Quint
Library.EasingDirection = Enum.EasingDirection.Out
Library.Scale = 0.75

local OPT_H, OPT_GAP, MAX_VISIBLE = 36, 4, 8

local function create(class, props, parent)
	local inst = Instance.new(class)
	if props then
		for k, v in pairs(props) do
			inst[k] = v
		end
	end
	inst.Parent = parent
	return inst
end

local function optional(class, props, parent)
	local ok, inst = pcall(Instance.new, class)
	if not ok or not inst then
		return nil
	end
	for k, v in pairs(props or {}) do
		pcall(function()
			inst[k] = v
		end)
	end
	inst.Parent = parent
	return inst
end

local function tw(inst, props, time)
	local info = TweenInfo.new(time or Library.AnimTime, Library.EasingStyle, Library.EasingDirection)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end

local function smooth(inst, props, time)
	local t = TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), props)
	t:Play()
	return t
end

local CornerRegistry = setmetatable({}, { __mode = "k" })

local function corner(parent, radius, opts)
	local c = Instance.new("UICorner")
	local r = radius or UDim.new(0, L.Radius)
	local ok = pcall(function()
		c.CornerRadius = r
	end)
	if not ok then
		c.TopLeftRadius, c.TopRightRadius, c.BottomLeftRadius, c.BottomRightRadius = r, r, r, r
	end
	c.Parent = parent
	if radius == nil or (type(opts) == "table" and opts.isSliderValue) then
		CornerRegistry[c] = { isSliderValue = type(opts) == "table" and opts.isSliderValue == true }
	end
	return c
end

local function setCornerRadiusOn(c, r)
	local ok = pcall(function()
		c.CornerRadius = r
	end)
	if not ok then
		c.TopLeftRadius, c.TopRightRadius, c.BottomLeftRadius, c.BottomRightRadius = r, r, r, r
	end
end

local function applyAllCorners(radiusValue)
	L.Radius = radiusValue
	for c, meta in pairs(CornerRegistry) do
		if c and c.Parent then
			if (meta.isSliderValue or meta.isSmallControl) and radiusValue == 10 then
				setCornerRadiusOn(c, UDim.new(0, 7))
			else
				setCornerRadiusOn(c, UDim.new(0, radiusValue))
			end
		end
	end
end

local function pad(parent, top, right, bottom, left)
	right = right or top
	bottom = bottom or top
	left = left or right
	return create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
	}, parent)
end

local function list(parent, fill, padding, halign, valign)
	return create("UIListLayout", {
		FillDirection = fill,
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Center,
		VerticalAlignment = valign or Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, padding),
	}, parent)
end

local function stroke(parent, transparency, color)
	if not color and transparency and transparency < 0.95 then transparency = 0.8 end
	return create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color or Theme.Stroke,
		Thickness = 1,
		Transparency = transparency,
	}, parent)
end

local function shadow(parent, blur, spread, transparency)
	return optional("UIShadow", {
		BlurRadius = UDim.new(0, blur),
		Color = Color3.new(0, 0, 0),
		Enabled = true,
		Inset = false,
		ShowBehindParent = true,
		Spread = spread,
		Transparency = transparency,
		ZIndex = -1,
	}, parent)
end

local function label(parent, props)
	local p = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = FONT_MAIN,
		TextColor3 = Theme.Text,
		TextSize = L.TextSmall,
		Text = "",
	}
	for k, v in pairs(props) do
		p[k] = v
	end
	return create("TextLabel", p, parent)
end

local function fire(cb, ...)
	if type(cb) ~= "function" then
		return
	end
	task.spawn(function(...)
		local ok, err = pcall(cb, ...)
		if not ok then
			warn("[MorbityLib] callback error: " .. tostring(err))
		end
	end, ...)
end

local function resolveParent(custom)
	if custom then
		return custom
	end
	if type(gethui) == "function" then
		local ok, r = pcall(gethui)
		if ok and r then
			return r
		end
	end
	local ok, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and core then
		local probe = Instance.new("Folder")
		local writable = pcall(function()
			probe.Parent = core
		end)
		probe:Destroy()
		if writable then
			return core
		end
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function round6(v)
	return math.floor(v * 1e6 + 0.5) / 1e6
end

local function fmt(v)
	if v == math.floor(v) then
		return string.format("%d", v)
	end
	return tostring(v)
end

local function trimString(s)
	return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function hashString(s)
	local h = 2166136261
	for i = 1, #s do
		h = (h * 31 + string.byte(s, i)) % 2147483647
	end
	return string.format("%08x_%d", h, #s)
end

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_MAP = {}
for i = 1, #B64_CHARS do
	B64_MAP[string.byte(B64_CHARS, i)] = i - 1
end

local function base64Decode(data)
	local clean = data:gsub("%s+", "")
	if type(crypt) == "table" and type(crypt.base64decode) == "function" then
		local ok, res = pcall(crypt.base64decode, clean)
		if ok and type(res) == "string" and #res > 0 then return res end
	end
	if type(base64_decode) == "function" then
		local ok, res = pcall(base64_decode, clean)
		if ok and type(res) == "string" and #res > 0 then return res end
	end
	if type(base64decode) == "function" then
		local ok, res = pcall(base64decode, clean)
		if ok and type(res) == "string" and #res > 0 then return res end
	end
	if type(syn) == "table" and type(syn.crypt) == "table" and type(syn.crypt.base64) == "table" and type(syn.crypt.base64.decode) == "function" then
		local ok, res = pcall(syn.crypt.base64.decode, clean)
		if ok and type(res) == "string" and #res > 0 then return res end
	end
	local out = {}
	local n = #clean
	local idx = 0
	for i = 1, n, 4 do
		local c1, c2, c3, c4 = string.byte(clean, i, i + 3)
		local v1 = B64_MAP[c1]
		local v2 = B64_MAP[c2]
		if not (v1 and v2) then break end
		local v3 = c3 and B64_MAP[c3] or nil
		local v4 = c4 and B64_MAP[c4] or nil
		local triple = v1 * 262144 + v2 * 4096 + (v3 or 0) * 64 + (v4 or 0)
		idx = idx + 1
		out[idx] = string.char(math.floor(triple / 65536) % 256)
		if v3 ~= nil then
			idx = idx + 1
			out[idx] = string.char(math.floor(triple / 256) % 256)
		end
		if v4 ~= nil then
			idx = idx + 1
			out[idx] = string.char(triple % 256)
		end
	end
	return table.concat(out)
end

local function detectImageExt(bytes, hint)
	if type(bytes) == "string" and #bytes >= 12 then
		if bytes:sub(1, 8) == "\137PNG\r\n\26\n" then return ".png" end
		if bytes:sub(1, 3) == "\255\216\255" then return ".jpg" end
		if bytes:sub(1, 4) == "GIF8" then return ".gif" end
		if bytes:sub(1, 4) == "RIFF" and bytes:sub(9, 12) == "WEBP" then return ".webp" end
	end
	if type(hint) == "string" then
		local h = hint:lower()
		if h:find("jpeg", 1, true) or h:find("jpg", 1, true) then return ".jpg" end
		if h:find("webp", 1, true) then return ".webp" end
		if h:find("gif", 1, true) then return ".gif" end
	end
	return ".png"
end

local function getAssetFromFile(path)
	local fn = getcustomasset or getsynasset
	if type(fn) ~= "function" then return nil end
	local ok, asset = pcall(fn, path)
	if ok and type(asset) == "string" and asset ~= "" then
		return asset
	end
	return nil
end

local function fetchUrlBytes(url)
	local ok, body = pcall(game.HttpGet, game, url)
	if ok and type(body) == "string" and #body > 0 then
		return body
	end
	if type(request) == "function" then
		local ok2, r = pcall(request, { Url = url, Method = "GET" })
		if ok2 and type(r) == "table" and r.StatusCode == 200 and type(r.Body) == "string" and #r.Body > 0 then
			return r.Body
		end
	end
	return nil
end

local function saveBytesToCache(key, bytes, extHint)
	if not FS.available() or type(bytes) ~= "string" or #bytes == 0 then
		return nil
	end
	local ext = detectImageExt(bytes, extHint)
	local path = IMAGE_CACHE_DIR .. "/" .. key .. ext
	local ok = pcall(function()
		FS.mkdirs(IMAGE_CACHE_DIR)
		if not isfile(path) then
			writefile(path, bytes)
		end
	end)
	if not ok then return nil end
	return getAssetFromFile(path)
end

local function resolveImageSource(src)
	if type(src) == "number" then
		return "rbxassetid://" .. tostring(src), false
	end
	if type(src) ~= "string" then
		return nil, false
	end
	local s = trimString(src)
	if s == "" then
		return nil, false
	end
	if s:match("^rbxassetid://") or s:match("^rbxasset://") or s:match("^http://www%.roblox%.com/asset") then
		return s, false
	end
	if s:match("^https?://") then
		return s, true
	end
	local mime, b64 = s:match("^data:image/([%w%+%-]+);base64,(.+)$")
	if b64 then
		local key = "b64_" .. hashString(b64)
		local bytes = base64Decode(b64)
		return saveBytesToCache(key, bytes, mime), false
	end
	local compact = s:gsub("%s+", "")
	if #compact >= 32 and compact:match("^[A-Za-z0-9+/=]+$") then
		local key = "b64_" .. hashString(compact)
		local bytes = base64Decode(compact)
		return saveBytesToCache(key, bytes), false
	end
	return s, false
end

local function applyImage(imgLabel, src)
	if not imgLabel or not imgLabel.Parent then return end
	local resolved, isUrl = resolveImageSource(src)
	if not resolved then
		imgLabel.Image = ""
		return
	end
	if not isUrl then
		imgLabel.Image = resolved
		return
	end
	task.spawn(function()
		local key = "url_" .. hashString(resolved)
		local extHint = resolved:match("%.([%a%d]+)%??") or resolved:match("%.([%a%d]+)$")
		local asset
		if FS.available() then
			for _, ext in ipairs({ ".png", ".jpg", ".webp", ".gif" }) do
				local cached = IMAGE_CACHE_DIR .. "/" .. key .. ext
				if isfile(cached) then
					asset = getAssetFromFile(cached)
					if asset then break end
				end
			end
		end
		if not asset then
			local bytes = fetchUrlBytes(resolved)
			if bytes then
				asset = saveBytesToCache(key, bytes, extHint)
			end
		end
		if asset and imgLabel.Parent then
			imgLabel.Image = asset
		end
	end)
end

local function measureText(text, size, font)
	local ok, w = pcall(function()
		local p = Instance.new("GetTextBoundsParams")
		p.Text, p.Font, p.Size, p.Width = text, font, size, 10000
		return TextService:GetTextBoundsAsync(p).X
	end)
	if ok and w then
		return math.ceil(w)
	end
	return math.ceil(#text * size * 0.55)
end

-- 1px линии и обводки при UIScale < 1 меньше экранного пикселя и пропадают, пока окно неподвижно
local hairs = setmetatable({}, { __mode = "k" })
local strokeBase = setmetatable({}, { __mode = "k" })

local watched = setmetatable({}, { __mode = "k" })
local lineScale = setmetatable({}, { __mode = "k" })

-- offset только целый (2px * 0.75 = 1.5), поэтому ровно 1 экранный пиксель задается долей родителя
local function sizeHair(inst, axis, scale)
	scale = lineScale[inst] or scale
	local parent = inst.Parent
	local length = parent and parent.AbsoluteSize[axis] or 0
	local unit
	if scale >= 1 then
		unit = UDim.new(0, 1)
	elseif length > 0 then
		unit = UDim.new(1 / length, 0)
	else
		unit = UDim.new(0, math.ceil(1 / scale - 0.001))
	end
	if axis == "Y" then
		inst.Size = UDim2.new(inst.Size.X.Scale, inst.Size.X.Offset, unit.Scale, unit.Offset)
	else
		inst.Size = UDim2.new(unit.Scale, unit.Offset, inst.Size.Y.Scale, inst.Size.Y.Offset)
	end
end

local function crispOne(inst, scale)
	local k = math.max(1, 1 / scale)
	if inst:IsA("UIStroke") then
		strokeBase[inst] = strokeBase[inst] or inst.Thickness
		inst.Thickness = strokeBase[inst] * k
	elseif inst:IsA("Frame") then
		local axis = hairs[inst]
		if not axis then
			local size = inst.Size
			if size.Y.Scale == 0 and size.Y.Offset == 1 then
				axis = "Y"
			elseif size.X.Scale == 0 and size.X.Offset == 1 then
				axis = "X"
			else
				return
			end
			hairs[inst] = axis
		end
		lineScale[inst] = scale
		sizeHair(inst, axis, scale)
		if not watched[inst] and inst.Parent then
			watched[inst] = true
			inst.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				sizeHair(inst, axis, lineScale[inst])
			end)
		end
	end
end

function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local self = setmetatable({ Tabs = {}, Flags = {}, _conns = {}, _flagObjs = {}, _cleanup = {}, Selected = nil }, Window)
	self._onUnload = cfg.OnUnload

	local conf = {}
	for k, v in pairs(CONFIG) do
		conf[k] = v
	end
	for k, v in pairs(cfg.Config or {}) do
		conf[k] = v
	end
	if cfg.Style then conf.Style = cfg.Style end
	self.Config = conf
	local saved = {}
	do
		local data = FS.readJson(SETTINGS_PATH)
		local entry = data and data[settingsKey(conf)]
		if type(entry) == "table" then
			saved = entry
		end
	end
	task.spawn(getPlaceName)

	local gui = create("ScreenGui", {
		Name = cfg.Name or "v2",
		DisplayOrder = 9999,
		Enabled = true,
		ResetOnSpawn = cfg.ResetOnSpawn ~= false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	pcall(function()
		gui.ClipToDeviceSafeArea = true
		gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.FullscreenExtension
		gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	end)
	self.Gui = gui
	self.Visible = true
	if saved.MenuKey ~= nil then
		self.ToggleKey = parseKey(saved.MenuKey)
	elseif cfg.ToggleKey ~= nil then
		self.ToggleKey = parseKey(cfg.ToggleKey)
	else
		self.ToggleKey = parseKey(conf.MenuKey) or Enum.KeyCode.RightShift
	end
	self._scaleValue = tonumber(saved.Scale) or tonumber(cfg.Scale) or Library.Scale
	self._transparency = tonumber(saved.Transparency) or tonumber(cfg.Transparency) or 0.2
	self._autoSaveWindowSize = saved.AutoSaveWindowSize ~= nil and saved.AutoSaveWindowSize == true or (saved.AutoSaveWindowSize == nil and cfg.AutoSaveWindowSize ~= false)

	local win = create("Frame", {
		Name = "Window",
		Active = true,
		BackgroundColor3 = Theme.Window,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Position = cfg.Position or L.WindowPosition,
		Size = (self._autoSaveWindowSize and saved.WindowSize and UDim2.new(saved.WindowSize.XS or 0, saved.WindowSize.XO or 900, saved.WindowSize.YS or 0, saved.WindowSize.YO or 600)) or cfg.Size or L.WindowSize,
		ZIndex = 1,
	}, gui)
	self._scale = create("UIScale", { Scale = self._scaleValue }, win)

	-- Невидимый щит под окном: перехватывает клики и наведение (hover), чтобы они не проходили на UI под меню,
	-- а Modal = true разблокирует курсор мыши, пока меню открыто.
	local inputSink = create("TextButton", {
		Name = "InputSink",
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Modal = true,
		Selectable = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(win.AbsolutePosition.X, win.AbsolutePosition.Y),
		Size = UDim2.fromOffset(win.AbsoluteSize.X, win.AbsoluteSize.Y),
		ZIndex = 0,
	}, gui)
	self._inputSink = inputSink

	local bgSrc = cfg.BgAssetID
	if bgSrc == nil then bgSrc = conf.BgAssetID end
	if bgSrc == nil then bgSrc = cfg.ImageBackground end
	if bgSrc == nil then bgSrc = conf.ImageBackground end
	local bgColor = cfg.BgColor or conf.BgColor or cfg.ImageColor or conf.ImageColor or Color3.fromRGB(255, 255, 255)
	local bgImage = create("ImageLabel", {
		Name = "BackgroundImage",
		BackgroundColor3 = Theme.Window,
		BackgroundTransparency = self._transparency,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Image = "",
		ImageColor3 = bgColor,
		ImageTransparency = tonumber(cfg.ImageTransparency) or 0,
		ScaleType = Enum.ScaleType.Crop, -- Slice без SliceCenter не растет больше самой картинки
		Position = UDim2.fromOffset(win.AbsolutePosition.X, win.AbsolutePosition.Y),
		Size = UDim2.fromOffset(win.AbsoluteSize.X, win.AbsoluteSize.Y),
		Visible = false,
		ZIndex = 0,
	}, gui)
	local bgCorner = corner(bgImage, UDim.new(0, L.Radius))
	self._bgImage = bgImage
	self._bgCorner = bgCorner
	self:SetBackground(bgSrc, bgColor)

	-- Свободный размер окна: ширина и высота изменяются независимо.
	-- Titlebar сохраняет фиксированную высоту, Content занимает оставшееся место.
	optional("UIBlur", {}, win)
	corner(win)
	-- тень всего окна (значения из шаблона); ShowBehindParent = false, чтобы не темнить полупрозрачный фон
	local windowShadow = optional("UIShadow", {
		BlurRadius = UDim.new(0, 45), Color = Color3.new(0, 0, 0), Enabled = true, Inset = false,
		ShowBehindParent = false, Spread = UDim2.fromScale(0.005, 0.005), Transparency = 0.5, ZIndex = -1,
	}, win)
	if not windowShadow then warn("[MorbityLibrary] UIShadow недоступен в этом клиенте - тени не будет") end
	list(win, Enum.FillDirection.Vertical, L.PageGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	pad(win, L.WindowPadding)
	self.Window = win

	local bar = create("Frame", {
		Name = "Titlebar",
		BackgroundColor3 = Theme.Titlebar,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, L.TitlebarHeight),
	}, win)
	pad(bar, 5)
	list(bar, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left)
	corner(bar)
	shadow(bar, 13, UDim2.new(0, -2, 0, -2), 0.5)

	local iconSrc = cfg.IconAssetID
	if iconSrc == nil then iconSrc = cfg.Icon end
	if iconSrc == nil then iconSrc = conf.IconAssetID end
	local iconColor = cfg.IconColor or conf.IconColor or Color3.fromRGB(255, 255, 255)
	local iconLabel = create("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Image = "",
		ImageColor3 = iconColor,
		ScaleType = Enum.ScaleType.Fit,
		LayoutOrder = 1,
		Size = UDim2.new(0, L.BarInner, 0, L.BarInner),
	}, bar)
	applyImage(iconLabel, iconSrc or "rbxassetid://136540917148238")
	self._iconLabel = iconLabel

	local tabsFrame = create("Frame", {
		Name = "Tabs",
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Size = UDim2.new(1 - L.PlayerWidth, -(L.BarInner + 20), 1, 0),
	}, bar)
	corner(tabsFrame)
	local tabScroll = create("ScrollingFrame", {
		Name = "ScrollingFrame",
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		HorizontalScrollBarInset = Enum.ScrollBarInset.None,
		ScrollBarImageColor3 = Theme.Stroke,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.new(1, 0, 1, 0),
	}, tabsFrame)
	list(tabScroll, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	pad(tabsFrame, 5)
	shadow(tabsFrame, 15, UDim2.new(0, -15, 0, -10), 0.7)
	self._tabScroll = tabScroll

	local player = create("Frame", {
		Name = "Player",
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Size = UDim2.new(L.PlayerWidth, 0, 1, 0),
	}, bar)
	corner(player)
	list(player, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Left)
	pad(player, 5)
	local avatar = create("ImageLabel", {
		Name = "PlayerAvatar",
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Size = UDim2.new(0, L.PlayerInner, 0, L.PlayerInner),
	}, player)
	corner(avatar)
	local anonIcon = label(avatar, {
		Name = "AnonymousIcon", Text = "◉", TextSize = 25,
		Size = UDim2.fromScale(1, 1), Visible = false,
		TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
	})
	self._anonIcon = anonIcon

	local info = create("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Size = UDim2.new(1, -(L.PlayerInner + 5), 1, 0),
	}, player)
	local lp = Players.LocalPlayer
	local nameLabel = label(info, {
		Name = "Username",
		Text = cfg.Username or (lp and (lp.DisplayName or lp.Name)) or "Username",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, 0, 0.5, 0),
	})
	local subLabel = label(info, {
		Name = "Subscription",
		Text = cfg.Subscription or cfg.Lifetime or "Subscription",
		TextSize = 13,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, 0, 0.498334676, 0),
		Size = UDim2.new(1, 0, 0.5, 0),
	})
	pad(nameLabel, 4, 4, 0, 8)
	pad(subLabel, 0, 4, 4, 8)
	shadow(player, 15, UDim2.new(0, -5, 0, -5), 0.7)
	self._nameLabel, self._subLabel = nameLabel, subLabel
	self._player, self._info, self._infoSize = player, info, info.Size

	if lp then
		task.spawn(function()
			local ok, content = pcall(function()
				return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if ok and content then
				avatar.Image = content
			end
		end)
	end

	stroke(bar, 0.85)

	local content = create("Frame", {
		Name = "Content",
		Active = true,
		BackgroundColor3 = Theme.Content,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 1, -(L.TitlebarHeight + L.PageGap)),
	}, win)
	corner(content)
	shadow(content, 13, UDim2.new(0, -2, 0, -2), 0.5)
	stroke(content, 0.85)
	self._content = content
	self._bar, self._avatar = bar, avatar
	self._realName = nameLabel.Text
	self._anon = cfg.Anonymous == true
	self._cornerRadius = tonumber(saved.CornerRadius) or tonumber(cfg.CornerRadius) or L.Radius
	self._themeName = saved.Theme or cfg.Theme or "Default"
	if self._themeName == "Olive" then self._themeName = "Default" end
	self._searchEnabled = cfg.Search ~= false
	self._searchHeight = self._searchEnabled and 40 or 0
	self._searchQuery = ""

	if self._searchEnabled then
		local searchBar = create("Frame", {
			Name = "SearchBar",
			Active = true,
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			Position = UDim2.new(0, L.PagePad, 0, 8),
			Size = UDim2.new(1, -L.PagePad * 2, 0, 26),
			ZIndex = 15,
		}, content)
		corner(searchBar)
		stroke(searchBar, 0.85)
		local searchBox = create("TextBox", {
			Name = "SearchInput",
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor3 = Theme.SubText,
			ClearTextOnFocus = false,
			FontFace = FONT_MAIN,
			TextSize = 14,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(1, -36, 1, 0),
			ZIndex = 6,
		}, searchBar)
		local clearBtn = create("TextButton", {
			Name = "Clear",
			Text = "×",
			FontFace = FONT_MAIN,
			TextSize = 16,
			TextColor3 = Theme.SubText,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -4, 0.5, 0),
			Size = UDim2.new(0, 22, 0, 22),
			Visible = false,
			ZIndex = 6,
		}, searchBar)
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			clearBtn.Visible = searchBox.Text ~= ""
			self:SetSearchQuery(searchBox.Text)
		end)
		clearBtn.MouseButton1Click:Connect(function()
			searchBox.Text = ""
		end)
		self._searchBar = searchBar
		self._searchBox = searchBox
	end

	-- Notifications container (bottom-right)
	local notifyHost = create("Frame", {
		Name = "Notifications",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.new(0, 260, 1, -24),
		ZIndex = 200,
	}, content)
	list(notifyHost, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
	self._notifyHost = notifyHost

	-- Tooltip label
	local tooltipFrame = create("Frame", {
		Name = "Tooltip",
		BackgroundColor3 = Theme.Window,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		Visible = false,
		ZIndex = 300,
	}, gui)
	corner(tooltipFrame, UDim.new(0, 6))
	stroke(tooltipFrame, 0.5)
	pad(tooltipFrame, 5, 9, 5, 9)
	local tooltipText = label(tooltipFrame, {
		Name = "Text",
		Text = "",
		TextSize = 13,
		TextColor3 = Theme.Text,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 301,
	})
	self._tooltipFrame = tooltipFrame
	self._tooltipText = tooltipText
	self._tooltipActive = false

	-- Context menu frame
	local ctxFrame = create("Frame", {
		Name = "ContextMenu",
		BackgroundColor3 = Theme.Window,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromOffset(150, 0),
		Visible = false,
		ZIndex = 350,
	}, gui)
	corner(ctxFrame, UDim.new(0, 6))
	stroke(ctxFrame, 0.5)
	pad(ctxFrame, 4)
	list(ctxFrame, Enum.FillDirection.Vertical, 2, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	self._ctxFrame = ctxFrame

	self:_connect(UserInputService.InputChanged, function(input)
		if self._tooltipActive and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			tooltipFrame.Position = UDim2.fromOffset(input.Position.X + 14, input.Position.Y + 14)
		end
	end)
	self:_connect(UserInputService.InputBegan, function(input)
		if ctxFrame.Visible and input.UserInputType == Enum.UserInputType.MouseButton1 then
			local pos = input.Position
			local ap, as = ctxFrame.AbsolutePosition, ctxFrame.AbsoluteSize
			if pos.X < ap.X or pos.X > ap.X + as.X or pos.Y < ap.Y or pos.Y > ap.Y + as.Y then
				self:HideContextMenu()
			end
		end
	end)

	self:SetTransparency(self._transparency)
	if self._anon then self:_refreshUser() end
	if self._cornerRadius ~= L.Radius then
		self:SetCornerRadius(self._cornerRadius)
	end
	if self._themeName and self._themeName ~= "Default" and Themes[self._themeName] then
		self:SetTheme(self._themeName)
	end

	bar.Active = true
	local dragging, dragStart, startPos = false, Vector2.zero, win.Position
	local function guiSize()
		local s = gui.AbsoluteSize
		if s.X > 0 and s.Y > 0 then
			return s
		end
		local cam = workspace.CurrentCamera
		return cam and cam.ViewportSize or Vector2.new(1920, 1080)
	end
	local function beginDrag(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			dragging = true
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = win.Position
		end
	end
	for _, handle in ipairs({ bar, tabsFrame, tabScroll, player, bar:FindFirstChild("Icon") }) do
		if handle then
			handle.InputBegan:Connect(beginDrag)
		end
	end
	self:_connect(UserInputService.InputChanged, function(input)
		if not dragging then
			return
		end
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
			local d = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			local vp = guiSize()
			local nx = math.clamp(startPos.X.Scale + d.X / vp.X, 0, 1)
			local ny = math.clamp(startPos.Y.Scale + d.Y / vp.Y, 0, 1)
			tw(win, { Position = UDim2.new(nx, startPos.X.Offset, ny, startPos.Y.Offset) }, 0.06)
		end
	end)
	self:_connect(UserInputService.InputEnded, function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			if dragging and self._autoSaveWindowSize then self:_saveSettings() end
			dragging = false
		end
	end)

	-- Resize handles вынесены в отдельный слой ScreenGui, чтобы UIListLayout окна
	-- не учитывал их как элементы содержимого и не сдвигал Content вниз.
	local MIN_WINDOW_SIZE = Vector2.new(
		tonumber(cfg.MinWidth) or 700,
		tonumber(cfg.MinHeight) or 500
	)
	local RESIZE_THICKNESS = 10 -- по 5px внутрь и наружу
	local resizing, resizeMode = false, nil
	local resizeStart, resizeStartSize, resizeStartPos
	local resizeScale = 1

	local resizeLayer = create("Frame", {
		Name = "ResizeLayer",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Position = UDim2.fromOffset(win.AbsolutePosition.X, win.AbsolutePosition.Y),
		Size = UDim2.fromOffset(win.AbsoluteSize.X, win.AbsoluteSize.Y),
		ZIndex = 100,
	}, gui)

	local function syncResizeLayer()
		local ap, as = win.AbsolutePosition, win.AbsoluteSize
		if inputSink.Parent then
			inputSink.Position = UDim2.fromOffset(ap.X, ap.Y)
			inputSink.Size = UDim2.fromOffset(as.X, as.Y)
		end
		if bgImage.Parent then
			bgImage.Position = UDim2.fromOffset(ap.X, ap.Y)
			bgImage.Size = UDim2.fromOffset(as.X, as.Y)
			if bgCorner and bgCorner.Parent then
				bgCorner.CornerRadius = UDim.new(0, L.Radius * (self._scale and self._scale.Scale or 1))
			end
		end
		if not resizeLayer.Parent then return end
		resizeLayer.Position = UDim2.fromOffset(ap.X, ap.Y)
		resizeLayer.Size = UDim2.fromOffset(as.X, as.Y)
	end
	self:_connect(win:GetPropertyChangedSignal("AbsolutePosition"), syncResizeLayer)
	self:_connect(win:GetPropertyChangedSignal("AbsoluteSize"), syncResizeLayer)
	self:_connect(gui:GetPropertyChangedSignal("AbsoluteSize"), syncResizeLayer)

	local function saveWindowSize()
		if not self._autoSaveWindowSize then return end
		local sc = math.max(self._scale.Scale, 0.01)
		self._savedWindowSize = { XS = 0, XO = math.floor(win.AbsoluteSize.X / sc + 0.5), YS = 0, YO = math.floor(win.AbsoluteSize.Y / sc + 0.5) }
		self:_saveSettings()
	end

	local resizeHandles = {
		{ Name = "Top",         X = 0, Y = 0, W = 1, H = 0 },
		{ Name = "Bottom",      X = 0, Y = 1, W = 1, H = 0 },
		{ Name = "Left",        X = 0, Y = 0, W = 0, H = 1 },
		{ Name = "Right",       X = 1, Y = 0, W = 0, H = 1 },
		{ Name = "TopLeft",     X = 0, Y = 0, W = 0, H = 0 },
		{ Name = "TopRight",    X = 1, Y = 0, W = 0, H = 0 },
		{ Name = "BottomLeft",  X = 0, Y = 1, W = 0, H = 0 },
		{ Name = "BottomRight", X = 1, Y = 1, W = 0, H = 0 },
	}

	local function beginResize(input, mode)
		local inputType = input.UserInputType
		if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
			return
		end

		resizing = true
		dragging = false
		resizeMode = mode
		resizeStart = Vector2.new(input.Position.X, input.Position.Y)
		resizeScale = math.max(tonumber(self._scale and self._scale.Scale) or 1, 0.01)
		-- AbsoluteSize уже учитывает UIScale; Size/Offset — нет.
		resizeStartSize = Vector2.new(win.Size.X.Offset, win.Size.Y.Offset)
		if win.Size.X.Scale ~= 0 or win.Size.Y.Scale ~= 0 then
			resizeStartSize = Vector2.new(
				win.AbsoluteSize.X / resizeScale,
				win.AbsoluteSize.Y / resizeScale
			)
		end
		resizeStartPos = win.Position
	end

	for _, data in ipairs(resizeHandles) do
		local isCorner = data.W == 0 and data.H == 0
		local handle = create("TextButton", {
			Name = "Resize_" .. data.Name,
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = true,
			Selectable = false,
			ZIndex = 101,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(data.X, data.Y),
			Size = isCorner
				and UDim2.fromOffset(RESIZE_THICKNESS, RESIZE_THICKNESS)
				or (data.W == 1
					and UDim2.new(1, -RESIZE_THICKNESS, 0, RESIZE_THICKNESS)
					or UDim2.new(0, RESIZE_THICKNESS, 1, -RESIZE_THICKNESS)),
		}, resizeLayer)

		if data.Name == "Top" or data.Name == "Bottom" then
			handle.Position = UDim2.new(0.5, 0, data.Y, 0)
		elseif data.Name == "Left" or data.Name == "Right" then
			handle.Position = UDim2.new(data.X, 0, 0.5, 0)
		end

		handle.InputBegan:Connect(function(input)
			beginResize(input, data.Name)
		end)
	end

	self:_connect(UserInputService.InputChanged, function(input)
		if not resizing then return end
		local inputType = input.UserInputType
		if inputType ~= Enum.UserInputType.MouseMovement and inputType ~= Enum.UserInputType.Touch then
			return
		end

		local delta = (Vector2.new(input.Position.X, input.Position.Y) - resizeStart) / resizeScale
		local mode = resizeMode
		local width, height = resizeStartSize.X, resizeStartSize.Y
		local posX, posY = resizeStartPos.X, resizeStartPos.Y

		if mode:find("Right") then width = width + delta.X end
		if mode:find("Left") then
			width = width - delta.X
			posX = UDim.new(resizeStartPos.X.Scale, resizeStartPos.X.Offset + delta.X)
		end
		if mode:find("Bottom") then height = height + delta.Y end
		if mode:find("Top") then
			height = height - delta.Y
			posY = UDim.new(resizeStartPos.Y.Scale, resizeStartPos.Y.Offset + delta.Y)
		end

		local minW, minH = MIN_WINDOW_SIZE.X, MIN_WINDOW_SIZE.Y
		if width < minW then width = minW end
		if height < minH then height = minH end
		-- При ресайзе сверху/слева фиксируем противоположную границу.
		if mode:find("Left") then
			posX = UDim.new(resizeStartPos.X.Scale, resizeStartPos.X.Offset + resizeStartSize.X - width)
		end
		if mode:find("Top") then
			posY = UDim.new(resizeStartPos.Y.Scale, resizeStartPos.Y.Offset + resizeStartSize.Y - height)
		end

		win.Position = UDim2.new(posX.Scale, posX.Offset, posY.Scale, posY.Offset)
		win.Size = UDim2.fromOffset(width, height)
		syncResizeLayer()
	end)

	self:_connect(UserInputService.InputEnded, function(input)
		local inputType = input.UserInputType
		if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
			if resizing then saveWindowSize() end
			resizing = false
			resizeMode = nil
		end
	end)

	self:_connect(UserInputService.InputBegan, function(input, processed)
		if processed or self._binding or not self.ToggleKey then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end)

	gui.Parent = resolveParent(cfg.Parent)
	self:_connect(win.DescendantAdded, function(inst)
		task.defer(crispOne, inst, self._scale.Scale)
	end)
	task.defer(function()
		if gui.Parent then self:_crisp() end
		if gui.Parent then syncResizeLayer() end
	end)
	-- Разблокируем мышь и выводим курсор поверх при открытом меню
	pcall(function()
		self._prevMouseBehavior = UserInputService.MouseBehavior
		self._prevMouseIcon = UserInputService.MouseIconEnabled
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	end)
	self:_connect(game:GetService("RunService").RenderStepped, function()
		if self.Visible and self.Gui and self.Gui.Parent then
			if self._blockInput ~= false and UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
				pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
			end
			if not UserInputService.MouseIconEnabled then
				pcall(function() UserInputService.MouseIconEnabled = true end)
			end
		end
	end)
	if cfg.Settings ~= false then
		self:AddSettingsTab(cfg.SettingsTab)
	end
	return self
end

function Window:_connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(self._conns, c)
	return c
end

function Window:_refreshUser()
	self._nameLabel.Text = self._anon and "Anonymous" or self._realName
	self._avatar.Parent = self._player
	self._avatar.ImageTransparency = self._anon and 1 or 0
	if self._anonIcon then self._anonIcon.Visible = self._anon end
	self._info.Size = self._infoSize
end

function Window:SetUser(name, subscription)
	if name then
		self._realName = name
	end
	if subscription then
		self._subLabel.Text = subscription
	end
	self:_refreshUser()
end

function Window:SetAnonymous(state)
	self._anon = state == true
	self:_refreshUser()
end

function Window:SetCornerRadius(r)
	r = tonumber(r) or 5
	if r >= 8 then r = 10 else r = 5 end
	self._cornerRadius = r
	applyAllCorners(r)
	if self._bgCorner and self._bgCorner.Parent then
		setCornerRadiusOn(self._bgCorner, UDim.new(0, r * (self._scale and self._scale.Scale or 1)))
	end
	self:_saveSettings()
end

function Window:GetThemes()
	local names = { "Default", "Cyan", "Midnight", "Mono", "Purple" }
	local extra = {}
	for k in pairs(Themes) do
		if not table.find(names, k) then
			extra[#extra + 1] = k
		end
	end
	table.sort(extra)
	for _, k in ipairs(extra) do
		names[#names + 1] = k
	end
	return names
end

function Window:SetTheme(nameOrTable)
	if nameOrTable == "Olive" then nameOrTable = "Default" end
	local preset = type(nameOrTable) == "table" and nameOrTable or Themes[tostring(nameOrTable)]
	if not preset then return end
	if type(nameOrTable) == "string" then
		self._themeName = nameOrTable
	end
	local old = {}
	for k, v in pairs(Theme) do old[k] = v end
	for k, v in pairs(preset) do
		if typeof(v) == "Color3" then
			Theme[k] = v
		end
	end
	Theme.SliderKnob = preset.SliderKnob or preset.Knob or Theme.SliderKnob
	if self.Window then self.Window.BackgroundColor3 = Theme.Window end
	if self._bgImage then
		self._bgImage.BackgroundColor3 = Theme.Window
		if Theme.BgColor then
			self._bgImage.ImageColor3 = Theme.BgColor
		end
	end
	if self._iconLabel and Theme.IconColor then
		self._iconLabel.ImageColor3 = Theme.IconColor
	end
	if self._bar then self._bar.BackgroundColor3 = Theme.Titlebar end
	if self._content then self._content.BackgroundColor3 = Theme.Content end
	if self._searchBar then self._searchBar.BackgroundColor3 = Theme.Panel end
	if self._tooltipFrame then self._tooltipFrame.BackgroundColor3 = Theme.Window end
	if self._ctxFrame then self._ctxFrame.BackgroundColor3 = Theme.Window end

	-- каждое свойство перекрашивается по своим ролям темы, чтобы одинаковые цвета разных ролей не путались
	local function remap(inst, prop, keys)
		local current = inst[prop]
		if typeof(current) ~= "Color3" then return end
		for _, key in ipairs(keys) do
			local a = old[key]
			if a and math.abs(current.R - a.R) < 0.003 and math.abs(current.G - a.G) < 0.003 and math.abs(current.B - a.B) < 0.003 then
				inst[prop] = Theme[key]
				return key
			end
		end
	end
	local backgrounds = { "Raised", "Element", "Panel", "TabButton", "Accent", "Label", "Titlebar", "Content", "Window", "Stroke", "SubText", "Text", "Scroll" }
	for _, inst in ipairs(self.Gui:GetDescendants()) do
		if inst:IsA("GuiObject") then
			if inst.Name == "Knob" then
				inst.BackgroundColor3 = inst.Position.X.Scale > 0.5 and Theme.Knob or Theme.SubText
			elseif inst.Name == "SliderKnob" then
				inst.BackgroundColor3 = Theme.SliderKnob
			else
				remap(inst, "BackgroundColor3", backgrounds)
			end
			if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
				local key = remap(inst, "TextColor3", { "Text", "SubText", "ActiveText", "Accent" })
				-- текст прямо на акцентной заливке
				if key == "Text" and inst.BackgroundTransparency < 1 and inst.BackgroundColor3 == Theme.Accent then
					inst.TextColor3 = Theme.ActiveText
				end
				if inst:IsA("TextBox") then remap(inst, "PlaceholderColor3", { "SubText" }) end
			elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
				remap(inst, "ImageColor3", { "SubText", "Accent", "IconColor", "BgColor" })
			end
			if inst:IsA("ScrollingFrame") then
				remap(inst, "ScrollBarImageColor3", { "Scroll", "Stroke" })
			end
		elseif inst:IsA("UIStroke") then
			remap(inst, "Color", { "Stroke", "Accent" })
		end
	end
	self:_saveSettings()
end

function Window:ShowTooltip(text)
	if not self._tooltipFrame or not text or text == "" then return end
	self._tooltipText.Text = tostring(text)
	local pos = UserInputService:GetMouseLocation()
	self._tooltipFrame.Position = UDim2.fromOffset(pos.X + 14, pos.Y + 14)
	self._tooltipFrame.Visible = true
	self._tooltipActive = true
end

function Window:HideTooltip()
	if not self._tooltipFrame then return end
	self._tooltipActive = false
	self._tooltipFrame.Visible = false
end

function Window:HideContextMenu()
	if not self._ctxFrame then return end
	self._ctxFrame.Visible = false
end

function Window:ShowContextMenu(items, pos)
	if not self._ctxFrame or type(items) ~= "table" or #items == 0 then return end
	for _, c in ipairs(self._ctxFrame:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	for i, item in ipairs(items) do
		local b = create("TextButton", {
			Name = "Item_" .. i,
			Text = tostring(item.Name or item[1] or ""),
			FontFace = FONT_MAIN,
			TextSize = 13,
			TextColor3 = item.Color or Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
			BackgroundColor3 = Theme.TabButton,
			BackgroundTransparency = 0.7,
			BorderSizePixel = 0,
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 26),
			ZIndex = 351,
		}, self._ctxFrame)
		corner(b, UDim.new(0, 4))
		pad(b, 0, 8, 0, 8)
		b.MouseEnter:Connect(function()
			tw(b, { BackgroundTransparency = 0.2, BackgroundColor3 = Theme.Accent }, 0.1)
		end)
		b.MouseLeave:Connect(function()
			tw(b, { BackgroundTransparency = 0.7, BackgroundColor3 = Theme.TabButton }, 0.1)
		end)
		b.MouseButton1Click:Connect(function()
			self:HideContextMenu()
			fire(item.Callback or item[2])
		end)
	end
	local p = pos or (UserInputService:GetMouseLocation() - game:GetService("GuiService"):GetGuiInset())
	self._ctxFrame.Position = UDim2.fromOffset(p.X, p.Y - 15)
	self._ctxFrame.Visible = true
end

function Window:Notify(cfg, duration)
	if not self._notifyHost then return end
	if type(cfg) == "string" then
		cfg = { Text = cfg, Duration = duration }
	end
	cfg = cfg or {}
	local kindColors = {
		info = Theme.Accent,
		ok = Color3.fromRGB(110, 220, 120),
		warn = Color3.fromRGB(240, 190, 75),
		error = Color3.fromRGB(245, 95, 95),
	}
	local accent = kindColors[cfg.Kind or "info"] or Theme.Accent
	local dur = tonumber(cfg.Duration) or 3
	local card = create("Frame", {
		Name = "Toast",
		BackgroundColor3 = Theme.Window,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		ZIndex = 201,
	}, self._notifyHost)
	corner(card, UDim.new(0, math.min(L.Radius, 10)))
	local st = stroke(card, 1, accent)
	pad(card, 8, 12, 8, 12)
	list(card, Enum.FillDirection.Vertical, 2, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local titleLbl
	if cfg.Title and tostring(cfg.Title) ~= "" then
		titleLbl = label(card, {
			Text = tostring(cfg.Title),
			TextSize = 14,
			TextColor3 = accent,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			LayoutOrder = 1,
			ZIndex = 202,
		})
	end
	local bodyLbl = label(card, {
		Text = tostring(cfg.Text or ""),
		TextSize = 13,
		TextColor3 = Theme.Text,
		TextTransparency = 1,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = 2,
		ZIndex = 202,
	})
	tw(card, { BackgroundTransparency = 0.08 }, 0.2)
	tw(st, { Transparency = 0.35 }, 0.2)
	if titleLbl then tw(titleLbl, { TextTransparency = 0 }, 0.2) end
	tw(bodyLbl, { TextTransparency = 0 }, 0.2)
	task.delay(dur, function()
		if not card.Parent then return end
		tw(card, { BackgroundTransparency = 1 }, 0.25)
		tw(st, { Transparency = 1 }, 0.25)
		if titleLbl then tw(titleLbl, { TextTransparency = 1 }, 0.25) end
		tw(bodyLbl, { TextTransparency = 1 }, 0.25)
		task.delay(0.28, function()
			if card.Parent then card:Destroy() end
		end)
	end)
end

function Window:SetSearchQuery(query)
	local q = tostring(query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	self._searchQuery = q
	local tab = self.Selected
	if not tab or not tab.Page then return end
	local function matchesText(inst)
		if inst:IsA("TextLabel") and inst.Text ~= "" and inst.Text:lower():find(q, 1, true) then
			return true
		end
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("TextLabel") and (d.Name == "Title" or d.Name == "Label" or d.Name == "Text") and d.Text ~= "" then
				if d.Text:lower():find(q, 1, true) then
					return true
				end
			elseif d:IsA("TextButton") and d.Name == "Button" and d.Text ~= "" then
				if d.Text:lower():find(q, 1, true) then
					return true
				end
			end
		end
		return false
	end
	local function filterContainer(container)
		local anyVisible = false
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("GuiObject") and child.Name ~= "Spacer" then
				if q == "" then
					child.Visible = true
					anyVisible = true
					if child.Name == "Section" then
						local body = child:FindFirstChild("Body")
						local content = body and body:FindFirstChild("Content")
						if content then filterContainer(content) end
					elseif child.Name == "CollapsingSection" then
						local content = child:FindFirstChild("Content")
						if content then filterContainer(content) end
					end
				elseif child.Name == "Section" then
					local body = child:FindFirstChild("Body")
					local content = body and body:FindFirstChild("Content")
					local childMatch = content and filterContainer(content) or false
					child.Visible = childMatch
					if childMatch then anyVisible = true end
				elseif child.Name == "CollapsingSection" then
					local content = child:FindFirstChild("Content")
					local childMatch = content and filterContainer(content) or false
					local head = child:FindFirstChild("Header")
					local headMatch = head and matchesText(head) or false
					child.Visible = childMatch or headMatch
					if child.Visible then anyVisible = true end
				else
					local ok = matchesText(child)
					child.Visible = ok
					if ok then anyVisible = true end
				end
			end
		end
		return anyVisible
	end
	filterContainer(tab.Page)
end

function Window:SetBackground(src, color)
	if not self._bgImage then return end
	if typeof(color) == "Color3" then
		self._bgImage.ImageColor3 = color
	end
	local hasSrc = (type(src) == "number") or (type(src) == "string" and trimString(src) ~= "")
	self._bgImage.Visible = hasSrc
	if hasSrc then
		applyImage(self._bgImage, src)
	else
		self._bgImage.Image = ""
	end
	if self._bar and self._content then
		self:SetTransparency(self._transparency)
	end
end

function Window:SetTransparency(v)
	v = math.clamp(tonumber(v) or 0.2, 0, 1)
	local d = v - 0.2
	self._transparency = v
	if self._bgImage and self._bgImage.Visible then
		self.Window.BackgroundTransparency = 1
		self._bgImage.BackgroundTransparency = v
	else
		self.Window.BackgroundTransparency = v
	end
	self._bar.BackgroundTransparency = math.clamp(0.5 + d, 0, 1)
	self._content.BackgroundTransparency = math.clamp(0.5 + d, 0, 1)
end

function Window:_crisp()
	for _, inst in ipairs(self.Window:GetDescendants()) do
		crispOne(inst, self._scale.Scale)
	end
end

function Window:SetScale(scale)
	scale = math.clamp(tonumber(scale) or Library.Scale, 0.5, 1.5)
	self._scaleValue = scale
	self._scale.Scale = scale
	self:_crisp()
end

function Window:SetVisible(state)
	state = state == true
	if self.Visible == state then return end
	self.Visible = state
	self._fadeToken = (self._fadeToken or 0) + 1
	local token = self._fadeToken
	-- базовые значения снимаем заново, только если меню полностью видно
	if not state and not self._fading then self._fadeBase = nil end
	self._fading = true
	local targets = {}
	local function remember(inst, property)
		local ok, value = pcall(function() return inst[property] end)
		if not ok or type(value) ~= "number" then return end
		self._fadeBase = self._fadeBase or {}
		self._fadeBase[inst] = self._fadeBase[inst] or {}
		if self._fadeBase[inst][property] == nil then
			self._fadeBase[inst][property] = value
		end
		local base = self._fadeBase[inst][property]
		pcall(function() inst[property] = state and 1 or base end)
		table.insert(targets, { Instance = inst, Property = property, Value = state and base or 1 })
	end
	if self._inputSink then
		self._inputSink.Visible = state
		self._inputSink.Modal = state
	end
	if state then
		pcall(function()
			self._prevMouseBehavior = UserInputService.MouseBehavior
			self._prevMouseIcon = UserInputService.MouseIconEnabled
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = true
		end)
	else
		pcall(function()
			if self._prevMouseBehavior ~= nil then
				UserInputService.MouseBehavior = self._prevMouseBehavior
			end
			if self._prevMouseIcon ~= nil then
				UserInputService.MouseIconEnabled = self._prevMouseIcon
			end
		end)
	end
	if state then self.Gui.Enabled = true end
	for _, inst in ipairs(self.Gui:GetDescendants()) do
		if inst:IsA("GuiObject") then
			remember(inst, "BackgroundTransparency")
			if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then remember(inst, "TextTransparency") end
			if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then remember(inst, "ImageTransparency") end
			if inst:IsA("ScrollingFrame") then remember(inst, "ScrollBarImageTransparency") end
		elseif inst.ClassName == "UIStroke" or inst.ClassName == "UIShadow" then
			remember(inst, "Transparency")
		end
	end
	for _, item in ipairs(targets) do
		tw(item.Instance, { [item.Property] = item.Value }, Library.AnimTime)
	end
	task.delay(Library.AnimTime + 0.03, function()
		if self._fadeToken ~= token then return end
		if state then
			self._fading = false
		elseif self.Gui.Parent then
			self.Gui.Enabled = false
		end
	end)
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:SetToggleKey(key)
	self.ToggleKey = key
end

function Window:SelectTab(tab, instant)
	if not tab or self.Selected == tab then return end
	local previous = self.Selected
	local forward = not previous or (tab.Button.LayoutOrder >= previous.Button.LayoutOrder)
	local direction = forward and 1 or -1
	self._tabTransitionId = (self._tabTransitionId or 0) + 1
	local transitionId = self._tabTransitionId
	local duration = L.TabAnim
	-- прерванный переход продолжаем с текущей позиции, без скачка
	local incomingVisible = tab.Page.Visible
	local offset = previous and previous.Page.Position.X.Scale or 0

	local sy = self._searchHeight or 0
	if previous then
		previous:_setOpen(false, instant, true)
		local oldPage = previous.Page
		if instant then
			oldPage.Visible = false
			oldPage.Position = UDim2.new(0, 0, 0, sy)
		else
			oldPage.Visible = true
			smooth(oldPage, { Position = UDim2.new(-direction, 0, 0, sy) }, duration)
			task.delay(duration + 0.02, function()
				if oldPage.Parent and self._tabTransitionId == transitionId and self.Selected ~= previous then
					oldPage.Visible = false
					oldPage.Position = UDim2.new(0, 0, 0, sy)
				end
			end)
		end
	end

	for _, t in ipairs(self.Tabs) do
		if t ~= previous and t ~= tab then t:_setOpen(false, instant) end
	end
	self.Selected = tab
	if instant then
		tab.Page.Position = UDim2.new(0, 0, 0, sy)
		tab.Page.Visible = true
	else
		if not incomingVisible then
			tab.Page.Position = UDim2.new(offset + direction, 0, 0, sy)
		end
		tab.Page.Visible = true
		smooth(tab.Page, { Position = UDim2.new(0, 0, 0, sy) }, duration)
	end
	tab:_setOpen(true, instant)
	if self._searchQuery and self._searchQuery ~= "" then
		self:SetSearchQuery(self._searchQuery)
	end
end

function Window:Destroy()
	pcall(function()
		if self._prevMouseBehavior ~= nil then
			UserInputService.MouseBehavior = self._prevMouseBehavior
		end
		if self._prevMouseIcon ~= nil then
			UserInputService.MouseIconEnabled = self._prevMouseIcon
		end
	end)
	for _, c in ipairs(self._conns) do
		c:Disconnect()
	end
	self._conns = {}
	self.Gui:Destroy()
end

function Window:AddTab(cfg)
	cfg = cfg or {}
	local tab = setmetatable({ Window = self, Name = cfg.Name or "Tab", _order = #self.Tabs + 1, _open = false }, Tab)
	local index = cfg.LayoutOrder or (#self.Tabs + 1)

	local textW = measureText(tab.Name, L.TabText, FONT_TAB)
	tab._closedW = L.TabH
	tab._openW = 10 + L.TabIcon + L.TabGap + textW + 4

	local btn = create("TextButton", {
		Name = tab.Name,
		Text = "",
		BackgroundColor3 = Theme.TabButton,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = index,
		Size = UDim2.new(0, tab._closedW, 1, 0),
	}, self._tabScroll)
	local icon = cfg.Icon
	local img, rectOff, rectSize
	if type(icon) == "table" then
		img, rectOff, rectSize = icon.Image or icon[1], icon.RectOffset, icon.RectSize
	else
		img = icon
	end
	if type(img) == "number" then
		img = "rbxassetid://" .. img
	end
	if img == "" then
		img = nil
	end
	local tabIcon = create("ImageLabel", {
		Name = "ImageLabel",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = img or "",
		ImageRectOffset = rectOff or Vector2.zero,
		ImageRectSize = rectSize or Vector2.zero,
		ScaleType = Enum.ScaleType.Fit,
		Interactable = false,
		LayoutOrder = 1,
		Size = UDim2.new(0, L.TabIcon, 0, L.TabIcon),
	}, btn)
	corner(tabIcon)
	if not img then
		label(tabIcon, {
			Name = "Glyph",
			Text = string.upper(string.sub(tab.Name, 1, 1)),
			TextSize = L.TabText,
			Size = UDim2.fromScale(1, 1),
			Interactable = false,
		})
	end
	corner(btn)
	list(btn, Enum.FillDirection.Horizontal, L.TabGap, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local text = label(btn, {
		Name = "TextLabel",
		Text = tab.Name,
		FontFace = FONT_TAB,
		TextSize = L.TabText,
		TextWrapped = false,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTransparency = 1,
		Interactable = false,
		LayoutOrder = 2,
		Size = UDim2.new(0, textW + 4, 1, 0),
	})
	pad(btn, 5)

	local page = create("ScrollingFrame", {
		Name = tab.Name,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ElasticBehavior = Enum.ElasticBehavior.Always,
		ScrollBarImageColor3 = Theme.Scroll,
		ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.Always,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.new(0, 0, 0, self._searchHeight or 0),
		Size = UDim2.new(1, -(self._rightGap or 0), 1, -(self._searchHeight or 0)),
		Visible = false,
	}, self._content)
	pad(page, L.PagePad, L.PagePad, 0, L.PagePad)
	corner(page)
	list(page, Enum.FillDirection.Vertical, L.ItemGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	create("Frame", {
		Name = "Spacer",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1000000,
		Size = UDim2.new(1, 0, 0, math.max(L.PagePad - L.ItemGap, 1)),
	}, page)

	-- Sticky section header (как в редакторах кода)
	local sticky = create("TextButton", {
		Name = "StickyHeader",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Window,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Position = UDim2.new(0, L.PagePad, 0, self._searchHeight or 0),
		Size = UDim2.new(1, -L.PagePad * 2, 0, 26),
		Visible = false,
		ZIndex = 12,
	}, self._content)
	corner(sticky, UDim.new(0, 4))
	stroke(sticky, 0.75)
	local stickyText = label(sticky, {
		Name = "Title",
		Text = "",
		TextSize = L.TextSmall,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -20, 1, 0),
		ZIndex = 13,
	})
	local stickyTarget = nil
	local stickyH = 30
	local stickyShown = false
	sticky.MouseButton1Click:Connect(function()
		if stickyTarget then
			local relY = stickyTarget.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
			page.CanvasPosition = Vector2.new(0, math.max(0, relY - 4))
		end
	end)
	local function applyStickyLayout(show)
		if stickyShown == show then return end
		stickyShown = show
		sticky.Visible = show
		local baseY = self._searchHeight or 0
		local offsetY = baseY + (show and stickyH or 0)
		page.Position = UDim2.new(page.Position.X.Scale, page.Position.X.Offset, 0, offsetY)
		page.Size = UDim2.new(1, -(self._rightGap or 0), 1, -offsetY)
	end
	local function updateSticky()
		if not page.Visible then
			applyStickyLayout(false)
			return
		end
        local refTopY = page.AbsolutePosition.Y - (stickyShown and stickyH or 0) + 4
		local best, bestName = nil, nil
		for _, child in ipairs(page:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible and (child.Name == "Section" or child.Name == "CollapsingSection") then
				local cy = child.AbsolutePosition.Y - (stickyShown and stickyH or 0)
				local ch = child.AbsoluteSize.Y
                if cy < refTopY and cy + ch > refTopY + 26 then
					local titleObj
					if child.Name == "Section" then
						local body = child:FindFirstChild("Body")
						titleObj = body and body:FindFirstChild("Title")
					else
						local head = child:FindFirstChild("Header")
						titleObj = head and head:FindFirstChild("Title")
					end
					if titleObj and titleObj.Text ~= "" then
						best, bestName = child, titleObj.Text
					end
				end
			end
		end
		stickyTarget = best
		if best and bestName then
			stickyText.Text = bestName
            applyStickyLayout(true)
		else
			applyStickyLayout(false)
		end
	end
	page:GetPropertyChangedSignal("CanvasPosition"):Connect(updateSticky)
	page:GetPropertyChangedSignal("Visible"):Connect(updateSticky)
	tab._sticky = sticky

	tab.Button, tab.Icon, tab.Text, tab.Page = btn, tabIcon, text, page
	table.insert(self.Tabs, tab)

	btn.MouseButton1Click:Connect(function()
		if self.Selected ~= tab then
			self:SelectTab(tab)
		end
	end)

	if not self.Selected or (self.Selected == self._settingsTab and not cfg._settings) then
		self:SelectTab(tab, true)
	end
	return tab
end

function Tab:_setOpen(state, instant, keepPage)
	self._open = state
	if not keepPage then self.Page.Visible = state end
	local size = UDim2.new(0, state and self._openW or self._closedW, 1, 0)
	local transparency = state and 0 or 1
	if instant then
		self.Button.Size = size
		self.Text.TextTransparency = transparency
	else
		smooth(self.Button, { Size = size }, L.TabAnim)
		smooth(self.Text, { TextTransparency = transparency }, state and L.TabAnim or L.TabAnim * 0.5)
	end
end

function Tab:_element(name, height)
	self._order = self._order + 1
	local frame = create("Frame", {
		Name = name,
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = self._order,
		Size = UDim2.new(1, 0, 0, height or L.Elem1),
	}, self.Page)
	corner(frame)
	return frame
end

local function buildRows(frame, title)
	pad(frame, 5)
	list(frame, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	local head = label(frame, {
		Name = "Title",
		Text = title,
		TextSize = L.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, L.TitleRow),
	})
	local row = create("Frame", {
		Name = "Control",
		BackgroundColor3 = Theme.Label,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, L.ControlRow),
	}, frame)
	corner(row)
	return head, row
end

local function setFlag(tab, cfg, value)
	if cfg.Flag then
		tab.Window.Flags[cfg.Flag] = value
	end
end

function Tab:_collapsing(cfg)
	self._order = self._order + 1
	local frame = create("Frame", {
		Name = "CollapsingSection",
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = self._order,
		Size = UDim2.new(1, 0, 0, L.HeaderH),
	}, self.Page)
	corner(frame)
	stroke(frame, 0.8)
	local head = create("TextButton", {
		Name = "Header",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, L.HeaderH),
	}, frame)
	local title = label(head, {
		Name = "Title",
		Text = cfg.Name or cfg.Title or cfg.Text or "Section",
		TextSize = L.TextSmall,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, L.TitlePad, 0, 0),
		Size = UDim2.new(1, -(L.TitlePad + 30), 1, 0),
		Interactable = false,
	})
	local arrow = label(head, {
		Name = "Arrow",
		Text = "▼",
		FontFace = FONT_ARROW,
		TextSize = 14,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, 16, 0, 16),
		Interactable = false,
	})
	local holder = create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 0, 0, L.HeaderH),
		Size = UDim2.new(1, 0, 0, 0),
	}, frame)
	pad(holder, 2, 6, 6, 6)
	list(holder, Enum.FillDirection.Vertical, L.ItemGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	-- progress 0..1: высота считается от актуального размера контента,
	-- поэтому Dropdown внутри тоже раздвигает панель
	local progress = create("NumberValue", { Value = 1 }, frame)
	local function resize()
		local px = head.AbsoluteSize.Y / L.HeaderH
		if px <= 0 then px = 1 end
		frame.Size = UDim2.new(1, 0, 0, L.HeaderH + holder.AbsoluteSize.Y / px * progress.Value)
	end
	progress.Changed:Connect(resize)
	holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)

	local sec = setmetatable({ Window = self.Window, Page = holder, Frame = frame, _order = 0 }, Tab)
	local collapsed, token = false, 0
	local function setCollapsed(v, instant)
		collapsed = v
		token = token + 1
		local current = token
		if not v then holder.Visible = true end
		if instant then
			progress.Value = v and 0 or 1
			arrow.Rotation = v and -90 or 0
			holder.Visible = not v
			resize()
			return
		end
		smooth(progress, { Value = v and 0 or 1 }, L.CollapseAnim)
		smooth(arrow, { Rotation = v and -90 or 0 }, L.CollapseAnim)
		if v then
			task.delay(L.CollapseAnim, function()
				if token == current then holder.Visible = false end
			end)
		end
	end

	function sec:SetName(t) title.Text = t end
	function sec:Destroy() frame:Destroy() end
	function sec:Collapsed(state)
		setCollapsed(state ~= false)
		return self
	end
	function sec:IsCollapsed() return collapsed end
	function sec:ToggleCollapsed()
		setCollapsed(not collapsed)
		return self
	end
	head.MouseEnter:Connect(function()
		tw(title, { TextColor3 = Theme.Text:Lerp(Theme.Accent, 0.5) }, 0.15)
	end)
	head.MouseLeave:Connect(function()
		tw(title, { TextColor3 = Theme.Text }, 0.15)
	end)
	head.MouseButton1Click:Connect(function()
		setCollapsed(not collapsed)
		fire(cfg.Callback, collapsed)
	end)
	setCollapsed(cfg.Collapsed == true, true)
	return sec
end

function Tab:_section(cfg, collapsible)
	if type(cfg) == "string" then
		cfg = { Name = cfg }
	end
	cfg = cfg or {}
	if collapsible then return self:_collapsing(cfg) end
	self._order = self._order + 1
	local frame = create("Frame", {
		Name = "Section",
        BackgroundColor3 = Theme.Element,
        BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._order,
		Size = UDim2.new(1, 0, 0, 0),
	}, self.Page)
	local body = create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
	}, frame)
	pad(body, 4, 0, 0, 0)
	list(body, Enum.FillDirection.Vertical, L.ItemGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	local name = cfg.Name or cfg.Title or cfg.Text or "Section"
	local title = label(body, {
		Name = "Title",
		Text = name,
		TextSize = L.TextSmall,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, L.TitleRow),
	})
	pad(title, 0, 0, 0, 2)

	local holder = create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
	}, body)
	list(holder, Enum.FillDirection.Vertical, L.ItemGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	local sec = setmetatable({ Window = self.Window, Page = holder, Frame = frame, _order = 0 }, Tab)
	function sec:SetName(t)
		title.Text = t
	end
	function sec:Destroy()
		frame:Destroy()
	end

	return sec
end

function Tab:AddSection(cfg)
	return self:_section(cfg, false)
end

function Tab:AddCollapsingSection(cfg)
	return self:_section(cfg, true)
end
Tab.Collapsing = Tab.AddCollapsingSection

function Tab:AddTwoColumns()
	self._order = self._order + 1
	local row = create("Frame", {
		Name = "TwoColumns",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._order,
		Size = UDim2.new(1, 0, 0, 0),
	}, self.Page)
	list(row, Enum.FillDirection.Horizontal, L.ItemGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	local leftFrame = create("Frame", {
		Name = "LeftColumn",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Size = UDim2.new(0.5, -math.floor(L.ItemGap / 2), 0, 0),
	}, row)
	list(leftFrame, Enum.FillDirection.Vertical, L.ItemGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	local rightFrame = create("Frame", {
		Name = "RightColumn",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Size = UDim2.new(0.5, -math.floor(L.ItemGap / 2), 0, 0),
	}, row)
	list(rightFrame, Enum.FillDirection.Vertical, L.ItemGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	local leftTab = setmetatable({ Window = self.Window, Page = leftFrame, Frame = leftFrame, _order = 0 }, Tab)
	local rightTab = setmetatable({ Window = self.Window, Page = rightFrame, Frame = rightFrame, _order = 0 }, Tab)
	return leftTab, rightTab
end

function Tab:AddLabel(cfg)
	if type(cfg) == "string" then
		cfg = { Text = cfg }
	end
	cfg = cfg or {}
	local wrap = cfg.Wrap ~= false
	self._order = self._order + 1
	local lbl = label(self.Page, {
		Name = "Label",
		Text = tostring(cfg.Text or cfg.Name or ""),
		TextSize = cfg.Size or L.TextSmall,
		TextColor3 = cfg.Color or (cfg.Muted and Theme.SubText) or Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = wrap,
		TextTruncate = wrap and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
		RichText = cfg.RichText == true,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._order,
		Size = UDim2.new(1, 0, 0, 0),
	})
	pad(lbl, 2, 4, 2, 4)
	local obj = { Frame = lbl }
	function obj:SetText(t)
		lbl.Text = tostring(t)
	end
	function obj:Set(t)
		lbl.Text = tostring(t)
	end
	function obj:Get()
		return lbl.Text
	end
	function obj:SetWrap(state)
		lbl.TextWrapped = state == true
		lbl.TextTruncate = state and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
	end
	function obj:Destroy()
		lbl:Destroy()
	end
	return obj
end

function Tab:AddParagraph(cfg)
	return self:AddLabel(cfg)
end

function Tab:AddSeparator()
	self._order = self._order + 1
	local frame = create("Frame", {
		Name = "Separator",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = self._order,
		Size = UDim2.new(1, 0, 0, 10),
	}, self.Page)
	create("Frame", {
		Name = "Line",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Stroke,
		BackgroundTransparency = 0.85,
		BorderSizePixel = 0,
	}, frame)
	local obj = { Frame = frame }
	function obj:Destroy()
		frame:Destroy()
	end
	return obj
end

function Tab:AddButton(cfg)
	cfg = cfg or {}
	local frame = self:_element("Button", L.ButtonH)
	frame.BackgroundTransparency = 1
	local base, hover = 0.7, 0.45
	local btn = create("TextButton", {
		Name = "Button",
		Text = cfg.Name or "Button",
		FontFace = FONT_MAIN,
		TextSize = L.Text,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = base,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, frame)
	corner(btn)
	local hovering = false
	btn.MouseEnter:Connect(function()
		hovering = true
		tw(btn, { BackgroundColor3 = Theme.Element, BackgroundTransparency = hover }, 0.15)
	end)
	btn.MouseLeave:Connect(function()
		hovering = false
		tw(btn, { BackgroundColor3 = Theme.Element, BackgroundTransparency = base }, 0.15)
	end)
	btn.MouseButton1Down:Connect(function()
		tw(btn, { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.4 }, 0.08)
	end)
	btn.MouseButton1Up:Connect(function()
		tw(btn, { BackgroundColor3 = Theme.Element, BackgroundTransparency = hovering and hover or base }, 0.15)
	end)
	btn.MouseButton1Click:Connect(function()
		fire(cfg.Callback)
	end)
	local obj = { Frame = frame }
	function obj:SetText(t)
		btn.Text = t
	end
	function obj:Destroy()
		frame:Destroy()
	end
	return obj
end

function Tab:AddToggle(cfg)
	cfg = cfg or {}
	local value = cfg.Default == true
	local frame = self:_element("Toggle", L.Elem1)
	pad(frame, 5)
	label(frame, {
		Name = "Title",
		Text = cfg.Name or "Toggle",
		TextSize = L.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, L.TitlePad + -5, 0, 0),
		Size = UDim2.new(1, -(54 + L.TitlePad), 1, 0),
	})
	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 44, 0, 22),
		BackgroundColor3 = value and Theme.Accent or Theme.TabButton,
		BorderSizePixel = 0,
	}, frame)
	corner(track, UDim.new(0, L.Radius))
	local trackStroke = stroke(track, value and 1 or 0.5)
	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = value and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.new(0, 16, 0, 16),
		BackgroundColor3 = value and Theme.Knob or Theme.SubText,
		BorderSizePixel = 0,
	}, track)
	corner(knob, UDim.new(0, L.Radius))
	local hit = create("TextButton", {
		Name = "Hit",
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 5,
	}, frame)

	local obj = { Frame = frame }
	local function apply(v, silent)
		if v == value then
			return
		end
		value = v
		tw(track, { BackgroundColor3 = v and Theme.Accent or Theme.TabButton }, 0.18)
		tw(trackStroke, { Transparency = v and 1 or 0.8 }, 0.18)
		tw(knob, {
			Position = v and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = v and Theme.Knob or Theme.SubText,
		}, 0.18)
		setFlag(self, cfg, v)
		if not silent then
			fire(cfg.Callback, v)
		end
	end
	function obj:Set(v, silent)
		apply(v == true, silent)
	end
	function obj:Get()
		return value
	end
	function obj:Destroy()
		frame:Destroy()
	end
	hit.MouseButton1Click:Connect(function()
		local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		if ctrl then
			if obj._bindListen then obj:_bindListen() else obj:Keybind() end
			return
		end
		apply(not value)
	end)
	local bindBtn, bindKey, bindMode, bindListening, bindShown = nil, nil, "Toggle", false, false
	local function ensureBindUI()
		if bindBtn then return bindBtn end
		bindBtn = create("TextButton", {
			Name = "InlineKeybind",
			Text = bindKey and bindKey.Name or "None",
			FontFace = FONT_MAIN,
			TextSize = 13,
			TextColor3 = Theme.Text,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -50, 0.5, 0),
			Size = UDim2.new(0, 62, 0, 22),
			BackgroundColor3 = Theme.TabButton,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 8,
		}, frame)
		corner(bindBtn, nil, { isSmallControl = true })
		stroke(bindBtn, 0.7)
		bindBtn.MouseButton1Click:Connect(function()
			bindListening = true
			self.Window._binding = true
			bindBtn.Text = "..."
			tw(bindBtn, { BackgroundColor3 = Theme.Accent }, 0.12)
		end)
		bindBtn.MouseButton2Click:Connect(function()
			self.Window:ShowContextMenu({
				{ Name = "Mode: Toggle" .. (bindMode == "Toggle" and " ✓" or ""), Callback = function() bindMode = "Toggle" end },
				{ Name = "Mode: Hold" .. (bindMode == "Hold" and " ✓" or ""), Callback = function() bindMode = "Hold" end },
				{ Name = "Clear keybind", Callback = function()
					bindKey = nil
					bindBtn.Text = "None"
					bindShown = false
					bindBtn.Visible = false
				end },
			})
		end)
		self.Window:_connect(UserInputService.InputBegan, function(input, processed)
			if bindListening then
				if input.UserInputType == Enum.UserInputType.Keyboard then
					bindListening = false
					task.defer(function() self.Window._binding = false end)
					if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
						bindKey = nil
						bindBtn.Text = "None"
						bindShown = false
						bindBtn.Visible = false
					else
						bindKey = input.KeyCode
						bindBtn.Text = bindKey.Name
						bindShown = true
						bindBtn.Visible = true
					end
					tw(bindBtn, { BackgroundColor3 = Theme.TabButton }, 0.12)
				end
				return
			end
			if not processed and bindKey and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bindKey then
				if bindMode == "Hold" then
					apply(true)
				else
					apply(not value)
				end
			end
		end)
		self.Window:_connect(UserInputService.InputEnded, function(input)
			if bindMode == "Hold" and bindKey and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bindKey then
				apply(false)
			end
		end)
		return bindBtn
	end
	function obj:Keybind(kcfg)
		local b = ensureBindUI()
		if type(kcfg) == "table" then
			if kcfg.Default ~= nil then
				bindKey = kcfg.Default
				b.Text = bindKey and bindKey.Name or "None"
			end
			if kcfg.Mode == "Hold" or kcfg.Mode == "Toggle" then
				bindMode = kcfg.Mode
			end
		end
		if bindKey ~= nil then
			bindShown = true
			b.Visible = true
		elseif type(kcfg) == "table" then
			bindShown = true
			b.Visible = true
			b.Text = "None"
		else
			bindShown = true
			b.Visible = true
			b.Text = "None"
		end
		return obj
	end
	-- Tooltip = "свой текст", Tooltip = false (без подсказки), toggle:SetTooltip(text), CONFIG.ToggleTooltip
	local tip = cfg.Tooltip
	if tip == nil then tip = self.Window.Config.ToggleTooltip end
	if tip == nil then tip = "Hold CTRL and click button to set keybind" end
	function obj:Tooltip(text)
		tip = text
		return obj
	end
	obj.SetTooltip = obj.Tooltip
	hit.MouseEnter:Connect(function()
		if tip and tip ~= "" then self.Window:ShowTooltip(tip) end
	end)
	hit.MouseLeave:Connect(function()
		self.Window:HideTooltip()
	end)
	setFlag(self, cfg, value)
	return obj
end

function Tab:AddSwitch(cfg)
	cfg = cfg or {}
	local value = cfg.Default == true
	local frame = self:_element("Switch", L.Elem1)
	pad(frame, 5)
	label(frame, {
		Name = "Title",
		Text = cfg.Name or "Switch",
		TextSize = L.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, L.TitlePad - 5, 0, 0),
		Size = UDim2.new(1, -(76 + L.TitlePad), 1, 0),
	})
	local badge = create("TextButton", {
		Name = "SwitchButton",
		Text = value and (cfg.OnText or "ON") or (cfg.OffText or "OFF"),
		FontFace = FONT_MAIN,
		TextSize = 13,
		TextColor3 = value and Theme.ActiveText or Theme.SubText,
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 66, 0, 26),
		BackgroundColor3 = value and Theme.Accent or Theme.TabButton,
		BorderSizePixel = 0,
	}, frame)
	corner(badge)
	local bStroke = stroke(badge, value and 0.9 or 0.55)
	local obj = { Frame = frame }
	local function apply(v, silent)
		if v == value then return end
		value = v
		badge.Text = v and (cfg.OnText or "ON") or (cfg.OffText or "OFF")
		tw(badge, {
			BackgroundColor3 = v and Theme.Accent or Theme.TabButton,
			TextColor3 = v and Theme.ActiveText or Theme.SubText,
		}, 0.16)
		tw(bStroke, { Transparency = v and 0.9 or 0.8 }, 0.16)
		setFlag(self, cfg, v)
		if not silent then
			fire(cfg.Callback, v)
		end
	end
	badge.MouseButton1Click:Connect(function()
		apply(not value)
	end)
	if cfg.Tooltip then
		badge.MouseEnter:Connect(function() self.Window:ShowTooltip(cfg.Tooltip) end)
		badge.MouseLeave:Connect(function() self.Window:HideTooltip() end)
	end
	function obj:Set(v, silent) apply(v == true, silent) end
	function obj:Get() return value end
	function obj:Destroy() frame:Destroy() end
	setFlag(self, cfg, value)
	return obj
end

function Tab:AddSlider(cfg)
	cfg = cfg or {}
	local min, max = cfg.Min or 0, cfg.Max or 100
	assert(max > min, "[MorbityLib] Slider: Max должен быть больше Min")
	local inc = cfg.Increment or 1
	local suffix = cfg.Suffix or ""

	local function fix(v)
		v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
		return round6(v)
	end
	local value = fix(cfg.Default or min)
	local alpha0 = (value - min) / (max - min)

	local frame = self:_element("Slider", L.SliderH)
	pad(frame, 5)
	local body = create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, frame)
	list(body, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	local top = create("Frame", {
		Name = "Top",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, L.TitleRow),
	}, body)
	label(top, {
		Name = "Title",
		Text = cfg.Name or "Slider",
		TextSize = L.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, 5, 0, 0),
		Size = UDim2.new(1, -89, 1, 0),
	})
	local valueBox = create("TextBox", {
		Name = "Value",
		Text = fmt(value) .. suffix,
		ClearTextOnFocus = false,
		FontFace = FONT_MAIN,
		TextSize = L.TextSmall,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		BackgroundColor3 = Theme.TabButton,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 76, 1, 0),
	}, top)
	corner(valueBox, nil, { isSliderValue = true })

	local area = create("Frame", {
		Name = "Bar",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, L.BarHeight),
	}, body)
	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.new(1, -16, 0, 14),
		BackgroundColor3 = Theme.TabButton,
		BorderSizePixel = 0,
	}, area)
	corner(track, UDim.new(1, 0))
	-- KNOB_GAP = отступ точки от концов трека (равен вертикальному отступу (14-10)/2 = 2px)
	local KNOB_SIZE, KNOB_GAP = 10, 2
	local inset = 0 -- центр кноба ровно на концах полосы
	local function knobPos(a)
		return UDim2.new(a, inset * (1 - 2 * a), 0.5, 0)
	end
	local function fillSize(a)
		return UDim2.new(a, 2 * inset * (1 - a), 1, 0)
	end
	local fill = create("Frame", {
		Name = "Fill",
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		Size = fillSize(alpha0),
	}, track)
	corner(fill, UDim.new(1, 0))
	local knob = create("Frame", {
		Name = "SliderKnob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = knobPos(alpha0),
		Size = UDim2.new(0, KNOB_SIZE, 0, KNOB_SIZE),
		BackgroundColor3 = Theme.SliderKnob,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, track)
	corner(knob, UDim.new(1, 0))
	local knobInner = create("Frame", {
		Name = "KnobInner", AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3,
	}, knob)
	local hit = create("TextButton", {
		Name = "Hit",
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 3,
	}, area)

	local obj = { Frame = frame }
	local function apply(v, silent, instant)
		v = fix(v)
		local alpha = (v - min) / (max - min)
		if instant then
			fill.Size = fillSize(alpha)
			knob.Position = knobPos(alpha)
		else
			tw(fill, { Size = fillSize(alpha) }, 0.08)
			tw(knob, { Position = knobPos(alpha) }, 0.08)
		end
		if not valueBox:IsFocused() then
			valueBox.Text = fmt(v) .. suffix
		end
		if v ~= value then
			value = v
			setFlag(self, cfg, v)
			if not silent then
				fire(cfg.Callback, v)
			end
		end
	end
	function obj:Set(v, silent)
		apply(v, silent)
	end
	function obj:Get()
		return value
	end
	function obj:Toggle(tcfg)
		if obj._inlineToggle then return obj end
		tcfg = type(tcfg) == "table" and tcfg or { Callback = type(tcfg) == "function" and tcfg or nil }
		local tVal = tcfg.Default == true
		local tTrack = create("TextButton", {
			Name = "InlineToggle",
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -84, 0.5, 0),
			Size = UDim2.new(0, 36, 0, 18),
			BackgroundColor3 = tVal and Theme.Accent or Theme.TabButton,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, top)
		corner(tTrack, UDim.new(0, L.Radius))
		local tKnob = create("Frame", {
			Name = "Knob",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = tVal and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.new(0, 12, 0, 12),
			BackgroundColor3 = tVal and Theme.Text or Theme.SubText,
			BorderSizePixel = 0,
		}, tTrack)
		corner(tKnob, UDim.new(0, L.Radius))
		local titleLbl = top:FindFirstChild("Title")
		if titleLbl then titleLbl.Size = UDim2.new(1, -130, 1, 0) end
		local function setT(v, silent)
			tVal = v == true
			tw(tTrack, { BackgroundColor3 = tVal and Theme.Accent or Theme.TabButton }, 0.16)
			tw(tKnob, {
				Position = tVal and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = tVal and Theme.Text or Theme.SubText,
			}, 0.16)
			if not silent then fire(tcfg.Callback, tVal) end
		end
		tTrack.MouseButton1Click:Connect(function() setT(not tVal) end)
		function obj:GetToggle() return tVal end
		function obj:SetToggle(v, silent) setT(v, silent) end
		obj._inlineToggle = tTrack
		return obj
	end
	function obj:Destroy()
		frame:Destroy()
	end

	valueBox.Focused:Connect(function()
		valueBox.Text = fmt(value)
	end)
	valueBox.FocusLost:Connect(function()
		local n = tonumber((valueBox.Text:gsub("[^%d%.%-]", "")))
		if n then
			apply(n)
		end
		valueBox.Text = fmt(value) .. suffix
	end)

	local dragging = false
	local function fromX(x)
		-- inset задан в offset, AbsoluteSize учитывает UIScale
		local px = inset * track.AbsoluteSize.Y / track.Size.Y.Offset
		local w = track.AbsoluteSize.X - 2 * px
		if w <= 0 then
			return
		end
		local alpha = math.clamp((x - track.AbsolutePosition.X - px) / w, 0, 1)
		apply(min + alpha * (max - min))
	end
	hit.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			dragging = true
			fromX(input.Position.X)
		end
	end)
	self.Window:_connect(UserInputService.InputChanged, function(input)
		if dragging then
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
				fromX(input.Position.X)
			end
		end
	end)
	self.Window:_connect(UserInputService.InputEnded, function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	setFlag(self, cfg, value)
	return obj
end

function Tab:AddTextbox(cfg)
	cfg = cfg or {}
	local owner = self
	local width = cfg.Width or 140
	local titlePad = cfg.TitlePad or (L.TitlePad - 5) -- у строки уже есть pad 5
	local frame = self:_element("Textbox", L.Elem1)
	pad(frame, 5)
	local title = label(frame, {
		Name = "Title",
		Text = cfg.Name or "Textbox",
		TextSize = L.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, titlePad, 0, 0),
		Size = UDim2.new(1, -(width + titlePad + 6), 1, 0),
	})
	local box = create("TextBox", {
		Name = "Input",
		Text = cfg.Default or "",
		PlaceholderText = cfg.Placeholder or "",
		PlaceholderColor3 = Theme.SubText,
		ClearTextOnFocus = cfg.ClearOnFocus == true,
		FontFace = FONT_MAIN,
		TextSize = L.TextSmall,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BackgroundColor3 = Theme.TabButton,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, width, 1, 0),
	}, frame)
	corner(box)
	pad(box, 0, 8, 0, 8)
	local obj = { Frame = frame }
	local tOffset = 0
	local function updateBoxWidth()
		local txt = box.Text ~= "" and box.Text or box.PlaceholderText
		local desired = measureText(txt, L.TextSmall, FONT_MAIN) + 22
		local maxWidth = math.max(80, frame.AbsoluteSize.X - 180 - tOffset)
		local w = math.clamp(desired, tonumber(cfg.MinWidth) or 80, tonumber(cfg.MaxWidth) or maxWidth)
		box.Size = UDim2.new(0, w, 1, 0)
		title.Size = UDim2.new(1, -(w + titlePad + 6 + tOffset), 1, 0)
		if obj._inlineToggle then
			obj._inlineToggle.Position = UDim2.new(1, -(w + 8), 0.5, 0)
		end
	end
	box:GetPropertyChangedSignal("Text"):Connect(updateBoxWidth)
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBoxWidth)
	task.defer(updateBoxWidth)
	box.FocusLost:Connect(function(enter)
		setFlag(owner, cfg, box.Text)
		fire(cfg.Callback, box.Text, enter)
	end)
	function obj:Set(t, silent)
		box.Text = tostring(t)
		setFlag(owner, cfg, box.Text)
		if not silent then
			fire(cfg.Callback, box.Text, false)
		end
	end
	function obj:Get()
		return box.Text
	end
	function obj:Toggle(tcfg)
		if obj._inlineToggle then return obj end
		tcfg = type(tcfg) == "table" and tcfg or { Callback = type(tcfg) == "function" and tcfg or nil }
		local tVal = tcfg.Default == true
		tOffset = 44
		local tTrack = create("TextButton", {
			Name = "InlineToggle",
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(box.Size.X.Offset + 8), 0.5, 0),
			Size = UDim2.new(0, 36, 0, 18),
			BackgroundColor3 = tVal and Theme.Accent or Theme.TabButton,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, frame)
		corner(tTrack, UDim.new(0, L.Radius))
		local tKnob = create("Frame", {
			Name = "Knob",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = tVal and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.new(0, 12, 0, 12),
			BackgroundColor3 = tVal and Theme.Text or Theme.SubText,
			BorderSizePixel = 0,
		}, tTrack)
		corner(tKnob, UDim.new(0, L.Radius))
		local function setT(v, silent)
			tVal = v == true
			tw(tTrack, { BackgroundColor3 = tVal and Theme.Accent or Theme.TabButton }, 0.16)
			tw(tKnob, {
				Position = tVal and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = tVal and Theme.Text or Theme.SubText,
			}, 0.16)
			if not silent then fire(tcfg.Callback, tVal) end
		end
		tTrack.MouseButton1Click:Connect(function() setT(not tVal) end)
		function obj:GetToggle() return tVal end
		function obj:SetToggle(v, silent) setT(v, silent) end
		obj._inlineToggle = tTrack
		updateBoxWidth()
		return obj
	end
	function obj:Destroy()
		frame:Destroy()
	end
	setFlag(owner, cfg, box.Text)
	return obj
end


function Tab:AddKeybind(cfg)
	cfg = cfg or {}
	local owner = self
	local value = cfg.Default
	local listening, boundAt = false, 0
	local MOUSE = { [Enum.UserInputType.MouseButton1] = "MB1", [Enum.UserInputType.MouseButton2] = "MB2", [Enum.UserInputType.MouseButton3] = "MB3" }
	local function keyName(v) return v and (MOUSE[v] or v.Name) or "None" end
	local frame = self:_element("Keybind", L.Elem1)
	pad(frame, 5)
	local title = label(frame, {
		Name = "Title",
		Text = cfg.Name or "Keybind",
		TextSize = L.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, L.TitlePad - 5, 0, 0),
		Size = UDim2.new(1, -(90 + L.TitlePad), 1, 0),
	})
	local btn = create("TextButton", {
		Name = "Key",
		Text = keyName(value),
		FontFace = FONT_MAIN,
		TextSize = L.TextSmall,
		TextColor3 = Theme.Text,
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 76, 1, 0),
		BackgroundColor3 = Theme.TabButton,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, frame)
	corner(btn, nil, { isSmallControl = true })

	local function updateKeyWidth()
		local w = math.clamp(measureText(btn.Text, L.TextSmall, FONT_MAIN) + 22, 76, math.max(76, frame.AbsoluteSize.X - 160))
		btn.Size = UDim2.new(0, w, 1, 0)
		title.Size = UDim2.new(1, -(w + L.TitlePad + 6), 1, 0)
	end
	local obj = { Frame = frame }
	task.defer(updateKeyWidth)
	local function show()
		btn.Text = keyName(value)
		updateKeyWidth()
		tw(btn, { BackgroundColor3 = Theme.TabButton }, 0.15)
	end
	function obj:Set(key, silent)
		value = key
		show()
		setFlag(owner, cfg, value)
		if not silent then
			fire(cfg.Changed, value)
		end
	end
	function obj:Get()
		return value
	end
	local mode = cfg.Mode or "Press"
	local active = false
	local holdCb, toggleCb = nil, nil
	function obj:SetMode(m)
		if m == "Press" or m == "Hold" or m == "Toggle" then
			mode = m
			active = false
			fire(cfg.ModeChanged, m)
		end
		return obj
	end
	function obj:GetMode()
		return mode
	end
	function obj:IsActive()
		return active
	end
	function obj:Hold(cb)
		mode = "Hold"
		active = false
		if type(cb) == "function" then holdCb = cb end
		return obj
	end
	function obj:Toggle(cb)
		mode = "Toggle"
		active = false
		if type(cb) == "function" then toggleCb = cb end
		return obj
	end
	function obj:Destroy()
		frame:Destroy()
	end

	local openMenu
	btn.MouseButton1Click:Connect(function()
		if os.clock() - boundAt < 0.25 then return end
		if cfg.Mouse and UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) then openMenu() return end
		listening = true
		owner.Window._binding = true
		btn.Text = "..."
		tw(btn, { BackgroundColor3 = Theme.Accent }, 0.15)
	end)
	btn.MouseButton2Click:Connect(function()
		if not listening and os.clock() - boundAt > 0.25 then openMenu() end
	end)
	function openMenu()
		owner.Window:ShowContextMenu({
			{ Name = "Press" .. (mode == "Press" and " ✓" or ""), Callback = function() obj:SetMode("Press") end },
			{ Name = "Hold" .. (mode == "Hold" and " ✓" or ""), Callback = function() obj:SetMode("Hold") end },
			{ Name = "Toggle" .. (mode == "Toggle" and " ✓" or ""), Callback = function() obj:SetMode("Toggle") end },
			{ Name = "Clear", Callback = function() obj:Set(nil) end },
		})
	end
	owner.Window:_connect(UserInputService.InputBegan, function(input, processed)
		if listening then
			local alt = input.KeyCode == Enum.KeyCode.LeftAlt or input.KeyCode == Enum.KeyCode.RightAlt
			if cfg.Mouse and (alt or MOUSE[input.UserInputType]) then
				listening, boundAt = false, os.clock()
				task.defer(function() owner.Window._binding = false end)
				if alt then show() openMenu() else obj:Set(input.UserInputType) end
				return
			end
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				task.defer(function()
					owner.Window._binding = false
				end)
				if input.KeyCode == Enum.KeyCode.Escape then
					show()
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					obj:Set(nil)
				else
					obj:Set(input.KeyCode)
				end
			end
			return
		end
		if not processed and value and not (obj.IsDisabled and obj:IsDisabled()) and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == value then
			if mode == "Hold" then
				active = true
				fire(holdCb or cfg.Callback, true, value)
			elseif mode == "Toggle" then
				active = not active
				fire(toggleCb or cfg.Callback, active, value)
			else
				fire(cfg.Callback, value)
			end
		end
	end)
	owner.Window:_connect(UserInputService.InputEnded, function(input)
		if mode == "Hold" and value and active and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == value then
			active = false
			fire(holdCb or cfg.Callback, false, value)
		end
	end)
	setFlag(owner, cfg, value)
	return obj
end

function Tab:_dropdown(kind, cfg)
	cfg = cfg or {}
	local owner = self
	local isMulti, isTable = kind == "multi", kind == "table"
	local frame = self:_element(isTable and "Table" or (isMulti and "MultiDropdown" or "Dropdown"), L.DropH)
	frame.BackgroundTransparency = 1

	local head = create("Frame", {
		Name = "Head",
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, L.DropH),
	}, frame)
	corner(head)

	local mainBtn = create("TextButton", {
		Name = "Button",
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
	}, head)
	label(mainBtn, {
		Name = "Title",
		Text = cfg.Name or (isTable and "Table" or "Dropdown"),
		TextSize = L.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, L.TitlePad, 0, 0),
		Size = UDim2.new(0.5, -L.TitlePad, 1, 0),
		Interactable = false,
	})
	local current = label(mainBtn, {
		Name = "Current",
		TextSize = L.TextSmall,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -30, 0, 0),
		Size = UDim2.new(0.5, -36, 1, 0),
		Interactable = false,
	})
	local arrow = label(mainBtn, {
		Name = "Arrow",
		Text = "▼",
		FontFace = FONT_ARROW,
		TextSize = 14,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, 16, 0, 16),
		Interactable = false,
	})

	local entries = {}
	local selected = {}
	local selectedName = nil
	local columns = isTable and cfg.Columns or nil
	local nameWidth = cfg.NameWidth or 0.4
	local hdrH = columns and 20 or (cfg.Search and 28 or 0)
	local buttons = {}

	local box = create("Frame", {
		Name = "Container",
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.new(0, 0, 0, L.DropH + OPT_GAP),
		Size = UDim2.new(1, 0, 0, 0),
		Visible = false,
	}, frame)
	corner(box)
	pad(box, L.DropPad)
	local scroll = create("ScrollingFrame", {
		Name = "List",
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, hdrH + (hdrH > 0 and OPT_GAP or 0)),
		Size = UDim2.new(1, 0, 1, -(hdrH + (hdrH > 0 and OPT_GAP or 0))),
	}, box)
	list(scroll, Enum.FillDirection.Vertical, OPT_GAP, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	local function rowLayout(parent, name, values, color, textSize, padRight)
		local nw = values and nameWidth or 1
		local holder = create("Frame", {
			Name = "Layout",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Interactable = false,
		}, parent)
		pad(holder, 0, padRight or 8, 0, 8)
		label(holder, {
			Name = "Name",
			Text = name,
			TextSize = textSize,
			TextColor3 = color,
			TextXAlignment = values and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Size = UDim2.new(nw, 0, 1, 0),
		})
		if values and #values > 0 then
			local vf = create("Frame", {
				Name = "Values",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(nameWidth, 0, 0, 0),
				Size = UDim2.new(1 - nameWidth, 0, 1, 0),
			}, holder)
			list(vf, Enum.FillDirection.Horizontal, 0)
			for i, v in ipairs(values) do
				label(vf, {
					Name = "Value" .. i,
					Text = tostring(v),
					TextSize = textSize,
					TextColor3 = color,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextTruncate = Enum.TextTruncate.AtEnd,
					LayoutOrder = i,
					Size = UDim2.new(1 / #values, 0, 1, 0),
				})
			end
		end
	end

	if columns then
		local hdr = create("Frame", {
			Name = "Header",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, hdrH),
		}, box)
		local vals = {}
		for i = 2, #columns do
			vals[#vals + 1] = columns[i]
		end
		rowLayout(hdr, columns[1] or "", vals, Theme.SubText, 14, 13)
	end

	local function visibleCount()
		local n = 0
		for _, b in pairs(buttons) do
			if b.Visible then n += 1 end
		end
		return math.min(n, MAX_VISIBLE)
	end
	local function listHeight()
		local n = visibleCount()
		if n == 0 then
			return OPT_H
		end
		return n * OPT_H + (n - 1) * OPT_GAP
	end
	local function boxHeight()
		return hdrH + (hdrH > 0 and OPT_GAP or 0) + listHeight() + 2 * L.DropPad
	end

	local open = false
	local function applySizes(animate)
		box.Size = UDim2.new(1, 0, 0, boxHeight())
		local h = L.DropH + (open and (OPT_GAP + boxHeight()) or 0)
		local outerSize = UDim2.new(1, 0, 0, h)
		if animate then
			tw(frame, { Size = outerSize })
		else
			frame.Size = outerSize
		end
	end

	local searchInput
	if cfg.Search and not columns then
		searchInput = create("TextBox", {
			Name = "Search", Text = "", PlaceholderText = "Type to search...", PlaceholderColor3 = Theme.SubText,
			ClearTextOnFocus = false, FontFace = FONT_MAIN, TextSize = 14, TextColor3 = Theme.Text,
			BackgroundColor3 = Theme.TabButton, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, hdrH),
		}, box)
		corner(searchInput)
		searchInput:GetPropertyChangedSignal("Text"):Connect(function()
			local q = searchInput.Text:lower()
			for name, b in pairs(buttons) do
				b.Visible = q == "" or name:lower():find(q, 1, true) ~= nil
			end
			scroll.CanvasPosition = Vector2.zero
			applySizes(false)
		end)
	end

	local function display()
		if isMulti then
			local names = {}
			for _, e in ipairs(entries) do
				if selected[e.Name] then
					names[#names + 1] = e.Name
				end
			end
			current.Text = #names > 0 and table.concat(names, ", ") or (cfg.Placeholder or "None")
		else
			current.Text = selectedName or cfg.Placeholder or "Select..."
		end
	end

	local function isSelected(name)
		if isMulti then
			return selected[name] == true
		end
		return selectedName == name
	end

	local function paint(animate)
		for name, b in pairs(buttons) do
			local sel = isSelected(name)
			local props = {
				BackgroundColor3 = sel and Theme.Accent or Theme.TabButton,
				BackgroundTransparency = sel and 0.35 or 0.2,
			}
			if animate then
				tw(b, props, 0.15)
			else
				for k, v in pairs(props) do
					b[k] = v
				end
			end
		end
		display()
	end

	local obj = { Frame = frame }

	local function selectedArray()
		local out = {}
		for _, e in ipairs(entries) do
			if selected[e.Name] then
				out[#out + 1] = e.Name
			end
		end
		return out
	end
	local function entryByName(name)
		for _, e in ipairs(entries) do
			if e.Name == name then
				return e
			end
		end
		return nil
	end

	local function setOpen(state)
		if state == open then
			return
		end
		open = state
		if state then
			box.Visible = true
		else
			task.delay(Library.AnimTime, function()
				if not open then
					box.Visible = false
				end
			end)
		end
		tw(arrow, { Rotation = state and 180 or 0 })
		applySizes(true)
	end

	local function emit()
		if isMulti then
			local arr = selectedArray()
			setFlag(owner, cfg, arr)
			fire(cfg.Callback, arr)
		elseif isTable then
			local e = entryByName(selectedName)
			setFlag(owner, cfg, selectedName)
			fire(cfg.Callback, e and e.Raw or nil, selectedName)
		else
			setFlag(owner, cfg, selectedName)
			fire(cfg.Callback, selectedName)
		end
	end

	local function rebuild(newEntries)
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		buttons = {}
		if searchInput then searchInput.Text = "" end
		entries = newEntries
		local names = {}
		for _, e in ipairs(entries) do
			names[e.Name] = true
		end
		for k in pairs(selected) do
			if not names[k] then
				selected[k] = nil
			end
		end
		if selectedName and not names[selectedName] then
			selectedName = nil
		end
		for i, e in ipairs(entries) do
			local b = create("TextButton", {
				Name = e.Name,
				Text = "",
				AutoButtonColor = false,
				BackgroundColor3 = Theme.TabButton,
				BackgroundTransparency = 0.2,
				BorderSizePixel = 0,
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, OPT_H),
			}, scroll)
			corner(b)
			rowLayout(b, e.Name, e.Values, Theme.Text, L.Text, 8)
			buttons[e.Name] = b
			b.MouseButton1Click:Connect(function()
				if isMulti then
					selected[e.Name] = not selected[e.Name] or nil
					paint(true)
					emit()
				else
					selectedName = e.Name
					paint(true)
					emit()
					setOpen(false)
				end
			end)
		end
		paint(false)
		applySizes(open)
	end

	local function normalize(source)
		local out = {}
		for _, item in ipairs(source or {}) do
			if type(item) == "table" then
				out[#out + 1] = { Name = tostring(item.Name), Values = item.Values, Raw = item }
			else
				out[#out + 1] = { Name = tostring(item), Raw = item }
			end
		end
		return out
	end

	mainBtn.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)

	function obj:Get()
		if isMulti then
			return selectedArray()
		elseif isTable then
			local e = entryByName(selectedName)
			return e and e.Raw or nil
		end
		return selectedName
	end
	function obj:Set(v, silent)
		if isMulti then
			selected = {}
			for _, n in ipairs(v or {}) do
				if entryByName(tostring(n)) then
					selected[tostring(n)] = true
				end
			end
		else
			selectedName = v ~= nil and entryByName(tostring(v)) and tostring(v) or nil
		end
		paint(true)
		if not silent then
			emit()
		end
	end
	function obj:SetOptions(newSource)
		rebuild(normalize(newSource))
	end
	obj.SetRows = obj.SetOptions
	function obj:Open(state)
		setOpen(state ~= false)
	end
	function obj:Destroy()
		frame:Destroy()
	end

	rebuild(normalize(isTable and cfg.Rows or cfg.Options))
	if cfg.Default ~= nil then
		obj:Set(cfg.Default, true)
	end
	setFlag(owner, cfg, obj:Get())
	return obj
end

function Tab:AddDropdown(cfg)
	return self:_dropdown("single", cfg)
end

function Tab:AddMultiDropdown(cfg)
	return self:_dropdown("multi", cfg)
end

function Tab:AddTable(cfg)
	return self:_dropdown("table", cfg)
end

local DISABLED_TEXT = 0.45

local function attachDisabled(obj, frame, initial)
	if type(obj) ~= "table" or not frame or obj.Disabled then
		return obj
	end
	local own, inherited, applied = false, false, false
	local overlay, dimmed = nil, {}
	-- Section и Label имеют AutomaticSize: дочерний оверлей менял бы их высоту,
	-- поэтому у них затемняется текст, а Section передаёт состояние элементам
	local auto = obj._children ~= nil or frame.AutomaticSize ~= Enum.AutomaticSize.None

	local function textTargets()
		if frame:IsA("TextLabel") then
			return { frame }
		end
		local body = frame:FindFirstChild("Body") or frame
		local head = body:FindFirstChild("Header")
		local title = (head or body):FindFirstChild("Title")
		return { title }
	end

	local function makeOverlay()
		local p = frame:FindFirstChildOfClass("UIPadding")
		local top = p and p.PaddingTop.Offset or 0
		local bottom = p and p.PaddingBottom.Offset or 0
		local left = p and p.PaddingLeft.Offset or 0
		local right = p and p.PaddingRight.Offset or 0
		local o = create("Frame", {
			Name = "DisabledOverlay",
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			Active = false,
			Position = UDim2.fromOffset(-left, -top),
			Size = UDim2.new(1, left + right, 1, top + bottom),
			ZIndex = 1000,
		}, frame)
		corner(o)
		return o
	end

	local function refresh()
		local state = own or inherited
		if state == applied then return end
		applied = state
		frame.Interactable = not state
		if auto then
			if state then
				for _, t in ipairs(textTargets()) do
					dimmed[t] = t.TextColor3
					t.TextColor3 = t.TextColor3:Lerp(Color3.new(0, 0, 0), DISABLED_TEXT)
				end
			else
				for t, color in pairs(dimmed) do
					t.TextColor3 = color
				end
				dimmed = {}
			end
		else
			if state then overlay = overlay or makeOverlay() end
			if overlay then overlay.Visible = state end
		end
		for _, child in ipairs(obj._children or {}) do
			child:_inherit(state)
		end
	end

	function obj:Disabled(v)
		if v == nil then v = true end
		own = v == true
		refresh()
		return self
	end
	function obj:_inherit(v)
		inherited = v
		refresh()
	end
	function obj:IsDisabled() return own or inherited end
	if initial then obj:Disabled(true) end
	return obj
end

for _, name in ipairs({
	"AddButton", "AddToggle", "AddSwitch", "AddSlider", "AddTextbox", "AddKeybind",
	"AddDropdown", "AddMultiDropdown", "AddTable",
	"AddSection", "AddCollapsingSection", "AddLabel",
}) do
	local orig = Tab[name]
	Tab[name] = function(self, cfg)
		local obj = orig(self, cfg)
		if type(obj) == "table" and obj.Frame then
			obj.Window = self.Window
			if name == "AddSection" or name == "AddCollapsingSection" then
				obj._children = {}
			end
			attachDisabled(obj, obj.Frame, type(cfg) == "table" and cfg.Disabled == true)
			if self._children then
				table.insert(self._children, obj)
				if self:IsDisabled() then obj:_inherit(true) end
			end
			if type(cfg) == "table" and cfg.Flag and obj.Get and obj.Set and self.Window then
				self.Window._flagObjs[cfg.Flag] = { obj = obj, kind = name }
			end
			if not obj.Tooltip then
				local ttText = type(cfg) == "table" and cfg.Tooltip or nil
				local target = obj.Frame
				local ttConnected = false
				local function bindTT()
					if ttConnected or not target then return end
					ttConnected = true
					target.MouseEnter:Connect(function()
						if ttText and ttText ~= "" then
							self.Window:ShowTooltip(ttText)
						end
					end)
					target.MouseLeave:Connect(function()
						if ttText and ttText ~= "" then
							self.Window:HideTooltip()
						end
					end)
				end
				if ttText and ttText ~= "" then bindTT() end
				function obj:Tooltip(text)
					ttText = text
					bindTT()
					return obj
				end
				obj.SetTooltip = obj.Tooltip
			end
		end
		return obj
	end
end

function Window:_writeSettings()
	self._dirty = false
	local data = FS.readJson(SETTINGS_PATH) or {}
	data[settingsKey(self.Config)] = {
		Transparency = self._transparency,
		Scale = self._scaleValue,
		CornerRadius = self._cornerRadius,
		Theme = self._themeName,
		MenuKey = encodeKey(self.ToggleKey),
		AutoSaveWindowSize = self._autoSaveWindowSize,
		WindowSize = self._savedWindowSize or { XS = 0, XO = math.floor(self.Window.AbsoluteSize.X / math.max(self._scale.Scale, 0.01) + 0.5), YS = 0, YO = math.floor(self.Window.AbsoluteSize.Y / math.max(self._scale.Scale, 0.01) + 0.5) },
	}
	FS.writeJson(SETTINGS_PATH, data)
end

function Window:_saveSettings()
	if not FS.available() then
		return
	end
	self._dirty = true
	self._saveToken = (self._saveToken or 0) + 1
	local token = self._saveToken
	task.delay(0.4, function()
		if token ~= self._saveToken or not self._dirty then
			return
		end
		self:_writeSettings()
	end)
end

function Window:AddCleanup(item)
	if item ~= nil then
		table.insert(self._cleanup, item)
	end
	return item
end
Window.OnUnload = Window.AddCleanup

local function runCleanup(item)
	local t = typeof(item)
	if t == "function" then
		item()
	elseif t == "RBXScriptConnection" then
		item:Disconnect()
	elseif t == "Instance" then
		item:Destroy()
	elseif t == "thread" then
		task.cancel(item)
	elseif t == "table" then
		if type(item.Destroy) == "function" then
			item:Destroy()
		elseif type(item.Disconnect) == "function" then
			item:Disconnect()
		end
	end
end

function Window:Unload()
	if self._unloaded then
		return
	end
	self._unloaded = true
	if self._dirty and FS.available() then
		self:_writeSettings()
	end
	self._saveToken = (self._saveToken or 0) + 1
	if type(self._onUnload) == "function" then
		local ok, err = pcall(self._onUnload)
		if not ok then
			warn("[MorbityLib] OnUnload error: " .. tostring(err))
		end
	end
	for i = #self._cleanup, 1, -1 do
		local ok, err = pcall(runCleanup, self._cleanup[i])
		if not ok then
			warn("[MorbityLib] cleanup error: " .. tostring(err))
		end
	end
	self._cleanup = {}
	self:Destroy()
end

function Window:GetConfigDir()
	return string.format("%s/%s/%s-%d", ROOT_FOLDER, sanitizeName(self.Config.Folder), getPlaceName(), game.PlaceId)
end

function Window:ListConfigs()
	local out = {}
	if FS.available() and type(listfiles) == "function" then
		local dir = self:GetConfigDir()
		if isfolder(dir) then
			local ok, files = pcall(listfiles, dir)
			for _, p in ipairs(ok and files or {}) do
				local n = tostring(p):match("([^/\\]+)%.cfg$")
				if n then
					out[#out + 1] = n
				end
			end
		end
	end
	table.sort(out)
	return out
end

function Window:SaveConfig(name)
	name = sanitizeName(name)
	if name == "" then
		return false, "Введите имя конфига"
	end
	if not FS.available() then
		return false, "Файловая система недоступна"
	end
	local flags = {}
	for flag, entry in pairs(self._flagObjs) do
		local v = self.Flags[flag]
		if v == nil and entry.kind == "AddKeybind" then
			v = "None"
		end
		if v ~= nil then
			flags[flag] = typeof(v) == "EnumItem" and encodeKey(v) or v
		end
	end
	local ok, err = FS.writeJson(self:GetConfigDir() .. "/" .. name .. ".cfg", {
		ID = self.Config.ID,
		Version = self.Config.Version,
		Flags = flags,
		Window = { Transparency = self._transparency, Scale = self._scaleValue },
	})
	if not ok then
		return false, tostring(err)
	end
	return true, name
end

function Window:LoadConfig(name)
	name = sanitizeName(name)
	if name == "" then
		return false, "Выберите конфиг"
	end
	local data = FS.readJson(self:GetConfigDir() .. "/" .. name .. ".cfg")
	if not data or type(data.Flags) ~= "table" then
		return false, "Конфиг не найден или повреждён"
	end
	local ws = data.Window
	if type(ws) == "table" then
		if tonumber(ws.Transparency) then self:SetTransparency(ws.Transparency); if self._settingsTransparencySlider then self._settingsTransparencySlider:Set(ws.Transparency, true) end end
		if tonumber(ws.Scale) then self:SetScale(ws.Scale); if self._settingsScaleSlider then self._settingsScaleSlider:Set(ws.Scale, true) end end
	end
	if type(data.Settings) == "table" then
		local st = data.Settings
		if tonumber(st.Transparency) then self:SetTransparency(st.Transparency) end
		if tonumber(st.Scale) then self:SetScale(st.Scale) end
		self:_saveSettings()
	end
	for flag, entry in pairs(self._flagObjs) do
		local v = data.Flags[flag]
		if v ~= nil then
			local ok, err = pcall(function()
				if entry.kind == "AddKeybind" then
					v = parseKey(v)
				end
				entry.obj:Set(v)
			end)
			if not ok then
				warn("[MorbityLib] config flag '" .. tostring(flag) .. "': " .. tostring(err))
			end
		end
	end
	return true, name
end

function Window:DeleteConfig(name)
	name = sanitizeName(name)
	local path = self:GetConfigDir() .. "/" .. name .. ".cfg"
	if name == "" or not FS.available() or not isfile(path) then
		return false, "Конфиг не найден"
	end
	if type(delfile) ~= "function" then
		return false, "delfile недоступен"
	end
	local ok, err = pcall(delfile, path)
	return ok, ok and name or tostring(err)
end

function Window:AddSettingsTab(cfg)
	if self._settingsTab then
		return self._settingsTab
	end
	cfg = cfg or {}
	local conf = self.Config
	local tab = self:AddTab({
		Name = cfg.Name or "Settings",
		Icon = cfg.Icon,
		LayoutOrder = 1000000,
		_settings = true,
	})
	self._settingsTab = tab

	local cfgs = tab:AddSection({ Name = "Configs" })
	local nameBox = cfgs:AddTextbox({ Name = "Config name", Placeholder = "name" })
	local status
	local listDrop = cfgs:AddDropdown({
		Name = "Configs",
		Options = {},
		Placeholder = "Select...",
		Callback = function(name)
			if name then
				nameBox:Set(name, true)
			end
		end,
	})
	local function refresh()
		listDrop:SetOptions(self:ListConfigs())
	end
	local function target()
		local n = sanitizeName(nameBox:Get())
		if n == "" then
			n = sanitizeName(listDrop:Get())
		end
		return n
	end
	local function report(ok, msg, done)
		status.Frame.Visible = true
		status:Set(ok and (done .. ": " .. msg) or ("Ошибка: " .. tostring(msg)))
	end
	cfgs:AddButton({
		Name = "Save",
		Callback = function()
			local ok, msg = self:SaveConfig(target())
			report(ok, msg, "Сохранён")
			if ok then
				refresh()
			end
		end,
	})
	cfgs:SameLine()
	cfgs:AddButton({
		Name = "Load",
		Callback = function()
			local ok, msg = self:LoadConfig(target())
			report(ok, msg, "Загружен")
		end,
	})
	cfgs:SameLine()
	cfgs:AddButton({
		Name = "Delete",
		Callback = function()
			local ok, msg = self:DeleteConfig(target())
			report(ok, msg, "Удалён")
			if ok then
				refresh()
			end
		end,
	})
	cfgs:SameLine()
	cfgs:AddButton({ Name = "Refresh list", Callback = refresh })
	status = cfgs:AddLabel({ Text = "", Muted = true })
	status.Frame.Visible = false
	task.spawn(refresh)

	local menu = tab:AddSection({ Name = "Menu" })
	menu:AddKeybind({
		Name = "Menu key",
		Default = self.ToggleKey,
		Changed = function(key)
			self.ToggleKey = key
			self:_saveSettings()
		end,
	})
	local tSlider = menu:AddSlider({
		Name = "Transparency",
		Min = 0,
		Max = 1,
		Increment = 0.05,
		Default = self._transparency,
		Callback = function(v)
			self:SetTransparency(v)
			self:_saveSettings()
		end,
	})
	local sSlider = menu:AddSlider({
		Name = "Scale",
		Min = 0.5,
		Max = 1.5,
		Increment = 0.01,
		Default = self._scaleValue,
		Callback = function(v)
			self:SetScale(v)
			self:_saveSettings()
		end,
	})
	self._settingsTransparencySlider = tSlider
	self._settingsScaleSlider = sSlider
	menu:AddToggle({
		Name = "Auto save and apply window size",
		Default = self._autoSaveWindowSize,
		Callback = function(v)
			self._autoSaveWindowSize = v == true
			self:_saveSettings()
		end,
	})
	menu:AddToggle({
		Name = "Anonymous mode",
		Default = self._anon,
		Callback = function(v)
			self:SetAnonymous(v)
		end,
	})
	menu:AddButton({
		Name = "Reset menu",
		Callback = function()
			tSlider:Set(0.2)
			sSlider:Set(Library.Scale)
		end,
	})

	local unloadSec = tab:AddSection({ Name = "Script" })
	unloadSec:AddButton({
		Name = "Unload",
		Callback = function()
			self:Unload()
		end,
	})

	local about = tab:AddSection({ Name = "About" })
	about:AddLabel({
		Text = string.format("%s %s\nDeveloper: %s\nID: %s", conf.Name, conf.Version, conf.Developer, tostring(conf.ID)),
		Muted = true,
	})
	return tab
end

function Library:CreateKeyWindow(cfg)
	cfg = cfg or {}
	-- Optional saved-key fast path: callback must validate key and expiry itself.
	if type(cfg.SavedKeyPath) == "string" and cfg.SavedKeyPath ~= "" and type(readfile) == "function" and type(isfile) == "function" and isfile(cfg.SavedKeyPath) and type(cfg.ValidateSavedKey) == "function" then
		local okRead, savedKey = pcall(readfile, cfg.SavedKeyPath)
		if okRead and type(savedKey) == "string" then
			savedKey = savedKey:gsub("^%s+", ""):gsub("%s+$", "")
			if savedKey ~= "" then
				local okValid, valid, metadata = pcall(cfg.ValidateSavedKey, savedKey)
				if okValid and valid == true then
					if type(cfg.OnSuccess) == "function" then pcall(cfg.OnSuccess, savedKey, metadata) end
					return {
						AlreadyAuthorized = true,
						SavedKey = savedKey,
						Metadata = metadata,
						SetStatus = function() end,
						SetBusy = function() end,
						Submit = function() end,
						Destroy = function() end,
					}
				end
			end
		end
	end
	if type(cfg.SavedKeyPath) == "string" and cfg.SavedKeyPath ~= "" and type(readfile) == "function" and type(isfile) == "function" and isfile(cfg.SavedKeyPath) and type(cfg.ValidateSavedKey) == "function" then
		local okRead, savedKey = pcall(readfile, cfg.SavedKeyPath)
		if okRead and type(savedKey) == "string" and savedKey ~= "" then
			local okValid, valid, metadata = pcall(cfg.ValidateSavedKey, savedKey)
			if okValid and valid == true then
				if type(cfg.OnSuccess) == "function" then pcall(cfg.OnSuccess, savedKey, metadata) end
				return { AlreadyAuthorized = true, SavedKey = savedKey, Destroy = function() end }
			end
		end
	end
	local gui = create("ScreenGui", {
		Name = cfg.Name or "MorbityKey", DisplayOrder = 10, ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local win = create("Frame", {
		Name = "KSWindow", Active = true, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(380, 270),
		BackgroundColor3 = Theme.Window, BackgroundTransparency = 0.2, BorderSizePixel = 0,
	}, gui)
	corner(win)
	stroke(win, 0.5)
	shadow(win, 45, UDim2.new(0.005, 0, 0.005, 0), 0.5)
	optional("UIBlur", {}, win)
	pad(win, 15)
	list(win, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	label(win, {
		Name = "TextLabel", Text = cfg.Title or "MorbityHub x Key System", TextSize = 20,
		LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 32),
	})
	local box = create("TextBox", {
		Name = "TextBox", Text = cfg.Default or "", PlaceholderText = "write you key",
		PlaceholderColor3 = Theme.SubText, ClearTextOnFocus = false, FontFace = FONT_MAIN,
		TextSize = L.TextSmall, TextColor3 = Theme.Text, TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true,
		BackgroundColor3 = Theme.TabButton, BorderSizePixel = 0,
		LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 40),
	}, win)
	corner(box)
	pad(box, 0, 10, 0, 10)
	local status = label(win, {
		Name = "Status", Text = "Key status: -", TextSize = L.TextSmall, TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 22),
	})

	local busy = false
	local function button(text, order, onClick)
		local b = create("TextButton", {
			Name = "TextButton", Text = text, FontFace = FONT_MAIN, TextSize = L.Text,
			TextColor3 = Theme.Text, AutoButtonColor = false, BackgroundColor3 = Theme.Element,
			BackgroundTransparency = 0.7, BorderSizePixel = 0,
			LayoutOrder = order, Size = UDim2.new(1, 0, 0, L.ButtonH),
		}, win)
		corner(b)
		b.MouseEnter:Connect(function() tw(b, { BackgroundTransparency = 0.45 }, 0.15) end)
		b.MouseLeave:Connect(function() tw(b, { BackgroundTransparency = 0.7 }, 0.15) end)
		b.MouseButton1Click:Connect(function()
			if not busy then onClick() end
		end)
		return b
	end

	local obj = { Gui = gui, Window = win, Box = box }
	local function submit() fire(cfg.OnCheck, box.Text) end
	button("Check key", 4, submit)
	button("continue for free", 5, function() fire(cfg.OnFree) end)
	box.FocusLost:Connect(function(enter) if enter and not busy then submit() end end)

	local colors = { ok = Color3.fromRGB(120, 230, 140), error = Color3.fromRGB(255, 120, 120), info = Theme.SubText }
	function obj:SetStatus(text, kind)
		status.Text = "Key status: " .. tostring(text)
		status.TextColor3 = colors[kind or "info"] or Theme.SubText
	end
	function obj:SetBusy(v) busy = v == true end
	function obj:Submit() submit() end

	local conns, dragging, dragStart, startPos = {}, false, Vector2.zero, win.Position
	win.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging, dragStart, startPos = true, Vector2.new(i.Position.X, i.Position.Y), win.Position
		end
	end)
	conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = Vector2.new(i.Position.X, i.Position.Y) - dragStart
			win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	conns[#conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)
	function obj:Destroy()
		for _, c in ipairs(conns) do c:Disconnect() end
		gui:Destroy()
	end

	gui.Parent = resolveParent(cfg.Parent)
	return obj
end

-- PASTE into MorbityLibrary (lib.lua) right before the final `return Library`
do
	function Tab:AddSubSection(cfg)
		if type(cfg) == "string" then cfg = { Name = cfg } end
		local sec = self:AddCollapsingSection(cfg or {})
		sec.Frame.BackgroundTransparency = 0.9
		local p = sec.Page:FindFirstChildOfClass("UIPadding")
		if p then p.PaddingLeft = UDim.new(0, 12) end
		local guide = create("Frame", {
			Name = "Guide",
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 4, 0, L.HeaderH),
			Size = UDim2.new(0, 2, 1, -(L.HeaderH + 6)),
		}, sec.Frame)
		-- у закрытой подсекции высота полосы отрицательная и она все равно рисуется
		local function syncGuide()
			guide.Visible = sec.Page.Visible
		end
		sec.Page:GetPropertyChangedSignal("Visible"):Connect(syncGuide)
		syncGuide()
		return sec
	end

	-- toggle:Dropdown() -> container, opened with RMB on the toggle row
	local function attachDropdown(tab, toggle)
		local panelApi
		function toggle:Dropdown(cfg)
			if panelApi then return panelApi end
			cfg = cfg or {}
			local row = toggle.Frame
			local hit = row:FindFirstChild("Hit")

			local wrap = create("Frame", {
				Name = "ToggleDropdown",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = row.LayoutOrder,
				Size = UDim2.new(1, 0, 0, 0),
			}, row.Parent)
			list(wrap, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
			row.LayoutOrder = 1
			row.Parent = wrap
			wrap:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = Enum.HorizontalAlignment.Right
			row.ChildAdded:Connect(function(child)
				if child.Name == "InlineKeybind" then child.Position = UDim2.new(1, -100, 0.5, 0) end
			end)

			local panel = create("Frame", {
				Name = "Panel",
				BackgroundColor3 = Theme.Element,
				BackgroundTransparency = 0.85,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				LayoutOrder = 2,
				Size = UDim2.new(1, -12, 0, 0),
				Visible = false,
			}, wrap)
			corner(panel)
			local holder = create("Frame", {
				Name = "Content",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
			}, panel)
			pad(holder, 4, 0, 4, 0)
			list(holder, Enum.FillDirection.Vertical, L.ItemGap, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

			local arrow = label(row, {
				Name = "Arrow",
				Text = "▼",
				FontFace = FONT_ARROW,
				TextSize = 13,
				TextColor3 = Theme.SubText,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -80, 0.5, 0),
				Size = UDim2.fromOffset(16, 16),
				Rotation = -90,
			})

			local progress = create("NumberValue", { Value = 0 }, panel)
			local open, token = false, 0
			local function resize()
				local px = row.AbsoluteSize.Y / L.Elem1 -- current UIScale
				if px <= 0 then px = 1 end
				panel.Size = UDim2.new(1, -12, 0, holder.AbsoluteSize.Y / px * progress.Value)
			end
			progress.Changed:Connect(resize)
			holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)

			local function setOpen(state)
				if state == open then return end
				open = state
				token += 1
				local my = token
				if state then panel.Visible = true end
				smooth(progress, { Value = state and 1 or 0 }, L.CollapseAnim)
				smooth(arrow, { Rotation = state and 0 or -90 }, L.CollapseAnim)
				if not state then
					task.delay(L.CollapseAnim, function()
						if token == my then panel.Visible = false end
					end)
				end
			end
			if hit then
				hit.MouseButton2Click:Connect(function()
					if not toggle:IsDisabled() then setOpen(not open) end
				end)
			end

			panelApi = setmetatable({ Window = tab.Window, Page = holder, Frame = wrap, _order = 0 }, Tab)
			function panelApi:Open(state) setOpen(state ~= false) end
			function panelApi:IsOpen() return open end
			if cfg.Open then setOpen(true) end
			return panelApi
		end
	end

	local baseAddToggle = Tab.AddToggle
	function Tab:AddToggle(cfg)
		local toggle = baseAddToggle(self, cfg)
		attachDropdown(self, toggle)
		return toggle
	end
end

-- HUD: Watermark + Modules (v5)
-- PASTE into MorbityLibrary (lib.lua) right before the final `return Library`,
-- AFTER the SubSection / toggle:Dropdown block.
do
	local RunService = game:GetService("RunService")
	local Stats = game:GetService("Stats")

	local BG_IMAGE = "rbxassetid://120009664416253"
	local STATUS_OFF = Color3.fromRGB(55, 55, 55)
	local WM_HEIGHT, MOD_WIDTH, MOD_TITLE, ROW_H = 35, 280, 30, 40

	local function onColor()
		return Theme.Accent:Lerp(Theme.IconColor, 0.5)
	end

	local function readEntry(window)
		local data = FS.readJson(SETTINGS_PATH)
		local entry = data and data[settingsKey(window.Config)]
		return type(entry) == "table" and entry or {}, data or {}
	end

	-- инстанс, цвет которого берётся из темы
	local function themed(hud, inst, prop, key)
		inst[prop] = Theme[key]
		table.insert(hud.themed, { inst, prop, key })
		return inst
	end

	local function makePanel(hud, gui, name, rectOffset)
		local win = themed(hud, create("Frame", {
			Name = name,
			Active = true,
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
		}, gui), "BackgroundColor3", "Window")
		corner(win)
		themed(hud, stroke(win, 0.5), "Color", "Stroke")
		shadow(win, 45, UDim2.new(0.005, 0, 0.005, 0), 0.5)
		optional("UIBlur", {}, win)
		local bg = themed(hud, create("ImageLabel", {
			Name = "BackgroundImageLabel",
			BackgroundTransparency = 1,
			Image = BG_IMAGE,
			ImageRectOffset = rectOffset,
			ImageRectSize = Vector2.new(1295, 1295),
			ImageTransparency = 0.5,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
		}, win), "ImageColor3", "BgColor")
		corner(bg)
		return win
	end

	local FILTER_KEYS, FILTER_ALL = "Keybind functions", "Enabled + Keybind functions"

	-- закругление и прозрачность HUD берутся из настроек окна
	local function applyLook(window, root)
		local hud = window._hud
		local delta = (window._transparency or 0.2) - 0.2
		local radius = UDim.new(0, window._cornerRadius or L.Radius)
		for _, o in ipairs(root:GetDescendants()) do
			if o:IsA("UICorner") then
				o.CornerRadius = radius
			elseif o:IsA("GuiObject") and o.Name ~= "Status" then
				local base = hud.base[o]
				if not base then
					base = { o.BackgroundTransparency or 0, o.Name == "BackgroundImageLabel" and o.ImageTransparency or nil }
					hud.base[o] = base
				end
				if base[1] < 1 then
					o.BackgroundTransparency = math.clamp(base[1] + delta, 0, 1)
				end
				if base[2] then
					o.ImageTransparency = math.clamp(base[2] + delta, 0, 1)
				end
			end
		end
	end
	local function lookAll(window)
		if window._hud then
			applyLook(window, window._hud.wmGui)
			applyLook(window, window._hud.modGui)
		end
	end

	---------------------------------------------------------------- Watermark
	local function buildWatermark(window, hud)
		local win = makePanel(hud, hud.wmGui, "Window", Vector2.new(0, 350))
		win.Position = UDim2.new(1, -10, 0, 10)
		win.Size = UDim2.fromOffset(449, WM_HEIGHT)

		local content = create("Frame", {
			Name = "Content",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, win)
		pad(content, 5)
		local layout = list(content, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left)

		local order = 0
		local function nextOrder()
			order = order + 1
			return order
		end
		local function text(str, width)
			local l = themed(hud, label(content, {
				Text = str,
				TextSize = 14,
				LayoutOrder = nextOrder(),
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = width and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
				Size = UDim2.new(0, width or 0, 1, 0),
			}), "TextColor3", "Text")
			return l
		end
		local function separator()
			local s = themed(hud, create("Frame", {
				Name = "Separator",
				BackgroundTransparency = 0.85,
				BorderSizePixel = 0,
				LayoutOrder = nextOrder(),
				Size = UDim2.new(0, 2, 0, 16),
			}, content), "BackgroundColor3", "Accent")
			corner(s)
			-- мягкие концы
			create("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, s)
		end

		local icon = themed(hud, create("ImageLabel", {
			Name = "Icon",
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(25, 25),
		}, content), "ImageColor3", "IconColor")
		corner(icon)
		applyImage(icon, window.Config.IconAssetID)

		local nick = text("")
		separator()
		local fpsTitle = text("FPS")
		local fps = text("-", 30)
		separator()
		local pingTitle = text("Ping")
		local ping = text("-", 36)
		separator()
		local memTitle = text("Memory")
		local mem = text("-", 42)
		hud.wm = {
			FPS = { title = fpsTitle, value = fps, width = 30 },
			Ping = { title = pingTitle, value = ping, width = 36 },
			Memory = { title = memTitle, value = mem, width = 42 },
		}

		local function fit()
			win.Size = UDim2.fromOffset(layout.AbsoluteContentSize.X + 10, WM_HEIGHT)
		end
		window:_connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), fit)
		task.defer(fit)

		local frames, last = 0, os.clock()
		window:_connect(RunService.RenderStepped, function()
			frames = frames + 1
			local now = os.clock()
			if now - last < 0.5 then
				return
			end
			fps.Text = tostring(math.floor(frames / (now - last) + 0.5))
			frames, last = 0, now
			local lp = Players.LocalPlayer
			nick.Text = window._anon and "Anonymous" or (lp and (lp.DisplayName or lp.Name) or "Player")
			local okP, p = pcall(function()
				return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
			end)
			ping.Text = okP and tostring(math.floor(p + 0.5)) or "-"
			local okM, m = pcall(function()
				return Stats:GetTotalMemoryUsageMb()
			end)
			mem.Text = okM and tostring(math.floor(m + 0.5)) or "-"
			for _, slot in pairs(hud.wm) do
				if slot.get then
					local ok, v = pcall(slot.get)
					slot.value.Text = ok and tostring(v) or "-"
				end
			end
		end)
	end

	---------------------------------------------------------------- Modules
	local function buildModules(window, hud)
		local win = makePanel(hud, hud.modGui, "Window", Vector2.new(650, 0))
		win.Position = UDim2.new(1, -10, 0, 10 + WM_HEIGHT + 10)
		win.Size = UDim2.fromOffset(MOD_WIDTH, MOD_TITLE)
		win.ClipsDescendants = true

		themed(hud, label(win, {
			Name = "Modules",
			Text = "Modules",
			TextSize = 12,
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -10, 0, MOD_TITLE),
			TextXAlignment = Enum.TextXAlignment.Left,
		}), "TextColor3", "Text")

		local content = create("ScrollingFrame", {
			Name = "Content",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, MOD_TITLE),
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 0,
		}, win)
		pad(content, 5)
		local layout = list(content, Enum.FillDirection.Vertical, 5, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

		-- авто sizeY: по содержимому, но не выше экрана (дальше скролл)
		local function fit()
			local body = layout.AbsoluteContentSize.Y
			body = body > 0 and body + 10 or 0
			local screen = hud.modGui.AbsoluteSize.Y
			if screen > 0 then
				body = math.min(body, math.max(0, screen - win.Position.Y.Offset - MOD_TITLE - 10))
			end
			content.Size = UDim2.new(1, 0, 0, body)
			tw(win, { Size = UDim2.fromOffset(MOD_WIDTH, MOD_TITLE + body) }, 0.15)
		end
		window:_connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), fit)
		hud.content = content

		-- перетаскивание за заголовок; позиция хранится в library.cfg
		local saved = readEntry(window).HudModulesPos
		if type(saved) == "table" then
			win.Position = UDim2.new(1, tonumber(saved[1]) or -10, 0, tonumber(saved[2]) or 55)
		end
		local function place(x, y)
			local screen = hud.modGui.AbsoluteSize
			if screen.X > 0 and screen.Y > 0 then
				x = math.clamp(x, math.min(MOD_WIDTH - screen.X, 0), 0)
				y = math.clamp(y, 0, math.max(screen.Y - MOD_TITLE, 0))
			end
			win.Position = UDim2.new(1, x, 0, y)
		end
		local handle = create("TextButton", {
			Name = "DragHandle",
			Text = "",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, MOD_TITLE),
			ZIndex = 5,
		}, win)
		local drag
		window:_connect(handle.InputBegan, function(input)
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
				drag = { x = input.Position.X, y = input.Position.Y, px = win.Position.X.Offset, py = win.Position.Y.Offset }
			end
		end)
		window:_connect(UserInputService.InputChanged, function(input)
			local t = input.UserInputType
			if drag and (t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch) then
				place(drag.px + input.Position.X - drag.x, drag.py + input.Position.Y - drag.y)
			end
		end)
		window:_connect(UserInputService.InputEnded, function(input)
			local t = input.UserInputType
			if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then
				drag = nil
				hud.modPos = { win.Position.X.Offset, win.Position.Y.Offset }
				fit()
				window:_saveSettings()
			end
		end)
		window:_connect(hud.modGui:GetPropertyChangedSignal("AbsoluteSize"), function()
			place(win.Position.X.Offset, win.Position.Y.Offset)
			fit()
		end)
	end

	local function ensureHud(window)
		if window._hud then
			return window._hud
		end
		local saved = readEntry(window)
		local hud = {
			themed = {},
			records = {},
			containers = {},
			showModules = saved.HudModules ~= false,
			showWatermark = saved.HudWatermark ~= false,
			listening = nil,
			base = {},
			filter = saved.HudFilter == FILTER_ALL and FILTER_ALL or FILTER_KEYS,
		}
		window._hud = hud

		local parent = window.Gui.Parent or resolveParent()
		local function screenGui(name, enabled)
			local g = create("ScreenGui", {
				Name = name,
				DisplayOrder = 9998,
				Enabled = enabled,
				ResetOnSpawn = window.Gui.ResetOnSpawn,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			}, parent)
			-- координаты от самого верха экрана, а не из-под топбара
			pcall(function()
				g.IgnoreGuiInset = true
				g.ScreenInsets = Enum.ScreenInsets.None
			end)
			return g
		end
		hud.wmGui = screenGui("Watermark", hud.showWatermark)
		hud.modGui = screenGui("Modules", hud.showModules)
		buildWatermark(window, hud)
		buildModules(window, hud)
		lookAll(window)

		local function disabled(rec)
			return rec.obj.IsDisabled and rec.obj:IsDisabled()
		end

		window:_connect(UserInputService.InputBegan, function(input, processed)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			local key = input.KeyCode
			local rec = hud.listening
			if rec then
				hud.listening = nil
				task.defer(function()
					window._binding = false
					if key == Enum.KeyCode.Escape then
						return
					end
					local new = key ~= Enum.KeyCode.Backspace and key or nil
					if rec.kind == "key" then
						rec.obj:Set(new)
					else
						rec.key = new
						-- показать тот же бинд в меню
						if new and rec.obj.Keybind then
							rec.obj:Keybind()
						end
					end
				end)
				return
			end
			if processed or window._binding then
				return
			end
			for _, r in ipairs(hud.records) do
				if r.kind == "bool" then
					if r.key == key and not disabled(r) then
						if r.mode == "Hold" then
							r.set(true)
						else
							r.set(not r.get())
						end
					end
				elseif r.obj:Get() == key and r.obj:GetMode() == "Press" then
					r.flash = os.clock() + 0.25
				end
			end
		end)
		window:_connect(UserInputService.InputEnded, function(input)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			for _, r in ipairs(hud.records) do
				if r.kind == "bool" and r.mode == "Hold" and r.key == input.KeyCode then
					r.set(false)
				end
			end
		end)

		-- опрос состояния: ловит клики, бинды, silent Set и загрузку конфига
		window:_connect(RunService.Heartbeat, function()
			for i = #hud.records, 1, -1 do
				local r = hud.records[i]
				if not r.frame:IsDescendantOf(window.Gui) then
					table.remove(hud.records, i)
					if r.row then
						local holder = r.row.Parent
						r.row:Destroy()
						if holder and not holder:FindFirstChild("Function") then
							hud.containers[r.tab] = nil
							holder:Destroy()
						end
					end
				elseif r.refresh then
					r.refresh()
				end
			end
			-- пустые контейнеры табов прячем целиком
			for _, c in pairs(hud.containers) do
				local any = false
				for _, child in ipairs(c:GetChildren()) do
					if child.Name == "Function" and child.Visible then
						any = true
						break
					end
				end
				if c.Visible ~= any then
					c.Visible = any
				end
			end
		end)
		return hud
	end

	local function listen(window, rec)
		local hud = window._hud
		hud.listening = rec
		window._binding = true
	end

	local function rootTab(tabLike)
		for _, t in ipairs(tabLike.Window.Tabs) do
			if tabLike.Page == t.Page or tabLike.Page:IsDescendantOf(t.Page) then
				return t
			end
		end
		return nil
	end

	local function container(hud, tab)
		local c = hud.containers[tab]
		if c then
			return c
		end
		c = themed(hud, create("Frame", {
			Name = tab.Name .. "Container",
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			LayoutOrder = tab.Button.LayoutOrder,
			Size = UDim2.new(1, 0, 0, 0),
		}, hud.content), "BackgroundColor3", "Panel")
		corner(c)
		themed(hud, stroke(c, 0.8), "Color", "Stroke")
		shadow(c, 12, UDim2.new(0, -2, 0, -2), 0.7)
		pad(c, 5)
		list(c, Enum.FillDirection.Vertical, 5, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
		local head = themed(hud, label(c, {
			Name = "TabName",
			Text = tab.Name,
			TextSize = 14,
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 25),
			TextXAlignment = Enum.TextXAlignment.Left,
		}), "TextColor3", "Text")
		pad(head, 0, 0, 0, 5)
		hud.containers[tab] = c
		return c
	end

	local function buildRow(window, hud, rec, order)
		local row = themed(hud, create("TextButton", {
			Name = "Function",
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, ROW_H),
		}, container(hud, rec.tab)), "BackgroundColor3", "TabButton")
		corner(row)
		themed(hud, stroke(row, 0.8), "Color", "Stroke")
		shadow(row, 10, UDim2.new(), 0.7)

		local name = themed(hud, label(row, {
			Name = "FunctionName",
			Text = rec.name,
			TextSize = 14,
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.new(1, -80, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}), "TextColor3", "Text")

		local status = create("Frame", {
			Name = "Status",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -5, 0.5, 0),
			Size = UDim2.fromOffset(5, ROW_H - 10),
			BackgroundColor3 = STATUS_OFF,
			BorderSizePixel = 0,
		}, row)
		corner(status)
		themed(hud, stroke(status, 0.8), "Color", "Stroke")
		local gradient = create("UIGradient", {
			Rotation = 90,
			Enabled = false,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 120, 120)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 120, 120)),
			}),
		}, status)
		local flow = TweenService:Create(gradient,
			TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
			{ Offset = Vector2.new(0, 1) })

		local bind = create("TextButton", {
			Name = "Keybind",
			Text = "None",
			FontFace = FONT_MAIN,
			TextSize = 12,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -15, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(45, ROW_H - 10),
			BorderSizePixel = 0,
		}, row)
		themed(hud, bind, "BackgroundColor3", "TabButton")
		themed(hud, bind, "TextColor3", "SubText")
		corner(bind)
		themed(hud, stroke(bind, 0.8), "Color", "Stroke")
		pad(bind, 0, 5, 0, 5)
		local function fitName()
			name.Size = UDim2.new(1, -(bind.AbsoluteSize.X + 33), 1, 0)
		end
		bind:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitName)

		bind.MouseButton1Click:Connect(function()
			listen(window, rec)
		end)
		row.MouseButton1Click:Connect(function()
			if rec.obj.IsDisabled and rec.obj:IsDisabled() then
				return
			end
			if rec.kind == "bool" then
				rec.set(not rec.get())
			elseif rec.obj:GetMode() == "Press" then
				rec.flash = os.clock() + 0.25
				fire(rec.cfg.Callback, rec.obj:Get())
			end
		end)

		local shown, color = false, nil
		rec.row = row
		rec.refresh = function()
			local state, key
			if rec.kind == "bool" then
				state, key = rec.get() == true, rec.key
			else
				state = rec.obj:IsActive() or (rec.flash or 0) > os.clock()
				key = rec.obj:Get()
			end
			local visible = key ~= nil or hud.listening == rec
				or (hud.filter == FILTER_ALL and state)
			if row.Visible ~= visible then
				row.Visible = visible
			end
			local keyText = hud.listening == rec and "..." or (key and key.Name or "None")
			if bind.Text ~= keyText then
				bind.Text = keyText
			end
			name.TextTransparency = (rec.obj.IsDisabled and rec.obj:IsDisabled()) and 0.5 or 0
			local target = state and onColor() or STATUS_OFF
			if state ~= shown or target ~= color then
				local changed = state ~= shown
				shown, color = state, target
				tw(status, { BackgroundColor3 = target }, 0.25)
				if changed then
					flow:Cancel()
					gradient.Enabled = state
					gradient.Offset = Vector2.new(0, -1)
					if state then
						flow:Play()
					end
					-- "выстрел" полоски при переключении
					status.Size = UDim2.fromOffset(5, 6)
					tw(status, { Size = UDim2.fromOffset(5, ROW_H - 10) }, 0.3)
				end
			end
		end
	end

	-- "Enable" сам по себе ничего не говорит: берём заголовок секции
	local function displayName(frame, name)
		local low = name:lower()
		if low ~= "enable" and low ~= "enabled" then
			return name
		end
		local p = frame.Parent
		while p do
			local head
			if p.Name == "CollapsingSection" then
				head = p:FindFirstChild("Header")
			elseif p.Name == "Section" then
				head = p:FindFirstChild("Body")
			end
			local title = head and head:FindFirstChild("Title")
			if title then
				return title.Text
			end
			p = p.Parent
		end
		return name
	end

	local function applyBind(rec, b)
		rec.key = parseKey(b.Key)
		rec.mode = b.Mode == "Hold" and "Hold" or "Toggle"
		if rec.key and rec.obj.Keybind then
			rec.obj:Keybind()
		end
	end

	local function register(tabLike, obj, cfg, kind, get, set)
		local window = tabLike.Window
		local hud = ensureHud(window)
		local rec = {
			kind = kind, obj = obj, cfg = cfg, frame = obj.Frame,
			get = get, set = set, mode = "Toggle",
			name = displayName(obj.Frame, cfg.Name or "Function"),
			tab = rootTab(tabLike),
		}
		table.insert(hud.records, rec)
		-- настройки меню в список модулей не попадают; Module = false прячет элемент
		if rec.tab and rec.tab ~= window._settingsTab and rec.tab.Name ~= "Settings" and cfg.Module ~= false then
			hud.order = (hud.order or 0) + 1
			buildRow(window, hud, rec, hud.order)
			applyLook(window, hud.modGui)
			rec.refresh()
		end
		return rec
	end

	-- инлайн-бинд в самом меню (заменяет старый, чтобы меню и HUD видели один ключ)
	local function attachMenuBind(window, obj, rec, offsetX)
		local btn
		function obj:_bindListen()
			obj:Keybind()
			listen(window, rec)
		end
		function obj:Keybind(kcfg)
			if type(kcfg) == "table" then
				if kcfg.Default ~= nil then
					rec.key = parseKey(kcfg.Default)
				end
				if kcfg.Mode == "Hold" or kcfg.Mode == "Toggle" then
					rec.mode = kcfg.Mode
				end
			end
			if not btn then
				btn = create("TextButton", {
					Name = "InlineKeybind",
					Text = "None",
					FontFace = FONT_MAIN,
					TextSize = 13,
					TextColor3 = Theme.Text,
					AutoButtonColor = false,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, offsetX, 0.5, 0),
					Size = UDim2.fromOffset(78, 22),
					BackgroundColor3 = Theme.TabButton,
					BorderSizePixel = 0,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 8,
				}, obj.Frame)
				corner(btn)
				stroke(btn, 0.7)
				btn.Visible = rec.key ~= nil
				btn.MouseButton1Click:Connect(function()
					listen(window, rec)
				end)
				btn.MouseButton2Click:Connect(function()
					window:ShowContextMenu({
						{ Name = "Mode: Toggle" .. (rec.mode == "Toggle" and " ✓" or ""), Callback = function() rec.mode = "Toggle" end },
						{ Name = "Mode: Hold" .. (rec.mode == "Hold" and " ✓" or ""), Callback = function() rec.mode = "Hold" end },
						{ Name = "Clear keybind", Callback = function() rec.key = nil end },
					})
				end)
				window:_connect(RunService.Heartbeat, function()
					local t = window._hud.listening == rec and "..." or (rec.key and rec.key.Name or "None")
					if btn.Text ~= t then
						btn.Text = t
					end
					-- без бинда кнопка не нужна
					btn.Visible = window._hud.listening == rec or rec.key ~= nil
				end)
			end
			return obj
		end
	end

	for name, offsetX in pairs({ AddToggle = -50, AddSwitch = -74 }) do
		local base = Tab[name]
		Tab[name] = function(self, cfg)
			cfg = cfg or {}
			local obj = base(self, cfg)
			local rec = register(self, obj, cfg, "bool",
				function() return obj:Get() end,
				function(v) obj:Set(v) end)
			attachMenuBind(self.Window, obj, rec, offsetX)
			local pending = self.Window._hud.pendingBinds
			if cfg.Flag and pending and pending[cfg.Flag] then
				applyBind(rec, pending[cfg.Flag])
			end
			return obj
		end
	end

	do
		local base = Tab.AddKeybind
		function Tab:AddKeybind(cfg)
			cfg = cfg or {}
			local obj = base(self, cfg)
			register(self, obj, cfg, "key")
			return obj
		end
	end

	-- slider:Toggle() / textbox:Toggle() тоже функции
	for _, name in ipairs({ "AddSlider", "AddTextbox" }) do
		local base = Tab[name]
		Tab[name] = function(self, cfg)
			cfg = cfg or {}
			local tab = self
			local obj = base(self, cfg)
			local baseToggle = obj.Toggle
			local done = false
			function obj:Toggle(tcfg)
				baseToggle(self, tcfg)
				if not done then
					done = true
					local c = type(tcfg) == "table" and tcfg or {}
					register(tab, obj, { Name = c.Name or cfg.Name, Module = c.Module, Flag = c.Flag }, "bool",
						function() return obj:GetToggle() end,
						function(v) obj:SetToggle(v) end)
				end
				return obj
			end
			return obj
		end
	end

	---------------------------------------------------------------- авто-флаги
	-- элементы без Flag получают "Таб/Секция/Имя", чтобы попадать в конфиги библиотеки
	local function sectionTitle(page)
		local p = page
		while p do
			local head
			if p.Name == "CollapsingSection" then
				head = p:FindFirstChild("Header")
			elseif p.Name == "Section" then
				head = p:FindFirstChild("Body")
			end
			local title = head and head:FindFirstChild("Title")
			if title then
				return title.Text
			end
			p = p.Parent
		end
		return ""
	end

	for _, method in ipairs({
		"AddToggle", "AddSwitch", "AddSlider", "AddTextbox", "AddKeybind",
		"AddDropdown", "AddMultiDropdown", "AddTable",
	}) do
		local base = Tab[method]
		Tab[method] = function(self, cfg)
			local copy = {}
			for k, v in pairs(cfg or {}) do
				copy[k] = v
			end
			local tab = rootTab(self)
			if not copy.Flag and tab and tab.Name ~= "Settings" and tab ~= self.Window._settingsTab then
				local used = self.Window._autoFlags or {}
				self.Window._autoFlags = used
				local id = tab.Name .. "/" .. sectionTitle(self.Page) .. "/" .. tostring(copy.Name or method)
				used[id] = (used[id] or 0) + 1
				copy.Flag = used[id] > 1 and (id .. "#" .. used[id]) or id
			end
			return base(self, copy)
		end
	end

	---------------------------------------------------------------- Window hooks
	-- смену стиля на лету подключить здесь: v = "Default" или "Compact"
	function Window:SetInterfaceStyle(v)
		self.InterfaceStyle = v
	end

	local baseSettings = Window.AddSettingsTab
	function Window:AddSettingsTab(cfg)
		if self._settingsTab then
			return self._settingsTab
		end
		-- старый ToggleKey = false успел сохраниться как "None": вернуть клавишу из конфига
		if not self.ToggleKey then
			self.ToggleKey = parseKey(self.Config.MenuKey) or Enum.KeyCode.RightShift
		end
		local tab = baseSettings(self, cfg)
		local hud = ensureHud(self)
		local interface = tab:AddSection({ Name = "Interface" })
		local sub = interface:AddSubSection("HUD")
		sub:AddToggle({
			Name = "Show modules ui",
			Default = hud.showModules,
			Callback = function(v)
				hud.showModules = v
				hud.modGui.Enabled = v
				self:_saveSettings()
			end,
		})
		sub:AddToggle({
			Name = "Show watermark ui",
			Default = hud.showWatermark,
			Callback = function(v)
				hud.showWatermark = v
				hud.wmGui.Enabled = v
				self:_saveSettings()
			end,
		})
		sub:AddDropdown({
			Name = "Modules list",
			Options = { FILTER_KEYS, FILTER_ALL },
			Default = hud.filter,
			Callback = function(v)
				hud.filter = v
				self:_saveSettings()
			end,
		})
		interface:AddDropdown({
			Name = "Theme",
			Options = self:GetThemes(),
			Default = self._themeName,
			Callback = function(v) self:SetTheme(v) end,
		})
		interface:AddDropdown({
			Name = "Interface Style",
			Options = { "Default", "Compact" },
			Default = self.Config.Style == "Compact" and "Compact" or "Default",
			Callback = function(v) self:SetInterfaceStyle(v) end,
		})
		if not self._compact then
			interface:AddDropdown({
				Name = "Corner radius",
				Options = { "5", "10" },
				Default = tostring(self._cornerRadius),
				Callback = function(v) self:SetCornerRadius(tonumber(v)) end,
			})
		end
		-- ставим Interface сразу после Menu
		local sections = {}
		for _, c in ipairs(tab.Page:GetChildren()) do
			if c.Name == "Section" and c ~= interface.Frame then
				sections[#sections + 1] = c
			end
		end
		table.sort(sections, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		if sections[2] then -- порядок: Configs, Menu, Interface
			local at = sections[2].LayoutOrder + 1
			for i = 3, #sections do
				sections[i].LayoutOrder = sections[i].LayoutOrder + 1
			end
			interface.Frame.LayoutOrder = at
		end
		return tab
	end

	local baseCreate = Library.CreateWindow
	function Library:CreateWindow(cfg)
		local window = baseCreate(self, cfg)
		ensureHud(window)
		return window
	end

	local baseWrite = Window._writeSettings
	function Window:_writeSettings()
		local old = readEntry(self)
		baseWrite(self)
		local entry, data = readEntry(self)
		local hud = self._hud
		if hud then
			entry.HudModules, entry.HudWatermark = hud.showModules, hud.showWatermark
			entry.HudModulesPos = hud.modPos or old.HudModulesPos
			entry.HudFilter = hud.filter
		else
			entry.HudModules, entry.HudWatermark = old.HudModules, old.HudWatermark
			entry.HudModulesPos = old.HudModulesPos
			entry.HudFilter = old.HudFilter
		end
		data[settingsKey(self.Config)] = entry
		FS.writeJson(SETTINGS_PATH, data)
	end

	local baseTheme = Window.SetTheme
	function Window:SetTheme(theme)
		baseTheme(self, theme)
		if self._hud then
			for _, t in ipairs(self._hud.themed) do
				if t[1].Parent then
					t[1][t[2]] = Theme[t[3]]
				end
			end
		end
	end

	-- Window:SetWatermark("FPS"|"Ping"|"Memory", title, getter); getter = nil возвращает стандартный
	function Window:SetWatermark(name, title, get)
		local slot = ensureHud(self).wm[name]
		if not slot then return false end
		slot.get = get
		slot.title.Text = get and (title or name) or name
		slot.value.AutomaticSize = get and Enum.AutomaticSize.X or Enum.AutomaticSize.None
		slot.value.Size = UDim2.new(0, get and 0 or slot.width, 1, 0)
		return true
	end

	-- API для своих настроек и конфигов
	function Window:SetHud(which, v)
		local hud = ensureHud(self)
		v = v == true
		if which == "modules" then
			hud.showModules, hud.modGui.Enabled = v, v
		elseif which == "watermark" then
			hud.showWatermark, hud.wmGui.Enabled = v, v
		end
		self:_saveSettings()
	end
	function Window:GetHud(which)
		local hud = ensureHud(self)
		if which == "modules" then
			return hud.showModules
		end
		return hud.showWatermark
	end
	function Window:GetBinds()
		local out = {}
		for _, r in ipairs(ensureHud(self).records) do
			if r.kind == "bool" and r.cfg.Flag then
				out[r.cfg.Flag] = { Key = encodeKey(r.key), Mode = r.mode }
			end
		end
		return out
	end
	-- можно вызывать до создания тогглов: бинд применится при регистрации
	function Window:SetBinds(binds)
		if type(binds) ~= "table" then
			return
		end
		local hud = ensureHud(self)
		hud.pendingBinds = binds
		for _, r in ipairs(hud.records) do
			local b = r.kind == "bool" and r.cfg.Flag and binds[r.cfg.Flag]
			if b then
				applyBind(r, b)
			end
		end
	end

	local baseSave = Window.SaveConfig
	function Window:SaveConfig(name)
		local ok, result = baseSave(self, name)
		if ok then
			local path = self:GetConfigDir() .. "/" .. result .. ".cfg"
			local data = FS.readJson(path)
			if data then
				data.Binds = self:GetBinds()
				FS.writeJson(path, data)
			end
		end
		return ok, result
	end

	local baseLoad = Window.LoadConfig
	function Window:LoadConfig(name)
		local ok, result = baseLoad(self, name)
		if ok then
			local data = FS.readJson(self:GetConfigDir() .. "/" .. result .. ".cfg")
			self:SetBinds(data and data.Binds)
		end
		return ok, result
	end

	local baseRadius = Window.SetCornerRadius
	function Window:SetCornerRadius(r)
		baseRadius(self, r)
		lookAll(self)
	end

	local baseTransparency = Window.SetTransparency
	function Window:SetTransparency(v)
		baseTransparency(self, v)
		lookAll(self)
	end

	-- без твинов на каждый элемент меню: они и давали фриз при открытии/закрытии
	function Window:SetVisible(state)
		state = state == true
		if self.Visible == state then
			return
		end
		self.Visible = state
		if self._inputSink then
			self._inputSink.Visible = state
			self._inputSink.Modal = state
		end
		if state then
			self._prevMouseBehavior = UserInputService.MouseBehavior
			self._prevMouseIcon = UserInputService.MouseIconEnabled
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = true
		else
			self:HideTooltip()
			self:HideContextMenu()
			if self._prevMouseBehavior ~= nil then
				UserInputService.MouseBehavior = self._prevMouseBehavior
			end
			if self._prevMouseIcon ~= nil then
				UserInputService.MouseIconEnabled = self._prevMouseIcon
			end
		end
		self.Gui.Enabled = state
	end

	local baseDestroy = Window.Destroy
	function Window:Destroy()
		if self._hud then
			self._hud.wmGui:Destroy()
			self._hud.modGui:Destroy()
		end
		baseDestroy(self)
	end
end

-- Compact style: CONFIG.Style = "Compact". "Default" оставляет прежний вид.
do
	local BAR_H, SIDE_W, PREVIEW_W, SEARCH_H = 50, 200, 300, 50
	local rgb = Color3.fromRGB
	local function copyOf(cfg, key)
		if type(cfg) == "string" then
			return { [key or "Name"] = cfg }
		end
		return table.clone(cfg or {})
	end

	local function drop(parent, class)
		local child = parent:FindFirstChildOfClass(class)
		if child then child:Destroy() end
	end

	-- number / "123" / rbxassetid / getcustomasset / base64 / url
	local function iconImage(parent, src, props)
		if src == nil or src == "" then return nil end
		if type(src) == "string" and src:match("^%d+$") then src = tonumber(src) end
		props.BackgroundTransparency = 1
		props.BorderSizePixel = 0
		props.ScaleType = Enum.ScaleType.Fit
		local image = create("ImageLabel", props, parent)
		applyImage(image, src)
		return image
	end

	local function box(parent, props)
		props.BorderSizePixel = 0
		if props.BackgroundColor3 == nil then props.BackgroundTransparency = 1 end
		return create("Frame", props, parent)
	end

	---------------------------------------------------------------- окно
	local function styleWindow(window, cfg)
		local conf = window.Config
		local win, bar, content = window.Window, window._bar, window._content

		drop(win, "UIPadding")
		win:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 0)
		stroke(win, 0.5)

		for _, class in ipairs({ "UIListLayout", "UIPadding", "UIShadow", "UIStroke" }) do
			drop(bar, class)
		end
		bar.Size = UDim2.new(1, 0, 0, BAR_H)
		window._iconLabel.Position = UDim2.fromOffset(12, 10)
		window._iconLabel.Size = UDim2.fromOffset(30, 30)
		box(bar, { Position = UDim2.fromOffset(54, 10), Size = UDim2.fromOffset(1, 30), BackgroundColor3 = Theme.Stroke }).BackgroundTransparency = 0.85

		local tabsFrame = window._tabScroll.Parent
		tabsFrame.Position = UDim2.fromOffset(72, 0)
		tabsFrame.Size = UDim2.new(1, -332, 1, 0)
		tabsFrame.BackgroundTransparency = 1
		drop(tabsFrame, "UIPadding")
		drop(tabsFrame, "UIShadow")
		window._tabScroll:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 26)

		-- игрок, а за ним единственная кнопка настроек
		local player = window._player
		drop(player, "UIShadow")
		drop(player, "UIPadding")
		pad(player, 4)
		stroke(player, 0.5)
		player.AnchorPoint = Vector2.new(1, 0.5)
		player.Position = UDim2.new(1, -50, 0.5, 0)
		player.Size = UDim2.fromOffset(170, 32)
		player.BackgroundTransparency = 0
		window._avatar.Size = UDim2.fromOffset(24, 24)
		window._infoSize = UDim2.new(1, -29, 1, 0)
		window._info.Size = window._infoSize
		drop(window._nameLabel, "UIPadding")
		pad(window._nameLabel, 0, 4, 0, 4)
		window._nameLabel.Size = UDim2.new(1, 0, 1, 0)
		window._nameLabel.TextSize = 14
		window._nameLabel.TextYAlignment = Enum.TextYAlignment.Center
		window._subLabel.Visible = false

		local gear = create("TextButton", {
			Name = "SettingsButton", Text = conf.SettingsIcon and "" or "⚙", FontFace = FONT_MAIN, TextSize = 18,
			TextColor3 = Theme.SubText, AutoButtonColor = false, BackgroundColor3 = Theme.Panel, BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(32, 32),
		}, bar)
		corner(gear)
		stroke(gear, 0.5)
		iconImage(gear, conf.SettingsIcon, { Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(18, 18) })
		window._gear = gear

		local body = box(win, { Name = "Body", LayoutOrder = 1, Size = UDim2.new(1, 0, 1, -BAR_H) })
		content.Parent = body
		content.Position = UDim2.fromOffset(SIDE_W, 0)
		content.Size = UDim2.new(1, -SIDE_W, 1, 0)
		drop(content, "UIShadow")
		drop(content, "UIStroke")
		box(body, { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Stroke, ZIndex = 5 }).BackgroundTransparency = 0.85
		window._divider = box(body, { Position = UDim2.fromOffset(SIDE_W, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = Theme.Stroke, ZIndex = 5 })
		window._divider.BackgroundTransparency = 0.85
		window._sidebar = box(body, { Name = "Sidebar", Size = UDim2.new(0, SIDE_W, 1, 0) })
		window._previewHost = box(body, {
			Name = "PreviewHost", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, PREVIEW_W, 1, 0), Visible = false,
		})
		stroke(window._previewHost, 0.8)
		for _, panel in ipairs({ window._sidebar, window._previewHost }) do
			panel.BackgroundColor3 = Theme.Content
			panel.BackgroundTransparency = content.BackgroundTransparency
			corner(panel)
		end

		local grip = create("TextButton", {
			Name = "SidebarGrip", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.new(0, 8, 1, 0), ZIndex = 20,
		}, body)
		window._grip = grip
		local dragX, dragW
		grip.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragX, dragW = input.Position.X, window._sideW
				window._divider.BackgroundColor3 = Theme.Accent
			end
		end)
		window:_connect(UserInputService.InputChanged, function(input)
			if dragX and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				window:SetSidebarWidth(dragW + (input.Position.X - dragX) / math.max(window._scale.Scale, 0.01))
			end
		end)
		window:_connect(UserInputService.InputEnded, function(input)
			if dragX and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				dragX = nil
				window._divider.BackgroundColor3 = Theme.Stroke
				window:_saveSettings()
			end
		end)
		window:_layoutSide()

		if window._searchBar then
			window._searchBar.Position = UDim2.fromOffset(10, 10)
			window._searchBar.Size = UDim2.new(1, -20, 0, 32)
			window._searchHeight = SEARCH_H
		end
		if cfg.Position == nil then
			local s = window._scale.Scale
			win.Position = UDim2.new(0.5, -win.Size.X.Offset * s / 2, 0.5, -win.Size.Y.Offset * s / 2)
		end

		gear.MouseButton1Click:Connect(function()
			local last = window._lastCategory and window._lastCategory.last
			if window.Selected == window._settingsTab and last then
				window:SelectTab(last)
			else
				window:SelectTab(window._settingsTab)
			end
		end)
	end

	local MINI_W, MAX_W = 54, 320

	function Window:SetSidebarWidth(width)
		if not self._compact then return end
		width = math.clamp(math.floor(width + 0.5), MINI_W, MAX_W)
		if width < 110 then width = MINI_W end -- только иконки
		self._sideW = width
		self:_layoutSide()
	end

	function Window:_layoutSide()
		local w = self._sideW
		local mini = w < 110
		self._sidebar.Size = UDim2.new(0, w, 1, 0)
		self._divider.Position = UDim2.fromOffset(w, 0)
		self._grip.Position = UDim2.fromOffset(w - 4, 0)
		self._content.Position = UDim2.fromOffset(w, 0)
		self._content.Size = UDim2.new(1, -w - (self._previewHost.Visible and PREVIEW_W or 0), 1, 0)
		for _, t in ipairs(self.Tabs) do
			if t._compact then
				t.Text.Visible = not mini
				t.Icon.AnchorPoint = Vector2.new(mini and 0.5 or 0, 0.5)
				t.Icon.Position = mini and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 12, 0.5, 0)
			end
		end
		for _, item in ipairs(self._sideItems) do
			item.title.Visible = not mini
			if item.image then
				item.image.AnchorPoint = Vector2.new(mini and 0.5 or 0, 0)
				item.image.Position = mini and UDim2.new(0.5, 0, 0, 6) or UDim2.fromOffset(12, 6)
			end
		end
	end

	local baseWriteSide = Window._writeSettings
	function Window:_writeSettings()
		baseWriteSide(self)
		if not (self._compact and self._sideW) then return end
		local data = FS.readJson(SETTINGS_PATH)
		local entry = data and data[settingsKey(self.Config)]
		if entry then
			entry.SidebarWidth = self._sideW
			FS.writeJson(SETTINGS_PATH, data)
		end
	end

	local baseCreate = Library.CreateWindow
	function Library:CreateWindow(cfg)
		cfg = cfg or {}
		local style = cfg.Style or (cfg.Config and cfg.Config.Style) or CONFIG.Style
		if style ~= "Compact" then
			return baseCreate(self, cfg)
		end
		L.Elem1, L.ButtonH, L.DropH, L.SliderH = 42, 42, 42, 42
		L.Text, L.TextSmall, L.TabText = 15, 14, 15
		L.TitlebarHeight, L.BarInner, L.PlayerInner = BAR_H, 30, 24
		L.ItemGap, L.PageGap = 6, 0
		FONT_MAIN = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium)
		FONT_TAB = FONT_MAIN

		local copy = copyOf(cfg)
		copy.Settings = false
		copy.Size = cfg.Size or UDim2.fromOffset(1000, 600)
		copy.MinWidth = cfg.MinWidth or 860
		local data = FS.readJson(SETTINGS_PATH)
		local entry = data and data[settingsKey({ ID = (cfg.Config and cfg.Config.ID) or CONFIG.ID, Style = "Compact" })]
		local savedSide = type(entry) == "table" and tonumber(entry.SidebarWidth) or SIDE_W
		local window = baseCreate(self, copy)
		window._compact = true
		window._categories = {}
		window._defaultCategory = cfg.DefaultCategory or "Modules"
		if window._themeName == "Default" then window:SetTheme("Default") end
		window._rightGap = 5
		window._sideW = savedSide
		window._sideItems = {}
		styleWindow(window, cfg)
		if cfg.Settings ~= false then
			window:AddSettingsTab(cfg.SettingsTab)
		end
		return window
	end

	local baseSetTransparency = Window.SetTransparency
	function Window:SetTransparency(v)
		baseSetTransparency(self, v)
		if self._compact and self._previewHost then
			self._sidebar.BackgroundTransparency = self._content.BackgroundTransparency
			self._previewHost.BackgroundTransparency = self._content.BackgroundTransparency
		end
	end

	local baseSetTheme = Window.SetTheme
	function Window:SetTheme(name)
		local compactDefault = (self._compact or self.Config.Style == "Compact") and (name == "Default" or name == "Olive")
		if compactDefault then
			-- те же зеленые цвета, что и в Default стиле
			local preset = table.clone(Themes.Default)
			preset.Accent = self.Config.AccentColor or preset.Accent
			preset.IconColor = self.Config.IconColor or preset.IconColor
			preset.BgColor = self.Config.BgColor or preset.BgColor
			self._themeName = "Default"
			baseSetTheme(self, preset)
		else
			baseSetTheme(self, name)
		end
		if self._compact then
			self:_compactSync()
		end
	end

	---------------------------------------------------------------- категории и сайдбар
	function Window:_category(name)
		for _, c in ipairs(self._categories) do
			if c.name == name then return c end
		end
		local category = { name = name }
		local button = create("TextButton", {
			Name = "Category", Text = name, FontFace = FONT_MAIN, TextSize = 15, TextColor3 = Theme.SubText,
			AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
			LayoutOrder = #self._categories + 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
		}, self._tabScroll)
		local scroll = create("ScrollingFrame", {
			Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, Visible = false,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Size = UDim2.fromScale(1, 1),
		}, self._sidebar)
		pad(scroll, 8)
		list(scroll, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
		category.button, category.list = button, scroll
		table.insert(self._categories, category)
		button.MouseButton1Click:Connect(function()
			local target = category.last or category.first
			if target then self:SelectTab(target) end
		end)
		return category
	end

	function Window:_compactSync()
		local tab = self.Selected
		if not tab or not tab._compact then return end
		local category = tab._category
		if category then
			category.last = tab
			self._lastCategory = category
		end
		local shown = category or self._lastCategory
		for _, c in ipairs(self._categories) do
			c.list.Visible = c == shown
			c.button.TextColor3 = c == category and Theme.Text or Theme.SubText
		end
		self._gear.TextColor3 = category and Theme.SubText or Theme.Text
		for _, t in ipairs(self.Tabs) do
			if t._preview then t._preview.holder.Visible = t == tab end
		end
		local hasPreview = tab._preview ~= nil
		self._previewHost.Visible = hasPreview
		self._content.Size = UDim2.new(1, -self._sideW - (hasPreview and PREVIEW_W or 0), 1, 0)
	end

	-- появление вкладки сверху вниз: элементы проявляются по очереди
	local function fadeProps(inst)
		if inst:IsA("UIStroke") then return { "Transparency" } end
		if not inst:IsA("GuiObject") then return nil end
		if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
			return { "BackgroundTransparency", "TextTransparency" }
		end
		if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
			return { "BackgroundTransparency", "ImageTransparency" }
		end
		return { "BackgroundTransparency" }
	end

	local function subtree(root, skip, out)
		out[#out + 1] = root
		for _, child in ipairs(root:GetChildren()) do
			if child ~= skip then subtree(child, skip, out) end
		end
		return out
	end

	local function collect(container, units)
		local items = {}
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("GuiObject") and child.Name ~= "Spacer" and child.Visible then
				items[#items + 1] = child
			end
		end
		table.sort(items, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		for _, child in ipairs(items) do
			local holder
			if child.Name == "Section" then
				local body = child:FindFirstChild("Body")
				holder = body and body:FindFirstChild("Content")
			elseif child.Name == "CollapsingSection" then
				holder = child:FindFirstChild("Content")
			end
			units[#units + 1] = subtree(child, holder, {})
			if holder and holder.Visible then collect(holder, units) end
		end
		return units
	end

	function Window:_finishAppear()
		local records = self._appear
		if not records then return end
		self._appear = nil
		for _, r in ipairs(records) do
			r.tween:Cancel()
			r.inst[r.prop] = r.value
		end
	end

	function Window:_playAppear(tab)
		local records, last = {}, 0
		for index, unit in ipairs(collect(tab.Page, {})) do
			local wait = math.min(index - 1, 20) * 0.035
			for _, inst in ipairs(unit) do
				for _, prop in ipairs(fadeProps(inst) or {}) do
					local value = inst[prop]
					if value < 1 then
						inst[prop] = 1
						local tween = TweenService:Create(inst,
							TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, wait),
							{ [prop] = value })
						records[#records + 1] = { inst = inst, prop = prop, value = value, tween = tween }
						tween:Play()
						last = math.max(last, wait)
					end
				end
			end
		end
		self._appear = records
		task.delay(last + 0.2, function()
			if self._appear == records then self:_finishAppear() end
		end)
		local target = tab.Page.Position
		tab.Page.Position = target - UDim2.fromOffset(0, 10)
		smooth(tab.Page, { Position = target }, 0.25)
	end

	local baseSelect = Window.SelectTab
	function Window:SelectTab(tab, instant)
		if not self._compact then
			return baseSelect(self, tab, instant)
		end
		if not tab or self.Selected == tab then return end
		self:_finishAppear()
		baseSelect(self, tab, true)
		self:_compactSync()
		if not instant then self:_playAppear(tab) end
	end

	local baseSetOpen = Tab._setOpen
	function Tab:_setOpen(state, instant, keepPage)
		if not self._compact then
			return baseSetOpen(self, state, instant, keepPage)
		end
		self._open = state
		if not keepPage then self.Page.Visible = state end
		self.Button.BackgroundTransparency = state and 0 or 1
		self._accent.Visible = state
	end

	local baseAddTab = Window.AddTab
	function Window:AddTab(cfg)
		if not self._compact then
			return baseAddTab(self, cfg)
		end
		cfg = copyOf(cfg)
		local icon = cfg.Icon
		if type(icon) ~= "table" then cfg.Icon = nil end
		local tab = baseAddTab(self, cfg)
		local button = tab.Button
		drop(button, "UIListLayout")
		drop(button, "UIPadding")
		button.Size = UDim2.new(1, 0, 0, 38)
		button.LayoutOrder = tab._order * 2

		if type(icon) ~= "table" and icon ~= nil and icon ~= "" then
			drop(tab.Icon, "TextLabel")
			if type(icon) == "string" and icon:match("^%d+$") then icon = tonumber(icon) end
			applyImage(tab.Icon, icon)
		end
		tab.Icon.AnchorPoint = Vector2.new(0, 0.5)
		tab.Icon.Position = UDim2.new(0, 12, 0.5, 0)
		tab.Icon.Size = UDim2.fromOffset(18, 18)
		tab.Text.Position = UDim2.fromOffset(40, 0)
		tab.Text.Size = UDim2.new(1, -44, 1, 0)
		tab.Text.TextSize = 14
		tab.Text.TextXAlignment = Enum.TextXAlignment.Left
		tab.Text.TextTransparency = 0
		button.ClipsDescendants = false
		tab._accent = box(button, {
			Name = "Accent", Position = UDim2.new(0, -5, 0, 7), Size = UDim2.new(0, 3, 1, -14),
			BackgroundColor3 = Theme.Accent, Visible = false,
		})
		corner(tab._accent)
		tab._compact = true

		if cfg._settings then
			-- настройки открываются только кнопкой в титлбаре
			button.Visible = false
			button.Parent = self._sidebar
		else
			local category = self:_category(cfg.Category or self._defaultCategory)
			category.first = category.first or tab
			tab._category = category
			button.Parent = cfg._section or category.list
		end
		tab:_setOpen(self.Selected == tab, true)
		self:_layoutSide()
		self:_compactSync()
		return tab
	end

	-- AddCategory / AddSidebarSection работают в обоих стилях (в Default это обычные табы)
	function Window:AddCategory(name)
		local window = self
		if self._compact then self:_category(name) end
		local api = { Name = name }
		function api:AddTab(cfg)
			local copy = copyOf(cfg)
			copy.Category = name
			return window:AddTab(copy)
		end
		function api:AddSidebarSection(cfg)
			local copy = copyOf(cfg)
			copy.Category = name
			return window:AddSidebarSection(copy)
		end
		return api
	end

	function Window:AddSidebarSection(cfg)
		cfg = copyOf(cfg)
		local window, holder = self, nil
		if self._compact then
			local category = self:_category(cfg.Category or self._defaultCategory)
			holder = box(category.list, {
				Name = "SidebarSection", LayoutOrder = (#self.Tabs + 1) * 2 - 1,
				AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
			})
			list(holder, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
			local head = box(holder, { LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 24) })
			local image = iconImage(head, cfg.Icon, {
				Position = UDim2.fromOffset(12, 6), Size = UDim2.fromOffset(12, 12), ImageColor3 = Theme.SubText,
			})
			local title = label(head, {
				Name = "Title", Text = string.upper(cfg.Name or "Section"), TextSize = 12, TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(image and 30 or 12, 0),
				Size = UDim2.new(1, -34, 1, 0),
			})
			table.insert(self._sideItems, { title = title, image = image })
			self:_layoutSide()
		end
		local section = {}
		function section:AddTab(tabCfg)
			local copy = copyOf(tabCfg)
			copy.Category = cfg.Category
			copy._section = holder
			return window:AddTab(copy)
		end
		return section
	end

	---------------------------------------------------------------- заголовки, группы, строки
	local baseElement = Tab._element
	function Tab:_element(name, height)
		local frame = baseElement(self, name, height)
		if self.Window._compact then
			if name == "Button" then
				frame.BackgroundTransparency = self._grouped and 1 or 0.5
				if not self._grouped then stroke(frame, 0.8) end
			elseif name ~= "Dropdown" and name ~= "MultiDropdown" and name ~= "Table" then
				frame.BackgroundColor3 = Theme.Raised
				frame.BackgroundTransparency = 0.5
				stroke(frame, 0.8)
			end
		end
		return frame
	end

	-- самостоятельный заголовок, не секция и не группа
	function Tab:AddHeader(cfg)
		cfg = copyOf(cfg)
		self._order = self._order + 1
		local frame = box(self.Page, { Name = "HeaderLabel", LayoutOrder = self._order, Size = UDim2.new(1, 0, 0, 28) })
		local image = iconImage(frame, cfg.Icon, {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(18, 18),
		})
		local text = label(frame, {
			Name = "Title", Text = cfg.Name or "Header", TextSize = L.TextSmall + 1,
			TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(image and 26 or 2, 0),
			Size = UDim2.new(1, -28, 1, 0),
		})
		local obj = { Frame = frame }
		function obj:SetText(t) text.Text = tostring(t) end
		function obj:Destroy() frame:Destroy() end
		return obj
	end

	local function headerIcon(title, src)
		if src == nil or src == "" then return end
		local padding = title:FindFirstChildOfClass("UIPadding") or pad(title, 0, 0, 0, 0)
		padding.PaddingLeft = UDim.new(0, padding.PaddingLeft.Offset + 22)
		iconImage(title, src, {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -22, 0.5, 0), Size = UDim2.fromOffset(15, 15),
		})
	end

	local function card(frame)
		frame.BackgroundColor3 = Theme.Element
		frame.BackgroundTransparency = 0.5
		local outline = frame:FindFirstChildOfClass("UIStroke") or stroke(frame, 0.5)
		outline.Transparency = 0.8
		if not frame:FindFirstChildOfClass("UICorner") then corner(frame) end
	end

	local baseSection = Tab.AddSection
	function Tab:AddSection(cfg)
		cfg = copyOf(cfg)
		local section = baseSection(self, cfg)
		local body = section.Frame:FindFirstChild("Body")
		if self.Window._compact then
			if not self._grouped then
				card(section.Frame)
				local padding = body:FindFirstChildOfClass("UIPadding")
				padding.PaddingTop = UDim.new(0, 4)
				padding.PaddingBottom = UDim.new(0, 6)
				padding.PaddingLeft = UDim.new(0, 5)
				padding.PaddingRight = UDim.new(0, 5)
				body:FindFirstChild("Title").Size = UDim2.new(1, 0, 0, 30)
				body:FindFirstChild("Title"):FindFirstChildOfClass("UIPadding").PaddingLeft = UDim.new(0, 6)
			end
			section._grouped = true
		end
		headerIcon(body:FindFirstChild("Title"), cfg.Icon)
		return section
	end

	local baseCollapsing = Tab.AddCollapsingSection
	function Tab:AddCollapsingSection(cfg)
		cfg = copyOf(cfg)
		local section = baseCollapsing(self, cfg)
		local head = section.Frame:FindFirstChild("Header")
		if self.Window._compact then
			if not self._grouped then
				card(section.Frame)
				head.BackgroundColor3 = Theme.Label
				head.BackgroundTransparency = 0.5
				corner(head)
			end
			section._grouped = true
		end
		headerIcon(head:FindFirstChild("Title"), cfg.Icon)
		return section
	end
	Tab.Collapsing = Tab.AddCollapsingSection
	Tab.AddGroup = Tab.AddCollapsingSection

	---------------------------------------------------------------- вид контролов
	local function pill(frame)
		local track = frame:FindFirstChild("Track")
		if not track then return end
		setCornerRadiusOn(track:FindFirstChildOfClass("UICorner"), UDim.new(1, 0))
		setCornerRadiusOn(track:FindFirstChild("Knob"):FindFirstChildOfClass("UICorner"), UDim.new(1, 0))
	end

	local baseToggle = Tab.AddToggle
	function Tab:AddToggle(cfg)
		local toggle = baseToggle(self, cfg)
		if self.Window._compact then pill(toggle.Frame) end
		return toggle
	end

	function Tab:AddCheckbox(cfg)
		local toggle = self:AddToggle(cfg)
		local track = toggle.Frame:FindFirstChild("Track")
		track.Size = UDim2.fromOffset(18, 18)
		setCornerRadiusOn(track:FindFirstChildOfClass("UICorner"), UDim.new(0, 4))
		track:FindFirstChild("Knob").Visible = false
		local mark = label(track, {
			Name = "Mark", Text = "✓", TextSize = 14, Size = UDim2.fromScale(1, 1), Visible = toggle:Get(),
		})
		track:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			mark.Visible = toggle:Get()
		end)
		return toggle
	end

	local baseSlider = Tab.AddSlider
	function Tab:AddSlider(cfg)
		local slider = baseSlider(self, cfg)
		if not self.Window._compact then return slider end
		-- одна строка: имя | трек | значение
		local body = slider.Frame:FindFirstChild("Body")
		local top, bar = body:FindFirstChild("Top"), body:FindFirstChild("Bar")
		drop(body, "UIListLayout")
		top.Size = UDim2.new(1, 0, 1, 0)
		top:FindFirstChild("Title").Size = UDim2.new(0.42, -5, 1, 0)
		local value = top:FindFirstChild("Value")
		value.Size = UDim2.new(0, 60, 1, -4)
		stroke(value, 0.5)
		bar.Position = UDim2.new(0.42, 0, 0, 0)
		bar.Size = UDim2.new(0.58, -68, 1, 0)
		bar:FindFirstChild("Track").Size = UDim2.new(1, -16, 0, 4)
		top.ChildAdded:Connect(function(child)
			if child.Name == "InlineToggle" then bar.Size = UDim2.new(0.58, -128, 1, 0) end
		end)
		return slider
	end

	local baseButton = Tab.AddButton
	function Tab:AddButton(cfg)
		local object = baseButton(self, cfg)
		if not self.Window._compact then return object end
		local frame = object.Frame
		frame.BackgroundTransparency = self._grouped and 1 or 0.5
		frame.ClipsDescendants = false -- иначе режет UIStroke кнопки
		local button = frame:FindFirstChild("Button")
		local under = box(frame, {
			Name = "Under", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, self._grouped and 0 or 5, 0.5, 0),
			BackgroundColor3 = Theme.TabButton, ZIndex = 1,
		})
		corner(under)
		stroke(under, 0.5)
		button.AnchorPoint = under.AnchorPoint
		button.Position = under.Position
		button.BackgroundTransparency = 1
		button.ZIndex = 2
		local function fit()
			local size = UDim2.fromOffset(measureText(button.Text, L.Text, FONT_MAIN) + 24, 28)
			button.Size, under.Size = size, size
		end
		button:GetPropertyChangedSignal("Text"):Connect(fit)
		fit()
		return object
	end

	for _, method in ipairs({ "AddDropdown", "AddMultiDropdown", "AddTable" }) do
		local base = Tab[method]
		Tab[method] = function(self, cfg)
			local object = base(self, cfg)
			if self.Window._compact then
				local head = object.Frame:FindFirstChild("Head")
				-- отступ 1px, чтобы обводку не срезал ClipsDescendants
				head.Position = UDim2.fromOffset(1, 1)
				head.Size = UDim2.new(1, -2, 0, head.Size.Y.Offset - 2)
				head.BackgroundColor3 = Theme.Raised
				head.BackgroundTransparency = 0.5
				stroke(head, 0.8)
			end
			return object
		end
	end

	---------------------------------------------------------------- 3D / ESP превью
	function Tab:AddPreview(cfg)
		cfg = copyOf(cfg)
		local window = self.Window
		local holder
		if self._compact then
			holder = box(window._previewHost, { Name = "Preview", Size = UDim2.fromScale(1, 1), Visible = false })
			pad(holder, 10)
		else
			self._order = self._order + 1
			holder = box(self.Page, { Name = "Preview", LayoutOrder = self._order, Size = UDim2.new(1, 0, 0, 340) })
		end
		label(holder, {
			Name = "Title", Text = cfg.Name or "Preview", TextSize = L.TextSmall + 1,
			TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 22),
		})
		local stage = box(holder, { Name = "Stage", Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 1, -30) })
		local view = create("ViewportFrame", {
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Theme.Element, BackgroundTransparency = 0.5, ClipsDescendants = true,
			BorderSizePixel = 0, Active = true, Ambient = rgb(200, 200, 200), LightColor = rgb(140, 140, 140),
		}, stage)
		create("UIAspectRatioConstraint", { AspectRatio = 9 / 16 }, view)
		corner(view)
		stroke(view, 0.6)
		local camera = create("Camera", { FieldOfView = 40 }, view)
		view.CurrentCamera = camera

		local overlay = box(view, { Name = "Overlay", Size = UDim2.fromScale(1, 1), ZIndex = 2, ClipsDescendants = true })
		local frame2d = box(overlay, { Name = "Box", Visible = false })
		local outline = stroke(frame2d, 0, Color3.new(1, 1, 1))
		local corners = {}
		for _, x in ipairs({ 0, 1 }) do
			for _, y in ipairs({ 0, 1 }) do
				for _, size in ipairs({ UDim2.new(0.25, 0, 0, 1), UDim2.new(0, 1, 0.18, 0) }) do
					table.insert(corners, box(frame2d, {
						AnchorPoint = Vector2.new(x, y), Position = UDim2.fromScale(x, y), Size = size,
						BackgroundColor3 = Color3.new(1, 1, 1),
					}))
				end
			end
		end
		local nameTag = label(frame2d, {
			Name = "NameTag", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -2),
			Size = UDim2.fromOffset(160, 14), TextSize = 12,
		})
		local distanceTag = label(frame2d, {
			Name = "DistanceTag", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 2),
			Size = UDim2.fromOffset(160, 14), TextSize = 12,
		})
		local health = box(frame2d, {
			Name = "Health", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(-4, 0),
			Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = rgb(90, 220, 110),
		})
		local tracer = box(overlay, { Name = "Tracer", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), Visible = false })

		local preview = { holder = holder, Frame = holder, _esp = {}, _yaw = 0 }
		local source, model = nil, nil

		local function render()
			if not model then
				frame2d.Visible, tracer.Visible = false, false
				return
			end
			local cf, size = model:GetBoundingBox()
			local radius = math.max(size.Magnitude / 2, 1)
			local distance = radius / math.sin(math.rad(camera.FieldOfView / 2))
			local offset = CFrame.Angles(0, preview._yaw, 0):VectorToWorldSpace(cf.LookVector * distance)
			camera.CFrame = CFrame.lookAt(cf.Position + offset, cf.Position)

			local esp = preview._esp
			local color = esp.Color or Color3.new(1, 1, 1)
			local width, height = view.AbsoluteSize.X, view.AbsoluteSize.Y
			if width <= 0 or height <= 0 then return end
			-- проекция вручную: камера вьюпорта не в workspace
			local tanHalf = math.tan(math.rad(camera.FieldOfView / 2))
			local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
			for sx = -1, 1, 2 do
				for sy = -1, 1, 2 do
					for sz = -1, 1, 2 do
						local world = cf:PointToWorldSpace(Vector3.new(size.X * sx, size.Y * sy, size.Z * sz) / 2)
						local p = camera.CFrame:PointToObjectSpace(world)
						local x = (p.X / (-p.Z * tanHalf * width / height) + 1) / 2
						local y = (1 - p.Y / (-p.Z * tanHalf)) / 2
						minX, minY = math.min(minX, x), math.min(minY, y)
						maxX, maxY = math.max(maxX, x), math.max(maxY, y)
					end
				end
			end
			frame2d.Visible = true
			frame2d.Position = UDim2.fromScale(minX, minY)
			frame2d.Size = UDim2.fromScale(maxX - minX, maxY - minY)
			outline.Enabled = esp.Box == true and esp.BoxType ~= "Corner"
			outline.Color = color
			for _, line in ipairs(corners) do
				line.Visible = esp.Box == true and esp.BoxType == "Corner"
				line.BackgroundColor3 = color
			end
			nameTag.Text = type(esp.Name) == "string" and esp.Name or (esp.Name and "Player" or "")
			distanceTag.Text = type(esp.Distance) == "string" and esp.Distance or (esp.Distance and "25m" or "")
			health.Visible = esp.Health == true

			tracer.Visible = esp.Tracer == true
			local ui = math.max(window._scale.Scale, 0.01)
			local fromX, fromY = width / 2, height
			local toX, toY = (minX + maxX) / 2 * width, maxY * height
			-- повернутые объекты ClipsDescendants не режет, поэтому конец линии держим внутри кадра
			toX, toY = math.clamp(toX, 0, width), math.clamp(toY, 0, height)
			local dx, dy = toX - fromX, toY - fromY
			tracer.Position = UDim2.fromScale((fromX + toX) / 2 / width, (fromY + toY) / 2 / height)
			tracer.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) / ui, math.max(1, math.ceil(1 / ui - 0.001)))
			tracer.Rotation = math.deg(math.atan2(dy, dx))
			tracer.BackgroundColor3 = color
		end

		-- Highlight в ViewportFrame не рисуется, поэтому красим копию модели
		local function rebuild()
			if model then
				model:Destroy()
				model = nil
			end
			if source then
				local archivable = source.Archivable
				source.Archivable = true
				local clone = source:Clone()
				source.Archivable = archivable
				if clone then
					if not clone:IsA("Model") then
						local wrapper = Instance.new("Model")
						clone.Parent = wrapper
						clone = wrapper
					end
					if preview._esp.Highlight then
						for _, d in ipairs(clone:GetDescendants()) do
							if d:IsA("Decal") or d:IsA("SurfaceAppearance") or d:IsA("Clothing") or d:IsA("ShirtGraphic") then
								d:Destroy()
							elseif d:IsA("BasePart") then
								d.Color = preview._esp.HighlightColor or preview._esp.Color or Color3.new(1, 0, 0)
								d.Material = Enum.Material.Neon
								if d:IsA("MeshPart") then d.TextureID = "" end
							end
						end
					end
					clone.Parent = view
					model = clone
				end
			end
			render()
		end

		function preview:SetModel(newModel)
			source = newModel
			rebuild()
		end
		-- Box, BoxType, Name, Distance, Health, Tracer, Highlight, Color, HighlightColor
		function preview:Set(key, value)
			preview._esp[key] = value
			if key == "Highlight" or key == "HighlightColor" or (key == "Color" and preview._esp.Highlight) then
				rebuild()
			else
				render()
			end
		end
		function preview:SetESP(esp)
			preview._esp = table.clone(esp or {})
			rebuild()
		end

		local lastX
		view.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then lastX = input.Position.X end
		end)
		window:_connect(UserInputService.InputChanged, function(input)
			if lastX and input.UserInputType == Enum.UserInputType.MouseMovement then
				preview._yaw = preview._yaw - (input.Position.X - lastX) * 0.01
				lastX = input.Position.X
				render()
			end
		end)
		window:_connect(UserInputService.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then lastX = nil end
		end)
		view:GetPropertyChangedSignal("AbsoluteSize"):Connect(render)

		self._preview = preview
		preview._esp = table.clone(cfg.ESP or {})
		if cfg.Model then
			preview:SetModel(cfg.Model)
		else
			local me = Players.LocalPlayer
			preview:SetModel(me.Character)
			window:_connect(me.CharacterAdded, function(character)
				task.delay(1, function()
					if holder.Parent then preview:SetModel(character) end
				end)
			end)
		end
		if window._compact then window:_compactSync() end
		return preview
	end
end

-- SameLine как в ImGui: group:AddButton{...}; group:SameLine(); group:AddButton{...}
do
	local SAMELINE_GAP = 5

	local function newCell(row, element, order)
		local cell = create("Frame", {
			Name = "SameLineCell", BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = order,
			AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
		}, row)
		element.Parent = cell
		local under = element:FindFirstChild("Under")
		if under then
			-- Compact: кнопка прижимается к краю ячейки, иначе к отступу добавляются поля карточки
			element.BackgroundTransparency = 1
			local outline = element:FindFirstChildOfClass("UIStroke")
			if outline then outline.Enabled = false end
			under.Position = UDim2.new(0, 0, 0.5, 0)
			element:FindFirstChild("Button").Position = under.Position
		end
		cell.Visible = element.Visible
		element:GetPropertyChangedSignal("Visible"):Connect(function() cell.Visible = element.Visible end)
		return cell
	end

	-- кнопки в Compact берут свою ширину, остальные делят остаток поровну
	local function fit(row)
		local cells, fixed, flexible = {}, 0, 0
		for _, cell in ipairs(row:GetChildren()) do
			if cell.Name == "SameLineCell" then
				local element = cell:FindFirstChildOfClass("Frame")
				local under = element and element:FindFirstChild("Under")
				cells[#cells + 1] = { cell = cell, under = under }
				if under then fixed = fixed + under.Size.X.Offset else flexible = flexible + 1 end
			end
		end
		-- от краев 10, как у одиночной кнопки; между элементами SAMELINE_GAP
		local padding = row:FindFirstChildOfClass("UIPadding") or pad(row, 0, 0, 0, 0)
		padding.PaddingLeft = UDim.new(0, 0)
		padding.PaddingRight = UDim.new(0, 0)
		local gaps = SAMELINE_GAP * (#cells - 1)
		for _, c in ipairs(cells) do
			if c.under then
				c.cell.Size = UDim2.new(0, c.under.Size.X.Offset, 0, 0)
			else
				c.cell.Size = UDim2.new(1 / flexible, -math.ceil((fixed + gaps) / flexible), 0, 0)
			end
		end
	end

	local function join(previous, frame)
		local row
		if previous.Parent.Name == "SameLineCell" then
			row = previous.Parent.Parent
		else
			row = create("Frame", {
				Name = "SameLineRow", BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = previous.LayoutOrder,
				AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
			}, previous.Parent)
			list(row, Enum.FillDirection.Horizontal, SAMELINE_GAP, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
			newCell(row, previous, 1)
		end
		newCell(row, frame, #row:GetChildren())
		fit(row)
		local under = frame:FindFirstChild("Under")
		if under then under:GetPropertyChangedSignal("Size"):Connect(function() fit(row) end) end
	end

	function Tab:SameLine()
		self._sameLine = true
	end

	for _, name in ipairs({ "AddButton", "AddToggle", "AddSwitch", "AddSlider", "AddDropdown", "AddMultiDropdown",
		"AddTextbox", "AddKeybind", "AddLabel", "AddHeader", "AddSeparator" }) do
		local base = Tab[name]
		if base then
			Tab[name] = function(self, ...)
				local same, previous = self._sameLine, self._lastFrame
				self._sameLine = nil
				local object = base(self, ...)
				local frame = type(object) == "table" and object.Frame or nil
				if same and frame and previous and previous.Parent then join(previous, frame) end
				self._lastFrame = frame
				return object
			end
		end
	end
end

-- пока меню открыто, колесо мыши не уходит в игру
do
	local ContextActionService = game:GetService("ContextActionService")
	local ACTION = "MorbityScrollSink"

	function Window:_scrollLock(state)
		if (self._locked == true) == state then return end
		self._locked = state
		local player = Players.LocalPlayer
		if state then
			pcall(function()
				ContextActionService:BindActionAtPriority(ACTION, function()
					return Enum.ContextActionResult.Sink
				end, false, Enum.ContextActionPriority.High.Value + 1000, Enum.UserInputType.MouseWheel)
			end)
			-- зум камеры фиксируется на текущей дистанции
			pcall(function()
				local camera = workspace.CurrentCamera
				local distance = (camera.CFrame.Position - camera.Focus.Position).Magnitude
				local low, high = player.CameraMinZoomDistance, player.CameraMaxZoomDistance
				distance = math.clamp(distance, low, high)
				self._zoom = { low, high }
				player.CameraMinZoomDistance = distance
				player.CameraMaxZoomDistance = distance
			end)
		else
			pcall(function() ContextActionService:UnbindAction(ACTION) end)
			if self._zoom then
				pcall(function()
					player.CameraMaxZoomDistance = self._zoom[2]
					player.CameraMinZoomDistance = self._zoom[1]
				end)
				self._zoom = nil
			end
		end
	end

	local baseCreate = Library.CreateWindow
	function Library:CreateWindow(cfg)
		local window = baseCreate(self, cfg)
		window:_scrollLock(window.Visible == true)
		return window
	end

	local baseVisible = Window.SetVisible
	function Window:SetVisible(state)
		baseVisible(self, state)
		self:_scrollLock(state == true)
	end

	local baseDestroy = Window.Destroy
	function Window:Destroy()
		self:_scrollLock(false)
		baseDestroy(self)
	end
end

-- Вставить в lib.lua прямо перед финальным `return Library`
do
	local RESTORE = "_styleswitch"

	---------------------------------------------------------------- 1. HUD: обычный кейбинд горит, пока зажат
	local baseKeybind = Tab.AddKeybind
	function Tab:AddKeybind(cfg)
		local object = baseKeybind(self, cfg)
		local baseIsActive = object.IsActive
		function object:IsActive()
			if self:GetMode() == "Press" then
				local key = self:Get()
				if typeof(key) == "EnumItem" and key.EnumType == Enum.UserInputType then return UserInputService:IsMouseButtonPressed(key) end
				return typeof(key) == "EnumItem" and UserInputService:IsKeyDown(key)
					and not UserInputService:GetFocusedTextBox()
			end
			return baseIsActive(self)
		end
		return object
	end

	---------------------------------------------------------------- 2. вкладка всегда открывается сверху
	local function scrollTop(tab)
		local page = tab and tab.Page
		if not page then return end
		if page:IsA("ScrollingFrame") then page.CanvasPosition = Vector2.zero end
		for _, child in ipairs(page:GetDescendants()) do
			if child:IsA("ScrollingFrame") then child.CanvasPosition = Vector2.zero end
		end
	end

	local baseSelect = Window.SelectTab
	function Window:SelectTab(tab, instant)
		if tab and tab ~= self.Selected then scrollTop(tab) end
		return baseSelect(self, tab, instant)
	end

	local baseVisible = Window.SetVisible
	function Window:SetVisible(state)
		if state and not self.Visible then scrollTop(self.Selected) end
		return baseVisible(self, state)
	end

	---------------------------------------------------------------- 3. смена Default <-> Compact на лету
	-- Compact меняет общие метрики и шрифт библиотеки, поэтому запоминаем исходные
	local baseMetrics, baseFont = table.clone(L), FONT_MAIN
	local memory = {} -- если файловой системы нет

	local function read(key)
		local data = FS.available() and FS.readJson(SETTINGS_PATH)
		if data then return data[key] end
		return memory[key]
	end

	local function write(key, value)
		memory[key] = value
		if FS.available() then
			local data = FS.readJson(SETTINGS_PATH) or {}
			data[key] = value
			FS.writeJson(SETTINGS_PATH, data)
		end
	end

	local baseCreate = Library.CreateWindow
	function Library:CreateWindow(cfg)
		cfg = table.clone(cfg or {})
		local id = tostring((cfg.Config and cfg.Config.ID) or CONFIG.ID)
		cfg.Style = read("style:" .. id) or cfg.Style or (cfg.Config and cfg.Config.Style) or CONFIG.Style
		for key, value in pairs(baseMetrics) do L[key] = value end
		FONT_MAIN, FONT_TAB = baseFont, baseFont
		local window = baseCreate(self, cfg)
		window._styleId = id
		window._onStyleChange = cfg.OnStyleChange
		return window
	end

	function Window:SetInterfaceStyle(style)
		style = style == "Compact" and "Compact" or "Default"
		if self._switching or style == (self._compact and "Compact" or "Default") then return end
		write("style:" .. self._styleId, style)
		local rebuild = self._onStyleChange
		if type(rebuild) ~= "function" then
			self:Notify("Стиль применится после перезапуска скрипта")
			return
		end
		self._switching = true
		if self:SaveConfig(RESTORE) then write("restore:" .. self._styleId, true) end
		task.defer(function()
			self:Unload()
			rebuild(style)
		end)
	end

	-- вызвать после загрузки модулей: вернёт значения, которые были до переключения
	function Window:RestoreStyleState()
		if not read("restore:" .. self._styleId) then return end
		write("restore:" .. self._styleId, false)
		self:LoadConfig(RESTORE)
		self:DeleteConfig(RESTORE)
	end
end

-- ColorPicker: квадрат насыщенность/яркость, полоса оттенка, поле HEX
do
	local HEIGHT, PANEL = 46, 150
	local WHITE = Color3.fromRGB(254, 254, 254) -- не 255, чтобы SetTheme не перекрасил

	local function toHex(c)
		return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end

	local function fromHex(s)
		local r, g, b = tostring(s):match("^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
		if r then return Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)) end
		return nil
	end

	-- AddColorPicker{ Name, Flag, Default = Color3 | "#RRGGBB", Callback = function(color3) }
	function Tab:AddColorPicker(cfg)
		cfg = cfg or {}
		local window = self.Window
		local start = typeof(cfg.Default) == "Color3" and cfg.Default or fromHex(cfg.Default) or Color3.new(1, 1, 1)
		local h, s, v = start:ToHSV()
		local current = start

		local frame = self:_element("ColorPicker", window._compact and 42 or HEIGHT)
		local head = create("TextButton", {
			Name = "Head", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, window._compact and 42 or HEIGHT),
		}, frame)
		label(head, {
			Name = "Title", Text = cfg.Name or "Color", TextSize = L.Text, TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -70, 1, 0),
		})
		local swatch = create("Frame", {
			Name = "Swatch", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(40, 22), BorderSizePixel = 0,
		}, head)
		corner(swatch)
		stroke(swatch, 0.4)

		local panel = create("Frame", {
			Name = "Picker", BackgroundTransparency = 1, Visible = false,
			Position = UDim2.fromOffset(8, window._compact and 42 or HEIGHT), Size = UDim2.new(1, -16, 0, PANEL),
		}, frame)
		local square = create("Frame", { Name = "Square", BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 100) }, panel)
		local function layer(color, rotation, from, to)
			local f = create("Frame", { Name = "Layer", BackgroundColor3 = color, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, square)
			create("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new(from, to) }, f)
		end
		layer(WHITE, 0, 0, 1)             -- слева белый
		layer(Color3.new(0, 0, 0), 90, 1, 0) -- снизу черный
		local function marker(parent)
			local m = create("Frame", {
				Name = "Marker", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10),
				BackgroundTransparency = 1, ZIndex = 3,
			}, parent)
			corner(m, UDim.new(1, 0))
			stroke(m, 0, WHITE)
			return m
		end
		local dot = marker(square)

		local hue = create("Frame", {
			Name = "Hue", BackgroundColor3 = WHITE, BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, 108), Size = UDim2.new(1, 0, 0, 12),
		}, panel)
		local keys = {}
		for i = 0, 6 do
			keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 1, 1))
		end
		create("UIGradient", { Color = ColorSequence.new(keys) }, hue)
		local hueDot = marker(hue)

		local hex = create("TextBox", {
			Name = "Hex", ClearTextOnFocus = false, FontFace = FONT_MAIN, TextSize = 13, TextColor3 = Theme.Text,
			BackgroundColor3 = Theme.TabButton, BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, 126), Size = UDim2.fromOffset(90, 20),
		}, panel)
		corner(hex)

		local obj = { Frame = frame }
		local function paint()
			square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			swatch.BackgroundColor3 = current
			dot.Position = UDim2.fromScale(s, 1 - v)
			hueDot.Position = UDim2.fromScale(h, 0.5)
			hex.Text = toHex(current)
		end
		local function commit(silent)
			paint()
			if cfg.Flag then window.Flags[cfg.Flag] = toHex(current) end
			if not silent then fire(cfg.Callback, current) end
		end
		function obj:Get() return current end
		function obj:Set(value, silent)
			local color = typeof(value) == "Color3" and value or fromHex(value)
			if not color then return end
			current = color
			h, s, v = color:ToHSV()
			commit(silent)
		end
		function obj:Destroy() frame:Destroy() end

		local function drag(area, apply)
			local active = false
			local function update(input)
				local size, pos = area.AbsoluteSize, area.AbsolutePosition
				if size.X <= 0 or size.Y <= 0 then return end
				apply(math.clamp((input.Position.X - pos.X) / size.X, 0, 1), math.clamp((input.Position.Y - pos.Y) / size.Y, 0, 1))
				current = Color3.fromHSV(h, s, v)
				commit(false)
			end
			local function pointer(input)
				return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
			end
			local hit = create("TextButton", { Name = "Hit", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, area)
			hit.InputBegan:Connect(function(input)
				if pointer(input) then active = true update(input) end
			end)
			window:_connect(UserInputService.InputChanged, function(input)
				if active and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					update(input)
				end
			end)
			window:_connect(UserInputService.InputEnded, function(input)
				if pointer(input) then active = false end
			end)
		end
		drag(square, function(x, y) s, v = x, 1 - y end)
		drag(hue, function(x) h = x end)
		hex.FocusLost:Connect(function()
			obj:Set(hex.Text)
			paint()
		end)

		local open = false
		head.MouseButton1Click:Connect(function()
			open = not open
			panel.Visible = open
			frame.Size = UDim2.new(1, 0, 0, (window._compact and 42 or HEIGHT) + (open and PANEL + 4 or 0))
		end)

		paint()
		if cfg.Flag then
			window.Flags[cfg.Flag] = toHex(current)
			window._flagObjs[cfg.Flag] = { obj = obj, kind = "AddColorPicker" }
		end
		obj.Window = window
		attachDisabled(obj, frame, cfg.Disabled == true)
		if self._children then
			table.insert(self._children, obj)
			if self:IsDisabled() then obj:_inherit(true) end
		end
		return obj
	end
end

-- AddPreview{ Auto = true }: превью следит за тогглами Box/Name/... своей вкладки
do
	local NAMES = {
		box = "Box", boxes = "Box", name = "Name", names = "Name", distance = "Distance",
		health = "Health", ["health bar"] = "Health", tracer = "Tracer", tracers = "Tracer",
		highlight = "Highlight", chams = "Highlight",
	}
	local base = Tab.AddPreview
	function Tab:AddPreview(cfg)
		local preview = base(self, cfg)
		if not (type(cfg) == "table" and cfg.Auto) then return preview end
		local tab, window, last = self, self.Window, {}
		window:_connect(game:GetService("RunService").Heartbeat, function()
			local state = {}
			for _, record in ipairs(window._hud and window._hud.records or {}) do
				local same = record.tab == tab or (tab._category and record.tab and record.tab._category == tab._category)
				local key = same and record.kind == "bool" and NAMES[string.lower(record.cfg.Name or "")]
				if key then state[key] = state[key] or record.get() == true end
			end
			for key, value in pairs(state) do
				if last[key] ~= value then
					last[key] = value
					preview:Set(key, value)
				end
			end
		end)
		return preview
	end
end

-- toggle:ColorPicker{ Default, Callback }: swatch on the toggle row, picker expands below
do
	local baseToggle = Tab.AddToggle
	function Tab:AddToggle(cfg)
		local toggle = baseToggle(self, cfg)
		local tab = self
		function toggle:ColorPicker(pc)
			local picker = tab:AddColorPicker({ Name = pc.Name, Default = pc.Default, Flag = pc.Flag, Callback = pc.Callback })
			local frame, row = picker.Frame, toggle.Frame
			frame.Head.Visible = false
			frame.Picker.Position = UDim2.fromOffset(8, 6)
			frame.Picker.Visible = true
			frame.Size = UDim2.new(1, 0, 0, 160)
			frame.Visible = false
			local swatch = create("TextButton", {
				Name = "ColorSwatch", Text = "", AutoButtonColor = false, BorderSizePixel = 0,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0),
				Size = UDim2.fromOffset(22, 16), BackgroundColor3 = picker:Get(), ZIndex = 9,
			}, row)
			corner(swatch)
			stroke(swatch, 0.4)
			local function moveBind(child)
				if child.Name == "InlineKeybind" then child.Position = UDim2.new(1, -100, 0.5, 0) end
			end
			row.ChildAdded:Connect(moveBind)
			for _, child in ipairs(row:GetChildren()) do moveBind(child) end
			frame.Picker.Hex:GetPropertyChangedSignal("Text"):Connect(function() swatch.BackgroundColor3 = picker:Get() end)
			swatch.MouseButton1Click:Connect(function() frame.Visible = not frame.Visible end)
			return picker
		end
		return toggle
	end
end

-- MorbityLib patch: вставить целиком прямо перед финальным `return Library`
do
	local RunService = game:GetService("RunService")
	local GuiService = game:GetService("GuiService")
	local RESTORE = "_styleswitch"

	---------------------------------------------------------------- скругление полосы субсекции
	local baseSubSection = Tab.AddSubSection
	function Tab:AddSubSection(cfg)
		local section = baseSubSection(self, cfg)
		local guide = section.Frame:FindFirstChild("Guide")
		if guide then corner(guide, UDim.new(1, 0)) end
		return section
	end

	---------------------------------------------------------------- Block game input
	local function inputKey(window)
		return "input:" .. tostring(window.Config.ID)
	end

	local function readInput(window)
		local data = FS.available() and FS.readJson(SETTINGS_PATH)
		if data then return data[inputKey(window)] end
		return nil
	end

	function Window:_applyInputBlock()
		local block = self._blockInput ~= false
		if self._inputSink then self._inputSink.Modal = block and self.Visible end
		if not self.Visible then return end
		if block then
			if self._prevMouseBehavior == nil then
				self._prevMouseBehavior = UserInputService.MouseBehavior
			end
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		elseif self._prevMouseBehavior ~= nil then
			UserInputService.MouseBehavior = self._prevMouseBehavior
			self._prevMouseBehavior = nil
		end
		self:_scrollLock(block)
	end

	function Window:SetBlockGameInput(state)
		self._blockInput = state == true
		if FS.available() then
			local data = FS.readJson(SETTINGS_PATH) or {}
			data[inputKey(self)] = self._blockInput
			FS.writeJson(SETTINGS_PATH, data)
		end
		self:_applyInputBlock()
		if self._blockToggle then self._blockToggle:Set(self._blockInput, true) end
	end

	local baseVisible = Window.SetVisible
	function Window:SetVisible(state)
		local behavior = UserInputService.MouseBehavior
		baseVisible(self, state)
		if self._blockInput == false then
			UserInputService.MouseBehavior = behavior -- мышью управляет игра
			self._prevMouseBehavior = nil
			if self._inputSink then self._inputSink.Modal = false end
			self:_scrollLock(false)
		end
	end

	local function findSection(tab, name)
		for _, child in ipairs(tab.Page:GetChildren()) do
			local body = child:FindFirstChild("Body")
			local title = body and body:FindFirstChild("Title")
			if title and title.Text == name then
				return setmetatable({
					Window = tab.Window, Page = body:FindFirstChild("Content"), Frame = child,
					_order = 100, _grouped = tab.Window._compact,
				}, Tab)
			end
		end
		return tab
	end

	local baseSettings = Window.AddSettingsTab
	function Window:AddSettingsTab(cfg)
		if self._settingsTab then return self._settingsTab end
		local tab = baseSettings(self, cfg)
		self._blockInput = readInput(self) ~= false
		self._blockToggle = findSection(tab, "Menu"):AddToggle({
			Name = "Block game input while menu is open",
			Default = self._blockInput,
			Module = false,
			Callback = function(v) self:SetBlockGameInput(v) end,
		})
		return tab
	end

	local baseCreate = Library.CreateWindow
	function Library:CreateWindow(cfg)
		local window = baseCreate(self, cfg)
		local saved = readInput(window)
		if saved ~= nil then
			window._blockInput = saved == true
		else
			window._blockInput = not (cfg and cfg.BlockGameInput == false)
		end
		if window._blockToggle then window._blockToggle:Set(window._blockInput, true) end
		window:_applyInputBlock()
		-- при выключенной блокировке колесо глушится только над самим меню
		window:_connect(RunService.Heartbeat, function()
			if window._blockInput ~= false or not window.Visible then return end
			local mouse = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
			local pos, size = window.Window.AbsolutePosition, window.Window.AbsoluteSize
			window:_scrollLock(mouse.X >= pos.X and mouse.X <= pos.X + size.X
				and mouse.Y >= pos.Y and mouse.Y <= pos.Y + size.Y)
		end)
		return window
	end

	---------------------------------------------------------------- пересоздание окна при смене Interface Style
	-- в restore-конфиг не пишем Scale/Transparency: у каждого стиля свои значения
	local baseSave = Window.SaveConfig
	function Window:SaveConfig(name)
		local ok, result = baseSave(self, name)
		if ok and result == RESTORE then
			local path = self:GetConfigDir() .. "/" .. result .. ".cfg"
			local data = FS.readJson(path)
			if data then
				data.Window = nil
				FS.writeJson(path, data)
			end
		end
		return ok, result
	end

	-- Library:Load(cfg, build): build(window) создаёт все вкладки и вызывается заново после смены стиля
	function Library:Load(cfg, build)
		assert(type(build) == "function", "[MorbityLib] Load: нужна функция build(window)")
		local function start(style)
			local copy = table.clone(cfg or {})
			if style then copy.Style = style end
			copy.OnStyleChange = start
			-- Theme общий для библиотеки: сбрасываем цвета прошлого окна
			for key, value in pairs(Themes.Default) do Theme[key] = value end
			Theme.SliderKnob = Themes.Default.SliderKnob or Themes.Default.Knob
			local window = self:CreateWindow(copy)
			build(window)
			window:RestoreStyleState()
			if style and window._settingsTab then
				window:SelectTab(window._settingsTab, true)
			end
			return window
		end
		return start()
	end
end

-- колонки и панель toggle:Dropdown внутри карточки наследуют _grouped, иначе кнопка получает 5 + 5 px
do
	local baseColumns = Tab.AddTwoColumns
	function Tab:AddTwoColumns()
		local left, right = baseColumns(self)
		left._grouped, right._grouped = self._grouped, self._grouped
		return left, right
	end

	local baseToggle = Tab.AddToggle
	function Tab:AddToggle(cfg)
		local toggle = baseToggle(self, cfg)
		local tab, baseDropdown = self, toggle.Dropdown
		function toggle:Dropdown(dcfg)
			local panel = baseDropdown(self, dcfg)
			panel._grouped = tab._grouped
			return panel
		end
		return toggle
	end
end

-- Compact: 5px сверху и снизу у кнопок, одиночных и в SameLine (ItemGap 6 минус 1px выступа)
do
	local baseButton = Tab.AddButton
	function Tab:AddButton(cfg)
		local object = baseButton(self, cfg)
		if self.Window._compact then
			local frame, grouped = object.Frame, self._grouped
			local function fit()
				local inRow = frame.Parent and frame.Parent.Name == "SameLineCell"
				frame.Size = UDim2.new(1, 0, 0, (grouped or inRow) and 26 or L.ButtonH)
			end
			frame:GetPropertyChangedSignal("Parent"):Connect(fit)
			fit()
		end
		return object
	end
end

return Library
