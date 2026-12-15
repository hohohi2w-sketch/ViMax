--[[
	Baut Tiere aus Parts (keine externen Assets noetig).
	Koerperformen: quad, bird, fish, slime, dragon
	Varianten (Silber, Gold, Diamant, Regenbogen) und Seltenheits-Effekte.
	Das Modell schaut nach -Z. Pivot = Koerpermitte.
]]

local CollectionService = game:GetService("CollectionService")
local Shared = script.Parent
local Config = require(Shared:WaitForChild("Config"))

local AnimalModels = {}

local BALL = Enum.PartType.Ball
local BLOCK = Enum.PartType.Block
local CYL = Enum.PartType.Cylinder
local SPARKLE_TEX = "rbxasset://textures/particles/sparkles_main.dds"

local KEEP_COLOR = { Eye = true, EyeShine = true, Nose = true, Beak = true }

local function newPart(model, shape, size, cf, color, material, name)
	local p = Instance.new("Part")
	p.Name = name or "Part"
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end

local function emitter(parent, color1, color2, rate, size, speed, lifetime)
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = SPARKLE_TEX
	pe.Color = ColorSequence.new(color1, color2 or color1)
	pe.LightEmission = 1
	pe.LightInfluence = 0
	pe.Rate = rate
	pe.Lifetime = NumberRange.new(lifetime or 0.8, (lifetime or 0.8) * 1.6)
	pe.Speed = NumberRange.new(speed or 1, (speed or 1) * 2.5)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0) })
	pe.Parent = parent
	return pe
end

local function light(parent, color, range, brightness)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness
	l.Shadows = false
	l.Parent = parent
	return l
end

