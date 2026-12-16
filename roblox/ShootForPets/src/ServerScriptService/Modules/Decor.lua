--[[
	Deko-Bibliothek fuer alle Biome + ein Wahrzeichen ("Ueberraschung") pro Welt.
	Client-Tags: Spin (dreht), Bob (schwebt), Sway (wiegt), Aurora (Farbwechsel).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(script.Parent:WaitForChild("BuildKit"))
local AnimalModels = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AnimalModels"))

local Decor = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local V = Vector3.new

local part, ball, cyl = Kit.part, Kit.ball, Kit.cyl

---------------------------------------------------------------------------
-- Einzelobjekte
---------------------------------------------------------------------------
function Decor.tree(p, pos, s, leaf, trunk)
	leaf = leaf or rgb(70, 160, 70)
	cyl(p, 8 * s, 1.6 * s, pos + V(0, 4 * s, 0), trunk or rgb(110, 75, 45), M.Wood)
	ball(p, 7 * s, pos + V(0, 9 * s, 0), leaf, M.Grass)
	ball(p, 5 * s, pos + V(1.8 * s, 11.5 * s, 0.8 * s), leaf:Lerp(rgb(255, 255, 160), 0.15), M.Grass)
	ball(p, 4.5 * s, pos + V(-1.6 * s, 11 * s, -1 * s), leaf:Lerp(rgb(0, 50, 0), 0.15), M.Grass)
end

function Decor.flowers(p, pos, rng)
	for _ = 1, 5 do
		local o = pos + V(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))
		part(p, V(0.15, 1.2, 0.15), CFrame.new(o + V(0, 0.6, 0)), rgb(60, 150, 60), M.Grass, { CanCollide = false })
		ball(p, 0.7, o + V(0, 1.3, 0), Color3.fromHSV(rng:NextNumber(), 0.6, 1), M.SmoothPlastic, { CanCollide = false })
	end
end

function Decor.bush(p, pos, s, color)
	color = color or rgb(60, 140, 60)
	ball(p, 4 * s, pos + V(0, 1.5 * s, 0), color, M.Grass)
	ball(p, 3 * s, pos + V(1.8 * s, 1.2 * s, 0.5 * s), color:Lerp(rgb(255, 255, 255), 0.08), M.Grass)
end

function Decor.rock(p, pos, s, color, rng, material)
	part(p, V(4, 3, 4) * s, CFrame.new(pos + V(0, 1 * s, 0)) * CFrame.Angles(rng:NextNumber(), rng:NextNumber() * 6, rng:NextNumber()), color or rgb(130, 130, 135), material or M.Rock)
end

function Decor.lamp(p, pos, color, shadows)
	cyl(p, 12, 0.7, pos + V(0, 6, 0), rgb(40, 40, 45), M.Metal)
	local bulb = ball(p, 1.8, pos + V(0, 12.6, 0), color or rgb(255, 235, 190), M.Neon)
	Kit.light(bulb, color or rgb(255, 225, 170), 28, 2, shadows)
	return bulb
end

function Decor.palm(p, pos, s)
	for i = 0, 5 do
		cyl(p, 2.2 * s, (1.6 - i * 0.1) * s, pos + V(i * 0.25 * s, (1.1 + i * 2) * s, 0), rgb(140, 100, 60), M.Wood)
	end
	local top = pos + V(1.5 * s, 12.5 * s, 0)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		part(p, V(1.6 * s, 0.3, 7 * s), CFrame.new(top) * CFrame.Angles(0, a, 0) * CFrame.new(0, -0.8 * s, -3 * s) * CFrame.Angles(-0.35, 0, 0),
			rgb(50, 160, 60), M.Grass)
	end
	ball(p, 1.2 * s, top + V(0.5, -1, 0.5), rgb(120, 80, 40), M.Wood)
end

function Decor.bigLeaf(p, pos, s, rng)
	for i = 1, 3 do
		part(p, V(3 * s, 0.2, 6 * s), CFrame.new(pos + V(0, 2 * s, 0)) * CFrame.Angles(0, i * 2.1 + rng:NextNumber(), 0) * CFrame.new(0, 0, -2.5 * s) * CFrame.Angles(0.5, 0, 0),
			rgb(40, 140 + i * 15, 60), M.Grass)
	end
end

function Decor.cactus(p, pos, s)
	local green = rgb(70, 140, 70)
	cyl(p, 9 * s, 1.8 * s, pos + V(0, 4.5 * s, 0), green, M.Grass)
	cyl(p, 3 * s, 1.2 * s, pos + V(1.6 * s, 5 * s, 0), green, M.Grass)
	part(p, V(1.2, 1.2, 2.5) * s, CFrame.new(pos + V(1 * s, 3.7 * s, 0)) * CFrame.Angles(0, math.rad(90), 0), green, M.Grass)
	ball(p, 1 * s, pos + V(0, 9.2 * s, 0), rgb(255, 120, 170), M.SmoothPlastic)
end

function Decor.dune(p, pos, s)
	local d = ball(p, 14 * s, pos + V(0, -4 * s, 0), rgb(225, 190, 120), M.Sand)
	d.Size = V(14, 14, 14) * s
end

function Decor.pine(p, pos, s, snow)
	cyl(p, 4 * s, 1.2 * s, pos + V(0, 2 * s, 0), rgb(90, 60, 40), M.Wood)
	for i = 0, 2 do
		local w = (7 - i * 2) * s
		Kit.wedge(p, V(w, 4 * s, w / 2), CFrame.new(pos + V(0, (5 + i * 3) * s, -w / 4)), rgb(40, 110, 70), M.Grass)
		Kit.wedge(p, V(w, 4 * s, w / 2), CFrame.new(pos + V(0, (5 + i * 3) * s, w / 4)) * CFrame.Angles(0, math.pi, 0), rgb(40, 110, 70), M.Grass)
		if snow then
			Kit.wedge(p, V(w * 0.7, 1.5 * s, w / 3), CFrame.new(pos + V(0, (6.4 + i * 3) * s, -w / 6)), rgb(250, 250, 255), M.Snow)
		end
	end
end

function Decor.iceSpike(p, pos, s, rng)
	local h = (6 + rng:NextNumber() * 9) * s
	part(p, V(2.5 * s, h, 2.5 * s), CFrame.new(pos + V(0, h / 2 - 0.5, 0)) * CFrame.Angles(rng:NextNumber() * 0.3, rng:NextNumber() * 6, rng:NextNumber() * 0.3),
		rgb(170, 220, 255), M.Ice, { Transparency = 0.15, Reflectance = 0.2 })
end

function Decor.lavaRock(p, pos, s, rng)
	part(p, V(5, 4, 5) * s, CFrame.new(pos + V(0, 1.5 * s, 0)) * CFrame.Angles(rng:NextNumber(), rng:NextNumber() * 6, rng:NextNumber()), rgb(45, 35, 35), M.Basalt)
	local glow = part(p, V(5.4 * s, 0.4, 0.6 * s), CFrame.new(pos + V(0, 2 * s, 0)) * CFrame.Angles(0, rng:NextNumber() * 6, 0.3), rgb(255, 110, 20), M.Neon)
	Kit.light(glow, rgb(255, 100, 20), 14, 2)
end

function Decor.coral(p, pos, s, rng)
	local c = Color3.fromHSV(rng:NextNumber(), 0.65, 1)
	for i = 1, 4 do
		local h = (2 + rng:NextNumber() * 4) * s
		local cf = CFrame.new(pos + V(rng:NextNumber(-1.5, 1.5) * s, h / 2, rng:NextNumber(-1.5, 1.5) * s)) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), 0, rng:NextNumber(-0.4, 0.4))
		Kit.cylCF(p, V(h, 0.8 * s, 0.8 * s), cf * CFrame.Angles(0, 0, math.rad(90)), c, M.SmoothPlastic)
		ball(p, 1.3 * s, (cf * CFrame.new(0, h / 2, 0)).Position, c:Lerp(rgb(255, 255, 255), 0.3), M.SmoothPlastic)
	end
