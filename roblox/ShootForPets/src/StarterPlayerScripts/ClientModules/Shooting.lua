--[[
	Schuss auf dem Client:
	  - animierte Kraftleiste (Rot / Gruen / Regenbogen), Klick/Tippen/Leertaste = Schuss
	  - Ball fliegt synchron zur Server-Flugbahn (Flug, Huepfen, Rollen) mit Schweif + Sounds
	  - Kamera folgt dem eigenen Ball
	  - Fang-Animation + Fang-Karte (Seltenheit, Variante, NEU!)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Util = require(Shared:WaitForChild("Util"))
local BallPhysics = require(Shared:WaitForChild("BallPhysics"))
local BallModels = require(Shared:WaitForChild("BallModels"))
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Shooting = {}

function Shooting.Init(UI, State)
	local new = UI.new
	local R = State.R
	local S = Config.Shot
	local fx = new("Folder", { Name = "BallFX" }, workspace)

	-------------------------------------------------------------------
	-- Kraftleiste
	-------------------------------------------------------------------
	local bar = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -30), Size = UDim2.fromOffset(640, 150),
		BackgroundColor3 = UI.DARK, BackgroundTransparency = 0.1, Visible = false, ZIndex = 30 }, UI.gui)
	UI.corner(bar, 18)
	UI.border(bar, UI.WHITE, 2.5)
	local barScale = new("UIScale", {}, bar)
	local title = UI.label(bar, { Position = UDim2.fromOffset(16, 6), Size = UDim2.new(1, -80, 0, 28), Text = "⚽ Triff den richtigen Moment!", Font = Enum.Font.FredokaOne, ZIndex = 31 })
	UI.stroke(title, 1.5)
	local track = new("Frame", { Position = UDim2.fromOffset(20, 40), Size = UDim2.new(1, -40, 0, 40), BackgroundColor3 = Color3.fromRGB(220, 50, 50), ZIndex = 31 }, bar)
	UI.corner(track, 10)
	UI.border(track, Color3.new(0, 0, 0), 2)
	new("UIGradient", { Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 20, 20)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 80, 60)), ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 20, 20)),
	}) }, track)
	local green = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(S.GreenHalfWidth * 2, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(60, 210, 90), BorderSizePixel = 0, ZIndex = 32 }, track)
	new("UIGradient", { Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 160, 70)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 255, 140)), ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 160, 70)),
	}) }, green)
	local rainbow = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(S.RainbowHalfWidth * 2, 0, 1, 0), BackgroundColor3 = UI.WHITE, BorderSizePixel = 0, ZIndex = 33 }, track)
	UI.rainbowGradient(rainbow)
	local marker = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 8, 1, 18), BackgroundColor3 = UI.WHITE, ZIndex = 34 }, track)
	UI.corner(marker, 4)
	UI.border(marker, Color3.new(0, 0, 0), 2)
	local kickBtn = UI.button(bar, "⚽ SCHIESSEN!", Color3.fromRGB(255, 150, 30), UDim2.new(0.5, -130, 0, 92), UDim2.fromOffset(260, 50), function() end)
	kickBtn.ZIndex = 35
	local cancelBtn = UI.button(bar, "X", UI.GREY, UDim2.new(1, -52, 0, 6), UDim2.fromOffset(40, 34), function() end)
	cancelBtn.ZIndex = 35
	local hint = UI.label(bar, { Position = UDim2.new(0, 20, 0, 98), Size = UDim2.fromOffset(150, 36), Text = "Klick / Tippen / Leertaste", TextColor3 = Color3.fromRGB(190, 195, 215), TextScaled = true, ZIndex = 31 })
	local _ = hint

	local charge = nil -- { t0, period }
	local function hideBar()
		charge = nil
		bar.Visible = false
	end
	local function kick()
		if not charge then
			return
		end
		R.Kick:FireServer(workspace:GetServerTimeNow())
		charge = nil
		UI.sound(Config.Sounds.Kick, 0.9, 0.7)
		task.delay(0.6, function()
			if not charge then
				bar.Visible = false
			end
		end)
	end
	kickBtn.Activated:Connect(kick)
	cancelBtn.Activated:Connect(function()
		R.CancelCharge:FireServer()
		hideBar()
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not charge then
			return
		end
		if input.KeyCode == Enum.KeyCode.Space then
			kick()
		elseif not processed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			kick()
		end
	end)

	-- Grosser "Schiessen"-Knopf, sobald man auf der Schusslinie steht
	local shootBtn = UI.button(UI.gui, "⚽ SCHIESSEN  [E]", Color3.fromRGB(255, 140, 40), UDim2.new(0.5, -150, 1, -110), UDim2.fromOffset(300, 74), function()
		R.RequestCharge:FireServer()
	end)
	shootBtn.Visible = false
	shootBtn.ZIndex = 29
	local myBallActive = false
	local function onLine()
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return false
		end
		local p = hrp.Position
		return math.abs(p.Z - Config.Layout.TeeZ) < 10 and math.abs(p.X) < 150 and math.abs(p.Y) < 8
	end
	RunService.Heartbeat:Connect(function()
		shootBtn.Visible = onLine() and not charge and not bar.Visible and not myBallActive and not State.data.Training
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.E and shootBtn.Visible then
			R.RequestCharge:FireServer()
		end
	end)

	R.ChargeStarted.OnClientEvent:Connect(function(t0, period)
		charge = { t0 = t0, period = period }
		bar.Visible = true
		title.Text = "⚽ Triff den richtigen Moment!"
		title.TextColor3 = UI.WHITE
		barScale.Scale = 0.7
		TweenService:Create(barScale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end)

	RunService.RenderStepped:Connect(function()
		if charge then
			local pos = Economy.BarPosition(workspace:GetServerTimeNow() - charge.t0, charge.period)
			marker.Position = UDim2.fromScale(pos, 0.5)
		end
	end)

	-- Ergebnis des Schusses
	local resultLabel = UI.label(UI.gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.32), Size = UDim2.fromOffset(700, 90),
		Text = "", TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, Visible = false, ZIndex = 40 })
	UI.stroke(resultLabel, 3)
	local resultScale = new("UIScale", {}, resultLabel)
	local resultGradient

	local function shake(strength, duration)
		local start = os.clock()
		local conn
		conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - start
			if t > duration then
				conn:Disconnect()
				return
			end
			local k = strength * (1 - t / duration)
			camera.CFrame = camera.CFrame * CFrame.new((math.random() - 0.5) * k, (math.random() - 0.5) * k, 0)
		end)
	end

	R.ShotResult.OnClientEvent:Connect(function(zone, mult, world, effPower, barPos)
		marker.Position = UDim2.fromScale(barPos, 0.5)
		local w = Config.Worlds[world]
		if resultGradient then
			resultGradient:Destroy()
			resultGradient = nil
		end
		if zone == "rainbow" then
			resultLabel.Text = "🌈 PERFEKT! x" .. string.format("%.1f", mult) .. " + GLÜCK!"
			resultLabel.TextColor3 = UI.WHITE
			resultGradient = UI.rainbowGradient(resultLabel)
			UI.flash(Color3.fromRGB(255, 255, 255), 0.6)
			shake(1.2, 0.5)
			UI.sound(Config.Sounds.Catch, 0.8, 1.6)
		elseif zone == "green" then
			resultLabel.Text = "✅ GUTER SCHUSS! x" .. string.format("%.2f", mult)
			resultLabel.TextColor3 = UI.GREEN
			shake(0.4, 0.25)
		else
			resultLabel.Text = "❌ Schwacher Schuss x" .. string.format("%.2f", mult)
			resultLabel.TextColor3 = UI.RED
		end
		title.Text = "Ziel: " .. w.emoji .. " " .. w.name .. "  (⚡ " .. Util.Format(effPower) .. ")"
		resultLabel.Visible = true
		resultScale.Scale = 0.4
		TweenService:Create(resultScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		task.delay(2.2, function()
			resultLabel.Visible = false
		end)
	end)

	-------------------------------------------------------------------
	-- Ball-Darstellung
	-------------------------------------------------------------------
	local balls = {}
	local following = nil
	local camBtn = UI.button(UI.gui, "📷 Kamera zurück", UI.GREY, UDim2.new(1, -230, 1, -80), UDim2.fromOffset(210, 50), function() end)
	camBtn.Visible = false
	camBtn.ZIndex = 30
	local distLabel = UI.label(UI.gui, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 92), Size = UDim2.fromOffset(500, 34), Text = "", Visible = false,
		TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 30 })
	UI.stroke(distLabel, 2)

	local function stopFollow()
		following = nil
		camBtn.Visible = false
		distLabel.Visible = false
		camera.CameraType = Enum.CameraType.Custom
	end
	camBtn.Activated:Connect(stopFollow)

	local function ballPos(b, t)
		local s, y = BallPhysics.At(b.samples, t)
		return b.start + b.dir * s + Vector3.new(0, y - Config.Layout.BallRadius, 0), s
	end

	R.BallLaunched.OnClientEvent:Connect(function(info)
		local samples = {}
		for i = 1, #info.path, 3 do
			table.insert(samples, { info.path[i], info.path[i + 1], info.path[i + 2] })
		end
		local def = Config.BallById[info.ball] or Config.Balls[1]
		local model = BallModels.Build(def, Config.Layout.BallRadius)
		model:PivotTo(CFrame.new(info.start))
		model.Parent = fx
		local b = {
			id = info.id, owner = info.owner, model = model, samples = samples, start = info.start, dir = info.dir,
			launch = info.launch, duration = samples[#samples][1], bounces = info.bounces or {}, nextBounce = 1,
			spin = CFrame.new(), world = info.world, zone = info.zone,
		}
		balls[info.id] = b
		if info.zone == "rainbow" then
			local trail = model:FindFirstChildWhichIsA("Trail", true)
			if trail then
				trail.Color = UI.rainbowSequence()
				trail.Lifetime = 1
			end
		end
		if info.owner == player.UserId then
			myBallActive = true
			following = b
			camBtn.Visible = true
			distLabel.Visible = true
			camera.CameraType = Enum.CameraType.Scriptable
		end
	end)

	local function removeBall(id)
		local b = balls[id]
		if b then
			if b.owner == player.UserId then
				myBallActive = false
			end
			balls[id] = nil
			b.model:Destroy()
			if following == b then
				task.delay(2.5, function()
					if following == b or following == nil then
						stopFollow()
					end
				end)
			end
		end
	end
	R.BallEnded.OnClientEvent:Connect(removeBall)

	RunService.RenderStepped:Connect(function(dt)
		local now = workspace:GetServerTimeNow()
		for _, b in pairs(balls) do
			local t = math.clamp(now - b.launch, 0, b.duration)
			local pos, s = ballPos(b, t)
			local prevPos = b.lastPos or pos
			local vel = (pos - prevPos) / math.max(dt, 1e-3)
			b.lastPos = pos
			-- Rotation passend zur Bewegung
			local horiz = Vector3.new(vel.X, 0, vel.Z)
			if horiz.Magnitude > 0.1 then
				local axis = horiz.Unit:Cross(Vector3.new(0, 1, 0))
				local angle = -horiz.Magnitude * dt / Config.Layout.BallRadius
				b.spin = CFrame.fromAxisAngle(axis, angle) * b.spin
			end
			b.model:PivotTo(CFrame.new(pos) * b.spin)
			-- Aufprall-Sounds + Staub
			local bt = b.bounces[b.nextBounce]
			if bt and now - b.launch >= bt then
				b.nextBounce = b.nextBounce + 1
				if (camera.CFrame.Position - pos).Magnitude < 250 then
					UI.sound(Config.Sounds.Bounce, 0.6, 1.1)
				end
				local dust = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(pos - Vector3.new(0, 1.5, 0)) }, fx)
				local pe = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(230, 220, 200)),
					Size = NumberSequence.new(1.5, 4), Transparency = NumberSequence.new(0.4, 1), Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(4, 8),
					SpreadAngle = Vector2.new(60, 60), Rate = 0 }, dust)
				pe:Emit(12)
				Debris:AddItem(dust, 1.5)
			end
			if following == b then
				local back = Vector3.new(-b.dir.X, 0, -b.dir.Z)
				local target = CFrame.lookAt(pos + back * 34 + Vector3.new(0, 16, 0), pos)
				camera.CFrame = camera.CFrame:Lerp(target, math.clamp(dt * 5, 0, 1))
				local worldNow = Economy.WorldAtDistance(Config.Layout.TeeZ - pos.Z)
				local w = Config.Worlds[worldNow]
				distLabel.Text = "📏 " .. math.floor(s) .. " Studs" .. (w and ("   " .. w.emoji .. " " .. w.name) or "")
				distLabel.TextColor3 = w and w.accent or UI.WHITE
			end
		end
	end)

	-------------------------------------------------------------------
	-- Fang
	-------------------------------------------------------------------
	local card = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(380, 470), BackgroundColor3 = UI.DARK,
		Visible = false, ZIndex = 45 }, UI.gui)
	UI.corner(card, 22)
	local cardStroke = UI.border(card, UI.WHITE, 4)
	local cardScale = new("UIScale", {}, card)
	local cardTitle = UI.label(card, { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 44), Text = "GEFANGEN!", TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 46 })
	UI.stroke(cardTitle, 2.5)
	local vpHolder = new("Frame", { Position = UDim2.fromOffset(20, 58), Size = UDim2.new(1, -40, 0, 230), BackgroundTransparency = 1, ZIndex = 46 }, card)
	local cardName = UI.label(card, { Position = UDim2.fromOffset(10, 292), Size = UDim2.new(1, -20, 0, 40), Text = "", TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 46 })
	UI.stroke(cardName, 2)
	local cardRarity = UI.label(card, { Position = UDim2.fromOffset(10, 334), Size = UDim2.new(1, -20, 0, 30), Text = "", TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 46 })
	UI.stroke(cardRarity, 2)
	local cardVariant = UI.label(card, { Position = UDim2.fromOffset(10, 366), Size = UDim2.new(1, -20, 0, 28), Text = "", TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 46 })
	UI.stroke(cardVariant, 2)
	local cardIncome = UI.label(card, { Position = UDim2.fromOffset(10, 398), Size = UDim2.new(1, -20, 0, 28), Text = "", TextColor3 = UI.GOLD, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 46 })
	local newBadge = UI.label(card, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -30, 0, 26), Size = UDim2.fromOffset(110, 40), Rotation = 15, Text = "NEU!",
		BackgroundColor3 = Color3.fromRGB(255, 60, 90), BackgroundTransparency = 0, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, ZIndex = 47, Visible = false })
	UI.corner(newBadge, 12)
	local cardHint = UI.label(card, { Position = UDim2.fromOffset(10, 432), Size = UDim2.new(1, -20, 0, 26), Text = "Tippen zum Schließen", TextColor3 = Color3.fromRGB(170, 175, 200), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 46 })
	local _ = cardHint
	local cardGradients = {}
	card.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			card.Visible = false
		end
	end)
	card.Active = true

	local function showCard(def, variant, isNew, newVariant)
		for _, g in ipairs(cardGradients) do
			g:Destroy()
		end
		cardGradients = {}
		UI.clear(vpHolder)
		local rarity = Config.Rarities[def.rarity]
		local v = Config.Variants[variant]
		UI.viewport(vpHolder, AnimalModels.Create(def, variant), { ZIndex = 46 }, true)
		cardName.Text = def.name
		cardRarity.Text = rarity.label
		cardRarity.TextColor3 = rarity.color
		cardStroke.Color = rarity.color
		if rarity.rainbow then
			cardRarity.TextColor3 = UI.WHITE
			table.insert(cardGradients, UI.rainbowGradient(cardRarity))
			table.insert(cardGradients, UI.rainbowGradient(cardStroke))
			cardStroke.Color = UI.WHITE
		end
		cardVariant.Text = variant ~= "Normal" and ("✨ " .. v.label .. "-Variante (x" .. v.mult .. ")") or ""
		cardVariant.TextColor3 = v.color
		if variant == "Rainbow" then
			cardVariant.TextColor3 = UI.WHITE
			table.insert(cardGradients, UI.rainbowGradient(cardVariant))
		end
		cardIncome.Text = "💰 +" .. Util.Format(Economy.AnimalIncome(def.id, variant)) .. " Geld/s"
		newBadge.Visible = isNew or newVariant
		newBadge.Text = isNew and "NEU!" or "NEUE VARIANTE!"
		newBadge.Size = isNew and UDim2.fromOffset(110, 40) or UDim2.fromOffset(190, 40)
		card.Visible = true
		cardScale.Scale = 0.3
		TweenService:Create(cardScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		local big = rarity.order >= 5 or variant == "Diamond" or variant == "Rainbow"
		if big then
			UI.flash(variant == "Rainbow" and Color3.fromRGB(255, 200, 255) or rarity.color, 0.7)
			shake(1.5, 0.6)
			cardTitle.Text = variant == "Rainbow" and "🌈 UNGLAUBLICH! 🌈" or "⭐ WAHNSINN! ⭐"
		else
			cardTitle.Text = "GEFANGEN!"
		end
		task.delay(big and 6 or 3.5, function()
			card.Visible = false
		end)
	end

	-- Fang-Animation in der Welt
	local function catchAnimation(def, variant, pos)
		local rarity = Config.Rarities[def.rarity]
		local color = variant == "Normal" and rarity.color or Config.Variants[variant].color
		-- Lichtsaeule
		local beam = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Material = Enum.Material.Neon, Color = color, Transparency = 0.3,
			Size = Vector3.new(80, 3, 3), Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(pos + Vector3.new(0, 40, 0)) * CFrame.Angles(0, 0, math.rad(90)) }, fx)
		TweenService:Create(beam, TweenInfo.new(1.6), { Transparency = 1, Size = Vector3.new(80, 0.2, 0.2) }):Play()
		Debris:AddItem(beam, 1.8)
		-- Schockwelle
		local ring = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Material = Enum.Material.Neon, Color = color, Transparency = 0.2,
			Size = Vector3.new(0.3, 2, 2), Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)) }, fx)
		TweenService:Create(ring, TweenInfo.new(0.8, Enum.EasingStyle.Quad), { Transparency = 1, Size = Vector3.new(0.3, 30, 30) }):Play()
		Debris:AddItem(ring, 1)
		-- Tier springt in die Hoehe und wird eingesaugt
		local model = AnimalModels.Create(def, variant)
		local start = CFrame.new(pos + Vector3.new(0, AnimalModels.GroundOffset(def), 0))
		model:PivotTo(start)
		model.Parent = fx
		local t0 = os.clock()
		local conn
		conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			if t > 1.3 or not model.Parent then
				conn:Disconnect()
				model:Destroy()
				return
			end
			local up = math.sin(math.min(t / 0.8, 1) * math.pi) * 6
			local k = t < 0.8 and 1 or (1 - (t - 0.8) / 0.5)
			model:PivotTo(start * CFrame.new(0, up, 0) * CFrame.Angles(0, t * 12, 0))
			if t > 0.8 and k > 0.05 then
				model:ScaleTo(math.max(0.05, k))
			end
		end)
		-- Funken
		local burst = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(pos + Vector3.new(0, 2, 0)) }, fx)
		local pe = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(color, Color3.new(1, 1, 1)), LightEmission = 1,
			Size = NumberSequence.new(1.2, 0), Lifetime = NumberRange.new(0.6, 1.2), Speed = NumberRange.new(10, 25), SpreadAngle = Vector2.new(180, 180), Rate = 0 }, burst)
		pe:Emit((rarity.order >= 5 or variant == "Diamond" or variant == "Rainbow") and 120 or 50)
		Debris:AddItem(burst, 2)
		UI.sound(Config.Sounds.Catch, 0.8, 1)
	end

	R.BallCaught.OnClientEvent:Connect(function(id, ownerId, ownerName, animalId, variant, pos, isNew, newVariant)
		local def = Config.AnimalById[animalId]
		if not def then
			return
		end
		if (camera.CFrame.Position - pos).Magnitude < 400 or ownerId == player.UserId then
			catchAnimation(def, variant, pos)
		end
		removeBall(id)
		if ownerId == player.UserId then
			showCard(def, variant, isNew, newVariant)
		else
			local rarity = Config.Rarities[def.rarity]
			if rarity.order >= 4 or variant == "Diamond" or variant == "Rainbow" then
				local vtxt = variant ~= "Normal" and (Config.Variants[variant].label .. " ") or ""
				UI.toast(ownerName .. " hat " .. vtxt .. def.name .. " (" .. rarity.label .. ") gefangen!", rarity.color)
			end
		end
	end)
end

return Shooting
