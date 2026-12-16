--[[
	Welt-Effekte auf dem Client:
	  - Animationen ueber Tags (Spin, Bob, Sway, Aurora, Regenbogen-/Diamant-Tiere)
	  - Gehege-Tiere laufen herum
	  - Tore freigeschalteter Welten oeffnen sich
	  - weiche Licht-/Farb-Uebergaenge je nach Welt
	  - Vollmond-Event (Nacht, Mond, Fledermaeuse, Gluehwuermchen) + Goldrausch
	  - Musik pro Welt (IDs in Config.Music)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))

local camera = workspace.CurrentCamera
local player = Players.LocalPlayer

local World = {}

local NO_RECOLOR = { Eye = true, EyeShine = true, Nose = true, Beak = true }

function World.Init(UI, State)
	local new = UI.new
	local d = State.data
	local map = workspace:WaitForChild("Map")

	-------------------------------------------------------------------
	-- Tag-Animationen
	-------------------------------------------------------------------
	local base = setmetatable({}, { __mode = "k" })
	local function pivotOf(obj)
		return obj:GetPivot()
	end
	local function near(obj, range)
		local ok, cf = pcall(pivotOf, obj)
		return ok and (cf.Position - camera.CFrame.Position).Magnitude < range, cf
	end

	local rainbowTimer = 0
	RunService.RenderStepped:Connect(function(dt)
		local t = os.clock()
		for _, obj in ipairs(CollectionService:GetTagged("Spin")) do
			if obj:IsDescendantOf(workspace) then
				local ok = near(obj, 500)
				if ok then
					local sp = (obj:GetAttribute("SpinSpeed") or 1) * dt
					local axis = obj:GetAttribute("SpinAxis")
					local rot = axis == "X" and CFrame.Angles(sp, 0, 0) or (axis == "Z" and CFrame.Angles(0, 0, sp) or CFrame.Angles(0, sp, 0))
					obj:PivotTo(obj:GetPivot() * rot)
				end
			end
		end
		for _, obj in ipairs(CollectionService:GetTagged("Bob")) do
			if obj:IsDescendantOf(workspace) then
				local ok, cf = near(obj, 600)
				if ok then
					if not base[obj] then
						base[obj] = cf.Position
					end
					local h = (obj:GetAttribute("BobHeight") or 1) * math.sin(t * (obj:GetAttribute("BobSpeed") or 1))
					obj:PivotTo(cf.Rotation + base[obj] + Vector3.new(0, h, 0))
				end
			end
		end
		for _, obj in ipairs(CollectionService:GetTagged("Sway")) do
			if obj:IsA("BasePart") then
				if not base[obj] then
					base[obj] = obj.CFrame
				end
				local a = (obj:GetAttribute("SwayAngle") or 0.1) * math.sin(t * (obj:GetAttribute("SwaySpeed") or 1))
				obj.CFrame = base[obj] * CFrame.new(0, -obj.Size.Y / 2, 0) * CFrame.Angles(a, 0, a * 0.6) * CFrame.new(0, obj.Size.Y / 2, 0)
			end
		end
		for _, obj in ipairs(CollectionService:GetTagged("Aurora")) do
			if obj:IsA("BasePart") then
				obj.Color = Color3.fromHSV(((obj:GetAttribute("Hue") or 0) + t * 0.05) % 1, 0.55, 1)
			end
		end
		-- Regenbogen-Tiere/-Baelle (10x pro Sekunde reicht)
		rainbowTimer = rainbowTimer + dt
		if rainbowTimer > 0.1 then
			rainbowTimer = 0
			local function paint(model, sat)
				local i = 0
				for _, p in ipairs(model:GetDescendants()) do
					if p:IsA("BasePart") and not NO_RECOLOR[p.Name] then
						i = i + 1
						p.Color = Color3.fromHSV((t * 0.35 + i * 0.07) % 1, sat, 1)
					end
				end
			end
			for _, m in ipairs(CollectionService:GetTagged("RainbowAnimal")) do
				if m:IsA("Model") and (m:IsDescendantOf(workspace) or m:FindFirstAncestorWhichIsA("ViewportFrame")) then
					paint(m, 0.65)
				end
			end
			for _, m in ipairs(CollectionService:GetTagged("RainbowBall")) do
				if m:IsA("Model") then
					paint(m, 0.5)
				end
			end
			for _, m in ipairs(CollectionService:GetTagged("DiamondAnimal")) do
				local body = m:IsA("Model") and m.PrimaryPart
				local light = body and body:FindFirstChildOfClass("PointLight")
				if light then
					light.Brightness = 2 + math.sin(t * 4) * 1.5
				end
			end
		end
	end)

	-------------------------------------------------------------------
	-- Gehege-Tiere laufen herum
	-------------------------------------------------------------------
	local pen = setmetatable({}, { __mode = "k" })
	local rng = Random.new()
	RunService.Heartbeat:Connect(function(dt)
		local t = os.clock()
		for _, m in ipairs(CollectionService:GetTagged("PenAnimal")) do
			if m:IsDescendantOf(workspace) and m.PrimaryPart then
				local st = pen[m]
				if not st then
					local plot = map:FindFirstChild("Plots") and map.Plots:FindFirstChild("Plot" .. tostring(m:GetAttribute("Plot")))
					local area = plot and plot:FindFirstChild("PenArea")
					if area then
						local cf = m:GetPivot()
						st = { area = area, pos = Vector3.new(cf.X, 0, cf.Z), yaw = 0, wait = rng:NextNumber(0, 2), phase = rng:NextNumber(0, 6) }
						pen[m] = st
					end
				end
				if st and (st.pos - camera.CFrame.Position).Magnitude < 300 then
					if not st.target then
						local a = st.area
						local off = Vector3.new(rng:NextNumber(-0.45, 0.45) * a.Size.X, 0, rng:NextNumber(-0.45, 0.45) * a.Size.Z)
						local p = a.CFrame:PointToWorldSpace(off)
						st.target = Vector3.new(p.X, 0, p.Z)
					end
					local moving = false
					if st.wait > 0 then
						st.wait = st.wait - dt
					else
						local diff = st.target - st.pos
						if diff.Magnitude < 0.5 then
							st.target = nil
							st.wait = rng:NextNumber(1, 4)
						else
							st.pos = st.pos + diff.Unit * math.min(diff.Magnitude, 6 * dt)
							local yaw = math.atan2(-diff.X, -diff.Z)
							st.yaw = st.yaw + ((yaw - st.yaw + math.pi) % (math.pi * 2) - math.pi) * math.min(1, dt * 6)
							moving = true
						end
					end
					local gy = m:GetAttribute("GroundY") or 2
					local hop = moving and math.abs(math.sin(t * 9 + st.phase)) * 0.5 or 0
					local float = m:GetAttribute("Floats") and math.sin(t * 1.5 + st.phase) * 0.5 or 0
					m:PivotTo(CFrame.new(st.pos.X, gy + hop + float, st.pos.Z) * CFrame.Angles(0, st.yaw, 0))
				end
			end
		end
	end)

	-------------------------------------------------------------------
	-- Tore
	-------------------------------------------------------------------
	local function updateGates()
		local gates = map:FindFirstChild("Gates")
		if not gates then
			return
		end
		for _, gate in ipairs(gates:GetChildren()) do
			local k = gate:GetAttribute("World")
			local open = k and k <= (d.MaxWorld or 1)
			gate.CanCollide = not open
			gate.Transparency = open and 1 or 0.2
			for _, c in ipairs(gate:GetChildren()) do
				if c:IsA("SurfaceGui") then
					c.Enabled = not open
				elseif c:IsA("ProximityPrompt") then
					c.Enabled = not open
				end
			end
		end
	end
	State.Changed.Event:Connect(function(full)
		if full then
			updateGates()
		end
	end)

	-------------------------------------------------------------------
	-- Licht + Atmosphaere je nach Welt und Event
	-------------------------------------------------------------------
	local atmo = Lighting:WaitForChild("Atmosphere", 10)
	local cc = Lighting:WaitForChild("ColorCorrection", 10)
	local sky = Lighting:FindFirstChildOfClass("Sky")
	local blur = new("BlurEffect", { Size = 0 }, Lighting)
	local hubPreset = { atmo = Color3.fromRGB(210, 232, 255), decay = Color3.fromRGB(140, 175, 220), density = 0.16, haze = 0.4, tint = Color3.fromRGB(255, 255, 250), sat = 0.32 }

	local currentZone, currentEvent = -1, nil
	local function zoneAt(z)
		if z > Config.Layout.TeeZ - 40 then
			return 0
		end
		local k = Economy.WorldAtDistance(Config.Layout.TeeZ - z)
		if k == 0 then
			-- im Korridor: naechste Welt
			for i = 1, #Config.Worlds do
				if z > Config.WorldFrontZ(i) then
					return i
				end
			end
			return #Config.Worlds
		end
		return k
	end

	local function applyLighting()
		local preset = currentZone > 0 and Config.Worlds[currentZone].ambience or hubPreset
		local info = TweenInfo.new(2, Enum.EasingStyle.Sine)
		local clock = preset.night and 0.5 or 13.5
		local brightness = preset.night and 1.4 or 3
		local outdoor = preset.night and Color3.fromRGB(90, 90, 140) or Color3.fromRGB(140, 140, 155)
		local atmoColor, decay, density = preset.atmo, preset.decay, preset.density
		local tint = preset.tint
		if currentEvent == "FullMoon" then
			clock = 0
			brightness = 1.2
			outdoor = Color3.fromRGB(80, 90, 150)
			atmoColor = preset.atmo:Lerp(Color3.fromRGB(40, 50, 100), 0.7)
			decay = Color3.fromRGB(20, 20, 60)
			density = math.min(preset.density, 0.3)
			tint = Color3.fromRGB(205, 215, 255)
		elseif currentEvent == "GoldRush" then
			tint = tint:Lerp(Color3.fromRGB(255, 225, 150), 0.6)
		end
		TweenService:Create(Lighting, info, { ClockTime = clock, Brightness = brightness, OutdoorAmbient = outdoor }):Play()
		if atmo then
			TweenService:Create(atmo, info, { Color = atmoColor, Decay = decay, Density = density, Haze = preset.haze }):Play()
		end
		if cc then
			TweenService:Create(cc, info, { TintColor = tint, Saturation = preset.sat }):Play()
		end
		TweenService:Create(blur, info, { Size = preset.underwater and 3 or 0 }):Play()
		if sky then
			sky.MoonAngularSize = currentEvent == "FullMoon" and 40 or 11
		end
	end

	-- Musik
	local music = new("Sound", { Name = "Music", Looped = true, Volume = 0 }, SoundService)
	local currentMusic = ""
	local function updateMusic()
		local id = Config.Music.Hub
		if currentEvent == "FullMoon" and Config.Music.Event ~= "" then
			id = Config.Music.Event
		elseif currentZone > 0 then
			id = Config.Music[Config.Worlds[currentZone].id] or ""
		end
		if id == currentMusic then
			return
		end
		currentMusic = id
		local fadeOut = TweenService:Create(music, TweenInfo.new(0.8), { Volume = 0 })
		fadeOut:Play()
		fadeOut.Completed:Connect(function()
			if currentMusic ~= id then
				return
			end
			music:Stop()
			if id ~= "" then
				music.SoundId = id
				music:Play()
				TweenService:Create(music, TweenInfo.new(1.5), { Volume = 0.35 }):Play()
			end
		end)
	end

	-- Welt-Titel beim Betreten
	local zoneTitle = UI.label(UI.gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.22), Size = UDim2.fromOffset(800, 70), Text = "",
		TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, TextTransparency = 1, ZIndex = 25 })
	local zoneStroke = UI.stroke(zoneTitle, 3)
	local function showZoneTitle(text, color)
		zoneTitle.Text = text
		zoneTitle.TextColor3 = color
		zoneTitle.TextTransparency = 0
		zoneStroke.Transparency = 0.1
		task.delay(2.2, function()
			if zoneTitle.Text == text then
				TweenService:Create(zoneTitle, TweenInfo.new(0.8), { TextTransparency = 1 }):Play()
				TweenService:Create(zoneStroke, TweenInfo.new(0.8), { Transparency = 1 }):Play()
			end
		end)
	end

	-------------------------------------------------------------------
	-- Vollmond: Mond, Fledermaeuse, Gluehwuermchen / Goldrausch: Muenzregen
	-------------------------------------------------------------------
	local eventFolder = new("Folder", { Name = "EventFX" }, workspace)
	local bats = {}
	local moon, follower
	local function clearEventFX()
		eventFolder:ClearAllChildren()
		bats = {}
		moon, follower = nil, nil
	end
	local function startFullMoon()
		clearEventFX()
		moon = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false, Shape = Enum.PartType.Ball, Size = Vector3.new(160, 160, 160),
			Material = Enum.Material.Neon, Color = Color3.fromRGB(235, 238, 255) }, eventFolder)
		local glow = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false, Shape = Enum.PartType.Ball, Size = Vector3.new(230, 230, 230),
			Material = Enum.Material.ForceField, Color = Color3.fromRGB(180, 200, 255), Name = "Glow" }, moon)
		local _ = glow
		follower = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(120, 20, 120) }, eventFolder)
		new("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(220, 255, 120)), LightEmission = 1,
			Rate = 25, Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 0) }) }, follower)
		for i = 1, 22 do
			local bat = new("Model", { Name = "Bat" }, eventFolder)
			local body = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Shape = Enum.PartType.Ball, Size = Vector3.new(1.2, 1.2, 1.2), Color = Color3.fromRGB(25, 20, 30), Material = Enum.Material.SmoothPlastic }, bat)
			bat.PrimaryPart = body
			local wings = {}
			for _, side in ipairs({ -1, 1 }) do
				wings[side] = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Size = Vector3.new(2.4, 0.1, 1.2), Color = Color3.fromRGB(35, 25, 45), Material = Enum.Material.SmoothPlastic }, bat)
			end
			for _, side in ipairs({ -1, 1 }) do
				new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Shape = Enum.PartType.Ball, Size = Vector3.new(0.25, 0.25, 0.25), Color = Color3.fromRGB(255, 60, 60), Material = Enum.Material.Neon, Name = "Eye" .. side }, bat)
			end
			table.insert(bats, { model = bat, body = body, wings = wings, radius = 25 + i * 4, height = 14 + (i % 5) * 6, speed = 0.4 + (i % 4) * 0.15, phase = i * 0.7 })
		end
	end
	local function startGoldRush()
		clearEventFX()
		follower = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(140, 1, 140) }, eventFolder)
		new("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 210, 60)), LightEmission = 0.8,
			Rate = 40, Lifetime = NumberRange.new(3, 4), Speed = NumberRange.new(8, 14), EmissionDirection = Enum.NormalId.Bottom, Acceleration = Vector3.new(0, -10, 0),
			Size = NumberSequence.new(0.8, 0.6), RotSpeed = NumberRange.new(-200, 200) }, follower)
	end

	RunService.RenderStepped:Connect(function()
		local camPos = camera.CFrame.Position
		local t = os.clock()
		if moon then
			moon.CFrame = CFrame.new(camPos + Vector3.new(-0.35, 0.55, -1).Unit * 1200)
			local g = moon:FindFirstChild("Glow")
			if g then
				g.CFrame = moon.CFrame
			end
		end
		if follower then
			follower.CFrame = CFrame.new(camPos + Vector3.new(0, currentEvent == "GoldRush" and 45 or 4, 0))
		end
		for _, b in ipairs(bats) do
			local a = t * b.speed + b.phase
			local pos = camPos + Vector3.new(math.cos(a) * b.radius, b.height + math.sin(t * 2 + b.phase) * 3, math.sin(a) * b.radius)
			local dir = Vector3.new(-math.sin(a), 0, math.cos(a))
			local cf = CFrame.lookAt(pos, pos + dir)
			b.body.CFrame = cf
			local flap = math.sin(t * 18 + b.phase) * 0.7
			b.wings[-1].CFrame = cf * CFrame.new(-0.6, 0, 0) * CFrame.Angles(0, 0, flap) * CFrame.new(-1.1, 0, 0)
			b.wings[1].CFrame = cf * CFrame.new(0.6, 0, 0) * CFrame.Angles(0, 0, -flap) * CFrame.new(1.1, 0, 0)
			local e1, e2 = b.model:FindFirstChild("Eye-1"), b.model:FindFirstChild("Eye1")
			if e1 then
				e1.CFrame = cf * CFrame.new(-0.25, 0.2, -0.55)
			end
			if e2 then
				e2.CFrame = cf * CFrame.new(0.25, 0.2, -0.55)
			end
		end
	end)

	local function onEvent()
		local ev = workspace:GetAttribute("Event")
		if ev == "" then
			ev = nil
		end
		if ev == currentEvent then
			return
		end
		currentEvent = ev
		if ev == "FullMoon" then
			startFullMoon()
			showZoneTitle("🌕 VOLLMOND 🌕", Color3.fromRGB(210, 220, 255))
		elseif ev == "GoldRush" then
			startGoldRush()
			showZoneTitle("💰 GOLDRAUSCH 💰", UI.GOLD)
		else
			clearEventFX()
		end
		applyLighting()
		updateMusic()
	end
	workspace:GetAttributeChangedSignal("Event"):Connect(onEvent)
	onEvent()

	-- Zone pruefen (anhand der Kamera, die beim Schuss dem Ball folgt)
	task.spawn(function()
		while true do
			task.wait(0.4)
			local z = zoneAt(camera.CFrame.Position.Z)
			if z ~= currentZone then
				local first = currentZone == -1
				currentZone = z
				applyLighting()
				updateMusic()
				if not first and z > 0 then
					local w = Config.Worlds[z]
					showZoneTitle(w.emoji .. " " .. w.name, w.accent)
				end
			end
		end
	end)
	local _ = player
end

return World