end

function Decor.seaweed(p, pos, s, rng)
	for i = 1, 3 do
		local h = (6 + rng:NextNumber() * 6) * s
		local w = part(p, V(0.6 * s, h, 0.3), CFrame.new(pos + V(i - 2, h / 2, rng:NextNumber())), rgb(40, 150 + i * 20, 80), M.Grass, { CanCollide = false })
		Kit.tag(w, "Sway", { SwaySpeed = 1 + rng:NextNumber(), SwayAngle = 0.15 })
	end
end

function Decor.candyCane(p, pos, s)
	for i = 0, 6 do
		cyl(p, 1.2 * s, 1.2 * s, pos + V(0, (0.6 + i * 1.2) * s, 0), (i % 2 == 0) and rgb(255, 255, 255) or rgb(230, 40, 60), M.SmoothPlastic)
	end
	ball(p, 1.3 * s, pos + V(0, 8.6 * s, 0), rgb(230, 40, 60), M.SmoothPlastic)
end

function Decor.lollipop(p, pos, s, rng)
	cyl(p, 8 * s, 0.4 * s, pos + V(0, 4 * s, 0), rgb(255, 255, 255), M.SmoothPlastic)
	local disc = Kit.cylCF(p, V(0.8 * s, 5 * s, 5 * s), CFrame.new(pos + V(0, 9 * s, 0)) * CFrame.Angles(0, math.rad(90), 0),
		Color3.fromHSV(rng:NextNumber(), 0.6, 1), M.SmoothPlastic)
	Kit.tag(disc, "Spin", { SpinSpeed = 0.6, SpinAxis = "X" })
