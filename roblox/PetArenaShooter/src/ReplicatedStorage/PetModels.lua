--[[
	Baut Pet-Modelle aus Parts (keine externen Assets noetig).
	Das Modell schaut nach -Z, Pivot = Koerpermitte.
]]

local PetModels = {}

local function newPart(model, shape, size, cf, color, material, name)
	local p = Instance.new("Part")
	p.Name = name or "Part"
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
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

local BALL = Enum.PartType.Ball
local BLOCK = Enum.PartType.Block
local CYL = Enum.PartType.Cylinder

function PetModels.Build(def, opts)
	opts = opts or {}
	local s = def.size
	local extras = def.extras or {}
	local mat = def.material or Enum.Material.SmoothPlastic
	local c1 = def.color
	local c2 = def.color2 or def.color
	local model = Instance.new("Model")
	model.Name = def.name

	local function v(x, y, z)
		return Vector3.new(x * s, y * s, z * s)
	end
	local function at(x, y, z)
		return CFrame.new(x * s, y * s, z * s)
	end

	local body = newPart(model, BALL, v(1, 1, 1), at(0, 0, 0), c1, mat, "Body")
	model.PrimaryPart = body

	local headY, headZ, eyeY, eyeZ
	if def.slime then
		-- Schleim / Kaefer: nur ein runder Koerper
		body.Size = v(1.15, 1.15, 1.15)
		if mat == Enum.Material.Glass then
			body.Transparency = 0.15
		end
		newPart(model, BALL, v(0.8, 0.8, 0.8), at(0, -0.15, -0.12), c2, mat, "Belly")
		eyeY, eyeZ = 0.18, -0.5
		headY, headZ = 0.15, -0.1
	else
		newPart(model, BALL, v(0.78, 0.78, 0.78), at(0, -0.12, -0.18), c2, mat, "Belly")
		newPart(model, BALL, v(0.82, 0.82, 0.82), at(0, 0.5, -0.45), c1, mat, "Head")
		newPart(model, BALL, v(0.5, 0.5, 0.5), at(0, 0.42, -0.72), c2, mat, "Snout")
		headY, headZ = 0.5, -0.45
		eyeY, eyeZ = 0.62, -0.8
	end

	-- Augen mit Glanzpunkt
	for _, side in ipairs({ -1, 1 }) do
		newPart(model, BALL, v(0.17, 0.17, 0.17), at(0.18 * side, eyeY, eyeZ), Color3.fromRGB(20, 20, 25),
			Enum.Material.SmoothPlastic, "Eye")
		newPart(model, BALL, v(0.06, 0.06, 0.06), at(0.16 * side, eyeY + 0.04, eyeZ - 0.07), Color3.new(1, 1, 1),
			Enum.Material.Neon, "EyeShine")
	end

	-- Nase oder Schnabel
	if def.beak then
		newPart(model, BLOCK, v(0.22, 0.12, 0.3), at(0, eyeY - 0.17, eyeZ - 0.12), Color3.fromRGB(255, 160, 30),
			Enum.Material.SmoothPlastic, "Beak")
	elseif not def.slime then
		newPart(model, BALL, v(0.11, 0.11, 0.11), at(0, 0.5, -0.97), Color3.fromRGB(60, 30, 40),
			Enum.Material.SmoothPlastic, "Nose")
	end

	-- Ohren
	local ears = def.ears or "none"
	for _, side in ipairs({ -1, 1 }) do
		if ears == "round" then
			newPart(model, BALL, v(0.3, 0.3, 0.3), at(0.3 * side, headY + 0.38, headZ + 0.02), c1, mat, "Ear")
			newPart(model, BALL, v(0.18, 0.18, 0.18), at(0.3 * side, headY + 0.38, headZ - 0.08), c2, mat, "EarInner")
		elseif ears == "pointy" then
			local cf = at(0.24 * side, headY + 0.42, headZ) * CFrame.Angles(0, 0, -0.35 * side)
			newPart(model, BLOCK, v(0.22, 0.38, 0.08), cf, c1, mat, "Ear")
			newPart(model, BLOCK, v(0.12, 0.25, 0.04), cf * CFrame.new(0, -0.03 * s, -0.05 * s), c2, mat, "EarInner")
		elseif ears == "long" then
			local cf = at(0.15 * side, headY + 0.62, headZ + 0.05) * CFrame.Angles(0.15, 0, -0.15 * side)
			newPart(model, BLOCK, v(0.17, 0.68, 0.09), cf, c1, mat, "Ear")
			newPart(model, BLOCK, v(0.09, 0.5, 0.04), cf * CFrame.new(0, 0, -0.05 * s), c2, mat, "EarInner")
		end
	end

	-- Beine
	if not def.slime then
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				newPart(model, BALL, v(0.3, 0.3, 0.3), at(0.27 * sx, -0.43, 0.25 * sz), c1, mat, "Leg")
			end
		end
	end

	-- Extras
	if extras.tail then
		newPart(model, BALL, v(0.32, 0.32, 0.32), at(0, 0.12, 0.55), c2, mat, "Tail")
	end
	if extras.horn then
		newPart(model, BLOCK, v(0.09, 0.45, 0.09), at(0, headY + 0.5, headZ - 0.2) * CFrame.Angles(-0.4, 0, 0),
			Color3.fromRGB(255, 215, 90), Enum.Material.Neon, "Horn")
	end
	if extras.horns then
		for _, side in ipairs({ -1, 1 }) do
			newPart(model, BLOCK, v(0.09, 0.36, 0.09), at(0.2 * side, headY + 0.42, headZ + 0.08) * CFrame.Angles(0.5, 0, -0.3 * side),
				Color3.fromRGB(250, 240, 220), Enum.Material.SmoothPlastic, "Horn")
		end
	end
	if extras.wings then
		for _, side in ipairs({ -1, 1 }) do
			local w = newPart(model, BLOCK, v(0.75, 0.06, 0.45), at(0.65 * side, 0.3, 0.05) * CFrame.Angles(0, 0, 0.45 * side),
				c2, Enum.Material.Neon, "Wing")
			w.Transparency = 0.15
		end
	end
	if extras.antenna then
		for _, side in ipairs({ -1, 1 }) do
			newPart(model, BLOCK, v(0.05, 0.4, 0.05), at(0.15 * side, headY + 0.58, headZ) * CFrame.Angles(0, 0, -0.3 * side),
				c2, Enum.Material.SmoothPlastic, "Antenna")
			newPart(model, BALL, v(0.14, 0.14, 0.14), at(0.21 * side, headY + 0.78, headZ), c2, Enum.Material.Neon, "AntennaTip")
		end
	end
	if extras.halo then
		local halo = newPart(model, CYL, v(0.05, 0.55, 0.55), at(0, headY + 0.65, headZ) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromRGB(255, 230, 120), Enum.Material.Neon, "Halo")
		halo.Transparency = 0.2
	end
	if extras.glow then
		local light = Instance.new("PointLight")
		light.Color = c1
		light.Range = math.clamp(s * 4, 8, 16)
		light.Brightness = 1.6
		light.Shadows = false
		light.Parent = body
	end
	if extras.sparkle then
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(c2, Color3.new(1, 1, 1))
		pe.LightEmission = 1
		pe.Rate = 6
		pe.Lifetime = NumberRange.new(0.6, 1.2)
		pe.Speed = NumberRange.new(1, 3)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
		pe.Parent = body
	end

	-- Mythische Pets bekommen eine Aura
	if def.rarity == "Mythic" or def.rarity == "Legendary" then
		local aura = Instance.new("ParticleEmitter")
		aura.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		aura.Color = ColorSequence.new(c1)
		aura.LightEmission = 0.8
		aura.Rate = 4
		aura.Lifetime = NumberRange.new(1, 1.5)
		aura.Speed = NumberRange.new(0.5, 1)
		aura.SpreadAngle = Vector2.new(180, 180)
		aura.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
		aura.Parent = body
	end

	-- Unsichtbare Trefferzone (macht das Zielen leichter)
	if not opts.display then
		local hitbox = newPart(model, BALL, v(1.7, 1.7, 1.7), at(0, 0.2, -0.15), Color3.new(1, 1, 1),
			Enum.Material.SmoothPlastic, "Hitbox")
		hitbox.Transparency = 1
		hitbox.CastShadow = false
	end

	return model
end

-- Hoehe des Pivots ueber dem Boden
function PetModels.GroundOffset(def)
	if def.slime then
		return def.size * 0.55
	end
	return def.size * 0.58
end

return PetModels
