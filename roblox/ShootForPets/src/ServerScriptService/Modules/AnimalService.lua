--[[
	Wilde Tiere in den 10 Welten:
	  - erscheinen aus Tunneln oder auf den Wegen
	  - laufen ueber die Wege und verschwinden nach einiger Zeit wieder
	  - liegt ein Ball still, kommt ein (mit Glueck gewuerfeltes) Tier aus dem
	    naechsten Tunnel gelaufen; Tiere in der Naehe werden neugierig
	  - das erste Tier, das den Ball beruehrt, wird gefangen (siehe ShootService)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))

local AnimalService = {}

local Map, getEvent
local worlds = {}
local rng = Random.new()
local function rand()
	return rng:NextNumber()
end

local MAX_PER_WORLD = 9
local SPAWN_INTERVAL = 4
local TICK = 1 / 15

---------------------------------------------------------------------------
-- Hilfen
---------------------------------------------------------------------------
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function poof(position, color)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.CFrame = CFrame.new(position)
	p.Parent = workspace
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
	pe.LightEmission = 1
	pe.Speed = NumberRange.new(6, 14)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Lifetime = NumberRange.new(0.4, 0.8)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
	pe.Rate = 0
	pe.Parent = p
	pe:Emit(30)
	Debris:AddItem(p, 1.5)
end

local function infoTag(model, def)
	local rarity = Config.Rarities[def.rarity]
	local bb = Instance.new("BillboardGui")
	bb.Name = "Info"
	bb.Size = UDim2.fromOffset(160, 40)
	bb.StudsOffset = Vector3.new(0, def.size * 1.05 + 1, 0)
	bb.MaxDistance = 110
	bb.LightInfluence = 0
	bb.Adornee = model.PrimaryPart
	local name = Instance.new("TextLabel")
	name.Size = UDim2.fromScale(1, 0.55)
	name.BackgroundTransparency = 1
	name.Text = def.name
	name.TextColor3 = Color3.new(1, 1, 1)
	name.TextScaled = true
	name.Font = Enum.Font.FredokaOne
	local s1 = Instance.new("UIStroke")
	s1.Thickness = 2
	s1.Parent = name
	name.Parent = bb
	local r = Instance.new("TextLabel")
	r.Size = UDim2.fromScale(1, 0.45)
	r.Position = UDim2.fromScale(0, 0.55)
	r.BackgroundTransparency = 1
	r.Text = rarity.label .. "  •  +" .. require(Shared:WaitForChild("Util")).Format(def.income) .. "/s"
	r.TextColor3 = rarity.color
	r.TextScaled = true
	r.Font = Enum.Font.GothamBold
	local s2 = Instance.new("UIStroke")
	s2.Thickness = 2
	s2.Parent = r
	r.Parent = bb
	bb.Parent = model
end

-- Weg von a nach b ueber die Laufwege (Laengsweg -> Querweg -> Laengsweg)
local function routeBetween(w, a, b)
	local pts = {}
	if math.abs(a.X - b.X) < 2 then
		table.insert(pts, b)
		return pts
	end
	-- naechster Querweg
	local cross = w.tunnelZ[1]
	if math.abs(w.tunnelZ[2] - (a.Z + b.Z) / 2) < math.abs(cross - (a.Z + b.Z) / 2) then
		cross = w.tunnelZ[2]
	end
	table.insert(pts, Vector3.new(a.X, 0, cross))
	table.insert(pts, Vector3.new(b.X, 0, cross))
	table.insert(pts, b)
	return pts
end

