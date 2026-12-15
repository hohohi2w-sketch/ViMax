--[[
	PET ARENA SHOOTER - Client
	HUD, Menues (Pets, Waffen, Teleport, Robux-Shop), Schiessen, Effekte.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local RemoteFolder = ReplicatedStorage:WaitForChild("Remotes")
local R = {}
for _, name in ipairs({ "Snapshot", "Notify", "ShotFX", "HitFX", "Shoot", "PetAction", "EquipWeapon",
	"Teleport", "BuyRobux", "UnlockArena", "Ready" }) do
	R[name] = RemoteFolder:WaitForChild(name)
end

local state = {
	Coins = 0, Range = Config.StartRange, Income = 0, Kills = 0,
	Pets = {}, Weapons = {}, Equipped = "", Unlocked = { ["1"] = true }, Passes = {},
}

local WHITE = Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(255, 210, 70)
local BLUE = Color3.fromRGB(90, 190, 255)
local GREEN = Color3.fromRGB(110, 240, 130)
local RED = Color3.fromRGB(255, 90, 90)
local DARK = Color3.fromRGB(22, 24, 36)
local ROW = Color3.fromRGB(38, 41, 58)

---------------------------------------------------------------------------
-- UI-Helfer
---------------------------------------------------------------------------
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function corner(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 12) }, o)
end

local function border(o, color, thickness)
	new("UIStroke", { Color = color or Color3.new(0, 0, 0), Thickness = thickness or 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

local function textStroke(o, thickness)
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = thickness or 1.5, Transparency = 0.2 }, o)
end

local function pad(o, px)
	new("UIPadding", { PaddingLeft = UDim.new(0, px), PaddingRight = UDim.new(0, px),
		PaddingTop = UDim.new(0, px / 2), PaddingBottom = UDim.new(0, px / 2) }, o)
end

local function label(parent, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamBold,
		TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	for k, v in pairs(props) do
		l[k] = v
	end
	return l
end

local function button(parent, text, color, pos, size, onClick)
	local b = new("TextButton", {
		Text = text, Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = WHITE,
		BackgroundColor3 = color, Position = pos, Size = size, AutoButtonColor = true,
	}, parent)
	corner(b, 10)
	pad(b, 8)
	textStroke(b, 1.5)
	new("UIGradient", { Color = ColorSequence.new(WHITE, Color3.fromRGB(200, 200, 200)), Rotation = 90 }, b)
	b.Activated:Connect(onClick)
	return b
end

---------------------------------------------------------------------------
-- Sound
---------------------------------------------------------------------------
local function playSound(id, volume, speed)
	local s = new("Sound", { SoundId = id, Volume = volume or 0.5, PlaybackSpeed = speed or 1 }, SoundService)
	s:Play()
	Debris:AddItem(s, 3)
end
local SND_NOTIFY = "rbxasset://sounds/electronicpingshort.wav"

---------------------------------------------------------------------------
-- Haupt-GUI
---------------------------------------------------------------------------
local gui = new("ScreenGui", { Name = "PetArenaHUD", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling },
	player:WaitForChild("PlayerGui"))
local uiScale = new("UIScale", {}, gui)
local function updateScale()
	uiScale.Scale = math.clamp(camera.ViewportSize.Y / 850, 0.6, 1.3)
end
updateScale()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

-- Obere Leiste
local top = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6),
	Size = UDim2.fromOffset(640, 50), BackgroundTransparency = 1 }, gui)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
	Padding = UDim.new(0, 10) }, top)

local function pill(icon, color, order)
	local f = new("Frame", { Size = UDim2.fromOffset(200, 46), BackgroundColor3 = DARK, BackgroundTransparency = 0.1,
		LayoutOrder = order }, top)
	corner(f, 23)
	border(f, color, 2.5)
	label(f, { Size = UDim2.fromOffset(46, 46), Text = icon, TextXAlignment = Enum.TextXAlignment.Center })
	local v = label(f, { Position = UDim2.fromOffset(46, 6), Size = UDim2.new(1, -58, 1, -12), Text = "0",
		TextColor3 = color, Font = Enum.Font.FredokaOne })
	textStroke(v, 1.5)
	return v
