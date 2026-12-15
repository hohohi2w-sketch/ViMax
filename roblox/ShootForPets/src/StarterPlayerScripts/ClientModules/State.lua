-- Gemeinsamer Client-Zustand + Remotes
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local State = {}

State.data = {
	Money = 0, Power = 0, Income = 0, Training = false,
	Inventory = {}, Equipped = {}, Discovered = {}, Balls = { leder = true }, Ball = "leder",
	MachineLevel = 1, SlotLevel = 0, LuckLevel = 0, MoneyLevel = 0, MaxWorld = 1,
	Stats = {}, Passes = {}, Slots = 5,
}

State.Changed = Instance.new("BindableEvent") -- feuert mit (full)

local folder = ReplicatedStorage:WaitForChild("Remotes")
State.R = setmetatable({}, {
	__index = function(t, name)
		local ev = folder:WaitForChild(name)
		rawset(t, name, ev)
		return ev
	end,
})

function State.Apply(payload)
	for k, v in pairs(payload) do
		if k ~= "full" then
			State.data[k] = v
		end
	end
	State.Changed:Fire(payload.full == true)
end

return State