end

function Decor.gumdrop(p, pos, s, rng)
	local g = ball(p, 3 * s, pos + V(0, 0.8 * s, 0), Color3.fromHSV(rng:NextNumber(), 0.7, 1), M.Glass, { Transparency = 0.1 })
	g.Size = V(3, 3, 3) * s
end

function Decor.planet(p, pos, s, rng, accent)
	local d = (3 + rng:NextNumber() * 4) * s
	local pl = ball(p, d, pos + V(0, 12 + rng:NextNumber() * 10, 0), Color3.fromHSV(rng:NextNumber(), 0.6, 0.95), M.SmoothPlastic, { CanCollide = false })
	local r = Kit.cylCF(p, V(0.2, d * 1.8, d * 1.8), pl.CFrame * CFrame.Angles(0.3, 0, math.rad(90) + 0.3), accent, M.Neon, { Transparency = 0.35, CanCollide = false })
	Kit.tag(pl, "Bob", { BobHeight = 2, BobSpeed = 0.5 + rng:NextNumber() })
	Kit.tag(r, "Bob", { BobHeight = 2, BobSpeed = pl:GetAttribute("BobSpeed") })
	Kit.light(pl, accent, 18, 1.5)
end

function Decor.crater(p, pos, s)
	Kit.cyl(p, 0.6, 10 * s, pos + V(0, 0.1, 0), rgb(70, 70, 90), M.Slate)
	Kit.cyl(p, 0.7, 7 * s, pos + V(0, 0.15, 0), rgb(35, 35, 50), M.Slate)
end

function Decor.crystal(p, pos, s, rng, color)
	for i = 1, 3 do
		local h = (5 + rng:NextNumber() * 8) * s
		local c = part(p, V(1.6 * s, h, 1.6 * s),
			CFrame.new(pos + V((i - 2) * 1.2 * s, h / 2 - 0.3, rng:NextNumber() * 1.5)) * CFrame.Angles(0, rng:NextNumber() * 6, (i - 2) * 0.35),
			color, M.Glass, { Transparency = 0.15 })
		if i == 2 then
			Kit.light(c, color, 16, 2.5)
		end
	end
end

function Decor.mushroom(p, pos, s, color)
	cyl(p, 3 * s, 0.8 * s, pos + V(0, 1.5 * s, 0), rgb(240, 240, 220), M.SmoothPlastic)
	local cap = cyl(p, 1.2 * s, 4 * s, pos + V(0, 3.2 * s, 0), color, M.Neon)
	ball(p, 3 * s, pos + V(0, 3.4 * s, 0), color:Lerp(rgb(255, 255, 255), 0.2), M.Neon)
	Kit.light(cap, color, 12, 1.5)
end

function Decor.cloud(p, pos, s)
	for i = 1, 4 do
		ball(p, (4 + i) * s, pos + V((i - 2.5) * 3 * s, math.sin(i) * s, 0), rgb(255, 255, 255), M.SmoothPlastic, { CanCollide = false, Transparency = 0.05 })
	end
end

function Decor.pillar(p, pos, s, color, accent)
	cyl(p, 1.5, 5 * s, pos + V(0, 0.75, 0), color, M.Marble)
	cyl(p, 14 * s, 3.4 * s, pos + V(0, 7 * s + 1.5, 0), color, M.Marble)
	cyl(p, 1.5, 5 * s, pos + V(0, 14 * s + 2.2, 0), color, M.Marble)
	local orb = ball(p, 2.4 * s, pos + V(0, 14 * s + 4.5, 0), accent, M.Neon)
	Kit.light(orb, accent, 20, 2)
	Kit.tag(orb, "Bob", { BobHeight = 1, BobSpeed = 1 })
end

---------------------------------------------------------------------------
-- Weihnachten
---------------------------------------------------------------------------
local XMAS_LIGHTS = { rgb(255, 60, 60), rgb(255, 220, 60), rgb(60, 160, 255), rgb(255, 120, 230), rgb(90, 255, 120), rgb(255, 150, 40) }

