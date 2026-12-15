--[[
	Schiessen: Der Client meldet die Zielposition, der Server prueft
	Feuerrate und Reichweite und macht den Raycast.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local CombatService = {}

local Data, Remotes, Map, PetService

function CombatService.Range(player, weapon)
	local prof = Data.Get(player)
	if not prof then
		return 0
	end
	return prof.Range + (weapon and weapon.rangeBonus or 0)
end

local function onShoot(player, target)
	if typeof(target) ~= "Vector3" then
		return
	end
	local prof = Data.Get(player)
	local rt = Data.Runtime(player)
	if not prof or not rt then
		return
	end
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not head or not hum or hum.Health <= 0 then
		return
	end
	local tool = char:FindFirstChildOfClass("Tool")
	local weapon = tool and Config.WeaponByName[tool:GetAttribute("Weapon") or ""]
	if not weapon then
		return
	end

	local cooldown = weapon.cooldown * (rt.Passes.TurboFire and 0.66 or 1)
	local now = os.clock()
	if now - rt.LastShot < cooldown * 0.8 then
		return
	end
	rt.LastShot = now

	local origin = head.Position
	local dir = target - origin
	if dir.Magnitude < 0.5 then
		return
	end
	local range = CombatService.Range(player, weapon)

	local exclude = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(exclude, p.Character)
		end
	end
	-- Freigeschaltete Tore blockieren keine Schuesse
	for i, arena in ipairs(Map.Arenas) do
		if arena.gate and Data.IsArenaUnlocked(player, i) then
			table.insert(exclude, arena.gate)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude

	local result = workspace:Raycast(origin, dir.Unit * range, params)
	local endPos = result and result.Position or (origin + dir.Unit * range)
	local tip = tool:FindFirstChild("Tip")
	Remotes.ShotFX:FireAllClients(player, tip and tip.Position or origin, endPos, weapon.color)

	if result then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		if model and model:GetAttribute("WildPet") then
			local ok, killed, dealt = PetService.Damage(model, player, weapon.damage)
			if ok then
				Remotes.HitFX:FireClient(player, endPos, "-" .. Config.Format(dealt), killed and Color3.fromRGB(255, 220, 60) or Color3.new(1, 1, 1))
			end
		end
	end
end

function CombatService.Init(map, data, remotes, petService)
	Map, Data, Remotes, PetService = map, data, remotes, petService
	Remotes.Shoot.OnServerEvent:Connect(onShoot)
end

return CombatService
