--[[
	Reine Spiel-Logik ohne Roblox-Dienste (dadurch testbar):
	Timing-Leiste, Schussdistanz, Glueck, Tier- und Variantenwurf, Kosten, Einkommen.
	"rand" ist immer eine Funktion, die eine Zahl in [0, 1) liefert.
]]

local Config
if script then
	Config = require(script.Parent:WaitForChild("Config"))
else
	Config = require("Config") -- nur fuer Tests ausserhalb von Roblox
end

local Economy = {}

local function clamp(x, a, b)
	if x < a then
		return a
	elseif x > b then
		return b
	end
	return x
end

---------------------------------------------------------------------------
-- Timing-Leiste
---------------------------------------------------------------------------
-- Position der Markierung (0..1), Dreieckswelle
function Economy.BarPosition(elapsed, period)
	local phase = (elapsed / period) % 1
	if phase < 0.5 then
		return phase * 2
	end
	return 2 - phase * 2
end

-- Gibt Multiplikator, Zone ("rainbow" | "green" | "red") und Qualitaet 0..1 zurueck
function Economy.TimingResult(pos)
	local S = Config.Shot
	local off = math.abs(pos - 0.5)
	if off <= S.RainbowHalfWidth then
		return S.RainbowMult, "rainbow", 1
	elseif off <= S.GreenHalfWidth then
		local q = 1 - (off - S.RainbowHalfWidth) / (S.GreenHalfWidth - S.RainbowHalfWidth)
		return S.GreenMin + (1 - S.GreenMin) * q, "green", q
	end
	local q = 1 - (off - S.GreenHalfWidth) / (0.5 - S.GreenHalfWidth)
	return S.RedMin + (S.RedMax - S.RedMin) * clamp(q, 0, 1), "red", 0
end

---------------------------------------------------------------------------
-- Distanz
---------------------------------------------------------------------------
-- Hoechste Welt, die mit dieser effektiven Kraft erreichbar ist
function Economy.WorldForPower(power)
	local best = 1
	for k, w in ipairs(Config.Worlds) do
		if power >= w.powerReq then
			best = k
		end
	end
	return best
end

-- Zieldistanz (ab Schusslinie) fuer eine effektive Kraft.
-- maxWorld = hoechste freigeschaltete Welt. Gibt distanz, welt, gebremst zurueck.
function Economy.DistanceForPower(power, maxWorld, rand)
	local L = Config.Layout
	local n = #Config.Worlds
	local k = Economy.WorldForPower(power)
	local lower = Config.Worlds[k].powerReq
	local upper = (k < n) and Config.Worlds[k + 1].powerReq or (Config.Worlds[n].powerReq * 6.0)
	local frac
	if k == 1 then
		frac = math.log(1 + power) / math.log(1 + upper)
	else
		frac = math.log(power / lower) / math.log(upper / lower)
	end
	frac = clamp(frac + (rand() - 0.5) * 0.08, 0, 1)
	local capped = false
	if k > maxWorld then
		k = maxWorld
		frac = 0.85 + rand() * 0.1
		capped = true
	end
	local margin = 18
	local d = Config.WorldStartDistance(k) + margin + frac * (L.WorldLength - margin * 2)
	return d, k, capped
end

-- Welt-Index fuer eine Distanz (0 = keine Welt / Korridor)
function Economy.WorldAtDistance(d)
	local L = Config.Layout
	for k = 1, #Config.Worlds do
		local s = Config.WorldStartDistance(k)
		if d >= s and d <= s + L.WorldLength then
			return k
		end
	end
	return 0
end

---------------------------------------------------------------------------
-- Glueck, Tiere, Varianten
---------------------------------------------------------------------------
function Economy.LuckWeight(baseWeight, rarityKey, luck)
	local order = Config.Rarities[rarityKey].order
	return baseWeight * (luck ^ ((order - 1) * 0.35))
end

function Economy.EventAnimalsFor(worldIndex, eventName)
	local list = {}
	for _, a in ipairs(Config.EventAnimals) do
		if a.event == eventName and worldIndex >= a.minWorld then
			table.insert(list, a)
		end
	end
	return list
end

