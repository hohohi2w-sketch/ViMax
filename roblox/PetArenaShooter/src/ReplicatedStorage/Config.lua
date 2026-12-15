--[[
	Pet Arena Shooter - zentrale Konfiguration
	Hier kannst du Pets, Arenen, Waffen, Training und Robux-Produkte anpassen.
]]

local Config = {}

Config.SaveKey = "PetArenaShooter_v1"
Config.StartCoins = 0
Config.StartRange = 40 -- Start-Reichweite in Studs
Config.MaxPets = 60 -- maximale Pets im Inventar
Config.PedestalsPerPlot = 10 -- Sockel pro Base
Config.SellMultiplier = 25 -- Verkaufspreis = Einkommen/s * 25
Config.StudioFreePurchases = true -- Im Studio: Robux-Kaeufe mit ID 0 gratis testen

Config.Rarities = {
	Common = { label = "Gewöhnlich", color = Color3.fromRGB(215, 215, 215), order = 1 },
	Rare = { label = "Selten", color = Color3.fromRGB(80, 170, 255), order = 2 },
	Epic = { label = "Episch", color = Color3.fromRGB(190, 90, 255), order = 3 },
	Legendary = { label = "Legendär", color = Color3.fromRGB(255, 190, 40), order = 4 },
	Mythic = { label = "Mythisch", color = Color3.fromRGB(255, 60, 120), order = 5 },
}

local M = Enum.Material