local function randomLanePoint(w)
	local x = w.lanes[rng:NextInteger(1, #w.lanes)]
	return Vector3.new(x + rng:NextNumber(-2, 2), 0, rng:NextNumber(w.minZ, w.maxZ))
end

local function appendRoute(route, pts)
	for _, p in ipairs(pts) do
		table.insert(route, p)
	end
end

---------------------------------------------------------------------------
-- Spawnen
---------------------------------------------------------------------------
local function createAnimal(w, def, startPos, route, opts)
	opts = opts or {}
	local model = AnimalModels.Create(def, "Normal")
	model:SetAttribute("Wild", true)
	model:SetAttribute("World", w.index)
	infoTag(model, def)
	local st = {
		def = def, model = model, pos = startPos, route = route, wp = 1,
		speed = (opts.speed or 8) * (0.85 + rng:NextNumber() * 0.3),
		yaw = rng:NextNumber() * math.pi * 2, phase = rng:NextNumber() * 10,
		born = os.clock(), life = opts.life or rng:NextNumber(40, 70),
		groundY = (w.floorY or 0) + AnimalModels.GroundOffset(def), world = w,
		summoned = opts.summoned, exitTunnel = opts.exitTunnel, poofOut = opts.poofOut,
	}
	model:PivotTo(CFrame.new(startPos.X, st.groundY, startPos.Z) * CFrame.Angles(0, st.yaw, 0))
	model.Parent = w.animalFolder
	w.animals[model] = st
	w.count = w.count + 1
	return st
end

local function spawnWild(w)
	if w.count >= MAX_PER_WORLD then
		return
	end
	local eventName = getEvent()
	local luck = (eventName == "FullMoon") and Config.Events.FullMoon.luck or 1
	local def = Economy.RollAnimal(w.index, luck, rand, eventName)
	if rng:NextNumber() < 0.6 and #w.tunnels > 0 then
		-- aus einem Tunnel heraus
		local t = w.tunnels[rng:NextInteger(1, #w.tunnels)]
		local exitT = w.tunnels[rng:NextInteger(1, #w.tunnels)]
		local route = { t.mouth }
		local laneStart = Vector3.new(w.lanes[t.side < 0 and 1 or #w.lanes], 0, t.z)
		table.insert(route, laneStart)
		local cur = laneStart
		for _ = 1, rng:NextInteger(1, 3) do
			local nextP = randomLanePoint(w)
			appendRoute(route, routeBetween(w, cur, nextP))
			cur = nextP
		end
		local exitLane = Vector3.new(w.lanes[exitT.side < 0 and 1 or #w.lanes], 0, exitT.z)
		appendRoute(route, routeBetween(w, cur, exitLane))
		table.insert(route, exitT.mouth)
		table.insert(route, exitT.inside)
		createAnimal(w, def, t.inside, route, { exitTunnel = true })
	else
		-- direkt auf einem Weg (mit Glitzer-Effekt)
		local start = randomLanePoint(w)
		local route = {}
		local cur = start
		for _ = 1, rng:NextInteger(2, 4) do
			local nextP = randomLanePoint(w)
			appendRoute(route, routeBetween(w, cur, nextP))
			cur = nextP
		end
		local st = createAnimal(w, def, start, route, { poofOut = true })
		poof(start + Vector3.new(0, 2, 0), Config.Rarities[def.rarity].color)
		return st
	end
end

local function despawn(w, model, st, withPoof)
	w.animals[model] = nil
	w.count = w.count - 1
	if withPoof then
		poof(st.pos + Vector3.new(0, st.groundY, 0), Config.Rarities[st.def.rarity].color)
	end
	model:Destroy()
end

---------------------------------------------------------------------------
-- Schnittstelle fuer den ShootService
---------------------------------------------------------------------------
-- Erstes Tier in Welt k, das den Ball an Position pos beruehrt
function AnimalService.FindTouching(k, pos, radius)
	local w = worlds[k]
	if not w then
		return nil
	end
	local best, bestD
	for model, st in pairs(w.animals) do
		local d = (flat(st.pos) - flat(pos)).Magnitude
		local reach = st.def.size * 0.6 + radius
		if d <= reach and (not bestD or d < bestD) then
			best, bestD = st, d
		end
	end
	return best
end

-- Ball liegt still: ein Tier aus dem naechsten Tunnel holen + Neugier wecken
function AnimalService.Summon(k, ballPos, luck, ballId)
	local w = worlds[k]
	if not w then
		return nil
	end
	local target = flat(ballPos)
	for _, st in pairs(w.animals) do
		if (flat(st.pos) - target).Magnitude < 25 then
			st.route = { target }
			st.wp = 1
			st.speed = math.max(st.speed, 10)
			st.curious = true
			st.curiousBall = ballId
		end
	end
	local def = Economy.RollAnimal(k, luck, rand, getEvent())
	local best, bestD
	for _, t in ipairs(w.tunnels) do
		local d = (t.mouth - target).Magnitude
		if not bestD or d < bestD then
			best, bestD = t, d
		end
	end
	if not best then
		return nil
	end
	-- Platz schaffen, falls die Welt voll ist
	if w.count >= MAX_PER_WORLD + 3 then
		for model, st in pairs(w.animals) do
			if not st.curious and not st.summoned then
				despawn(w, model, st, true)
				break
			end
		end
	end
	local st = createAnimal(w, def, best.inside, { best.mouth, target }, { speed = 16, life = 60, summoned = true })
	st.curious = true
	st.curiousBall = ballId
	return st
end

function AnimalService.Remove(st)
	local w = st.world
	if w.animals[st.model] then
		w.animals[st.model] = nil
		w.count = w.count - 1
	end
	if st.model then
		st.model:Destroy()
	end
end

-- Nach einem Fang: neugierige Tiere laufen wieder normal weiter
function AnimalService.ReleaseCurious(k, ballId)
	local w = worlds[k]
	if not w then
		return
	end
	for _, st in pairs(w.animals) do
		if st.curious and st.curiousBall == ballId then
			st.curious = false
			st.summoned = false
			st.poofOut = true
			st.born = os.clock()
			st.life = rng:NextNumber(15, 30)
			st.route = routeBetween(w, st.pos, randomLanePoint(w))
			st.wp = 1
		end
	end
end

function AnimalService.WakeWorld(k, seconds)
	local w = worlds[k]
	if w then
		w.forceAwakeUntil = os.clock() + (seconds or 30)
	end
end

---------------------------------------------------------------------------
-- Bewegung
---------------------------------------------------------------------------
local function update(dt, now)
	local roots = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			table.insert(roots, hrp.Position)
		end
	end
	for _, w in pairs(worlds) do
		local awake = (w.forceAwakeUntil or 0) > now
		if not awake then
			for _, p in ipairs(roots) do
				if math.abs(p.Z - w.cz) < 330 then
					awake = true
					break
				end
			end
		end
		if awake then
			for model, st in pairs(w.animals) do
				local target = st.route[st.wp]
				local moving = false
				if target then
					local diff = flat(target) - flat(st.pos)
					local dist = diff.Magnitude
					if dist < 0.6 then
						st.wp = st.wp + 1
					else
						local step = math.min(st.speed * dt, dist)
						st.pos = st.pos + diff.Unit * step
						local yaw = math.atan2(-diff.X, -diff.Z)
						local dy = (yaw - st.yaw + math.pi) % (math.pi * 2) - math.pi
						st.yaw = st.yaw + dy * math.min(1, dt * 8)
						moving = true
					end
				end
				-- Lebenszeit / Ende der Route
				local expired = (now - st.born) > st.life
				local remove = false
				if not st.curious and (not target or (expired and st.poofOut)) then
					remove = true
				end
				if remove then
					despawn(w, model, st, st.poofOut or not st.exitTunnel)
				else
					local hop = moving and math.abs(math.sin(now * st.speed * 1.3 + st.phase)) * 0.6 or math.sin(now * 2 + st.phase) * 0.08
					local floatY = model:GetAttribute("Floats") and math.sin(now * 1.5 + st.phase) * 0.6 or 0
					model:PivotTo(CFrame.new(st.pos.X, st.groundY + hop + floatY, st.pos.Z) * CFrame.Angles(0, st.yaw, 0))
				end
			end
		end
	end
end

function AnimalService.Init(map, eventGetter)
	Map, getEvent = map, eventGetter
	for k, data in pairs(Map.Worlds) do
		data.animals = {}
		data.count = 0
		worlds[k] = data
		for _ = 1, 5 do
			spawnWild(data)
		end
	end
	-- Spawn-Schleife
	task.spawn(function()
		while true do
			local ev = getEvent()
			local mult = (ev == "FullMoon") and Config.Events.FullMoon.spawnRateMult or 1
			task.wait(SPAWN_INTERVAL / mult)
			for _, w in pairs(worlds) do
				local ok, err = pcall(spawnWild, w)
				if not ok then
					warn("[ShootForPets] Spawn-Fehler: " .. tostring(err))
				end
			end
		end
	end)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc >= TICK then
			local step = math.min(acc, 0.25)
			acc = 0
			update(step, os.clock())
		end
	end)
end

return AnimalService