-- Tannenbaum aus Stufen mit Lichterkette und leuchtendem Stern
function Decor.xmasTree(p, pos, s, rng)
	cyl(p, 3 * s, 2 * s, pos + V(0, 1.5 * s, 0), rgb(120, 75, 40), M.Wood)
	local layers = 5
	for i = 0, layers - 1 do
		local d = (16 - i * 3) * s
		local y = (3 + i * 3) * s
		local layer = cyl(p, 2.6 * s, d, pos + V(0, y + 1.3 * s, 0), rgb(30, 150, 80):Lerp(rgb(60, 190, 100), i * 0.15), M.Plastic)
		layer.TopSurface = Enum.SurfaceType.Studs
		-- Schneerand
		cyl(p, 0.5 * s, d * 0.98, pos + V(0, y + 2.75 * s, 0), rgb(245, 250, 255), M.Snow)
		local count = math.max(3, 6 - i)
		for j = 0, count - 1 do
			local a = j / count * math.pi * 2 + i
			ball(p, 0.9 * s, pos + V(math.cos(a) * d / 2, y + 0.4 * s, math.sin(a) * d / 2), XMAS_LIGHTS[(j + i) % #XMAS_LIGHTS + 1], M.Neon,
				{ CanCollide = false, CastShadow = false })
		end
	end
	local star = part(p, V(2.4, 2.4, 0.6) * s, CFrame.new(pos + V(0, (4 + layers * 3) * s, 0)) * CFrame.Angles(0, 0, math.rad(45)), rgb(255, 225, 60), M.Neon, { CanCollide = false })
	part(p, V(2.4, 2.4, 0.6) * s, star.CFrame * CFrame.Angles(0, 0, math.rad(45)), rgb(255, 235, 120), M.Neon, { CanCollide = false })
	Kit.light(star, rgb(255, 220, 100), 22, 2.5)
	Kit.emitter(star, { color = rgb(255, 240, 150), rate = 4, life = 1.2, speed = 1, size = 0.6, spread = Vector2.new(180, 180) })
	-- Geschenke unter dem Baum
	if rng then
		for j = 1, 3 do
			local a = rng:NextNumber() * math.pi * 2
			Decor.present(p, pos + V(math.cos(a) * 7 * s, 0, math.sin(a) * 7 * s), s * (0.7 + rng:NextNumber() * 0.5), rng)
		end
	end
end

function Decor.present(p, pos, s, rng)
	local box = Color3.fromHSV(rng:NextNumber(), 0.7, 1)
	local ribbon = rng:NextNumber() < 0.5 and rgb(255, 255, 255) or rgb(255, 215, 60)
	local w = (2.5 + rng:NextNumber() * 1.5) * s
	local h = (2 + rng:NextNumber() * 1.5) * s
	local cf = CFrame.new(pos + V(0, h / 2, 0)) * CFrame.Angles(0, rng:NextNumber() * 6, 0)
	part(p, V(w, h, w), cf, box, M.Plastic)
	part(p, V(w + 0.1, h + 0.1, w * 0.22), cf, ribbon, M.SmoothPlastic, { CanCollide = false })
	part(p, V(w * 0.22, h + 0.1, w + 0.1), cf, ribbon, M.SmoothPlastic, { CanCollide = false })
	ball(p, w * 0.35, (cf * CFrame.new(0, h / 2 + w * 0.12, 0)).Position, ribbon, M.SmoothPlastic, { CanCollide = false })
end

function Decor.snowman(p, pos, s)
	local white = rgb(250, 252, 255)
	ball(p, 6 * s, pos + V(0, 2.8 * s, 0), white, M.Snow)
	ball(p, 4.4 * s, pos + V(0, 7 * s, 0), white, M.Snow)
	local head = ball(p, 3.2 * s, pos + V(0, 10.3 * s, 0), white, M.Snow)
	local _ = head
	for _, side in ipairs({ -1, 1 }) do
		ball(p, 0.45 * s, pos + V(0.6 * side * s, 10.8 * s, -1.45 * s), rgb(20, 20, 25), M.SmoothPlastic)
	end
	part(p, V(0.5, 0.5, 1.6) * s, CFrame.new(pos + V(0, 10.3 * s, -2.2 * s)), rgb(255, 140, 30), M.SmoothPlastic)
	for i = 0, 2 do
		ball(p, 0.4 * s, pos + V(0, (6.4 + i * 0.9) * s, -2.1 * s), rgb(20, 20, 25), M.SmoothPlastic)
	end
	cyl(p, 0.4 * s, 3.6 * s, pos + V(0, 11.9 * s, 0), rgb(25, 25, 30), M.SmoothPlastic)
	cyl(p, 2.2 * s, 2.4 * s, pos + V(0, 13.2 * s, 0), rgb(25, 25, 30), M.SmoothPlastic)
	cyl(p, 0.5 * s, 2.5 * s, pos + V(0, 12.4 * s, 0), rgb(220, 30, 40), M.SmoothPlastic)
	part(p, V(4.4, 0.8, 0.9) * s, CFrame.new(pos + V(0, 8.9 * s, 0)), rgb(220, 30, 40), M.Fabric)
end

-- Abgestufte Huegel (Erdwaende mit Gras oben + Grastropfen im Pixel-Look).
-- frame: CFrame an der inneren Kante (Mitte), lokales +X zeigt nach aussen, Z = Laengsrichtung.
-- tiers = { {Breite, Hoehe}, ... }. Gibt die Oberseiten zurueck (fuer Deko).
function Decor.terraces(p, frame, length, tiers, grassA, grassB, dirt, rng)
	local x = 0
	local tops = {}
	for i, t in ipairs(tiers) do
		local w, h = t[1], t[2]
		local grass = (i % 2 == 1) and grassA or grassB
		part(p, V(w, h + 14, length), frame * CFrame.new(x + w / 2, (h - 14) / 2, 0), dirt, M.Plastic)
		Kit.grass(p, V(w, 1.4, length), frame * CFrame.new(x + w / 2, h + 0.7, 0), grass)
		local step = i == 1 and 8 or 14
		for z = -length / 2 + step / 2, length / 2 - step / 2, step do
			local dh = 1.5 + rng:NextNumber() * 3
			part(p, V(1.2, dh, step * 0.55), frame * CFrame.new(x - 0.4, h - dh / 2 + 0.05, z), grass, M.Plastic,
				{ CanCollide = false, CanQuery = false, CastShadow = false })
		end
		table.insert(tops, { frame = frame * CFrame.new(x + w / 2, h + 1.4, 0), width = w, length = length })
		x = x + w
	end
	return tops
end

-- Weihnachtsdeko auf Huegel-Oberseiten
function Decor.xmasOnTops(p, tops, rng, spacing, snowmen, withPresents)
	for i, top in ipairs(tops) do
		if i == #tops then
			for z = -top.length / 2 + spacing / 2, top.length / 2 - spacing / 2, spacing do
				local pos = (top.frame * CFrame.new(rng:NextNumber(-2, 2), 0, z + rng:NextNumber(-5, 5))).Position
				Decor.xmasTree(p, pos, 0.8 + rng:NextNumber() * 0.4, withPresents and rng or nil)
			end
		elseif i == 2 and withPresents then
			for z = -top.length / 2 + spacing, top.length / 2 - spacing, spacing * 1.5 do
				Decor.present(p, (top.frame * CFrame.new(rng:NextNumber(-4, 4), 0, z)).Position, 1.2, rng)
			end
		elseif i == 1 and snowmen then
			for z = -top.length / 2 + spacing, top.length / 2 - spacing, spacing * 1.7 do
				Decor.snowman(p, (top.frame * CFrame.new(0, 0, z)).Position, 0.9)
			end
		end
	end
end

-- Deko passend zum Biom an Position "pos"
function Decor.place(p, theme, pos, rng, accent)
	local s = 0.8 + rng:NextNumber() * 0.6
	local r = rng:NextNumber()
	if theme == "meadow" then
		if r < 0.5 then
			Decor.tree(p, pos, s)
		elseif r < 0.75 then
			Decor.bush(p, pos, s)
		else
			Decor.flowers(p, pos, rng)
		end
	elseif theme == "jungle" then
		if r < 0.45 then
			Decor.palm(p, pos, s)
		elseif r < 0.75 then
			Decor.bigLeaf(p, pos, s, rng)
		else
			Decor.tree(p, pos, s * 1.2, rgb(30, 120, 50))
		end
	elseif theme == "desert" then
		if r < 0.5 then
			Decor.cactus(p, pos, s)
		elseif r < 0.8 then
			Decor.rock(p, pos, s, rgb(200, 150, 100), rng, M.Sandstone)
		else
			Decor.dune(p, pos, s)
		end
	elseif theme == "ice" then
		if r < 0.5 then
			Decor.pine(p, pos, s, true)
		else
			Decor.iceSpike(p, pos, s, rng)
		end
	elseif theme == "volcano" then
		Decor.lavaRock(p, pos, s, rng)
	elseif theme == "ocean" then
		if r < 0.55 then
			Decor.coral(p, pos, s, rng)
		else
			Decor.seaweed(p, pos, s, rng)
		end
	elseif theme == "candy" then
		if r < 0.4 then
			Decor.candyCane(p, pos, s)
		elseif r < 0.75 then
			Decor.lollipop(p, pos, s, rng)
		else
			Decor.gumdrop(p, pos, s, rng)
		end
	elseif theme == "space" then
		if r < 0.5 then
			Decor.planet(p, pos, s, rng, accent)
		else
			Decor.crater(p, pos, s)
		end
	elseif theme == "crystal" then
		if r < 0.65 then
			Decor.crystal(p, pos, s, rng, Color3.fromHSV(0.72 + rng:NextNumber() * 0.2, 0.5, 1))
		else
			Decor.mushroom(p, pos, s, Color3.fromHSV(0.5 + rng:NextNumber() * 0.4, 0.6, 1))
		end
	elseif theme == "eternity" then
		if r < 0.5 then
			Decor.pillar(p, pos, s, rgb(250, 248, 255), accent)
		else
			Decor.cloud(p, pos + V(0, 3, 0), s)
		end
	end
end

---------------------------------------------------------------------------
-- Wahrzeichen pro Welt
---------------------------------------------------------------------------
local function windmill(p, pos)
	cyl(p, 30, 10, pos + V(0, 15, 0), rgb(245, 240, 230), M.Plaster)
	local roof = Kit.wedge(p, V(12, 8, 6), CFrame.new(pos + V(0, 34, -3)), rgb(180, 60, 50), M.ClayRoofTiles)
	Kit.wedge(p, V(12, 8, 6), CFrame.new(pos + V(0, 34, 3)) * CFrame.Angles(0, math.pi, 0), rgb(180, 60, 50), M.ClayRoofTiles)
	local hubPart = ball(p, 3, pos + V(6, 26, 0), rgb(90, 60, 40), M.Wood)
	local blades = Kit.model("Blades", p)
	for i = 0, 3 do
		part(blades, V(0.6, 16, 3), CFrame.new(hubPart.Position + V(0.6, 0, 0)) * CFrame.Angles(i * math.pi / 2, 0, 0) * CFrame.new(0, 8, 0), rgb(240, 235, 220), M.Fabric)
	end
	part(blades, V(0.6, 1, 1), CFrame.new(hubPart.Position + V(0.6, 0, 0)), rgb(90, 60, 40), M.Wood, { Name = "Center" })
	blades.PrimaryPart = blades:FindFirstChild("Center")
	Kit.tag(blades, "Spin", { SpinSpeed = 0.8, SpinAxis = "X" })
	return roof
end

local function temple(p, pos)
	local stone = rgb(120, 130, 100)
	for i = 0, 4 do
		local w = 34 - i * 6
		part(p, V(w, 4, w), CFrame.new(pos + V(0, 2 + i * 4, 0)), stone:Lerp(rgb(60, 110, 60), i * 0.08), M.Cobblestone)
	end
	local gem = ball(p, 4, pos + V(0, 24, 0), rgb(90, 255, 150), M.Neon)
	Kit.light(gem, rgb(90, 255, 150), 40, 3)
	Kit.tag(gem, "Bob", { BobHeight = 1.5, BobSpeed = 1 })
	for i = 1, 6 do
		part(p, V(0.5, 10, 0.5), CFrame.new(pos + V(-17 + i * 5, 12, -17.2)), rgb(40, 120, 40), M.Grass, { CanCollide = false })
	end
end

local function pyramid(p, pos)
	for i = 0, 8 do
		local w = 44 - i * 5
		part(p, V(w, 4, w), CFrame.new(pos + V(0, 2 + i * 4, 0)), rgb(225, 190, 120):Lerp(rgb(200, 160, 90), i * 0.05), M.Sandstone)
	end
	local cap = part(p, V(3, 3, 3), CFrame.new(pos + V(0, 38, 0)) * CFrame.Angles(0.6, 0.6, 0), rgb(255, 210, 60), M.Foil)
	Kit.light(cap, rgb(255, 210, 60), 40, 3)
	Kit.tag(cap, "Spin", { SpinSpeed = 1 })
end

local function igloo(p, pos)
	local dome = ball(p, 20, pos + V(0, 0, 0), rgb(240, 248, 255), M.Snow)
	dome.Size = V(20, 20, 20)
	part(p, V(6, 7, 8), CFrame.new(pos + V(0, 3.5, -10)), rgb(240, 248, 255), M.Snow)
	part(p, V(3.5, 5, 0.5), CFrame.new(pos + V(0, 2.5, -14.1)), rgb(30, 40, 60), M.SmoothPlastic)
	local mammoth = AnimalModels.Build({ name = "Mammut", kind = "quad", size = 12, color = rgb(160, 210, 240), color2 = rgb(220, 240, 255), ears = "round", material = M.Ice, extras = { tail = true } })
	mammoth:PivotTo(CFrame.new(pos + V(0, 8.6, 26)) * CFrame.Angles(0, math.rad(200), 0))
	mammoth.Parent = p
end

local function volcanoCone(p, pos)
	for i = 0, 7 do
		local d = 60 - i * 6
		cyl(p, 6, d, pos + V(0, 3 + i * 6, 0), rgb(60, 45, 40):Lerp(rgb(35, 25, 25), i * 0.1), M.Basalt)
	end
	local lava = cyl(p, 1, 12, pos + V(0, 48, 0), rgb(255, 110, 20), M.Neon)
	Kit.light(lava, rgb(255, 90, 20), 60, 5)
	Kit.emitter(lava, { color = rgb(255, 150, 40), color2 = rgb(255, 60, 20), rate = 30, life = 2, speed = 25, size = 2,
		texture = "rbxasset://textures/particles/fire_main.dds", acceleration = V(0, -12, 0), spread = Vector2.new(25, 25), direction = Enum.NormalId.Right })
	Kit.emitter(lava, { color = rgb(60, 50, 50), color2 = rgb(30, 30, 30), rate = 6, life = 6, speed = 8, size = 10,
		texture = "rbxasset://textures/particles/smoke_main.dds", lightEmission = 0, spread = Vector2.new(15, 15), direction = Enum.NormalId.Right, transparency = 0.3 })
	-- Lavafluss
	for i = 1, 6 do
		part(p, V(4, 0.3, 10), CFrame.new(pos + V(i * 2, 0.2 + math.max(0, 20 - i * 4), -30 - i * 8)) * CFrame.Angles(0.25, 0.1 * i, 0), rgb(255, 100, 20), M.Neon)
	end
end

local function shipwreck(p, pos)
	local wood = rgb(110, 80, 55)
	part(p, V(14, 8, 40), CFrame.new(pos + V(0, 3, 0)) * CFrame.Angles(0, 0.3, 0.25), wood, M.WoodPlanks)
	Kit.wedge(p, V(14, 8, 10), CFrame.new(pos + V(0, 3, -24)) * CFrame.Angles(0, 0.3, 0.25), wood, M.WoodPlanks)
	part(p, V(1.5, 26, 1.5), CFrame.new(pos + V(0, 18, 2)) * CFrame.Angles(0.2, 0.3, 0.25), rgb(90, 65, 45), M.Wood)
	part(p, V(12, 9, 0.4), CFrame.new(pos + V(2, 20, 2)) * CFrame.Angles(0.2, 0.3, 0.25), rgb(230, 220, 200), M.Fabric, { Transparency = 0.2 })
	-- Riesenmuschel mit Perle
	local shell = ball(p, 10, pos + V(26, 1, 10), rgb(255, 200, 220), M.SmoothPlastic)
	shell.Size = V(10, 10, 10)
	local pearl = ball(p, 4, pos + V(26, 6, 10), rgb(255, 250, 255), M.Glass)
	Kit.light(pearl, rgb(255, 230, 255), 25, 3)
	Kit.tag(pearl, "Bob", { BobHeight = 1, BobSpeed = 1.2 })
end

local function cake(p, pos)
	local layers = { rgb(255, 180, 210), rgb(255, 245, 230), rgb(150, 90, 60) }
	for i = 0, 2 do
		cyl(p, 8, 40 - i * 10, pos + V(0, 4 + i * 8, 0), layers[i + 1], M.SmoothPlastic)
		cyl(p, 1, 41 - i * 10, pos + V(0, 8 + i * 8, 0), rgb(255, 255, 255), M.SmoothPlastic)
	end
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		local cpos = pos + V(math.cos(a) * 6, 27, math.sin(a) * 6)
		cyl(p, 5, 1.2, cpos, Color3.fromHSV(i / 6, 0.5, 1), M.SmoothPlastic)
		local flame = ball(p, 1, cpos + V(0, 3, 0), rgb(255, 200, 60), M.Neon)
		Kit.light(flame, rgb(255, 180, 60), 10, 2)
	end
	local cherry = ball(p, 5, pos + V(0, 28, 0), rgb(220, 20, 40), M.Glass)
	Kit.tag(cherry, "Bob", { BobHeight = 0.6, BobSpeed = 1 })
end

local function rocket(p, pos)
	cyl(p, 36, 9, pos + V(0, 20, 0), rgb(240, 240, 245), M.Metal)
	local nose = ball(p, 9, pos + V(0, 38, 0), rgb(230, 50, 50), M.Metal)
	nose.Size = V(9, 9, 9)
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2
		part(p, V(1, 10, 6), CFrame.new(pos + V(math.cos(a) * 5.5, 5, math.sin(a) * 5.5)) * CFrame.Angles(0, -a, 0), rgb(230, 50, 50), M.Metal)
	end
	for i = 0, 2 do
		local w = cyl(p, 0.3, 3, pos + V(0, 28 - i * 7, -4.4), rgb(120, 220, 255), M.Glass)
		w.CFrame = CFrame.new(pos + V(0, 28 - i * 7, -4.4)) * CFrame.Angles(0, math.rad(90), 0)
	end
	local engine = cyl(p, 1, 6, pos + V(0, 1.5, 0), rgb(255, 140, 40), M.Neon)
	Kit.emitter(engine, { color = rgb(255, 200, 80), color2 = rgb(255, 80, 20), rate = 20, life = 1, speed = 6, size = 3,
		texture = "rbxasset://textures/particles/fire_main.dds", direction = Enum.NormalId.Left, spread = Vector2.new(20, 20) })
	-- Satellitenschuessel
	cyl(p, 8, 1, pos + V(30, 4, 10), rgb(150, 150, 160), M.Metal)
	local dish = Kit.cylCF(p, V(1, 10, 10), CFrame.new(pos + V(30, 9, 10)) * CFrame.Angles(0, 0, 0.8), rgb(220, 220, 230), M.Metal)
	Kit.tag(dish, "Spin", { SpinSpeed = 0.3 })
end

local function giantCrystal(p, pos)
	local c = part(p, V(10, 30, 10), CFrame.new(pos + V(0, 30, 0)) * CFrame.Angles(0, 0.5, 0), rgb(220, 160, 255), M.Glass, { Transparency = 0.1, CanCollide = false })
	Kit.light(c, rgb(210, 140, 255), 60, 4)
	Kit.tag(c, "Spin", { SpinSpeed = 0.4 })
	Kit.tag(c, "Bob", { BobHeight = 3, BobSpeed = 0.5 })
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		local shard = part(p, V(3, 8, 3), CFrame.new(pos + V(math.cos(a) * 14, 22, math.sin(a) * 14)) * CFrame.Angles(0.4, a, 0.3),
			Color3.fromHSV(0.75 + i * 0.03, 0.5, 1), M.Glass, { CanCollide = false, Transparency = 0.1 })
		Kit.tag(shard, "Bob", { BobHeight = 2, BobSpeed = 0.7 + i * 0.1 })
	end
	for i = 0, 3 do
		Decor.crystal(p, pos + V(math.cos(i * 1.6) * 10, 0, math.sin(i * 1.6) * 10), 1.4, Random.new(i), rgb(190, 120, 255))
	end
end

local function eternityPortal(p, pos, accent)
	-- Riesiges Portal aus Ringen
	for i = 0, 2 do
		local r = Kit.cylCF(p, V(1.2, 60 - i * 10, 60 - i * 10), CFrame.new(pos + V(0, 34, 0)) * CFrame.Angles(0, math.rad(90), 0),
			Color3.fromHSV(0.12 + i * 0.3, 0.5, 1), M.Neon, { Transparency = 0.2 + i * 0.2, CanCollide = false })
		Kit.tag(r, "Spin", { SpinSpeed = (i % 2 == 0) and 0.4 or -0.6, SpinAxis = "Z" })
	end
	local core = ball(p, 18, pos + V(0, 34, 0), rgb(255, 240, 255), M.ForceField, { CanCollide = false })
	Kit.light(core, accent, 80, 6)
	Kit.emitter(core, { color = rgb(255, 220, 255), color2 = rgb(150, 220, 255), rate = 40, life = 3, speed = 10, size = 2, spread = Vector2.new(180, 180) })
	-- Goldene Statuen
	local gold = rgb(255, 205, 60)
	for _, side in ipairs({ -1, 1 }) do
		local statue = AnimalModels.Build({ name = "Statue", kind = "dragon", size = 10, color = gold, color2 = rgb(255, 240, 180), material = M.Foil, extras = { crown = true, halo = true } })
		cyl(p, 4, 16, pos + V(side * 40, 2, 10), rgb(250, 245, 255), M.Marble)
		statue:PivotTo(CFrame.new(pos + V(side * 40, 4 + AnimalModels.GroundOffset({ kind = "dragon", size = 10 }), 10)) * CFrame.Angles(0, math.rad(side * 30), 0))
		statue.Parent = p
	end
	-- Lichtsaeulen
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		local beam = cyl(p, 200, 4, pos + V(math.cos(a) * 55, 100, math.sin(a) * 30), Color3.fromHSV(i / 6, 0.4, 1), M.Neon, { Transparency = 0.75, CanCollide = false, CastShadow = false })
		Kit.tag(beam, "Aurora", { Hue = i / 6 })
	end
end

function Decor.landmark(p, theme, pos, accent)
	if theme == "meadow" then
		windmill(p, pos)
	elseif theme == "jungle" then
		temple(p, pos)
	elseif theme == "desert" then
		pyramid(p, pos)
	elseif theme == "ice" then
		igloo(p, pos)
	elseif theme == "volcano" then
		volcanoCone(p, pos)
	elseif theme == "ocean" then
		shipwreck(p, pos)
	elseif theme == "candy" then
		cake(p, pos)
	elseif theme == "space" then
		rocket(p, pos)
	elseif theme == "crystal" then
		giantCrystal(p, pos)
	elseif theme == "eternity" then
		eternityPortal(p, pos, accent)
	end
end

return Decor
