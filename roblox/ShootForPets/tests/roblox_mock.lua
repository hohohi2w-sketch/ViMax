-- Minimaler Roblox-Nachbau, um Server+Client-Code wirklich auszufuehren.
-- Wird in fengari (Lua 5.3) geladen. SRC = Pfad zu src/
local SRC = SRC_PATH
local unpack = table.unpack
SIM_TIME = 1000
local errors = {}
function REPORT(msg) table.insert(errors, msg); print("!! " .. tostring(msg)) end
math.atan2 = function(y, x) return math.atan(y, x) end
math.clamp = function(x, a, b) if x < a then return a elseif x > b then return b end return x end
math.sign = function(x) return x > 0 and 1 or (x < 0 and -1 or 0) end
local realClock = os.clock
os.clock = function() return SIM_TIME end
warn = function(...) local t = {} for i, v in ipairs({ ... }) do t[i] = tostring(v) end REPORT("warn: " .. table.concat(t, " ")) end

local TYPE = {}
function typeof(v)
	local mt = getmetatable(v)
	if type(mt) == "table" and mt.__typename then return mt.__typename end
	return type(v)
end

-------------------------------------------------------------------- Vector3
local V3 = {}
V3.__typename = "Vector3"
local function v3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3) end
V3.__index = function(t, k)
	if k == "Magnitude" then return math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
	elseif k == "Unit" then local m = math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z); if m == 0 then return v3(0 / 0, 0 / 0, 0 / 0) end return v3(t.X / m, t.Y / m, t.Z / m)
	elseif k == "Cross" then return function(a, b) return v3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end
	elseif k == "Dot" then return function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
	elseif k == "Lerp" then return function(a, b, t2) return a + (b - a) * t2 end end
	error("Vector3 has no member " .. tostring(k), 2)
end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__mul = function(a, b)
	if type(a) == "number" then return v3(b.X * a, b.Y * a, b.Z * a) end
	if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3.__div = function(a, b) if type(b) == "number" then return v3(a.X / b, a.Y / b, a.Z / b) end return v3(a.X / b.X, a.Y / b.Y, a.Z / b.Z) end
V3.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
V3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V3.__tostring = function(a) return string.format("%.2f, %.2f, %.2f", a.X, a.Y, a.Z) end
Vector3 = { new = function(x, y, z) return v3(x, y, z) end }
Vector3.zero = v3(0, 0, 0)
Vector3.one = v3(1, 1, 1)
local function checkV3(v, what) if typeof(v) ~= "Vector3" then error(what .. " expects Vector3, got " .. typeof(v), 3) end end

-------------------------------------------------------------------- CFrame
local CF = {}
CF.__typename = "CFrame"
local function cf(px, py, pz, r) return setmetatable({ p = v3(px, py, pz), r = r or { 1, 0, 0, 0, 1, 0, 0, 0, 1 } }, CF) end
local function mulR(a, b)
	local r = {}
	for i = 0, 2 do for j = 0, 2 do
		local s = 0
		for k = 0, 2 do s = s + a[i * 3 + k + 1] * b[k * 3 + j + 1] end
		r[i * 3 + j + 1] = s
	end end
	return r
end
local function rotV(r, v) return v3(r[1] * v.X + r[2] * v.Y + r[3] * v.Z, r[4] * v.X + r[5] * v.Y + r[6] * v.Z, r[7] * v.X + r[8] * v.Y + r[9] * v.Z) end
CF.__index = function(t, k)
	if k == "Position" then return t.p
	elseif k == "X" then return t.p.X elseif k == "Y" then return t.p.Y elseif k == "Z" then return t.p.Z
	elseif k == "Rotation" then return cf(0, 0, 0, t.r)
	elseif k == "LookVector" then return v3(-t.r[3], -t.r[6], -t.r[9])
	elseif k == "RightVector" then return v3(t.r[1], t.r[4], t.r[7])
	elseif k == "UpVector" then return v3(t.r[2], t.r[5], t.r[8])
	elseif k == "PointToWorldSpace" then return function(self, v) return self * v end
	elseif k == "Inverse" then return function(self)
		local r = self.r
		local rt = { r[1], r[4], r[7], r[2], r[5], r[8], r[3], r[6], r[9] }
		local np = rotV(rt, -self.p)
		return cf(np.X, np.Y, np.Z, rt)
	end
	elseif k == "Lerp" then return function(a, b, t2) local p = a.p + (b.p - a.p) * t2; return cf(p.X, p.Y, p.Z, t2 > 0.5 and b.r or a.r) end
	elseif k == "p" or k == "r" then return nil end
	error("CFrame has no member " .. tostring(k), 2)
