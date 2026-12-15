--[[
	Bases: Jeder Spieler bekommt eine Base mit Sockeln.
	Platzierte Pets bringen jede Sekunde Coins.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local PetModels = require(ReplicatedStorage:WaitForChild("PetModels"))

local BaseService = {}

local Data, Remotes, Map

local function plotOf(player)
	local rt = Data.Runtime(player)
	return rt and rt.Plot and Map.Plots[rt.Plot]
end

local function findPet(prof, uid)
	for _, pet in ipairs(prof.Pets) do
		if pet.u == uid then
			return pet
		end
	end
	return nil
end

local function petAtSlot(prof, slot)
	for _, pet in ipairs(prof.Pets) do
		if pet.s == slot then
			return pet
		end
	end
	return nil
end

local function freeSlot(prof)
	for slot = 1, Config.PedestalsPerPlot do
		if not petAtSlot(prof, slot) then
			return slot
		end
	end
	return nil
end

local function recalcIncome(player)
	local prof = Data.Get(player)
	local rt = Data.Runtime(player)
	if not prof or not rt then
		return
	end
	local sum = 0
	for _, pet in ipairs(prof.Pets) do
		if pet.s > 0 then
			local def = Config.PetByName[pet.n]
			if def then
				sum = sum + def.income
			end
		end
	end
	rt.Income = sum * Data.CoinMultiplier(player)
end

local function updatePrompts(plot, prof)
	for slot, ped in ipairs(plot.pedestals) do
		local pet = prof and petAtSlot(prof, slot)
		ped.prompt.ActionText = pet and "Pet entfernen" or "Pet platzieren"
		ped.prompt.ObjectText = pet and pet.n or ("Sockel " .. slot)
	end
end

function BaseService.RefreshDisplays(player)
	local plot = plotOf(player)
	local prof = Data.Get(player)
	if not plot or not prof then
		return
	end
	for _, m in pairs(plot.displays) do
		m:Destroy()
	end
	plot.displays = {}
	for _, pet in ipairs(prof.Pets) do
		if pet.s > 0 and plot.pedestals[pet.s] then
			local def = Config.PetByName[pet.n]
			local ped = plot.pedestals[pet.s]
			local model = PetModels.Build(def, { display = true })
			local y = ped.top.Y + PetModels.GroundOffset(def)
			model:PivotTo(CFrame.new(ped.top.X, y, ped.top.Z) * CFrame.Angles(0, math.rad(180), 0))
			model:SetAttribute("SpinSpeed", 0.6)
			game:GetService("CollectionService"):AddTag(model, "Spin")
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.fromOffset(140, 40)
			bb.StudsOffset = Vector3.new(0, def.size * 0.9 + 1, 0)
			bb.MaxDistance = 80
			bb.LightInfluence = 0
			bb.Adornee = model.PrimaryPart
			local t = Instance.new("TextLabel")
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundTransparency = 1
			t.Text = def.name .. "\n+" .. Config.Format(def.income * Data.CoinMultiplier(player)) .. "/s"
			t.TextColor3 = Config.Rarities[def.rarity].color
			t.TextScaled = true
			t.Font = Enum.Font.FredokaOne
			local s = Instance.new("UIStroke")
			s.Thickness = 2
			s.Parent = t
			t.Parent = bb
			bb.Parent = model
			model.Parent = plot.model
			plot.displays[pet.s] = model
		end
	end
	updatePrompts(plot, prof)
	recalcIncome(player)
end

local function changed(player)
	BaseService.RefreshDisplays(player)
	Data.Sync(player, true)
end

function BaseService.Place(player, uid, slot)
	local prof = Data.Get(player)
	if not prof then
		return
	end
	local pet = findPet(prof, uid)
	if not pet or pet.s > 0 then
		return
	end
	slot = slot or freeSlot(prof)
	if not slot then
		Data.Notify(player, "Alle Sockel sind belegt! Entferne zuerst ein Pet.", Color3.fromRGB(255, 160, 80))
		return
	end
	if petAtSlot(prof, slot) then
		return
	end
	pet.s = slot
	changed(player)
end

function BaseService.Remove(player, uid)
	local prof = Data.Get(player)
	local pet = prof and findPet(prof, uid)
	if pet and pet.s > 0 then
		pet.s = 0
		changed(player)
	end
end

function BaseService.Sell(player, uid)
	local prof = Data.Get(player)
	if not prof then
		return
	end
	for i, pet in ipairs(prof.Pets) do
		if pet.u == uid then
			local def = Config.PetByName[pet.n]
			local value = def.income * Config.SellMultiplier
			table.remove(prof.Pets, i)
			Data.AddCoins(player, value)
			Data.Notify(player, def.name .. " verkauft: +" .. Config.Format(value) .. " Coins", Color3.fromRGB(255, 220, 90))
			changed(player)
			return
		end
	end
end

-- Platziert die besten Pets (hoechstes Einkommen) auf alle Sockel
function BaseService.PlaceBest(player)
	local prof = Data.Get(player)
	if not prof then
		return
	end
	local sorted = {}
	for _, pet in ipairs(prof.Pets) do
		pet.s = 0
		table.insert(sorted, pet)
	end
	table.sort(sorted, function(a, b)
		return Config.PetByName[a.n].income > Config.PetByName[b.n].income
	end)
	for i = 1, math.min(Config.PedestalsPerPlot, #sorted) do
		sorted[i].s = i
	end
	changed(player)
	Data.Notify(player, "✨ Beste Pets platziert!", Color3.fromRGB(140, 255, 160))
end

-- Wird nach einem Fang aufgerufen: platziert automatisch, wenn ein Sockel frei ist
function BaseService.AutoPlaceIfFree(player, uid)
	local prof = Data.Get(player)
	if prof and freeSlot(prof) then
		local pet = findPet(prof, uid)
		if pet then
			pet.s = freeSlot(prof)
			BaseService.RefreshDisplays(player)
		end
	end
end

function BaseService.AssignPlot(player)
	for _, plot in ipairs(Map.Plots) do
		if not plot.owner then
			plot.owner = player
			plot.label.Text = player.DisplayName .. "s Base"
			Data.Runtime(player).Plot = plot.index
			BaseService.RefreshDisplays(player)
			return plot
		end
	end
	Data.Notify(player, "Alle Bases sind belegt.", Color3.fromRGB(255, 120, 120))
	return nil
end

function BaseService.ReleasePlot(player)
	for _, plot in ipairs(Map.Plots) do
		if plot.owner == player then
			plot.owner = nil
			plot.label.Text = "Freie Base"
			for _, m in pairs(plot.displays) do
				m:Destroy()
			end
			plot.displays = {}
			updatePrompts(plot, nil)
		end
	end
end

function BaseService.Init(map, data, remotes)
	Map, Data, Remotes = map, data, remotes

	-- Sockel-Prompts
	for _, plot in ipairs(Map.Plots) do
		for slot, ped in ipairs(plot.pedestals) do
			ped.prompt.Triggered:Connect(function(player)
				if plot.owner ~= player then
					Data.Notify(player, "Das ist nicht deine Base!", Color3.fromRGB(255, 120, 120), "notyours")
					return
				end
				local prof = Data.Get(player)
				local current = petAtSlot(prof, slot)
				if current then
					BaseService.Remove(player, current.u)
					return
				end
				-- bestes nicht platziertes Pet waehlen
				local best
				for _, pet in ipairs(prof.Pets) do
					if pet.s == 0 and (not best or Config.PetByName[pet.n].income > Config.PetByName[best.n].income) then
						best = pet
					end
				end
				if best then
					BaseService.Place(player, best.u, slot)
				else
					Data.Notify(player, "Keine freien Pets! Schieße Pets in den Arenen ab.", Color3.fromRGB(255, 200, 80), "nopets")
				end
			end)
		end
	end

	Remotes.PetAction.OnServerEvent:Connect(function(player, action, uid)
		if action == "place" and type(uid) == "number" then
			BaseService.Place(player, uid)
		elseif action == "remove" and type(uid) == "number" then
			BaseService.Remove(player, uid)
		elseif action == "sell" and type(uid) == "number" then
			BaseService.Sell(player, uid)
		elseif action == "placeBest" then
			BaseService.PlaceBest(player)
		end
	end)

	-- Einkommen jede Sekunde
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local rt = Data.Runtime(player)
				if rt and rt.Income > 0 then
					Data.AddCoins(player, rt.Income)
					Data.Sync(player, false)
				end
			end
		end
	end)
end

BaseService.RecalcIncome = recalcIncome

return BaseService
