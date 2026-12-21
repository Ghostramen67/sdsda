--[[ Practice / exhibition bots. They take cover behind bunkers on their half, peek, and shoot back at the nearest
     visible opponent with reaction time and spread (see Config.Bots). Restyle ServerStorage.Templates.Bot freely. ]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local MarkerService = require(script.Parent:WaitForChild("MarkerService"))

local BotService = {}

function BotService.Spawn(container, teamName, index, cf)
	local model = ServerStorage.Templates.Bot:Clone()
	model.Name = teamName .. "Bot" .. index
	model:SetAttribute("BotTeam", teamName)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("TeamTint") then d.Color = Config.Teams[teamName].Rgb end
	end
	model:PivotTo(cf)
	model.Parent = container
	return model
end

function BotService.Eliminate(model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then d.Transparency = 0.75; d.CanCollide = false end
	end
end

function BotService.Clear(container)
	for _, c in container:GetChildren() do c:Destroy() end
end

function BotService.Run(model, team, arenaFolder, getEnemies, isLive)
	local cfg = Config.Bots
	local rng = Random.new()
	local center = arenaFolder.Field.Grass.Position
	local baseDir = team == "Blue" and Vector3.new(0, 0, -1) or Vector3.new(0, 0, 1)
	local waypoints = {}
	for _, b in arenaFolder.Field.Bunkers:GetChildren() do
		local p = b:GetPivot().Position
		local dz = (p.Z - center.Z) * (team == "Blue" and -1 or 1)
		if dz > 8 and dz < 72 then
			table.insert(waypoints, Vector3.new(p.X, 3.5, p.Z) + baseDir * 3.4 + Vector3.new(rng:NextNumber(-1, 1), 0, 0))
		end
	end
	if #waypoints == 0 then return end

	local pos = model:GetPivot().Position
	local goal = waypoints[rng:NextInteger(1, #waypoints)]
	local pauseUntil, nextShot, nextBurstAt, lastScan = os.clock() + rng:NextNumber(0.2, 1.2), 0, 0, 0
	local seenAt, burstLeft, target = nil, 0, nil
	local facing = -baseDir
	local display = (model.Name:gsub("Bot", " BOT ")):upper()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }

	while model.Parent and isLive() and not model:GetAttribute("Eliminated") do
		local dt = task.wait(0.05)
		local now = os.clock()

		if now >= pauseUntil then -- walk between cover positions
			local to = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
			if to.Magnitude < 0.6 then
				pauseUntil = now + rng:NextNumber(1.2, 3.2)
				goal = waypoints[rng:NextInteger(1, #waypoints)]
			else
				pos += to.Unit * math.min(to.Magnitude, cfg.MoveSpeed * dt)
				facing = to.Unit
			end
		end

		if now - lastScan > 0.25 then -- acquire the nearest visible opponent
			lastScan = now
			target = nil
			local best = cfg.SightRange
			local muzzle = pos + Vector3.new(0, 1.2, 0)
			for _, enemy in getEnemies(team) do
				local ep = enemy:GetPivot().Position
				local d = (ep - muzzle).Magnitude
				if d < best then
					local r = Workspace:Raycast(muzzle, ep - muzzle, params)
					if r and r.Instance:IsDescendantOf(enemy) then best = d; target = enemy end
				end
			end
			if target then seenAt = seenAt or now else seenAt = nil end
		end

		if target and target.Parent then
			local tp = target:GetPivot().Position
			local flat = Vector3.new(tp.X - pos.X, 0, tp.Z - pos.Z)
			if flat.Magnitude > 0.1 then facing = flat.Unit end
			if seenAt and now - seenAt >= cfg.Reaction and now >= nextShot then
				if burstLeft <= 0 and now >= nextBurstAt then burstLeft = rng:NextInteger(cfg.BurstMin, cfg.BurstMax) end
				if burstLeft > 0 then
					burstLeft -= 1
					local muzzle = pos + Vector3.new(0, 1.2, 0) + facing * 1.6
					local hrp = target:FindFirstChild("HumanoidRootPart")
					local vel = hrp and hrp.AssemblyLinearVelocity or Vector3.zero
					local lead = tp + vel * ((tp - muzzle).Magnitude / 235) * 0.6
					local dir = (lead - muzzle).Unit
					local ang = math.rad(cfg.Spread) * math.sqrt(rng:NextNumber())
					local th = rng:NextNumber(0, math.pi * 2)
					dir = (CFrame.lookAt(Vector3.zero, dir) * CFrame.fromEulerAnglesXYZ(math.sin(th) * ang, math.cos(th) * ang, 0)).LookVector
					MarkerService.BotFire(model, team, display, arenaFolder, muzzle, dir)
					nextShot = now + cfg.FireInterval
					if burstLeft <= 0 then nextBurstAt = now + cfg.BurstPause end
				end
			end
		else
			seenAt = nil; burstLeft = 0
		end
		model:PivotTo(CFrame.lookAt(pos, pos + facing))
	end
end

return BotService