end
local coinsLabel = pill("💰", GOLD, 1)
local rangeLabel = pill("🎯", BLUE, 2)
local incomeLabel = pill("⚡", GREEN, 3)

local goalLabel = label(gui, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 60),
	Size = UDim2.fromOffset(560, 24), TextXAlignment = Enum.TextXAlignment.Center, Text = "",
	TextColor3 = Color3.fromRGB(230, 230, 255), Font = Enum.Font.GothamBold })
textStroke(goalLabel, 1.5)

-- Linkes Menue
local menu = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0),
	Size = UDim2.fromOffset(84, 400), BackgroundTransparency = 1 }, gui)
new("UIListLayout", { Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Center }, menu)

-- Benachrichtigungen
local toastHolder = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -110),
	Size = UDim2.fromOffset(560, 200), BackgroundTransparency = 1 }, gui)
new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Center,
	Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)
local toastCount = 0

local function toast(text, color)
	toastCount = toastCount + 1
	local items = {}
	for _, c in ipairs(toastHolder:GetChildren()) do
		if c:IsA("TextLabel") then
			table.insert(items, c)
		end
	end
	if #items >= 4 then
		items[1]:Destroy()
	end
	local t = label(toastHolder, { Size = UDim2.fromOffset(540, 36), Text = text, TextColor3 = color or WHITE,
		BackgroundColor3 = DARK, BackgroundTransparency = 0.15, TextXAlignment = Enum.TextXAlignment.Center,
		Font = Enum.Font.FredokaOne, LayoutOrder = toastCount, TextTransparency = 1 })
	corner(t, 12)
	pad(t, 12)
	border(t, color or WHITE, 2)
	textStroke(t, 1.5)
	TweenService:Create(t, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
	task.delay(3.2, function()
		if t.Parent then
			local tw = TweenService:Create(t, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 })
			tw:Play()
			tw.Completed:Wait()
			t:Destroy()
		end
	end)
end

---------------------------------------------------------------------------
-- Panels
---------------------------------------------------------------------------
local panels = {}
local refreshers = {}

local function makePanel(key, title, color)
	local p = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53),
		Size = UDim2.fromOffset(600, 470), BackgroundColor3 = DARK, Visible = false }, gui)
	corner(p, 18)
	border(p, color, 3)
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 190)), Rotation = 90 }, p)
	local head = label(p, { Position = UDim2.fromOffset(20, 10), Size = UDim2.new(1, -90, 0, 40), Text = title,
		TextColor3 = color, Font = Enum.Font.FredokaOne })
	textStroke(head, 2)
	button(p, "X", RED, UDim2.new(1, -54, 0, 10), UDim2.fromOffset(42, 42), function()
		p.Visible = false
	end)
	local scroll = new("ScrollingFrame", { Position = UDim2.fromOffset(14, 62), Size = UDim2.new(1, -28, 1, -76),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarImageColor3 = color }, p)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center }, scroll)
	new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, scroll)
	panels[key] = { frame = p, scroll = scroll }
	return panels[key]
end

local function clear(scroll)
	for _, c in ipairs(scroll:GetChildren()) do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function row(scroll, order, height, accent)
	local f = new("Frame", { Size = UDim2.new(1, -10, 0, height or 64), BackgroundColor3 = ROW, LayoutOrder = order }, scroll)
	corner(f, 12)
	if accent then
		local bar = new("Frame", { Size = UDim2.new(0, 6, 1, -14), Position = UDim2.fromOffset(7, 7),
			BackgroundColor3 = accent, BorderSizePixel = 0 }, f)
		corner(bar, 3)
	end
	return f
end

local function refresh(key)
	local pn = panels[key]
	if pn and pn.frame.Visible and refreshers[key] then
		refreshers[key](pn.scroll)
	end
end

local function togglePanel(key)
	local target = panels[key]
	local open = not target.frame.Visible
	for _, pn in pairs(panels) do
		pn.frame.Visible = false
	end
	target.frame.Visible = open
	refresh(key)
