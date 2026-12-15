--[[
	PET ARENA SHOOTER - Server-Hauptscript
	Baut die Map, startet alle Systeme und verwaltet Spieler.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = script.Parent:WaitForChild("Modules")
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local MapBuilder = require(Modules:WaitForChild("MapBuilder"))
local DataService = require(Modules:WaitForChild("DataService"))
local PetService = require(Modules:WaitForChild("PetService"))
local BaseService = require(Modules:WaitForChild("BaseService"))
local CombatService = require(Modules:WaitForChild("CombatService"))
local TrainingService = require(Modules:WaitForChild("TrainingService"))
local ShopService = require(Modules:WaitForChild("ShopService"))
local GraphicsService = require(Modules:WaitForChild("GraphicsService"))

-- Remotes anlegen
local remoteFolder = Instance.new("Folder")
remoteFolder.Name = "Remotes"
local Remotes = {}
for _, name in ipairs({
	"Snapshot", "Notify", "ShotFX", "HitFX", -- Server -> Client
	"Shoot", "PetAction", "EquipWeapon", "Teleport", "BuyRobux", "UnlockArena", "Ready", -- Client -> Server
}) do
	local ev = Instance.new("RemoteEvent")
	ev.Name = name
	ev.Parent = remoteFolder
	Remotes[name] = ev
end

GraphicsService.Apply()
local Map = MapBuilder.Build()
remoteFolder.Parent = ReplicatedStorage

DataService.SetRemotes(Remotes)
BaseService.Init(Map, DataService, Remotes)
PetService.Init(Map, DataService, Remotes, BaseService)
CombatService.Init(Map, DataService, Remotes, PetService)
TrainingService.Init(Map, DataService, Remotes)
ShopService.Init(Map, DataService, Remotes, BaseService)
DataService.StartAutosave()

---------------------------------------------------------------------------
-- Spieler
---------------------------------------------------------------------------
local function onCharacter(player, character)
	local hum = character:WaitForChild("Humanoid", 10)
	if hum then
		hum.WalkSpeed = 22
		hum.JumpPower = 55
	end
	task.wait()
	ShopService.GiveWeapon(player)
end

local function onPlayerAdded(player)
	DataService.Load(player)
	if not player.Parent then
		return
	end
	ShopService.LoadPasses(player)
	BaseService.AssignPlot(player)
	BaseService.RecalcIncome(player)
	DataService.Sync(player, true)

	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
	DataService.Notify(player, "Willkommen! Lauf nach vorne in die Arenen und schieße Pets ab! 🐾", Color3.fromRGB(140, 220, 255))
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	BaseService.ReleasePlot(player)
	DataService.Release(player)
end)

Remotes.Ready.OnServerEvent:Connect(function(player)
	DataService.Sync(player, true)
end)

---------------------------------------------------------------------------
-- Teleport
---------------------------------------------------------------------------
Remotes.Teleport.OnServerEvent:Connect(function(player, where, index)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or type(where) ~= "string" then
		return
	end
	local cf
	if where == "Base" then
		local rt = DataService.Runtime(player)
		local plot = rt and rt.Plot and Map.Plots[rt.Plot]
		cf = plot and plot.spawn
	elseif where == "Arena" and type(index) == "number" then
		if not DataService.IsArenaUnlocked(player, index) then
			DataService.Notify(player, "🔒 Arena " .. index .. " ist noch gesperrt!", Color3.fromRGB(255, 120, 120), "tplock")
			return
		end
		cf = Map.Locations["Arena" .. index]
	elseif where == "Hub" or where == "Training" or where == "Weapons" or where == "Robux" then
		cf = Map.Locations[where]
	end
	if cf then
		char:PivotTo(cf)
	end
end)

-- Wer ins Wasser faellt, kommt zurueck zum Hub
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp and hrp.Position.Y < Map.KillY then
				char:PivotTo(Map.Locations.Hub)
				DataService.Notify(player, "Platsch! Zurück zum Start.", Color3.fromRGB(120, 200, 255), "water")
			end
		end
	end
end)

print("[PetArenaShooter] Map gebaut - " .. #Config.Arenas .. " Arenen bereit!")
