--[[
	Deterministische Fussball-Physik (Flug, Aufprall, mehrfaches Huepfen, Rollen).
	Der Server berechnet die Flugbahn, alle Clients spielen sie identisch ab.
	Reine Mathematik ohne Roblox-Dienste.
]]

local BallPhysics = {}

BallPhysics.Gravity = 80
BallPhysics.Radius = 2
BallPhysics.Angle = math.rad(36)
BallPhysics.Dt = 1 / 60
BallPhysics.SampleEvery = 4 -- jede 4. Physik-Stufe speichern (15 Hz)
BallPhysics.Restitution = 0.5
BallPhysics.BounceFriction = 0.8
BallPhysics.RollFriction = 7
BallPhysics.RollDrag = 0.55
BallPhysics.MaxTime = 45

--[[
	Simuliert einen Schuss mit Startgeschwindigkeit "speed".
	Gibt zurueck: samples {{t, s, y}}, Gesamtstrecke, bounceTimes, landTime
	s = horizontale Strecke, y = Hoehe des Ballmittelpunkts
]]
function BallPhysics.Simulate(speed, record, startHeight)
	local g = BallPhysics.Gravity
	local r = BallPhysics.Radius
	local dt = BallPhysics.Dt
	local vh = speed * math.cos(BallPhysics.Angle)
	local vy = speed * math.sin(BallPhysics.Angle)
	local s, y, t = 0, r + (startHeight or 0), 0
	local rolling = false
	local samples = record and { { 0, 0, y } } or nil
	local bounces = record and {} or nil
	local landTime = nil
	local step = 0
	while t < BallPhysics.MaxTime do
		step = step + 1
		t = t + dt
		if rolling then
			vh = vh - (BallPhysics.RollFriction + BallPhysics.RollDrag * vh) * dt
			if vh <= 0.3 then
				vh = 0
			end
			s = s + vh * dt
		else
			vy = vy - g * dt
			s = s + vh * dt
			y = y + vy * dt
			if y <= r then
				y = r
				landTime = landTime or t
				if vy < -14 then
					vy = -vy * BallPhysics.Restitution
					vh = vh * BallPhysics.BounceFriction
					if bounces then
						table.insert(bounces, t)
					end
				else
					vy = 0
					rolling = true
				end
			end
		end
		if samples and step % BallPhysics.SampleEvery == 0 then
			table.insert(samples, { t, s, y })
		end
		if rolling and vh <= 0 then
			break
		end
	end
	if samples then
		table.insert(samples, { t, s, y })
	end
	return samples, s, bounces, landTime or t
end

-- Sucht die Startgeschwindigkeit, mit der der Ball genau "distance" weit kommt
function BallPhysics.SpeedForDistance(distance, startHeight)
	local lo, hi = 1, 4000
	for _ = 1, 40 do
		local mid = (lo + hi) / 2
		local _, s = BallPhysics.Simulate(mid, false, startHeight)
		if s < distance then
			lo = mid
		else
			hi = mid
		end
	end
	return (lo + hi) / 2
end

-- Komplette Flugbahn fuer eine Zieldistanz
function BallPhysics.Plan(distance, startHeight)
	local speed = BallPhysics.SpeedForDistance(distance, startHeight)
	local samples, total, bounces, landTime = BallPhysics.Simulate(speed, true, startHeight)
	return {
		speed = speed,
		samples = samples,
		total = total,
		bounces = bounces,
		landTime = landTime,
		duration = samples[#samples][1],
	}
end

-- Interpoliert (s, y) zum Zeitpunkt t (samples sortiert nach Zeit)
function BallPhysics.At(samples, t)
	local n = #samples
	if t <= samples[1][1] then
		return samples[1][2], samples[1][3], 1
	end
	if t >= samples[n][1] then
		return samples[n][2], samples[n][3], n
	end
	-- binaere Suche
	local lo, hi = 1, n
	while hi - lo > 1 do
		local mid = math.floor((lo + hi) / 2)
		if samples[mid][1] <= t then
			lo = mid
		else
			hi = mid
		end
	end
	local a, b = samples[lo], samples[hi]
	local f = (t - a[1]) / math.max(1e-6, b[1] - a[1])
	return a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, lo
end

return BallPhysics