end

local function refreshAll()
	for key in pairs(panels) do
		refresh(key)
	end
end

-- PETS ---------------------------------------------------------------
makePanel("Pets", "🐾 Meine Pets", Color3.fromRGB(255, 160, 220))
refreshers.Pets = function(scroll)
	clear(scroll)
	local pets = {}
	local placed = 0
	for _, pet in ipairs(state.Pets) do
		if Config.PetByName[pet.n] then
			table.insert(pets, pet)
			if pet.s > 0 then
				placed = placed + 1
			end
		end
	end
	table.sort(pets, function(a, b)
		if (a.s > 0) ~= (b.s > 0) then
			return a.s > 0
		end
		return Config.PetByName[a.n].income > Config.PetByName[b.n].income
	end)
	local headRow = row(scroll, 0, 50)
	label(headRow, { Position = UDim2.fromOffset(14, 10), Size = UDim2.new(0.55, -14, 0, 30),
		Text = "Pets: " .. #pets .. "/" .. Config.MaxPets .. "   •   Platziert: " .. placed .. "/" .. Config.PedestalsPerPlot })
	button(headRow, "⭐ Beste platzieren", Color3.fromRGB(90, 170, 90), UDim2.new(0.58, 0, 0, 7), UDim2.new(0.42, -10, 0, 36),
		function()
			R.PetAction:FireServer("placeBest")
		end)
	if #pets == 0 then
		local r = row(scroll, 1, 60)
		label(r, { Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 1, -20), TextXAlignment = Enum.TextXAlignment.Center,
			Text = "Noch keine Pets – lauf nach vorne in die Arenen und schieße welche ab!" })
		return
	end
	for i, pet in ipairs(pets) do
		local def = Config.PetByName[pet.n]
		local rarity = Config.Rarities[def.rarity]
		local r = row(scroll, i, 64, rarity.color)
		local mult = state.Passes.DoubleCoins and 2 or 1
		label(r, { Position = UDim2.fromOffset(22, 6), Size = UDim2.new(0.45, -22, 0, 28), Text = def.name,
			TextColor3 = rarity.color, Font = Enum.Font.FredokaOne })
		label(r, { Position = UDim2.fromOffset(22, 34), Size = UDim2.new(0.45, -22, 0, 22),
			Text = rarity.label .. "  •  +" .. Config.Format(def.income * mult) .. "/s" .. (pet.s > 0 and ("  •  📍" .. pet.s) or ""),
			TextColor3 = Color3.fromRGB(200, 200, 215) })
		if pet.s > 0 then
			button(r, "Entfernen", Color3.fromRGB(110, 110, 130), UDim2.new(0.47, 0, 0, 12), UDim2.new(0.24, 0, 0, 40), function()
				R.PetAction:FireServer("remove", pet.u)
			end)
		else
			button(r, "Platzieren", Color3.fromRGB(70, 170, 90), UDim2.new(0.47, 0, 0, 12), UDim2.new(0.24, 0, 0, 40), function()
				R.PetAction:FireServer("place", pet.u)
			end)
		end
		button(r, "💰 " .. Config.Format(def.income * Config.SellMultiplier), Color3.fromRGB(200, 80, 80),
			UDim2.new(0.73, 0, 0, 12), UDim2.new(0.27, -10, 0, 40), function()
				R.PetAction:FireServer("sell", pet.u)
			end)
	end
end

-- WAFFEN -------------------------------------------------------------
makePanel("Weapons", "🔫 Waffen", Color3.fromRGB(255, 150, 80))
refreshers.Weapons = function(scroll)
	clear(scroll)
	for i, w in ipairs(Config.Weapons) do
		local r = row(scroll, i, 66, w.color)
		label(r, { Position = UDim2.fromOffset(22, 6), Size = UDim2.new(0.6, -22, 0, 28), Text = w.name,
			TextColor3 = w.color, Font = Enum.Font.FredokaOne })
		label(r, { Position = UDim2.fromOffset(22, 36), Size = UDim2.new(0.6, -22, 0, 22),
			Text = "💥 " .. Config.Format(w.damage) .. "   🎯 +" .. w.rangeBonus .. "   ⏱ " .. string.format("%.1f", 1 / w.cooldown) .. "/s",
			TextColor3 = Color3.fromRGB(200, 200, 215) })
		if state.Equipped == w.name then
			label(r, { Position = UDim2.new(0.62, 0, 0, 14), Size = UDim2.new(0.38, -12, 0, 38), Text = "✅ Ausgerüstet",
				TextColor3 = GREEN, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne })
		elseif state.Weapons[w.name] then
			button(r, "Ausrüsten", Color3.fromRGB(70, 150, 230), UDim2.new(0.62, 0, 0, 13), UDim2.new(0.38, -12, 0, 40), function()
				R.EquipWeapon:FireServer(w.name)
			end)
		else
			local canBuy = state.Coins >= w.cost
			button(r, "💰 " .. Config.Format(w.cost) .. " • Laden", canBuy and Color3.fromRGB(70, 170, 90) or Color3.fromRGB(90, 90, 110),
				UDim2.new(0.62, 0, 0, 13), UDim2.new(0.38, -12, 0, 40), function()
					R.Teleport:FireServer("Weapons")
					panels.Weapons.frame.Visible = false
				end)
		end
	end
end

-- TELEPORT -----------------------------------------------------------
makePanel("Teleport", "🗺️ Teleport", BLUE)
refreshers.Teleport = function(scroll)
	clear(scroll)
	local places = {
		{ "🏠 Meine Base", "Base" }, { "🌳 Start", "Hub" }, { "🎯 Training", "Training" },
		{ "🔫 Waffenladen", "Weapons" }, { "💎 Robux-Shop", "Robux" },
	}
	for i, pl in ipairs(places) do
		local r = row(scroll, i, 52)
		button(r, pl[1], Color3.fromRGB(70, 130, 220), UDim2.fromOffset(8, 6), UDim2.new(1, -16, 1, -12), function()
			R.Teleport:FireServer(pl[2])
			panels.Teleport.frame.Visible = false
		end)
	end
	for i, a in ipairs(Config.Arenas) do
		local r = row(scroll, 10 + i, 58, a.accent)
		local unlocked = state.Unlocked[tostring(i)]
		label(r, { Position = UDim2.fromOffset(22, 6), Size = UDim2.new(0.55, -22, 0, 26), Text = "Arena " .. i .. " • " .. a.name,
			TextColor3 = a.accent, Font = Enum.Font.FredokaOne })
		label(r, { Position = UDim2.fromOffset(22, 32), Size = UDim2.new(0.55, -22, 0, 20),
			Text = a.flee > 0 and ("Pets fliehen ab " .. a.flee .. " Studs") or "Pets fliehen nicht",
			TextColor3 = Color3.fromRGB(200, 200, 215) })
		if unlocked then
			button(r, "Teleport", Color3.fromRGB(70, 170, 90), UDim2.new(0.58, 0, 0, 9), UDim2.new(0.42, -12, 0, 40), function()
				R.Teleport:FireServer("Arena", i)
				panels.Teleport.frame.Visible = false
			end)
		else
			local canBuy = state.Unlocked[tostring(i - 1)] and state.Coins >= a.unlockCost
			button(r, "🔒 " .. Config.Format(a.unlockCost), canBuy and Color3.fromRGB(220, 150, 40) or Color3.fromRGB(90, 90, 110),
				UDim2.new(0.58, 0, 0, 9), UDim2.new(0.42, -12, 0, 40), function()
					R.UnlockArena:FireServer(i)
				end)
		end
	end
end

-- ROBUX-SHOP ---------------------------------------------------------
makePanel("Shop", "💎 Robux-Shop", Color3.fromRGB(120, 255, 150))
refreshers.Shop = function(scroll)
	clear(scroll)
	local items = {}
	for _, p in ipairs(Config.GamePasses) do
		table.insert(items, p)
	end
	for _, p in ipairs(Config.DevProducts) do
		table.insert(items, p)
	end
	for i, item in ipairs(items) do
		local color = item.isPass and GOLD or GREEN
		local r = row(scroll, i, 66, color)
		label(r, { Position = UDim2.fromOffset(22, 6), Size = UDim2.new(0.62, -22, 0, 28),
			Text = (item.isPass and "⭐ " or "") .. item.name, TextColor3 = color, Font = Enum.Font.FredokaOne })
		label(r, { Position = UDim2.fromOffset(22, 36), Size = UDim2.new(0.62, -22, 0, 22), Text = item.desc,
			TextColor3 = Color3.fromRGB(200, 200, 215) })
		if item.isPass and state.Passes[item.key] then
			label(r, { Position = UDim2.new(0.64, 0, 0, 14), Size = UDim2.new(0.36, -12, 0, 38), Text = "✅ Gekauft",
				TextColor3 = GREEN, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne })
		else
			button(r, "R$ " .. item.price, Color3.fromRGB(40, 180, 80), UDim2.new(0.64, 0, 0, 13), UDim2.new(0.36, -12, 0, 40), function()
				R.BuyRobux:FireServer(item.key)
			end)
		end
	end
end

-- Menue-Knoepfe
local function menuButton(icon, caption, color, key, order)
	local b = new("TextButton", { Size = UDim2.fromOffset(78, 78), BackgroundColor3 = DARK, BackgroundTransparency = 0.1,
		Text = "", LayoutOrder = order, AutoButtonColor = true }, menu)
	corner(b, 18)
	border(b, color, 3)
	label(b, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 42), Text = icon, TextXAlignment = Enum.TextXAlignment.Center })
	local cap = label(b, { Position = UDim2.new(0, 2, 1, -26), Size = UDim2.new(1, -4, 0, 20), Text = caption,
		TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne })
	textStroke(cap, 1.2)
	b.Activated:Connect(function()
		togglePanel(key)
	end)
