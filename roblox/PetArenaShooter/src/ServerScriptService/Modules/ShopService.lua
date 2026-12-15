--[[
	Waffenladen, Arena-Tore, Robux-Shop (Developer Products + Game Passes) und Ladentueren.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local WeaponModels = require(ReplicatedStorage:WaitForChild("WeaponModels"))

local ShopService = {}

local Data, Remotes, Map, Base

---------------------------------------------------------------------------
-- Waffen
---------------------------------------------------------------------------
function ShopService.GiveWeapon(player)
	local prof = Data.Get(player)
	if not prof then
		return
	end
	local weapon = Config.WeaponByName[prof.Equipped] or Config.Weapons[1]
	local function clear(container)
		if not container then
			return
		end
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Tool") and item:GetAttribute("Weapon") then
				item:Destroy()
			end
		end
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	clear(backpack)
	local wasEquipped = player.Character and player.Character:FindFirstChildOfClass("Tool") ~= nil
	clear(player.Character)
	if not backpack then
		return
	end
	local tool = WeaponModels.Build(weapon)
	tool.Parent = backpack
	if wasEquipped and player.Character then
		local hum = player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:EquipTool(tool)
		end
	end
end

local function equip(player, name)
	local prof = Data.Get(player)
	if not prof or not prof.Weapons[name] or not Config.WeaponByName[name] then
		return
	end
	prof.Equipped = name
	ShopService.GiveWeapon(player)
	Data.Sync(player, true)
	Data.Notify(player, "🔫 " .. name .. " ausgerüstet!", Config.WeaponByName[name].color)
end

local function buyWeapon(player, weapon)
	local prof = Data.Get(player)
	if not prof then
		return
	end
	if prof.Weapons[weapon.name] then
		equip(player, weapon.name)
		return
	end
	if Data.SpendCoins(player, weapon.cost) then
		prof.Weapons[weapon.name] = true
		Data.Notify(player, "🎉 " .. weapon.name .. " gekauft!", weapon.color)
		equip(player, weapon.name)
	else
		Data.Notify(player, "Nicht genug Coins! Du brauchst " .. Config.Format(weapon.cost) .. " Coins.",
			Color3.fromRGB(255, 120, 120), "coins")
	end
end

---------------------------------------------------------------------------
-- Arena-Tore
---------------------------------------------------------------------------
local function unlockArena(player, i)
	local prof = Data.Get(player)
	local arena = Map.Arenas[i]
	if not prof or not arena then
		return
	end
	if Data.IsArenaUnlocked(player, i) then
		return
	end
	if not Data.IsArenaUnlocked(player, i - 1) then
		Data.Notify(player, "Schalte zuerst Arena " .. (i - 1) .. " frei!", Color3.fromRGB(255, 120, 120), "gateorder")
		return
	end
	local cost = arena.def.unlockCost
	if Data.SpendCoins(player, cost) then
		prof.Unlocked[tostring(i)] = true
		Data.Sync(player, true)
		Data.Notify(player, "🔓 Arena " .. i .. " • " .. arena.def.name .. " freigeschaltet!", arena.def.accent)
		if arena.def.flee > 0 and prof.Range < arena.def.flee + 10 then
			Data.Notify(player, "Tipp: Die Pets hier fliehen! Trainiere mehr Reichweite (" .. arena.def.flee .. "+).",
				Color3.fromRGB(255, 220, 120))
		end
	else
		Data.Notify(player, "Du brauchst " .. Config.Format(cost) .. " Coins für Arena " .. i .. ".",
			Color3.fromRGB(255, 120, 120), "gatecoins")
	end
end

---------------------------------------------------------------------------
-- Robux
---------------------------------------------------------------------------
local function grantProduct(player, item)
	local prof = Data.Get(player)
	local rt = Data.Runtime(player)
	if not prof or not rt then
		return false
	end
	if item.isPass then
		rt.Passes[item.key] = true
		if item.weapon then
			prof.Weapons[item.weapon] = true
			prof.Equipped = item.weapon
			ShopService.GiveWeapon(player)
		end
		Base.RecalcIncome(player)
		Base.RefreshDisplays(player)
	elseif item.kind == "coins" then
		local amount = math.max(item.min, rt.Income * 60 * item.minutes)
		Data.AddCoins(player, amount)
		Data.Notify(player, "💰 +" .. Config.Format(amount) .. " Coins", Color3.fromRGB(255, 220, 60))
	elseif item.kind == "range" then
		prof.Range = prof.Range + item.amount
	end
	Data.Notify(player, "💎 Danke für deinen Kauf: " .. item.name .. "!", Color3.fromRGB(140, 255, 160))
	Data.Sync(player, true)
	return true
end

local function promptRobux(player, item)
	if not item then
		return
	end
	local rt = Data.Runtime(player)
	if item.isPass and rt and rt.Passes[item.key] then
		Data.Notify(player, "Du besitzt " .. item.name .. " schon!", Color3.fromRGB(140, 255, 160), "owned")
		return
	end
	if item.id == 0 then
		if RunService:IsStudio() and Config.StudioFreePurchases then
			Data.Notify(player, "(Studio-Test) Gratis gekauft: " .. item.name, Color3.fromRGB(200, 200, 255))
			grantProduct(player, item)
		else
			Data.Notify(player, "Dieses Produkt ist noch nicht eingerichtet (ID in Config fehlt).", Color3.fromRGB(255, 160, 80))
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
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local prof = Data.Get(player)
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
	if not item then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not grantProduct(player, item) then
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
	local rt = Data.Runtime(player)
	local prof = Data.Get(player)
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
				if pass.weapon then
					prof.Weapons[pass.weapon] = true
				end
			end
		end
	end
end

---------------------------------------------------------------------------
-- Schiebetueren
---------------------------------------------------------------------------
local function runDoors()
	local isOpen = false
	local info = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	task.spawn(function()
		while true do
			task.wait(0.2)
			local near = false
			for _, player in ipairs(Players:GetPlayers()) do
				local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if hrp and (hrp.Position - Map.RobuxDoorCenter).Magnitude < 14 then
					near = true
					break
				end
			end
			if near ~= isOpen then
				isOpen = near
				for _, door in ipairs(Map.RobuxDoors) do
					TweenService:Create(door.part, info, { CFrame = near and door.open or door.closed }):Play()
				end
			end
		end
	end)
end

---------------------------------------------------------------------------
function ShopService.Init(map, data, remotes, base)
	Map, Data, Remotes, Base = map, data, remotes, base

	for _, stand in ipairs(Map.WeaponStands) do
		stand.prompt.Triggered:Connect(function(player)
			buyWeapon(player, stand.weapon)
		end)
	end

	for _, arena in ipairs(Map.Arenas) do
		if arena.gate then
			local pr = arena.gate:FindFirstChildOfClass("ProximityPrompt")
			pr.Triggered:Connect(function(player)
				unlockArena(player, arena.index)
			end)
		end
	end

	for _, display in ipairs(Map.RobuxDisplays) do
		display.prompt.Triggered:Connect(function(player)
			promptRobux(player, display.item)
		end)
	end

	Remotes.EquipWeapon.OnServerEvent:Connect(function(player, name)
		if type(name) == "string" then
			equip(player, name)
		end
	end)
	Remotes.BuyRobux.OnServerEvent:Connect(function(player, key)
		if type(key) == "string" then
			promptRobux(player, Config.ProductByKey[key])
		end
	end)
	Remotes.UnlockArena.OnServerEvent:Connect(function(player, i)
		if type(i) == "number" then
			unlockArena(player, i)
		end
	end)

	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		for _, pass in ipairs(Config.GamePasses) do
			if pass.id == passId then
				grantProduct(player, pass)
			end
		end
	end)

	runDoors()
end

return ShopService