end
CF.__mul = function(a, b)
	if typeof(b) == "Vector3" then return rotV(a.r, b) + a.p end
	if typeof(b) ~= "CFrame" then error("CFrame * " .. typeof(b), 2) end
	local p = rotV(a.r, b.p) + a.p
	return cf(p.X, p.Y, p.Z, mulR(a.r, b.r))
end
CF.__add = function(a, b) checkV3(b, "CFrame+"); local p = a.p + b; return cf(p.X, p.Y, p.Z, a.r) end
CF.__sub = function(a, b) checkV3(b, "CFrame-"); local p = a.p - b; return cf(p.X, p.Y, p.Z, a.r) end
CF.__eq = function(a, b) return a.p == b.p end
CFrame = {}
function CFrame.new(x, y, z)
	if typeof(x) == "Vector3" then return cf(x.X, x.Y, x.Z) end
	if x ~= nil and type(x) ~= "number" then error("CFrame.new bad arg " .. typeof(x), 2) end
	return cf(x or 0, y or 0, z or 0)
end
local function rx(a) local c, s = math.cos(a), math.sin(a) return { 1, 0, 0, 0, c, -s, 0, s, c } end
local function ry(a) local c, s = math.cos(a), math.sin(a) return { c, 0, s, 0, 1, 0, -s, 0, c } end
local function rz(a) local c, s = math.cos(a), math.sin(a) return { c, -s, 0, s, c, 0, 0, 0, 1 } end
function CFrame.Angles(a, b, c)
	assert(type(a) == "number" and type(b) == "number" and type(c) == "number", "CFrame.Angles needs 3 numbers")
	return cf(0, 0, 0, mulR(mulR(rx(a), ry(b)), rz(c)))
end
function CFrame.lookAt(at, target, up)
	checkV3(at, "lookAt"); checkV3(target, "lookAt")
	local f = (target - at)
	if f.Magnitude < 1e-9 then return cf(at.X, at.Y, at.Z) end
	f = f.Unit
	up = up or v3(0, 1, 0)
	local right = f:Cross(up)
	if right.Magnitude < 1e-6 then right = v3(1, 0, 0) end
	right = right.Unit
	local u = right:Cross(f)
	return cf(at.X, at.Y, at.Z, { right.X, u.X, -f.X, right.Y, u.Y, -f.Y, right.Z, u.Z, -f.Z })
end
function CFrame.fromAxisAngle(axis, angle)
	local a = axis.Unit
	local c, s, t = math.cos(angle), math.sin(angle), 1 - math.cos(angle)
	local x, y, z = a.X, a.Y, a.Z
	return cf(0, 0, 0, { t * x * x + c, t * x * y - s * z, t * x * z + s * y, t * x * y + s * z, t * y * y + c, t * y * z - s * x, t * x * z - s * y, t * y * z + s * x, t * z * z + c })
end

-------------------------------------------------------------------- simple value types
local function valueType(name, fields)
	local mt = { __typename = name }
	mt.__index = function(t, k) return rawget(t, "_" .. k) end
	return function(...)
		local args = { ... }
		local o = {}
		for i, f in ipairs(fields) do o["_" .. f] = args[i] end
		return setmetatable(o, mt)
	end
end
local C3 = { __typename = "Color3" }
C3.__index = function(t, k)
	if k == "Lerp" then return function(a, b, al) return Color3.new(a.R + (b.R - a.R) * al, a.G + (b.G - a.G) * al, a.B + (b.B - a.B) * al) end end
	return rawget(t, k)