end
menuButton("🐾", "Pets [P]", Color3.fromRGB(255, 160, 220), "Pets", 1)
menuButton("🔫", "Waffen [G]", Color3.fromRGB(255, 150, 80), "Weapons", 2)
menuButton("🗺️", "Teleport [T]", BLUE, "Teleport", 3)
menuButton("💎", "Shop [B]", Color3.fromRGB(120, 255, 150), "Shop", 4)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	local map = { [Enum.KeyCode.P] = "Pets", [Enum.KeyCode.G] = "Weapons", [Enum.KeyCode.T] = "Teleport", [Enum.KeyCode.B] = "Shop" }
	local key = map[input.KeyCode]
	if key then
		togglePanel(key)
	end
end)

---------------------------------------------------------------------------
-- Anzeige aktualisieren
---------------------------------------------------------------------------
local function updateGoal()
	for i, a in ipairs(Config.Arenas) do
		if not state.Unlocked[tostring(i)] then
			goalLabel.Text = "🎯 Nächstes Ziel: Arena " .. i .. " (" .. a.name .. ") – " .. Config.Format(a.unlockCost) .. " Coins"
			return
		end
	end
	goalLabel.Text = "🏆 Alle Arenen freigeschaltet – lauf bis zum Pokal!"
end

local function updateTop()
	coinsLabel.Text = Config.Format(state.Coins)
	rangeLabel.Text = Config.Format(state.Range) .. " Reichweite"
	incomeLabel.Text = "+" .. Config.Format(state.Income) .. "/s"
	updateGoal()
