--[[
	Grafik auf Maximum: Future-Beleuchtung (im Place-File gesetzt), Atmosphaere,
	Bloom, SunRays, Farbkorrektur, Tiefenunschaerfe, Wolken.
]]

local Lighting = game:GetService("Lighting")

local GraphicsService = {}

local function ensure(className, name, parent)
	local obj = parent:FindFirstChild(name)
	if not obj then
		obj = Instance.new(className)
		obj.Name = name
		obj.Parent = parent
	end
	return obj
end

function GraphicsService.Apply()
	Lighting.ClockTime = 15.2
	Lighting.GeographicLatitude = 35
	Lighting.Brightness = 3.2
	Lighting.Ambient = Color3.fromRGB(70, 70, 80)
	Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 150)
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.15
	Lighting.ExposureCompensation = 0.1
	pcall(function()
		-- Nur im Studio/Place-File setzbar; im Spiel kommt der Wert aus der Datei
		Lighting.Technology = Enum.Technology.Future
	end)

	local atmo = ensure("Atmosphere", "Atmosphere", Lighting)
	atmo.Density = 0.28
	atmo.Offset = 0.2
	atmo.Color = Color3.fromRGB(200, 215, 235)
	atmo.Decay = Color3.fromRGB(110, 120, 150)
	atmo.Glare = 0.35
	atmo.Haze = 1.2

	local sky = ensure("Sky", "Sky", Lighting)
	sky.SunAngularSize = 14
	sky.MoonAngularSize = 9
	sky.StarCount = 3000

	local bloom = ensure("BloomEffect", "Bloom", Lighting)
	bloom.Intensity = 0.7
	bloom.Size = 28
	bloom.Threshold = 1.4

	local rays = ensure("SunRaysEffect", "SunRays", Lighting)
	rays.Intensity = 0.07
	rays.Spread = 0.6

	local cc = ensure("ColorCorrectionEffect", "ColorCorrection", Lighting)
	cc.Brightness = 0.02
	cc.Contrast = 0.12
	cc.Saturation = 0.18
	cc.TintColor = Color3.fromRGB(255, 250, 245)

	local dof = ensure("DepthOfFieldEffect", "DepthOfField", Lighting)
	dof.FarIntensity = 0.12
	dof.FocusDistance = 40
	dof.InFocusRadius = 120
	dof.NearIntensity = 0
end

return GraphicsService