end
Color3 = {}
function Color3.new(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, C3) end
function Color3.fromRGB(r, g, b) assert(type(r) == "number" and type(g) == "number" and type(b) == "number", "fromRGB numbers"); return Color3.new(r / 255, g / 255, b / 255) end
function Color3.fromHSV(h, s, v) assert(type(h) == "number", "fromHSV"); return Color3.new(v, v * (1 - s), v * (1 - s * h)) end
local UD2 = valueType("UDim2", { "XS", "XO", "YS", "YO" })
UDim2 = { new = function(a, b, c, d) return UD2(a or 0, b or 0, c or 0, d or 0) end,
	fromOffset = function(x, y) return UD2(0, x or 0, 0, y or 0) end, fromScale = function(x, y) return UD2(x or 0, 0, y or 0, 0) end }
local UD = valueType("UDim", { "Scale", "Offset" })
UDim = { new = function(a, b) return UD(a, b) end }
local VV2 = valueType("Vector2", { "X", "Y" })
Vector2 = { new = function(x, y) return VV2(x or 0, y or 0) end }
NumberRange = { new = function(a, b) return { Min = a, Max = b or a } end }
NumberSequence = { new = function(a, b) return { a, b } end }
NumberSequenceKeypoint = { new = function(t, v) return { t, v } end }
ColorSequence = { new = function(a, b) if type(a) == "table" and not getmetatable(a) then return a end assert(typeof(a) == "Color3", "ColorSequence needs Color3"); return { a, b } end }
ColorSequenceKeypoint = { new = function(t, c) assert(typeof(c) == "Color3", "keypoint color"); return { t, c } end }
local RND = { __typename = "Random" }
RND.__index = {
	NextNumber = function(self, a, b) local r = math.random() if a then return a + (b - a) * r end return r end,
	NextInteger = function(self, a, b) assert(a <= b, "NextInteger range") return math.random(a, b) end,
}
Random = { new = function(seed) return setmetatable({}, RND) end }
TweenInfo = { new = function(...) return { ... } end }

-------------------------------------------------------------------- Enum
local enumCache = {}
Enum = setmetatable({}, { __index = function(t, k)
	local e = setmetatable({}, { __index = function(t2, k2)
		local key = k .. "." .. k2
		if not enumCache[key] then enumCache[key] = setmetatable({ Name = k2, EnumType = k }, { __typename = "EnumItem", __tostring = function() return "Enum." .. key end }) end
		return enumCache[key]
	end })
	rawset(t, k, e)
	return e
end })

