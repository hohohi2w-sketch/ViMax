--[[
	Wilde Pets in den Arenen: Spawnen, Herumlaufen, Fliehen, Schaden, Einfangen.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local PetModels = require(ReplicatedStorage:WaitForChild("PetModels"))

local PetService = {}

local Data, Remotes, Map, Base
local active = {} -- model -> state
local counts = {}
local rng = Random.new()

local TICK = 1 / 20

local function pickDef(arenaDef)
	local total = 0
	for _, p in ipairs(arenaDef.pets) do
		total = total + p.weight
	end
	local r = rng:NextNumber() * total
	for _, p in ipairs(arenaDef.pets) do
		r = r - p.weight
		if r <= 0 then
			return p
		end
	end
	return arenaDef.pets[1]
end

local function randomPoint(arena)
	return Vector3.new(
		rng:NextNumber(arena.minX, arena.maxX),
		0,
		rng:NextNumber(arena.minZ, arena.maxZ)
	)
end

local function clampToArena(arena, pos)
	return Vector3.new(
		math.clamp(pos.X, arena.minX, arena.maxX),
		0,
		math.clamp(pos.Z, arena.minZ, arena.maxZ)
	)
end

local function createInfo(model, def)
	local rarity = Config.Rarities[def.rarity]
	local bb = Instance.new("BillboardGui")
	bb.Name = "Info"
	bb.Size = UDim2.fromOffset(150, 48)
	bb.StudsOffset = Vector3.new(0, def.size * 0.9 + 1.2, 0)
	bb.MaxDistance = 170
	bb.LightInfluence = 0
	bb.Adornee = model.PrimaryPart
	bb.Parent = model

	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, 0, 0.5, 0)
	name.BackgroundTransparency = 1
	name.Text = def.name .. " • " .. rarity.label
	name.TextColor3 = rarity.color
	name.TextScaled = true
	name.Font = Enum.Font.FredokaOne
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Parent = name
	name.Parent = bb

	local back = Instance.new("Frame")
	back.Size = UDim2.new(1, 0, 0.4, 0)
	back.Position = UDim2.new(0, 0, 0.55, 0)
	back.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	back.BorderSizePixel = 0
	local c1 = Instance.new("UICorner")
	c1.CornerRadius = UDim.new(0.5, 0)
	c1.Parent = back
	local s2 = Instance.new("UIStroke")
	s2.Thickness = 1.5
	s2.Color = Color3.new(0, 0, 0)
	s2.Parent = back
	back.Parent = bb

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(90, 230, 90)
	fill.BorderSizePixel = 0
	local c2 = Instance.new("UICorner")
	c2.CornerRadius = UDim.new(0.5, 0)
	c2.Parent = fill
	fill.Parent = back

	local hpText = Instance.new("TextLabel")
	hpText.Size = UDim2.fromScale(1, 1)
	hpText.BackgroundTransparency = 1
	hpText.Text = Config.Format(def.hp)
	hpText.TextColor3 = Color3.new(1, 1, 1)
	hpText.TextScaled = true
	hpText.Font = Enum.Font.GothamBold
	hpText.ZIndex = 2
	local s3 = Instance.new("UIStroke")
	s3.Thickness = 1.5
	s3.Parent = hpText
	hpText.Parent = back

	return fill, hpText
end

local function spawnPet(arena)
	if counts[arena.index] >= arena.def.maxPets then
		return
	end
	local def = pickDef(arena.def)
	local model = PetModels.Build(def)
	model:SetAttribute("WildPet", true)
	model:SetAttribute("Arena", arena.index)
	local fill, hpText = createInfo(model, def)
	local pos = randomPoint(arena)
	local st = {
		def = def, arena = arena, hp = def.hp, maxHp = def.hp,
		pos = pos, target = randomPoint(arena), wait = rng:NextNumber() * 2,
		yaw = rng:NextNumber() * math.pi * 2, phase = rng:NextNumber() * 10,
		speed = def.speed or 7, fill = fill, hpText = hpText,
		groundY = arena.floorY + PetModels.GroundOffset(def),
	}
	model:PivotTo(CFrame.new(pos.X, st.groundY, pos.Z) * CFrame.Angles(0, st.yaw, 0))
	model.Parent = arena.folder
	active[model] = st
	counts[arena.index] = counts[arena.index] + 1
end

local function popEffect(position, color)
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
	pe.Speed = NumberRange.new(10, 22)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Lifetime = NumberRange.new(0.4, 0.8)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
	pe.Rate = 0
	pe.Parent = p
	pe:Emit(40)
	game:GetService("Debris"):AddItem(p, 1.5)
end

local function kill(model, st, player)
	active[model] = nil
	counts[st.arena.index] = counts[st.arena.index] - 1
	local def = st.def
	local rarity = Config.Rarities[def.rarity]
	popEffect(st.pos + Vector3.new(0, st.groundY, 0), def.color)
	model:Destroy()

	local prof = Data.Get(player)
	if prof then
		local coins = def.reward * Data.CoinMultiplier(player)
		Data.AddCoins(player, coins)
		prof.Kills = prof.Kills + 1
		local uid = Data.AddPet(player, def.name)
		if uid then
			Data.Notify(player, "🐾 " .. def.name .. " (" .. rarity.label .. ") gefangen!  +" .. Config.Format(coins) .. " Coins", rarity.color)
			if Base then
				Base.AutoPlaceIfFree(player, uid)
			end
		else
			local bonus = def.income * Config.SellMultiplier
			Data.AddCoins(player, bonus)
			Data.Notify(player, "Inventar voll! " .. def.name .. " verkauft: +" .. Config.Format(coins + bonus) .. " Coins",
				Color3.fromRGB(255, 200, 80), "full")
		end
		Data.Sync(player, true)
	end

	task.delay(st.arena.def.respawn or 4, function()
		spawnPet(st.arena)
	end)
end

-- Rueckgabe: ok, killed, damage
function PetService.Damage(model, player, damage)
	local st = active[model]
	if not st then
		return false
	end
	if not Data.IsArenaUnlocked(player, st.arena.index) then
		Data.Notify(player, "🔒 Schalte zuerst Arena " .. st.arena.index .. " frei!", Color3.fromRGB(255, 120, 120), "locked")
		return false
	end
	st.hp = st.hp - damage
	-- Treffer-Blitz
	local hl = Instance.new("Highlight")
	hl.FillColor = Color3.new(1, 1, 1)
	hl.FillTransparency = 0.35
	hl.OutlineTransparency = 1
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Parent = model
	game:GetService("Debris"):AddItem(hl, 0.08)

	if st.hp <= 0 then
		kill(model, st, player)
		return true, true, damage
	end
	local ratio = math.clamp(st.hp / st.maxHp, 0, 1)
	st.fill.Size = UDim2.fromScale(ratio, 1)
	st.fill.BackgroundColor3 = Color3.fromRGB(255, 70, 70):Lerp(Color3.fromRGB(90, 230, 90), ratio)
	st.hpText.Text = Config.Format(st.hp)
	-- Getroffene Pets rennen kurz schneller weg
	st.scared = 1.2
	return true, false, damage
end

local function update(dt, now)
	-- Spielerpositionen einmal pro Tick sammeln
	local roots = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			table.insert(roots, hrp.Position)
		end
	end
	-- Nur Arenen bewegen, in deren Naehe Spieler sind
	local awake = {}
	for _, arena in ipairs(Map.Arenas) do
		for _, pos in ipairs(roots) do
			if (pos - arena.center).Magnitude < 260 then
				awake[arena.index] = true
				break
			end
		end
	end

	for model, st in pairs(active) do
		local arena = st.arena
		if awake[arena.index] then
			local flee = arena.def.flee
			local away = Vector3.zero
			local threatened = false
			if flee > 0 then
				for _, pos in ipairs(roots) do
					local diff = Vector3.new(st.pos.X - pos.X, 0, st.pos.Z - pos.Z)
					local d = diff.Magnitude
					if d < flee and d > 0.01 and math.abs(pos.Y - st.groundY) < 30 then
						away = away + diff.Unit * (flee - d)
						threatened = true
					end
				end
			end

			local speed = st.speed
			if st.scared and st.scared > 0 then
				st.scared = st.scared - dt
				speed = speed * 1.5
			end

			local moving = false
			if threatened and away.Magnitude > 0.01 then
				st.target = clampToArena(arena, st.pos + away.Unit * 12)
				speed = speed * 1.6
				st.wait = 0
			end
			local toTarget = Vector3.new(st.target.X - st.pos.X, 0, st.target.Z - st.pos.Z)
			if st.wait > 0 then
				st.wait = st.wait - dt
			elseif toTarget.Magnitude < 1.5 then
				st.target = randomPoint(arena)
				st.wait = rng:NextNumber(0.5, 2.5)
			else
				local step = math.min(speed * dt, toTarget.Magnitude)
				st.pos = clampToArena(arena, st.pos + toTarget.Unit * step)
				local targetYaw = math.atan2(-toTarget.X, -toTarget.Z)
				local diffYaw = (targetYaw - st.yaw + math.pi) % (math.pi * 2) - math.pi
				st.yaw = st.yaw + diffYaw * math.min(1, dt * 8)
				moving = true
			end

			local bob = moving and math.abs(math.sin(now * speed * 1.2 + st.phase)) * 0.7 or math.sin(now * 2 + st.phase) * 0.1
			model:PivotTo(CFrame.new(st.pos.X, st.groundY + bob, st.pos.Z) * CFrame.Angles(0, st.yaw, 0))
		end
	end
end

function PetService.Init(map, data, remotes, base)
	Map, Data, Remotes, Base = map, data, remotes, base
	for _, arena in ipairs(Map.Arenas) do
		counts[arena.index] = 0
		for _ = 1, arena.def.maxPets do
			spawnPet(arena)
		end
	end
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc >= TICK then
			local step = math.min(acc, 0.2)
			acc = 0
			update(step, os.clock())
		end
	end)
end

return PetService
