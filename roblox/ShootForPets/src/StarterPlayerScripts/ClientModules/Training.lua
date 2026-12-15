--[[
	Training auf dem Client: Trainings-Panel mit Schlag-Knopf und Maschinen-Animation
	(Handschuh schlaegt, Ball wackelt) fuer alle Maschinen.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Util = require(Shared:WaitForChild("Util"))

local Training = {}

function Training.Init(UI, State)
	local new = UI.new
	local R = State.R
	local d = State.data

	local panel = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -30), Size = UDim2.fromOffset(560, 150), BackgroundColor3 = UI.DARK,
		BackgroundTransparency = 0.1, Visible = false, ZIndex = 30 }, UI.gui)
	UI.corner(panel, 18)
	UI.border(panel, UI.BLUE, 2.5)
	local title = UI.label(panel, { Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -32, 0, 30), Text = "🥊 TRAINING", Font = Enum.Font.FredokaOne, TextColor3 = UI.BLUE, ZIndex = 31 })
	UI.stroke(title, 1.5)
	local info = UI.label(panel, { Position = UDim2.fromOffset(16, 40), Size = UDim2.new(1, -32, 0, 24), Text = "", ZIndex = 31 })
	local punch = UI.button(panel, "👊 SCHLAG!", Color3.fromRGB(255, 90, 60), UDim2.fromOffset(16, 78), UDim2.new(0.62, -16, 0, 58), function() end)
	punch.ZIndex = 32
	local stop = UI.button(panel, "Stopp", UI.GREY, UDim2.new(0.65, 0, 0, 78), UDim2.new(0.35, -16, 0, 58), function()
		R.TrainToggle:FireServer(false)
	end)
	stop.ZIndex = 32

	local myPlot
	local function updateInfo()
		local mach = Config.Machine[d.MachineLevel] or Config.Machine[1]
		info.Text = "Lv." .. d.MachineLevel .. " " .. mach.name .. "  •  ⚡ +" .. Util.Format(mach.rate) .. "/s  •  Schlag: +" .. Util.Format(mach.rate * Config.PunchBonus)
	end
	State.Changed.Event:Connect(updateInfo)

	-- Maschinen-Animation
	local function machineOf(plotIndex)
		local plots = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Plots")
		local plot = plots and plots:FindFirstChild("Plot" .. tostring(plotIndex))
		return plot and plot:FindFirstChild("TrainingMachine")
	end
	local busy = {}
	local function animate(plotIndex, strength)
		local m = machineOf(plotIndex)
		if not m or busy[m] then
			return
		end
		local glove, rod, target = m:FindFirstChild("Glove"), m:FindFirstChild("Rod"), m:FindFirstChild("Target")
		if not glove or not target then
			return
		end
		busy[m] = true
		local gRest = glove:GetAttribute("RestCF")
		local rRest = rod and rod:GetAttribute("RestCF")
		local tRest = target:GetAttribute("RestCF")
		local out = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local back = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
		local dist = 1.4 * strength
		TweenService:Create(glove, out, { CFrame = gRest * CFrame.new(0, 0, -dist) }):Play()
		if rod and rRest then
			TweenService:Create(rod, out, { CFrame = rRest * CFrame.new(0, 0, -dist / 2) }):Play()
		end
		task.delay(0.08, function()
			TweenService:Create(target, TweenInfo.new(0.1), { CFrame = tRest * CFrame.new(0, 0.3, -0.8 * strength) * CFrame.Angles(-0.5 * strength, 0, 0) }):Play()
			TweenService:Create(glove, back, { CFrame = gRest }):Play()
			if rod and rRest then
				TweenService:Create(rod, back, { CFrame = rRest }):Play()
			end
			task.delay(0.12, function()
				TweenService:Create(target, TweenInfo.new(0.5, Enum.EasingStyle.Elastic), { CFrame = tRest }):Play()
				busy[m] = nil
			end)
		end)
	end
	R.MachineHit.OnClientEvent:Connect(animate)

	local function doPunch()
		if not panel.Visible then
			return
		end
		R.Punch:FireServer()
		if myPlot then
			animate(myPlot, 0.7)
		end
		UI.sound(Config.Sounds.Bounce, 0.4, 1.6)
		local sc = punch:FindFirstChildOfClass("UIScale") or new("UIScale", {}, punch)
		sc.Scale = 0.9
		TweenService:Create(sc, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	punch.Activated:Connect(doPunch)
	UserInputService.InputBegan:Connect(function(input, processed)
		if panel.Visible and not processed and (input.KeyCode == Enum.KeyCode.Space or input.UserInputType == Enum.UserInputType.MouseButton1) then
			doPunch()
		end
	end)

	R.TrainingState.OnClientEvent:Connect(function(on, plotIndex)
		panel.Visible = on
		if on then
			myPlot = plotIndex
			updateInfo()
			UI.toast("🥊 Training gestartet! Klicke für Extra-Kraft.", UI.BLUE)
		end
	end)
end

return Training
