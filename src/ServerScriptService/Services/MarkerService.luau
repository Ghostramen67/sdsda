--[[ Authoritative marker logic: fire-rate (with ramping), ammo, reload, spread, drag + gravity ballistics, hit detection,
     and persistent ground paintballs. Clients only render what the server tells them. ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local MarkerService = {}
MarkerService.OnEliminate = nil -- function(victimModel, shooterPlayer)

local balls = {}
local nextId = 0
local states = {}
local groundQueue = {}
local rng = Random.new()
local STANCES = { Stand = true, Crouch = true, Slide = true, Sprint = true }

local function getMarker(character)
	for _, child in character:GetChildren() do
		if child:IsA("Tool") and child:GetAttribute("MarkerId") then return child end
	end
end

local function entityFromPart(part)
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model:GetAttribute("BotTeam") or model:FindFirstChildOfClass("Humanoid") then return model end
		model = model.Parent and model.Parent:FindFirstAncestorOfClass("Model")
	end
end

local function teamNameOf(model)
	local bot = model:GetAttribute("BotTeam")
	if bot then return bot end
	local plr = Players:GetPlayerFromCharacter(model)
	return plr and plr.Team and plr.Team.Name or nil
end

local function isDown(entity)
	if entity:GetAttribute("Eliminated") then return true end
	local h = entity:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health <= 0
end

local function recipients(arenaId)
	local list = {}
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("ArenaId") == arenaId and p:GetAttribute("InPoint") then table.insert(list, p) end
	end
	return list
end

local function broadcast(list, remote, ...)
	for _, p in list do remote:FireClient(p, ...) end
end

local function applySpread(dir, degrees)
	if degrees <= 0.001 then return dir end
	local angle = math.rad(degrees) * math.sqrt(rng:NextNumber())
	local theta = rng:NextNumber(0, math.pi * 2)
	local cf = CFrame.lookAt(Vector3.zero, dir)
	return (cf * CFrame.fromEulerAnglesXYZ(math.sin(theta) * angle, math.cos(theta) * angle, 0)).LookVector
end

local function appendFilter(params, inst)
	local list = params.FilterDescendantsInstances
	table.insert(list, inst)
	params.FilterDescendantsInstances = list
end

local function dropGroundBall(ball, landPos)
	local cfg = Config.Paint.GroundBalls
	if not cfg.Enabled or not ball.arenaFolder or not ball.arenaFolder.Parent then return end
	local part = Instance.new("Part")
	part.Name = "Paintball"; part.Shape = Enum.PartType.Ball; part.Size = Vector3.one * (Config.Ballistics.BallRadius * 2)
	part.Color = (Config.Paintballs[ball.typeId] or Config.Paintballs.Standard).Color
	part.Material = Enum.Material.SmoothPlastic; part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.CanTouch = false
	part.Position = landPos
	part.Parent = ball.arenaFolder:FindFirstChild("Paintballs") or ball.arenaFolder
	table.insert(groundQueue, part)
	if #groundQueue > cfg.Max then
		local old = table.remove(groundQueue, 1)
		if old then old:Destroy() end
	end
end

local function finish(ball, hit, kind, entity)
	ball.dead = true
	local landPos
	if kind == "Floor" then
		local flat = Vector3.new(ball.vel.X, 0, ball.vel.Z)
		flat = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)).Unit
		local xz = hit.Position + flat * rng:NextNumber(Config.Paint.GroundBalls.RollDistance[1], Config.Paint.GroundBalls.RollDistance[2])
		local down = Workspace:Raycast(xz + Vector3.new(0, 4, 0), Vector3.new(0, -8, 0), ball.params)
		landPos = Vector3.new(xz.X, (down and down.Position.Y or hit.Position.Y) + Config.Ballistics.BallRadius, xz.Z)
		task.delay(Config.Paint.GroundBalls.BounceTime, function() dropGroundBall(ball, landPos) end)
	end
	local unit = ball.vel.Magnitude > 0 and ball.vel.Unit or Vector3.yAxis
	broadcast(recipients(ball.arenaId), Remotes.Impact, ball.id, hit.Position, hit.Normal, hit.Instance, kind, ball.typeId, unit, landPos)
	if entity and MarkerService.OnEliminate then
		local victimTeam = teamNameOf(entity)
		if victimTeam and ball.team and (victimTeam ~= ball.team or Config.Match.FriendlyFire) then
			MarkerService.OnEliminate(entity, ball.owner, ball)
		end
	end
end

