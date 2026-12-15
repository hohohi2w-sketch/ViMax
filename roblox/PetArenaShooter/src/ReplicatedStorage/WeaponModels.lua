--[[
	Baut Waffen-Modelle aus Parts.
	Build(w)            -> Tool (zum Ausruesten)
	BuildDisplay(w, cf) -> verankertes Modell (fuer den Waffenladen)
	Lauf zeigt nach -Z, Griff liegt im Ursprung.
]]

local WeaponModels = {}

local function rainbowAt(t)
	return Color3.fromHSV(t % 1, 0.8, 1)
end

-- Liefert eine Liste von Teil-Beschreibungen relativ zum Griff
local function layout(w)
	local tier = w.tier or 1
	local len = 1.6 + tier * 0.18
	local thick = 0.4 + tier * 0.03
	local parts = {
		{ name = "Body", shape = Enum.PartType.Block, size = Vector3.new(thick, 0.5, len),
			cf = CFrame.new(0, 0.55, -len / 2 + 0.3), color = w.body, mat = Enum.Material.Metal },
		{ name = "Barrel", shape = Enum.PartType.Cylinder, size = Vector3.new(len * 0.55, 0.32, 0.32),
			cf = CFrame.new(0, 0.6, -len + 0.15) * CFrame.Angles(0, math.rad(90), 0), color = w.body, mat = Enum.Material.Metal },
		{ name = "Stripe", shape = Enum.PartType.Block, size = Vector3.new(thick + 0.04, 0.1, len * 0.7),
			cf = CFrame.new(0, 0.62, -len / 2 + 0.2), color = w.color, mat = Enum.Material.Neon },
		{ name = "Tip", shape = Enum.PartType.Ball, size = Vector3.new(0.42, 0.42, 0.42),
			cf = CFrame.new(0, 0.6, -len * 1.28 + 0.1), color = w.color, mat = Enum.Material.Neon },
	}
	if tier >= 3 then
		table.insert(parts, { name = "Scope", shape = Enum.PartType.Cylinder, size = Vector3.new(0.7, 0.22, 0.22),
			cf = CFrame.new(0, 0.95, -0.4) * CFrame.Angles(0, math.rad(90), 0), color = Color3.fromRGB(30, 30, 35), mat = Enum.Material.Metal })
	end
	if tier >= 4 then
		for _, side in ipairs({ -1, 1 }) do
			table.insert(parts, { name = "Fin", shape = Enum.PartType.Block, size = Vector3.new(0.06, 0.4, 0.6),
				cf = CFrame.new(side * (thick / 2 + 0.05), 0.6, -len * 0.55), color = w.color, mat = Enum.Material.Neon })
		end
	end
	if tier >= 6 then
		table.insert(parts, { name = "Core", shape = Enum.PartType.Ball, size = Vector3.new(0.55, 0.55, 0.55),
			cf = CFrame.new(0, 0.6, 0.15), color = w.color, mat = Enum.Material.Neon })
	end
	return parts
end

local function styleRainbow(model, w)
	if not w.rainbow then
		return
	end
	local i = 0
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			i = i + 1
			p.Color = rainbowAt(i * 0.13)
		end
	end
end

function WeaponModels.Build(w)
	local tool = Instance.new("Tool")
	tool.Name = w.name
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ToolTip = w.name .. " - Schaden " .. tostring(w.damage)
	tool:SetAttribute("Weapon", w.name)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.35, 0.9, 0.45)
	handle.Color = w.body
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.Massless = true
	handle.CFrame = CFrame.new()
	handle.Parent = tool

	for _, d in ipairs(layout(w)) do
		local p = Instance.new("Part")
		p.Name = d.name
		p.Shape = d.shape
		p.Size = d.size
		p.CFrame = handle.CFrame * d.cf
		p.Color = d.color
		p.Material = d.mat
		p.CanCollide = false
		p.CanQuery = false
		p.Massless = true
		p.CastShadow = false
		p.Parent = tool
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = handle
		weld.Part1 = p
		weld.Parent = p
		if d.name == "Tip" then
			local light = Instance.new("PointLight")
			light.Color = w.color
			light.Range = 6
			light.Brightness = 2
			light.Parent = p
		end
	end
	styleRainbow(tool, w)
	return tool
end

function WeaponModels.BuildDisplay(w, cf, scale)
	scale = scale or 1.8
	local model = Instance.new("Model")
	model.Name = w.name
	local grip = Instance.new("Part")
	grip.Name = "Grip"
	grip.Anchored = true
	grip.CanCollide = false
	grip.Size = Vector3.new(0.35, 0.9, 0.45) * scale
	grip.CFrame = cf
	grip.Color = w.body
	grip.Parent = model
	model.PrimaryPart = grip
	for _, d in ipairs(layout(w)) do
		local p = Instance.new("Part")
		p.Name = d.name
		p.Shape = d.shape
		p.Size = d.size * scale
		local rel = d.cf
		p.CFrame = cf * (CFrame.new(rel.Position * scale) * (rel - rel.Position))
		p.Color = d.color
		p.Material = d.mat
		p.Anchored = true
		p.CanCollide = false
		p.Parent = model
	end
	styleRainbow(model, w)
	return model
end

return WeaponModels
