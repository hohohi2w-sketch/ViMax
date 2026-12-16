--[[
	Baut die 10 Welten hintereinander entlang der Strecke (-Z):
	Boden, Wege, Tunnel, Waende, Tore, Eingangsbogen, Deko, Wahrzeichen,
	Umgebungs-Partikel, Lampen. Liefert Spawn-/Weg-Daten fuer den AnimalService.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Util = require(Shared:WaitForChild("Util"))
local Kit = require(script.Parent:WaitForChild("BuildKit"))
local Decor = require(script.Parent:WaitForChild("Decor"))

local BiomeBuilder = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local V = Vector3.new
local part, ball, cyl = Kit.part, Kit.ball, Kit.cyl

local L = Config.Layout
local HALF = L.WorldWidth / 2
local LANES = { -45, 0, 45 }
local CORRIDOR_W = 60
local TIERS = { { 18, 14 }, { 18, 22 }, { 18, 30 } } -- Huegelstufen neben den Welten
local TERRACE_W = 54
local TOP_Y = 31.4

local function corridor(parent, zStart, length, accent)
	local cz = zStart - length / 2
	part(parent, V(CORRIDOR_W, 4, length), CFrame.new(0, -2, cz), rgb(150, 150, 160), M.Cobblestone)
	part(parent, V(10, 0.2, length), CFrame.new(0, 0.05, cz), accent, M.Neon, { Transparency = 0.55 })
	for _, s in ipairs({ -1, 1 }) do
		part(parent, V(2, 3, length), CFrame.new(s * (CORRIDOR_W / 2 - 1), 1.5, cz), rgb(110, 110, 120), M.Concrete)
		part(parent, V(2.1, 0.3, length), CFrame.new(s * (CORRIDOR_W / 2 - 1), 3.1, cz), accent, M.Neon)
		Kit.barrier(parent, V(2, 80, length), CFrame.new(s * (CORRIDOR_W / 2 - 1), 40, cz))
	end
end

local function tunnel(parent, side, z, wallColor, wallMat)
	-- Tunnel in der Seitenwand: dunkle Oeffnung mit Steinbogen
	local x = side * (HALF + 1)
	local mouth = V(side * (HALF - 3), 0, z)
	part(parent, V(10, 14, 16), CFrame.new(x + side * 5, 7, z), wallColor:Lerp(rgb(0, 0, 0), 0.25), wallMat)
	part(parent, V(9, 10, 11), CFrame.new(x + side * 4, 5, z), rgb(8, 8, 12), M.SmoothPlastic, { CanCollide = false })
	-- Bogen
	part(parent, V(3, 13, 2), CFrame.new(x, 6.5, z - 6.5), wallColor, wallMat)
	part(parent, V(3, 13, 2), CFrame.new(x, 6.5, z + 6.5), wallColor, wallMat)
	part(parent, V(3, 3, 15), CFrame.new(x, 12.5, z), wallColor, wallMat)
	local torch = ball(parent, 1.2, V(x - side * 1.6, 9, z - 7), rgb(255, 180, 80), M.Neon)
	Kit.light(torch, rgb(255, 170, 80), 14, 1.8)
	return { mouth = mouth, inside = V(side * (HALF + 8), 0, z), side = side, z = z }
end

local function ambientParticles(parent, world, zFront)
	local p = world.particles
	local anchor = part(parent, V(L.WorldWidth - 20, 1, L.WorldLength - 20),
		CFrame.new(0, p.rise < 0 and 40 or 2, zFront - L.WorldLength / 2), rgb(255, 255, 255), M.SmoothPlastic,
		{ Name = "AmbientParticles", Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
	Kit.emitter(anchor, {
		color = p.color, color2 = rgb(255, 255, 255), rate = p.rate * 3, life = 6, speed = p.speed,
		size = 0.5, spread = Vector2.new(40, 40),
		acceleration = V(p.speed * 0.3, p.rise, 0), direction = p.rise < 0 and Enum.NormalId.Bottom or Enum.NormalId.Top,
	})
end

local function buildWorld(root, k, world)
	local f = Kit.folder("World" .. k, root)
	local zFront = Config.WorldFrontZ(k)
	local zBack = zFront - L.WorldLength
	local cz = (zFront + zBack) / 2
	local accent = world.accent
	local grassA = world.floor:Lerp(rgb(255, 255, 255), 0.08)
	local grassB = world.floor:Lerp(rgb(0, 0, 0), 0.12)
	local dirt = world.wall:Lerp(rgb(0, 0, 0), 0.25)
	if world.deco == "meadow" then
		grassA, grassB, dirt = Config.Style.TerraceA, Config.Style.TerraceB, Config.Style.Dirt
	end

	f:SetAttribute("WorldIndex", k)
	f:SetAttribute("ZFront", zFront)
	f:SetAttribute("ZBack", zBack)

	-- Korridor + Tor davor
	local corridorStart = zFront + L.WorldGap
	corridor(f, corridorStart, L.WorldGap, accent)
	local gate
	if k > 1 then
		gate = part(root:FindFirstChild("Gates"), V(CORRIDOR_W - 4, 26, 1.2), CFrame.new(0, 13, corridorStart - L.WorldGap / 2), accent, M.ForceField,
			{ Name = "Gate" .. k, Transparency = 0.2 })
		gate:SetAttribute("World", k)
		local text = "🔒 " .. world.emoji .. " " .. world.name .. "\n💰 " .. Util.Format(world.unlockCost) .. "\n⚡ Kraft " .. Util.Format(world.powerReq)
		Kit.surfaceText(gate, Enum.NormalId.Front, text, rgb(255, 255, 255))
		Kit.surfaceText(gate, Enum.NormalId.Back, text, rgb(255, 255, 255))
		Kit.prompt(gate, "Freischalten", world.name, 16)
	end

	-- Boden + Unterbau
	Kit.checker(f, 0, cz, L.WorldWidth, L.WorldLength, 16, world.floor, world.floor:Lerp(rgb(255, 255, 255), 0.16), 0, "Floor")
	part(f, V(L.WorldWidth + 6, 14, L.WorldLength + 4), CFrame.new(0, -11, cz), world.wall:Lerp(rgb(0, 0, 0), 0.3), M.Rock)

	-- Wege: 3 Laengswege + Querwege zu den Tunneln
	for _, x in ipairs(LANES) do
		part(f, V(10, 0.2, L.WorldLength - 6), CFrame.new(x, 0.06, cz), world.path, world.pathMat, { CanCollide = false })
	end
	local tunnelZ = { zFront - 70, zFront - 250 }
	for _, z in ipairs(tunnelZ) do
		part(f, V(L.WorldWidth - 6, 0.2, 9), CFrame.new(0, 0.07, z), world.path, world.pathMat, { CanCollide = false })
	end

	-- Seitenwaende mit Tunneln
	local wallH = 14
	local tunnels = {}
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (HALF + 1)
		local segments = { { zFront, tunnelZ[1] + 7.5 }, { tunnelZ[1] - 7.5, tunnelZ[2] + 7.5 }, { tunnelZ[2] - 7.5, zBack } }
		for _, seg in ipairs(segments) do
			local len = seg[1] - seg[2]
			local mz = (seg[1] + seg[2]) / 2
			part(f, V(2, wallH, len), CFrame.new(x, wallH / 2, mz), dirt, M.Plastic)
		end
		Kit.barrier(f, V(2, 80, L.WorldLength), CFrame.new(x, 40 + wallH, cz))
		-- abgestufte Huegel neben der Strecke
		local frame = CFrame.new(side * (HALF + 2), 0, cz + L.WorldGap / 2) * (side < 0 and CFrame.Angles(0, math.pi, 0) or CFrame.new())
		local tops = Decor.terraces(f, frame, L.WorldLength + L.WorldGap, TIERS, grassA, grassB, dirt, Random.new(k * 31 + side))
		if Config.Christmas then
			Decor.xmasOnTops(f, tops, Random.new(k * 7 + side), 72, world.deco == "meadow" or world.deco == "ice", false)
		end
		for _, z in ipairs(tunnelZ) do
			table.insert(tunnels, tunnel(f, side, z, world.wall, world.wallMat))
			Kit.barrier(f, V(2, wallH, 13), CFrame.new(x, wallH / 2, z))
		end
	end
	-- Vorder- und Rueckwand (mit Luecke fuer den Weg)
	local sideW = (L.WorldWidth - CORRIDOR_W) / 2
	for _, zEdge in ipairs({ zFront, zBack }) do
		for _, s in ipairs({ -1, 1 }) do
			local x = s * (CORRIDOR_W / 2 + sideW / 2)
			part(f, V(sideW, wallH, 2), CFrame.new(x, wallH / 2, zEdge), world.wall, world.wallMat)
			part(f, V(sideW, 0.5, 2.2), CFrame.new(x, wallH + 0.25, zEdge), accent, M.Neon)
			Kit.barrier(f, V(sideW, 80, 2), CFrame.new(x, 40 + wallH, zEdge))
		end
	end

	-- Eingangsbogen
	for _, s in ipairs({ -1, 1 }) do
		part(f, V(4, 24, 4), CFrame.new(s * (CORRIDOR_W / 2 + 2), 12, zFront - 2), world.wall, world.wallMat)
		local orb = ball(f, 4, V(s * (CORRIDOR_W / 2 + 2), 26, zFront - 2), accent, M.Neon)
		Kit.light(orb, accent, 30, 2.5, true)
		Kit.tag(orb, "Bob", { BobHeight = 0.8, BobSpeed = 1 })
	end
	local beam = part(f, V(CORRIDOR_W + 8, 6, 2), CFrame.new(0, 21, zFront - 2), rgb(25, 25, 35), M.SmoothPlastic)
	local title = world.emoji .. " WELT " .. k .. " • " .. string.upper(world.name)
	Kit.surfaceText(beam, Enum.NormalId.Back, title, accent)
	Kit.surfaceText(beam, Enum.NormalId.Front, title, accent)

	-- Deko an den Raendern + zwischen den Wegen
	local rng = Random.new(k * 977)
	for i = 1, 34 do
		local side = (i % 2 == 0) and 1 or -1
		local x = side * (HALF - 8 - rng:NextNumber() * 18)
		local z = zFront - 12 - rng:NextNumber() * (L.WorldLength - 24)
		local nearTunnel = math.abs(z - tunnelZ[1]) < 12 or math.abs(z - tunnelZ[2]) < 12
		if not nearTunnel then
			Decor.place(f, world.deco, V(x, 0, z), rng, accent)
		end
	end
	for i = 1, 10 do
		local x = (i % 2 == 0) and rng:NextNumber(10, 34) or -rng:NextNumber(10, 34)
		local z = zFront - 20 - rng:NextNumber() * (L.WorldLength - 40)
		if math.abs(z - tunnelZ[1]) > 10 and math.abs(z - tunnelZ[2]) > 10 then
			if world.deco == "meadow" or world.deco == "jungle" then
				Decor.flowers(f, V(x, 0, z), rng)
			elseif world.deco == "space" then
				Decor.crater(f, V(x, 0, z), 0.6)
			elseif world.deco == "ocean" then
				Decor.coral(f, V(x, 0, z), 0.5, rng)
			elseif world.deco == "candy" then
				Decor.gumdrop(f, V(x, 0, z), 0.6, rng)
			elseif world.deco == "crystal" then
				Decor.mushroom(f, V(x, 0, z), 0.6, Color3.fromHSV(rng:NextNumber(), 0.5, 1))
			else
				Decor.rock(f, V(x, 0, z), 0.4, world.wall, rng, world.wallMat)
			end
		end
	end

	-- Lampen entlang der Wege
	for i = 0, 4 do
		local z = zFront - 30 - i * 65
		for _, x in ipairs({ -52, 52 }) do
			Decor.lamp(f, V(x, 0, z), accent:Lerp(rgb(255, 255, 255), 0.5), false)
		end
	end

	-- Wahrzeichen (seitlich, ausserhalb der Laufwege)
	local side = (k % 2 == 0) and 1 or -1
	local landmarkX = side * (HALF + 2 + TERRACE_W + 55)
	if world.deco == "eternity" then
		-- Endwelt: Portal am Ende der Strecke + schwebende Inseln
		Decor.landmark(f, world.deco, V(0, 0, zBack - 50), accent)
		part(f, V(110, 4, 90), CFrame.new(0, -2, zBack - 50), world.floor, world.floorMat)
		for i = 1, 8 do
			local a = i / 8 * math.pi * 2
			local p = V(math.cos(a) * 150, 50 + (i % 3) * 25, cz + math.sin(a) * 160)
			local island = part(f, V(30, 6, 30), CFrame.new(p), rgb(250, 245, 255), M.Marble, { CanCollide = false })
			part(f, V(26, 1, 26), CFrame.new(p + V(0, 3.4, 0)), rgb(140, 230, 160), M.Grass, { CanCollide = false })
			Kit.tag(island, "Bob", { BobHeight = 4, BobSpeed = 0.3 + i * 0.05 })
			local cone = ball(f, 18, p - V(0, 8, 0), rgb(200, 190, 230), M.Rock, { CanCollide = false })
			Kit.tag(cone, "Bob", { BobHeight = 4, BobSpeed = island:GetAttribute("BobSpeed") })
		end
		-- Leuchtende Ringe ueber der Strecke (aus Segmenten, damit man hindurchsieht)
		for i = 1, 6 do
			local ringModel = Kit.model("Ring" .. i, f)
			local center = CFrame.new(0, 30, zFront - 40 - i * 40)
			local radius = 70 + i * 4
			local color = Color3.fromHSV(i / 6, 0.45, 1)
			local hub = part(ringModel, V(1, 1, 1), center, color, M.Neon, { Transparency = 1, CanCollide = false, Name = "Center" })
			ringModel.PrimaryPart = hub
			for j = 0, 23 do
				local a = j / 24 * math.pi * 2
				part(ringModel, V(2, radius * 0.27, 2), center * CFrame.new(math.cos(a) * radius, math.sin(a) * radius, 0) * CFrame.Angles(0, 0, a),
					color, M.Neon, { Transparency = 0.25, CanCollide = false, CastShadow = false })
			end
			Kit.tag(ringModel, "Spin", { SpinSpeed = 0.15 * ((i % 2 == 0) and 1 or -1), SpinAxis = "Z" })
		end
		-- Polarlicht-Vorhaenge
		for i = 1, 10 do
			local curtain = part(f, V(40, 60, 0.5), CFrame.new(-180 + i * 36, 110, zBack - 120) * CFrame.Angles(0, (i % 2) * 0.3, 0),
				Color3.fromHSV(i / 10, 0.6, 1), M.Neon, { Transparency = 0.7, CanCollide = false, CastShadow = false })
			Kit.tag(curtain, "Aurora", { Hue = i / 10 })
		end
	else
		Decor.landmark(f, world.deco, V(landmarkX, TOP_Y, cz), accent)
		Kit.grass(f, V(110, 1.4, 140), CFrame.new(landmarkX, TOP_Y - 0.7, cz), grassA)
		part(f, V(110, TOP_Y + 12, 140), CFrame.new(landmarkX, (TOP_Y - 1.4 - 12) / 2, cz), dirt, M.Plastic)
	end

	ambientParticles(f, world, zFront)

	return {
		index = k, def = world, folder = f, gate = gate,
		zFront = zFront, zBack = zBack, cz = cz,
		minX = -HALF + 8, maxX = HALF - 8, minZ = zBack + 8, maxZ = zFront - 8,
		lanes = LANES, tunnels = tunnels, tunnelZ = tunnelZ,
		animalFolder = Kit.folder("Animals", f),
	}
end

function BiomeBuilder.Build(root, map)
	Kit.folder("Gates", root)
	map.Worlds = {}
	for k, world in ipairs(Config.Worlds) do
		local ok, result = pcall(buildWorld, root, k, world)
		if ok then
			-- ganze Welt in die Schlucht absenken
			local offset = V(0, L.WorldY, 0)
			for _, d in ipairs(result.folder:GetDescendants()) do
				if d:IsA("BasePart") then
					d.CFrame = d.CFrame + offset
				end
			end
			if result.gate then
				result.gate.CFrame = result.gate.CFrame + offset
			end
			result.floorY = L.WorldY
			map.Worlds[k] = result
		else
			warn("[ShootForPets] Welt " .. k .. " konnte nicht gebaut werden: " .. tostring(result))
		end
		map.Locations["World" .. k] = CFrame.new(0, 4 + L.WorldY, Config.WorldFrontZ(k) - 10)
		if k % 2 == 0 then
			task.wait() -- Server kurz atmen lassen
		end
	end
	-- Abschluss hinter der letzten Welt
	local lastBack = Config.WorldFrontZ(#Config.Worlds) - L.WorldLength
	Kit.barrier(root, V(L.WorldWidth, 120, 2), CFrame.new(0, 60, lastBack - 96))
end

return BiomeBuilder