local function stepBall(ball, dt)
	local drag = math.exp(-Config.Ballistics.Drag * dt)
	local newVel = (ball.vel + Vector3.new(0, -Workspace.Gravity * ball.gravity, 0) * dt) * drag
	local from = ball.pos
	local to = from + (ball.vel + newVel) * 0.5 * dt
	ball.vel = newVel
	ball.ttl -= dt

	local hit, entity
	for _ = 1, 8 do
		local result = Workspace:Raycast(from, to - from, ball.params)
		if not result then break end
		local inst = result.Instance
		entity = entityFromPart(inst)
		if entity then
			if isDown(entity) then
				appendFilter(ball.params, inst); entity = nil
			else
				hit = result; break
			end
		elseif not inst.CanCollide then
			appendFilter(ball.params, inst)
		else
			hit = result; break
		end
	end

	if hit then
		local kind
		if entity then
			kind = entity:GetAttribute("BotTeam") and "Bot" or "Player"
		elseif hit.Normal.Y > 0.7 and rng:NextNumber() >= Config.Paint.FloorBreakChance then
			kind = "Floor"
		elseif CollectionService:HasTag(hit.Instance, "Bunker") then
			kind = "Bunker"
		elseif CollectionService:HasTag(hit.Instance, "Net") then
			kind = "Net"
		else
			kind = "Surface"
		end
		finish(ball, hit, kind, entity)
	elseif ball.ttl <= 0 then
		ball.dead = true
		broadcast(recipients(ball.arenaId), Remotes.Impact, ball.id, to, Vector3.yAxis, nil, "Expire", ball.typeId, Vector3.yAxis, nil)
	else
		ball.pos = to
	end
end

local function muzzlePosition(char, tool, origin)
	local head = char:FindFirstChild("Head")
	local att = tool:FindFirstChild("Muzzle", true)
	local pos = att and att:IsA("Attachment") and att.WorldPosition or origin
	if head and (pos - head.Position).Magnitude > 10 then pos = head.Position end
	-- never start the ball inside geometry between the eye and the barrel
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local to = pos - origin
	if to.Magnitude > 0.2 and Workspace:Raycast(origin, to, params) then pos = origin end
	return pos
end

function MarkerService.Remove(player)
	local function strip(container)
		if not container then return end
		for _, c in container:GetChildren() do
			if c:IsA("Tool") and c:GetAttribute("MarkerId") then c:Destroy() end
		end
	end
	strip(player.Character); strip(player:FindFirstChildOfClass("Backpack"))
end

function MarkerService.Give(player)
	local char = player.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not humanoid or humanoid.Health <= 0 or not backpack then return end
	MarkerService.Remove(player)

	local profile = PlayerData.Get(player)
	local markerId = profile and profile.EquippedMarker or "Basic"
	if not Config.Markers[markerId] then markerId = "Basic" end
	local stats = Config.Markers[markerId]
	local folder = ServerStorage:FindFirstChild("Markers")
	local template = folder and (folder:FindFirstChild(markerId) or folder:FindFirstChild("Basic"))
	if not template then warn("[MarkerService] no marker model found for " .. markerId); return end

	local tool = template:Clone()
	tool.Name = "Marker"
	tool:SetAttribute("MarkerId", markerId)
	tool:SetAttribute("Hopper", stats.Hopper)
	tool:SetAttribute("Reserve", stats.Total - stats.Hopper)
	tool:SetAttribute("FireMode", stats.Ramp and "Ramp" or "Semi")
	tool:SetAttribute("Reloading", false)
	local skin = Config.Skins[profile and profile.EquippedSkin or "Default"] or Config.Skins.Default
	for _, d in tool:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Tint") then d.Color = skin.Color end
	end
	tool.Parent = backpack
	humanoid:EquipTool(tool)
end

local function stateOf(player)
	local s = states[player]
	if not s then
		s = { buttons = { { last = 0, count = 0 }, { last = 0, count = 0 } }, heat = 0, heatTime = os.clock() }
		states[player] = s
	end
	return s
end