--[[
	Pet-Felder:
	  hp, reward (Coins pro Abschuss), income (Coins/s auf der Base), weight (Spawn-Chance)
	  size, color, color2, ears ("round" | "pointy" | "long" | "none"), slime, beak,
	  extras = { tail, horn, horns, wings, antenna, halo, glow, sparkle }, material, speed
]]
Config.Arenas = {
	{
		name = "Sonnenwiese", unlockCost = 0, flee = 0, maxPets = 9, respawn = 3,
		floorColor = Color3.fromRGB(96, 170, 72), floorMaterial = M.Grass,
		wallColor = Color3.fromRGB(140, 105, 70), accent = Color3.fromRGB(120, 255, 120), deco = "trees",
		pets = {
			{ name = "Hündchen", rarity = "Common", hp = 20, reward = 3, income = 1, weight = 60, size = 2.6,
				color = Color3.fromRGB(176, 122, 72), color2 = Color3.fromRGB(245, 225, 195), ears = "round", extras = { tail = true } },
			{ name = "Kätzchen", rarity = "Common", hp = 35, reward = 5, income = 2, weight = 30, size = 2.4,
				color = Color3.fromRGB(245, 150, 60), color2 = Color3.fromRGB(255, 235, 210), ears = "pointy", extras = { tail = true } },
			{ name = "Häschen", rarity = "Rare", hp = 80, reward = 12, income = 5, weight = 10, size = 2.4,
				color = Color3.fromRGB(250, 250, 250), color2 = Color3.fromRGB(255, 190, 210), ears = "long", extras = {} },
		},
	},
	{
		name = "Goldene Wüste", unlockCost = 300, flee = 25, maxPets = 9, respawn = 4,
		floorColor = Color3.fromRGB(230, 200, 130), floorMaterial = M.Sand,
		wallColor = Color3.fromRGB(190, 150, 90), accent = Color3.fromRGB(255, 200, 80), deco = "cactus",
		pets = {
			{ name = "Fennek", rarity = "Common", hp = 200, reward = 35, income = 10, weight = 55, size = 2.6,
				color = Color3.fromRGB(235, 190, 120), color2 = Color3.fromRGB(255, 240, 210), ears = "pointy", extras = { tail = true } },
			{ name = "Kamelchen", rarity = "Rare", hp = 400, reward = 70, income = 20, weight = 35, size = 3.2,
				color = Color3.fromRGB(190, 140, 80), color2 = Color3.fromRGB(230, 200, 150), ears = "round", extras = { tail = true } },
			{ name = "Goldkäfer", rarity = "Epic", hp = 1000, reward = 180, income = 50, weight = 10, size = 2.4,
				color = Color3.fromRGB(255, 200, 40), color2 = Color3.fromRGB(60, 40, 20), ears = "none", slime = true,
				material = M.Foil, extras = { antenna = true, glow = true } },
		},
	},
	{
		name = "Eisgipfel", unlockCost = 3000, flee = 40, maxPets = 9, respawn = 4,
		floorColor = Color3.fromRGB(220, 240, 255), floorMaterial = M.Snow,
		wallColor = Color3.fromRGB(150, 200, 235), accent = Color3.fromRGB(120, 220, 255), deco = "ice",
		pets = {
			{ name = "Pinguin", rarity = "Common", hp = 1000, reward = 170, income = 50, weight = 55, size = 2.6,
				color = Color3.fromRGB(35, 40, 55), color2 = Color3.fromRGB(250, 250, 250), ears = "none", beak = true, extras = {} },
			{ name = "Schneefuchs", rarity = "Rare", hp = 2000, reward = 350, income = 100, weight = 35, size = 2.8,
				color = Color3.fromRGB(245, 250, 255), color2 = Color3.fromRGB(190, 220, 245), ears = "pointy", extras = { tail = true } },
			{ name = "Eisbär", rarity = "Epic", hp = 5000, reward = 850, income = 250, weight = 10, size = 3.8,
				color = Color3.fromRGB(240, 245, 255), color2 = Color3.fromRGB(170, 210, 240), ears = "round", extras = { glow = true } },
		},
	},
	{
		name = "Vulkankrater", unlockCost = 25000, flee = 55, maxPets = 9, respawn = 5,
		floorColor = Color3.fromRGB(55, 45, 45), floorMaterial = M.Basalt,
		wallColor = Color3.fromRGB(40, 30, 30), accent = Color3.fromRGB(255, 100, 20), deco = "lava",
		pets = {
			{ name = "Magmaschleim", rarity = "Common", hp = 6000, reward = 1000, income = 300, weight = 55, size = 2.8,
				color = Color3.fromRGB(255, 110, 30), color2 = Color3.fromRGB(255, 220, 80), ears = "none", slime = true,
				material = M.Neon, extras = { glow = true } },
			{ name = "Feuerfuchs", rarity = "Rare", hp = 12000, reward = 2000, income = 600, weight = 35, size = 2.8,
				color = Color3.fromRGB(230, 60, 20), color2 = Color3.fromRGB(255, 200, 60), ears = "pointy", extras = { tail = true, glow = true } },
			{ name = "Lavadrache", rarity = "Legendary", hp = 30000, reward = 5000, income = 1500, weight = 10, size = 3.6,
				color = Color3.fromRGB(150, 20, 20), color2 = Color3.fromRGB(255, 140, 30), ears = "none",
				extras = { horns = true, wings = true, tail = true, glow = true } },
		},
	},
	{
		name = "Kristallhöhle", unlockCost = 200000, flee = 75, maxPets = 9, respawn = 5,
		floorColor = Color3.fromRGB(70, 50, 110), floorMaterial = M.Slate,
		wallColor = Color3.fromRGB(90, 60, 140), accent = Color3.fromRGB(200, 120, 255), deco = "crystal",
		pets = {
			{ name = "Kristallhase", rarity = "Rare", hp = 35000, reward = 6000, income = 1800, weight = 55, size = 2.6,
				color = Color3.fromRGB(150, 230, 255), color2 = Color3.fromRGB(230, 250, 255), ears = "long", material = M.Glass, extras = { glow = true } },
			{ name = "Amethyst-Katze", rarity = "Epic", hp = 70000, reward = 12000, income = 3600, weight = 35, size = 2.8,
				color = Color3.fromRGB(170, 80, 230), color2 = Color3.fromRGB(230, 190, 255), ears = "pointy", material = M.Glass,
				extras = { tail = true, glow = true } },
			{ name = "Prisma-Einhorn", rarity = "Legendary", hp = 170000, reward = 28000, income = 9000, weight = 10, size = 3.4,
				color = Color3.fromRGB(255, 245, 255), color2 = Color3.fromRGB(255, 150, 230), ears = "pointy",
				extras = { horn = true, tail = true, glow = true, sparkle = true } },
		},
	},
	{
		name = "Zuckerland", unlockCost = 1500000, flee = 95, maxPets = 9, respawn = 5,
		floorColor = Color3.fromRGB(255, 190, 220), floorMaterial = M.SmoothPlastic,
		wallColor = Color3.fromRGB(255, 255, 255), accent = Color3.fromRGB(255, 100, 180), deco = "candy",
		pets = {
			{ name = "Gummibär", rarity = "Common", hp = 200000, reward = 35000, income = 10000, weight = 55, size = 2.8,
				color = Color3.fromRGB(255, 60, 80), color2 = Color3.fromRGB(255, 150, 160), ears = "round", material = M.Glass, extras = {} },
			{ name = "Zuckerhase", rarity = "Rare", hp = 400000, reward = 70000, income = 20000, weight = 35, size = 2.6,
				color = Color3.fromRGB(255, 170, 220), color2 = Color3.fromRGB(255, 255, 255), ears = "long", extras = { sparkle = true } },
			{ name = "Donut-Drache", rarity = "Epic", hp = 1000000, reward = 170000, income = 50000, weight = 10, size = 3.6,
				color = Color3.fromRGB(240, 170, 90), color2 = Color3.fromRGB(255, 120, 200), ears = "none",
				extras = { horns = true, wings = true, tail = true } },
		},
	},
	{
		name = "Weltraumstation", unlockCost = 12000000, flee = 120, maxPets = 9, respawn = 6,
		floorColor = Color3.fromRGB(35, 40, 60), floorMaterial = M.DiamondPlate,
		wallColor = Color3.fromRGB(70, 80, 110), accent = Color3.fromRGB(80, 255, 220), deco = "space",
		pets = {
			{ name = "Alien-Schleim", rarity = "Rare", hp = 1200000, reward = 200000, income = 60000, weight = 55, size = 2.8,
				color = Color3.fromRGB(110, 255, 90), color2 = Color3.fromRGB(220, 255, 200), ears = "none", slime = true,
				material = M.Neon, extras = { antenna = true, glow = true } },
			{ name = "Mond-Katze", rarity = "Epic", hp = 2400000, reward = 400000, income = 120000, weight = 35, size = 2.8,
				color = Color3.fromRGB(200, 205, 230), color2 = Color3.fromRGB(120, 130, 170), ears = "pointy",
				extras = { tail = true, glow = true, halo = true } },
			{ name = "Kometen-Drache", rarity = "Legendary", hp = 6000000, reward = 1000000, income = 300000, weight = 10, size = 3.8,
				color = Color3.fromRGB(40, 70, 200), color2 = Color3.fromRGB(120, 230, 255), ears = "none",
				extras = { horns = true, wings = true, tail = true, glow = true, sparkle = true } },
		},
	},
	{
		name = "Goldener Himmel", unlockCost = 100000000, flee = 150, maxPets = 9, respawn = 6,
		floorColor = Color3.fromRGB(255, 230, 150), floorMaterial = M.Marble,
		wallColor = Color3.fromRGB(255, 255, 255), accent = Color3.fromRGB(255, 220, 90), deco = "gold",
		pets = {
			{ name = "Goldener Hund", rarity = "Epic", hp = 7000000, reward = 1200000, income = 350000, weight = 55, size = 3,
				color = Color3.fromRGB(255, 200, 50), color2 = Color3.fromRGB(255, 240, 180), ears = "round", material = M.Foil,
				extras = { tail = true, glow = true } },
			{ name = "Engels-Katze", rarity = "Legendary", hp = 15000000, reward = 2500000, income = 800000, weight = 35, size = 3,
				color = Color3.fromRGB(255, 255, 255), color2 = Color3.fromRGB(255, 230, 160), ears = "pointy",
				extras = { wings = true, halo = true, tail = true, glow = true } },
			{ name = "Regenbogen-Phönix", rarity = "Mythic", hp = 40000000, reward = 7000000, income = 2000000, weight = 8, size = 3.6,
				color = Color3.fromRGB(255, 80, 120), color2 = Color3.fromRGB(255, 220, 60), ears = "none", beak = true,
				material = M.Neon, extras = { wings = true, tail = true, glow = true, sparkle = true, halo = true } },
		},
	},
}