end

local gatesFolder = workspace:WaitForChild("Map"):WaitForChild("Gates")
local function updateGates()
	for _, gate in ipairs(gatesFolder:GetChildren()) do
		local i = gate:GetAttribute("Arena")
		if i and state.Unlocked[tostring(i)] then
			gate.CanCollide = false
			gate.CanQuery = false
			gate.Transparency = 1
			for _, c in ipairs(gate:GetChildren()) do
				if c:IsA("SurfaceGui") then
					c.Enabled = false
				elseif c:IsA("ProximityPrompt") then
					c.Enabled = false
				end
			end
		end
	end
end

R.Snapshot.OnClientEvent:Connect(function(s)
	for k, v in pairs(s) do
		if k ~= "full" then
			state[k] = v
		end
	end
	updateTop()
	if s.full then
		updateGates()
		refreshAll()
	end
end)

R.Notify.OnClientEvent:Connect(function(text, color)
	toast(text, color)
	playSound(SND_NOTIFY, 0.35)
end)

---------------------------------------------------------------------------
-- Effekte
---------------------------------------------------------------------------
local fxFolder = new("Folder", { Name = "ClientFX" }, workspace)

local function drawShot(from, to, color, rainbow)
	local dist = (to - from).Magnitude
	if dist < 0.2 then
		return
	end
	if rainbow then
		color = Color3.fromHSV((os.clock() * 0.8) % 1, 0.8, 1)
	end
	local beam = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
		Material = Enum.Material.Neon, Color = color, Size = Vector3.new(0.28, 0.28, dist),
		CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -dist / 2) }, fxFolder)
	TweenService:Create(beam, TweenInfo.new(0.18), { Transparency = 1, Size = Vector3.new(0.05, 0.05, dist) }):Play()
	Debris:AddItem(beam, 0.25)
	local hit = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
		Material = Enum.Material.Neon, Color = color, Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1),
		CFrame = CFrame.new(to) }, fxFolder)
	TweenService:Create(hit, TweenInfo.new(0.22), { Transparency = 1, Size = Vector3.new(3, 3, 3) }):Play()
	Debris:AddItem(hit, 0.3)
