--[[
	SHOOT FOR PETS - Client-Hauptscript
	Startet alle Client-Module. Jedes Modul laeuft geschuetzt: Faellt eins aus,
	funktioniert der Rest weiter und der Fehler wird angezeigt.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local ClientModules = script.Parent:WaitForChild("ClientModules")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local UI = require(ClientModules:WaitForChild("UI"))
local State = require(ClientModules:WaitForChild("State"))

local function start(name)
	local ok, err = pcall(function()
		require(ClientModules:WaitForChild(name)).Init(UI, State)
	end)
	if not ok then
		warn("[ShootForPets] Client-Modul " .. name .. ": " .. tostring(err))
		UI.toast("⚠ Fehler in " .. name .. ": " .. tostring(err), UI.RED)
	end
end

-- Daten vom Server
State.R.Data.OnClientEvent:Connect(State.Apply)
State.R.Notify.OnClientEvent:Connect(function(text, color)
	UI.toast(text, color)
	UI.sound(Config.Sounds.Click, 0.3, 1.2)
end)

-- Schwebende Texte (z.B. "+5 ⚡" beim Training)
State.R.FX.OnClientEvent:Connect(function(pos, text, color)
	local anchor = UI.new("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(pos + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)) }, workspace)
	local bb = UI.new("BillboardGui", { Size = UDim2.fromOffset(160, 44), AlwaysOnTop = true, LightInfluence = 0 }, anchor)
	local t = UI.new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text, TextColor3 = color or UI.WHITE, TextScaled = true, Font = Enum.Font.FredokaOne }, bb)
	UI.stroke(t, 2)
	TweenService:Create(anchor, TweenInfo.new(1, Enum.EasingStyle.Quad), { CFrame = anchor.CFrame + Vector3.new(0, 5, 0) }):Play()
	TweenService:Create(t, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
	Debris:AddItem(anchor, 1.1)
end)

start("Hud")
start("Menus")
start("Shooting")
start("Training")
start("World")

State.R.Ready:FireServer()
