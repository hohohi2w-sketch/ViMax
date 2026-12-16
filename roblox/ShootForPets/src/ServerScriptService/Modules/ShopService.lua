--[[
	Ball-Shop, Upgrades (Plaetze, Glueck, Geld, Maschine), Welten freischalten,
	Robux (Developer Products + Game Passes).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Util = require(Shared:WaitForChild("Util"))

local ShopService = {}
local Data, Remotes, Map, Base, Training

local RED = Color3.fromRGB(255, 120, 120)
local GREEN = Color3.fromRGB(140, 255, 160)

local function notEnough(player, cost)
	Data.Notify(player, "Nicht genug Geld! Du brauchst " .. Util.Format(cost) .. ".", RED, "money")
end

---------------------------------------------------------------------------
-- Baelle
---------------------------------------------------------------------------
local function buyBall(player, id)
	local prof, rt = Data.Get(player), Data.Runtime(player)
	local ball = Config.BallById[id]
	if not prof or not ball then
		return
	end
	if prof.Balls[id] then
		prof.Ball = id
		Data.Notify(player, "⚽ " .. ball.name .. " ausgerüstet!", ball.trail)
		Data.Sync(player, true)
		return
	end
	if ball.premium then
		if rt.Passes[ball.premium] then
			prof.Balls[id] = true
			prof.Ball = id
			Data.Sync(player, true)
		else
			ShopService.PromptRobux(player, ball.premium)
		end
		return
	end
	if Data.Spend(player, ball.cost) then
		prof.Balls[id] = true
		prof.Ball = id
		Data.Notify(player, "🎉 " .. ball.name .. " gekauft und ausgerüstet!", ball.trail)
		Data.Sync(player, true)
	else
		notEnough(player, ball.cost)
	end
end

---------------------------------------------------------------------------
-- Upgrades
---------------------------------------------------------------------------
function ShopService.BuyUpgrade(player, kind)
	local prof = Data.Get(player)
	if not prof then
		return
	end
	local cost, apply, label
	if kind == "Slots" then
		cost = Economy.SlotCost(prof.SlotLevel)
		apply = function()
			prof.SlotLevel = prof.SlotLevel + 1
		end
		label = "+1 Tier-Platz"
	elseif kind == "Luck" then
		cost = Economy.LuckCost(prof.LuckLevel)
		apply = function()
			prof.LuckLevel = prof.LuckLevel + 1
		end
		label = "+10% Glück"
	elseif kind == "Money" then
		cost = Economy.MoneyCost(prof.MoneyLevel)
		apply = function()
			prof.MoneyLevel = prof.MoneyLevel + 1
		end
		label = "+10% Geld"
	elseif kind == "Machine" then
		cost = Economy.MachineCost(prof.MachineLevel)
		apply = function()
			prof.MachineLevel = prof.MachineLevel + 1
			local plot = Base.PlotOf(player)
			if plot then
				Training.ApplyLook(plot, prof.MachineLevel)
			end
		end
		label = "Maschine Level " .. (prof.MachineLevel + 1)
	else
		return
	end
	if not cost then
		Data.Notify(player, "Schon auf Maximum!", GREEN, "max")
		return
	end
	if Data.Spend(player, cost) then
		apply()
		Data.Notify(player, "⬆ Upgrade: " .. label, GREEN)
		Base.Changed(player)
	else
		notEnough(player, cost)
	end
end

---------------------------------------------------------------------------
-- Welten
---------------------------------------------------------------------------
local function unlockWorld(player, k)
	local prof = Data.Get(player)
	local world = Config.Worlds[k]
	if not prof or not world then
		return
	end
	if k <= prof.MaxWorld then
		return
	end
	if k > prof.MaxWorld + 1 then
		Data.Notify(player, "Schalte zuerst " .. Config.Worlds[prof.MaxWorld + 1].name .. " frei!", RED, "order")
		return
	end
	if Data.Spend(player, world.unlockCost) then
		prof.MaxWorld = k
		Data.Notify(player, "🔓 " .. world.emoji .. " " .. world.name .. " freigeschaltet!", world.accent)
		if prof.Power * Data.Ball(player).power < world.powerReq then
			Data.Notify(player, "Tipp: Für diese Welt brauchst du ⚡ " .. Util.Format(world.powerReq) .. " effektive Schusskraft.", Color3.fromRGB(255, 220, 120))
		end
		Data.Sync(player, true)
	else
		notEnough(player, world.unlockCost)
	end
end

---------------------------------------------------------------------------
-- Robux
---------------------------------------------------------------------------
local function grant(player, item)
	local prof, rt = Data.Get(player), Data.Runtime(player)
	if not prof or not rt then
		return false
	end
	if item.isPass then
		rt.Passes[item.key] = true
		if item.key == "PremiumBall" then
			prof.Balls.profi = true
			prof.Ball = "profi"
		end
	elseif item.kind == "money" then
		local amount = math.max(item.min, rt.Income * 60 * item.minutes)
		Data.AddMoney(player, amount)
		Data.Notify(player, "💰 +" .. Util.Format(amount), Color3.fromRGB(255, 220, 60))
	elseif item.kind == "power" then
		prof.Power = prof.Power * (1 + item.percent / 100)
	end
	Data.Notify(player, "💎 Danke für deinen Kauf: " .. item.name .. "!", GREEN)
	Base.Changed(player)
	return true
end

function ShopService.PromptRobux(player, key)
	local item = Config.ProductByKey[key]
	local rt = Data.Runtime(player)
	if not item or not rt then
		return
	end
	if item.isPass and rt.Passes[item.key] then
		Data.Notify(player, "Du besitzt " .. item.name .. " schon!", GREEN, "owned")
		return
	end
	if item.id == 0 then
		if RunService:IsStudio() and Config.StudioFreePurchases then
			Data.Notify(player, "(Studio-Test) Gratis: " .. item.name, Color3.fromRGB(200, 200, 255))
			grant(player, item)
		else
			Data.Notify(player, "Dieser Artikel ist noch nicht eingerichtet.", Color3.fromRGB(255, 170, 80))
		end
		return
	end
	if item.isPass then
		MarketplaceService:PromptGamePassPurchase(player, item.id)
	else
		MarketplaceService:PromptProductPurchase(player, item.id)
	end
end

local function processReceipt(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local prof = player and Data.Get(player)
	if not prof then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	for _, id in ipairs(prof.Receipts) do
		if id == info.PurchaseId then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
	end
	local item
	for _, p in ipairs(Config.DevProducts) do
		if p.id == info.ProductId then
			item = p
		end
	end
	if not item or not grant(player, item) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	table.insert(prof.Receipts, info.PurchaseId)
	while #prof.Receipts > 50 do
		table.remove(prof.Receipts, 1)
	end
	Data.Save(player)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function ShopService.LoadPasses(player)
	local rt, prof = Data.Runtime(player), Data.Get(player)
	if not rt or not prof then
		return
	end
	for _, pass in ipairs(Config.GamePasses) do
		if pass.id ~= 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.id)
			end)
			if ok and owns then
				rt.Passes[pass.key] = true
				if pass.key == "PremiumBall" then
					prof.Balls.profi = true
				end
			end
		end
	end
end

---------------------------------------------------------------------------
function ShopService.Init(map, data, remotes, base, training)
	Map, Data, Remotes, Base, Training = map, data, remotes, base, training

	if Map.UpgradeStallPrompt then
		Map.UpgradeStallPrompt.Triggered:Connect(function(player)
			Remotes.OpenMenu:FireClient(player, "Upgrades")
		end)
	end
	for _, pr in ipairs(Map.ShopPrompts) do
		pr.Triggered:Connect(function(player)
			Remotes.OpenMenu:FireClient(player, "Shop")
		end)
	end
	for _, plot in ipairs(Map.Plots) do
		plot.machine.upgradePrompt.Triggered:Connect(function(player)
			if plot.owner == player then
				ShopService.BuyUpgrade(player, "Machine")
			end
		end)
	end
	for _, w in pairs(Map.Worlds) do
		if w.gate then
			local pr = w.gate:FindFirstChildOfClass("ProximityPrompt")
			if pr then
				pr.Triggered:Connect(function(player)
					unlockWorld(player, w.index)
				end)
			end
		end
	end

	Remotes.BuyBall.OnServerEvent:Connect(function(player, id)
		if type(id) == "string" then
			buyBall(player, id)
		end
	end)
	Remotes.BuyUpgrade.OnServerEvent:Connect(function(player, kind)
		if type(kind) == "string" then
			ShopService.BuyUpgrade(player, kind)
		end
	end)
	Remotes.UnlockWorld.OnServerEvent:Connect(function(player, k)
		if type(k) == "number" then
			unlockWorld(player, k)
		end
	end)
	Remotes.BuyRobux.OnServerEvent:Connect(function(player, key)
		if type(key) == "string" then
			ShopService.PromptRobux(player, key)
		end
	end)

	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if purchased then
			for _, pass in ipairs(Config.GamePasses) do
				if pass.id == passId then
					grant(player, pass)
				end
			end
		end
	end)
end

return ShopService
