--[[
	HUD: Geld, Schusskraft, Ball, naechstes Ziel, Event-Anzeige, Menue-Knoepfe,
	Entwickler-Fehleranzeige (nur Studio).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Util = require(Shared:WaitForChild("Util"))

local Hud = {}

function Hud.Init(UI, State)
	local new = UI.new
	local gui = UI.gui
	local d = State.data

	-- Obere Leiste
	local top = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(760, 52), BackgroundTransparency = 1 }, gui)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 10) }, top)
	local function pill(icon, color, width, order)
		local f = new("Frame", { Size = UDim2.fromOffset(width, 50), BackgroundColor3 = UI.DARK, BackgroundTransparency = 0.08, LayoutOrder = order }, top)
		UI.corner(f, 25)
		UI.border(f, color, 2.5)
		UI.label(f, { Size = UDim2.fromOffset(48, 50), Text = icon, TextXAlignment = Enum.TextXAlignment.Center })
		local v = UI.label(f, { Position = UDim2.fromOffset(48, 7), Size = UDim2.new(1, -60, 1, -14), Text = "0", TextColor3 = color, Font = Enum.Font.FredokaOne })
		UI.stroke(v, 1.5)
		return v, f
	end
	local moneyL = pill("💰", UI.GOLD, 290, 1)
	local powerL = pill("⚡", UI.BLUE, 210, 2)
	local ballL = pill("⚽", Color3.fromRGB(255, 255, 255), 220, 3)

	local goal = UI.label(gui, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(700, 24),
		TextXAlignment = Enum.TextXAlignment.Center, Text = "", TextColor3 = Color3.fromRGB(230, 235, 255) })
	UI.stroke(goal, 1.5)

	-- Event-Anzeige (oben rechts)
	local eventBox = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 64), Size = UDim2.fromOffset(250, 52), BackgroundColor3 = UI.DARK, BackgroundTransparency = 0.1 }, gui)
	UI.corner(eventBox, 14)
	local eventStroke = UI.border(eventBox, Color3.fromRGB(180, 190, 255), 2)
	local eventL = UI.label(eventBox, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 1, -8), Text = "", TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne })
	UI.stroke(eventL, 1.5)

	-- Menue links
	local menu = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 10), Size = UDim2.fromOffset(84, 560), BackgroundTransparency = 1 }, gui)
	new("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center }, menu)
	local function menuButton(icon, caption, color, key, order)
		local b = new("TextButton", { Size = UDim2.fromOffset(80, 80), BackgroundColor3 = UI.DARK, BackgroundTransparency = 0.08, Text = "", LayoutOrder = order, AutoButtonColor = true }, menu)
		UI.corner(b, 18)
		UI.border(b, color, 3)
		UI.label(b, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 42), Text = icon, TextXAlignment = Enum.TextXAlignment.Center })
		local cap = UI.label(b, { Position = UDim2.new(0, 2, 1, -27), Size = UDim2.new(1, -4, 0, 20), Text = caption, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne })
		UI.stroke(cap, 1.2)
		b.Activated:Connect(function()
			UI.sound(Config.Sounds.Click, 0.25, 1.4)
			UI.toggle(key)
		end)
	end
	menuButton("🐾", "Tiere", Color3.fromRGB(255, 160, 220), "Animals", 1)
	menuButton("📖", "Index", Color3.fromRGB(120, 230, 255), "Index", 2)
	menuButton("⚽", "Bälle", Color3.fromRGB(255, 255, 255), "Shop", 3)
	menuButton("⬆️", "Upgrades", UI.GREEN, "Upgrades", 4)
	menuButton("🗺️", "Teleport", UI.BLUE, "Teleport", 5)
	menuButton("💎", "Robux", Color3.fromRGB(120, 255, 170), "Robux", 6)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		local keys = { [Enum.KeyCode.P] = "Animals", [Enum.KeyCode.I] = "Index", [Enum.KeyCode.B] = "Shop", [Enum.KeyCode.U] = "Upgrades", [Enum.KeyCode.T] = "Teleport" }
		local key = keys[input.KeyCode]
		if key then
			UI.toggle(key)
		end
	end)

	local function update()
		local ball = Config.BallById[d.Ball] or Config.Balls[1]
		moneyL.Text = Util.Format(d.Money) .. "  (+" .. Util.Format(d.Income) .. "/s)"
		powerL.Text = Util.Format(d.Power)
		ballL.Text = ball.name .. " x" .. ball.power
		local nextW = Config.Worlds[d.MaxWorld + 1]
		if nextW then
			goal.Text = "🎯 Nächstes Ziel: " .. nextW.emoji .. " " .. nextW.name .. "  –  💰 " .. Util.Format(nextW.unlockCost) .. "  ⚡ " .. Util.Format(nextW.powerReq)
		else
			goal.Text = "🏆 Alle Welten freigeschaltet! Sammle alle Tiere im Index."
		end
	end
	State.Changed.Event:Connect(update)
	update()

	-- Event-Countdown
	RunService.Heartbeat:Connect(function()
		local ev = workspace:GetAttribute("Event")
		local nowT = workspace:GetServerTimeNow()
		if ev and ev ~= "" then
			local def = Config.Events[ev]
			local left = (workspace:GetAttribute("EventEndsAt") or nowT) - nowT
			eventL.Text = def.emoji .. " " .. def.name .. "  " .. Util.FormatTime(left)
			eventL.TextColor3 = ev == "FullMoon" and Color3.fromRGB(200, 210, 255) or UI.GOLD
			eventStroke.Color = eventL.TextColor3
		else
			local nextName = workspace:GetAttribute("NextEventName") or "FullMoon"
			local def = Config.Events[nextName] or Config.Events.FullMoon
			local left = (workspace:GetAttribute("NextEventAt") or nowT) - nowT
			eventL.Text = def.emoji .. " " .. def.name .. " in " .. Util.FormatTime(left)
			eventL.TextColor3 = Color3.fromRGB(220, 220, 240)
			eventStroke.Color = Color3.fromRGB(120, 125, 160)
		end
	end)

	-- Entwickler-Fehler (nur Studio)
	local errBox
	State.R.DevError.OnClientEvent:Connect(function(msg)
		if not errBox then
			errBox = new("ScrollingFrame", { Position = UDim2.fromOffset(100, 130), Size = UDim2.fromOffset(520, 220), BackgroundColor3 = Color3.fromRGB(60, 10, 10),
				BackgroundTransparency = 0.1, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 60 }, gui)
			UI.corner(errBox, 10)
			new("UIListLayout", { Padding = UDim.new(0, 4) }, errBox)
			local h = UI.label(errBox, { Size = UDim2.new(1, 0, 0, 24), Text = "⚠ FEHLER (bitte Screenshot schicken) – klicken zum Schließen", TextColor3 = UI.GOLD, ZIndex = 61 })
			h.Active = true
			h.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					errBox.Visible = false
				end
			end)
		end
		errBox.Visible = true
		local l = UI.label(errBox, { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextScaled = false, TextSize = 13, TextWrapped = true,
			Text = msg, TextColor3 = Color3.fromRGB(255, 210, 210), Font = Enum.Font.Code, ZIndex = 61 })
		local _ = l
	end)

	-- Kleiner Bounce beim Geldzuwachs
	local lastMoney = d.Money
	State.Changed.Event:Connect(function()
		if d.Money > lastMoney * 1.2 + 10 then
			local f = moneyL.Parent
			local sc = f:FindFirstChildOfClass("UIScale") or new("UIScale", {}, f)
			sc.Scale = 1.12
			TweenService:Create(sc, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
		lastMoney = d.Money
	end)
end

return Hud
