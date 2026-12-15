--[[
	Spieler-Basen: Zuweisung, Gehege-Tiere, Ausstellung (Top 3), Geldzaehler,
	Anzeige der ausgeruesteten Tiere, Einkommen pro Sekunde, Ausruesten/Verkaufen.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Util = require(Shared:WaitForChild("Util"))
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))

local BaseService = {}
local Data, Remotes, Map

local function plotOf(player)
	local rt = Data.Runtime(player)
	return rt and rt.Plot and Map.Plots[rt.Plot]
end

local function variantLabel(v)
	return v ~= "Normal" and (" [" .. Config.Variants[v].label .. "]") or ""
end

local function clearDisplays(plot)
	for _, m in ipairs(plot.displays) do
		m:Destroy()
	end
	plot.displays = {}
end

local function updateBoards(player)
	local plot, prof, rt = plotOf(player), Data.Get(player), Data.Runtime(player)
	if not plot or not prof then
		return
	end
	plot.moneyLabel.Text = "💰 " .. Util.Format(prof.Money) .. "\n+" .. Util.Format(rt.Income) .. "/s"
	local lines = { "🐾 Ausgerüstet " .. #prof.Equipped .. "/" .. Data.SlotCount(player) }
	for _, key in ipairs(prof.Equipped) do
		local id, v = Economy.SplitKey(key)
		local def = Config.AnimalById[id]
		if def then
			table.insert(lines, "• " .. def.name .. variantLabel(v) .. "  +" .. Util.Format(Economy.AnimalIncome(id, v)) .. "/s")
		end
	end
	if #prof.Equipped == 0 then
		table.insert(lines, "(noch keine Tiere)")
	end
	plot.equipLabel.Text = table.concat(lines, "\n")
end

function BaseService.RefreshPlot(player)
	local plot, prof = plotOf(player), Data.Get(player)
	if not plot or not prof then
		return
	end
	clearDisplays(plot)
	-- Gehege: ausgeruestete Tiere (der Client laesst sie herumlaufen)
	local area = plot.penArea
	local rng = Random.new()
	for i, key in ipairs(prof.Equipped) do
		local id, v = Economy.SplitKey(key)
		local def = Config.AnimalById[id]
		if def then
			local model = AnimalModels.Create(def, v)
			local offset = Vector3.new(rng:NextNumber(-0.45, 0.45) * area.Size.X, 0, rng:NextNumber(-0.45, 0.45) * area.Size.Z)
			local pos = area.CFrame:PointToWorldSpace(offset)
			model:PivotTo(CFrame.new(pos.X, 0.7 + AnimalModels.GroundOffset(def), pos.Z) * CFrame.Angles(0, rng:NextNumber() * 6.28, 0))
			model:SetAttribute("Plot", plot.index)
			model:SetAttribute("GroundY", 0.7 + AnimalModels.GroundOffset(def))
			model:SetAttribute("Seed", i)
			CollectionService:AddTag(model, "PenAnimal")
			model.Parent = plot.model
			table.insert(plot.displays, model)
		end
	end
	-- Ausstellung: die 3 wertvollsten Tiere
	local best = {}
	for key in pairs(prof.Inventory) do
		local id, v = Economy.SplitKey(key)
		table.insert(best, { key = key, id = id, v = v, income = Economy.AnimalIncome(id, v) })
	end
	table.sort(best, function(a, b)
		return a.income > b.income
	end)
	for i = 1, math.min(3, #best) do
		local e = best[i]
		local def = Config.AnimalById[e.id]
		local podium = plot.podiums[i]
		local model = AnimalModels.Create(def, e.v)
		model:ScaleTo(1.4)
		model:PivotTo(CFrame.new(podium.pos + Vector3.new(0, AnimalModels.GroundOffset(def) * 1.4, 0)))
		model:SetAttribute("SpinSpeed", 0.5)
		CollectionService:AddTag(model, "Spin")
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(180, 46)
		bb.StudsOffset = Vector3.new(0, def.size * 1.3 + 1.5, 0)
		bb.MaxDistance = 90
		bb.LightInfluence = 0
		bb.Adornee = model.PrimaryPart
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = def.name .. variantLabel(e.v) .. "\n+" .. Util.Format(e.income) .. "/s"
		t.TextColor3 = Config.Rarities[def.rarity].color
		t.TextScaled = true
		t.Font = Enum.Font.FredokaOne
		local s = Instance.new("UIStroke")
		s.Thickness = 2
		s.Parent = t
		t.Parent = bb
		bb.Parent = model
		model.Parent = plot.model
		table.insert(plot.displays, model)
	end
	updateBoards(player)
end

-- Nach jeder Aenderung: Einkommen, Base und Client aktualisieren
function BaseService.Changed(player)
	Data.RecalcIncome(player)
	BaseService.RefreshPlot(player)
	Data.Sync(player, true)
end

---------------------------------------------------------------------------
-- Ausruesten / Verkaufen
---------------------------------------------------------------------------
local function countIn(list, key)
	local n = 0
	for _, k in ipairs(list) do
		if k == key then
			n = n + 1
		end
	end
	return n
end

local function equip(player, key)
	local prof = Data.Get(player)
	if not prof or not prof.Inventory[key] then
		return
	end
	if #prof.Equipped >= Data.SlotCount(player) then
		Data.Notify(player, "Alle Plätze belegt! Kaufe mehr Plätze bei den Upgrades.", Color3.fromRGB(255, 170, 80), "slots")
		return
	end
	if countIn(prof.Equipped, key) >= prof.Inventory[key] then
		return
	end
	table.insert(prof.Equipped, key)
	BaseService.Changed(player)
end

local function unequip(player, key)
	local prof = Data.Get(player)
	if not prof then
		return
	end
	for i, k in ipairs(prof.Equipped) do
		if k == key then
			table.remove(prof.Equipped, i)
			BaseService.Changed(player)
			return
		end
	end
end

local function equipBest(player)
	local prof = Data.Get(player)
	if not prof then
		return
	end
	prof.Equipped = Economy.BestEquip(prof, Data.SlotCount(player))
	BaseService.Changed(player)
	Data.Notify(player, "⭐ Beste Tiere ausgerüstet!", Color3.fromRGB(140, 255, 160))
end

local function sell(player, key, amount)
	local prof = Data.Get(player)
	if not prof or not prof.Inventory[key] then
		return
	end
	amount = math.clamp(math.floor(amount or 1), 1, prof.Inventory[key])
	local id, v = Economy.SplitKey(key)
	local value = Economy.AnimalIncome(id, v) * Config.SellFactor * amount
	prof.Inventory[key] = prof.Inventory[key] - amount
	if prof.Inventory[key] <= 0 then
		prof.Inventory[key] = nil
	end
	-- zu viele ausgeruestete Kopien entfernen
	while countIn(prof.Equipped, key) > (prof.Inventory[key] or 0) do
		for i = #prof.Equipped, 1, -1 do
			if prof.Equipped[i] == key then
				table.remove(prof.Equipped, i)
				break
			end
		end
	end
	Data.AddMoney(player, value)
	Data.Notify(player, "Verkauft: +" .. Util.Format(value) .. " Geld", Color3.fromRGB(255, 220, 90))
	BaseService.Changed(player)
end

---------------------------------------------------------------------------
-- Zuweisung
---------------------------------------------------------------------------
function BaseService.AssignPlot(player)
	for _, plot in ipairs(Map.Plots) do
		if not plot.owner then
			plot.owner = player
			plot.ownerLabel.Text = "🏠 " .. player.DisplayName
			Data.Runtime(player).Plot = plot.index
			return plot
		end
	end
	Data.Notify(player, "Alle 6 Basen sind belegt.", Color3.fromRGB(255, 120, 120))
	return nil
end

function BaseService.ReleasePlot(player)
	for _, plot in ipairs(Map.Plots) do
		if plot.owner == player then
			plot.owner = nil
			plot.ownerLabel.Text = "Freie Base"
			plot.moneyLabel.Text = "💰 0\n+0/s"
			plot.equipLabel.Text = "Ausgerüstet:\n-"
			clearDisplays(plot)
		end
	end
end

function BaseService.PlotOf(player)
	return plotOf(player)
end

function BaseService.Init(map, data, remotes)
	Map, Data, Remotes = map, data, remotes

	for _, plot in ipairs(Map.Plots) do
		plot.upgradePrompt.Triggered:Connect(function(player)
			if plot.owner ~= player then
				Data.Notify(player, "Das ist nicht deine Base!", Color3.fromRGB(255, 120, 120), "notyours")
				return
			end
			Remotes.OpenMenu:FireClient(player, "Upgrades")
		end)
	end

	Remotes.Equip.OnServerEvent:Connect(function(player, key)
		if type(key) == "string" then
			equip(player, key)
		end
	end)
	Remotes.Unequip.OnServerEvent:Connect(function(player, key)
		if type(key) == "string" then
			unequip(player, key)
		end
	end)
	Remotes.EquipBest.OnServerEvent:Connect(equipBest)
	Remotes.Sell.OnServerEvent:Connect(function(player, key, amount)
		if type(key) == "string" and (amount == nil or type(amount) == "number") then
			sell(player, key, amount)
		end
	end)

	-- Einkommen jede Sekunde
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local rt = Data.Runtime(player)
				if rt then
					local income = Data.RecalcIncome(player)
					if income > 0 then
						Data.AddMoney(player, income)
					end
					Data.Sync(player, false)
					updateBoards(player)
				end
			end
		end
	end)
end

return BaseService
