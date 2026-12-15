--[[
	Trainingsmaschine vor jeder Base:
	  - "Trainieren" (E) startet das Training: jede Sekunde steigt die Schusskraft
	  - Klicks/Taps geben Extra-Kraft (begrenzt auf Config.MaxPunchesPerSecond)
	  - Hoehere Level: mehr Kraft pro Sekunde + neues Aussehen
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Util = require(Shared:WaitForChild("Util"))

local TrainingService = {}
local Data, Remotes, Map, Base

local function rate(player)
	local prof = Data.Get(player)
	return prof and Config.Machine[prof.MachineLevel].rate or 0
end

-- Aussehen der Maschine an das Level anpassen
function TrainingService.ApplyLook(plot, level)
	local lv = Config.Machine[level] or Config.Machine[1]
	local mach = plot.machine
	local model = mach.model
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") then
			if p.Name == "Body" then
				p.Color = lv.color
				p.Material = lv.material
			elseif p.Name == "Accent" then
				p.Color = lv.accent
				p.Material = Enum.Material.Neon
			elseif p.Name == "Glove" then
				p.Color = lv.accent:Lerp(Color3.fromRGB(220, 30, 30), 0.5)
			end
		end
	end
	local light = model:FindFirstChildWhichIsA("PointLight", false) or (model:FindFirstChild("Accent", false) and model:FindFirstChildWhichIsA("PointLight", true))
	if light then
		light.Color = lv.accent
		light.Brightness = 1.5 + level * 0.3
	end
	-- Extras je nach Level
	local old = model:FindFirstChild("Extras")
	if old then
		old:Destroy()
	end
	local extras = Instance.new("Model")
	extras.Name = "Extras"
	extras.Parent = model
	local cf = model:FindFirstChild("Body").CFrame
	local function add(size, rel, color, material, shape)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.Size = size
		p.CFrame = cf * rel
		p.Color = color
		p.Material = material
		if shape then
			p.Shape = shape
		end
		p.Parent = extras
		return p
	end
	if level >= 3 then
		for _, side in ipairs({ -1, 1 }) do
			local l = add(Vector3.new(1, 1, 1), CFrame.new(side * 4.6, 1.2, -4.6), lv.accent, Enum.Material.Neon, Enum.PartType.Ball)
			local pl = Instance.new("PointLight")
			pl.Color = lv.accent
			pl.Range = 10
			pl.Parent = l
		end
	end
	if level >= 5 then
		local ringModel = Instance.new("Model")
		ringModel.Name = "Ring"
		ringModel.Parent = extras
		local center = add(Vector3.new(0.5, 0.5, 0.5), CFrame.new(0, 14.5, 4), lv.accent, Enum.Material.Neon)
		center.Transparency = 1
		center.Parent = ringModel
		ringModel.PrimaryPart = center
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			local seg = add(Vector3.new(0.5, 0.5, 1.6), CFrame.new(math.cos(a) * 3, 14.5, 4 + math.sin(a) * 3) * CFrame.Angles(0, -a, 0), lv.accent, Enum.Material.Neon)
			seg.Parent = ringModel
		end
		CollectionService:AddTag(ringModel, "Spin")
		ringModel:SetAttribute("SpinSpeed", 1.5)
	end
	if level >= 7 then
		local glove = model:FindFirstChild("Glove")
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(lv.accent)
		pe.LightEmission = 1
		pe.Rate = 12
		pe.Lifetime = NumberRange.new(0.4, 0.8)
		pe.Speed = NumberRange.new(2, 5)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Size = NumberSequence.new(0.4, 0)
		local holder = Instance.new("Part")
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.Transparency = 1
		holder.Size = Vector3.new(1, 1, 1)
		holder.CFrame = glove.CFrame
		holder.Parent = extras
		pe.Parent = holder
	end
	if level >= 9 then
		local beam = add(Vector3.new(60, 2, 2), CFrame.new(0, 45, 4) * CFrame.Angles(0, 0, math.rad(90)), lv.accent, Enum.Material.Neon, Enum.PartType.Cylinder)
		beam.Transparency = 0.6
		beam.CastShadow = false
	end
	mach.label.Text = "Lv." .. level .. " " .. lv.name .. "\n⚡ +" .. Util.Format(lv.rate) .. "/s"
end

local function stopTraining(player)
	local rt = Data.Runtime(player)
	if rt and rt.Training then
		rt.Training = false
		Data.Sync(player, false)
		Remotes.TrainingState:FireClient(player, false)
	end
end

local function startTraining(player, plot)
	local rt = Data.Runtime(player)
	if not rt then
		return
	end
	if plot.owner ~= player then
		Data.Notify(player, "Das ist nicht deine Maschine!", Color3.fromRGB(255, 120, 120), "notyours")
		return
	end
	if rt.Training then
		stopTraining(player)
		return
	end
	rt.Training = true
	rt.Charge = nil
	local char = player.Character
	if char then
		local look = Vector3.new(plot.machine.center.X, plot.machine.standPos.Y, plot.machine.center.Z)
		char:PivotTo(CFrame.lookAt(plot.machine.standPos, look))
	end
	Remotes.TrainingState:FireClient(player, true, plot.index)
	Data.Sync(player, false)
end

function TrainingService.Init(map, data, remotes, base)
	Map, Data, Remotes, Base = map, data, remotes, base

	for _, plot in ipairs(Map.Plots) do
		TrainingService.ApplyLook(plot, 1)
		plot.machine.trainPrompt.Triggered:Connect(function(player)
			startTraining(player, plot)
		end)
	end

	Remotes.TrainToggle.OnServerEvent:Connect(function(player, on)
		if on then
			local plot = Base.PlotOf(player)
			if plot then
				startTraining(player, plot)
			end
		else
			stopTraining(player)
		end
	end)

	Remotes.Punch.OnServerEvent:Connect(function(player)
		local prof, rt = Data.Get(player), Data.Runtime(player)
		if not prof or not rt or not rt.Training then
			return
		end
		local t = os.clock()
		if t - rt.PunchWindow > 1 then
			rt.PunchWindow = t
			rt.PunchCount = 0
		end
		if rt.PunchCount >= Config.MaxPunchesPerSecond then
			return
		end
		rt.PunchCount = rt.PunchCount + 1
		local gain = rate(player) * Config.PunchBonus
		prof.Power = prof.Power + gain
		Remotes.MachineHit:FireAllClients(rt.Plot, 0.6)
	end)

	-- Training jede Sekunde
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local prof, rt = Data.Get(player), Data.Runtime(player)
				if prof and rt and rt.Training then
					local plot = Base.PlotOf(player)
					local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					if not plot or not hrp or (hrp.Position - plot.machine.standPos).Magnitude > 12 then
						stopTraining(player)
						Data.Notify(player, "Training beendet (zu weit weg).", Color3.fromRGB(255, 200, 90), "trainstop")
					else
						local gain = rate(player)
						prof.Power = prof.Power + gain
						Remotes.MachineHit:FireAllClients(plot.index, 1)
						Remotes.FX:FireClient(player, hrp.Position + Vector3.new(0, 4, 0), "+" .. Util.Format(gain) .. " ⚡", Config.Machine[prof.MachineLevel].accent)
						Data.Sync(player, false)
					end
				end
			end
		end
	end)
end

TrainingService.Stop = stopTraining

return TrainingService
