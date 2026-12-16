--[[
	Grundbeleuchtung (Future-Licht ist im Place-File gesetzt) + Nachbearbeitung.
	Die Clients passen Atmosphaere/Farben je nach Welt und Event weich an.
]]

local Lighting = game:GetService("Lighting")

local Graphics = {}

local function ensure(className, name)
	local obj = Lighting:FindFirstChild(name)
	if not obj then
		obj = Instance.new(className)
		obj.Name = name
		obj.Parent = Lighting
	end
	return obj
end

function Graphics.Apply()
	Lighting.ClockTime = 13.5
	Lighting.GeographicLatitude = 30
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(70, 70, 85)
	Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 155)
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.15
	Lighting.ExposureCompensation = 0.1

	local atmo = ensure("Atmosphere", "Atmosphere")
	atmo.Density = 0.16
	atmo.Offset = 0.2
	atmo.Color = Color3.fromRGB(210, 232, 255)
	atmo.Decay = Color3.fromRGB(120, 150, 190)
	atmo.Glare = 0.35
	atmo.Haze = 0.4

	local sky = ensure("Sky", "Sky")
	sky.SunAngularSize = 14
	sky.MoonAngularSize = 11
	sky.StarCount = 3000

	local bloom = ensure("BloomEffect", "Bloom")
	bloom.Intensity = 0.7
	bloom.Size = 28
	bloom.Threshold = 1.35

	local rays = ensure("SunRaysEffect", "SunRays")
	rays.Intensity = 0.07
	rays.Spread = 0.6

	local cc = ensure("ColorCorrectionEffect", "ColorCorrection")
	cc.Brightness = 0.02
	cc.Contrast = 0.12
	cc.Saturation = 0.32
	cc.TintColor = Color3.fromRGB(255, 252, 245)

	local dof = ensure("DepthOfFieldEffect", "DepthOfField")
	dof.FarIntensity = 0.04
	dof.FocusDistance = 40
	dof.InFocusRadius = 140
	dof.NearIntensity = 0

	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if not clouds then
		clouds = Instance.new("Clouds")
		clouds.Parent = workspace.Terrain
	end
	clouds.Cover = 0.5
	clouds.Density = 0.55

	-- Wasser unter der Welt
	local terrain = workspace.Terrain
	terrain.WaterColor = Color3.fromRGB(40, 130, 170)
	terrain.WaterReflectance = 0.6
	terrain.WaterTransparency = 0.5
	terrain.WaterWaveSize = 0.15
	terrain.WaterWaveSpeed = 8
	local z = 320
	local minZ = -3700
	while z > minZ do
		local len = math.min(512, z - minZ)
		terrain:FillBlock(CFrame.new(0, -30, z - len / 2), Vector3.new(1000, 16, len), Enum.Material.Water)
		z = z - len
	end
end

return Graphics
