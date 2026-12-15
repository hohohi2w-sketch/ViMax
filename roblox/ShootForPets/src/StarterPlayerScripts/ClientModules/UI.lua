--[[
	UI-Baukasten: Farben, Bausteine, Panels mit Animation, Toasts, 3D-Vorschau (ViewportFrame).
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local UI = {}

UI.WHITE = Color3.new(1, 1, 1)
UI.DARK = Color3.fromRGB(20, 22, 34)
UI.ROW = Color3.fromRGB(36, 39, 56)
UI.GOLD = Color3.fromRGB(255, 210, 70)
UI.BLUE = Color3.fromRGB(90, 190, 255)
UI.GREEN = Color3.fromRGB(100, 230, 120)
UI.RED = Color3.fromRGB(255, 85, 85)
UI.PURPLE = Color3.fromRGB(190, 120, 255)
UI.GREY = Color3.fromRGB(95, 98, 115)

function UI.new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end
local new = UI.new

function UI.corner(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 12) }, o)
end

function UI.border(o, color, t)
	return new("UIStroke", { Color = color or Color3.new(0, 0, 0), Thickness = t or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

function UI.stroke(o, t)
	return new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = t or 1.5, Transparency = 0.15 }, o)
end

function UI.pad(o, px)
	new("UIPadding", { PaddingLeft = UDim.new(0, px), PaddingRight = UDim.new(0, px), PaddingTop = UDim.new(0, px / 2), PaddingBottom = UDim.new(0, px / 2) }, o)
end

function UI.label(parent, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1, TextColor3 = UI.WHITE, Font = Enum.Font.GothamBold,
		TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	for k, v in pairs(props) do
		l[k] = v
	end
	return l
end

function UI.rainbowSequence()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 70)),
		ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 180, 50)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 255, 80)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(80, 255, 120)),
		ColorSequenceKeypoint.new(0.8, Color3.fromRGB(80, 170, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 90, 255)),
	})
end

-- Rotierende Regenbogen-Verlaeufe
UI.animatedGradients = setmetatable({}, { __mode = "k" })
function UI.rainbowGradient(o)
	local g = new("UIGradient", { Color = UI.rainbowSequence() }, o)
	UI.animatedGradients[g] = true
	return g
end

function UI.sound(id, volume, speed)
	if not id or id == "" then
		return
	end
	local s = new("Sound", { SoundId = id, Volume = volume or 0.5, PlaybackSpeed = speed or 1 }, SoundService)
	s:Play()
	Debris:AddItem(s, 4)
end

function UI.button(parent, text, color, pos, size, onClick)
	local b = new("TextButton", {
		Text = text, Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = UI.WHITE,
		BackgroundColor3 = color, Position = pos, Size = size, AutoButtonColor = true,
	}, parent)
	UI.corner(b, 10)
	UI.pad(b, 8)
	UI.stroke(b, 1.5)
	new("UIGradient", { Color = ColorSequence.new(UI.WHITE, Color3.fromRGB(195, 195, 205)), Rotation = 90 }, b)
	b.Activated:Connect(function()
		local sc = b:FindFirstChildOfClass("UIScale") or new("UIScale", {}, b)
		sc.Scale = 0.92
		TweenService:Create(sc, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		onClick()
	end)
	return b
end

-- 3D-Vorschau eines Modells
UI.spinningViewports = setmetatable({}, { __mode = "k" })
function UI.viewport(parent, model, props, spin)
	local vp = new("ViewportFrame", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), LightColor = Color3.fromRGB(255, 250, 240),
		Ambient = Color3.fromRGB(170, 170, 185), LightDirection = Vector3.new(-1, -1.2, -0.8),
	}, parent)
	for k, v in pairs(props or {}) do
		vp[k] = v
	end
	local cam = new("Camera", { FieldOfView = 32 }, vp)
	vp.CurrentCamera = cam
	model.Parent = vp
	local cf, size = model:GetBoundingBox()
	local radius = size.Magnitude / 2
	local dist = radius / math.tan(math.rad(cam.FieldOfView / 2)) * 1.05
	local center = cf.Position
	local function place(angle)
		local dir = Vector3.new(math.sin(angle), 0.35, -math.cos(angle)).Unit
		cam.CFrame = CFrame.lookAt(center + dir * dist, center)
	end
	place(0.5)
	if spin then
		UI.spinningViewports[vp] = { place = place, angle = 0.5 }
	end
	return vp
end

RunService.RenderStepped:Connect(function(dt)
	for vp, info in pairs(UI.spinningViewports) do
		if vp.Parent and vp.Visible then
			info.angle = info.angle + dt * 0.8
			info.place(info.angle)
		end
	end
	local t = os.clock()
	for g in pairs(UI.animatedGradients) do
		if g.Parent then
			g.Offset = Vector2.new(math.sin(t * 1.5) * 0.3, 0)
			g.Rotation = (t * 40) % 360
		end
	end
end)

