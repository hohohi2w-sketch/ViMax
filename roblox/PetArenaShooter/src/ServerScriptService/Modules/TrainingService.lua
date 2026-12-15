--[[
	Training: Auf einer Trainings-Plattform stehen = Reichweite steigt jede Sekunde.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local TrainingService = {}

function TrainingService.Init(map, data, remotes)
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local prof = data.Get(player)
				local rt = data.Runtime(player)
				local char = player.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if prof and rt and hrp then
					for _, pad in ipairs(map.TrainingPads) do
						local flat = Vector3.new(hrp.Position.X - pad.center.X, 0, hrp.Position.Z - pad.center.Z)
						if flat.Magnitude <= pad.radius and math.abs(hrp.Position.Y - pad.top) < 7 then
							if prof.Range >= pad.def.req then
								local gain = pad.def.gain * (rt.Passes.DoubleTraining and 2 or 1)
								prof.Range = prof.Range + gain
								data.Sync(player, false)
								remotes.HitFX:FireClient(player, hrp.Position + Vector3.new(0, 3, 0),
									"+" .. gain .. " 🎯", pad.def.color)
							else
								data.Notify(player, "🔒 " .. pad.def.name .. " benötigt " .. Config.Format(pad.def.req) .. " Reichweite",
									Color3.fromRGB(255, 140, 120), "pad" .. pad.def.name)
							end
							break
						end
					end
				end
			end
		end
	end)
end

return TrainingService
