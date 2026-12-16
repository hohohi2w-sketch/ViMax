--[[
	Schusssystem (server-autoritativ):
	  1. Spieler aktiviert einen Abschusspunkt -> Server startet die Kraftleiste (Startzeit t0)
	  2. Client meldet den Klick-Zeitpunkt -> Server berechnet Position der Markierung,
	     Timing-Zone (Regenbogen/Gruen/Rot), Schusskraft und Zieldistanz
	  3. Server berechnet die komplette Flugbahn (Flug, Huepfen, Rollen) und schickt sie
	     an alle Clients, die den Ball synchron darstellen
	  4. Server prueft, welches Tier den Ball zuerst beruehrt -> Fang
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local BallPhysics = require(Shared:WaitForChild("BallPhysics"))
local Util = require(Shared:WaitForChild("Util"))

local ShootService = {}
local Data, Remotes, Map, Animals, Base

local balls = {}
local nextId = 0
local rng = Random.new()
local feed = {}

local R = Config.Layout.BallRadius
local S = Config.Shot

local function now()
	return workspace:GetServerTimeNow()
end

local function ballPosition(b, t)
	local s, y = BallPhysics.At(b.samples, t)
	return b.start + b.dir * s + Vector3.new(0, y - R, 0), y
end

local function updateFeed(text)
	table.insert(feed, 1, text)
	while #feed > 6 do
		table.remove(feed)
	end
	if Map.FeedLabel then
		Map.FeedLabel.Text = "🏆 LETZTE FÄNGE\n" .. table.concat(feed, "\n")
	end
end

local function finishBall(b)
	balls[b.id] = nil
	local rt = b.owner and Data.Runtime(b.owner)
	if rt and rt.ActiveBall == b.id then
		rt.ActiveBall = nil
	end
	Animals.ReleaseCurious(b.world, b.id)
end

local function catch(b, st, pos)
	local player = b.owner
	local def = st.def
	Animals.Remove(st)
	local variant = Economy.RollVariant(b.luck, function()
		return rng:NextNumber()
	end)
	local isNew, newVariant = Data.AddAnimal(player, def.id, variant)
	Base.Changed(player)
	Remotes.BallCaught:FireAllClients(b.id, player.UserId, player.DisplayName, def.id, variant, pos, isNew, newVariant)
	local v = variant ~= "Normal" and (Config.Variants[variant].label .. " ") or ""
	updateFeed(player.DisplayName .. ": " .. v .. def.name .. " (" .. Config.Rarities[def.rarity].label .. ")")
	finishBall(b)
end

---------------------------------------------------------------------------
-- Ablauf
---------------------------------------------------------------------------
-- Steht der Spieler auf der Schusslinie? Gibt die Abschussposition zurueck.
local function linePosition(player)
	local line = Map.ShootLine
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not line or not hrp then
		return nil
	end
	local p = hrp.Position
	if math.abs(p.Z - line.z) > line.depth + 4 or p.X < line.minX - 4 or p.X > line.maxX + 4 or math.abs(p.Y) > 8 then
		return nil
	end
	return Vector3.new(math.clamp(p.X, line.minX, line.maxX), 0, line.z)
end
ShootService.LinePosition = linePosition

local function startCharge(player)
	local prof, rt = Data.Get(player), Data.Runtime(player)
	if not prof or not rt then
		return
	end
	if rt.ActiveBall then
		Data.Notify(player, "Warte, bis dein Ball ein Tier gefangen hat!", Color3.fromRGB(255, 200, 90), "active")
		return
	end
	if rt.Training then
		Data.Notify(player, "Beende zuerst das Training.", Color3.fromRGB(255, 200, 90), "training")
		return
	end
	if os.clock() - rt.LastShot < S.Cooldown then
		return
	end
	local pos = linePosition(player)
	if not pos then
		Data.Notify(player, "Stell dich auf die orange Schusslinie!", Color3.fromRGB(255, 170, 80), "line")
		return
	end
	rt.Charge = { t0 = now(), pos = pos }
	Remotes.ChargeStarted:FireClient(player, rt.Charge.t0, S.BarPeriod)
end

local function kick(player, clientTime)
	local prof, rt = Data.Get(player), Data.Runtime(player)
	if not prof or not rt or not rt.Charge or rt.ActiveBall then
		return
	end
	local charge = rt.Charge
	rt.Charge = nil
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - charge.pos).Magnitude > 25 then
		Data.Notify(player, "Du bist zu weit vom Abschusspunkt entfernt.", Color3.fromRGB(255, 140, 120))
		return
	end
	-- Klickzeit pruefen (Latenzausgleich, aber keine Zeitreisen)
	local t = now()
	if type(clientTime) ~= "number" or clientTime ~= clientTime or clientTime < charge.t0 or clientTime > t + 0.05 or t - clientTime > S.MaxLatency then
		clientTime = t
	end
	local barPos = Economy.BarPosition(clientTime - charge.t0, S.BarPeriod)
	local mult, zone = Economy.TimingResult(barPos)
	local ball = Data.Ball(player)
	local effPower = prof.Power * ball.power * mult
	local distance, world, capped = Economy.DistanceForPower(effPower, prof.MaxWorld, function()
		return rng:NextNumber()
	end)

	-- Ballmitte startet auf der Linie (Hubhoehe), die Bahn endet auf dem Boden der Schlucht
	local worldY = Config.Layout.WorldY
	local start = Vector3.new(charge.pos.X, worldY + R, charge.pos.Z)
	local target = Vector3.new(rng:NextNumber(-50, 50), worldY + R, Config.Layout.TeeZ - distance)
	local horizontal = Vector3.new(target.X - start.X, 0, target.Z - start.Z)
	local plan = BallPhysics.Plan(horizontal.Magnitude, -worldY)

	nextId = nextId + 1
	local b = {
		id = nextId, owner = player, world = world,
		start = start, dir = horizontal.Unit, samples = plan.samples,
		launch = t + 0.2, duration = plan.duration,
		luck = Data.Luck(player, zone == "rainbow"), zone = zone,
		summoned = false, restSince = nil,
	}
	balls[b.id] = b
	rt.ActiveBall = b.id
	rt.LastShot = os.clock()
	prof.Stats.Shots = prof.Stats.Shots + 1
	if zone == "rainbow" then
		prof.Stats.Rainbow = prof.Stats.Rainbow + 1
	end
	Animals.WakeWorld(world, plan.duration + S.CatchTimeout)

	-- kompakte Flugbahn fuer die Clients
	local compact = {}
	for _, smp in ipairs(plan.samples) do
		table.insert(compact, smp[1])
		table.insert(compact, smp[2])
		table.insert(compact, smp[3])
	end
	Remotes.BallLaunched:FireAllClients({
		id = b.id, owner = player.UserId, ball = ball.id, launch = b.launch,
		start = start, dir = b.dir, path = compact, bounces = plan.bounces, world = world, zone = zone,
	})
	Remotes.ShotResult:FireClient(player, zone, mult, world, effPower, barPos)
	if capped then
		local nextWorld = Config.Worlds[world + 1]
		if nextWorld then
			Data.Notify(player, "🔒 Dein Schuss wäre weiter geflogen! Schalte " .. nextWorld.name .. " frei.", Color3.fromRGB(255, 200, 90))
		end
	end
	Data.Sync(player, false)
end

local function step()
	local t = now()
	for id, b in pairs(balls) do
		if not b.owner.Parent or not Data.Get(b.owner) then
			balls[id] = nil
		else
			local elapsed = t - b.launch
			if elapsed >= 0 then
				local pos, y = ballPosition(b, math.min(elapsed, b.duration))
				local inWorld = Economy.WorldAtDistance(Config.Layout.TeeZ - pos.Z) == b.world
				if inWorld and y < R + 1.6 then
					local st = Animals.FindTouching(b.world, pos, R)
					if st then
						catch(b, st, pos)
					end
				end
				if balls[id] and elapsed >= b.duration then
					if not b.summoned then
						b.summoned = true
						b.restSince = t
						Animals.Summon(b.world, pos, b.luck, b.id)
					elseif t - b.restSince > S.CatchTimeout then
						Remotes.BallEnded:FireAllClients(b.id)
						Data.Notify(b.owner, "Kein Tier hat deinen Ball gefunden. Versuch es nochmal!", Color3.fromRGB(255, 200, 90))
						finishBall(b)
					end
				end
			end
		end
	end
end

function ShootService.Init(map, data, remotes, animals, base)
	Map, Data, Remotes, Animals, Base = map, data, remotes, animals, base

	Remotes.RequestCharge.OnServerEvent:Connect(startCharge)
	Remotes.Kick.OnServerEvent:Connect(kick)
	Remotes.CancelCharge.OnServerEvent:Connect(function(player)
		local rt = Data.Runtime(player)
		if rt then
			rt.Charge = nil
		end
	end)

	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc >= 1 / 20 then
			acc = 0
			local ok, err = pcall(step)
			if not ok then
				warn("[ShootForPets] Ball-Fehler: " .. tostring(err))
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		for id, b in pairs(balls) do
			if b.owner == player then
				balls[id] = nil
				Remotes.BallEnded:FireAllClients(id)
				Animals.ReleaseCurious(b.world, id)
			end
		end
	end)
end

-- Fuer Teleport/Kamera: Position eines aktiven Balls
function ShootService.ActiveBallPosition(player)
	local rt = Data.Runtime(player)
	local b = rt and rt.ActiveBall and balls[rt.ActiveBall]
	if not b then
		return nil
	end
	local pos = ballPosition(b, math.clamp(now() - b.launch, 0, b.duration))
	return pos
end


return ShootService