end

R.ShotFX.OnClientEvent:Connect(function(shooter, from, to, color)
	if shooter ~= player then
		drawShot(from, to, color)
	end
end)

R.HitFX.OnClientEvent:Connect(function(pos, text, color)
	local anchor = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(pos + Vector3.new(math.random() - 0.5, 1, math.random() - 0.5)) }, fxFolder)
	local bb = new("BillboardGui", { Size = UDim2.fromOffset(140, 44), AlwaysOnTop = true, LightInfluence = 0 }, anchor)
	local t = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text,
		TextColor3 = color or WHITE, TextScaled = true, Font = Enum.Font.FredokaOne }, bb)
	textStroke(t, 2)
	TweenService:Create(anchor, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = anchor.CFrame + Vector3.new(0, 4, 0) }):Play()
	TweenService:Create(t, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
	Debris:AddItem(anchor, 0.9)
end)

---------------------------------------------------------------------------
-- Schiessen
---------------------------------------------------------------------------
local mouse = player:GetMouse()
local lastShot = 0
local holding = false
local hooked = setmetatable({}, { __mode = "k" })

local function weaponOf(tool)
	return tool and Config.WeaponByName[tool:GetAttribute("Weapon") or ""]
end

local function currentTool()
	local char = player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if weaponOf(tool) then
		return tool
	end
	return nil
end

local function rangeOf(w)
	return state.Range + (w and w.rangeBonus or 0)
end

local function shoot(tool)
	local w = weaponOf(tool)
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	if not w or not head then
		return
	end
	local cooldown = w.cooldown * (state.Passes.TurboFire and 0.66 or 1)
	local now = os.clock()
	if now - lastShot < cooldown then
		return
	end
	lastShot = now
	local target = mouse.Hit.Position
	R.Shoot:FireServer(target)

	local origin = head.Position
	local dir = target - origin
	if dir.Magnitude < 0.5 then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, fxFolder }
	local range = rangeOf(w)
	local res = workspace:Raycast(origin, dir.Unit * range, params)
	local endPos = res and res.Position or (origin + dir.Unit * range)
	local tip = tool:FindFirstChild("Tip")
	drawShot(tip and tip.Position or origin, endPos, w.color, w.rainbow)
end

local function hookTool(tool)
	if not tool:IsA("Tool") or hooked[tool] or not tool:GetAttribute("Weapon") then
		return
	end
	hooked[tool] = true
	tool.Activated:Connect(function()
		holding = true
		shoot(tool)
	end)
	tool.Deactivated:Connect(function()
		holding = false
	end)
	tool.Unequipped:Connect(function()
		holding = false
	end)
