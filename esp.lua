--[[
    Morbity Universal ESP
    local ESP = loadstring(readfile("#/Morbity/esp.lua"))()
    local esp = ESP.new({ Flags = ctx.Flags }) -- the hub does this once
    esp:BuildUI(scope); esp:Start()
    esp:Add(model, { name = "Zombie", color = Color3, check = function(m) return true end })
    esp:Watch(folder, opts); esp:Remove(model); esp:SetPlayers(false); esp:Clear(); esp:Destroy()
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local ESP = {}
ESP.__index = ESP

local P = "uesp_" -- flag prefix, no clash with old esp_* flags
local BIND = "MorbityESP"
local MAX_HIGHLIGHTS = 31 -- engine limit
local VIS_INTERVAL = 0.1
local SOURCE_INTERVAL = 0.2
local BOX_STYLES = { "No rounding", "Small rounding", "Big rounding", "Corners" }
local TRACER_POS = { "Top", "Center", "Bottom", "Cursor" }
local ACCENT = Color3.fromRGB(125, 142, 64)
local WHITE = Color3.new(1, 1, 1)

ESP.Defaults = {
    enable = false, team = true, max_dist = 1000,
    name = true, text_color = WHITE, distance = true,
    box = true, box_style = BOX_STYLES[1], box_color = ACCENT,
    skeleton = false, skel_color = ACCENT,
    highlight = false, outline = true, outline_color = ACCENT, outline_transp = 0,
    fill_color = ACCENT, fill_transp = 0.6,
    tracer = false, tracer_pos = "Bottom", tracer_color = ACCENT,
    arrows = false, arrows_radius = 200, arrows_color = ACCENT,
    healthbar = true,
    visible = false, visible_color = Color3.fromRGB(255, 80, 80),
}

local R15 = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local R6 = {
    { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
    { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

function ESP.new(opts)
    opts = opts or {}
    local self = setmetatable({
        Flags = opts.Flags or {},
        players = opts.Players ~= false,
        custom = {}, entries = {}, watches = {}, lastWarn = 0,
        sources = {}, sourced = {}, sourcedAt = 0,
        hasDrawing = type(Drawing) == "table" or type(Drawing) == "userdata",
    }, ESP)
    for k, v in pairs(ESP.Defaults) do
        if self.Flags[P .. k] == nil then self.Flags[P .. k] = v end
    end
    local root = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    self.bind = BIND .. "_" .. tostring(self) -- several instances must not unbind each other
    self.folder = Instance.new("Folder")
    self.folder.Name = BIND
    self.folder.Parent = root
    if not self.hasDrawing then
        warn("[ESP] Drawing API is missing: only Highlight / hidden overlay will work")
    end
    return self
end

function ESP:get(k) return self.Flags[P .. k] end

-- targets --------------------------------------------------------------
function ESP:SetPlayers(state) self.players = state == true end
function ESP:Add(model, opts) if model then self.custom[model] = opts or {} end end
function ESP:Remove(model) self.custom[model] = nil end
function ESP:Watch(folder, opts)
    local function add(m)
        if m:IsA("Model") then self:Add(m, opts) end
    end
    for _, m in ipairs(folder:GetChildren()) do add(m) end
    table.insert(self.watches, folder.ChildAdded:Connect(add))
    table.insert(self.watches, folder.ChildRemoved:Connect(function(m) self:Remove(m) end))
end
-- source(add) is polled every SOURCE_INTERVAL; add(instance, opts) lists one target.
-- opts: name, color, info(inst), health(inst) -> 0..1, bbox, sizeOf(part), check(inst)
function ESP:SetSource(id, source)
    self.sources[id] = source
    self.sourcedAt = 0
    table.clear(self.sourced)
end
function ESP:Clear()
    table.clear(self.sources)
    table.clear(self.sourced)
    self.sourcedAt = 0
    for _, c in ipairs(self.watches) do c:Disconnect() end
    table.clear(self.watches)
    table.clear(self.custom)
    self.players = true
end

-- drawing pool ---------------------------------------------------------
local function newEntry() return { lines = {}, used = 0, adorns = {}, hidden = {}, visAt = 0, partsAt = 0 } end

function ESP:line(e, a, b, color)
    if not self.hasDrawing then return end
    e.used += 1
    local l = e.lines[e.used]
    if not l then
        l = Drawing.new("Line")
        l.Thickness = 1
        e.lines[e.used] = l
    end
    l.From, l.To, l.Color, l.Visible = a, b, color, true
end

function ESP:text(e, key, str, pos, color)
    if not self.hasDrawing then return end
    local t = e[key]
    if not t then
        t = Drawing.new("Text")
        t.Size, t.Center, t.Outline = 13, true, true
        e[key] = t
    end
    t.Text, t.Position, t.Color, t.Visible = str, pos, color, true
end

local function hide(e)
    for _, l in ipairs(e.lines) do l.Visible = false end
    e.used = 0
    if e.name then e.name.Visible = false end
    if e.dist then e.dist.Visible = false end
    if e.arrow then e.arrow.Visible = false end
    if e.info then e.info.Visible = false end
    if e.hpBack then e.hpBack.Visible = false end
    if e.hpFill then e.hpFill.Visible = false end
    if e.hl then e.hl.Enabled = false end
    for _, a in pairs(e.adorns) do a.Visible = false end
end

local function drop(e)
    for _, l in ipairs(e.lines) do l:Remove() end
    if e.name then e.name:Remove() end
    if e.dist then e.dist:Remove() end
    if e.arrow then e.arrow:Remove() end
    if e.info then e.info:Remove() end
    if e.hpBack then e.hpBack:Remove() end
    if e.hpFill then e.hpFill:Remove() end
    if e.hl then e.hl:Destroy() end
    for _, a in pairs(e.adorns) do a:Destroy() end
end

-- geometry / visibility ------------------------------------------------
local function refreshParts(e, model, now)
    if e.parts and e.model == model and now - e.partsAt < 1 then return end
    e.model, e.partsAt, e.parts = model, now, {}
    local direct = model:FindFirstChildOfClass("Humanoid") ~= nil
    if model:IsA("BasePart") then e.parts[1] = model return end
    for _, p in ipairs(direct and model:GetChildren() or model:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and #e.parts < 64 then
            e.parts[#e.parts + 1] = p
        end
    end
    if #e.parts == 0 then e.parts[1] = model:FindFirstChildWhichIsA("BasePart", true) end
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local function isHidden(cam, part, model)
    local ignore = { model, cam, Players.LocalPlayer.Character }
    local from = cam.CFrame.Position
    for _ = 1, 4 do
        params.FilterDescendantsInstances = ignore
        local hit = workspace:Raycast(from, part.Position - from, params)
        if not hit then return false end
        if hit.Instance.Transparency < 0.75 then return true end
        ignore[#ignore + 1] = hit.Instance -- see through glass
    end
    return true
end

local function bounds(cam, parts, sizeOf)
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    for _, p in ipairs(parts) do
        local cf, h = p.CFrame, (sizeOf and sizeOf(p) or p.Size) / 2
        for x = -1, 1, 2 do
            for y = -1, 1, 2 do
                for z = -1, 1, 2 do
                    local v = cam:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(h.X * x, h.Y * y, h.Z * z)))
                    if v.Z > 0 then
                        minX, maxX = math.min(minX, v.X), math.max(maxX, v.X)
                        minY, maxY = math.min(minY, v.Y), math.max(maxY, v.Y)
                    end
                end
            end
        end
    end
    if minX > maxX then return nil end
    return minX, minY, maxX, maxY
end

-- box: every style is a set of segments so each one can be tinted
local function boxSegments(style, x0, y0, x1, y1, split, emit)
    local w, h = x1 - x0, y1 - y0
    local V = Vector2.new
    local function side(a, b)
        for i = 1, split do emit(a:Lerp(b, (i - 1) / split), a:Lerp(b, i / split)) end
    end
    if style == "Corners" then
        local cw, ch = w * 0.25, h * 0.2
        for _, c in ipairs({ { x0, y0, 1, 1 }, { x1, y0, -1, 1 }, { x0, y1, 1, -1 }, { x1, y1, -1, -1 } }) do
            local o = V(c[1], c[2])
            emit(o, o + V(cw * c[3], 0))
            emit(o, o + V(0, ch * c[4]))
        end
        return
    end
    local k = style == "Small rounding" and 0.12 or (style == "Big rounding" and 0.3 or 0)
    local r = math.min(w, h) * k
    side(V(x0 + r, y0), V(x1 - r, y0))
    side(V(x1, y0 + r), V(x1, y1 - r))
    side(V(x1 - r, y1), V(x0 + r, y1))
    side(V(x0, y1 - r), V(x0, y0 + r))
    if r <= 0 then return end
    for _, c in ipairs({ { x1 - r, y0 + r, -90 }, { x1 - r, y1 - r, 0 }, { x0 + r, y1 - r, 90 }, { x0 + r, y0 + r, 180 } }) do
        local prev
        for i = 0, 4 do
            local a = math.rad(c[3] + 90 * i / 4)
            local p = V(c[1] + math.cos(a) * r, c[2] + math.sin(a) * r)
            if prev then emit(prev, p) end
            prev = p
        end
    end
end

-- per target -----------------------------------------------------------
function ESP:healthBar(e, ratio, x, y0, y1)
    if not e.hpBack then
        e.hpBack, e.hpFill = Drawing.new("Line"), Drawing.new("Line")
        e.hpBack.Thickness, e.hpFill.Thickness = 4, 2
        e.hpBack.Color = Color3.new(0, 0, 0)
    end
    ratio = math.clamp(ratio, 0, 1)
    e.hpBack.From, e.hpBack.To, e.hpBack.Visible = Vector2.new(x, y1 + 1), Vector2.new(x, y0 - 1), true
    e.hpFill.From, e.hpFill.To = Vector2.new(x, y1), Vector2.new(x, y1 - (y1 - y0) * ratio)
    e.hpFill.Color, e.hpFill.Visible = Color3.new(1 - ratio, ratio, 0.15), true
end

function ESP:render(e, cam, model, root, label, override, dist, now, wantHl, opts)
    refreshParts(e, model, now)
    local vis = self:get("visible")
    local hiddenColor = self:get("visible_color")
    if vis and now - e.visAt >= VIS_INTERVAL then
        e.visAt, e.hidden = now, {}
        for _, p in ipairs(e.parts) do e.hidden[p] = isHidden(cam, p, model) end
    elseif not vis and next(e.hidden) then
        e.hidden, e.visAt = {}, 0
    end
    local allHidden = vis and #e.parts > 0
    for _, p in ipairs(e.parts) do
        if not e.hidden[p] then allHidden = false break end
    end
    local function pick(key, isOff)
        if isOff then return hiddenColor end
        return override or self:get(key)
    end

    -- highlight + hidden-part overlay (work even if the box is off screen)
    if self:get("highlight") and wantHl then
        local h = e.hl
        if not h then
            h = Instance.new("Highlight")
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = self.folder
            e.hl = h
        end
        h.Adornee, h.Enabled = model, true
        h.FillColor, h.FillTransparency = override or self:get("fill_color"), self:get("fill_transp")
        h.OutlineColor = override or self:get("outline_color")
        h.OutlineTransparency = self:get("outline") and self:get("outline_transp") or 1
    end
    if self:get("highlight") and vis then
        for _, p in ipairs(e.parts) do
            if e.hidden[p] then
                local a = e.adorns[p]
                if not a then
                    a = Instance.new("BoxHandleAdornment")
                    a.AlwaysOnTop, a.ZIndex, a.Transparency = true, 5, 0.5
                    a.Parent = self.folder
                    e.adorns[p] = a
                end
                a.Adornee, a.Size, a.Color3, a.Visible = p, opts.sizeOf and opts.sizeOf(p) or p.Size, hiddenColor, true
            end
        end
    end

    if not self.hasDrawing then return end
    local size = cam.ViewportSize
    local rp, onScreen = cam:WorldToViewportPoint(root.Position)
    if not onScreen then
        if self:get("arrows") then
            local rel = cam.CFrame:PointToObjectSpace(root.Position)
            local dir = Vector2.new(rel.X, -rel.Y)
            dir = dir.Magnitude > 1e-3 and dir.Unit or Vector2.new(0, 1)
            local side = Vector2.new(-dir.Y, dir.X)
            local tip = size / 2 + dir * self:get("arrows_radius")
            local a = e.arrow
            if not a then
                a = Drawing.new("Triangle")
                a.Filled = true
                e.arrow = a
            end
            a.PointA, a.PointB, a.PointC = tip + dir * 9, tip + side * 7 - dir * 5, tip - side * 7 - dir * 5
            a.Color, a.Visible = pick("arrows_color", allHidden), true
        end
        return
    end

    local boxParts = e.parts
    if opts.bbox and model:IsA("Model") then
        local cf, sz = model:GetBoundingBox()
        boxParts = { { CFrame = cf, Size = sz } }
    end
    local x0, y0, x1, y1 = bounds(cam, boxParts, opts.sizeOf)
    if not x0 then x0, y0, x1, y1 = rp.X - 2, rp.Y - 2, rp.X + 2, rp.Y + 2 end
    local cx = (x0 + x1) / 2

    if self:get("box") then
        local marks = {}
        if vis then
            for _, p in ipairs(e.parts) do
                local v = cam:WorldToViewportPoint(p.Position)
                marks[#marks + 1] = { Vector2.new(v.X, v.Y), e.hidden[p] == true }
            end
        end
        boxSegments(self:get("box_style"), x0, y0, x1, y1, vis and 6 or 1, function(a, b)
            local off, best = false, math.huge
            local mid = (a + b) / 2
            for _, m in ipairs(marks) do
                local d = (m[1] - mid).Magnitude
                if d < best then best, off = d, m[2] end
            end
            self:line(e, a, b, pick("box_color", off))
        end)
    end

    if self:get("skeleton") then
        local rig = model:FindFirstChild("UpperTorso") and R15 or R6
        for _, bone in ipairs(rig) do
            local a, b = model:FindFirstChild(bone[1]), model:FindFirstChild(bone[2])
            if a and b then
                local va, vb = cam:WorldToViewportPoint(a.Position), cam:WorldToViewportPoint(b.Position)
                if va.Z > 0 and vb.Z > 0 then
                    local pa, pb = Vector2.new(va.X, va.Y), Vector2.new(vb.X, vb.Y)
                    local mid = (pa + pb) / 2
                    self:line(e, pa, mid, pick("skel_color", e.hidden[a]))
                    self:line(e, mid, pb, pick("skel_color", e.hidden[b]))
                end
            end
        end
    end

    if self:get("tracer") then
        local pos = self:get("tracer_pos")
        local from
        if pos == "Top" then from = Vector2.new(size.X / 2, 0)
        elseif pos == "Center" then from = size / 2
        elseif pos == "Cursor" then from = UIS:GetMouseLocation()
        else from = Vector2.new(size.X / 2, size.Y) end
        self:line(e, from, Vector2.new(cx, pos == "Top" and y0 or y1), pick("tracer_color", allHidden))
    end

    local textColor = allHidden and hiddenColor or override or self:get("text_color")
    if self:get("name") then self:text(e, "name", label, Vector2.new(cx, y0 - 16), textColor) end
    if self:get("distance") then
        self:text(e, "dist", string.format("[%d]", math.floor(dist + 0.5)), Vector2.new(cx, y1 + 2), textColor)
    end
    if opts.info then
        local str = opts.info(model)
        if str and str ~= "" then
            self:text(e, "info", str, Vector2.new(cx, y1 + (self:get("distance") and 16 or 2)), textColor)
        end
    end
    if opts.health and self:get("healthbar") then self:healthBar(e, opts.health(model), x0 - 5, y0, y1) end
end

-- frame ----------------------------------------------------------------
function ESP:collect(cam)
    local out, seen = {}, {}
    local me = Players.LocalPlayer
    local function push(model, label, color, opts)
        if seen[model] or not model.Parent then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then return end
        local root
        if model:IsA("BasePart") then
            root = model
        else
            root = model:FindFirstChild("HumanoidRootPart") or (model:IsA("Model") and model.PrimaryPart)
                or model:FindFirstChildWhichIsA("BasePart", true)
        end
        if not root then return end
        local dist = (root.Position - cam.CFrame.Position).Magnitude
        if dist > self:get("max_dist") then return end
        seen[model] = true
        out[#out + 1] = { model = model, root = root, label = label, color = color, dist = dist, opts = opts or {} }
    end
    local function pushTarget(model, o)
        if o.check and not o.check(model) then return end
        local label = o.name
        if type(label) == "function" then label = label(model) end
        push(model, tostring(label or model.Name), o.color, o)
    end
    for model, o in pairs(self.custom) do
        if not model.Parent then self.custom[model] = nil else pushTarget(model, o) end
    end
    local now = os.clock()
    if now - self.sourcedAt >= SOURCE_INTERVAL then
        self.sourcedAt = now
        table.clear(self.sourced)
        local function add(model, o)
            if model then self.sourced[#self.sourced + 1] = { model, o or {} } end
        end
        for id, source in pairs(self.sources) do
            local ok, err = pcall(source, add)
            if not ok and now - self.lastWarn > 3 then
                self.lastWarn = now
                warn("[ESP] source " .. tostring(id) .. ": " .. tostring(err))
            end
        end
    end
    for _, t in ipairs(self.sourced) do pushTarget(t[1], t[2]) end
    if self.players then
        for _, p in ipairs(Players:GetPlayers()) do
            local mate = me.Team ~= nil and p.Team == me.Team
            if p ~= me and p.Character and not (self:get("team") and mate) then
                push(p.Character, p.DisplayName ~= "" and p.DisplayName or p.Name)
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

function ESP:Step()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local list = self:get("enable") and not (self.suppress and self.suppress()) and self:collect(cam) or {}
    local now, alive = os.clock(), {}
    for i, t in ipairs(list) do
        local e = self.entries[t.model]
        if not e then
            e = newEntry()
            self.entries[t.model] = e
        end
        alive[t.model] = true
        hide(e)
        local ok, err = pcall(self.render, self, e, cam, t.model, t.root, t.label, t.color, t.dist, now, i <= MAX_HIGHLIGHTS, t.opts)
        if not ok and now - self.lastWarn > 3 then
            self.lastWarn = now
            warn("[ESP] " .. tostring(err))
        end
    end
    for model, e in pairs(self.entries) do
        if not alive[model] then
            if model.Parent then
                hide(e)
            else
                drop(e)
                self.entries[model] = nil
            end
        end
    end
end

function ESP:Start()
    if self.running then return end
    self.running = true
    pcall(RunService.UnbindFromRenderStep, RunService, self.bind)
    RunService:BindToRenderStep(self.bind, Enum.RenderPriority.Camera.Value + 2, function() self:Step() end)
end

function ESP:Stop()
    if self.running then
        RunService:UnbindFromRenderStep(self.bind)
        self.running = false
    end
    for _, en in pairs(self.entries) do hide(en) end
end

function ESP:Destroy()
    self:Stop()
    self:Clear()
    for _, e in pairs(self.entries) do drop(e) end
    table.clear(self.entries)
    self.folder:Destroy()
end

-- UI (hub scope API) ---------------------------------------------------
function ESP:BuildUI(scope)
    local D = ESP.Defaults
    local function toggle(s, label, k) s:Toggle(label, P .. k, nil, D[k]) end
    local function group(s, label, k) return s:ToggleDropdown(label, P .. k, D[k]) end
    local function color(s, label, k) s:Color(label, P .. k, D[k]) end
    local function slider(s, label, k, min, max, dec) s:Slider(label, P .. k, min, max, dec, D[k]) end
    local function choice(s, label, k, options)
        s:Dropdown(label, P .. k, options, { byName = true, default = D[k] })
    end

    local root = scope:Section("ESP")
    toggle(root, "Enable", "enable")
    if self.players then toggle(root, "Team check", "team") end
    slider(root, "Max distance", "max_dist", 50, 10000, 0)

    local g = group(root, "Name", "name")
    color(g, "Text color", "text_color")
    toggle(root, "Distance", "distance")
    toggle(root, "Health bar", "healthbar")

    g = group(root, "Box", "box")
    choice(g, "Style", "box_style", BOX_STYLES)
    color(g, "Box color", "box_color")

    g = group(root, "Skeleton", "skeleton")
    color(g, "Skeleton color", "skel_color")

    g = group(root, "Highlight", "highlight")
    toggle(g, "Outline", "outline")
    color(g, "Outline color", "outline_color")
    slider(g, "Outline transparency", "outline_transp", 0, 1, 2)
    color(g, "Fill color", "fill_color")
    slider(g, "Fill transparency", "fill_transp", 0, 1, 2)

    g = group(root, "Tracer", "tracer")
    choice(g, "Position", "tracer_pos", TRACER_POS)
    color(g, "Tracer color", "tracer_color")

    g = group(root, "Arrows", "arrows")
    slider(g, "Radius", "arrows_radius", 50, 600, 0)
    color(g, "Arrow color", "arrows_color")

    g = group(root, "Visible", "visible")
    color(g, "Hidden color", "visible_color")
end

-- module glue ----------------------------------------------------------
-- Panels without SubSection / ToggleDropdown get a CollapsingHeader / flat controls.
local function adapt(sec)
    local w = {}
    function w:Toggle(...) return sec:Toggle(...) end
    function w:Color(...) return sec:Color(...) end
    function w:Slider(...) return sec:Slider(...) end
    function w:Dropdown(...) return sec:Dropdown(...) end
    function w:SubSection(name)
        if sec.AddSubSection then
            return adapt(sec:AddSubSection({ Name = name }))
        end
    
        if sec.AddCollapsingSection then
            return adapt(sec:AddCollapsingSection({
                Name = name,
                Collapsed = false,
            }))
        end
    
        if sec.AddSection then
            return adapt(sec:AddSection({ Name = name }))
        end
    
        if sec.SubSection then
            return adapt(sec:SubSection(name))
        end
    
        return self
    end
    function w:ToggleDropdown(label, flag, default)
        if sec.ToggleDropdown then return adapt(sec:ToggleDropdown(label, flag, default)) end
        sec:Toggle(label, flag, nil, default)
        return self
    end
    return w
end

-- Uses the hub's instance (ctx.ESP) when given, otherwise owns a private one.
function ESP.Attach(ctx, panel, id, source, suppress)
    local esp, owned = ctx.ESP, ctx.ESP == nil
    if owned then
        esp = ESP.new({ Flags = ctx.Flags, Players = false })
        esp:BuildUI(adapt(panel))
    end
    assert(esp.SetSource, "ESP: ctx.ESP is an old build, update esp.lua")
    local handle = { esp = esp }
    function handle:Enable()
        if not self.on then self.on, self.players = true, esp.players end
        esp:SetPlayers(false)
        esp.suppress = suppress
        esp:SetSource(id, source)
        esp:Start()
    end
    function handle:Disable()
        esp:SetSource(id, nil)
        esp.suppress = nil
        if owned then esp:Stop() elseif self.on then esp:SetPlayers(self.players) end
        self.on = false
    end
    function handle:Destroy()
        self:Disable()
        if owned then esp:Destroy() end
    end
    return handle
end

return ESP