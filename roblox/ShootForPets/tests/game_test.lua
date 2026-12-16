local P = MOCK.player
BUILD_TREE(LISTING)
local SSS = MOCK.svc("ServerScriptService")
RUN_SCRIPT(SSS:FindFirstChild("Main"))
STEP(3)
print("Teile nach Weltbau:", MOCK.instanceCount(), "Parts:", MOCK.classCount.Part)
-- Spieler betritt das Spiel
P.Parent = MOCK.Players
MOCK.Players.PlayerAdded:Fire(P)
local char = MOCK.makeCharacter()
P.CharacterAdded:Fire(char)
STEP(3)
RUN_SCRIPT(P:FindFirstChild("PlayerScripts"):FindFirstChild("Client"))
STEP(3)
local RS = MOCK.svc("ReplicatedStorage")
local Remotes = RS:FindFirstChild("Remotes")
local Shared = RS:FindFirstChild("Shared")
local Config = require(Shared:FindFirstChild("Config"))
local DataService = require(SSS:FindFirstChild("Modules"):FindFirstChild("DataService"))
local prof = DataService.Get(P)
print("Profil geladen:", prof ~= nil, "Base:", DataService.Runtime(P).Plot)
local State = require(P.PlayerScripts.ClientModules.State)
print("Client hat Daten: Kraft", State.data.Power, "Plaetze", State.data.Slots)

-- SCHIESSEN: zum Abschusspunkt 1, Prompt ausloesen, perfekt treffen
local map = workspace:FindFirstChild("Map")
local function goToLine() char.PrimaryPart.CFrame = CFrame.new(20, 3, Config.Layout.TeeZ + 3) end
goToLine()
local chargeT0
Remotes.ChargeStarted.OnClientEvent:Connect(function(t0, period) chargeT0 = { t0, period } end)
local shot
Remotes.ShotResult.OnClientEvent:Connect(function(zone, mult, world) shot = { zone, mult, world } end)
local caught
Remotes.BallCaught.OnClientEvent:Connect(function(id, uid, name, animalId, variant) caught = { animalId, variant } end)
local function shoot(perfect)
	chargeT0, shot, caught = nil, nil, nil
	Remotes.RequestCharge:FireServer()
	STEP(0.1)
	assert(chargeT0, "Kraftleiste startete nicht")
	local hit = chargeT0[1] + chargeT0[2] * (perfect and 0.25 or 0.1)
	while workspace:GetServerTimeNow() < hit do STEP(1 / 60, 1 / 60) end
	Remotes.Kick:FireServer(hit)
	STEP(0.1)
	assert(shot, "kein Schuss-Ergebnis")
	local t = 0
	while not caught and t < 70 do STEP(1); t = t + 1 end
	return t
end
local secs = shoot(true)
print("Schuss 1:", shot[1], string.format("x%.2f", shot[2]), "Welt", shot[3], "-> gefangen:", caught and (caught[1] .. " " .. caught[2]) or "NICHTS", "nach", secs, "s")
for i = 2, 6 do
	secs = shoot(i % 2 == 0)
	print("Schuss " .. i .. ":", shot[1], "Welt", shot[3], "->", caught and (caught[1] .. " " .. caught[2]) or "NICHTS", secs .. "s")
	STEP(2)
end
local inv = 0 for _, c in pairs(prof.Inventory) do inv = inv + c end
print("Inventar:", inv, "Ausgeruestet:", #prof.Equipped, "Einkommen/s:", DataService.Runtime(P).Income)
STEP(5)
print("Geld nach 5 s:", math.floor(prof.Money))

-- TRAINING
local plot = map.Plots:FindFirstChild("Plot" .. DataService.Runtime(P).Plot)
local machine = plot.TrainingMachine
local p0 = prof.Power
machine:FindFirstChild("Body"):FindFirstChildOfClass("ProximityPrompt").Triggered:Fire(P)
STEP(0.2)
for i = 1, 10 do Remotes.Punch:FireServer() end
STEP(5)
print("Training: Kraft", p0, "->", prof.Power, "trainiert:", DataService.Runtime(P).Training)
Remotes.TrainToggle:FireServer(false)
STEP(0.5)

-- SHOP / UPGRADES / WELTEN
prof.Money = 1e7
Remotes.BuyBall:FireServer("streifen"); STEP(0.2)
Remotes.BuyUpgrade:FireServer("Slots"); STEP(0.2)
Remotes.BuyUpgrade:FireServer("Luck"); STEP(0.2)
Remotes.BuyUpgrade:FireServer("Money"); STEP(0.2)
Remotes.BuyUpgrade:FireServer("Machine"); STEP(0.2)
Remotes.UnlockWorld:FireServer(2); STEP(0.2)
Remotes.EquipBest:FireServer(); STEP(0.2)
local anyKey = next(prof.Inventory)
Remotes.Sell:FireServer(anyKey, 1); STEP(0.2)
Remotes.BuyRobux:FireServer("DoubleMoney"); STEP(0.2)
Remotes.Teleport:FireServer("World", 2); STEP(0.2)
Remotes.Teleport:FireServer("Base"); STEP(0.2)
print("Ball:", prof.Ball, "Slots-Lv", prof.SlotLevel, "Glueck-Lv", prof.LuckLevel, "Geld-Lv", prof.MoneyLevel, "Maschine", prof.MachineLevel, "MaxWelt", prof.MaxWorld, "2xGeld", tostring(DataService.Runtime(P).Passes.DoubleMoney))

-- MENUES oeffnen (alle Index-Tabs)
local UI = require(P.PlayerScripts.ClientModules.UI)
for _, k in ipairs({ "Animals", "Index", "Shop", "Upgrades", "Teleport", "Robux" }) do UI.open(k); STEP(0.1) end
print("Menues geoeffnet")

-- Schuss in Welt 2 mit mehr Kraft
prof.Power = 200
goToLine()
secs = shoot(true)
print("Schuss Welt-2-Test:", shot[1], "Welt", shot[3], "->", caught and caught[1] or "NICHTS", secs .. "s")

-- EVENT (Studio: nach 90 s)
STEP(100)
print("Event aktiv:", workspace:GetAttribute("Event"))
STEP(305)
print("Event danach:", "'" .. tostring(workspace:GetAttribute("Event")) .. "'")

-- Speichern + Verlassen
MOCK.Players.PlayerRemoving:Fire(P)
STEP(1)
print("Gespeichert:", MOCK.store["p_4242"] ~= nil)
-- Abseits der Linie darf nicht geschossen werden
local started = false
Remotes.ChargeStarted.OnClientEvent:Connect(function() started = true end)
char.PrimaryPart.CFrame = CFrame.new(0, 3, 40)
print("FEHLER GESAMT:", #MOCK.errors)