---------------------------------------------------------------------------
-- Koerperbau
---------------------------------------------------------------------------
function AnimalModels.Build(def)
	local s = def.size
	local ex = def.extras or {}
	local mat = def.material or Enum.Material.SmoothPlastic
	local c1, c2 = def.color, def.color2 or def.color
	local kind = def.kind or "quad"
	local model = Instance.new("Model")
	model.Name = def.name

	local function v(x, y, z)
		return Vector3.new(x * s, y * s, z * s)
	end
	local function at(x, y, z)
		return CFrame.new(x * s, y * s, z * s)
	end
	local function ball(d, x, y, z, color, m, name)
		return newPart(model, BALL, v(d, d, d), at(x, y, z), color, m or mat, name)
	end

	local body
	local head = { y = 0.5, z = -0.45, r = 0.41 } -- Kopfmitte + Radius
	local eye = { y = 0.62, z = -0.8, x = 0.18 }

	if kind == "slime" then
		body = ball(1.15, 0, 0, 0, c1, mat, "Body")
		ball(0.85, 0, -0.18, -0.1, c2, mat, "Belly")
		head = { y = 0.15, z = -0.1, r = 0.55 }
		eye = { y = 0.2, z = -0.52, x = 0.2 }
		if ex.frogEyes then
			for _, side in ipairs({ -1, 1 }) do
				ball(0.38, 0.24 * side, 0.52, -0.25, c1)
			end
			eye = { y = 0.58, z = -0.43, x = 0.24 }
		end
	elseif kind == "fish" then
		body = newPart(model, BALL, v(1, 1, 1), at(0, 0, 0), c1, mat, "Body")
		ball(0.9, 0, 0, 0.45, c1, mat, "Body2")
		ball(0.7, 0, -0.12, -0.15, c2, mat, "Belly")
		-- Schwanzflosse
		newPart(model, BLOCK, v(0.08, 0.7, 0.5), at(0, 0, 1.05) * CFrame.Angles(0.5, 0, 0), c2, mat, "Fin")
		newPart(model, BLOCK, v(0.08, 0.7, 0.5), at(0, 0, 1.05) * CFrame.Angles(-0.5, 0, 0), c2, mat, "Fin")
		-- Rueckenflosse + Seitenflossen
		newPart(model, BLOCK, v(0.08, 0.45, 0.5), at(0, 0.52, 0.15) * CFrame.Angles(-0.4, 0, 0), c2, mat, "Fin")
		for _, side in ipairs({ -1, 1 }) do
			newPart(model, BLOCK, v(0.4, 0.06, 0.25), at(0.48 * side, -0.15, -0.1) * CFrame.Angles(0, 0, 0.5 * side), c2, mat, "Fin")
		end
		head = { y = 0.1, z = -0.35, r = 0.45 }
		eye = { y = 0.15, z = -0.45, x = 0.32 }
	elseif kind == "bird" then
		body = ball(1, 0, 0, 0, c1, mat, "Body")
		ball(0.75, 0, -0.1, -0.2, c2, mat, "Belly")
		ball(0.72, 0, 0.55, -0.3, c1, mat, "Head")
		head = { y = 0.55, z = -0.3, r = 0.36 }
		eye = { y = 0.63, z = -0.6, x = 0.16 }
		for _, side in ipairs({ -1, 1 }) do
			newPart(model, BLOCK, v(0.1, 0.12, 0.3), at(0.15 * side, -0.5, -0.05), Color3.fromRGB(255, 170, 40), Enum.Material.SmoothPlastic, "Foot")
		end
		newPart(model, BLOCK, v(0.35, 0.08, 0.45), at(0, 0.05, 0.55) * CFrame.Angles(-0.4, 0, 0), c2, mat, "TailFeather")
		if ex.flippers then
			for _, side in ipairs({ -1, 1 }) do
				newPart(model, BLOCK, v(0.08, 0.55, 0.3), at(0.5 * side, -0.05, 0) * CFrame.Angles(0, 0, 0.25 * side), c1, mat, "Flipper")
			end
		end
	else
		-- quad + dragon
		body = ball(1, 0, 0, 0, c1, mat, "Body")
		ball(0.8, 0, 0, 0.35, c1, mat, "Hip")
		ball(0.78, 0, -0.14, -0.15, c2, mat, "Belly")
		ball(0.82, 0, 0.5, -0.45, c1, mat, "Head")
		ball(0.48, 0, 0.4, -0.75, c2, mat, "Snout")
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -0.25, 0.4 }) do
				newPart(model, CYL, v(0.42, 0.24, 0.24), at(0.27 * sx, -0.42, sz) * CFrame.Angles(0, 0, math.rad(90)), c1, mat, "Leg")
				ball(0.28, 0.27 * sx, -0.6, sz - 0.03, c2, mat, "Paw")
			end
		end
	end
	model.PrimaryPart = body

	-- Augen
	for _, side in ipairs({ -1, 1 }) do
		ball(0.19, eye.x * side, eye.y, eye.z, Color3.fromRGB(20, 20, 28), Enum.Material.SmoothPlastic, "Eye")
		ball(0.07, (eye.x - 0.02) * side, eye.y + 0.05, eye.z - 0.08, Color3.new(1, 1, 1), Enum.Material.Neon, "EyeShine")
	end

	-- Nase / Schnabel
	if ex.beak or kind == "bird" then
		newPart(model, BLOCK, v(0.2, 0.14, 0.32), at(0, eye.y - 0.16, eye.z - 0.12) * CFrame.Angles(0.15, 0, 0),
			Color3.fromRGB(255, 165, 30), Enum.Material.SmoothPlastic, "Beak")
	elseif kind == "quad" or kind == "dragon" then
		ball(0.12, 0, 0.5, -0.98, Color3.fromRGB(50, 30, 40), Enum.Material.SmoothPlastic, "Nose")
	end

	-- Ohren
	local ears = def.ears or "none"
	for _, side in ipairs({ -1, 1 }) do
		local hx, hy, hz = 0.26 * side, head.y + head.r * 0.85, head.z + 0.02
		if ears == "round" then
			ball(0.3, hx * 1.1, hy, hz, c1)
			ball(0.18, hx * 1.1, hy, hz - 0.07, c2)
		elseif ears == "pointy" or ears == "big" then
			local k = ears == "big" and 1.5 or 1
			local cf = at(hx * 0.95, hy + 0.05 * k, hz) * CFrame.Angles(0, 0, -0.35 * side)
			newPart(model, BLOCK, v(0.22 * k, 0.4 * k, 0.08), cf, c1, mat, "Ear")
			newPart(model, BLOCK, v(0.12 * k, 0.26 * k, 0.04), cf * CFrame.new(0, -0.03 * s, -0.05 * s), c2, mat, "EarInner")
		elseif ears == "long" then
			local cf = at(0.15 * side, hy + 0.25, hz + 0.05) * CFrame.Angles(0.15, 0, -0.15 * side)
			newPart(model, BLOCK, v(0.17, 0.7, 0.09), cf, c1, mat, "Ear")
			newPart(model, BLOCK, v(0.09, 0.52, 0.04), cf * CFrame.new(0, 0, -0.05 * s), c2, mat, "EarInner")
		end
	end

	-- Drache: Fluegel, Hoerner, Schwanz, Stacheln
	if kind == "dragon" then
		ex = setmetatable({ wings = true, horns = true, tail = true, spikes = true }, { __index = ex })
	end

	if ex.tail and kind ~= "fish" and kind ~= "bird" then
		if kind == "dragon" then
			ball(0.4, 0, 0.05, 0.75, c1, mat, "Tail")
			ball(0.28, 0, 0.12, 1.0, c2, mat, "Tail")
		else
			ball(0.32, 0, 0.18, 0.72, c2, mat, "Tail")
		end
	end
	if ex.horn then
		newPart(model, BLOCK, v(0.09, 0.48, 0.09), at(0, head.y + head.r + 0.12, head.z - 0.18) * CFrame.Angles(-0.4, 0, 0),
			Color3.fromRGB(255, 215, 90), Enum.Material.Neon, "Horn")
	end
	if ex.horns then
		for _, side in ipairs({ -1, 1 }) do
			newPart(model, BLOCK, v(0.09, 0.38, 0.09), at(0.2 * side, head.y + head.r * 0.9, head.z + 0.1) * CFrame.Angles(0.55, 0, -0.3 * side),
				Color3.fromRGB(250, 240, 220), Enum.Material.SmoothPlastic, "Horn")
		end
	end
	if ex.wings then
		for _, side in ipairs({ -1, 1 }) do
			local w = newPart(model, BLOCK, v(0.85, 0.06, 0.5), at(0.68 * side, 0.32, 0.08) * CFrame.Angles(0, 0, 0.5 * side),
				c2, kind == "dragon" and mat or Enum.Material.Neon, "Wing")
			w.Transparency = kind == "dragon" and 0 or 0.15
			w:SetAttribute("WingSide", side)
		end
	end
	if ex.spikes then
		for i = 0, 2 do
			newPart(model, BLOCK, v(0.1, 0.25, 0.18), at(0, 0.5 - i * 0.06, -0.1 + i * 0.3) * CFrame.Angles(0.3, 0, 0), c2, mat, "Spike")
		end
	end
	if ex.mane then
		for i = 0, 3 do
			ball(0.26, 0, head.y + 0.25 - i * 0.12, head.z + 0.25 + i * 0.12, Color3.fromHSV((i * 0.2) % 1, 0.45, 1), Enum.Material.SmoothPlastic, "Mane")
		end
	end
	if ex.stripes then
		for i = -1, 1 do
			newPart(model, BLOCK, v(1.02, 0.1, 0.12), at(0, 0.2, i * 0.25), c2:Lerp(Color3.new(0, 0, 0), 0.6), mat, "Stripe")
		end
	end
	if ex.hump then
		ball(0.55, 0, 0.45, 0.1, c1, mat, "Hump")
	end
	if ex.shell then
		local shell = ball(1.15, 0, 0.18, 0.05, c2, Enum.Material.Slate, "Shell")
		shell.Size = v(1.15, 1.15, 1.15)
	end
	if ex.claws then
		for _, side in ipairs({ -1, 1 }) do
			ball(0.36, 0.55 * side, -0.05, -0.45, c1, mat, "Claw")
			newPart(model, BLOCK, v(0.08, 0.08, 0.3), at(0.6 * side, 0.05, -0.68), c2, mat, "Pincer")
		end
	end
	if ex.tentacles then
		for i = 0, 5 do
			local a = i / 6 * math.pi * 2
			newPart(model, CYL, v(0.6, 0.14, 0.14), at(math.cos(a) * 0.35, -0.65, math.sin(a) * 0.35) * CFrame.Angles(0, 0, math.rad(90)), c2, mat, "Tentacle")
		end
	end
	if ex.antenna then
		for _, side in ipairs({ -1, 1 }) do
			newPart(model, BLOCK, v(0.05, 0.42, 0.05), at(0.15 * side, head.y + head.r + 0.15, head.z) * CFrame.Angles(0, 0, -0.3 * side), c2, Enum.Material.SmoothPlastic, "Antenna")
			ball(0.15, 0.22 * side, head.y + head.r + 0.37, head.z, c2, Enum.Material.Neon, "AntennaTip")
		end
	end
	if ex.whiskers then
		for _, side in ipairs({ -1, 1 }) do
			newPart(model, BLOCK, v(0.5, 0.03, 0.03), at(0.3 * side, eye.y - 0.2, eye.z - 0.05), Color3.fromRGB(60, 60, 70), Enum.Material.SmoothPlastic, "Whisker")
		end
	end
	if ex.sprinkles then
		for i = 1, 8 do
			local a = i * 2.4
			newPart(model, BLOCK, v(0.06, 0.06, 0.18), at(math.cos(a) * 0.4, 0.42, math.sin(a) * 0.3) * CFrame.Angles(0, a, 0.3),
				Color3.fromHSV((i * 0.13) % 1, 0.7, 1), Enum.Material.SmoothPlastic, "Sprinkle")
		end
	end
	if ex.helmet then
		local h = ball(1.05, 0, head.y, head.z, Color3.fromRGB(200, 230, 255), Enum.Material.Glass, "Helmet")
		h.Transparency = 0.6
	end
	if ex.crown then
		local gold = Color3.fromRGB(255, 205, 50)
		newPart(model, CYL, v(0.18, 0.42, 0.42), at(0, head.y + head.r + 0.05, head.z) * CFrame.Angles(0, 0, math.rad(90)), gold, Enum.Material.Foil, "Crown")
		for i = 0, 4 do
			local a = i / 5 * math.pi * 2
			newPart(model, BLOCK, v(0.07, 0.16, 0.07), at(math.cos(a) * 0.17, head.y + head.r + 0.18, head.z + math.sin(a) * 0.17), gold, Enum.Material.Foil, "Crown")
		end
		ball(0.08, 0, head.y + head.r + 0.2, head.z - 0.2, Color3.fromRGB(255, 50, 90), Enum.Material.Neon, "Gem")
	end
	if ex.halo then
		local halo = newPart(model, CYL, v(0.05, 0.6, 0.6), at(0, head.y + head.r + 0.32, head.z) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromRGB(255, 235, 130), Enum.Material.Neon, "Halo")
		halo.Transparency = 0.15
	end
	if ex.glow then
		light(body, c1:Lerp(Color3.new(1, 1, 1), 0.3), math.clamp(s * 4, 8, 18), 1.6)
	end
	if ex.sparkle then
		emitter(body, c2, Color3.new(1, 1, 1), 6, 0.35 * s / 2.5, 1, 0.8)
	end
	if ex.rainbow then
		CollectionService:AddTag(model, "RainbowAnimal")
	end
	if def.kind == "fish" or ex.float then
		model:SetAttribute("Floats", true)
	end

	return model
