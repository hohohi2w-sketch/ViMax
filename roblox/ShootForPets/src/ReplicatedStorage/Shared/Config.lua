--[[
	SHOOT FOR PETS - zentrale Konfiguration
	Alle Zahlen fuer Balancing, Tiere, Welten, Baelle, Upgrades und Events stehen hier.
]]

local Config = {}

Config.GameName = "SHOOT FOR PETS"
Config.SaveKey = "ShootForPets_v1"
Config.MaxPlayers = 6
Config.StartMoney = 0
Config.StartPower = 10
Config.StudioFreePurchases = true -- im Studio: Robux-Artikel mit ID 0 gratis testen
Config.Christmas = true -- Weihnachtsdeko an/aus

-- Bunter Spielzeug-Look (Karo-Boden mit Noppen, Erdwaende)
Config.Style = {
	GrassA = Color3.fromRGB(75, 200, 45),
	GrassB = Color3.fromRGB(105, 225, 60),
	TerraceA = Color3.fromRGB(95, 210, 55),
	TerraceB = Color3.fromRGB(60, 175, 45),
	Dirt = Color3.fromRGB(115, 75, 50),
	Path = Color3.fromRGB(255, 205, 70),
}

---------------------------------------------------------------------------
-- Layout der Strecke (alle Welten liegen hintereinander Richtung -Z)
---------------------------------------------------------------------------
Config.Layout = {
	TeeZ = -120, -- Schusslinie
	FirstWorldZ = -190, -- Vorderkante von Welt 1
	WorldLength = 320,
	WorldGap = 40, -- Tor-Korridor zwischen zwei Welten
	WorldWidth = 170,
	BallRadius = 2,
	WorldY = -14, -- Die Strecke liegt in einer Schlucht unter dem Startbereich
}

function Config.WorldFrontZ(k)
	local L = Config.Layout
	return L.FirstWorldZ - (k - 1) * (L.WorldLength + L.WorldGap)
end

-- Distanz von der Schusslinie bis zum Weltanfang
function Config.WorldStartDistance(k)
	return Config.Layout.TeeZ - Config.WorldFrontZ(k)
end