-------------------------------------------------------------------- Scheduler
local threads = {}
local function resumeThread(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then REPORT("runtime: " .. tostring(err) .. "\n" .. debug.traceback(co)) end
end
task = {}
function task.spawn(f, ...)
	local co = type(f) == "thread" and f or coroutine.create(f)
	resumeThread(co, ...)
	return co
end
function task.defer(f, ...) local args = { ... }; table.insert(threads, { at = SIM_TIME, co = coroutine.create(function() f(unpack(args)) end) }) end
function task.delay(t, f, ...) local args = { ... }; table.insert(threads, { at = SIM_TIME + (t or 0), co = coroutine.create(function() f(unpack(args)) end) }) end
function task.wait(t)
	local co = coroutine.running()
	table.insert(threads, { at = SIM_TIME + (t or 0.03), co = co })
	local start = SIM_TIME
	coroutine.yield()
	return SIM_TIME - start
end
wait = task.wait
tick = function() return SIM_TIME end
time = function() return SIM_TIME end

-------------------------------------------------------------------- Signal
local Signal = {}
Signal.__index = Signal
local function newSignal() return setmetatable({ handlers = {} }, Signal) end
function Signal:Connect(fn)
	local h = { fn = fn, connected = true }
	table.insert(self.handlers, h)
	return { Disconnect = function() h.connected = false end, Connected = true }
end
Signal.connect = Signal.Connect
function Signal:Fire(...)
	local list = {}
	for _, h in ipairs(self.handlers) do if h.connected then table.insert(list, h) end end
	for _, h in ipairs(list) do
		local args = { ... }
		local n = select("#", ...)
		task.spawn(function() h.fn(unpack(args, 1, n)) end)
	end
end
function Signal:Wait()
	local co = coroutine.running()
	local conn
	conn = self:Connect(function(...) conn.Disconnect(); table.insert(threads, { at = SIM_TIME, co = co }) end)
	coroutine.yield()
end

-------------------------------------------------------------------- Instances
local SIGNALS = { Triggered = 1, OnServerEvent = 1, OnClientEvent = 1, Activated = 1, Deactivated = 1, InputBegan = 1, InputEnded = 1, Changed = 1, Event = 1, Completed = 1,
	PlayerAdded = 1, PlayerRemoving = 1, CharacterAdded = 1, Heartbeat = 1, RenderStepped = 1, Stepped = 1, Error = 1, PromptGamePassPurchaseFinished = 1,
	ChildAdded = 1, Unequipped = 1, Equipped = 1, MouseButton1Click = 1, Touched = 1, Died = 1 }
local BASEPART = { Part = 1, WedgePart = 1, SpawnLocation = 1, MeshPart = 1, TrussPart = 1 }
local GUIOBJ = { Frame = 1, TextLabel = 1, TextButton = 1, ImageLabel = 1, ImageButton = 1, ScrollingFrame = 1, ViewportFrame = 1, TextBox = 1 }
local LIGHT = { PointLight = 1, SpotLight = 1, SurfaceLight = 1 }
local DEFAULTS = {
	Size = function(o) if BASEPART[o.ClassName] then return v3(4, 1, 2) end return UDim2.new() end,
	CFrame = function(o) return CFrame.new() end,
	Color = function() return Color3.new(0.6, 0.6, 0.6) end,
	Transparency = function() return 0 end, Reflectance = function() return 0 end,
	Anchored = function() return false end, CanCollide = function() return true end,
	Visible = function() return true end, Enabled = function() return true end,
	Brightness = function() return 1 end, Text = function() return "" end, Value = function() return nil end,
	Volume = function() return 0.5 end, Scale = function() return 1 end, TextTransparency = function() return 0 end,
	BackgroundTransparency = function() return 0 end, Health = function() return 100 end,
	ViewportSize = function() return Vector2.new(1280, 720) end, FieldOfView = function() return 70 end,
	CameraType = function() return Enum.CameraType.Custom end, Shape = function() return Enum.PartType.Block end,
}
local Inst = {}
local instanceCount = 0
local classCount = {}
local function isA(cls, want)
	if cls == want or want == "Instance" then return true end
	if want == "BasePart" or want == "PVInstance" then return BASEPART[cls] ~= nil or (want == "PVInstance" and cls == "Model") end
	if want == "GuiObject" then return GUIOBJ[cls] ~= nil end
	if want == "Light" then return LIGHT[cls] ~= nil end
	if want == "LuaSourceContainer" then return cls == "Script" or cls == "LocalScript" or cls == "ModuleScript" end
	if want == "ValueBase" then return cls:match("Value$") ~= nil end
	if want == "GuiBase2d" or want == "LayerCollector" then return GUIOBJ[cls] ~= nil or cls == "ScreenGui" or cls == "BillboardGui" or cls == "SurfaceGui" end
	return false
end
local methods = {}
local function newInstance(className)
	instanceCount = instanceCount + 1
	classCount[className] = (classCount[className] or 0) + 1
	local o = setmetatable({ _props = { ClassName = className, Name = className }, _children = {}, _attrs = {}, _signals = {}, _attrSignals = {}, _propSignals = {} }, Inst)
	return o
end
Inst.__typename = "Instance"
Inst.__index = function(o, k)
	local props = rawget(o, "_props")
	local v = props[k]
	if v ~= nil then return v end
	if methods[k] then return methods[k] end
	if SIGNALS[k] then local s = newSignal(); o._signals[k] = s; props[k] = s; return s end
	if k == "Position" and BASEPART[props.ClassName] then return o.CFrame.Position end
	if k == "Parent" then return nil end
	if k == "PrimaryPart" then return nil end
	if DEFAULTS[k] then return DEFAULTS[k](o) end
	-- Kind per Punkt-Zugriff
	for _, c in ipairs(rawget(o, "_children")) do if c._props.Name == k then return c end end
	return nil
end
Inst.__newindex = function(o, k, v)
	local props = rawget(o, "_props")
	if k == "Parent" then
		local old = props.Parent
		if old then for i, c in ipairs(old._children) do if c == o then table.remove(old._children, i) break end end end
		props.Parent = v
		if v then
			table.insert(v._children, o)
			if v._signals.ChildAdded then v._signals.ChildAdded:Fire(o) end
		end
		return
	end
	if k == "Position" and BASEPART[props.ClassName] then checkV3(v, "Position"); local c = o.CFrame; props.CFrame = cf(v.X, v.Y, v.Z, c.r); return end
	if k == "CFrame" and typeof(v) ~= "CFrame" then error("CFrame property expects CFrame, got " .. typeof(v), 2) end
	if k == "Size" and BASEPART[props.ClassName] and typeof(v) ~= "Vector3" then error("Size expects Vector3", 2) end
	if ((k == "Color" and BASEPART[props.ClassName]) or k == "TextColor3" or k == "BackgroundColor3") and typeof(v) ~= "Color3" then error(k .. " expects Color3, got " .. typeof(v), 2) end
	if (k == "Material" or k == "Shape" or k == "Font" or k == "Face") and typeof(v) ~= "EnumItem" then error(k .. " expects Enum, got " .. typeof(v), 2) end
	props[k] = v
	if props.ClassName == "Model" and k == "PrimaryPart" then return end
	local ps = o._propSignals[k]
	if ps then ps:Fire() end
end
Inst.__tostring = function(o) return o._props.Name end

function methods:IsA(c) return isA(self._props.ClassName, c) end
function methods:GetChildren() local t = {} for i, c in ipairs(self._children) do t[i] = c end return t end
function methods:GetDescendants()
	local out = {}
	local function rec(x) for _, c in ipairs(x._children) do table.insert(out, c); rec(c) end end
	rec(self)
	return out
end
function methods:FindFirstChild(name, recursive)
	for _, c in ipairs(self._children) do if c._props.Name == name then return c end end
	if recursive then for _, c in ipairs(self._children) do local r = c:FindFirstChild(name, true) if r then return r end end end
	return nil
end
function methods:WaitForChild(name, timeout)
	local c = self:FindFirstChild(name)
	local waited = 0
	while not c do
		task.wait(0.1)
		waited = waited + 0.1
		c = self:FindFirstChild(name)
		if waited > (timeout or 30) then
			if not timeout then REPORT("WaitForChild timeout: " .. self._props.Name .. "." .. name) end
			return nil
		end
	end
	return c
end
function methods:FindFirstChildOfClass(cls) for _, c in ipairs(self._children) do if c._props.ClassName == cls then return c end end end
function methods:FindFirstChildWhichIsA(cls, rec)
	for _, c in ipairs(self._children) do if c:IsA(cls) then return c end end
	if rec then for _, c in ipairs(self._children) do local r = c:FindFirstChildWhichIsA(cls, true) if r then return r end end end
end
function methods:FindFirstAncestorOfClass(cls) local p = self.Parent while p do if p._props.ClassName == cls then return p end p = p.Parent end end
function methods:FindFirstAncestorWhichIsA(cls) local p = self.Parent while p do if p:IsA(cls) then return p end p = p.Parent end end
function methods:IsDescendantOf(a) local p = self.Parent while p do if p == a then return true end p = p.Parent end return false end
function methods:Destroy() self.Parent = nil; self._props.Destroyed = true end
function methods:ClearAllChildren() for _, c in ipairs(self:GetChildren()) do c:Destroy() end end
function methods:SetAttribute(k, v)
	local t = typeof(v)
	if not (t == "nil" or t == "number" or t == "string" or t == "boolean" or t == "Vector3" or t == "CFrame" or t == "Color3" or t == "UDim2") then error("SetAttribute bad type " .. t, 2) end
	self._attrs[k] = v
	local s = self._attrSignals[k]
	if s then s:Fire() end
end
function methods:GetAttribute(k) return self._attrs[k] end
function methods:GetAttributeChangedSignal(k) local s = self._attrSignals[k] or newSignal() self._attrSignals[k] = s return s end
function methods:GetPropertyChangedSignal(k) local s = self._propSignals[k] or newSignal() self._propSignals[k] = s return s end
local function modelParts(m) local t = {} for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then table.insert(t, d) end end return t end
function methods:GetPivot()
	if self:IsA("BasePart") then return self.CFrame end
	local pp = self._props.PrimaryPart
	if pp then return pp.CFrame end
	local parts = modelParts(self)
	if parts[1] then return parts[1].CFrame end
	return CFrame.new()
end
function methods:PivotTo(target)
	if typeof(target) ~= "CFrame" then error("PivotTo expects CFrame, got " .. typeof(target), 2) end
	if self:IsA("BasePart") then self.CFrame = target return end
	local cur = self:GetPivot()
	local delta = target * cur:Inverse()
	for _, p in ipairs(modelParts(self)) do rawget(p, "_props").CFrame = delta * p.CFrame end
end
function methods:ScaleTo(s) assert(type(s) == "number" and s > 0, "ScaleTo") end
function methods:GetBoundingBox() return self:GetPivot(), v3(4, 4, 4) end
function methods:Emit() end
function methods:Play() end
function methods:Stop() end
function methods:Clone() error("Clone not mocked", 2) end
function methods:FillBlock(c, s, m) assert(typeof(c) == "CFrame" and typeof(s) == "Vector3", "FillBlock args") end
function methods:EquipTool() end
function methods:Fire(...) self.Event:Fire(...) end
function methods:FireServer(...) self.OnServerEvent:Fire(MOCK.player, ...) end
function methods:FireClient(p, ...) assert(p and p._props and p._props.ClassName == "Player", "FireClient needs player") self.OnClientEvent:Fire(...) end
function methods:FireAllClients(...) self.OnClientEvent:Fire(...) end

Instance = { new = function(cls, parent)
	local o = newInstance(cls)
	if parent then o.Parent = parent end
	return o
end }

-------------------------------------------------------------------- Services
game = newInstance("DataModel")
local services = {}
local function svc(name)
	if not services[name] then local s = newInstance(name); s.Name = name; s.Parent = game; services[name] = s end
	return services[name]
end
function methods:GetService(name) return svc(name) end
function methods:BindToClose(fn) end
workspace = svc("Workspace")
Workspace = workspace
workspace.Name = "Workspace"
local terrain = newInstance("Terrain"); terrain.Name = "Terrain"; terrain.Parent = workspace
function methods:GetServerTimeNow() return SIM_TIME end
function methods:Raycast() return nil end
local camera = newInstance("Camera"); camera.Parent = workspace; camera.CFrame = CFrame.new(0, 20, 260)
workspace.CurrentCamera = camera

local RunService = svc("RunService")
function methods:IsStudio() return true end
function methods:IsServer() return true end
function methods:IsClient() return true end

local tags = {}
local CS = svc("CollectionService")
function methods:AddTag(o, t) tags[t] = tags[t] or {}; tags[t][o] = true end
function methods:RemoveTag(o, t) if tags[t] then tags[t][o] = nil end end
function methods:HasTag(o, t) return tags[t] ~= nil and tags[t][o] == true end
function methods:GetTagged(t) local out = {} for o in pairs(tags[t] or {}) do table.insert(out, o) end return out end

local TS = svc("TweenService")
function methods:Create(obj, info, goal)
	assert(type(goal) == "table", "Tween goal")
	local tw = newInstance("Tween")
	rawget(tw, "_props").Play = function() for k, v in pairs(goal) do obj[k] = v end; task.delay(0.01, function() tw.Completed:Fire() end) end
	return tw
end
svc("Debris"); function methods:AddItem(o, t) task.delay(t or 0, function() o:Destroy() end) end
svc("Lighting"); svc("SoundService"); svc("ReplicatedStorage"); svc("ServerScriptService"); svc("StarterPlayer"); svc("UserInputService"); svc("ScriptContext")
local store = {}
local DSS = svc("DataStoreService")
function methods:GetDataStore(name)
	local ds = newInstance("DataStore")
	rawget(ds, "_props").GetAsync = function(self, k) return store[k] end
	rawget(ds, "_props").SetAsync = function(self, k, v) store[k] = v end
	return ds
end
local MPS = svc("MarketplaceService")
function methods:UserOwnsGamePassAsync() return false end
function methods:PromptGamePassPurchase() end
function methods:PromptProductPurchase() end

-- Spieler
local Players = svc("Players")
local player = newInstance("Player")
player.Name = "Tester"; player.DisplayName = "Tester"; player.UserId = 4242
local pg = newInstance("PlayerGui"); pg.Name = "PlayerGui"; pg.Parent = player
local ps = newInstance("PlayerScripts"); ps.Name = "PlayerScripts"; ps.Parent = player
function methods:GetPlayers() local t = {} for _, c in ipairs(Players._children) do if c._props.ClassName == "Player" then table.insert(t, c) end end return t end
function methods:GetPlayerByUserId(id) for _, p in ipairs(Players:GetPlayers()) do if p.UserId == id then return p end end end
Players.LocalPlayer = player
local function makeCharacter()
	local char = newInstance("Model"); char.Name = "Tester"
	local hrp = Instance.new("Part"); hrp.Name = "HumanoidRootPart"; hrp.CFrame = CFrame.new(0, 3, 255); hrp.Parent = char
	local head = Instance.new("Part"); head.Name = "Head"; head.CFrame = CFrame.new(0, 4.5, 255); head.Parent = char
	local hum = Instance.new("Humanoid"); hum.Parent = char
	char.PrimaryPart = hrp
	char.Parent = workspace
	player.Character = char
	return char
end

-------------------------------------------------------------------- Scripts laden
local function readFile(path) local f = io and io.open and io.open(path) if f then local s = f:read("a") f:close() return s end return READ_FILE(path) end
local function scriptEnv(scriptObj)
	return setmetatable({ script = scriptObj }, { __index = _G })
end
local moduleCache = {}
function require(target)
	if type(target) == "string" then error("string require " .. target, 2) end
	if moduleCache[target] ~= nil then return moduleCache[target] end
	local path = target._props.SourcePath
	if not path then error("require: not a ModuleScript " .. tostring(target), 2) end
	local chunk, err = load(readFile(path), "@" .. path:gsub(".*/src/", ""), "t", scriptEnv(target))
	if not chunk then error(err) end
	local result = chunk()
	moduleCache[target] = result
	return result
end

function BUILD_TREE(listing)
	-- listing: { {path=, rel=} } relativ zu src
	for _, e in ipairs(listing) do
		local parts = {}
		for seg in e.rel:gmatch("[^/]+") do table.insert(parts, seg) end
		local parent
		local top = parts[1]
		if top == "StarterPlayerScripts" then parent = ps -- direkt in PlayerScripts (wie zur Laufzeit)
		else parent = svc(top) end
		for i = 2, #parts - 1 do
			local f = parent:FindFirstChild(parts[i])
			if not f then f = Instance.new("Folder"); f.Name = parts[i]; f.Parent = parent end
			parent = f
		end
		local file = parts[#parts]
		local cls, name = "ModuleScript", file:gsub("%.lua$", "")
		if file:match("%.server%.lua$") then cls, name = "Script", file:gsub("%.server%.lua$", "")
		elseif file:match("%.client%.lua$") then cls, name = "LocalScript", file:gsub("%.client%.lua$", "") end
		local s = Instance.new(cls); s.Name = name; rawget(s, "_props").SourcePath = e.path; s.Parent = parent
	end
end

function RUN_SCRIPT(obj)
	local chunk, err = load(readFile(obj._props.SourcePath), "@" .. obj._props.SourcePath:gsub(".*/src/", ""), "t", scriptEnv(obj))
	if not chunk then REPORT(err) return end
	task.spawn(chunk)
end

function STEP(seconds, dt)
	dt = dt or 1 / 30
	local stop = SIM_TIME + seconds
	while SIM_TIME < stop do
		SIM_TIME = SIM_TIME + dt
		local due = {}
		local keep = {}
		for _, th in ipairs(threads) do if th.at <= SIM_TIME then table.insert(due, th) else table.insert(keep, th) end end
		threads = keep
		for _, th in ipairs(due) do if coroutine.status(th.co) == "suspended" then resumeThread(th.co) end end
		RunService.Heartbeat:Fire(dt)
		RunService.RenderStepped:Fire(dt)
	end
end

MOCK = { player = player, Players = Players, makeCharacter = makeCharacter, svc = svc, errors = errors, tags = tags, store = store,
	instanceCount = function() return instanceCount end, classCount = classCount, camera = camera }