end

-- Hoehe des Pivots ueber dem Boden
function AnimalModels.GroundOffset(def)
	local s = def.size
	if def.kind == "fish" or (def.extras and def.extras.float) then
		return s * 1.2
	elseif def.kind == "slime" then
		return s * 0.55
	elseif def.kind == "bird" then
		return s * 0.62
	end
	return s * 0.72
end

---------------------------------------------------------------------------
-- Seltenheit + Variante
---------------------------------------------------------------------------
function AnimalModels.ApplyRarity(model, def)
	local rarity = Config.Rarities[def.rarity]
	local body = model.PrimaryPart
	local s = def.size
	if rarity.order >= 4 then
		emitter(body, rarity.color, Color3.new(1, 1, 1), 3 + rarity.order, 0.45 * s / 2.5, 0.6, 1.2)
	end
	if rarity.order >= 5 and not body:FindFirstChildOfClass("PointLight") then
		light(body, rarity.color, 12, 1.4)
	end
	if def.rarity == "Secret" then
		local pe = emitter(body, Color3.fromRGB(20, 20, 30), rarity.color, 8, 0.8 * s / 2.5, 0.4, 1.4)
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.LightEmission = 0.3
	end
	if rarity.order >= 7 then
		local ring = newPart(model, CYL, Vector3.new(0.15, s * 2.4, s * 2.4), body.CFrame * CFrame.new(0, -s * 0.55, 0) * CFrame.Angles(0, 0, math.rad(90)),
			rarity.color, Enum.Material.Neon, "RarityRing")
		ring.Transparency = 0.35
		CollectionService:AddTag(ring, "Spin")
		ring:SetAttribute("SpinSpeed", 1.5)
	end
	if def.rarity == "Eternity" then
		CollectionService:AddTag(model, "RainbowAnimal")
	end
