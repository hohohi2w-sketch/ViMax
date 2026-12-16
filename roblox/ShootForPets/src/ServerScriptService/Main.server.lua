--[[
	SHOOT FOR PETS - Server-Hauptscript
	Baut die Welt, startet alle Systeme und verwaltet die Spieler.
	Jeder Schritt laeuft geschuetzt (pcall): Faellt ein Teil aus, laeuft der Rest weiter
	und die Fehlermeldung erscheint im Output (und im Studio auch im Spiel).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ScriptContext = game:GetService("ScriptContext")

local Modules = script.Parent:WaitForChild("Modules")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

---------------------------------------------------------------------------
-- Remotes
---------------------------------------------------------------------------
local remoteFolder = Instance.new("Folder")
remoteFolder.Name = "Remotes"
local Remotes = {}
for _, name in ipairs({
	-- Server -> Client
	"Data", "Notify", "OpenMenu", "ChargeStarted", "ShotResult", "BallLaunched", "BallCaught",
	"BallEnded", "MachineHit", "TrainingState", "FX", "DevError",
	"RequestCharge",
	-- Client -> Server
	"Ready", "Kick", "CancelCharge", "Equip", "Unequip", "EquipBest", "Sell", "BuyBall",
	"BuyUpgrade", "UnlockWorld", "Teleport", "TrainToggle", "Punch", "BuyRobux",
}) do
	local ev = Instance.new("RemoteEvent")
	ev.Name = name
	ev.Parent = remoteFolder
	Remotes[name] = ev
end

-- Fehler im Studio direkt im Spiel anzeigen (hilft beim Testen)
local errorLog = {}
local function reportError(msg)
	warn("[ShootForPets] " .. tostring(msg))
	table.insert(errorLog, tostring(msg))
	if RunService:IsStudio() then
		Remotes.DevError:FireAllClients(tostring(msg))
	end
end
ScriptContext.Error:Connect(function(message, trace)
	reportError(message .. "\n" .. tostring(trace))
end)

local function safe(label, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		reportError(label .. ": " .. tostring(err))
	end
	return ok, err
end

local function load(name)
	local ok, mod = pcall(require, Modules:WaitForChild(name))
	if not ok then
		reportError("Modul " .. name .. ": " .. tostring(mod))
		return nil
	end
	return mod
end

local DataService = load("DataService")
local HubBuilder = load("HubBuilder")
local BiomeBuilder = load("BiomeBuilder")
local BaseService = load("BaseService")
local AnimalService = load("AnimalService")
local ShootService = load("ShootService")
local TrainingService = load("TrainingService")
local ShopService = load("ShopService")
local EventService = load("EventService")
local Graphics = load("Graphics")

---------------------------------------------------------------------------
-- Welt bauen
---------------------------------------------------------------------------
for _, name in ipairs({ "EditModeHint", "EditModeHintFloor" }) do
	local hint = workspace:FindFirstChild(name)
	if hint then
		hint:Destroy()
	end
end

local Map = { Locations = {}, Plots = {}, Tees = {}, Worlds = {}, ShopPrompts = {} }
local root = Instance.new("Folder")
root.Name = "Map"
root.Parent = workspace

if Graphics then
	safe("Grafik", Graphics.Apply)
end
if HubBuilder then
	safe("Startbereich", HubBuilder.Build, root, Map)
end
if BiomeBuilder then
	safe("Welten", BiomeBuilder.Build, root, Map)
end
remoteFolder.Parent = ReplicatedStorage

---------------------------------------------------------------------------
-- Systeme starten
---------------------------------------------------------------------------
local function eventName()
	return EventService and EventService.Current() or nil
end

DataService.SetRemotes(Remotes)
DataService.SetEventGetter(eventName)
safe("Basen", BaseService.Init, Map, DataService, Remotes)
safe("Tiere", AnimalService.Init, Map, eventName)
safe("Schuss", ShootService.Init, Map, DataService, Remotes, AnimalService, BaseService)
safe("Training", TrainingService.Init, Map, DataService, Remotes, BaseService)
safe("Shop", ShopService.Init, Map, DataService, Remotes, BaseService, TrainingService)
if EventService then
	safe("Events", EventService.Init, Remotes, DataService)
end
DataService.StartAutosave()

---------------------------------------------------------------------------
-- Spieler
---------------------------------------------------------------------------
local function onCharacter(player, character)
	local hum = character:WaitForChild("Humanoid", 10)
	if hum then
		hum.WalkSpeed = 24
	end
	local rt = DataService.Runtime(player)
	if rt then
		rt.Training = false
		rt.Charge = nil
	end
	-- an der eigenen Base starten
	task.wait(0.2)
	local plot = BaseService.PlotOf(player)
	if plot and character.Parent then
		character:PivotTo(plot.spawn)
	end
end

local function onPlayerAdded(player)
	DataService.Load(player)
	if not player.Parent then
		return
	end
	safe("Pässe", ShopService.LoadPasses, player)
	BaseService.AssignPlot(player)
	local prof = DataService.Get(player)
	local plot = BaseService.PlotOf(player)
	if plot and prof then
		safe("Maschine", TrainingService.ApplyLook, plot, prof.MachineLevel)
	end
	BaseService.Changed(player)
	player.CharacterAdded:Connect(function(c)
		onCharacter(player, c)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
	DataService.Notify(player, "Willkommen bei SHOOT FOR PETS! ⚽ Geh zur Schusslinie und schieß!", Color3.fromRGB(140, 220, 255))
end

Players.PlayerAdded:Connect(function(p)
	safe("Spieler", onPlayerAdded, p)
end)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(safe, "Spieler", onPlayerAdded, p)
end
Players.PlayerRemoving:Connect(function(player)
	BaseService.ReleasePlot(player)
	DataService.Release(player)
end)

Remotes.Ready.OnServerEvent:Connect(function(player)
	DataService.Sync(player, true)
	if RunService:IsStudio() then
		for _, msg in ipairs(errorLog) do
			Remotes.DevError:FireClient(player, msg)
		end
	end
end)

---------------------------------------------------------------------------
-- Teleport
---------------------------------------------------------------------------
Remotes.Teleport.OnServerEvent:Connect(function(player, where, k)
	local char = player.Character
	if not char or type(where) ~= "string" then
		return
	end
	local cf
	if where == "Base" then
		local plot = BaseService.PlotOf(player)
		cf = plot and plot.spawn
	elseif where == "World" and type(k) == "number" then
		local prof = DataService.Get(player)
		if not prof or k > prof.MaxWorld then
			DataService.Notify(player, "🔒 Diese Welt ist noch gesperrt!", Color3.fromRGB(255, 120, 120), "tplock")
			return
		end
		cf = Map.Locations["World" .. k]
	elseif where == "Ball" then
		local pos = ShootService.ActiveBallPosition(player)
		cf = pos and CFrame.new(pos + Vector3.new(0, 4, 8))
	else
		cf = Map.Locations[where]
	end
	if cf then
		TrainingService.Stop(player)
		char:PivotTo(cf)
	end
end)

-- Wer von der Welt faellt, kommt zur Base zurueck
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp and hrp.Position.Y < Config.Layout.WorldY - 22 then
				local plot = BaseService.PlotOf(player)
				char:PivotTo(plot and plot.spawn or Map.Locations.Spawn)
			end
		end
	end
end)

print("[ShootForPets] Server bereit: " .. #Config.Worlds .. " Welten, " .. #Config.AllAnimals .. " Tiere.")