---------------------------------------------------------------------------
-- Haupt-GUI + Skalierung fuer Handy/Tablet/PC
---------------------------------------------------------------------------
UI.gui = new("ScreenGui", { Name = "ShootForPetsUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = false },
	player:WaitForChild("PlayerGui"))
local scale = new("UIScale", {}, UI.gui)
function UI.isSmall()
	return camera.ViewportSize.Y < 560
end
local function rescale()
	local vs = camera.ViewportSize
	scale.Scale = math.clamp(math.min(vs.Y / 860, vs.X / 1300), 0.5, 1.35)
end
rescale()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

---------------------------------------------------------------------------
-- Panels
---------------------------------------------------------------------------
UI.panels = {}
UI.refreshers = {}

function UI.panel(key, title, color, width, height)
	local p = new("Frame", {
		Name = "Panel_" .. key, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53),
		Size = UDim2.fromOffset(width or 760, height or 540), BackgroundColor3 = UI.DARK, BackgroundTransparency = 0.04, Visible = false, ZIndex = 5,
	}, UI.gui)
	UI.corner(p, 20)
	UI.border(p, color, 3)
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(175, 175, 200)), Rotation = 90 }, p)
	local sc = new("UIScale", { Scale = 1 }, p)
	local head = UI.label(p, { Position = UDim2.fromOffset(22, 12), Size = UDim2.new(1, -110, 0, 42), Text = title, TextColor3 = color, Font = Enum.Font.FredokaOne, ZIndex = 6 })
	UI.stroke(head, 2)
	local close = UI.button(p, "X", UI.RED, UDim2.new(1, -58, 0, 12), UDim2.fromOffset(44, 44), function()
		UI.close(key)
	end)
	close.ZIndex = 6
	local body = new("Frame", { Name = "Body", Position = UDim2.fromOffset(16, 66), Size = UDim2.new(1, -32, 1, -80), BackgroundTransparency = 1, ZIndex = 6 }, p)
	UI.panels[key] = { frame = p, body = body, scale = sc, title = head }
	return UI.panels[key]
end

function UI.scroll(parent, grid, cellSize)
	local s = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 7,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarImageColor3 = Color3.fromRGB(200, 200, 220), ZIndex = 6,
	}, parent)
	if grid then
		new("UIGridLayout", { CellSize = cellSize or UDim2.fromOffset(160, 210), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center }, s)
	else
		new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, s)
	end
	new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) }, s)
	return s
end

function UI.clear(container)
	for _, c in ipairs(container:GetChildren()) do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

function UI.refresh(key)
	local pn = UI.panels[key]
	if pn and pn.frame.Visible and UI.refreshers[key] then
		UI.refreshers[key](pn.body)
	end
end

function UI.refreshOpen()
	for key in pairs(UI.panels) do
		UI.refresh(key)
	end
end

function UI.close(key)
	local pn = UI.panels[key]
	if pn and pn.frame.Visible then
		local tw = TweenService:Create(pn.scale, TweenInfo.new(0.12), { Scale = 0.9 })
		tw:Play()
		tw.Completed:Connect(function()
			pn.frame.Visible = false
		end)
	end
end

function UI.open(key)
	for k, pn in pairs(UI.panels) do
		if k ~= key then
			pn.frame.Visible = false
		end
	end
	local pn = UI.panels[key]
	if not pn then
		return
	end
	pn.frame.Visible = true
	pn.scale.Scale = 0.85
	TweenService:Create(pn.scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	UI.refresh(key)
end

function UI.toggle(key)
	local pn = UI.panels[key]
	if pn and pn.frame.Visible then
		UI.close(key)
	else
		UI.open(key)
	end
end

function UI.row(parent, order, height, accent)
	local f = new("Frame", { Size = UDim2.new(1, -12, 0, height or 70), BackgroundColor3 = UI.ROW, LayoutOrder = order or 0, ZIndex = 6 }, parent)
	UI.corner(f, 12)
	if accent then
		local bar = new("Frame", { Size = UDim2.new(0, 6, 1, -14), Position = UDim2.fromOffset(7, 7), BackgroundColor3 = accent, BorderSizePixel = 0, ZIndex = 7 }, f)
		UI.corner(bar, 3)
	end
	return f
end

---------------------------------------------------------------------------
-- Toasts
---------------------------------------------------------------------------
local toastHolder = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -150), Size = UDim2.fromOffset(620, 230), BackgroundTransparency = 1, ZIndex = 20 }, UI.gui)
new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)
local toastN = 0
function UI.toast(text, color)
	toastN = toastN + 1
	local list = {}
	for _, c in ipairs(toastHolder:GetChildren()) do
		if c:IsA("TextLabel") then
			table.insert(list, c)
		end
	end
	table.sort(list, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	if #list >= 4 then
		list[1]:Destroy()
	end
	local t = UI.label(toastHolder, {
		Size = UDim2.fromOffset(600, 38), Text = text, TextColor3 = color or UI.WHITE, BackgroundColor3 = UI.DARK, BackgroundTransparency = 0.12,
		TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.FredokaOne, LayoutOrder = toastN, TextTransparency = 1, ZIndex = 20,
	})
	UI.corner(t, 12)
	UI.pad(t, 12)
	UI.border(t, color or UI.WHITE, 2)
	UI.stroke(t, 1.5)
	TweenService:Create(t, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
	task.delay(3.5, function()
		if t.Parent then
			local tw = TweenService:Create(t, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 })
			tw:Play()
			tw.Completed:Wait()
			t:Destroy()
		end
	end)
end

-- Bildschirm-Blitz (z.B. bei Regenbogen-Treffern)
function UI.flash(color, strength)
	local f = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color or UI.WHITE, BackgroundTransparency = 1 - (strength or 0.5), ZIndex = 50, Active = false }, UI.gui)
	f.Position = UDim2.fromOffset(0, -60)
	f.Size = UDim2.new(1, 0, 1, 120)
	local tw = TweenService:Create(f, TweenInfo.new(0.6), { BackgroundTransparency = 1 })
	tw:Play()
	Debris:AddItem(f, 0.7)
end

return UI