end

local VARIANT_STYLE = {
	Silver = { color = Color3.fromRGB(205, 212, 225), mix = 0.65, material = Enum.Material.Metal, reflect = 0.25 },
	Gold = { color = Color3.fromRGB(255, 200, 45), mix = 0.72, material = Enum.Material.Foil, reflect = 0.1 },
	Diamond = { color = Color3.fromRGB(170, 240, 255), mix = 0.7, material = Enum.Material.Glass, reflect = 0.35, transparency = 0.12 },
	Rainbow = { color = Color3.fromRGB(255, 255, 255), mix = 0, material = Enum.Material.SmoothPlastic, reflect = 0 },
}

function AnimalModels.ApplyVariant(model, variant)
	local style = VARIANT_STYLE[variant]
	if not style then
		return
	end
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and not KEEP_COLOR[p.Name] and p.Name ~= "RarityRing" and p.Name ~= "Halo" then
			p.Color = p.Color:Lerp(style.color, style.mix)
			p.Material = style.material
			p.Reflectance = style.reflect
			if style.transparency then
				p.Transparency = math.max(p.Transparency, style.transparency)
			end
		end
	end
	local body = model.PrimaryPart
	if variant == "Silver" then
		emitter(body, Color3.fromRGB(230, 235, 245), Color3.new(1, 1, 1), 3, 0.3, 0.5, 0.8)
	elseif variant == "Gold" then
		light(body, Color3.fromRGB(255, 200, 80), 12, 1.8)
		emitter(body, Color3.fromRGB(255, 220, 90), Color3.fromRGB(255, 255, 200), 7, 0.4, 0.8, 0.9)
	elseif variant == "Diamond" then
		light(body, Color3.fromRGB(150, 235, 255), 16, 2.5)
		emitter(body, Color3.fromRGB(180, 245, 255), Color3.new(1, 1, 1), 16, 0.55, 2, 0.7)
		CollectionService:AddTag(model, "DiamondAnimal")
	elseif variant == "Rainbow" then
		light(body, Color3.fromRGB(255, 255, 255), 18, 2.5)
		local pe = emitter(body, Color3.new(1, 0, 0), Color3.new(0, 0, 1), 20, 0.6, 2.5, 1)
		pe.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)),
			ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 220, 60)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(60, 255, 120)),
			ColorSequenceKeypoint.new(0.75, Color3.fromRGB(60, 160, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 60, 255)),
		})
		CollectionService:AddTag(model, "RainbowAnimal")
	end
	model:SetAttribute("Variant", variant)
end

-- Komplettes Tier inklusive Effekten
function AnimalModels.Create(def, variant)
	local model = AnimalModels.Build(def)
	AnimalModels.ApplyRarity(model, def)
	if variant and variant ~= "Normal" then
		AnimalModels.ApplyVariant(model, variant)
	end
	model:SetAttribute("AnimalId", def.id)
	return model
end

-- Schwarze Silhouette (fuer unentdeckte Tiere im Index)
function AnimalModels.MakeSilhouette(model)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Color = Color3.fromRGB(15, 15, 20)
			d.Material = Enum.Material.SmoothPlastic
			d.Reflectance = 0
			d.Transparency = 0
		elseif d:IsA("ParticleEmitter") or d:IsA("Light") then
			d:Destroy()
		end
	end
	CollectionService:RemoveTag(model, "RainbowAnimal")
end

return AnimalModels