-- Waffen: damage pro Schuss, cooldown in Sekunden, rangeBonus addiert sich zur trainierten Reichweite
Config.Weapons = {
	{ name = "Wasserpistole", damage = 5, cooldown = 0.35, rangeBonus = 0, cost = 0,
		color = Color3.fromRGB(70, 160, 255), body = Color3.fromRGB(255, 220, 60), tier = 1 },
	{ name = "Blaster", damage = 25, cooldown = 0.3, rangeBonus = 10, cost = 200,
		color = Color3.fromRGB(255, 70, 70), body = Color3.fromRGB(60, 60, 70), tier = 2 },
	{ name = "Laser-Gewehr", damage = 120, cooldown = 0.3, rangeBonus = 20, cost = 2500,
		color = Color3.fromRGB(80, 255, 120), body = Color3.fromRGB(230, 230, 240), tier = 3 },
	{ name = "Plasma-Kanone", damage = 700, cooldown = 0.3, rangeBonus = 30, cost = 20000,
		color = Color3.fromRGB(190, 90, 255), body = Color3.fromRGB(40, 30, 60), tier = 4 },
	{ name = "Frost-Werfer", damage = 4000, cooldown = 0.28, rangeBonus = 40, cost = 180000,
		color = Color3.fromRGB(140, 235, 255), body = Color3.fromRGB(200, 230, 255), tier = 5 },
	{ name = "Sternen-Blaster", damage = 25000, cooldown = 0.25, rangeBonus = 55, cost = 1400000,
		color = Color3.fromRGB(255, 230, 90), body = Color3.fromRGB(30, 30, 80), tier = 6 },
	{ name = "Meteor-Werfer", damage = 150000, cooldown = 0.25, rangeBonus = 70, cost = 11000000,
		color = Color3.fromRGB(255, 120, 30), body = Color3.fromRGB(60, 25, 20), tier = 7 },
	{ name = "Galaxie-Kanone", damage = 900000, cooldown = 0.2, rangeBonus = 90, cost = 90000000,
		color = Color3.fromRGB(255, 90, 230), body = Color3.fromRGB(20, 10, 40), tier = 8 },
	{ name = "Regenbogen-Laser", damage = 6000000, cooldown = 0.2, rangeBonus = 120, cost = 800000000,
		color = Color3.fromRGB(255, 255, 255), body = Color3.fromRGB(255, 255, 255), tier = 9, rainbow = true },
}

