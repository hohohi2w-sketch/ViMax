--[[
	Fussball-Modelle: jeder Ball hat ein eigenes Design und eigene Effekte.
	Build(ballDef, radius) -> Model (PrimaryPart = "Core"), alle Teile verankert.
]]

local CollectionService = game:GetService("CollectionService")

local BallModels = {}

local PHI = (1 + math.sqrt(5)) / 2
local ICO = {
	{ 0, 1, PHI }, { 0, -1, PHI }, { 0, 1, -PHI }, { 0, -1, -PHI },
	{ 1, PHI, 0 }, { -1, PHI, 0 }, { 1, -PHI, 0 }, { -1, -PHI, 0 },
	{ PHI, 0, 1 }, { -PHI, 0, 1 }, { PHI, 0, -1 }, { -PHI, 0, -1 },
}

local function part(model, shape, size, cf, color, material, name)
	local p = Instance.new("Part")
	p.Name = name or "Deco"
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = true
	p.Parent = model
	return p
end

-- Scheibe auf der Kugeloberflaeche in Richtung n
local function patch(model, r, n, diameter, color, material)
	local pos = n * (r - 0.04)
	local cf = CFrame.lookAt(pos, pos + n) * CFrame.Angles(0, math.rad(90), 0)
	return part(model, Enum.PartType.Cylinder, Vector3.new(0.12, diameter, diameter), cf, color, material, "Patch")
end

local function ring(model, r, color, material, tilt, width)
	local p = part(model, Enum.PartType.Cylinder, Vector3.new(width or 0.3, r * 2.04, r * 2.04),
		CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(tilt or 0, 0, 0), color, material, "Band")
	return p
end

function BallModels.Build(def, r)
	r = r or 2
	local model = Instance.new("Model")
	model.Name = "Ball_" .. def.id
	local style = def.style
	local coreMat = Enum.Material.SmoothPlastic
	if style == "ice" or style == "bubble" or style == "crystal" then
		coreMat = Enum.Material.Glass
	elseif style == "eternity" or style == "bolt" then
		coreMat = Enum.Material.Neon
	end
	local core = part(model, Enum.PartType.Ball, Vector3.new(r * 2, r * 2, r * 2), CFrame.new(), def.color, coreMat, "Core")
	model.PrimaryPart = core

	if style == "classic" or style == "flame" then
		for _, v in ipairs(ICO) do
			patch(model, r, Vector3.new(v[1], v[2], v[3]).Unit, r * 0.62, def.color2, Enum.Material.SmoothPlastic)
		end
	elseif style == "stripes" or style == "candy" then
		for i = 0, 3 do
			ring(model, r, (i % 2 == 0) and def.color2 or def.color, Enum.Material.SmoothPlastic, i * math.rad(45), 0.5)
		end
	elseif style == "ice" then
		core.Transparency = 0.25
		part(model, Enum.PartType.Ball, Vector3.new(r * 1.3, r * 1.3, r * 1.3), CFrame.new(), def.color2, Enum.Material.Neon, "Inner")
		for _, v in ipairs(ICO) do
			patch(model, r, Vector3.new(v[1], v[2], v[3]).Unit, r * 0.5, Color3.fromRGB(230, 250, 255), Enum.Material.Ice)
		end
	elseif style == "bolt" then
		for i = 0, 2 do
			local p = part(model, Enum.PartType.Block, Vector3.new(0.4, r * 1.2, 0.4),
				CFrame.Angles(i * 2.1, i * 1.3, 0.6) * CFrame.new(0, 0, -r * 0.95), def.color2, Enum.Material.SmoothPlastic, "Bolt")
			p.Size = Vector3.new(0.4, r * 1.2, 0.25)
		end
	elseif style == "bubble" then
		core.Transparency = 0.4
		part(model, Enum.PartType.Ball, Vector3.new(r * 1.2, r * 1.2, r * 1.2), CFrame.new(), def.color2, Enum.Material.Neon, "Inner")
	elseif style == "planet" then
		local band = ring(model, r * 1.45, def.color2, Enum.Material.Neon, math.rad(20), 0.15)
		band.Transparency = 0.2
		for i = 1, 4 do
			patch(model, r, Vector3.new(math.cos(i * 1.7), math.sin(i * 2.3), math.sin(i)).Unit, r * 0.5, def.color:Lerp(Color3.new(0, 0, 0), 0.35), Enum.Material.Slate)
		end
	elseif style == "crystal" then
		core.Transparency = 0.15
		for _, v in ipairs(ICO) do
			local n = Vector3.new(v[1], v[2], v[3]).Unit
			part(model, Enum.PartType.Block, Vector3.new(r * 0.5, r * 0.5, r * 0.9), CFrame.lookAt(n * r * 0.85, n * r * 2),
				def.color2, Enum.Material.Glass, "Shard")
		end
	elseif style == "eternity" then
		local halo = ring(model, r * 1.5, def.color2, Enum.Material.Neon, math.rad(70), 0.12)
		halo.Transparency = 0.1
		CollectionService:AddTag(model, "RainbowBall")
	end

	-- Leuchten + Effekte
	if def.fx then
		local l = Instance.new("PointLight")
		l.Color = def.trail
		l.Range = 14
		l.Brightness = 2
		l.Parent = core
	end
	if def.fx == "fire" then
		local f = Instance.new("Fire")
		f.Size = r * 2.2
		f.Heat = 4
		f.Color = def.color
		f.SecondaryColor = def.color2
		f.Parent = core
	elseif def.fx == "sparkle" or def.fx == "stars" or def.fx == "rainbow" or def.fx == "bubbles" then
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(def.trail, Color3.new(1, 1, 1))
		pe.LightEmission = 1
		pe.Rate = def.fx == "bubbles" and 14 or 10
		pe.Speed = NumberRange.new(1, 4)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Lifetime = NumberRange.new(0.5, 1)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
		if def.fx == "bubbles" then
			pe.Acceleration = Vector3.new(0, 8, 0)
		end
		pe.Parent = core
	end

	-- Schweif
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, r * 0.6, 0)
	a0.Parent = core
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -r * 0.6, 0)
	a1.Parent = core
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(def.trail)
	trail.LightEmission = 0.8
	trail.Lifetime = 0.45
	trail.MinLength = 0.2
	trail.FaceCamera = true
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Parent = core
	if def.fx == "rainbow" then
		trail.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 230, 60)),
			ColorSequenceKeypoint.new(0.66, Color3.fromRGB(60, 200, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 80, 255)),
		})
		trail.Lifetime = 0.8
	end

	return model
end

return BallModels