local function onFire(player, origin, aim, button, stance)
	if typeof(origin) ~= "Vector3" or typeof(aim) ~= "Vector3" or (button ~= 1 and button ~= 2) then return end
	if type(stance) ~= "string" or not STANCES[stance] then stance = "Stand" end
	local offset = aim - origin
	if offset.Magnitude < 0.5 or offset.Magnitude > 900 or offset.Magnitude ~= offset.Magnitude then return end
	if not player:GetAttribute("InPoint") then return end
	local arenaId = player:GetAttribute("ArenaId")
	local arena = arenaId and Workspace.Arenas:FindFirstChild(arenaId)
	if not arena or not arena:GetAttribute("PointLive") then return end
	local char = player.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or char:GetAttribute("Eliminated") or not hrp then return end
	local tool = getMarker(char)
	if not tool or tool:GetAttribute("Reloading") then return end
	local stats = Config.Markers[tool:GetAttribute("MarkerId")]
	if not stats then return end

	local st = stateOf(player)
	local btn = st.buttons[button]
	local now = os.clock()
	if stats.Ramp and now - btn.last > stats.Ramp.Window then btn.count = 0 end
	if now - btn.last < Config.GetFireDelay(stats, btn.count, tool:GetAttribute("FireMode")) * 0.8 then return end

	local hopper = tool:GetAttribute("Hopper") or 0
	if hopper <= 0 then
		btn.last = now
		Remotes.Feedback:FireClient(player, "Empty")
		return
	end
	btn.last = now; btn.count += 1

	local head = char:FindFirstChild("Head")
	if head and (origin - head.Position).Magnitude > 12 then origin = head.Position end

	-- spread: marker base + movement/stance + trigger heat
	st.heat = math.max(0, st.heat - (now - st.heatTime) * 4); st.heatTime = now
	local speed = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude
	local spread = stats.Spread
	if stance == "Slide" then spread += stats.SlideSpread
	elseif stance == "Sprint" then spread += stats.SprintSpread
	elseif speed > 2 then spread += stats.MoveSpread * math.min(1, speed / Config.Movement.RunSpeed) end
	if stance == "Crouch" then spread *= stats.CrouchMult end
	spread += st.heat * stats.ShotSpread
	st.heat = math.min(stats.MaxHeat, st.heat + 1)

	local muzzle = muzzlePosition(char, tool, origin)
	local toAim = aim - muzzle
	if toAim.Magnitude < 6 then toAim = aim - origin; muzzle = origin end
	local dir = applySpread(toAim.Unit, spread)

	hopper -= 1
	tool:SetAttribute("Hopper", hopper)
	if hopper + (tool:GetAttribute("Reserve") or 0) == Config.LowAmmoThreshold then
		Remotes.Feedback:FireClient(player, "LowAmmo")
	end

	local profile = PlayerData.Get(player)
	local typeId = profile and profile.EquippedPaintball or "Standard"
	local ballType = Config.Paintballs[typeId] or Config.Paintballs.Standard

	nextId += 1
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	params.IgnoreWater = true
	local velocity = dir * stats.Speed * (ballType.SpeedMult or 1)
	local ball = {
		id = nextId, pos = muzzle + dir * 0.5, vel = velocity, gravity = stats.Gravity, ttl = math.min(stats.Lifetime, Config.Ballistics.MaxFlightTime),
		owner = player, team = player.Team and player.Team.Name or nil, params = params, typeId = typeId,
		arenaId = arenaId, arenaFolder = arena,
	}
	table.insert(balls, ball)
	broadcast(recipients(arenaId), Remotes.Projectile, ball.id, ball.pos, velocity, stats.Gravity, typeId, player.UserId, button)
end

local function onReload(player)
	local char = player.Character
	local tool = char and getMarker(char)
	if not tool or tool:GetAttribute("Reloading") then return end
	local stats = Config.Markers[tool:GetAttribute("MarkerId")]
	if not stats then return end
	local hopper, reserve = tool:GetAttribute("Hopper") or 0, tool:GetAttribute("Reserve") or 0
	if hopper >= stats.Hopper or reserve <= 0 then return end
	tool:SetAttribute("Reloading", true)
	Remotes.Feedback:FireClient(player, "Reload")
	task.delay(stats.ReloadTime, function()
		if not tool.Parent then return end
		local h, r = tool:GetAttribute("Hopper") or 0, tool:GetAttribute("Reserve") or 0
		local take = math.min(stats.Hopper - h, r)
		tool:SetAttribute("Hopper", h + take)
		tool:SetAttribute("Reserve", r - take)
		tool:SetAttribute("Reloading", false)
		Remotes.Feedback:FireClient(player, "ReloadEnd")
	end)
end

function MarkerService.BotFire(model, teamName, botName, arenaFolder, origin, dir)
	nextId += 1
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }
	params.IgnoreWater = true
	local ball = {
		id = nextId, pos = origin, vel = dir * 235, gravity = 0.28, ttl = 2.6, owner = nil, team = teamName, botName = botName,
		params = params, typeId = "Standard", arenaId = arenaFolder.Name, arenaFolder = arenaFolder,
	}
	table.insert(balls, ball)
	broadcast(recipients(ball.arenaId), Remotes.Projectile, ball.id, origin, ball.vel, ball.gravity, "Standard", 0, 1)
end

function MarkerService.Init()
	Remotes.Fire.OnServerEvent:Connect(onFire)
	Remotes.Reload.OnServerEvent:Connect(onReload)
	Remotes.SetFireMode.OnServerEvent:Connect(function(player)
		local char = player.Character
		local tool = char and getMarker(char)
		local stats = tool and Config.Markers[tool:GetAttribute("MarkerId")]
		if not tool or not stats or not stats.Ramp then return end
		tool:SetAttribute("FireMode", tool:GetAttribute("FireMode") == "Ramp" and "Semi" or "Ramp")
		Remotes.Feedback:FireClient(player, "FireMode", tool:GetAttribute("FireMode"))
	end)
	Players.PlayerRemoving:Connect(function(p) states[p] = nil end)
	RunService.Heartbeat:Connect(function(dt)
		dt = math.min(dt, 1 / 20)
		for i = #balls, 1, -1 do
			local ball = balls[i]
			if not ball.dead then stepBall(ball, dt) end
			if ball.dead then table.remove(balls, i) end
		end
	end)
end

return MarkerService
