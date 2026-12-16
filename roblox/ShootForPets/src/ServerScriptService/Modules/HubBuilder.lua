--[[
	Baut den Startbereich:
	  - 6 Spieler-Basen (Gehege, Ausstellung, Trainingsmaschine, Geldzaehler,
	    Tier-Anzeige, Upgrade-Terminal)
	  - Stadion-Schusslinie mit 6 Abschusspunkten
	  - Ball-Shop (Pavillon), Brunnen, Spawn, Deko
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local BallModels = require(Shared:WaitForChild("BallModels"))
local Kit = require(script.Parent:WaitForChild("BuildKit"))
local Decor = require(script.Parent:WaitForChild("Decor"))

local HubBuilder = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local V = Vector3.new
local part, ball, cyl = Kit.part, Kit.ball, Kit.cyl

local HUB = { minX = -270, maxX = 270, minZ = -150, maxZ = 300 }
local PLOT_COLORS = {
	rgb(255, 90, 90), rgb(90, 180, 255), rgb(120, 230, 110),
	rgb(255, 200, 60), rgb(200, 110, 255), rgb(255, 140, 200),
}

---------------------------------------------------------------------------
-- Trainingsmaschine (Aussehen wird vom TrainingService je nach Level gesetzt)
---------------------------------------------------------------------------
local function buildMachine(parent, cf, accent)
	local m = Kit.model("TrainingMachine", parent)
	local function at(x, y, z)
		return cf * CFrame.new(x, y, z)
	end
	local body = rgb(150, 105, 65)
	part(m, V(11, 1, 11), at(0, 0.5, 0), body, M.Wood, { Name = "Body" })
	part(m, V(11.4, 0.3, 11.4), at(0, 0.15, 0), accent, M.Neon, { Name = "Accent" })
	part(m, V(2.4, 13, 2.4), at(0, 7.5, 4), body, M.Wood, { Name = "Body" })
	part(m, V(2.4, 1.6, 8.5), at(0, 13.6, 0.2), body, M.Wood, { Name = "Body" })
	part(m, V(0.3, 3.2, 0.3), at(0, 11.2, -2.4), rgb(60, 60, 65), M.Metal, { Name = "Spring" })
	local target = part(m, V(3.2, 3.2, 3.2), at(0, 8, -2.4), rgb(200, 40, 40), M.Fabric, { Name = "Target" })
	target.Shape = Enum.PartType.Ball
	target:SetAttribute("RestCF", target.CFrame)
	part(m, V(2.6, 2.6, 3), at(0, 8, 3.2), body, M.Metal, { Name = "Body" })
	local rod = part(m, V(0.7, 0.7, 2.6), at(0, 8, 2.8), rgb(180, 180, 190), M.Metal, { Name = "Rod" })
	rod:SetAttribute("RestCF", rod.CFrame)
	local glove = part(m, V(2.4, 2.4, 2.4), at(0, 8, 1.4), rgb(220, 30, 30), M.Fabric, { Name = "Glove" })
	glove.Shape = Enum.PartType.Ball
	glove:SetAttribute("RestCF", glove.CFrame)
	for _, side in ipairs({ -1, 1 }) do
		part(m, V(0.4, 13, 0.4), at(side * 1.4, 7.5, 2.75), accent, M.Neon, { Name = "Accent" })
	end
	local screen = part(m, V(8, 3.4, 0.5), at(0, 16.2, 0.2), rgb(20, 20, 30), M.SmoothPlastic, { Name = "Screen" })
	local label = Kit.surfaceText(screen, Enum.NormalId.Front, "Lv. 1", rgb(120, 255, 160))
	local lamp = ball(m, 1.2, (at(0, 18.4, 0.2)).Position, accent, M.Neon, { Name = "Accent" })
	Kit.light(lamp, accent, 16, 2)
	local train = Kit.prompt(m:FindFirstChild("Body"), "Trainieren", "Trainingsmaschine", 12)
	local upgrade = Kit.prompt(screen, "Verbessern", "Maschine", 14, Enum.KeyCode.F)
	upgrade.UIOffset = Vector2.new(0, 60)
	m.PrimaryPart = m:FindFirstChild("Body")
	return {
		model = m, label = label, trainPrompt = train, upgradePrompt = upgrade,
		standPos = at(0, 3, -7).Position, center = cf.Position,
	}
end

---------------------------------------------------------------------------
-- Spieler-Basis
---------------------------------------------------------------------------
local function buildPlot(parent, index, cf)
	local color = PLOT_COLORS[index]
	local m = Kit.model("Plot" .. index, parent)
	local function at(x, y, z)
		return cf * CFrame.new(x, y, z)
	end

	-- Boden + Rand
	part(m, V(100, 1, 110), at(0, -0.1, 0), rgb(70, 75, 90), M.Concrete)
	for _, s in ipairs({ -1, 1 }) do
		part(m, V(100, 0.4, 1), at(0, 0.5, s * 55), color, M.Neon)
		part(m, V(1, 0.4, 110), at(s * 50, 0.5, 0), color, M.Neon)
	end

	-- Gehege (Zaun mit Tor vorne)
	local penCF = at(0, 0, 18)
	Kit.grass(m, V(76, 0.3, 56), penCF * CFrame.new(0, 0.55, 0), rgb(140, 235, 90))
	local wood = rgb(140, 100, 60)
	local rail = color
	local post = color:Lerp(rgb(255, 255, 255), 0.35)
	local function fence(x1, z1, x2, z2)
		local a, b = penCF * CFrame.new(x1, 0, z1), penCF * CFrame.new(x2, 0, z2)
		local mid = (a.Position + b.Position) / 2
		local len = (b.Position - a.Position).Magnitude
		local look = CFrame.lookAt(mid, b.Position)
		for _, h in ipairs({ 2.2, 4 }) do
			part(m, V(0.8, 0.8, len), look + V(0, h, 0), rail, M.Plastic)
		end
		local posts = math.floor(len / 6)
		for i = 0, posts do
			local p = a.Position:Lerp(b.Position, i / math.max(1, posts))
			part(m, V(1.2, 5.2, 1.2), CFrame.new(p + V(0, 2.6, 0)), post, M.Plastic)
		end
	end
	fence(-38, -28, -38, 28)
	fence(38, -28, 38, 28)
	fence(-38, 28, 38, 28)
	fence(-38, -28, -6, -28)
	fence(6, -28, 38, -28)
	-- Torbogen des Geheges
	part(m, V(1, 9, 1), penCF * CFrame.new(-6, 4.5, -28), wood, M.Wood)
	part(m, V(1, 9, 1), penCF * CFrame.new(6, 4.5, -28), wood, M.Wood)
	local gateSign = part(m, V(14, 2.4, 0.6), penCF * CFrame.new(0, 9.5, -28), wood, M.WoodPlanks)
	Kit.surfaceText(gateSign, Enum.NormalId.Front, "🐾 GEHEGE", rgb(255, 240, 200))
	-- Wassernapf + Heu
	cyl(m, 0.8, 8, (penCF * CFrame.new(26, 0.8, 18)).Position, rgb(80, 160, 230), M.Glass, { Transparency = 0.3 })
	part(m, V(5, 3, 4), penCF * CFrame.new(-28, 2, 20), rgb(230, 200, 90), M.Grass)
	local penArea = part(m, V(68, 1, 48), penCF * CFrame.new(0, 1, 0), rgb(255, 255, 255), M.SmoothPlastic,
		{ Name = "PenArea", Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })

	-- Ausstellung: 3 Podeste fuer die wertvollsten Tiere
	local podiums = {}
	local podColors = { rgb(255, 205, 60), rgb(210, 215, 225), rgb(205, 130, 70) }
	for i, x in ipairs({ 0, -22, 22 }) do
		local h = i == 1 and 3 or 2
		local top = at(x, h, -20)
		cyl(m, h, 8, (at(x, h / 2, -20)).Position, rgb(245, 245, 250), M.Marble)
		cyl(m, 0.3, 8.4, (at(x, h, -20)).Position, podColors[i], M.Neon)
		local spot = part(m, V(0.5, 0.5, 0.5), at(x, h + 14, -20), rgb(255, 255, 255), M.Neon, { Transparency = 1, CanCollide = false })
		local sl = Instance.new("SpotLight")
		sl.Face = Enum.NormalId.Bottom
		sl.Angle = 50
		sl.Range = 22
		sl.Brightness = 3
		sl.Color = podColors[i]
		sl.Parent = spot
		podiums[i] = { pos = top.Position, rank = i }
	end
	local showSign = part(m, V(16, 2.4, 0.5), at(0, 1.2, -25.5), rgb(30, 30, 40), M.SmoothPlastic)
	Kit.surfaceText(showSign, Enum.NormalId.Front, "⭐ AUSSTELLUNG ⭐", rgb(255, 220, 90))

	-- Trainingsmaschine
	local machine = buildMachine(m, at(-32, 0, -36), color)

	-- Geldzaehler (gross, Richtung Allee)
	for _, x in ipairs({ 5, 23 }) do
		part(m, V(1, 14, 1), at(x, 7, -50), rgb(40, 40, 50), M.Metal)
	end
	local moneyBoard = part(m, V(20, 8, 0.8), at(14, 13, -50), rgb(20, 22, 30), M.SmoothPlastic)
	local moneyLabel = Kit.surfaceText(moneyBoard, Enum.NormalId.Front, "💰 0\n+0/s", rgb(255, 220, 80))
	Kit.surfaceText(moneyBoard, Enum.NormalId.Back, "💰", rgb(255, 220, 80))
	local ownerBoard = part(m, V(20, 3, 0.8), at(14, 18.6, -50), color, M.Neon)
	local ownerLabel = Kit.surfaceText(ownerBoard, Enum.NormalId.Front, "Freie Base", rgb(255, 255, 255), nil)

	-- Anzeige der ausgeruesteten Tiere
	part(m, V(1, 10, 1), at(30, 5, -46), rgb(40, 40, 50), M.Metal)
	part(m, V(1, 10, 1), at(44, 5, -46), rgb(40, 40, 50), M.Metal)
	local equipBoard = part(m, V(15, 13, 0.6), at(37, 11, -46), rgb(20, 22, 30), M.SmoothPlastic)
	local equipLabel = Kit.surfaceText(equipBoard, Enum.NormalId.Front, "Ausgerüstet:\n-", rgb(200, 230, 255), nil, Enum.Font.GothamBold)
	equipLabel.TextYAlignment = Enum.TextYAlignment.Top

	-- Upgrade-Terminal
	part(m, V(5, 4, 3), at(38, 2, -32), rgb(40, 45, 60), M.Metal)
	local term = part(m, V(5, 3.2, 0.4), at(38, 5.2, -32.6) * CFrame.Angles(math.rad(-20), 0, 0), rgb(30, 160, 255), M.Neon)
	Kit.surfaceText(term, Enum.NormalId.Front, "⬆ UPGRADES", rgb(255, 255, 255))
	Kit.light(term, rgb(80, 180, 255), 12, 2)
	local upgradePrompt = Kit.prompt(term, "Upgrades öffnen", "Terminal", 10)

	return {
		index = index, color = color, model = m, cf = cf,
		penArea = penArea, podiums = podiums, machine = machine,
		moneyLabel = moneyLabel, ownerLabel = ownerLabel, equipLabel = equipLabel,
		upgradePrompt = upgradePrompt,
		spawn = at(0, 3, -44) * CFrame.Angles(0, math.pi, 0),
		owner = nil, displays = {},
	}
end

---------------------------------------------------------------------------
-- Schusslinie (Stadion)
---------------------------------------------------------------------------
local function buildStadium(parent, map)
	local f = Kit.folder("Stadium", parent)
	local teeZ = Config.Layout.TeeZ
	-- Rasen mit Streifen
	for i = 0, 10 do
		Kit.grass(f, V(22, 0.3, 58), CFrame.new(-110 + i * 22, 0.1, -121), (i % 2 == 0) and rgb(70, 195, 45) or rgb(100, 220, 60))
	end
	-- Schusslinie
	part(f, V(230, 0.32, 1.2), CFrame.new(0, 0.12, teeZ), rgb(255, 255, 255), M.SmoothPlastic)
	local lineSign = part(f, V(40, 0.33, 4), CFrame.new(0, 0.13, teeZ + 5), rgb(255, 255, 255), M.SmoothPlastic, { Transparency = 1 })
	local sg = Kit.surfaceText(lineSign, Enum.NormalId.Top, "SCHUSSLINIE", rgb(255, 255, 255))
	sg.Parent.Face = Enum.NormalId.Top

	map.Tees = {}
	for i = 1, 6 do
		local x = -75 + (i - 1) * 30
		local pos = V(x, 0, teeZ)
		cyl(f, 0.3, 9, pos + V(0, 0.2, 0), rgb(255, 255, 255), M.Neon, { Transparency = 0.4 })
		local pad = cyl(f, 0.4, 7, pos + V(0, 0.3, 0), rgb(40, 140, 60), M.Grass)
		pad.Name = "Tee" .. i
		local disp = BallModels.Build(Config.Balls[1], Config.Layout.BallRadius)
		disp:PivotTo(CFrame.new(pos + V(0, Config.Layout.BallRadius + 0.5, 0)))
		disp.Name = "TeeBall"
		disp.Parent = f
		local trail = disp:FindFirstChildWhichIsA("Trail", true)
		if trail then
			trail.Enabled = false
		end
		local num = part(f, V(4, 2, 0.4), CFrame.new(pos + V(0, 1, 6)), rgb(30, 30, 40), M.SmoothPlastic)
		Kit.surfaceText(num, Enum.NormalId.Back, "⚽ " .. i, rgb(255, 255, 255))
		local pr = Kit.prompt(pad, "Schießen", "Abschusspunkt " .. i, 9)
		map.Tees[i] = { index = i, pos = pos, prompt = pr, ball = disp }
	end

	-- Flutlicht-Masten
	for _, x in ipairs({ -118, 118 }) do
		for _, z in ipairs({ -146, -96 }) do
			cyl(f, 34, 1.6, V(x, 17, z), rgb(80, 85, 95), M.Metal)
			local bank = part(f, V(8, 4, 1.2), CFrame.new(V(x, 35, z)) * CFrame.Angles(math.rad(-30), x > 0 and math.rad(-35) or math.rad(35), 0),
				rgb(255, 255, 240), M.Neon)
			local sl = Instance.new("SpotLight")
			sl.Face = Enum.NormalId.Front
			sl.Range = 60
			sl.Angle = 70
			sl.Brightness = 2.5
			sl.Shadows = true
			sl.Parent = bank
		end
	end

	-- Titelbogen ueber dem Weg in die Welten
	for _, x in ipairs({ -34, 34 }) do
		part(f, V(6, 30, 6), CFrame.new(x, 15, -150), rgb(250, 250, 255), M.Marble)
		local orb = ball(f, 6, V(x, 33, -150), rgb(255, 220, 80), M.Neon)
		Kit.light(orb, rgb(255, 220, 120), 40, 3, true)
	end
	local arch = part(f, V(74, 9, 3), CFrame.new(0, 26, -150), rgb(25, 30, 60), M.SmoothPlastic)
	Kit.surfaceText(arch, Enum.NormalId.Back, "⚽ SHOOT FOR PETS ⚽", rgb(255, 220, 80))
	Kit.surfaceText(arch, Enum.NormalId.Front, "⚽ SHOOT FOR PETS ⚽", rgb(255, 220, 80))

	-- Fang-Anzeigetafel
	local feedBoard = part(f, V(1, 20, 34), CFrame.new(128, 14, -122), rgb(15, 18, 28), M.SmoothPlastic)
	map.FeedLabel = Kit.surfaceText(feedBoard, Enum.NormalId.Left, "🏆 LETZTE FÄNGE\n-", rgb(255, 255, 255), nil, Enum.Font.GothamBold)
	map.FeedLabel.TextYAlignment = Enum.TextYAlignment.Top
	cyl(f, 8, 1.4, V(128, 4, -112), rgb(60, 60, 70), M.Metal)
	cyl(f, 8, 1.4, V(128, 4, -132), rgb(60, 60, 70), M.Metal)

	map.Locations.Shooting = CFrame.new(0, 4, -100) * CFrame.Angles(0, 0, 0)
end

---------------------------------------------------------------------------
-- Ball-Shop
---------------------------------------------------------------------------
local function buildShop(parent, map)
	local f = Kit.folder("BallShop", parent)
	local c = V(0, 0, 140)
	cyl(f, 1, 64, c + V(0, 0.4, 0), rgb(245, 240, 250), M.Marble)
	cyl(f, 1.05, 60, c + V(0, 0.45, 0), rgb(60, 40, 110), M.Fabric)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		cyl(f, 20, 2.4, c + V(math.cos(a) * 30, 10.5, math.sin(a) * 30), rgb(255, 255, 255), M.Marble)
	end
	cyl(f, 2, 66, c + V(0, 21.5, 0), rgb(70, 40, 130), M.SmoothPlastic)
	cyl(f, 0.6, 67, c + V(0, 20.4, 0), rgb(255, 210, 60), M.Neon)
	local dome = ball(f, 30, c + V(0, 24, 0), rgb(120, 80, 220), M.Glass, { Transparency = 0.2 })
	Kit.light(dome, rgb(200, 160, 255), 50, 2, true)
	local topper = ball(f, 6, c + V(0, 41, 0), rgb(255, 255, 255), M.Neon)
	Kit.tag(topper, "Bob", { BobHeight = 1.5, BobSpeed = 1 })
	local sign = part(f, V(34, 6, 1), CFrame.new(c + V(0, 27, -33)), rgb(30, 20, 60), M.SmoothPlastic)
	Kit.surfaceText(sign, Enum.NormalId.Front, "⚽ BALL-SHOP ⚽", rgb(255, 220, 80))
	Kit.surfaceText(sign, Enum.NormalId.Back, "⚽ BALL-SHOP ⚽", rgb(255, 220, 80))

	-- Theke
	cyl(f, 4, 12, c + V(0, 2.5, 0), rgb(40, 30, 70), M.SmoothPlastic)
	cyl(f, 0.4, 12.6, c + V(0, 4.6, 0), rgb(255, 210, 60), M.Neon)
	local counter = part(f, V(2, 2, 2), CFrame.new(c + V(0, 6, 0)), rgb(255, 255, 255), M.Neon, { Transparency = 1, CanCollide = false })
	map.ShopPrompts = { Kit.prompt(counter, "Ball-Shop öffnen", "Theke", 14) }

	-- Ball-Vitrinen im Kreis
	local list = {}
	for _, b in ipairs(Config.Balls) do
		table.insert(list, b)
	end
	for i, b in ipairs(list) do
		local a = (i - 1) / #list * math.pi * 2
		local pos = c + V(math.cos(a) * 22, 0, math.sin(a) * 22)
		local ped = cyl(f, 4, 5, pos + V(0, 2.5, 0), rgb(250, 250, 255), M.Marble)
		cyl(f, 0.3, 5.4, pos + V(0, 4.6, 0), b.trail, M.Neon)
		local model = BallModels.Build(b, 1.6)
		model:PivotTo(CFrame.new(pos + V(0, 7, 0)))
		model.Parent = f
		Kit.tag(model, "Spin", { SpinSpeed = 1 })
		Kit.tag(model, "Bob", { BobHeight = 0.6, BobSpeed = 1.2 })
		local price = b.premium and "💎 Robux" or (b.cost == 0 and "Gratis" or ("💰 " .. require(Shared:WaitForChild("Util")).Format(b.cost)))
		Kit.billboard(ped, b.name .. "\n⚡x" .. b.power .. "  🍀x" .. b.luck .. "\n" .. price, b.trail, 7.5, 190, 70, 45)
		table.insert(map.ShopPrompts, Kit.prompt(ped, "Ansehen", b.name, 8))
	end
	map.Locations.Shop = CFrame.new(c + V(0, 4, -40))
end

---------------------------------------------------------------------------
function HubBuilder.Build(root, map)
	local hub = Kit.folder("Hub", root)
	local sizeX, sizeZ = HUB.maxX - HUB.minX, HUB.maxZ - HUB.minZ
	local cx, cz = (HUB.minX + HUB.maxX) / 2, (HUB.minZ + HUB.maxZ) / 2
	Kit.checker(hub, cx, cz, sizeX, sizeZ, 18, Config.Style.GrassA, Config.Style.GrassB, 0, "HubFloor")
	part(hub, V(sizeX + 4, 12, sizeZ + 4), CFrame.new(cx, -10, cz), rgb(120, 100, 80), M.Rock)

	-- Wege
	local path = rgb(250, 240, 215)
	Kit.grass(hub, V(30, 0.3, sizeZ), CFrame.new(0, 0.1, cz), path).CanCollide = false
	Kit.grass(hub, V(4, 0.32, sizeZ), CFrame.new(0, 0.12, cz), Config.Style.Path).CanCollide = false
	for _, z in ipairs({ 210, 90, -30 }) do
		Kit.grass(hub, V(sizeX - 40, 0.3, 14), CFrame.new(0, 0.11, z), path).CanCollide = false
	end

	-- Spawn
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = V(18, 1, 18)
	spawn.CFrame = CFrame.new(0, 0.5, 255)
	spawn.Color = rgb(90, 200, 255)
	spawn.Material = M.Neon
	spawn.Transparency = 0.35
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = hub
	map.Locations.Spawn = CFrame.new(0, 4, 255)

	-- Brunnen
	local fz = 40
	cyl(hub, 2, 26, V(0, 1, fz), rgb(215, 215, 220), M.Marble)
	cyl(hub, 1.2, 23, V(0, 1.5, fz), rgb(60, 150, 230), M.Glass, { Transparency = 0.3, Reflectance = 0.2 })
	cyl(hub, 8, 3, V(0, 5, fz), rgb(230, 230, 235), M.Marble)
	local top = ball(hub, 3, V(0, 10, fz), rgb(255, 255, 255), M.Marble)
	local fountainBall = BallModels.Build(Config.Balls[1], 2.5)
	fountainBall:PivotTo(CFrame.new(0, 13.5, fz))
	fountainBall.Parent = hub
	Kit.tag(fountainBall, "Spin", { SpinSpeed = 0.8 })
	Kit.emitter(top, { color = rgb(170, 220, 255), rate = 70, life = 1, speed = 14, size = 0.6, spread = Vector2.new(20, 20),
		acceleration = V(0, -30, 0), lightEmission = 0.3, transparency = 0.3 })

	-- Plots
	map.Plots = {}
	local plotsFolder = Kit.folder("Plots", root)
	local slots = {
		{ -195, 210, -90 }, { 195, 210, 90 }, { -195, 90, -90 },
		{ 195, 90, 90 }, { -195, -30, -90 }, { 195, -30, 90 },
	}
	for i, s in ipairs(slots) do
		local cf = CFrame.new(s[1], 0, s[2]) * CFrame.Angles(0, math.rad(s[3]), 0)
		map.Plots[i] = buildPlot(plotsFolder, i, cf)
	end

	buildStadium(hub, map)
	buildShop(hub, map)

	-- Deko
	local rng = Random.new(11)
	for i = 1, 14 do
		Decor.tree(hub, V(-250 + i * 34, 0, 292), 1 + rng:NextNumber() * 0.4)
	end
	for _, z in ipairs({ -80, -20, 30, 80, 170, 230 }) do
		Decor.lamp(hub, V(-19, 0, z), nil, true)
		Decor.lamp(hub, V(19, 0, z), nil, true)
		Decor.flowers(hub, V(-60, 0, z + 10), rng)
		Decor.flowers(hub, V(60, 0, z + 10), rng)
		Decor.bush(hub, V(-95, 0, z), 1)
		Decor.bush(hub, V(95, 0, z), 1)
	end

	-- Raender: abgestufte Huegel rundherum + unsichtbare Waende (Luecke fuer den Weg in die Welten)
	local St = Config.Style
	local tiers = { { 24, 12 }, { 24, 24 }, { 24, 36 } }
	local trng = Random.new(5)
	local allTops = {}
	local function bank(frame, length)
		local tops = Decor.terraces(hub, frame, length, tiers, St.TerraceA, St.TerraceB, St.Dirt, trng)
		table.insert(allTops, tops)
	end
	local sideLenZ = (HUB.maxZ + 72) - (HUB.minZ - 72)
	local sideCz = ((HUB.maxZ + 72) + (HUB.minZ - 72)) / 2
	bank(CFrame.new(HUB.minX, 0, sideCz) * CFrame.Angles(0, math.pi, 0), sideLenZ)
	bank(CFrame.new(HUB.maxX, 0, sideCz), sideLenZ)
	bank(CFrame.new(cx, 0, HUB.maxZ) * CFrame.Angles(0, -math.pi / 2, 0), sizeX)
	-- vorne: neben dem Weg in die Welten
	local worldEdge = Config.Layout.WorldWidth / 2 + 2 + 54
	for _, sgn in ipairs({ -1, 1 }) do
		local x0, x1 = worldEdge, HUB.maxX
		bank(CFrame.new(sgn * (x0 + x1) / 2, 0, HUB.minZ) * CFrame.Angles(0, math.pi / 2, 0), x1 - x0)
		local y0, y1 = 30, Config.Layout.WorldWidth / 2 + 2
		Decor.terraces(hub, CFrame.new(sgn * (y0 + y1) / 2, 0, HUB.minZ) * CFrame.Angles(0, math.pi / 2, 0), y1 - y0, { { 40, 12 } }, St.TerraceA, St.TerraceB, St.Dirt, trng)
	end
	if Config.Christmas then
		local xr = Random.new(25)
		for _, tops in ipairs(allTops) do
			Decor.xmasOnTops(hub, tops, xr, 50, true, true)
			-- normale Baeume zwischen den Tannen
			for z = -tops[3].length / 2 + 30, tops[3].length / 2 - 30, 70 do
				Decor.tree(hub, (tops[3].frame * CFrame.new(xr:NextNumber(-5, 5), 0, z)).Position, 1.3)
			end
		end
		-- Grosse Weihnachtsbaeume am Spawn + Geschenke
		Decor.xmasTree(hub, V(-45, 0, 250), 1.6, xr)
		Decor.xmasTree(hub, V(45, 0, 250), 1.6, xr)
		for i = 1, 16 do
			local a = i / 16 * math.pi * 2
			Decor.present(hub, V(math.cos(a) * 38, 0, 140 + math.sin(a) * 38), 0.9, xr)
		end
		Decor.snowman(hub, V(-30, 0, 60), 1.2)
		Decor.snowman(hub, V(30, 0, 60), 1.2)
	end
	local gap = 60
	local sideLen = (sizeX - gap) / 2
	for _, sgn in ipairs({ -1, 1 }) do
		Kit.barrier(hub, V(sideLen, 80, 2), CFrame.new(sgn * (gap / 2 + sideLen / 2), 40, HUB.minZ))
	end
	Kit.barrier(hub, V(2, 80, sizeZ), CFrame.new(HUB.minX, 40, cz))
	Kit.barrier(hub, V(2, 80, sizeZ), CFrame.new(HUB.maxX, 40, cz))
	Kit.barrier(hub, V(sizeX, 80, 2), CFrame.new(cx, 40, HUB.maxZ))
end

return HubBuilder
