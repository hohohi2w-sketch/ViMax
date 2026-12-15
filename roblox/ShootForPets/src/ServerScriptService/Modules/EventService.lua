--[[
	Events: alle 30 Minuten (im Studio das erste nach 90 s).
	Reihenfolge: Vollmond, Vollmond, Goldrausch, ...
	  VOLLMOND  (5 Min): Nacht, grosser Mond, Fledermaeuse, Event-Tiere, doppeltes Glueck
	  GOLDRAUSCH (5 Min): doppeltes Einkommen
	Der Zustand steht in Workspace-Attributen, die Clients machen daraus die Optik.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local EventService = {}
local current = nil

function EventService.Current()
	return current
end

local function announce(remotes, text, color)
	for _, player in ipairs(Players:GetPlayers()) do
		remotes.Notify:FireClient(player, text, color)
	end
end

function EventService.Init(remotes, data)
	local E = Config.Events
	local index = 0
	local firstDelay = RunService:IsStudio() and E.StudioFirstDelay or E.Interval
	workspace:SetAttribute("Event", "")
	workspace:SetAttribute("NextEventAt", workspace:GetServerTimeNow() + firstDelay)
	workspace:SetAttribute("NextEventName", E.Sequence[1])

	task.spawn(function()
		local pause = firstDelay
		while true do
			-- Vorwarnung 30 s vorher
			if pause > 30 then
				task.wait(pause - 30)
				local nextName = E.Sequence[(index % #E.Sequence) + 1]
				announce(remotes, E[nextName].emoji .. " In 30 Sekunden beginnt " .. E[nextName].name .. "!", Color3.fromRGB(200, 200, 255))
				task.wait(30)
			else
				task.wait(pause)
			end
			index = index + 1
			local name = E.Sequence[((index - 1) % #E.Sequence) + 1]
			local ev = E[name]
			current = name
			workspace:SetAttribute("Event", name)
			workspace:SetAttribute("EventEndsAt", workspace:GetServerTimeNow() + E.Duration)
			if name == "FullMoon" then
				announce(remotes, "🌕 VOLLMOND! Doppeltes Glück und seltene Mond-Tiere für 5 Minuten!", Color3.fromRGB(190, 200, 255))
			else
				announce(remotes, ev.emoji .. " " .. ev.name .. "! Doppeltes Einkommen für 5 Minuten!", Color3.fromRGB(255, 220, 80))
			end
			for _, player in ipairs(Players:GetPlayers()) do
				data.RecalcIncome(player)
				data.Sync(player, false)
			end
			task.wait(E.Duration)
			current = nil
			workspace:SetAttribute("Event", "")
			local nextName = E.Sequence[(index % #E.Sequence) + 1]
			workspace:SetAttribute("NextEventAt", workspace:GetServerTimeNow() + E.Interval - E.Duration)
			workspace:SetAttribute("NextEventName", nextName)
			announce(remotes, ev.emoji .. " " .. ev.name .. " ist vorbei.", Color3.fromRGB(220, 220, 220))
			pause = E.Interval - E.Duration
		end
	end)
end

return EventService