-- Trainings-Plattformen: Stell dich drauf, um Reichweite zu trainieren
Config.TrainingPads = {
	{ name = "Training I", gain = 1, req = 0, color = Color3.fromRGB(120, 255, 120) },
	{ name = "Training II", gain = 3, req = 120, color = Color3.fromRGB(80, 190, 255) },
	{ name = "Training III", gain = 8, req = 300, color = Color3.fromRGB(200, 100, 255) },
	{ name = "Meister-Training", gain = 20, req = 700, color = Color3.fromRGB(255, 190, 40) },
}

--[[
	ROBUX-SHOP
	1. Spiel auf Roblox veroeffentlichen
	2. Auf create.roblox.com -> dein Spiel -> Monetarisierung:
	   Developer Products und Game Passes anlegen
	3. Die IDs hier bei "id" eintragen (statt 0)
	"price" ist nur die Anzeige im Spiel - der echte Preis wird auf der Roblox-Webseite festgelegt.
]]
Config.DevProducts = {
	{ key = "CoinsSmall", id = 0, name = "Kleiner Coin-Beutel", desc = "5 Minuten Einkommen (mind. 1.000)",
		price = 25, kind = "coins", minutes = 5, min = 1000, icon = "coin" },
	{ key = "CoinsMedium", id = 0, name = "Coin-Truhe", desc = "30 Minuten Einkommen (mind. 10.000)",
		price = 99, kind = "coins", minutes = 30, min = 10000, icon = "coin" },
	{ key = "CoinsLarge", id = 0, name = "Coin-Schatz", desc = "4 Stunden Einkommen (mind. 100.000)",
		price = 399, kind = "coins", minutes = 240, min = 100000, icon = "coin" },
	{ key = "Range100", id = 0, name = "+100 Reichweite", desc = "Sofort 100 Reichweite mehr",
		price = 49, kind = "range", amount = 100, icon = "range" },
}

Config.GamePasses = {
	{ key = "DoubleCoins", id = 0, name = "2x Coins", desc = "Doppelte Coins fuer immer", price = 199, icon = "coin" },
	{ key = "DoubleTraining", id = 0, name = "2x Training", desc = "Doppelt so schnell trainieren", price = 149, icon = "range" },
	{ key = "TurboFire", id = 0, name = "Turbo-Feuer", desc = "50% schneller schiessen", price = 249, icon = "fire" },
	{ key = "GalaxyGun", id = 0, name = "Galaxie-Kanone", desc = "Sofort die Galaxie-Kanone", price = 499,
		icon = "gun", weapon = "Galaxie-Kanone" },
}

---------------------------------------------------------------------------
-- Hilfsfunktionen / Nachschlage-Tabellen
---------------------------------------------------------------------------
Config.PetByName = {}
Config.PetArena = {}
for i, arena in ipairs(Config.Arenas) do
	for _, pet in ipairs(arena.pets) do
		Config.PetByName[pet.name] = pet
		Config.PetArena[pet.name] = i
	end
end

Config.WeaponByName = {}
for i, w in ipairs(Config.Weapons) do
	w.index = i
	Config.WeaponByName[w.name] = w
end

Config.ProductByKey = {}
for _, p in ipairs(Config.DevProducts) do
	Config.ProductByKey[p.key] = p
end
for _, p in ipairs(Config.GamePasses) do
	p.isPass = true
	Config.ProductByKey[p.key] = p
end

local suffixes = { "", "K", "Mio", "Mrd", "Bio", "Brd", "Tri" }
function Config.Format(n)
	n = math.floor(tonumber(n) or 0)
	if n < 1000 then
		return tostring(n)
	end
	local i = 1
	local v = n
	while v >= 1000 and i < #suffixes do
		v = v / 1000
		i = i + 1
	end
	if v >= 100 then
		return string.format("%.0f%s", v, suffixes[i])
	elseif v >= 10 then
		return string.format("%.1f%s", v, suffixes[i])
	end
	return string.format("%.2f%s", v, suffixes[i])
end

return Config
