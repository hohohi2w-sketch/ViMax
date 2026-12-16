--[[
	Bau-Werkzeuge fuer die Map: Parts, Schilder, Lichter, Prompts, Barrieren.
]]

local CollectionService = game:GetService("CollectionService")

local Kit = {}
local M = Enum.Material

function Kit.part(parent, size, cf, color, material, extra)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for k, v in pairs(extra) do
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end

function Kit.ball(parent, d, pos, color, material, extra)
	local p = Kit.part(parent, Vector3.new(d, d, d), CFrame.new(pos), color, material, extra)
	p.Shape = Enum.PartType.Ball
	return p
end

-- Stehender Zylinder: Hoehe h, Durchmesser d, pos = Mitte
function Kit.cyl(parent, h, d, pos, color, material, extra)
	local p = Kit.part(parent, Vector3.new(h, d, d), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), color, material, extra)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Zylinder mit beliebiger Ausrichtung (Achse = X der CFrame)
function Kit.cylCF(parent, size, cf, color, material, extra)
	local p = Kit.part(parent, size, cf, color, material, extra)
	p.Shape = Enum.PartType.Cylinder
	return p
end

function Kit.wedge(parent, size, cf, color, material)
	local w = Instance.new("WedgePart")
	w.Anchored = true
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = material or M.SmoothPlastic
	w.Parent = parent
	return w
end

-- Karo-Boden mit Noppen (Lego-Look): Grundplatte in Farbe A + Kacheln in Farbe B
function Kit.checker(parent, cx, cz, sizeX, sizeZ, tile, colorA, colorB, topY, name)
	topY = topY or 0
	local base = Kit.part(parent, Vector3.new(sizeX, 4, sizeZ), CFrame.new(cx, topY - 2, cz), colorA, M.Plastic, { Name = name or "Floor" })
	base.TopSurface = Enum.SurfaceType.Studs
	local nx = math.floor(sizeX / tile)
	local nz = math.floor(sizeZ / tile)
	local x0 = cx - sizeX / 2 + tile / 2
	local z0 = cz - sizeZ / 2 + tile / 2
	for ix = 0, nx - 1 do
		for iz = 0, nz - 1 do
			if (ix + iz) % 2 == 1 then
				local t = Kit.part(parent, Vector3.new(tile, 0.2, tile), CFrame.new(x0 + ix * tile, topY + 0.02, z0 + iz * tile), colorB, M.Plastic,
					{ CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Name = "Tile" })
				t.TopSurface = Enum.SurfaceType.Studs
			end
		end
	end
	return base
end

-- Gras-Platte mit Noppen
function Kit.grass(parent, size, cf, color)
	local p = Kit.part(parent, size, cf, color, M.Plastic)
	p.TopSurface = Enum.SurfaceType.Studs
	return p
end

function Kit.folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

function Kit.model(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

function Kit.light(p, color, range, brightness, shadows)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range or 16
	l.Brightness = brightness or 2
	l.Shadows = shadows == true
	l.Parent = p
	return l
end

function Kit.surfaceText(p, face, text, color, bg, font)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 30
	sg.LightInfluence = 0
	sg.Brightness = 1.5
	sg.Parent = p
	local l = Instance.new("TextLabel")
	l.Name = "Text"
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundColor3 = bg or Color3.new(0, 0, 0)
	l.BackgroundTransparency = bg and 0 or 1
	l.Text = text
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.TextScaled = true
	l.Font = font or Enum.Font.FredokaOne
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Transparency = 0.2
	stroke.Parent = l
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.PaddingTop = UDim.new(0.08, 0)
	pad.PaddingBottom = UDim.new(0.08, 0)
	pad.Parent = l
	l.Parent = sg
	return l
end

function Kit.billboard(adornee, text, color, offsetY, w, h, maxDist)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(w or 220, h or 60)
	bb.StudsOffset = Vector3.new(0, offsetY or 3, 0)
	bb.MaxDistance = maxDist or 120
	bb.LightInfluence = 0
	bb.Adornee = adornee
	bb.Parent = adornee
	local l = Instance.new("TextLabel")
	l.Name = "Text"
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.TextScaled = true
	l.Font = Enum.Font.FredokaOne
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Parent = l
	l.Parent = bb
	return l
end

function Kit.prompt(p, action, object, dist, key)
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = object or ""
	pr.HoldDuration = 0
	pr.MaxActivationDistance = dist or 10
	pr.RequiresLineOfSight = false
	if key then
		pr.KeyboardKeyCode = key
	end
	pr.Parent = p
	return pr
end

-- Unsichtbare Wand fuer Spieler
function Kit.barrier(parent, size, cf)
	return Kit.part(parent, size, cf, Color3.new(1, 1, 1), M.SmoothPlastic, {
		Transparency = 1, CastShadow = false, Name = "Barrier", CanTouch = false,
	})
end

function Kit.emitter(parent, props)
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = props.texture or "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(props.color, props.color2 or props.color)
	pe.LightEmission = props.lightEmission or 1
	pe.Rate = props.rate or 5
	pe.Lifetime = NumberRange.new(props.life or 2, (props.life or 2) * 1.5)
	pe.Speed = NumberRange.new(props.speed or 1, (props.speed or 1) * 1.5)
	pe.SpreadAngle = props.spread or Vector2.new(30, 30)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, props.size or 0.5), NumberSequenceKeypoint.new(1, 0) })
	pe.Transparency = NumberSequence.new(props.transparency or 0.1, 1)
	pe.Acceleration = props.acceleration or Vector3.zero
	pe.EmissionDirection = props.direction or Enum.NormalId.Top
	pe.Parent = parent
	return pe
end

function Kit.tag(obj, tag, attrs)
	CollectionService:AddTag(obj, tag)
	if attrs then
		for k, v in pairs(attrs) do
			obj:SetAttribute(k, v)
		end
	end
	return obj
end

return Kit
