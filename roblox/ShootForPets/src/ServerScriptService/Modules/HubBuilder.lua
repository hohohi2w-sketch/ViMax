--[[
	Baut den kompakten Startbereich:
	  - 6 Spieler-Basen nebeneinander (Gehege, Ausstellung, Trainingsmaschine,
	    Geldzaehler, Tier-Anzeige, Upgrade-Terminal)
	  - EINE lange Schusslinie an der Kante zur Schlucht mit der Strecke
	  - Marktstaende (Ball-Shop, Upgrades), Huegel rundherum, Weihnachtsdeko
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

local HUB = { minX = -155, maxX = 155, minZ = -126, maxZ = 100 }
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
-- Spieler-Basis (kompakt, 6 nebeneinander)
-- Lokales -Z zeigt Richtung Schusslinie. Breite 48, Tiefe 60.
---------------------------------------------------------------------------
local function buildPlot(parent, index, cf)
	local color = PLOT_COLORS[index]
	local m = Kit.model("Plot" .. index, parent)
	local function at(x, y, z)
		return cf * CFrame.new(x, y, z)
	end

	-- Gehege-Boden (heller)
	Kit.grass(m, V(44, 0.3, 34), at(0, 0.15, 11), rgb(140, 235, 90))

	-- bunter Zaun mit Tor vorne
	local rail = color
	local post = color:Lerp(rgb(255, 255, 255), 0.35)
	local function fence(x1, z1, x2, z2)
		local a, b = at(x1, 0, z1).Position, at(x2, 0, z2).Position
		local mid = (a + b) / 2
		local len = (b - a).Magnitude
		local look = CFrame.lookAt(mid, b)
		for _, h in ipairs({ 2, 3.8 }) do
			part(m, V(0.9, 0.9, len), look + V(0, h, 0), rail, M.Plastic)
		end
		local posts = math.max(1, math.floor(len / 5))
		for i = 0, posts do
			local p = a:Lerp(b, i / posts)
			local pp = part(m, V(1.3, 5, 1.3), CFrame.new(p + V(0, 2.5, 0)), post, M.Plastic)
			pp.TopSurface = Enum.SurfaceType.Studs
		end
	end
	fence(-22, -6, -22, 28)
	fence(22, -6, 22, 28)
	fence(-22, 28, 22, 28)
	fence(-22, -6, -5, -6)
	fence(5, -6, 22, -6)
	local penArea = part(m, V(36, 1, 18), at(0, 1, 5), rgb(255, 255, 255), M.SmoothPlastic,
		{ Name = "PenArea", Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })

	-- Ausstellung: 3 Podeste hinten im Gehege
	local podiums = {}
	local podColors = { rgb(255, 205, 60), rgb(210, 215, 225), rgb(205, 130, 70) }
	for i, x in ipairs({ 0, -13, 13 }) do
		local h = i == 1 and 2.5 or 1.6
		cyl(m, h, 7, at(x, h / 2, 22).Position, rgb(245, 245, 250), M.Marble)
		cyl(m, 0.3, 7.4, at(x, h, 22).Position, podColors[i], M.Neon)
		podiums[i] = { pos = at(x, h, 22).Position, rank = i }
	end

	-- Geld + Besitzer ueber dem Gehege-Tor (wie eine Anzeigetafel)
	for _, x in ipairs({ -6, 6 }) do
		part(m, V(1, 13, 1), at(x, 6.5, -6), post, M.Plastic)
	end
	local moneyBoard = part(m, V(16, 5, 0.6), at(0, 11, -6), rgb(20, 22, 30), M.SmoothPlastic)
	local moneyLabel = Kit.surfaceText(moneyBoard, Enum.NormalId.Front, "💰 0\n+0/s", rgb(255, 220, 80))
	local ownerBoard = part(m, V(16, 2.6, 0.6), at(0, 14.8, -6), color, M.Neon)
	local ownerLabel = Kit.surfaceText(ownerBoard, Enum.NormalId.Front, "Freie Base", rgb(255, 255, 255))

	-- Anzeige der ausgeruesteten Tiere (hinten am Zaun, gut sichtbar)
	local equipBoard = part(m, V(26, 13, 0.6), at(0, 13, 29), rgb(20, 22, 30), M.SmoothPlastic)
	for _, x in ipairs({ -12, 12 }) do
		part(m, V(1, 13, 1), at(x, 6.5, 29.5), post, M.Plastic)
	end
	local equipLabel = Kit.surfaceText(equipBoard, Enum.NormalId.Front, "Ausgerüstet:\n-", rgb(200, 230, 255), nil, Enum.Font.GothamBold)
	equipLabel.TextYAlignment = Enum.TextYAlignment.Top

	-- Trainingsmaschine + Upgrade-Terminal vor dem Gehege
	local machine = buildMachine(m, at(-13, 0, -18), color)
	part(m, V(5, 4, 3), at(14, 2, -18), rgb(40, 45, 60), M.Metal)
	local term = part(m, V(5, 3.2, 0.4), at(14, 5.2, -18.6) * CFrame.Angles(math.rad(-20), 0, 0), rgb(30, 160, 255), M.Neon)
	Kit.surfaceText(term, Enum.NormalId.Front, "⬆ UPGRADES", rgb(255, 255, 255))
	Kit.light(term, rgb(80, 180, 255), 12, 2)
	local upgradePrompt = Kit.prompt(term, "Upgrades öffnen", "Terminal", 10)

	return {
		index = index, color = color, model = m, cf = cf,
		penArea = penArea, podiums = podiums, machine = machine,
		moneyLabel = moneyLabel, ownerLabel = ownerLabel, equipLabel = equipLabel,
		upgradePrompt = upgradePrompt,
		spawn = at(0, 3, -24),
		owner = nil, displays = {},
	}
end

---------------------------------------------------------------------------
-- Marktstand (Ball-Shop / Upgrades)
---------------------------------------------------------------------------
local function stall(parent, pos, title, color, yaw)
	local f = Kit.model(title, parent)
	local cf = CFrame.new(pos) * CFrame.Angles(0, yaw or 0, 0)
	local function at(x, y, z)
		return cf * CFrame.new(x, y, z)
	end
	local wood = rgb(160, 110, 65)
	part(f, V(18, 1, 12), at(0, 0.5, 0), wood, M.WoodPlanks)
	part(f, V(16, 4, 3), at(0, 2.5, -3.5), wood, M.WoodPlanks)
	part(f, V(16.4, 0.4, 3.4), at(0, 4.7, -3.5), color, M.Plastic)
	for _, x in ipairs({ -8, 8 }) do
		for _, z in ipairs({ -5, 5 }) do
			part(f, V(0.9, 10, 0.9), at(x, 5, z), wood, M.Wood)
		end
	end
	-- gestreiftes Dach
	for i = 0, 7 do
		part(f, V(2.5, 0.6, 13), at(-8.75 + i * 2.5, 10.4, 0) * CFrame.Angles(math.rad(-12), 0, 0), (i % 2 == 0) and rgb(255, 255, 255) or color, M.Plastic)
	end
	local sign = part(f, V(14, 2.6, 0.5), at(0, 12.6, -6), rgb(30, 30, 40), M.SmoothPlastic)
	Kit.surfaceText(sign, Enum.NormalId.Front, title, color)
	Kit.surfaceText(sign, Enum.NormalId.Back, title, color)
	local counter = part(f, V(2, 2, 2), at(0, 6, -3.5), rgb(255, 255, 255), M.Neon, { Transparency = 1, CanCollide = false })
	return f, at, Kit.prompt(counter, "Öffnen", title, 12)
end

---------------------------------------------------------------------------
function HubBuilder.Build(root, map)
	local hub = Kit.folder("Hub", root)
	local L = Config.Layout
	local St = Config.Style
	local WY = L.WorldY
	local sizeX, sizeZ = HUB.maxX - HUB.minX, HUB.maxZ - HUB.minZ
	local cx, cz = (HUB.minX + HUB.maxX) / 2, (HUB.minZ + HUB.maxZ) / 2

	-- Boden: Karo mit Noppen + Erdsockel (sichtbar als Kante zur Schlucht)
	Kit.checker(hub, cx, cz, sizeX, sizeZ, 14, St.GrassA, St.GrassB, 0, "HubFloor")
	part(hub, V(sizeX, 40, sizeZ), CFrame.new(cx, -24, cz), St.Dirt, M.Plastic)
	-- Grastropfen an der Kante zur Strecke
	local drng = Random.new(3)
	for x = HUB.minX + 3, HUB.maxX - 3, 6 do
		local dh = 1.5 + drng:NextNumber() * 3
		part(hub, V(3.5, dh, 1.2), CFrame.new(x, -dh / 2, HUB.minZ - 0.4), (x % 12 < 6) and St.GrassA or St.GrassB, M.Plastic,
			{ CanCollide = false, CanQuery = false, CastShadow = false })
	end

	-- Die eine lange Schusslinie an der Kante
	local lineZ = L.TeeZ
	local line = Kit.grass(hub, V(sizeX - 8, 0.5, 4), CFrame.new(cx, 0.25, lineZ - 1), rgb(255, 140, 40))
	line.Name = "ShootLine"
	Kit.grass(hub, V(sizeX - 8, 0.52, 1.2), CFrame.new(cx, 0.26, lineZ + 1.4), rgb(255, 215, 80))
	for x = HUB.minX + 30, HUB.maxX - 30, 60 do
		local t = part(hub, V(26, 0.55, 4), CFrame.new(x, 0.28, lineZ + 5), rgb(255, 255, 255), M.SmoothPlastic, { Transparency = 1, CanCollide = false })
		Kit.surfaceText(t, Enum.NormalId.Top, "⚽ SCHUSSLINIE", rgb(255, 255, 255))
	end
	map.ShootLine = { z = lineZ, minX = HUB.minX + 6, maxX = HUB.maxX - 6, depth = 7 }
	map.Locations.Shooting = CFrame.new(0, 4, lineZ + 4)

	-- Uebergang zur Strecke: Rampe in der Mitte, Seiten auf Huegelhoehe
	local corridorStart = L.FirstWorldZ + L.WorldGap
	local gapLen = HUB.minZ - corridorStart
	local gz = (HUB.minZ + corridorStart) / 2
	Kit.wedge(hub, V(28, -WY, gapLen), CFrame.new(0, WY / 2, gz), St.Path, M.Plastic)
	Kit.grass(hub, V(60, 1, gapLen), CFrame.new(0, WY - 0.5, gz), rgb(150, 150, 160))
	local half = L.WorldWidth / 2 + 2
	-- Bloecke auf Hubhoehe neben dem Weg (x0, x1, z0, z1)
	local blocks = {
		{ 30, HUB.maxX, HUB.minZ, corridorStart },
		{ 30, half, corridorStart, L.FirstWorldZ },
		{ half + 54, HUB.maxX, corridorStart, L.FirstWorldZ },
	}
	for _, s in ipairs({ -1, 1 }) do
		for _, b in ipairs(blocks) do
			local w, len = b[2] - b[1], b[3] - b[4]
			local mx, mz = s * (b[1] + w / 2), (b[3] + b[4]) / 2
			part(hub, V(w, -WY + 14, len), CFrame.new(mx, (WY - 14) / 2, mz), St.Dirt, M.Plastic)
			Kit.grass(hub, V(w, 1.4, len), CFrame.new(mx, 0.7, mz), St.TerraceA)
		end
	end

	-- Spawn mitten im Startbereich
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = V(14, 1, 14)
	spawn.CFrame = CFrame.new(0, 0.5, -40)
	spawn.Color = rgb(90, 200, 255)
	spawn.Material = M.Neon
	spawn.Transparency = 0.35
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = hub
	map.Locations.Spawn = CFrame.new(0, 4, -40)

	-- gelber Weg von den Basen zur Schusslinie
	Kit.grass(hub, V(8, 0.3, 140), CFrame.new(0, 0.12, -50), St.Path).CanCollide = false

	-- 6 Basen nebeneinander
	map.Plots = {}
	local plotsFolder = Kit.folder("Plots", root)
	for i = 1, 6 do
		local x = -125 + (i - 1) * 50
		map.Plots[i] = buildPlot(plotsFolder, i, CFrame.new(x, 0, 52))
	end

	-- Marktstaende an den Seiten
	local _, shopAt, shopPrompt = stall(hub, V(-118, 0, -78), "⚽ BALL-SHOP", rgb(255, 80, 80), 0)
	map.ShopPrompts = { shopPrompt }
	for i = 1, 3 do
		local b = Config.Balls[i * 3]
		if b then
			local model = BallModels.Build(b, 1.2)
			model:PivotTo(shopAt(-5 + (i - 1) * 5, 6.4, -3.5))
			model.Parent = hub
			Kit.tag(model, "Spin", { SpinSpeed = 1 })
		end
	end
	map.Locations.Shop = CFrame.new(-118, 4, -92)
	local _, _, upPrompt = stall(hub, V(118, 0, -78), "⬆️ UPGRADES", rgb(80, 200, 120), 0)
	map.UpgradeStallPrompt = upPrompt

	-- Fang-Anzeigetafel
	local feedBoard = part(hub, V(26, 16, 1), CFrame.new(-118, 16, -55), rgb(15, 18, 28), M.SmoothPlastic)
	map.FeedLabel = Kit.surfaceText(feedBoard, Enum.NormalId.Front, "🏆 LETZTE FÄNGE\n-", rgb(255, 255, 255), nil, Enum.Font.GothamBold)
	map.FeedLabel.TextYAlignment = Enum.TextYAlignment.Top
	for _, x in ipairs({ -128, -108 }) do
		part(hub, V(1.4, 9, 1.4), CFrame.new(x, 4.5, -55), rgb(60, 60, 70), M.Metal)
	end

	-- Abgestufte Huegel rundherum (links, rechts, hinten)
	local tiers = { { 22, 12 }, { 22, 24 }, { 22, 36 } }
	local trng = Random.new(5)
	local allTops = {}
	local function bank(frame, length)
		table.insert(allTops, Decor.terraces(hub, frame, length, tiers, St.TerraceA, St.TerraceB, St.Dirt, trng))
	end
	local zFrom, zTo = L.FirstWorldZ, HUB.maxZ + 66
	bank(CFrame.new(HUB.minX, 0, (zFrom + zTo) / 2) * CFrame.Angles(0, math.pi, 0), zTo - zFrom)
	bank(CFrame.new(HUB.maxX, 0, (zFrom + zTo) / 2), zTo - zFrom)
	bank(CFrame.new(cx, 0, HUB.maxZ) * CFrame.Angles(0, -math.pi / 2, 0), sizeX)

	-- Weihnachten
	if Config.Christmas then
		local xr = Random.new(25)
		for _, tops in ipairs(allTops) do
			Decor.xmasOnTops(hub, tops, xr, 42, true, true)
			for z = -tops[3].length / 2 + 25, tops[3].length / 2 - 25, 60 do
				Decor.tree(hub, (tops[3].frame * CFrame.new(xr:NextNumber(-4, 4), 0, z)).Position, 1.3)
			end
		end
		Decor.xmasTree(hub, V(-40, 0, -40), 1.3, xr)
		Decor.xmasTree(hub, V(40, 0, -40), 1.3, xr)
		Decor.snowman(hub, V(-70, 0, -10), 1)
		Decor.snowman(hub, V(70, 0, -10), 1)
		for i = 1, 10 do
			Decor.present(hub, V(xr:NextNumber(-140, 140), 0, xr:NextNumber(-100, 15)), 1, xr)
		end
	end

	-- Unsichtbare Waende (vorne offen zur Strecke)
	Kit.barrier(hub, V(2, 80, sizeZ), CFrame.new(HUB.minX, 40, cz))
	Kit.barrier(hub, V(2, 80, sizeZ), CFrame.new(HUB.maxX, 40, cz))
	Kit.barrier(hub, V(sizeX, 80, 2), CFrame.new(cx, 40, HUB.maxZ))
end

return HubBuilder