end

local function watchContainer(container)
	for _, c in ipairs(container:GetChildren()) do
		hookTool(c)
	end
	container.ChildAdded:Connect(hookTool)
end

player.CharacterAdded:Connect(function(char)
	watchContainer(char)
	watchContainer(player:WaitForChild("Backpack"))
	-- Waffe automatisch in die Hand nehmen
	task.delay(1, function()
		local hum = char:FindFirstChildOfClass("Humanoid")
		local bp = player:FindFirstChildOfClass("Backpack")
		if hum and bp and not char:FindFirstChildOfClass("Tool") then
			for _, t in ipairs(bp:GetChildren()) do
				if t:IsA("Tool") and t:GetAttribute("Weapon") then
					hum:EquipTool(t)
					break
				end
			end
		end
	end)
end)
if player.Character then
	watchContainer(player.Character)
	watchContainer(player:WaitForChild("Backpack"))
end

---------------------------------------------------------------------------
-- Zielanzeige + Reichweiten-Ring
---------------------------------------------------------------------------
local highlight = new("Highlight", { FillTransparency = 0.75, OutlineTransparency = 0, Enabled = false,
	DepthMode = Enum.HighlightDepthMode.Occluded }, fxFolder)
local ring = new("CylinderHandleAdornment", { Height = 0.25, Transparency = 0.35, Color3 = BLUE, Visible = false,
	AlwaysOnTop = false, ZIndex = 0, CFrame = CFrame.new(0, -2.8, 0) * CFrame.Angles(math.rad(90), 0, 0) },
	player:WaitForChild("PlayerGui"))
-- eigenes ScreenGui ohne UIScale, damit der Text genau am Mauszeiger klebt
local aimGui = new("ScreenGui", { Name = "AimHUD", ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))
local hint = label(aimGui, { Size = UDim2.fromOffset(260, 26), Text = "", TextColor3 = RED, Font = Enum.Font.FredokaOne })
textStroke(hint, 1.8)

RunService.RenderStepped:Connect(function(dt)
	-- Rotierende Deko (Waffen im Laden, Pets auf der Base)
	for _, obj in ipairs(CollectionService:GetTagged("Spin")) do
		if obj:IsDescendantOf(workspace) then
			obj:PivotTo(obj:GetPivot() * CFrame.Angles(0, (obj:GetAttribute("SpinSpeed") or 1) * dt, 0))
		end
	end

	local tool = currentTool()
	local w = weaponOf(tool)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not w or not hrp or not head then
		ring.Visible = false
		highlight.Enabled = false
		hint.Text = ""
		holding = false
		return
	end

	if holding then
		shoot(tool)
	end

	local range = rangeOf(w)
	ring.Adornee = hrp
	ring.Radius = range
	ring.InnerRadius = math.max(0, range - 0.6)
	ring.Color3 = w.color
	ring.Visible = true

	local target = mouse.Target
	local model = target and target:FindFirstAncestorOfClass("Model")
	if model and model:GetAttribute("WildPet") then
		local d = (mouse.Hit.Position - head.Position).Magnitude
		local unlocked = state.Unlocked[tostring(model:GetAttribute("Arena"))]
		local ok = unlocked and d <= range
		highlight.Adornee = model
		highlight.OutlineColor = ok and GREEN or RED
		highlight.FillColor = ok and GREEN or RED
		highlight.Enabled = true
		if not unlocked then
			hint.Text = "🔒 Arena gesperrt"
		elseif not ok then
			hint.Text = "Zu weit weg! " .. math.floor(d) .. " / " .. math.floor(range)
		else
			hint.Text = ""
		end
		hint.Position = UDim2.fromOffset(mouse.X + 20, mouse.Y - 10)
	else
		highlight.Enabled = false
		hint.Text = ""
	end
end)

---------------------------------------------------------------------------
updateTop()
R.Ready:FireServer()
