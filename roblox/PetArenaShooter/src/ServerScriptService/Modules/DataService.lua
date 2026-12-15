--[[
	Spielerdaten: Laden, Speichern (DataStore), Leaderstats, Sync zum Client.
	Im Studio muss "Studio Access to API Services" aktiviert sein, damit gespeichert wird.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local DataService = {}

local store
pcall(function()
	store = DataStoreService:GetDataStore(Config.SaveKey)
end)

local profiles = {}
local runtime = {}
local remotes

local function defaultProfile()
	return {
		Coins = Config.StartCoins,
		Range = Config.StartRange,
		Pets = {}, -- { u = uid, n = petName, s = slot (0 = nicht platziert) }
		NextUid = 1,
		Weapons = { [Config.Weapons[1].name] = true },
		Equipped = Config.Weapons[1].name,
		Unlocked = { ["1"] = true },
		Kills = 0,
		Receipts = {},
	}
end

local function reconcile(p)
	for k, v in pairs(defaultProfile()) do
		if p[k] == nil then
			p[k] = v
		end
	end
	-- Unbekannte Pets (z.B. nach Config-Aenderung) entfernen
	local clean = {}
	for _, pet in ipairs(p.Pets) do
		if Config.PetByName[pet.n] then
			table.insert(clean, pet)
		end
	end
	p.Pets = clean
	if not Config.WeaponByName[p.Equipped] then
		p.Equipped = Config.Weapons[1].name
	end
	return p
end

function DataService.SetRemotes(r)
	remotes = r
end

function DataService.Get(player)
	return profiles[player]
end

function DataService.Runtime(player)
	return runtime[player]
end

function DataService.Load(player)
	local data
	local loadFailed = false
	if store then
		loadFailed = true
		for _ = 1, 3 do
			local ok, res = pcall(function()
				return store:GetAsync("u_" .. player.UserId)
			end)
			if ok then
				data = res
				loadFailed = false
				break
			end
			warn("[Data] Laden fehlgeschlagen: " .. tostring(res))
			task.wait(1.5)
		end
	end
	if type(data) ~= "table" then
		data = defaultProfile()
	end
	profiles[player] = reconcile(data)
	runtime[player] = {
		Passes = {},
		Income = 0,
		LastShot = 0,
		LastNotify = {},
		NoSave = loadFailed, -- nie ueberschreiben, wenn das Laden fehlschlug
	}

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local coins = Instance.new("StringValue")
	coins.Name = "Coins"
	coins.Parent = ls
	local range = Instance.new("StringValue")
	range.Name = "Reichweite"
	range.Parent = ls
	local pets = Instance.new("IntValue")
	pets.Name = "Abschüsse"
	pets.Parent = ls
	ls.Parent = player
	return profiles[player]
end

function DataService.Save(player)
	local prof = profiles[player]
	local rt = runtime[player]
	if not prof or not store or (rt and rt.NoSave) then
		return
	end
	local ok, err = pcall(function()
		store:SetAsync("u_" .. player.UserId, prof)
	end)
	if not ok then
		warn("[Data] Speichern fehlgeschlagen: " .. tostring(err))
	end
end

function DataService.Release(player)
	DataService.Save(player)
	profiles[player] = nil
	runtime[player] = nil
end

function DataService.IsArenaUnlocked(player, i)
	local prof = profiles[player]
	return prof ~= nil and prof.Unlocked[tostring(i)] == true
end

function DataService.CoinMultiplier(player)
	local rt = runtime[player]
	return (rt and rt.Passes.DoubleCoins) and 2 or 1
end

function DataService.AddCoins(player, amount)
	local prof = profiles[player]
	if prof then
		prof.Coins = prof.Coins + amount
	end
end

function DataService.SpendCoins(player, amount)
	local prof = profiles[player]
	if prof and prof.Coins >= amount then
		prof.Coins = prof.Coins - amount
		return true
	end
	return false
end

-- Fuegt ein Pet ins Inventar ein. Gibt uid zurueck oder nil wenn voll.
function DataService.AddPet(player, petName)
	local prof = profiles[player]
	if not prof or #prof.Pets >= Config.MaxPets then
		return nil
	end
	local uid = prof.NextUid
	prof.NextUid = uid + 1
	table.insert(prof.Pets, { u = uid, n = petName, s = 0 })
	return uid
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
	local prof = profiles[player]
	local rt = runtime[player]
	if not prof or not rt then
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Coins.Value = Config.Format(prof.Coins)
		ls["Reichweite"].Value = Config.Format(prof.Range)
		ls["Abschüsse"].Value = prof.Kills
	end
	if not remotes then
		return
	end
	if full then
		remotes.Snapshot:FireClient(player, {
			full = true,
			Coins = prof.Coins,
			Range = prof.Range,
			Income = rt.Income,
			Pets = prof.Pets,
			Weapons = prof.Weapons,
			Equipped = prof.Equipped,
			Unlocked = prof.Unlocked,
			Passes = rt.Passes,
			Plot = rt.Plot,
			Kills = prof.Kills,
		})
	else
		remotes.Snapshot:FireClient(player, {
			full = false,
			Coins = prof.Coins,
			Range = prof.Range,
			Income = rt.Income,
			Kills = prof.Kills,
		})
	end
end

function DataService.StartAutosave()
	task.spawn(function()
		while true do
			task.wait(90)
			for _, player in ipairs(Players:GetPlayers()) do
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
