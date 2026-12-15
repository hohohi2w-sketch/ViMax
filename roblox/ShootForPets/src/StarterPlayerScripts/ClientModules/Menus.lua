--[[
	Menues: Tiere (ausruesten/verkaufen), Index, Ball-Shop, Upgrades, Teleport, Robux.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Util = require(Shared:WaitForChild("Util"))
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))
local BallModels = require(Shared:WaitForChild("BallModels"))

local Menus = {}

function Menus.Init(UI, State)
	local new = UI.new
	local d = State.data
	local R = State.R

	local function rarityText(label, rarity)
		label.TextColor3 = rarity.color
		if rarity.rainbow then
			label.TextColor3 = UI.WHITE
			UI.rainbowGradient(label)
		elseif rarity.gradient then
			new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(0, 235, 255), Color3.fromRGB(255, 90, 240)) }, label)
			label.TextColor3 = UI.WHITE
		end
	end

	local function popIn(obj, i)
		local sc = new("UIScale", { Scale = 0.6 }, obj)
		task.delay(math.min(i, 20) * 0.02, function()
			TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end)
	end

	-----------------------------------------------------------------------
	-- TIERE
	-----------------------------------------------------------------------
	UI.panel("Animals", "🐾 Meine Tiere", Color3.fromRGB(255, 160, 220), 800, 560)
	UI.refreshers.Animals = function(body)
		UI.clear(body)
		local header = new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, ZIndex = 6 }, body)
		local equippedCount = {}
		for _, k in ipairs(d.Equipped) do
			equippedCount[k] = (equippedCount[k] or 0) + 1
		end
		UI.label(header, { Size = UDim2.new(0.55, 0, 1, 0), ZIndex = 7,
			Text = "Ausgerüstet " .. #d.Equipped .. "/" .. (d.Slots or 5) .. "   •   +" .. Util.Format(d.Income) .. "/s" })
		UI.button(header, "⭐ Beste ausrüsten", Color3.fromRGB(80, 170, 90), UDim2.new(0.58, 0, 0, 2), UDim2.new(0.42, 0, 0, 44), function()
			R.EquipBest:FireServer()
		end).ZIndex = 7
		local holder = new("Frame", { Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 1, -56), BackgroundTransparency = 1, ZIndex = 6 }, body)
		local scroll = UI.scroll(holder, true, UDim2.fromOffset(170, 232))
		local list = {}
		for key, count in pairs(d.Inventory) do
			local id, v = Economy.SplitKey(key)
			if Config.AnimalById[id] then
				table.insert(list, { key = key, id = id, v = v, count = count, income = Economy.AnimalIncome(id, v) })
			end
		end
		table.sort(list, function(a, b)
			local ea, eb = equippedCount[a.key] or 0, equippedCount[b.key] or 0
			if (ea > 0) ~= (eb > 0) then
				return ea > 0
			end
			return a.income > b.income
		end)
		if #list == 0 then
			UI.label(holder, { Size = UDim2.new(1, 0, 0, 60), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7,
				Text = "Noch keine Tiere! Geh zur Schusslinie ⚽ und schieß einen Ball in die Welten." })
		end
		for i, e in ipairs(list) do
			local def = Config.AnimalById[e.id]
			local rarity = Config.Rarities[def.rarity]
			local card = new("Frame", { BackgroundColor3 = UI.ROW, LayoutOrder = i, ZIndex = 6 }, scroll)
			UI.corner(card, 14)
			local eq = equippedCount[e.key] or 0
			UI.border(card, eq > 0 and UI.GREEN or rarity.color, eq > 0 and 3 or 1.5)
			local vpHolder = new("Frame", { Size = UDim2.new(1, 0, 0, 100), BackgroundTransparency = 1, ZIndex = 7 }, card)
			if i <= 40 then
				UI.viewport(vpHolder, AnimalModels.Create(def, e.v), { ZIndex = 7 }, false)
			end
			local n = UI.label(card, { Position = UDim2.fromOffset(6, 100), Size = UDim2.new(1, -12, 0, 22), Text = def.name, Font = Enum.Font.FredokaOne, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			UI.stroke(n, 1.2)
			local r = UI.label(card, { Position = UDim2.fromOffset(6, 122), Size = UDim2.new(1, -12, 0, 16), Text = rarity.label .. (e.v ~= "Normal" and (" • " .. Config.Variants[e.v].label) or ""), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			rarityText(r, rarity)
			if e.v ~= "Normal" then
				r.TextColor3 = Config.Variants[e.v].color
				if e.v == "Rainbow" then
					UI.rainbowGradient(r)
				end
			end
			UI.label(card, { Position = UDim2.fromOffset(6, 140), Size = UDim2.new(1, -12, 0, 18), Text = "💰 +" .. Util.Format(e.income) .. "/s   x" .. e.count .. (eq > 0 and ("  ✅" .. eq) or ""), TextColor3 = UI.GOLD, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			if eq < e.count then
				UI.button(card, "Ausrüsten", Color3.fromRGB(70, 160, 90), UDim2.fromOffset(6, 164), UDim2.new(0.5, -9, 0, 30), function()
					R.Equip:FireServer(e.key)
				end).ZIndex = 8
			else
				UI.button(card, "Ablegen", UI.GREY, UDim2.fromOffset(6, 164), UDim2.new(0.5, -9, 0, 30), function()
					R.Unequip:FireServer(e.key)
				end).ZIndex = 8
			end
			if eq > 0 and eq < e.count then
				UI.button(card, "Ablegen", UI.GREY, UDim2.new(0.5, 3, 0, 164), UDim2.new(0.5, -9, 0, 30), function()
					R.Unequip:FireServer(e.key)
				end).ZIndex = 8
			else
				UI.button(card, "💰 " .. Util.Format(e.income * Config.SellFactor), Color3.fromRGB(190, 80, 80), UDim2.new(0.5, 3, 0, 164), UDim2.new(0.5, -9, 0, 30), function()
					R.Sell:FireServer(e.key, 1)
				end).ZIndex = 8
			end
			UI.label(card, { Position = UDim2.fromOffset(6, 198), Size = UDim2.new(1, -12, 0, 26), Text = "Welt " .. (def.world > 0 and def.world or "Event"), TextColor3 = Color3.fromRGB(170, 175, 200), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			popIn(card, i)
		end
	end

	-----------------------------------------------------------------------
	-- INDEX
	-----------------------------------------------------------------------
	local indexTab = 1
	UI.panel("Index", "📖 Tier-Index", Color3.fromRGB(120, 230, 255), 860, 580)
	UI.refreshers.Index = function(body)
		UI.clear(body)
		-- Fortschritt
		local total, found, variantsFound, variantsTotal = #Config.AllAnimals, 0, 0, #Config.AllAnimals * #Config.VariantOrder
		for _, a in ipairs(Config.AllAnimals) do
			local disc = d.Discovered[a.id]
			if disc then
				found = found + 1
				for _ in pairs(disc) do
					variantsFound = variantsFound + 1
				end
			end
		end
		local barBack = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Color3.fromRGB(40, 42, 60), ZIndex = 7 }, body)
		UI.corner(barBack, 15)
		local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(80, 220, 255), ZIndex = 8 }, barBack)
		UI.corner(fill, 15)
		TweenService:Create(fill, TweenInfo.new(0.6, Enum.EasingStyle.Quad), { Size = UDim2.new(found / total, 0, 1, 0) }):Play()
		local pl = UI.label(barBack, { Size = UDim2.fromScale(1, 1), Text = "Entdeckt: " .. found .. "/" .. total .. "   •   Varianten: " .. variantsFound .. "/" .. variantsTotal, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9 })
		UI.stroke(pl, 1.5)
		-- Tabs
		local tabs = new("Frame", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 7 }, body)
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }, tabs)
		for k = 1, #Config.Worlds + 1 do
			local isEvent = k > #Config.Worlds
			local w = Config.Worlds[k]
			local b = UI.button(tabs, isEvent and "🌕" or w.emoji, k == indexTab and Color3.fromRGB(80, 160, 255) or UI.GREY, UDim2.new(), UDim2.fromOffset(70, 40), function()
				indexTab = k
				UI.refresh("Index")
			end)
			b.LayoutOrder = k
			b.ZIndex = 8
		end
		local tabName = indexTab > #Config.Worlds and "🌕 Vollmond-Event-Tiere" or (Config.Worlds[indexTab].emoji .. " Welt " .. indexTab .. ": " .. Config.Worlds[indexTab].name)
		UI.label(body, { Position = UDim2.fromOffset(0, 82), Size = UDim2.new(1, 0, 0, 24), Text = tabName, Font = Enum.Font.FredokaOne, ZIndex = 7 })
		local holder = new("Frame", { Position = UDim2.fromOffset(0, 112), Size = UDim2.new(1, 0, 1, -112), BackgroundTransparency = 1, ZIndex = 6 }, body)
		local scroll = UI.scroll(holder, true, UDim2.fromOffset(150, 210))
		local animals = indexTab > #Config.Worlds and Config.EventAnimals or Config.Worlds[indexTab].animals
		for i, def in ipairs(animals) do
			local rarity = Config.Rarities[def.rarity]
			local disc = d.Discovered[def.id]
			local card = new("Frame", { BackgroundColor3 = disc and UI.ROW or Color3.fromRGB(28, 30, 42), LayoutOrder = i, ZIndex = 6 }, scroll)
			UI.corner(card, 14)
			UI.border(card, rarity.color, disc and 2.5 or 1)
			local vpHolder = new("Frame", { Size = UDim2.new(1, 0, 0, 110), BackgroundTransparency = 1, ZIndex = 7 }, card)
			local model = AnimalModels.Create(def, "Normal")
			if not disc then
				AnimalModels.MakeSilhouette(model)
			end
			UI.viewport(vpHolder, model, { ZIndex = 7 }, disc ~= nil)
			local n = UI.label(card, { Position = UDim2.fromOffset(6, 110), Size = UDim2.new(1, -12, 0, 22), Text = disc and def.name or "???", Font = Enum.Font.FredokaOne, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			UI.stroke(n, 1.2)
			local r = UI.label(card, { Position = UDim2.fromOffset(6, 132), Size = UDim2.new(1, -12, 0, 16), Text = rarity.label, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			rarityText(r, rarity)
			UI.label(card, { Position = UDim2.fromOffset(6, 150), Size = UDim2.new(1, -12, 0, 16), Text = "💰 +" .. Util.Format(def.income) .. "/s", TextColor3 = UI.GOLD, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			-- Varianten-Punkte
			local dots = new("Frame", { Position = UDim2.new(0.5, -60, 0, 174), Size = UDim2.fromOffset(120, 22), BackgroundTransparency = 1, ZIndex = 7 }, card)
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4) }, dots)
			for j, v in ipairs(Config.VariantOrder) do
				local has = disc and disc[v]
				local dot = new("Frame", { Size = UDim2.fromOffset(18, 18), BackgroundColor3 = has and Config.Variants[v].color or Color3.fromRGB(55, 58, 75), LayoutOrder = j, ZIndex = 8 }, dots)
				UI.corner(dot, 9)
				if has and v == "Rainbow" then
					dot.BackgroundColor3 = UI.WHITE
					UI.rainbowGradient(dot)
				end
				UI.border(dot, Color3.new(0, 0, 0), 1)
			end
			popIn(card, i)
		end
	end

	-----------------------------------------------------------------------
	-- BALL-SHOP
	-----------------------------------------------------------------------
	UI.panel("Shop", "⚽ Ball-Shop", Color3.fromRGB(255, 255, 255), 760, 560)
	UI.refreshers.Shop = function(body)
		UI.clear(body)
		local scroll = UI.scroll(body, false)
		for i, b in ipairs(Config.Balls) do
			local row = UI.row(scroll, i, 96, b.trail)
			local vpHolder = new("Frame", { Position = UDim2.fromOffset(18, 4), Size = UDim2.fromOffset(88, 88), BackgroundTransparency = 1, ZIndex = 7 }, row)
			UI.viewport(vpHolder, BallModels.Build(b, 2), { ZIndex = 7 }, true)
			local n = UI.label(row, { Position = UDim2.fromOffset(116, 10), Size = UDim2.new(0.5, -116, 0, 32), Text = b.name, TextColor3 = b.trail, Font = Enum.Font.FredokaOne, ZIndex = 7 })
			UI.stroke(n, 1.5)
			UI.label(row, { Position = UDim2.fromOffset(116, 50), Size = UDim2.new(0.5, -116, 0, 26), Text = "⚡ Kraft x" .. b.power .. "    🍀 Glück x" .. b.luck, TextColor3 = Color3.fromRGB(210, 215, 235), ZIndex = 7 })
			local pos, size = UDim2.new(0.62, 0, 0, 22), UDim2.new(0.38, -14, 0, 50)
			if d.Ball == b.id then
				UI.label(row, { Position = pos, Size = size, Text = "✅ Ausgerüstet", TextColor3 = UI.GREEN, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 7 })
			elseif d.Balls[b.id] then
				UI.button(row, "Ausrüsten", Color3.fromRGB(70, 140, 230), pos, size, function()
					R.BuyBall:FireServer(b.id)
				end).ZIndex = 8
			elseif b.premium then
				UI.button(row, "💎 Robux", Color3.fromRGB(40, 180, 90), pos, size, function()
					R.BuyBall:FireServer(b.id)
				end).ZIndex = 8
			else
				local can = d.Money >= b.cost
				UI.button(row, "💰 " .. Util.Format(b.cost), can and Color3.fromRGB(70, 170, 90) or UI.GREY, pos, size, function()
					R.BuyBall:FireServer(b.id)
				end).ZIndex = 8
			end
			popIn(row, i)
		end
	end

	-----------------------------------------------------------------------
	-- UPGRADES
	-----------------------------------------------------------------------
	UI.panel("Upgrades", "⬆️ Upgrades", UI.GREEN, 760, 560)
	UI.refreshers.Upgrades = function(body)
		UI.clear(body)
		local scroll = UI.scroll(body, false)
		local mach = Config.Machine[d.MachineLevel]
		local nextMach = Config.Machine[d.MachineLevel + 1]
		local items = {
			{ icon = "🐾", title = "Tier-Plätze", info = "Ausrüstbar: " .. (d.Slots or 5) .. " / " .. (Config.MaxSlots + (d.Passes.ExtraSlots and 3 or 0)), cost = Economy.SlotCost(d.SlotLevel), kind = "Slots", color = Color3.fromRGB(255, 160, 220) },
			{ icon = "🍀", title = "Glück  (Stufe " .. d.LuckLevel .. "/" .. Config.LuckUpgrade.max .. ")", info = "+10% Glück pro Stufe – seltenere Tiere & Varianten", cost = Economy.LuckCost(d.LuckLevel), kind = "Luck", color = UI.GREEN },
			{ icon = "💰", title = "Geld-Boost  (Stufe " .. d.MoneyLevel .. "/" .. Config.MoneyUpgrade.max .. ")", info = "+10% Einkommen pro Stufe", cost = Economy.MoneyCost(d.MoneyLevel), kind = "Money", color = UI.GOLD },
			{ icon = "🥊", title = "Trainingsmaschine Lv." .. d.MachineLevel .. " " .. mach.name, info = "⚡ +" .. Util.Format(mach.rate) .. "/s" .. (nextMach and ("  →  +" .. Util.Format(nextMach.rate) .. "/s (" .. nextMach.name .. ")") or "  (Maximum)"), cost = nextMach and nextMach.cost, kind = "Machine", color = UI.BLUE },
		}
		for i, it in ipairs(items) do
			local row = UI.row(scroll, i, 86, it.color)
			UI.label(row, { Position = UDim2.fromOffset(18, 8), Size = UDim2.fromOffset(60, 70), Text = it.icon, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			local t = UI.label(row, { Position = UDim2.fromOffset(86, 10), Size = UDim2.new(0.62, -86, 0, 32), Text = it.title, TextColor3 = it.color, Font = Enum.Font.FredokaOne, ZIndex = 7 })
			UI.stroke(t, 1.4)
			UI.label(row, { Position = UDim2.fromOffset(86, 46), Size = UDim2.new(0.62, -86, 0, 26), Text = it.info, TextColor3 = Color3.fromRGB(210, 215, 235), ZIndex = 7 })
			if it.cost then
				UI.button(row, "💰 " .. Util.Format(it.cost), d.Money >= it.cost and Color3.fromRGB(70, 170, 90) or UI.GREY, UDim2.new(0.64, 0, 0, 18), UDim2.new(0.36, -14, 0, 50), function()
					R.BuyUpgrade:FireServer(it.kind)
				end).ZIndex = 8
			else
				UI.label(row, { Position = UDim2.new(0.64, 0, 0, 18), Size = UDim2.new(0.36, -14, 0, 50), Text = "⭐ MAX", TextColor3 = UI.GOLD, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 7 })
			end
		end
		-- naechste Welt
		local nextW = Config.Worlds[d.MaxWorld + 1]
		if nextW then
			local row = UI.row(scroll, 10, 86, nextW.accent)
			UI.label(row, { Position = UDim2.fromOffset(18, 8), Size = UDim2.fromOffset(60, 70), Text = nextW.emoji, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
			local t = UI.label(row, { Position = UDim2.fromOffset(86, 10), Size = UDim2.new(0.62, -86, 0, 32), Text = "Welt " .. (d.MaxWorld + 1) .. ": " .. nextW.name, TextColor3 = nextW.accent, Font = Enum.Font.FredokaOne, ZIndex = 7 })
			UI.stroke(t, 1.4)
			UI.label(row, { Position = UDim2.fromOffset(86, 46), Size = UDim2.new(0.62, -86, 0, 26), Text = "Benötigt ⚡ " .. Util.Format(nextW.powerReq) .. " effektive Schusskraft", TextColor3 = Color3.fromRGB(210, 215, 235), ZIndex = 7 })
			UI.button(row, "🔓 " .. Util.Format(nextW.unlockCost), d.Money >= nextW.unlockCost and Color3.fromRGB(220, 150, 40) or UI.GREY, UDim2.new(0.64, 0, 0, 18), UDim2.new(0.36, -14, 0, 50), function()
				R.UnlockWorld:FireServer(d.MaxWorld + 1)
			end).ZIndex = 8
		end
	end

	-----------------------------------------------------------------------
	-- TELEPORT
	-----------------------------------------------------------------------
	UI.panel("Teleport", "🗺️ Teleport", UI.BLUE, 640, 560)
	UI.refreshers.Teleport = function(body)
		UI.clear(body)
		local scroll = UI.scroll(body, false)
		local places = {
			{ "🏠 Meine Base", "Base" }, { "⚽ Schusslinie", "Shooting" }, { "🛒 Ball-Shop", "Shop" }, { "⚽ Zu meinem Ball", "Ball" },
		}
		for i, pl in ipairs(places) do
			local row = UI.row(scroll, i, 54)
			UI.button(row, pl[1], Color3.fromRGB(70, 130, 220), UDim2.fromOffset(8, 6), UDim2.new(1, -16, 1, -12), function()
				R.Teleport:FireServer(pl[2])
				UI.close("Teleport")
			end).ZIndex = 8
		end
		for k, w in ipairs(Config.Worlds) do
			local row = UI.row(scroll, 10 + k, 62, w.accent)
			local t = UI.label(row, { Position = UDim2.fromOffset(20, 6), Size = UDim2.new(0.58, -20, 0, 28), Text = w.emoji .. " Welt " .. k .. ": " .. w.name, TextColor3 = w.accent, Font = Enum.Font.FredokaOne, ZIndex = 7 })
			UI.stroke(t, 1.3)
			UI.label(row, { Position = UDim2.fromOffset(20, 36), Size = UDim2.new(0.58, -20, 0, 20), Text = "⚡ ab " .. Util.Format(w.powerReq) .. " Kraft", TextColor3 = Color3.fromRGB(200, 205, 225), ZIndex = 7 })
			if k <= d.MaxWorld then
				UI.button(row, "Teleport", Color3.fromRGB(70, 170, 90), UDim2.new(0.6, 0, 0, 10), UDim2.new(0.4, -12, 0, 42), function()
					R.Teleport:FireServer("World", k)
					UI.close("Teleport")
				end).ZIndex = 8
			else
				local can = k == d.MaxWorld + 1 and d.Money >= w.unlockCost
				UI.button(row, "🔒 " .. Util.Format(w.unlockCost), can and Color3.fromRGB(220, 150, 40) or UI.GREY, UDim2.new(0.6, 0, 0, 10), UDim2.new(0.4, -12, 0, 42), function()
					R.UnlockWorld:FireServer(k)
				end).ZIndex = 8
			end
		end
	end

	-----------------------------------------------------------------------
	-- ROBUX
	-----------------------------------------------------------------------
	UI.panel("Robux", "💎 Robux-Shop", Color3.fromRGB(120, 255, 170), 700, 520)
	UI.refreshers.Robux = function(body)
		UI.clear(body)
		local scroll = UI.scroll(body, false)
		local note = UI.row(scroll, 0, 40)
		UI.label(note, { Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 1, -12), Text = "Alles ist optional – das Spiel ist komplett kostenlos durchspielbar! 💚", TextColor3 = UI.GREEN, ZIndex = 7 })
		local items = {}
		for _, p in ipairs(Config.GamePasses) do
			table.insert(items, p)
		end
		for _, p in ipairs(Config.DevProducts) do
			table.insert(items, p)
		end
		for i, it in ipairs(items) do
			local color = it.isPass and UI.GOLD or UI.GREEN
			local row = UI.row(scroll, i, 74, color)
			local t = UI.label(row, { Position = UDim2.fromOffset(20, 8), Size = UDim2.new(0.62, -20, 0, 30), Text = (it.isPass and "⭐ " or "") .. it.name, TextColor3 = color, Font = Enum.Font.FredokaOne, ZIndex = 7 })
			UI.stroke(t, 1.3)
			UI.label(row, { Position = UDim2.fromOffset(20, 42), Size = UDim2.new(0.62, -20, 0, 22), Text = it.desc, TextColor3 = Color3.fromRGB(210, 215, 235), ZIndex = 7 })
			if it.isPass and d.Passes[it.key] then
				UI.label(row, { Position = UDim2.new(0.64, 0, 0, 14), Size = UDim2.new(0.36, -14, 0, 46), Text = "✅ Gekauft", TextColor3 = UI.GREEN, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 7 })
			else
				UI.button(row, "R$ " .. it.price, Color3.fromRGB(40, 175, 80), UDim2.new(0.64, 0, 0, 14), UDim2.new(0.36, -14, 0, 46), function()
					R.BuyRobux:FireServer(it.key)
				end).ZIndex = 8
			end
		end
	end

	-- Aktualisieren, wenn sich Daten aendern (nur geoeffnete Menues)
	State.Changed.Event:Connect(function(full)
		if full then
			UI.refreshOpen()
		end
	end)
	R.OpenMenu.OnClientEvent:Connect(function(key)
		UI.open(key)
	end)
end

return Menus