-- Wuerfelt ein Tier fuer eine Welt
function Economy.RollAnimal(worldIndex, luck, rand, eventName)
	local world = Config.Worlds[worldIndex]
	local pool = world.animals
	if eventName then
		local ev = Config.Events[eventName]
		local eventList = Economy.EventAnimalsFor(worldIndex, eventName)
		if ev and ev.eventAnimalChance and #eventList > 0 and rand() < ev.eventAnimalChance then
			pool = eventList
		end
	end
	local total = 0
	local weights = {}
	for i, a in ipairs(pool) do
		weights[i] = Economy.LuckWeight(a.weight, a.rarity, luck)
		total = total + weights[i]
	end
	local r = rand() * total
	for i, a in ipairs(pool) do
		r = r - weights[i]
		if r <= 0 then
			return a
		end
	end
	return pool[#pool]
end

function Economy.RollVariant(luck, rand)
	local V = Config.Variants
	local scale = math.sqrt(math.max(1, luck))
	local pRainbow = math.min(0.05, V.Rainbow.chance * scale)
	local pDiamond = math.min(0.2, V.Diamond.chance * scale)
	local r = rand()
	if r < pRainbow then
		return "Rainbow"
	end
	r = r - pRainbow
	if r < pDiamond then
		return "Diamond"
	end
	r = r - pDiamond
	if r < V.Gold.chance then
		return "Gold"
	end
	r = r - V.Gold.chance
	if r < V.Silver.chance then
		return "Silver"
	end
	return "Normal"
end

---------------------------------------------------------------------------
-- Einkommen + Kosten
---------------------------------------------------------------------------
function Economy.AnimalIncome(animalId, variant)
	local a = Config.AnimalById[animalId]
	local v = Config.Variants[variant or "Normal"]
	if not a or not v then
		return 0
	end
	return a.income * v.mult
end

function Economy.Key(animalId, variant)
	return animalId .. "|" .. (variant or "Normal")
end

function Economy.SplitKey(key)
	local id, variant = string.match(key, "^([^|]+)|(.+)$")
	return id, variant
end

function Economy.SlotCount(profile, passes)
	local n = Config.StartSlots + (profile.SlotLevel or 0)
	if passes and passes.ExtraSlots then
		n = n + 3
	end
	return n
end

function Economy.SlotCost(level)
	return Config.SlotCosts[level + 1]
end

function Economy.LuckCost(level)
	local U = Config.LuckUpgrade
	if level >= U.max then
		return nil
	end
	return math.floor(U.baseCost * (U.growth ^ level))
end

function Economy.MoneyCost(level)
	local U = Config.MoneyUpgrade
	if level >= U.max then
		return nil
	end
	return math.floor(U.baseCost * (U.growth ^ level))
end

function Economy.MachineCost(level)
	local nextLevel = Config.Machine[level + 1]
	return nextLevel and nextLevel.cost or nil
end

function Economy.IncomeMultiplier(profile, passes, eventName)
	local m = 1 + (profile.MoneyLevel or 0) * Config.MoneyUpgrade.perLevel
	if passes and passes.DoubleMoney then
		m = m * 2
	end
	if eventName == "GoldRush" then
		m = m * Config.Events.GoldRush.moneyMult
	end
	return m
end

function Economy.TotalLuck(profile, passes, ball, rainbowHit, eventName)
	local l = (ball and ball.luck or 1) * (1 + (profile.LuckLevel or 0) * Config.LuckUpgrade.perLevel)
	if passes and passes.VIPLuck then
		l = l * 1.5
	end
	if rainbowHit then
		l = l * Config.Shot.RainbowLuck
	end
	if eventName == "FullMoon" then
		l = l * Config.Events.FullMoon.luck
	end
	return l
end

-- Einkommen der ausgeruesteten Tiere (ohne Multiplikator)
function Economy.EquippedIncome(profile)
	local sum = 0
	for _, key in ipairs(profile.Equipped or {}) do
		local id, variant = Economy.SplitKey(key)
		sum = sum + Economy.AnimalIncome(id, variant)
	end
	return sum
end

-- Sortierte Liste der besten Tiere fuer die freien Plaetze
function Economy.BestEquip(profile, slots)
	local list = {}
	for key, count in pairs(profile.Inventory or {}) do
		local id, variant = Economy.SplitKey(key)
		local income = Economy.AnimalIncome(id, variant)
		for _ = 1, count do
			table.insert(list, { key = key, income = income })
		end
	end
	table.sort(list, function(a, b)
		if a.income == b.income then
			return a.key < b.key
		end
		return a.income > b.income
	end)
	local result = {}
	for i = 1, math.min(slots, #list) do
		result[i] = list[i].key
	end
	return result
end

return Economy
