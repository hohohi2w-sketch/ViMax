--[[
	Baut die komplette Map per Script:
	  - Spawn-Hub mit Brunnen, Baeumen und Laternen
	  - 6 Bases (eine pro Spieler) mit Pet-Sockeln
	  - Trainingsbereich mit 4 Plattformen
	  - Waffenladen
	  - Begehbarer Robux-Shop mit Schiebetueren
	  - Gerade Strecke nach vorne (-Z) mit 8 Arenen, Toren und Ziel
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local WeaponModels = require(ReplicatedStorage:WaitForChild("WeaponModels"))

local MapBuilder = {}

local Map = {
	Plots = {},
	Arenas = {},
	TrainingPads = {},
	WeaponStands = {},
	RobuxDisplays = {},
	RobuxDoors = {},
	Locations = {},
}

local M = Enum.Material
local root

---------------------------------------------------------------------------
-- Helfer
---------------------------------------------------------------------------
local function part(parent, size, cf, color, material, extra)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for k, v in pairs(extra) do
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end

local function ball(parent, d, pos, color, material, extra)
	local p = part(parent, Vector3.new(d, d, d), CFrame.new(pos), color, material, extra)
	p.Shape = Enum.PartType.Ball
	return p
end

-- Stehender Zylinder (Hoehe h, Durchmesser d), pos = Mittelpunkt
local function cylinder(parent, h, d, pos, color, material, extra)
	local p = part(parent, Vector3.new(h, d, d), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), color, material, extra)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or root
	return f
end

local function surfaceText(p, face, text, textColor, bgColor, font)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 40
	sg.LightInfluence = 0
	sg.Brightness = 1.4
	sg.Parent = p
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = bgColor or Color3.new(0, 0, 0)
	label.BackgroundTransparency = bgColor and 0 or 1
	label.Text = text
	label.TextColor3 = textColor or Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = font or Enum.Font.FredokaOne
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = Color3.new(0, 0, 0)
	stroke.Transparency = 0.3
	stroke.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.PaddingTop = UDim.new(0.06, 0)
	pad.PaddingBottom = UDim.new(0.06, 0)
	pad.Parent = label
	label.Parent = sg
	return label
end

local function billboard(adornee, text, color, offsetY, width, height, maxDist)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(width or 220, height or 70)
	bb.StudsOffset = Vector3.new(0, offsetY or 3, 0)
	bb.MaxDistance = maxDist or 120
	bb.LightInfluence = 0
	bb.Adornee = adornee
	bb.Parent = adornee
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Parent = label
	label.Parent = bb
	return label
end

local function pointLight(p, color, range, brightness, shadows)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range or 16
	l.Brightness = brightness or 2
	l.Shadows = shadows or false
	l.Parent = p
	return l
end

local function prompt(p, action, object, dist)
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = object or ""
	pr.HoldDuration = 0
	pr.MaxActivationDistance = dist or 10
	pr.RequiresLineOfSight = false
	pr.Parent = p
	return pr
end

-- Unsichtbare Wand (blockiert Spieler, aber keine Schuesse)
local function barrier(parent, size, cf)
	return part(parent, size, cf, Color3.new(1, 1, 1), M.SmoothPlastic, {
		Transparency = 1, CanQuery = false, CastShadow = false, Name = "Barrier",
	})
end

---------------------------------------------------------------------------
-- Deko
---------------------------------------------------------------------------
local function tree(parent, pos, scale, leafColor)
	scale = scale or 1
	cylinder(parent, 8 * scale, 1.6 * scale, pos + Vector3.new(0, 4 * scale, 0), Color3.fromRGB(110, 75, 45), M.Wood)
	local leaf = leafColor or Color3.fromRGB(70, 160, 70)
	ball(parent, 7 * scale, pos + Vector3.new(0, 9 * scale, 0), leaf, M.Grass)
	ball(parent, 5 * scale, pos + Vector3.new(1.8 * scale, 11.5 * scale, 0.8 * scale), leaf:Lerp(Color3.new(1, 1, 0.6), 0.15), M.Grass)
	ball(parent, 4.5 * scale, pos + Vector3.new(-1.6 * scale, 11 * scale, -1 * scale), leaf:Lerp(Color3.new(0, 0.2, 0), 0.15), M.Grass)
end

local function lamp(parent, pos, color, shadows)
	cylinder(parent, 12, 0.7, pos + Vector3.new(0, 6, 0), Color3.fromRGB(40, 40, 45), M.Metal)
	local bulb = ball(parent, 1.8, pos + Vector3.new(0, 12.6, 0), color or Color3.fromRGB(255, 235, 190), M.Neon)
	pointLight(bulb, color or Color3.fromRGB(255, 225, 170), 28, 2.2, shadows)
end

-- Markiert ein Objekt, damit es auf dem Client langsam rotiert
local function spin(obj, speed)
	obj:SetAttribute("SpinSpeed", speed)
	CollectionService:AddTag(obj, "Spin")
end

local function cactus(parent, pos, scale)
	local green = Color3.fromRGB(70, 140, 70)
	cylinder(parent, 9 * scale, 1.8 * scale, pos + Vector3.new(0, 4.5 * scale, 0), green, M.Grass)
	cylinder(parent, 3 * scale, 1.2 * scale, pos + Vector3.new(1.6 * scale, 5 * scale, 0), green, M.Grass)
	part(parent, Vector3.new(1.2, 1.2, 2.5) * scale, CFrame.new(pos + Vector3.new(1 * scale, 3.7 * scale, 0)) * CFrame.Angles(0, math.rad(90), 0), green, M.Grass)
	ball(parent, 1 * scale, pos + Vector3.new(0, 9.2 * scale, 0), Color3.fromRGB(255, 120, 170), M.SmoothPlastic)
end

local function iceSpike(parent, pos, scale, rng)
	local h = (6 + rng:NextNumber() * 8) * scale
	part(parent, Vector3.new(2.5 * scale, h, 2.5 * scale),
		CFrame.new(pos + Vector3.new(0, h / 2 - 0.5, 0)) * CFrame.Angles(rng:NextNumber() * 0.3, rng:NextNumber() * 6, rng:NextNumber() * 0.3),
		Color3.fromRGB(170, 220, 255), M.Ice, { Transparency = 0.15, Reflectance = 0.15 })
end

local function lavaRock(parent, pos, scale, rng)
	part(parent, Vector3.new(5, 4, 5) * scale, CFrame.new(pos + Vector3.new(0, 1.5 * scale, 0)) * CFrame.Angles(rng:NextNumber(), rng:NextNumber() * 6, rng:NextNumber()),
		Color3.fromRGB(45, 35, 35), M.Basalt)
	local glow = part(parent, Vector3.new(5.4 * scale, 0.4, 0.6 * scale), CFrame.new(pos + Vector3.new(0, 2 * scale, 0)) * CFrame.Angles(0, rng:NextNumber() * 6, 0.3),
		Color3.fromRGB(255, 110, 20), M.Neon)
	pointLight(glow, Color3.fromRGB(255, 100, 20), 14, 2)
end

local function crystal(parent, pos, scale, rng, color)
	for i = 1, 3 do
		local h = (5 + rng:NextNumber() * 7) * scale
		local p = part(parent, Vector3.new(1.6 * scale, h, 1.6 * scale),
			CFrame.new(pos + Vector3.new((i - 2) * 1.2 * scale, h / 2 - 0.3, rng:NextNumber() * 1.5)) * CFrame.Angles(0, rng:NextNumber() * 6, (i - 2) * 0.35),
			color, M.Glass, { Transparency = 0.2 })
		if i == 2 then
			pointLight(p, color, 16, 2.5)
		end
	end
end

local function candyCane(parent, pos, scale)
	for i = 0, 6 do
		cylinder(parent, 1.2 * scale, 1.2 * scale, pos + Vector3.new(0, (0.6 + i * 1.2) * scale, 0),
			(i % 2 == 0) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(230, 40, 60), M.SmoothPlastic)
	end
	local disc = part(parent, Vector3.new(0.6 * scale, 5 * scale, 5 * scale),
		CFrame.new(pos + Vector3.new(0, 10 * scale, 0)) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(255, 120, 200), M.SmoothPlastic)
	disc.Shape = Enum.PartType.Cylinder
end

local function planet(parent, pos, scale, rng, accent)
	local d = (3 + rng:NextNumber() * 4) * scale
	local p = ball(parent, d, pos + Vector3.new(0, 10 + rng:NextNumber() * 8, 0),
		Color3.fromHSV(rng:NextNumber(), 0.6, 0.95), M.SmoothPlastic)
	local ring = part(parent, Vector3.new(0.2, d * 1.8, d * 1.8), p.CFrame * CFrame.Angles(0.3, 0, math.rad(90) + 0.3), accent, M.Neon,
		{ Transparency = 0.35 })
	ring.Shape = Enum.PartType.Cylinder
	cylinder(parent, 0.4, 3, pos + Vector3.new(0, 0.2, 0), Color3.fromRGB(80, 90, 120), M.Metal)
	pointLight(p, accent, 18, 1.5)
end

local function goldPile(parent, pos, scale, rng)
	for i = 1, 5 do
		local coin = part(parent, Vector3.new(0.4, 2.2, 2.2) * scale,
			CFrame.new(pos + Vector3.new(rng:NextNumber() * 2 - 1, 0.2 + i * 0.4 * scale, rng:NextNumber() * 2 - 1)) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromRGB(255, 205, 60), M.Foil)
		coin.Shape = Enum.PartType.Cylinder
	end
	ball(parent, 6 * scale, pos + Vector3.new(0, 14, 0), Color3.fromRGB(255, 255, 255), M.SmoothPlastic, { Transparency = 0.1 })
	ball(parent, 4.5 * scale, pos + Vector3.new(3, 13.5, 0), Color3.fromRGB(255, 255, 255), M.SmoothPlastic, { Transparency = 0.1 })
end

local function decorate(parent, theme, pos, rng, accent)
	local scale = 0.8 + rng:NextNumber() * 0.6
	if theme == "trees" then
		tree(parent, pos, scale)
	elseif theme == "cactus" then
		cactus(parent, pos, scale)
	elseif theme == "ice" then
		iceSpike(parent, pos, scale, rng)
	elseif theme == "lava" then
		lavaRock(parent, pos, scale, rng)
	elseif theme == "crystal" then
		crystal(parent, pos, scale, rng, accent)
	elseif theme == "candy" then
		candyCane(parent, pos, scale)
	elseif theme == "space" then
		planet(parent, pos, scale, rng, accent)
	elseif theme == "gold" then
		goldPile(parent, pos, scale, rng)
	end
end

---------------------------------------------------------------------------
-- Hub
---------------------------------------------------------------------------
local HUB = { minX = -170, maxX = 170, minZ = -110, maxZ = 235 }

local function buildHub()
	local hub = folder("Hub")
	local sizeX = HUB.maxX - HUB.minX
	local sizeZ = HUB.maxZ - HUB.minZ
	local cx = (HUB.maxX + HUB.minX) / 2
	local cz = (HUB.maxZ + HUB.minZ) / 2
	-- Boden (Oberkante y = 0)
	part(hub, Vector3.new(sizeX, 4, sizeZ), CFrame.new(cx, -2, cz), Color3.fromRGB(92, 168, 75), M.Grass, { Name = "HubFloor" })
	-- Klippenrand
	part(hub, Vector3.new(sizeX + 4, 10, sizeZ + 4), CFrame.new(cx, -9, cz), Color3.fromRGB(120, 100, 80), M.Rock)

	-- Wege
	local pathColor = Color3.fromRGB(200, 190, 170)
	part(hub, Vector3.new(24, 0.2, sizeZ), CFrame.new(0, 0.05, cz), pathColor, M.Pavement)
	part(hub, Vector3.new(sizeX, 0.2, 18), CFrame.new(cx, 0.05, 10), pathColor, M.Pavement)
	part(hub, Vector3.new(sizeX - 20, 0.2, 14), CFrame.new(cx, 0.05, 140), pathColor, M.Pavement)

	-- Spawn
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(16, 1, 16)
	spawn.CFrame = CFrame.new(0, 0.5, 45)
	spawn.Color = Color3.fromRGB(90, 200, 255)
	spawn.Material = M.Neon
	spawn.Transparency = 0.3
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = hub
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
	Map.Locations.Hub = CFrame.new(0, 4, 45)

	-- Brunnen
	local fz = 95
	cylinder(hub, 2, 26, Vector3.new(0, 1, fz), Color3.fromRGB(215, 215, 220), M.Marble)
	cylinder(hub, 1.2, 23, Vector3.new(0, 1.5, fz), Color3.fromRGB(60, 150, 230), M.Glass, { Transparency = 0.3, Reflectance = 0.2 })
	cylinder(hub, 8, 3, Vector3.new(0, 5, fz), Color3.fromRGB(230, 230, 235), M.Marble)
	cylinder(hub, 1, 10, Vector3.new(0, 9, fz), Color3.fromRGB(230, 230, 235), M.Marble)
	local top = ball(hub, 2.5, Vector3.new(0, 10.5, fz), Color3.fromRGB(120, 200, 255), M.Neon)
	pointLight(top, Color3.fromRGB(120, 200, 255), 25, 2)
	local water = Instance.new("ParticleEmitter")
	water.Color = ColorSequence.new(Color3.fromRGB(170, 220, 255))
	water.LightEmission = 0.4
	water.Transparency = NumberSequence.new(0.3, 1)
	water.Size = NumberSequence.new(0.6, 0.2)
	water.Speed = NumberRange.new(12, 16)
	water.SpreadAngle = Vector2.new(18, 18)
	water.Acceleration = Vector3.new(0, -30, 0)
	water.Lifetime = NumberRange.new(0.9, 1.1)
	water.Rate = 80
	water.EmissionDirection = Enum.NormalId.Top
	water.Parent = top

	-- Willkommensschild
	local signPost = part(hub, Vector3.new(30, 8, 1), CFrame.new(0, 11, 22), Color3.fromRGB(40, 30, 60), M.SmoothPlastic)
	surfaceText(signPost, Enum.NormalId.Back, "🐾 PET ARENA SHOOTER 🐾", Color3.fromRGB(255, 220, 90))
	surfaceText(signPost, Enum.NormalId.Front, "⬆ ARENEN ⬆", Color3.fromRGB(120, 255, 160))
	part(hub, Vector3.new(1, 7, 1), CFrame.new(-13, 3.5, 22), Color3.fromRGB(40, 30, 60), M.Metal)
	part(hub, Vector3.new(1, 7, 1), CFrame.new(13, 3.5, 22), Color3.fromRGB(40, 30, 60), M.Metal)

	-- Baeume und Laternen am Rand
	local rng = Random.new(7)
	for i = 1, 26 do
		local side = (i % 2 == 0) and 1 or -1
		local x = side * (155 + rng:NextNumber() * 8)
		local z = HUB.minZ + 20 + (i / 26) * (sizeZ - 40)
		tree(hub, Vector3.new(x, 0, z), 0.9 + rng:NextNumber() * 0.5)
	end
	for i = 1, 8 do
		tree(hub, Vector3.new(-150 + i * 33, 0, 228), 1 + rng:NextNumber() * 0.4)
	end
	for _, z in ipairs({ -95, -60, -25, 30, 70, 120 }) do
		lamp(hub, Vector3.new(-16, 0, z), nil, true)
		lamp(hub, Vector3.new(16, 0, z), nil, true)
	end

	-- Hecken entlang des Randes (mit Loch fuer die Strecke)
	local hedge = Color3.fromRGB(50, 120, 55)
	part(hub, Vector3.new(4, 4, sizeZ), CFrame.new(HUB.minX + 2, 2, cz), hedge, M.Grass)
	part(hub, Vector3.new(4, 4, sizeZ), CFrame.new(HUB.maxX - 2, 2, cz), hedge, M.Grass)
	part(hub, Vector3.new(sizeX, 4, 4), CFrame.new(cx, 2, HUB.maxZ - 2), hedge, M.Grass)
	part(hub, Vector3.new((sizeX - 30) / 2, 4, 4), CFrame.new(HUB.minX + (sizeX - 30) / 4, 2, HUB.minZ + 2), hedge, M.Grass)
	part(hub, Vector3.new((sizeX - 30) / 2, 4, 4), CFrame.new(HUB.maxX - (sizeX - 30) / 4, 2, HUB.minZ + 2), hedge, M.Grass)
	barrier(hub, Vector3.new(2, 60, sizeZ), CFrame.new(HUB.minX, 30, cz))
	barrier(hub, Vector3.new(2, 60, sizeZ), CFrame.new(HUB.maxX, 30, cz))
	barrier(hub, Vector3.new(sizeX, 60, 2), CFrame.new(cx, 30, HUB.maxZ))
	barrier(hub, Vector3.new((sizeX - 30) / 2, 60, 2), CFrame.new(HUB.minX + (sizeX - 30) / 4, 30, HUB.minZ))
	barrier(hub, Vector3.new((sizeX - 30) / 2, 60, 2), CFrame.new(HUB.maxX - (sizeX - 30) / 4, 30, HUB.minZ))
end

---------------------------------------------------------------------------
-- Bases
---------------------------------------------------------------------------
local PLOT_COLORS = {
	Color3.fromRGB(255, 90, 90), Color3.fromRGB(90, 180, 255), Color3.fromRGB(120, 230, 110),
	Color3.fromRGB(255, 200, 60), Color3.fromRGB(200, 110, 255), Color3.fromRGB(255, 140, 200),
}

local function buildPlots()
	local plots = folder("Plots")
	for i = 1, 6 do
		local x = -135 + (i - 1) * 54
		local z = 180
		local color = PLOT_COLORS[i]
		local model = Instance.new("Model")
		model.Name = "Plot" .. i
		model.Parent = plots

		part(model, Vector3.new(48, 1, 48), CFrame.new(x, -0.1, z), Color3.fromRGB(60, 65, 80), M.Concrete)
		-- Leuchtrand
		part(model, Vector3.new(48, 0.3, 1), CFrame.new(x, 0.5, z - 24), color, M.Neon)
		part(model, Vector3.new(48, 0.3, 1), CFrame.new(x, 0.5, z + 24), color, M.Neon)
		part(model, Vector3.new(1, 0.3, 48), CFrame.new(x - 24, 0.5, z), color, M.Neon)
		part(model, Vector3.new(1, 0.3, 48), CFrame.new(x + 24, 0.5, z), color, M.Neon)

		-- Schild
		part(model, Vector3.new(1, 9, 1), CFrame.new(x - 9, 4.5, z - 27), Color3.fromRGB(40, 40, 50), M.Metal)
		part(model, Vector3.new(1, 9, 1), CFrame.new(x + 9, 4.5, z - 27), Color3.fromRGB(40, 40, 50), M.Metal)
		local board = part(model, Vector3.new(20, 5, 0.6), CFrame.new(x, 9, z - 27), Color3.fromRGB(25, 25, 35), M.SmoothPlastic)
		local label = surfaceText(board, Enum.NormalId.Front, "Freie Base", color)
		surfaceText(board, Enum.NormalId.Back, "Base " .. i, color)

		local pedestals = {}
		local slot = 0
		for row = 1, 2 do
			for col = 1, 5 do
				slot = slot + 1
				local px = x + (col - 3) * 8.5
				local pz = z + (row == 1 and -7 or 9)
				local ped = cylinder(model, 1.6, 5, Vector3.new(px, 1.2, pz), Color3.fromRGB(230, 230, 240), M.Marble)
				ped.Name = "Pedestal" .. slot
				cylinder(model, 0.25, 5.6, Vector3.new(px, 0.55, pz), color, M.Neon)
				local pr = prompt(ped, "Pet platzieren", "Sockel " .. slot, 9)
				pedestals[slot] = { part = ped, prompt = pr, slot = slot, top = Vector3.new(px, 2, pz) }
			end
		end

		-- Base-Teleportpunkt
		local cf = CFrame.new(x, 3, z - 18) * CFrame.Angles(0, math.rad(180), 0)
		Map.Plots[i] = {
			index = i, model = model, label = label, color = color, pedestals = pedestals,
			center = Vector3.new(x, 0, z), spawn = cf, owner = nil, displays = {},
		}
	end
end

---------------------------------------------------------------------------
-- Training
---------------------------------------------------------------------------
local function buildTraining()
	local f = folder("Training")
	local cx, cz = -112, -35
	part(f, Vector3.new(54, 0.6, 120), CFrame.new(cx, 0.2, cz), Color3.fromRGB(55, 60, 75), M.Rubber)
	local sign = part(f, Vector3.new(1, 8, 30), CFrame.new(cx - 26, 9, cz), Color3.fromRGB(30, 30, 40), M.SmoothPlastic)
	surfaceText(sign, Enum.NormalId.Right, "🎯 TRAINING 🎯", Color3.fromRGB(120, 255, 160))
	part(f, Vector3.new(1, 6, 1), CFrame.new(cx - 26, 3, cz - 12), Color3.fromRGB(30, 30, 40), M.Metal)
	part(f, Vector3.new(1, 6, 1), CFrame.new(cx - 26, 3, cz + 12), Color3.fromRGB(30, 30, 40), M.Metal)

	for i, def in ipairs(Config.TrainingPads) do
		local z = cz - 45 + (i - 1) * 30
		local pos = Vector3.new(cx, 0, z)
		cylinder(f, 0.8, 16, pos + Vector3.new(0, 0.6, 0), Color3.fromRGB(35, 35, 45), M.Metal)
		local pad = cylinder(f, 0.3, 14, pos + Vector3.new(0, 1.05, 0), def.color, M.Neon, { Transparency = 0.25 })
		pad.Name = "TrainingPad" .. i
		pointLight(pad, def.color, 18, 2)
		local fx = Instance.new("ParticleEmitter")
		fx.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		fx.Color = ColorSequence.new(def.color)
		fx.LightEmission = 1
		fx.Rate = 12
		fx.Lifetime = NumberRange.new(1.2, 1.8)
		fx.Speed = NumberRange.new(3, 6)
		fx.SpreadAngle = Vector2.new(10, 10)
		fx.EmissionDirection = Enum.NormalId.Right -- Zylinderachse zeigt nach oben
		fx.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
		fx.Parent = pad
		local reqText = def.req > 0 and ("\nBenötigt " .. Config.Format(def.req) .. " Reichweite") or ""
		billboard(pad, def.name .. "\n+" .. def.gain .. " Reichweite/s" .. reqText, def.color, 6, 240, 90, 90)
		table.insert(Map.TrainingPads, { part = pad, def = def, center = pos, radius = 7, top = 1.2 })

		-- Zielscheiben-Deko
		-- Zylinderachse = X, die Scheibe schaut also zu den Plattformen
		local target = part(f, Vector3.new(0.6, 6, 6), CFrame.new(cx + 22, 4, z), Color3.fromRGB(255, 255, 255), M.SmoothPlastic)
		target.Shape = Enum.PartType.Cylinder
		local ring = part(f, Vector3.new(0.7, 4, 4), target.CFrame, Color3.fromRGB(230, 50, 50), M.SmoothPlastic)
		ring.Shape = Enum.PartType.Cylinder
		local bull = part(f, Vector3.new(0.8, 1.6, 1.6), target.CFrame, Color3.fromRGB(255, 220, 40), M.Neon)
		bull.Shape = Enum.PartType.Cylinder
		part(f, Vector3.new(0.6, 3, 0.6), CFrame.new(cx + 22, 0.5, z), Color3.fromRGB(110, 75, 45), M.Wood)
	end
	Map.Locations.Training = CFrame.new(cx + 12, 4, cz + 50) * CFrame.Angles(0, math.rad(0), 0)
end

---------------------------------------------------------------------------
-- Waffenladen
---------------------------------------------------------------------------
local function buildWeaponShop()
	local f = folder("WeaponShop")
	local cx, cz = 118, 10
	local count = #Config.Weapons
	local length = count * 9 + 12
	-- Boden, Rueckwand, Dach
	part(f, Vector3.new(40, 0.6, length), CFrame.new(cx, 0.2, cz), Color3.fromRGB(120, 85, 55), M.WoodPlanks)
	part(f, Vector3.new(2, 16, length), CFrame.new(cx + 19, 8, cz), Color3.fromRGB(60, 45, 40), M.Brick)
	local roof = part(f, Vector3.new(44, 1, length + 4), CFrame.new(cx + 2, 16.5, cz) * CFrame.Angles(0, 0, math.rad(-8)), Color3.fromRGB(180, 40, 40), M.Fabric)
	-- Markise mit Streifen
	for i = 0, math.floor((length + 4) / 4) - 1 do
		part(f, Vector3.new(0.4, 2.5, 2), CFrame.new(cx - 19.5, 15, cz - (length + 4) / 2 + 2 + i * 4),
			(i % 2 == 0) and Color3.fromRGB(240, 240, 240) or Color3.fromRGB(200, 40, 40), M.Fabric)
	end
	-- Saeulen
	for _, sz in ipairs({ -1, 1 }) do
		part(f, Vector3.new(1.5, 16, 1.5), CFrame.new(cx - 19, 8, cz + sz * (length / 2)), Color3.fromRGB(60, 45, 40), M.Wood)
	end
	local sign = part(f, Vector3.new(0.6, 6, 34), CFrame.new(cx - 20.5, 20, cz), Color3.fromRGB(30, 25, 25), M.SmoothPlastic)
	surfaceText(sign, Enum.NormalId.Left, "🔫 WAFFENLADEN 🔫", Color3.fromRGB(255, 200, 60))
	pointLight(roof, Color3.fromRGB(255, 220, 180), 40, 1.5, true)

	for i, w in ipairs(Config.Weapons) do
		local z = cz - length / 2 + 6 + (i - 1) * 9 + 1.5
		local standPos = Vector3.new(cx + 10, 0, z)
		local stand = part(f, Vector3.new(5, 4, 5), CFrame.new(standPos + Vector3.new(0, 2.4, 0)), Color3.fromRGB(45, 45, 55), M.Metal)
		stand.Name = "WeaponStand" .. i
		part(f, Vector3.new(5.4, 0.3, 5.4), CFrame.new(standPos + Vector3.new(0, 4.5, 0)), w.color, M.Neon)
		part(f, Vector3.new(5, 5, 5), CFrame.new(standPos + Vector3.new(0, 7.1, 0)), Color3.fromRGB(200, 230, 255), M.Glass,
			{ Transparency = 0.75, CanCollide = false, CanQuery = false })
		local display = WeaponModels.BuildDisplay(w, CFrame.new(standPos + Vector3.new(0, 6.2, 0.6)) * CFrame.Angles(0, math.rad(90), 0), 1.4)
		display.Parent = f
		spin(display, 0.8)
		local light = Instance.new("PointLight")
		light.Color = w.color
		light.Range = 10
		light.Brightness = 2
		light.Parent = stand
		local priceText = w.cost > 0 and (Config.Format(w.cost) .. " Coins") or "Gratis"
		local info = billboard(stand, w.name .. "\n💥 " .. Config.Format(w.damage) .. "  🎯 +" .. w.rangeBonus .. "\n" .. priceText,
			w.color, 8.5, 200, 80, 60)
		local pr = prompt(stand, "Kaufen", w.name, 8)
		Map.WeaponStands[i] = { part = stand, prompt = pr, weapon = w, info = info }
	end
	Map.Locations.Weapons = CFrame.new(cx - 14, 4, cz) * CFrame.Angles(0, math.rad(-90), 0)
end

---------------------------------------------------------------------------
-- Robux-Shop (begehbares Gebaeude)
---------------------------------------------------------------------------
local function buildRobuxShop()
	local f = folder("RobuxShop")
	local cx, cz = 115, -78
	local sx, sz, h = 46, 40, 22
	local wallColor = Color3.fromRGB(245, 245, 250)
	local trim = Color3.fromRGB(255, 200, 60)
	local x0, x1 = cx - sx / 2, cx + sx / 2
	local z0, z1 = cz - sz / 2, cz + sz / 2

	-- Boden / Teppich
	part(f, Vector3.new(sx, 0.6, sz), CFrame.new(cx, 0.2, cz), Color3.fromRGB(60, 30, 90), M.Fabric)
	part(f, Vector3.new(sx - 12, 0.62, 8), CFrame.new(cx + 2, 0.22, cz), Color3.fromRGB(200, 30, 60), M.Fabric)
	-- Waende
	part(f, Vector3.new(1.5, h, sz), CFrame.new(x1, h / 2, cz), wallColor, M.Marble)
	part(f, Vector3.new(sx, h, 1.5), CFrame.new(cx, h / 2, z0), wallColor, M.Marble)
	part(f, Vector3.new(sx, h, 1.5), CFrame.new(cx, h / 2, z1), wallColor, M.Marble)
	-- Frontwand mit Tueroeffnung (10 breit, 12 hoch)
	local doorW, doorH = 10, 12
	local sideLen = (sz - doorW) / 2
	part(f, Vector3.new(1.5, h, sideLen), CFrame.new(x0, h / 2, z0 + sideLen / 2), wallColor, M.Marble)
	part(f, Vector3.new(1.5, h, sideLen), CFrame.new(x0, h / 2, z1 - sideLen / 2), wallColor, M.Marble)
	part(f, Vector3.new(1.5, h - doorH, doorW), CFrame.new(x0, doorH + (h - doorH) / 2, cz), wallColor, M.Marble)
	-- Schaufenster
	for _, s in ipairs({ -1, 1 }) do
		part(f, Vector3.new(1.7, 8, 9), CFrame.new(x0, 7, cz + s * 11), Color3.fromRGB(170, 210, 255), M.Glass, { Transparency = 0.5 })
	end
	-- Dach
	part(f, Vector3.new(sx + 2, 1.5, sz + 2), CFrame.new(cx, h + 0.75, cz), Color3.fromRGB(70, 40, 110), M.SmoothPlastic)
	part(f, Vector3.new(sx + 2.4, 0.6, sz + 2.4), CFrame.new(cx, h + 0.2, cz), trim, M.Neon)
	-- Leuchtschild
	local sign = part(f, Vector3.new(0.8, 6, 30), CFrame.new(x0 - 1.2, h - 4, cz), Color3.fromRGB(40, 15, 70), M.SmoothPlastic)
	surfaceText(sign, Enum.NormalId.Left, "💎 ROBUX SHOP 💎", Color3.fromRGB(120, 255, 140))
	pointLight(sign, Color3.fromRGB(120, 255, 140), 20, 2)
	-- Schiebetueren (Glas)
	for _, s in ipairs({ -1, 1 }) do
		local closed = CFrame.new(x0, doorH / 2, cz + s * doorW / 4)
		local door = part(f, Vector3.new(0.6, doorH, doorW / 2), closed, Color3.fromRGB(180, 220, 255), M.Glass,
			{ Transparency = 0.45, Name = "Door" })
		table.insert(Map.RobuxDoors, { part = door, closed = closed, open = closed * CFrame.new(0, 0, s * doorW / 2 - s * 0.2) })
	end
	Map.RobuxDoorCenter = Vector3.new(x0, 3, cz)
	-- Deckenlampen
	for _, lx in ipairs({ cx - 10, cx + 10 }) do
		for _, lz in ipairs({ cz - 10, cz + 10 }) do
			local l = part(f, Vector3.new(4, 0.4, 4), CFrame.new(lx, h - 0.3, lz), Color3.fromRGB(255, 245, 220), M.Neon)
			pointLight(l, Color3.fromRGB(255, 240, 215), 26, 1.6, true)
		end
	end
	-- Kasse
	part(f, Vector3.new(4, 4, 12), CFrame.new(x1 - 6, 2.2, cz), Color3.fromRGB(40, 20, 70), M.SmoothPlastic)
	part(f, Vector3.new(4.2, 0.3, 12.2), CFrame.new(x1 - 6, 4.3, cz), trim, M.Neon)

	-- Vitrinen: Rueckwand + Seitenwaende
	local items = {}
	for _, p in ipairs(Config.DevProducts) do
		table.insert(items, p)
	end
	for _, p in ipairs(Config.GamePasses) do
		table.insert(items, p)
	end
	local spots = {
		-- linke Seitenwand (z0)
		{ Vector3.new(cx - 12, 0, z0 + 4), 0 }, { Vector3.new(cx - 2, 0, z0 + 4), 0 }, { Vector3.new(cx + 8, 0, z0 + 4), 0 },
		-- rechte Seitenwand (z1)
		{ Vector3.new(cx - 12, 0, z1 - 4), 180 }, { Vector3.new(cx - 2, 0, z1 - 4), 180 }, { Vector3.new(cx + 8, 0, z1 - 4), 180 },
		-- Rueckwand
		{ Vector3.new(x1 - 4, 0, cz - 12), 90 }, { Vector3.new(x1 - 4, 0, cz + 12), 90 },
	}
	for i, item in ipairs(items) do
		local spot = spots[i]
		if spot then
			local pos = spot[1]
			local isPass = item.isPass
			local base = part(f, Vector3.new(5, 3.5, 5), CFrame.new(pos + Vector3.new(0, 2.15, 0)), Color3.fromRGB(250, 250, 255), M.Marble)
			part(f, Vector3.new(5.3, 0.3, 5.3), CFrame.new(pos + Vector3.new(0, 4, 0)), isPass and Color3.fromRGB(255, 200, 60) or Color3.fromRGB(120, 255, 140), M.Neon)
			local icon
			local iconPos = pos + Vector3.new(0, 7, 0)
			if item.icon == "coin" then
				icon = part(f, Vector3.new(0.6, 3.4, 3.4), CFrame.new(iconPos), Color3.fromRGB(255, 205, 50), M.Foil)
				icon.Shape = Enum.PartType.Cylinder
			elseif item.icon == "range" then
				icon = part(f, Vector3.new(0.6, 3.4, 3.4), CFrame.new(iconPos), Color3.fromRGB(80, 200, 255), M.Neon)
				icon.Shape = Enum.PartType.Cylinder
			elseif item.icon == "fire" then
				icon = ball(f, 3, iconPos, Color3.fromRGB(255, 120, 30), M.Neon)
				local fire = Instance.new("Fire")
				fire.Size = 4
				fire.Heat = 6
				fire.Parent = icon
			else
				local w = Config.WeaponByName[item.weapon or ""] or Config.Weapons[#Config.Weapons]
				icon = WeaponModels.BuildDisplay(w, CFrame.new(iconPos), 1.3)
			end
			if icon:IsA("BasePart") then
				icon.CanCollide = false
				pointLight(icon, icon.Color, 12, 2)
			end
			icon.Parent = f
			spin(icon, 1.2)
			billboard(base, item.name .. "\n" .. item.desc .. "\n R$ " .. item.price, isPass and Color3.fromRGB(255, 220, 90) or Color3.fromRGB(140, 255, 160),
				8, 230, 90, 45)
			local pr = prompt(base, "Mit Robux kaufen", item.name, 8)
			table.insert(Map.RobuxDisplays, { part = base, prompt = pr, item = item })
		end
	end
	Map.Locations.Robux = CFrame.new(x0 - 10, 4, cz) * CFrame.Angles(0, math.rad(-90), 0)
end

---------------------------------------------------------------------------
-- Strecke + Arenen
---------------------------------------------------------------------------
local ARENA_LEN = 180
local ARENA_W = 130
local CORRIDOR_LEN = 40
local CORRIDOR_W = 30

local function buildCorridor(parent, zStart, length, color)
	local cz = zStart - length / 2
	part(parent, Vector3.new(CORRIDOR_W, 4, length), CFrame.new(0, -2, cz), Color3.fromRGB(150, 150, 160), M.Cobblestone)
	part(parent, Vector3.new(8, 0.2, length), CFrame.new(0, 0.05, cz), color, M.Neon, { Transparency = 0.6 })
	for _, s in ipairs({ -1, 1 }) do
		part(parent, Vector3.new(1.5, 3, length), CFrame.new(s * (CORRIDOR_W / 2 - 0.75), 1.5, cz), Color3.fromRGB(110, 110, 120), M.Concrete)
		part(parent, Vector3.new(1.6, 0.3, length), CFrame.new(s * (CORRIDOR_W / 2 - 0.75), 3.1, cz), color, M.Neon)
		barrier(parent, Vector3.new(1.5, 60, length), CFrame.new(s * (CORRIDOR_W / 2 - 0.75), 33, cz))
	end
end

local function buildArena(i, def, zStart, gatesFolder)
	local f = folder("Arena" .. i, Map.ArenaFolder)
	local accent = def.accent

	-- Korridor mit Tor
	buildCorridor(f, zStart, CORRIDOR_LEN, accent)
	local gate
	if def.unlockCost > 0 then
		gate = part(gatesFolder, Vector3.new(CORRIDOR_W - 3, 20, 1), CFrame.new(0, 10, zStart - CORRIDOR_LEN / 2), accent, M.ForceField,
			{ Name = "Gate" .. i, Transparency = 0.25 })
		gate:SetAttribute("Arena", i)
		local txt = "🔒 ARENA " .. i .. "\n" .. def.name .. "\nKosten: " .. Config.Format(def.unlockCost) .. " Coins"
		surfaceText(gate, Enum.NormalId.Front, txt, Color3.new(1, 1, 1))
		surfaceText(gate, Enum.NormalId.Back, txt, Color3.new(1, 1, 1))
		prompt(gate, "Freischalten (" .. Config.Format(def.unlockCost) .. ")", "Arena " .. i, 14)
		for _, s in ipairs({ -1, 1 }) do
			local post = part(f, Vector3.new(2, 22, 2), CFrame.new(s * (CORRIDOR_W / 2 - 1), 11, zStart - CORRIDOR_LEN / 2), Color3.fromRGB(50, 50, 60), M.Metal)
			pointLight(post, accent, 16, 2)
		end
	end

	-- Arena
	local aStart = zStart - CORRIDOR_LEN
	local aEnd = aStart - ARENA_LEN
	local cz = (aStart + aEnd) / 2
	part(f, Vector3.new(ARENA_W, 4, ARENA_LEN), CFrame.new(0, -2, cz), def.floorColor, def.floorMaterial, { Name = "Floor" })
	part(f, Vector3.new(ARENA_W + 4, 12, ARENA_LEN + 4), CFrame.new(0, -10, cz), def.wallColor, M.Rock)
	-- Leuchtkreis in der Mitte
	cylinder(f, 0.15, 40, Vector3.new(0, 0.05, cz), accent, M.Neon, { Transparency = 0.7, CanCollide = false })

	-- Waende (5 hoch) mit Oeffnungen vorne/hinten
	local wallH = 5
	local wc = def.wallColor
	for _, s in ipairs({ -1, 1 }) do
		part(f, Vector3.new(2, wallH, ARENA_LEN), CFrame.new(s * (ARENA_W / 2 - 1), wallH / 2, cz), wc, M.Brick)
		part(f, Vector3.new(2.2, 0.4, ARENA_LEN), CFrame.new(s * (ARENA_W / 2 - 1), wallH + 0.2, cz), accent, M.Neon)
		barrier(f, Vector3.new(2, 60, ARENA_LEN), CFrame.new(s * (ARENA_W / 2 - 1), 30, cz))
	end
	local sideW = (ARENA_W - CORRIDOR_W) / 2
	for _, zEdge in ipairs({ aStart, aEnd }) do
		for _, s in ipairs({ -1, 1 }) do
			local x = s * (CORRIDOR_W / 2 + sideW / 2)
			part(f, Vector3.new(sideW, wallH, 2), CFrame.new(x, wallH / 2, zEdge), wc, M.Brick)
			part(f, Vector3.new(sideW, 0.4, 2.2), CFrame.new(x, wallH + 0.2, zEdge), accent, M.Neon)
			barrier(f, Vector3.new(sideW, 60, 2), CFrame.new(x, 30, zEdge))
		end
	end

	-- Eingangsbogen mit Name
	for _, s in ipairs({ -1, 1 }) do
		part(f, Vector3.new(3, 18, 3), CFrame.new(s * (CORRIDOR_W / 2 + 1.5), 9, aStart - 1), wc, M.Marble)
		local orb = ball(f, 3, Vector3.new(s * (CORRIDOR_W / 2 + 1.5), 19.5, aStart - 1), accent, M.Neon)
		pointLight(orb, accent, 24, 2.5, true)
	end
	local beam = part(f, Vector3.new(CORRIDOR_W + 6, 5, 1.5), CFrame.new(0, 16, aStart - 1), Color3.fromRGB(30, 30, 40), M.SmoothPlastic)
	surfaceText(beam, Enum.NormalId.Back, "ARENA " .. i .. " • " .. string.upper(def.name), accent)
	surfaceText(beam, Enum.NormalId.Front, "ARENA " .. i .. " • " .. string.upper(def.name), accent)

	-- Deko an den Raendern
	local rng = Random.new(i * 1337)
	for k = 1, 22 do
		local side = (k % 2 == 0) and 1 or -1
		local x = side * (ARENA_W / 2 - 6 - rng:NextNumber() * 5)
		local z = aStart - 8 - rng:NextNumber() * (ARENA_LEN - 16)
		decorate(f, def.deco, Vector3.new(x, 0, z), rng, accent)
	end
	-- Laternen in den Ecken
	for _, sx in ipairs({ -1, 1 }) do
		for _, zz in ipairs({ aStart - 6, cz, aEnd + 6 }) do
			lamp(f, Vector3.new(sx * (ARENA_W / 2 - 4), 0, zz), accent:Lerp(Color3.new(1, 1, 1), 0.5))
		end
	end

	local petFolder = folder("Pets", f)
	Map.Arenas[i] = {
		index = i, def = def, gate = gate, folder = petFolder,
		minX = -ARENA_W / 2 + 7, maxX = ARENA_W / 2 - 7,
		minZ = aEnd + 7, maxZ = aStart - 7,
		center = Vector3.new(0, 0, cz), floorY = 0,
	}
	Map.Locations["Arena" .. i] = CFrame.new(0, 4, aStart + 8)
	return aEnd
end

local function buildFinish(zStart)
	local f = folder("Finish")
	buildCorridor(f, zStart, CORRIDOR_LEN, Color3.fromRGB(255, 220, 90))
	local z = zStart - CORRIDOR_LEN - 30
	cylinder(f, 4, 60, Vector3.new(0, -2, z), Color3.fromRGB(250, 250, 255), M.Marble)
	cylinder(f, 0.3, 62, Vector3.new(0, 0.05, z), Color3.fromRGB(255, 220, 90), M.Neon, { Transparency = 0.3 })
	-- Pokal
	local gold = Color3.fromRGB(255, 205, 60)
	cylinder(f, 2, 10, Vector3.new(0, 1, z), gold, M.Foil)
	cylinder(f, 8, 2.5, Vector3.new(0, 6, z), gold, M.Foil)
	local cup = ball(f, 12, Vector3.new(0, 15, z), gold, M.Foil)
	pointLight(cup, gold, 40, 3, true)
	cylinder(f, 1.5, 12.5, Vector3.new(0, 20, z), gold, M.Foil)
	local star = ball(f, 3, Vector3.new(0, 24, z), Color3.new(1, 1, 1), M.Neon)
	local sparkle = Instance.new("Sparkles")
	sparkle.SparkleColor = gold
	sparkle.Parent = star
	local sign = part(f, Vector3.new(40, 6, 1), CFrame.new(0, 32, z), Color3.fromRGB(30, 20, 10), M.SmoothPlastic)
	surfaceText(sign, Enum.NormalId.Back, "🏆 DU BIST EIN PET-MEISTER! 🏆", gold)
	surfaceText(sign, Enum.NormalId.Front, "🏆 PET-MEISTER 🏆", gold)
	barrier(f, Vector3.new(70, 60, 2), CFrame.new(0, 30, z - 31))
	for a = 0, 330, 30 do
		local r = math.rad(a)
		if a ~= 0 then
			barrier(f, Vector3.new(16, 60, 2), CFrame.new(math.sin(r) * 30, 30, z + math.cos(r) * 30) * CFrame.Angles(0, r, 0))
		end
	end
end

---------------------------------------------------------------------------
-- Wasser + Wolken (Terrain)
---------------------------------------------------------------------------
local function buildTerrain(minZ)
	local terrain = Workspace.Terrain
	terrain.WaterColor = Color3.fromRGB(40, 130, 170)
	terrain.WaterReflectance = 0.6
	terrain.WaterTransparency = 0.55
	terrain.WaterWaveSize = 0.15
	terrain.WaterWaveSpeed = 8
	-- In Bloecken fuellen (FillBlock hat Groessenlimits)
	local chunk = 512
	local z = 280
	while z > minZ - 200 do
		local sizeZ = math.min(chunk, z - (minZ - 200))
		terrain:FillBlock(CFrame.new(0, -14, z - sizeZ / 2), Vector3.new(900, 20, sizeZ), Enum.Material.Water)
		z = z - sizeZ
	end
	if not terrain:FindFirstChildOfClass("Clouds") then
		local clouds = Instance.new("Clouds")
		clouds.Cover = 0.55
		clouds.Density = 0.6
		clouds.Color = Color3.fromRGB(255, 255, 255)
		clouds.Parent = terrain
	end
end

---------------------------------------------------------------------------
function MapBuilder.Build()
	local old = Workspace:FindFirstChild("Map")
	if old then
		old:Destroy()
	end
	root = Instance.new("Folder")
	root.Name = "Map"
	root.Parent = Workspace

	buildHub()
	buildPlots()
	buildTraining()
	buildWeaponShop()
	buildRobuxShop()

	Map.ArenaFolder = folder("Arenas")
	local gates = folder("Gates")
	Map.GateFolder = gates
	local z = HUB.minZ
	for i, def in ipairs(Config.Arenas) do
		z = buildArena(i, def, z, gates)
	end
	buildFinish(z)
	Map.Locations.Finish = CFrame.new(0, 4, z - CORRIDOR_LEN + 10)
	Map.KillY = -2
	buildTerrain(z - 120)

	Map.Root = root
	return Map
end

return MapBuilder