---------------------------------------------------------------------------
-- Seltenheiten
---------------------------------------------------------------------------
Config.RarityOrder = { "Common", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Ultra", "Eternity" }
Config.Rarities = {
	Common = { label = "Gewöhnlich", color = Color3.fromRGB(205, 208, 215), mult = 1, weight = 45 },
	Rare = { label = "Selten", color = Color3.fromRGB(70, 165, 255), mult = 4, weight = 15 },
	Epic = { label = "Episch", color = Color3.fromRGB(180, 90, 255), mult = 10, weight = 7 },
	Legendary = { label = "Legendär", color = Color3.fromRGB(255, 195, 40), mult = 30, weight = 2.4 },
	Mythic = { label = "Mythisch", color = Color3.fromRGB(255, 60, 110), mult = 100, weight = 0.6 },
	Secret = { label = "Geheimnisvoll", color = Color3.fromRGB(60, 255, 200), mult = 300, weight = 0.12, dark = true },
	Ultra = { label = "Ultra", color = Color3.fromRGB(0, 235, 255), mult = 1000, weight = 0.025, gradient = true },
	Eternity = { label = "Ewigkeit", color = Color3.fromRGB(255, 255, 255), mult = 4000, weight = 0.005, rainbow = true },
}
for i, key in ipairs(Config.RarityOrder) do
	Config.Rarities[key].order = i
	Config.Rarities[key].key = key
end

---------------------------------------------------------------------------
-- Varianten
---------------------------------------------------------------------------
Config.VariantOrder = { "Normal", "Silver", "Gold", "Diamond", "Rainbow" }
Config.Variants = {
	Normal = { label = "Normal", mult = 1, chance = 0, color = Color3.fromRGB(230, 230, 230) },
	Silver = { label = "Silber", mult = 1.5, chance = 1 / 3, color = Color3.fromRGB(200, 210, 225) },
	Gold = { label = "Gold", mult = 2.5, chance = 1 / 5, color = Color3.fromRGB(255, 200, 50) },
	Diamond = { label = "Diamant", mult = 6, chance = 1 / 150, color = Color3.fromRGB(150, 235, 255), luckScaled = true },
	Rainbow = { label = "Regenbogen", mult = 15, chance = 1 / 1500, color = Color3.fromRGB(255, 120, 200), luckScaled = true },
}

---------------------------------------------------------------------------
-- Welten
--   powerReq = effektive Schusskraft, ab der der Ball diese Welt erreicht
--   unlockCost = Geld, um die Welt freizuschalten (Welt 1 ist frei)
---------------------------------------------------------------------------
local M = Enum.Material
local rgb = Color3.fromRGB

Config.Worlds = {
	{
		id = "Wiese", name = "Grüne Wiesenwelt", emoji = "🌼", unlockCost = 0, powerReq = 0,
		floor = rgb(75, 200, 45), floorMat = M.Plastic, path = rgb(255, 205, 70), pathMat = M.Plastic,
		wall = rgb(115, 75, 50), wallMat = M.Plastic, accent = rgb(140, 255, 120), deco = "meadow",
		ambience = { atmo = rgb(210, 232, 255), decay = rgb(140, 175, 220), density = 0.16, haze = 0.4, tint = rgb(255, 255, 250), sat = 0.32 },
		particles = { color = rgb(255, 240, 150), rate = 4, speed = 1, rise = 1 },
		animals = {
			{ id = "hund", name = "Hündchen", rarity = "Common", kind = "quad", size = 2.6, color = rgb(176, 122, 72), color2 = rgb(245, 225, 195), ears = "round", extras = { tail = true } },
			{ id = "katze", name = "Kätzchen", rarity = "Common", m = 2, w = 30, kind = "quad", size = 2.4, color = rgb(245, 150, 60), color2 = rgb(255, 235, 210), ears = "pointy", extras = { tail = true, stripes = true } },
			{ id = "hase", name = "Häschen", rarity = "Rare", kind = "quad", size = 2.4, color = rgb(250, 250, 250), color2 = rgb(255, 190, 210), ears = "long", extras = { tail = true } },
			{ id = "schwein", name = "Glücksschweinchen", rarity = "Epic", kind = "quad", size = 2.7, color = rgb(255, 170, 190), color2 = rgb(255, 210, 220), ears = "pointy", extras = { tail = true } },
			{ id = "goldfuchs", name = "Goldfuchs", rarity = "Legendary", kind = "quad", size = 2.8, color = rgb(255, 190, 60), color2 = rgb(255, 245, 210), ears = "pointy", material = M.Foil, extras = { tail = true, glow = true } },
			{ id = "fohlen", name = "Einhorn-Fohlen", rarity = "Mythic", kind = "quad", size = 3, color = rgb(255, 245, 255), color2 = rgb(255, 150, 230), ears = "pointy", extras = { horn = true, tail = true, mane = true, sparkle = true } },
		},
	},
	{
		id = "Dschungel", name = "Tropischer Dschungel", emoji = "🌴", unlockCost = 1500, powerReq = 60,
		floor = rgb(60, 125, 55), floorMat = M.LeafyGrass, path = rgb(120, 90, 60), pathMat = M.Mud,
		wall = rgb(90, 110, 70), wallMat = M.Cobblestone, accent = rgb(90, 255, 150), deco = "jungle",
		ambience = { atmo = rgb(170, 215, 170), decay = rgb(80, 130, 90), density = 0.36, haze = 2, tint = rgb(240, 255, 235), sat = 0.25 },
		particles = { color = rgb(160, 255, 120), rate = 6, speed = 0.6, rise = 0.5 },
		animals = {
			{ id = "affe", name = "Äffchen", rarity = "Common", kind = "quad", size = 2.5, color = rgb(140, 95, 60), color2 = rgb(230, 195, 160), ears = "round", extras = { tail = true } },
			{ id = "papagei", name = "Papagei", rarity = "Common", m = 1.6, w = 30, kind = "bird", size = 2.3, color = rgb(230, 40, 40), color2 = rgb(40, 120, 255), extras = { wings = true, beak = true } },
			{ id = "frosch", name = "Pfeilgiftfrosch", rarity = "Rare", kind = "slime", size = 2.2, color = rgb(40, 210, 255), color2 = rgb(20, 30, 60), extras = { frogEyes = true } },
			{ id = "tiger", name = "Tigerbaby", rarity = "Epic", kind = "quad", size = 2.9, color = rgb(255, 140, 30), color2 = rgb(255, 245, 230), ears = "round", extras = { tail = true, stripes = true } },
			{ id = "panther", name = "Schattenpanther", rarity = "Legendary", kind = "quad", size = 3, color = rgb(30, 25, 40), color2 = rgb(140, 60, 220), ears = "round", extras = { tail = true, glow = true } },
			{ id = "tukan", name = "Regenbogen-Tukan", rarity = "Mythic", kind = "bird", size = 2.7, color = rgb(25, 25, 30), color2 = rgb(255, 160, 30), extras = { wings = true, beak = true, sparkle = true } },
			{ id = "dschungelgeist", name = "Dschungelgeist", rarity = "Secret", kind = "quad", size = 3, color = rgb(80, 255, 150), color2 = rgb(200, 255, 220), ears = "pointy", material = M.ForceField, extras = { tail = true, glow = true, halo = true } },
		},
	},
	{
		id = "Wueste", name = "Goldene Wüste", emoji = "🏜️", unlockCost = 20000, powerReq = 600,
		floor = rgb(232, 200, 130), floorMat = M.Sand, path = rgb(200, 165, 110), pathMat = M.Sandstone,
		wall = rgb(205, 160, 100), wallMat = M.Sandstone, accent = rgb(255, 200, 80), deco = "desert",
		ambience = { atmo = rgb(250, 220, 170), decay = rgb(200, 150, 100), density = 0.33, haze = 2.4, tint = rgb(255, 240, 215), sat = 0.15 },
		particles = { color = rgb(240, 210, 150), rate = 10, speed = 6, rise = 0 },
		animals = {
			{ id = "wuestenmaus", name = "Wüstenmaus", rarity = "Common", kind = "quad", size = 2, color = rgb(215, 180, 125), color2 = rgb(250, 235, 205), ears = "round", extras = { tail = true } },
			{ id = "kamel", name = "Kamelchen", rarity = "Common", m = 1.6, w = 30, kind = "quad", size = 3.2, color = rgb(190, 140, 80), color2 = rgb(230, 200, 150), ears = "round", extras = { hump = true, tail = true } },
			{ id = "skorpion", name = "Skorpion", rarity = "Rare", kind = "slime", size = 2.3, color = rgb(160, 50, 30), color2 = rgb(90, 25, 15), extras = { claws = true, horns = true } },
			{ id = "fennek", name = "Fennek", rarity = "Epic", kind = "quad", size = 2.5, color = rgb(240, 200, 140), color2 = rgb(255, 245, 225), ears = "big", extras = { tail = true } },
			{ id = "sphinx", name = "Sphinx-Katze", rarity = "Legendary", kind = "quad", size = 3, color = rgb(230, 190, 110), color2 = rgb(60, 80, 200), ears = "pointy", material = M.Foil, extras = { crown = true, tail = true, glow = true } },
			{ id = "skarabaeus", name = "Goldskarabäus", rarity = "Mythic", kind = "slime", size = 2.6, color = rgb(255, 205, 40), color2 = rgb(40, 160, 120), material = M.Foil, extras = { antenna = true, glow = true, sparkle = true } },
			{ id = "pharao", name = "Pharao-Schakal", rarity = "Secret", kind = "quad", size = 3.2, color = rgb(25, 25, 30), color2 = rgb(255, 200, 50), ears = "big", extras = { crown = true, tail = true, glow = true } },
		},
	},
	{
		id = "Eis", name = "Frostige Eiswelt", emoji = "❄️", unlockCost = 250000, powerReq = 5000,
		floor = rgb(225, 242, 255), floorMat = M.Snow, path = rgb(170, 210, 240), pathMat = M.Glacier,
		wall = rgb(160, 205, 235), wallMat = M.Ice, accent = rgb(130, 225, 255), deco = "ice",
		ambience = { atmo = rgb(220, 240, 255), decay = rgb(140, 180, 220), density = 0.38, haze = 1.6, tint = rgb(235, 245, 255), sat = 0.05 },
		particles = { color = rgb(255, 255, 255), rate = 25, speed = 3, rise = -1 },
		animals = {
			{ id = "pinguin", name = "Pinguin", rarity = "Common", kind = "bird", size = 2.6, color = rgb(35, 40, 55), color2 = rgb(250, 250, 250), extras = { beak = true, flippers = true } },
			{ id = "robbe", name = "Robbenbaby", rarity = "Common", m = 1.6, w = 30, kind = "slime", size = 2.6, color = rgb(245, 245, 250), color2 = rgb(200, 205, 220), extras = { whiskers = true } },
			{ id = "schneefuchs", name = "Schneefuchs", rarity = "Rare", kind = "quad", size = 2.7, color = rgb(250, 252, 255), color2 = rgb(190, 220, 245), ears = "pointy", extras = { tail = true } },
			{ id = "eisbaer", name = "Eisbär", rarity = "Epic", kind = "quad", size = 3.6, color = rgb(240, 245, 255), color2 = rgb(170, 210, 240), ears = "round", extras = {} },
			{ id = "yeti", name = "Mini-Yeti", rarity = "Legendary", kind = "quad", size = 3.4, color = rgb(230, 245, 255), color2 = rgb(100, 170, 230), ears = "none", extras = { horns = true, glow = true } },
			{ id = "frostdrache", name = "Frostdrache", rarity = "Mythic", kind = "dragon", size = 3.6, color = rgb(120, 200, 255), color2 = rgb(230, 250, 255), material = M.Glass, extras = { glow = true, sparkle = true } },
			{ id = "polareule", name = "Polarlicht-Eule", rarity = "Secret", kind = "bird", size = 2.8, color = rgb(80, 255, 210), color2 = rgb(170, 120, 255), material = M.Neon, extras = { wings = true, beak = true, halo = true, sparkle = true } },
		},
	},
	{
		id = "Vulkan", name = "Feuriger Vulkan", emoji = "🌋", unlockCost = 3000000, powerReq = 35000,
		floor = rgb(55, 45, 45), floorMat = M.Basalt, path = rgb(90, 60, 50), pathMat = M.CrackedLava,
		wall = rgb(45, 35, 35), wallMat = M.Basalt, accent = rgb(255, 100, 20), deco = "volcano",
		ambience = { atmo = rgb(255, 150, 100), decay = rgb(120, 40, 20), density = 0.42, haze = 2.5, tint = rgb(255, 225, 205), sat = 0.25 },
		particles = { color = rgb(255, 130, 40), rate = 18, speed = 2, rise = 2 },
		animals = {
			{ id = "magmaschleim", name = "Magmaschleim", rarity = "Common", kind = "slime", size = 2.6, color = rgb(255, 110, 30), color2 = rgb(255, 220, 80), material = M.Neon, extras = { glow = true } },
			{ id = "salamander", name = "Feuersalamander", rarity = "Common", m = 1.6, w = 30, kind = "quad", size = 2.4, color = rgb(230, 40, 30), color2 = rgb(255, 200, 40), ears = "none", extras = { tail = true, spikes = true } },
			{ id = "lavahund", name = "Lavahund", rarity = "Rare", kind = "quad", size = 2.8, color = rgb(50, 35, 35), color2 = rgb(255, 120, 30), ears = "pointy", extras = { tail = true, glow = true } },
			{ id = "phoenixkueken", name = "Phönixküken", rarity = "Epic", kind = "bird", size = 2.4, color = rgb(255, 130, 30), color2 = rgb(255, 230, 80), extras = { wings = true, beak = true, glow = true } },
			{ id = "infernofuchs", name = "Infernofuchs", rarity = "Legendary", kind = "quad", size = 3, color = rgb(220, 50, 20), color2 = rgb(255, 210, 60), ears = "pointy", extras = { tail = true, glow = true, sparkle = true } },
			{ id = "lavadrache", name = "Lavadrache", rarity = "Mythic", kind = "dragon", size = 3.8, color = rgb(150, 20, 20), color2 = rgb(255, 140, 30), extras = { glow = true } },
			{ id = "obsidiangolem", name = "Obsidian-Golem", rarity = "Secret", kind = "quad", size = 3.6, color = rgb(25, 20, 30), color2 = rgb(255, 80, 20), ears = "none", material = M.Glass, extras = { spikes = true, glow = true } },
			{ id = "vulkantitan", name = "Vulkan-Titan", rarity = "Ultra", kind = "dragon", size = 4.4, color = rgb(40, 20, 20), color2 = rgb(255, 60, 0), material = M.Basalt, extras = { glow = true, sparkle = true, crown = true } },
		},
	},
	{
		id = "Ozean", name = "Unterwasserwelt", emoji = "🐠", unlockCost = 40000000, powerReq = 250000,
		floor = rgb(215, 200, 150), floorMat = M.Sand, path = rgb(120, 180, 190), pathMat = M.Pebble,
		wall = rgb(60, 120, 150), wallMat = M.Rock, accent = rgb(60, 220, 255), deco = "ocean",
		ambience = { atmo = rgb(60, 150, 210), decay = rgb(20, 70, 130), density = 0.55, haze = 3, tint = rgb(200, 235, 255), sat = 0.1, underwater = true },
		particles = { color = rgb(200, 240, 255), rate = 25, speed = 3, rise = 3 },
		animals = {
			{ id = "clownfisch", name = "Clownfisch", rarity = "Common", kind = "fish", size = 2.4, color = rgb(255, 130, 30), color2 = rgb(255, 255, 255), extras = { stripes = true } },
			{ id = "krabbe", name = "Krabbe", rarity = "Common", m = 1.6, w = 30, kind = "slime", size = 2.4, color = rgb(230, 60, 40), color2 = rgb(255, 160, 120), extras = { claws = true, frogEyes = true } },
			{ id = "schildkroete", name = "Meeresschildkröte", rarity = "Rare", kind = "quad", size = 3, color = rgb(80, 160, 90), color2 = rgb(140, 100, 60), ears = "none", extras = { shell = true } },
			{ id = "qualle", name = "Leuchtqualle", rarity = "Epic", kind = "slime", size = 2.6, color = rgb(255, 120, 220), color2 = rgb(200, 160, 255), material = M.Glass, extras = { tentacles = true, glow = true, float = true } },
			{ id = "delfin", name = "Delfin", rarity = "Legendary", kind = "fish", size = 3.4, color = rgb(110, 160, 220), color2 = rgb(230, 240, 250), extras = { glow = true } },
			{ id = "hai", name = "Hammerhai", rarity = "Mythic", kind = "fish", size = 3.8, color = rgb(120, 130, 145), color2 = rgb(240, 240, 245), extras = { horns = true, sparkle = true } },
			{ id = "krake", name = "Tiefsee-Krake", rarity = "Secret", kind = "slime", size = 3.4, color = rgb(120, 40, 160), color2 = rgb(255, 120, 200), extras = { tentacles = true, glow = true } },
			{ id = "poseidonwal", name = "Poseidon-Wal", rarity = "Ultra", kind = "fish", size = 4.8, color = rgb(30, 70, 170), color2 = rgb(120, 230, 255), extras = { crown = true, glow = true, sparkle = true } },
		},
	},
	{
		id = "Suessigkeiten", name = "Süßigkeitenland", emoji = "🍭", unlockCost = 500000000, powerReq = 1800000,
		floor = rgb(255, 195, 225), floorMat = M.SmoothPlastic, path = rgb(255, 255, 255), pathMat = M.SmoothPlastic,
		wall = rgb(255, 150, 200), wallMat = M.SmoothPlastic, accent = rgb(255, 100, 190), deco = "candy",
		ambience = { atmo = rgb(255, 210, 235), decay = rgb(220, 140, 200), density = 0.28, haze = 1.5, tint = rgb(255, 240, 250), sat = 0.35 },
		particles = { color = rgb(255, 170, 230), rate = 10, speed = 1, rise = 0.5 },
		animals = {
			{ id = "gummibaer", name = "Gummibär", rarity = "Common", kind = "quad", size = 2.6, color = rgb(255, 60, 80), color2 = rgb(255, 150, 160), ears = "round", material = M.Glass, extras = {} },
			{ id = "zuckerhase", name = "Zuckerhase", rarity = "Common", m = 1.6, w = 30, kind = "quad", size = 2.5, color = rgb(255, 170, 220), color2 = rgb(255, 255, 255), ears = "long", extras = { tail = true } },
			{ id = "donutschleim", name = "Donut-Schleim", rarity = "Rare", kind = "slime", size = 2.6, color = rgb(210, 150, 90), color2 = rgb(255, 110, 190), extras = { sprinkles = true } },
			{ id = "lollieinhorn", name = "Lolli-Einhorn", rarity = "Epic", kind = "quad", size = 2.9, color = rgb(255, 255, 255), color2 = rgb(120, 220, 255), ears = "pointy", extras = { horn = true, mane = true, tail = true } },
			{ id = "schokodrache", name = "Schoko-Drache", rarity = "Legendary", kind = "dragon", size = 3.4, color = rgb(110, 65, 35), color2 = rgb(255, 225, 190), extras = { sprinkles = true } },
			{ id = "cupcakekatze", name = "Cupcake-Katze", rarity = "Mythic", kind = "quad", size = 2.9, color = rgb(255, 150, 200), color2 = rgb(255, 250, 240), ears = "pointy", extras = { tail = true, crown = true, sparkle = true } },
			{ id = "zuckerfee", name = "Zuckerwatte-Fee", rarity = "Secret", kind = "bird", size = 2.6, color = rgb(255, 170, 230), color2 = rgb(170, 220, 255), material = M.Neon, extras = { wings = true, halo = true, sparkle = true } },
			{ id = "bonbonkoenig", name = "Bonbon-König", rarity = "Ultra", kind = "quad", size = 3.8, color = rgb(255, 80, 120), color2 = rgb(255, 230, 80), ears = "round", extras = { crown = true, glow = true, sparkle = true } },
		},
	},
	{
		id = "Weltraum", name = "Unendlicher Weltraum", emoji = "🚀", unlockCost = 4000000000, powerReq = 12000000,
		floor = rgb(45, 45, 65), floorMat = M.Slate, path = rgb(90, 95, 130), pathMat = M.DiamondPlate,
		wall = rgb(70, 75, 105), wallMat = M.Metal, accent = rgb(90, 255, 230), deco = "space",
		ambience = { atmo = rgb(70, 60, 130), decay = rgb(20, 15, 50), density = 0.4, haze = 1, tint = rgb(225, 225, 255), sat = 0.2, night = true },
		particles = { color = rgb(200, 220, 255), rate = 12, speed = 0.4, rise = 0.3 },
		animals = {
			{ id = "alien", name = "Alien-Schleim", rarity = "Common", kind = "slime", size = 2.6, color = rgb(110, 255, 90), color2 = rgb(220, 255, 200), material = M.Neon, extras = { antenna = true } },
			{ id = "mondkatze", name = "Mondkatze", rarity = "Common", m = 1.6, w = 30, kind = "quad", size = 2.6, color = rgb(200, 205, 230), color2 = rgb(120, 130, 170), ears = "pointy", extras = { tail = true } },
			{ id = "robohund", name = "Robo-Hund", rarity = "Rare", kind = "quad", size = 2.8, color = rgb(170, 180, 195), color2 = rgb(60, 220, 255), ears = "pointy", material = M.DiamondPlate, extras = { antenna = true, tail = true } },
			{ id = "kometenvogel", name = "Kometenvogel", rarity = "Epic", kind = "bird", size = 2.6, color = rgb(60, 110, 255), color2 = rgb(170, 240, 255), extras = { wings = true, beak = true, sparkle = true } },
			{ id = "astrobaer", name = "Astro-Bär", rarity = "Legendary", kind = "quad", size = 3.2, color = rgb(245, 245, 250), color2 = rgb(255, 130, 40), ears = "round", extras = { helmet = true, glow = true } },
			{ id = "nebuladrache", name = "Nebula-Drache", rarity = "Mythic", kind = "dragon", size = 3.8, color = rgb(120, 50, 200), color2 = rgb(255, 120, 230), material = M.Neon, extras = { sparkle = true } },
			{ id = "schwarzesloch", name = "Schwarzes-Loch-Wesen", rarity = "Secret", kind = "slime", size = 3.2, color = rgb(10, 10, 15), color2 = rgb(170, 80, 255), extras = { halo = true, glow = true } },
			{ id = "galaxiewal", name = "Galaxie-Wal", rarity = "Ultra", kind = "fish", size = 4.6, color = rgb(70, 30, 150), color2 = rgb(255, 150, 255), extras = { sparkle = true, glow = true } },
			{ id = "sternenwaechter", name = "Sternenwächter", rarity = "Eternity", kind = "quad", size = 3.8, color = rgb(255, 255, 255), color2 = rgb(255, 220, 120), ears = "pointy", material = M.Neon, extras = { wings = true, halo = true, sparkle = true, glow = true } },
		},
	},
	{
		id = "Kristall", name = "Magische Kristallwelt", emoji = "💎", unlockCost = 45000000000, powerReq = 80000000,
		floor = rgb(70, 50, 120), floorMat = M.Slate, path = rgb(150, 120, 220), pathMat = M.Glass,
		wall = rgb(90, 60, 150), wallMat = M.Glass, accent = rgb(210, 130, 255), deco = "crystal",
		ambience = { atmo = rgb(190, 150, 255), decay = rgb(80, 40, 140), density = 0.36, haze = 2, tint = rgb(245, 235, 255), sat = 0.35 },
		particles = { color = rgb(220, 170, 255), rate = 14, speed = 0.8, rise = 1 },
		animals = {
			{ id = "kristallhase", name = "Kristallhase", rarity = "Common", kind = "quad", size = 2.5, color = rgb(150, 230, 255), color2 = rgb(230, 250, 255), ears = "long", material = M.Glass, extras = {} },
			{ id = "amethystkatze", name = "Amethyst-Katze", rarity = "Common", m = 1.6, w = 30, kind = "quad", size = 2.6, color = rgb(170, 80, 230), color2 = rgb(230, 190, 255), ears = "pointy", material = M.Glass, extras = { tail = true } },
			{ id = "smaragdschleim", name = "Smaragd-Schleim", rarity = "Rare", kind = "slime", size = 2.6, color = rgb(40, 220, 120), color2 = rgb(180, 255, 210), material = M.Glass, extras = { glow = true } },
			{ id = "prismaeinhorn", name = "Prisma-Einhorn", rarity = "Epic", kind = "quad", size = 3.1, color = rgb(255, 245, 255), color2 = rgb(255, 150, 230), ears = "pointy", extras = { horn = true, mane = true, tail = true, sparkle = true } },
			{ id = "kristalldrache", name = "Kristalldrache", rarity = "Legendary", kind = "dragon", size = 3.8, color = rgb(160, 120, 255), color2 = rgb(220, 250, 255), material = M.Glass, extras = { glow = true } },
			{ id = "diamantgreif", name = "Diamant-Greif", rarity = "Mythic", kind = "bird", size = 3.4, color = rgb(235, 250, 255), color2 = rgb(120, 220, 255), material = M.Glass, extras = { wings = true, beak = true, sparkle = true, glow = true } },
			{ id = "spiegelgeist", name = "Spiegelgeist", rarity = "Secret", kind = "slime", size = 3, color = rgb(240, 245, 255), color2 = rgb(200, 210, 230), material = M.ForceField, extras = { halo = true, glow = true } },
			{ id = "opalphoenix", name = "Opal-Phönix", rarity = "Ultra", kind = "bird", size = 3.6, color = rgb(255, 200, 240), color2 = rgb(120, 255, 230), material = M.Glass, extras = { wings = true, beak = true, crown = true, sparkle = true, glow = true } },
			{ id = "kristallherz", name = "Herz der Kristalle", rarity = "Eternity", kind = "slime", size = 3.6, color = rgb(255, 80, 200), color2 = rgb(255, 255, 255), material = M.Neon, extras = { halo = true, crown = true, sparkle = true, glow = true } },
		},
	},
	{
		id = "Ewigkeit", name = "Himmelsreich der Ewigkeit", emoji = "🌌", unlockCost = 500000000000, powerReq = 550000000,
		floor = rgb(250, 245, 255), floorMat = M.Marble, path = rgb(255, 220, 120), pathMat = M.Foil,
		wall = rgb(240, 235, 255), wallMat = M.Marble, accent = rgb(255, 225, 120), deco = "eternity",
		ambience = { atmo = rgb(255, 215, 240), decay = rgb(120, 80, 200), density = 0.3, haze = 2.2, tint = rgb(255, 245, 255), sat = 0.4 },
		particles = { color = rgb(255, 235, 170), rate = 20, speed = 1, rise = 2 },
		animals = {
			{ id = "sternhund", name = "Sternenhund", rarity = "Common", kind = "quad", size = 2.8, color = rgb(255, 245, 210), color2 = rgb(255, 210, 120), ears = "round", extras = { tail = true, glow = true } },
			{ id = "lichtkatze", name = "Lichtkatze", rarity = "Common", m = 1.6, w = 30, kind = "quad", size = 2.7, color = rgb(255, 255, 240), color2 = rgb(255, 230, 150), ears = "pointy", material = M.Neon, extras = { tail = true } },
			{ id = "engelshase", name = "Engelshase", rarity = "Rare", kind = "quad", size = 2.6, color = rgb(255, 255, 255), color2 = rgb(255, 220, 240), ears = "long", extras = { wings = true, halo = true } },
			{ id = "aurorafuchs", name = "Aurora-Fuchs", rarity = "Epic", kind = "quad", size = 3, color = rgb(120, 255, 210), color2 = rgb(190, 130, 255), ears = "pointy", extras = { tail = true, sparkle = true, glow = true } },
			{ id = "zeitdrache", name = "Zeitdrache", rarity = "Legendary", kind = "dragon", size = 4, color = rgb(255, 205, 60), color2 = rgb(80, 60, 160), material = M.Foil, extras = { glow = true, crown = true } },
			{ id = "kosmosphoenix", name = "Kosmos-Phönix", rarity = "Mythic", kind = "bird", size = 3.8, color = rgb(255, 90, 160), color2 = rgb(255, 230, 90), material = M.Neon, extras = { wings = true, beak = true, sparkle = true, halo = true } },
			{ id = "leerenwaechter", name = "Wächter der Leere", rarity = "Secret", kind = "slime", size = 3.6, color = rgb(15, 5, 30), color2 = rgb(120, 255, 255), extras = { crown = true, glow = true, halo = true } },
			{ id = "urwal", name = "Ur-Wal", rarity = "Ultra", kind = "fish", size = 5, color = rgb(255, 250, 255), color2 = rgb(150, 200, 255), extras = { halo = true, sparkle = true, glow = true } },
			{ id = "ewigkeitsdrache", name = "Ewigkeitsdrache", rarity = "Eternity", kind = "dragon", size = 4.6, color = rgb(255, 255, 255), color2 = rgb(255, 120, 220), material = M.Neon, extras = { crown = true, halo = true, sparkle = true, glow = true, rainbow = true } },
		},
	},
}

-- Event-Tiere (nur waehrend des Vollmond-Events)
Config.EventAnimals = {
	{ id = "mondhase", name = "Mondhase", rarity = "Legendary", incomeFixed = 400, minWorld = 1, kind = "quad", size = 2.6, color = rgb(210, 220, 255), color2 = rgb(255, 250, 200), ears = "long", material = M.Neon, extras = { halo = true, glow = true }, event = "FullMoon" },
	{ id = "werwolf", name = "Werwolf-Welpe", rarity = "Mythic", incomeFixed = 60000, minWorld = 4, kind = "quad", size = 3.2, color = rgb(60, 60, 80), color2 = rgb(255, 240, 120), ears = "pointy", extras = { tail = true, glow = true, sparkle = true }, event = "FullMoon" },
	{ id = "monddrache", name = "Mond-Drache", rarity = "Secret", incomeFixed = 8000000, minWorld = 8, kind = "dragon", size = 4, color = rgb(200, 210, 255), color2 = rgb(90, 90, 160), material = M.Glass, extras = { halo = true, glow = true, sparkle = true }, event = "FullMoon" },
}

---------------------------------------------------------------------------
-- Fussbaelle (power = Schusskraft-Multiplikator, luck = Gluecks-Multiplikator)
---------------------------------------------------------------------------
Config.Balls = {
	{ id = "leder", name = "Lederball", cost = 0, power = 1, luck = 1, color = rgb(255, 255, 255), color2 = rgb(25, 25, 30), style = "classic", trail = rgb(255, 255, 255) },
	{ id = "streifen", name = "Streifenball", cost = 800, power = 1.6, luck = 1.1, color = rgb(255, 255, 255), color2 = rgb(230, 40, 40), style = "stripes", trail = rgb(255, 90, 90) },
	{ id = "flamme", name = "Flammenball", cost = 10000, power = 2.6, luck = 1.2, color = rgb(255, 120, 20), color2 = rgb(255, 230, 60), style = "flame", trail = rgb(255, 140, 30), fx = "fire" },
	{ id = "eis", name = "Eiskristallball", cost = 120000, power = 4.2, luck = 1.35, color = rgb(170, 230, 255), color2 = rgb(255, 255, 255), style = "ice", trail = rgb(150, 220, 255), fx = "sparkle" },
	{ id = "blitz", name = "Blitzball", cost = 1500000, power = 7, luck = 1.5, color = rgb(255, 240, 60), color2 = rgb(40, 40, 60), style = "bolt", trail = rgb(255, 250, 120), fx = "sparkle" },
	{ id = "blase", name = "Ozeanball", cost = 20000000, power = 11, luck = 1.7, color = rgb(40, 170, 255), color2 = rgb(200, 245, 255), style = "bubble", trail = rgb(90, 200, 255), fx = "bubbles" },
	{ id = "bonbon", name = "Bonbonball", cost = 250000000, power = 18, luck = 2, color = rgb(255, 120, 200), color2 = rgb(255, 255, 255), style = "candy", trail = rgb(255, 150, 220), fx = "sparkle" },
	{ id = "planet", name = "Planetenball", cost = 3500000000, power = 30, luck = 2.4, color = rgb(110, 70, 220), color2 = rgb(255, 200, 90), style = "planet", trail = rgb(170, 120, 255), fx = "stars" },
	{ id = "kristall", name = "Kristallball", cost = 50000000000, power = 50, luck = 2.9, color = rgb(220, 160, 255), color2 = rgb(150, 255, 240), style = "crystal", trail = rgb(220, 170, 255), fx = "sparkle" },
	{ id = "ewig", name = "Ewigkeitsball", cost = 700000000000, power = 85, luck = 3.5, color = rgb(255, 255, 255), color2 = rgb(255, 220, 120), style = "eternity", trail = rgb(255, 240, 200), fx = "rainbow" },
	-- Premium (Robux Game Pass). Das Spiel ist ohne Robux voll durchspielbar.
	{ id = "profi", name = "Regenbogen-Profiball", premium = "PremiumBall", cost = 0, power = 12, luck = 2.5, color = rgb(255, 80, 80), color2 = rgb(80, 200, 255), style = "eternity", trail = rgb(255, 255, 255), fx = "rainbow" },
}

---------------------------------------------------------------------------
-- Trainingsmaschine (Level 1-10)
---------------------------------------------------------------------------
Config.Machine = {
	{ rate = 1, cost = 0, name = "Holz-Boxer", color = rgb(150, 105, 65), accent = rgb(220, 60, 60), material = M.Wood },
	{ rate = 3, cost = 300, name = "Stahl-Boxer", color = rgb(150, 155, 165), accent = rgb(255, 120, 40), material = M.Metal },
	{ rate = 8, cost = 4000, name = "Turbo-Boxer", color = rgb(40, 120, 220), accent = rgb(255, 220, 60), material = M.Metal },
	{ rate = 20, cost = 50000, name = "Power-Station", color = rgb(30, 30, 40), accent = rgb(60, 255, 120), material = M.DiamondPlate },
	{ rate = 50, cost = 600000, name = "Hydraulik-Hammer", color = rgb(230, 170, 30), accent = rgb(255, 255, 255), material = M.Metal },
	{ rate = 130, cost = 8000000, name = "Plasma-Schläger", color = rgb(80, 30, 140), accent = rgb(255, 80, 230), material = M.Metal },
	{ rate = 350, cost = 100000000, name = "Kristall-Kraftwerk", color = rgb(150, 220, 255), accent = rgb(255, 255, 255), material = M.Glass },
	{ rate = 900, cost = 1300000000, name = "Titan-Gigant", color = rgb(60, 60, 70), accent = rgb(255, 60, 40), material = M.DiamondPlate },
	{ rate = 2400, cost = 18000000000, name = "Sternen-Reaktor", color = rgb(20, 20, 60), accent = rgb(90, 255, 255), material = M.Neon },
	{ rate = 6500, cost = 250000000000, name = "Ewigkeits-Maschine", color = rgb(255, 230, 150), accent = rgb(255, 120, 220), material = M.Foil },
}
Config.PunchBonus = 0.15 -- Klick-Bonus: Anteil der Rate pro Schlag
Config.MaxPunchesPerSecond = 8

---------------------------------------------------------------------------
-- Upgrades
---------------------------------------------------------------------------
Config.StartSlots = 5
Config.MaxSlots = 15
Config.SlotCosts = { 2000, 25000, 300000, 4000000, 50000000, 700000000, 9000000000, 120000000000, 1600000000000, 20000000000000 }
Config.LuckUpgrade = { perLevel = 0.1, max = 10, baseCost = 5000, growth = 8 }
Config.MoneyUpgrade = { perLevel = 0.1, max = 10, baseCost = 8000, growth = 8 }
Config.SellFactor = 30 -- Verkaufswert = Einkommen/s * 30

---------------------------------------------------------------------------
-- Schuss
---------------------------------------------------------------------------
Config.Shot = {
	BarPeriod = 1.6, -- Sekunden fuer einmal hin und her
	RainbowHalfWidth = 0.022, -- Regenbogen-Bereich: 0.5 +- Wert
	GreenHalfWidth = 0.18, -- Gruener Bereich: 0.5 +- Wert
	RainbowMult = 1.6,
	RainbowLuck = 1.5,
	GreenMin = 0.75,
	RedMin = 0.25,
	RedMax = 0.5,
	MaxLatency = 0.6,
	Cooldown = 1.5,
	CatchTimeout = 35,
}

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
Config.Events = {
	Interval = 30 * 60,
	Duration = 5 * 60,
	StudioFirstDelay = 90, -- im Studio startet das erste Event nach 90 s zum Testen
	Sequence = { "FullMoon", "FullMoon", "GoldRush" },
	FullMoon = { name = "VOLLMOND", emoji = "🌕", luck = 2, eventAnimalChance = 0.2, spawnRateMult = 1.5 },
	GoldRush = { name = "GOLDRAUSCH", emoji = "💰", moneyMult = 2 },
}

---------------------------------------------------------------------------
-- Robux (IDs auf create.roblox.com anlegen und hier eintragen)
---------------------------------------------------------------------------
Config.DevProducts = {
	{ key = "MoneySmall", id = 0, name = "Geldbeutel", desc = "10 Min. Einkommen (mind. 2.000)", price = 25, kind = "money", minutes = 10, min = 2000 },
	{ key = "MoneyBig", id = 0, name = "Geldtresor", desc = "60 Min. Einkommen (mind. 20.000)", price = 99, kind = "money", minutes = 60, min = 20000 },
	{ key = "PowerBoost", id = 0, name = "Kraft-Boost", desc = "+25% Schusskraft sofort", price = 49, kind = "power", percent = 25 },
}
Config.GamePasses = {
	{ key = "PremiumBall", id = 0, name = "Regenbogen-Profiball", desc = "Exklusiver Ball: x12 Kraft, x2,5 Glück", price = 299 },
	{ key = "DoubleMoney", id = 0, name = "2x Geld", desc = "Doppeltes Einkommen für immer", price = 399 },
	{ key = "VIPLuck", id = 0, name = "VIP-Glück", desc = "x1,5 Glück bei jedem Schuss", price = 249 },
	{ key = "ExtraSlots", id = 0, name = "+3 Tier-Plätze", desc = "3 Tiere mehr ausrüsten", price = 199 },
}

---------------------------------------------------------------------------
-- Sounds (eingebaute Roblox-Sounds) und Musik
-- Musik: Lade passende Musik aus dem Creator Store und trage die ID ein,
-- z.B. "rbxassetid://1234567890". Leer = keine Musik.
---------------------------------------------------------------------------
Config.Sounds = {
	Kick = "rbxasset://sounds/action_jump_land.mp3",
	Bounce = "rbxasset://sounds/action_jump_land.mp3",
	Catch = "rbxasset://sounds/electronicpingshort.wav",
	Splash = "rbxasset://sounds/impact_water.mp3",
	Click = "rbxasset://sounds/electronicpingshort.wav",
}
Config.Music = { Hub = "", Event = "" }
for _, w in ipairs(Config.Worlds) do
	Config.Music[w.id] = ""
end

---------------------------------------------------------------------------
-- Abgeleitete Tabellen
---------------------------------------------------------------------------
Config.WorldBase = {}
Config.AnimalById = {}
Config.AllAnimals = {}
for k, world in ipairs(Config.Worlds) do
	world.index = k
	Config.WorldBase[k] = 3 ^ (k - 1)
	for _, a in ipairs(world.animals) do
		local rarity = Config.Rarities[a.rarity]
		a.world = k
		a.income = math.floor(Config.WorldBase[k] * rarity.mult * (a.m or 1) + 0.5)
		a.weight = a.w or rarity.weight
		Config.AnimalById[a.id] = a
		table.insert(Config.AllAnimals, a)
	end
end
for _, a in ipairs(Config.EventAnimals) do
	a.world = 0
	a.income = a.incomeFixed
	a.weight = Config.Rarities[a.rarity].weight
	Config.AnimalById[a.id] = a
	table.insert(Config.AllAnimals, a)
end

Config.BallById = {}
for i, b in ipairs(Config.Balls) do
	b.index = i
	Config.BallById[b.id] = b
end

Config.ProductByKey = {}
for _, p in ipairs(Config.DevProducts) do
	Config.ProductByKey[p.key] = p
end
for _, p in ipairs(Config.GamePasses) do
	p.isPass = true
	Config.ProductByKey[p.key] = p
end

return Config
