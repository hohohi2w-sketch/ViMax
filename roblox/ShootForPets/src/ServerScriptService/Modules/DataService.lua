--[[
	Spielerdaten: Laden/Speichern (DataStore), Autosave, Leaderstats, Sync zum Client.
	Im Studio: Spieleinstellungen -> Sicherheit -> "Studio-Zugriff auf API-Dienste" aktivieren.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Util = require(Shared:WaitForChild("Util"))

local DataService = {}

local store
pcall(function()
	store = DataStoreService:GetDataStore(Config.SaveKey)
end)

local profiles = {}
local runtime = {}
local remotes
local getEvent = function()
	return nil
end

local function defaultProfile()
	return {
		Version = 1,
		Money = Config.StartMoney,
		Power = Config.StartPower,
		Inventory = {},
		Equipped = {},
		Discovered = {},
		Balls = { leder = true },
		Ball = "leder",
		MachineLevel = 1,
		SlotLevel = 0,
		LuckLevel = 0,
		MoneyLevel = 0,
		MaxWorld = 1,
		Stats = { Catches = 0, Shots = 0, Rainbow = 0, Playtime = 0 },
		Receipts = {},
	}
end

local function reconcile(p)
	local def = defaultProfile()
	for k, v in pairs(def) do
		if p[k] == nil then
			p[k] = v
		end
	end
	for k, v in pairs(def.Stats) do
		if p.Stats[k] == nil then
			p.Stats[k] = v
		end
	end
	-- unbekannte Tiere / Baelle entfernen (z.B. nach Config-Aenderungen)
	for key in pairs(p.Inventory) do
		local id = Economy.SplitKey(key)
		if not id or not Config.AnimalById[id] then
			p.Inventory[key] = nil
		end
	end
	local eq = {}
	for _, key in ipairs(p.Equipped) do
		if p.Inventory[key] then
			table.insert(eq, key)
		end
	end
	p.Equipped = eq
	if not Config.BallById[p.Ball] then
		p.Ball = "leder"
	end
	p.MachineLevel = math.clamp(p.MachineLevel, 1, #Config.Machine)
	p.MaxWorld = math.clamp(p.MaxWorld, 1, #Config.Worlds)
	return p
end

function DataService.SetRemotes(r)
	remotes = r
end

function DataService.SetEventGetter(fn)
	getEvent = fn
end

function DataService.Get(player)
	return profiles[player]
end

function DataService.Runtime(player)
	return runtime[player]
end

function DataService.Load(player)
	local data
	local failed = false
	if store then
		failed = true
		for _ = 1, 3 do
			local ok, res = pcall(function()
				return store:GetAsync("p_" .. player.UserId)
			end)
			if ok then
				data = res
				failed = false
				break
			end
			warn("[ShootForPets] Laden fehlgeschlagen: " .. tostring(res))
			task.wait(1)
		end
	end
	if type(data) ~= "table" then
		data = defaultProfile()
	end
	profiles[player] = reconcile(data)
	runtime[player] = {
		Passes = {}, Income = 0, NoSave = failed, LastNotify = {},
		Charge = nil, ActiveBall = nil, LastShot = 0,
		Training = false, PunchWindow = 0, PunchCount = 0,
	}
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	for _, name in ipairs({ "Geld", "Kraft", "Index" }) do
		local v = Instance.new("StringValue")
		v.Name = name
		v.Parent = ls
	end
	ls.Parent = player
	return profiles[player]
end

function DataService.Save(player)
	local prof, rt = profiles[player], runtime[player]
	if not prof or not store or (rt and rt.NoSave) then
		return
	end
	local ok, err = pcall(function()
		store:SetAsync("p_" .. player.UserId, prof)
	end)
	if not ok then
		warn("[ShootForPets] Speichern fehlgeschlagen: " .. tostring(err))
	end
end

function DataService.Release(player)
	DataService.Save(player)
	profiles[player] = nil
	runtime[player] = nil
end

---------------------------------------------------------------------------
-- Hilfen
---------------------------------------------------------------------------
function DataService.SlotCount(player)
	local prof, rt = profiles[player], runtime[player]
	return prof and Economy.SlotCount(prof, rt and rt.Passes) or Config.StartSlots
end

function DataService.Ball(player)
	local prof = profiles[player]
	return prof and Config.BallById[prof.Ball] or Config.Balls[1]
end

function DataService.Luck(player, rainbowHit)
	local prof, rt = profiles[player], runtime[player]
	if not prof then
		return 1
	end
	return Economy.TotalLuck(prof, rt.Passes, DataService.Ball(player), rainbowHit, getEvent())
end

function DataService.RecalcIncome(player)
	local prof, rt = profiles[player], runtime[player]
	if not prof or not rt then
		return 0
	end
	rt.Income = Economy.EquippedIncome(prof) * Economy.IncomeMultiplier(prof, rt.Passes, getEvent())
	return rt.Income
end

function DataService.AddMoney(player, amount)
	local prof = profiles[player]
	if prof then
		prof.Money = prof.Money + amount
	end
end

function DataService.Spend(player, amount)
	local prof = profiles[player]
	if prof and amount and prof.Money >= amount then
		prof.Money = prof.Money - amount
		return true
	end
	return false
end

-- Fuegt ein Tier hinzu, gibt "neu entdeckt" (Tier) und "neue Variante" zurueck
function DataService.AddAnimal(player, animalId, variant)
	local prof = profiles[player]
	if not prof then
		return false, false
	end
	local key = Economy.Key(animalId, variant)
	prof.Inventory[key] = (prof.Inventory[key] or 0) + 1
	local disc = prof.Discovered[animalId]
	local isNew = disc == nil
	if not disc then
		disc = {}
		prof.Discovered[animalId] = disc
	end
	local newVariant = not disc[variant]
	disc[variant] = true
	prof.Stats.Catches = prof.Stats.Catches + 1
	-- automatisch ausruesten, wenn ein Platz frei ist oder das neue Tier besser ist
	local slots = DataService.SlotCount(player)
	if #prof.Equipped < slots then
		table.insert(prof.Equipped, key)
	else
		local income = Economy.AnimalIncome(animalId, variant)
		local worstI, worstV = nil, math.huge
		for i, k in ipairs(prof.Equipped) do
			local id, v = Economy.SplitKey(k)
			local inc = Economy.AnimalIncome(id, v)
			if inc < worstV then
				worstI, worstV = i, inc
			end
		end
		if worstI and income > worstV then
			prof.Equipped[worstI] = key
		end
	end
	return isNew, newVariant
end

function DataService.DiscoveredCount(prof)
	local n = 0
	for _ in pairs(prof.Discovered) do
		n = n + 1
	end
	return n
end

function DataService.Notify(player, text, color, throttleKey)
	local rt = runtime[player]
	if throttleKey and rt then
		local last = rt.LastNotify[throttleKey]
		if last and os.clock() - last < 2.5 then
			return
		end
		rt.LastNotify[throttleKey] = os.clock()
	end
	if remotes then
		remotes.Notify:FireClient(player, text, color)
	end
end

function DataService.Sync(player, full)
	local prof, rt = profiles[player], runtime[player]
	if not prof or not rt then
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Geld.Value = Util.Format(prof.Money)
		ls.Kraft.Value = Util.Format(prof.Power)
		ls.Index.Value = DataService.DiscoveredCount(prof) .. "/" .. #Config.AllAnimals
	end
	if not remotes then
		return
	end
	local payload = {
		full = full == true,
		Money = prof.Money,
		Power = prof.Power,
		Income = rt.Income,
		Training = rt.Training,
	}
	if full then
		payload.Inventory = prof.Inventory
		payload.Equipped = prof.Equipped
		payload.Discovered = prof.Discovered
		payload.Balls = prof.Balls
		payload.Ball = prof.Ball
		payload.MachineLevel = prof.MachineLevel
		payload.SlotLevel = prof.SlotLevel
		payload.LuckLevel = prof.LuckLevel
		payload.MoneyLevel = prof.MoneyLevel
		payload.MaxWorld = prof.MaxWorld
		payload.Stats = prof.Stats
		payload.Passes = rt.Passes
		payload.Plot = rt.Plot
		payload.Slots = DataService.SlotCount(player)
	end
	remotes.Data:FireClient(player, payload)
end

function DataService.StartAutosave()
	task.spawn(function()
		while true do
			task.wait(60)
			for _, player in ipairs(Players:GetPlayers()) do
				local prof = profiles[player]
				if prof then
					prof.Stats.Playtime = prof.Stats.Playtime + 60
				end
				task.spawn(DataService.Save, player)
			end
		end
	end)
	game:BindToClose(function()
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(DataService.Save, player)
		end
		task.wait(3)
	end)
end

return DataService
