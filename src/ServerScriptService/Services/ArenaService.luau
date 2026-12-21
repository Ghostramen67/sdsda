--[[ Multi-arena controller. Each arena runs its own match loop:
        Lobby (players stand on join pads) > Get Ready > Live > Point Over > ... > Match Over > everyone returns to the lobby.
     Arena state is replicated as attributes on Workspace.Arenas.<ArenaId>; clients only read them.
     Teams are chosen by standing on a join pad in the lobby hub - there is no team menu. ]]
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Services = script.Parent
local PlayerData = require(Services:WaitForChild("PlayerData"))
local MarkerService = require(Services:WaitForChild("MarkerService"))
local BotService = require(Services:WaitForChild("BotService"))
local GearService = require(Services:WaitForChild("GearService"))

local arenasRoot = Workspace:WaitForChild("Arenas")
local hub = Workspace:WaitForChild("Hub")
local TEAM_NAMES = { "Blue", "Red" }

local ArenaService = {}
local arenas = {}

local function notify(player, text) Remotes.Feedback:FireClient(player, "Notice", text) end

local function ensureTeam(name)
	local t = Teams:FindFirstChild(name)
	if not t then t = Instance.new("Team"); t.Name = name; t.Parent = Teams end
	t.TeamColor = Config.Teams[name].Color
	t.AutoAssignable = false
	return t
end

---------------------------------------------------------------- Arena class
local Arena = {}
Arena.__index = Arena

function Arena.new(folder)
	local self = setmetatable({}, Arena)
	self.id = folder.Name
	self.folder = folder
	self.name = folder:GetAttribute("DisplayName") or folder.Name
	self.spawns = folder:WaitForChild("Spawns")
	self.stands = folder:WaitForChild("BotStands")
	self.buzzers = folder:WaitForChild("Buzzers")
	self.participants = {}
	self.scores = { Blue = 0, Red = 0 }
	self.teamPoints = {}
	self.timeLeft = Config.Match.Length
	self.pointNumber = 0
	self.pointLive = false
	self.prompts = {}
	self.bots = Instance.new("Folder"); self.bots.Name = "Bots"; self.bots.Parent = folder

	for _, team in TEAM_NAMES do
		local button = self.buzzers:FindFirstChild(team .. "BuzzerButton")
		local prompt = button and button:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.HoldDuration = Config.Match.Buzzer.HoldTime
			prompt.Enabled = false
			self.prompts[team] = prompt
			prompt.Triggered:Connect(function(player) self:onBuzzer(team, player) end)
		end
	end
	for _, team in TEAM_NAMES do
		local button = self.buzzers:FindFirstChild(team .. "BuzzerButton")
		if button then
			local old = button:FindFirstChildOfClass("ProximityPrompt"); if old then old:Destroy() end
			button.Touched:Connect(function(hit)
				local m = hit:FindFirstAncestorOfClass("Model")
				local plr = m and Players:GetPlayerFromCharacter(m)
				if plr then self:onBuzzer(team, plr) end
			end)
		end
	end
	self:set("State", "Lobby"); self:set("Message", "Step on a pad to join"); self:set("PointLive", false)
	self:set("Countdown", 0); self:set("BlueScore", 0); self:set("RedScore", 0); self:set("TimeLeft", self.timeLeft)
	self:set("PointNumber", 0); self:set("AliveBlue", 0); self:set("AliveRed", 0); self:set("Winner", "")
	task.spawn(function() self:loop() end)
	return self
end

function Arena:set(name, value) self.folder:SetAttribute(name, value) end

function Arena:members()
	local list = {}
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("ArenaId") == self.id and p.Team and Config.Teams[p.Team.Name] then table.insert(list, p) end
	end
	return list
end

function Arena:teamCount(teamName)
	local n = 0
	for _, p in self:members() do if p.Team.Name == teamName then n += 1 end end
	return n
end

function Arena:fire(remote, ...)
	for _, e in self.participants do
		if e.player and e.player.Parent == Players then remote:FireClient(e.player, ...) end
	end
end

local function isAlive(e)
	if e.player then
		local p = e.player
		if p.Parent ~= Players then return false end
		local c = p.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		return h ~= nil and h.Health > 0 and not c:GetAttribute("Eliminated")
	end
	return e.model.Parent ~= nil and not e.model:GetAttribute("Eliminated")
end

function Arena:aliveCount(teamName)
	local n = 0
	for _, e in self.participants do
		if e.team == teamName and isAlive(e) then n += 1 end
	end
	return n
end

function Arena:hasRealPlayers()
	for _, e in self.participants do
		if e.player and e.player.Parent == Players and e.player:GetAttribute("ArenaId") == self.id then return true end
	end
	return false
end

function Arena:spawnCF(teamName, index)
	local pad = self.spawns[teamName]:FindFirstChild(teamName .. ((index - 1) % 5 + 1))
	local pos = pad.Position + Vector3.new(0, 3.4, 0)
	local center = self.folder.Field.Grass.Position
	return CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
end

function Arena:enemiesOf(team)
	local list = {}
	for _, e in self.participants do
		if e.team ~= team and isAlive(e) then
			local m = e.player and e.player.Character or e.model
			if m then table.insert(list, m) end
		end
	end
	return list
end

function Arena:isBotTeam(team)
	for _, e in self.participants do
		if e.team == team and e.model then return true end
	end
	return false
end

function Arena:setPrompts(enabled)
	for _, prompt in self.prompts do prompt.Enabled = enabled end
end

function Arena:onBuzzer(ownerTeam, player)
	if not self.pointLive or not self.armed or player:GetAttribute("ArenaId") ~= self.id or not player:GetAttribute("InPoint") then return end
	local team = player.Team and player.Team.Name
	if not team or team == ownerTeam then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or char:GetAttribute("Eliminated") then return end
	self.buzzerWinner = team
	self.buzzerPlayer = player
end

---------------------------------------------------------------- eliminations
function Arena:eliminate(model, shooter, botName, botTeam)
	if model:GetAttribute("Eliminated") then return end
	model:SetAttribute("Eliminated", true)

	local victim = Players:GetPlayerFromCharacter(model)
	local victimTeam = model:GetAttribute("BotTeam") or (victim and victim.Team and victim.Team.Name)
	local victimName = victim and victim.DisplayName or model.Name

	if victim then
		victim:SetAttribute("Deaths", (victim:GetAttribute("Deaths") or 0) + 1)
		MarkerService.Remove(victim)
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 0; hum.JumpHeight = 0 end
		Remotes.Feedback:FireClient(victim, "GotHit")
		-- freeze in place once the client's elimination animation has had time to play
		task.delay(2, function()
			local hrp = model.Parent and model:FindFirstChild("HumanoidRootPart")
			if hrp and model:GetAttribute("Eliminated") then hrp.Anchored = true end
		end)
	else
		BotService.Eliminate(model)
	end

	local shooterName, shooterTeam = "", nil
	if shooter and shooter ~= victim then
		shooterName = shooter.DisplayName
		shooterTeam = shooter.Team and shooter.Team.Name
		shooter:SetAttribute("Kills", (shooter:GetAttribute("Kills") or 0) + 1)
		Remotes.Feedback:FireClient(shooter, "Hit")
	end
	if not shooter and botName then shooterName = botName; shooterTeam = botTeam end
	self:fire(Remotes.Eliminated, victimName, shooterName, victimTeam, shooterTeam)
end

---------------------------------------------------------------- point + match flow
function Arena:prepPlayer(player, cf)
	local ok, err = pcall(function()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not char or not hum or hum.Health <= 0 or char:GetAttribute("Eliminated") then
			player:LoadCharacterAsync()
			char = player.Character
		end
		if not char then return end
		char:SetAttribute("Eliminated", nil)
		local hrp = char:WaitForChild("HumanoidRootPart", 5)
		char:PivotTo(cf)
		if hrp then hrp.Anchored = true end
		MarkerService.Give(player)
		GearService.Apply(player, player.Team and player.Team.Name)
	end)
	if not ok then warn("[Arena " .. self.id .. "] could not prepare " .. player.Name .. ": " .. tostring(err)) end
end

function Arena:gather()
	local list = {}
	local counts = { Blue = 0, Red = 0 }
	for _, p in self:members() do
		if p.Presence == Enum.PlayerPresence.Connected then
			counts[p.Team.Name] += 1
			table.insert(list, { player = p, team = p.Team.Name })
		end
	end
	if Config.Match.BotsFillEmptyTeam then
		for _, tn in TEAM_NAMES do
			if counts[tn] == 0 then
				for i = 1, Config.Match.BotsPerTeam do
					local stand = self.stands[tn .. i]
					local center = self.folder.Field.Grass.Position
					local cf = CFrame.lookAt(stand.Position, Vector3.new(center.X, stand.Position.Y, center.Z))
					table.insert(list, { model = BotService.Spawn(self.bots, tn, i, cf), team = tn })
				end
			end
		end
	end
	return list
end

function Arena:runPoint()
	self.pointNumber += 1
	self.buzzerWinner = nil; self.buzzerPlayer = nil
	self:set("PointNumber", self.pointNumber)
	self:set("State", "GetReady"); self:set("PointLive", false); self:set("Message", "")
	self.pointLive = false
	BotService.Clear(self.bots)
	self.participants = self:gather()
	for _, e in self.participants do
		if e.player then self.matchPlayers[e.player] = e.team end
	end
	self:fire(Remotes.ClearSplats)

	local index = { Blue = 0, Red = 0 }
	local pending = 0
	for _, e in self.participants do
		if e.player then
			index[e.team] += 1
			e.player:SetAttribute("InPoint", true)
			local cf = self:spawnCF(e.team, index[e.team])
			pending += 1
			task.spawn(function() self:prepPlayer(e.player, cf); pending -= 1 end)
		end
	end
	local t0 = os.clock()
	while pending > 0 and os.clock() - t0 < 10 do task.wait(0.1) end
	self:set("AliveBlue", self:aliveCount("Blue")); self:set("AliveRed", self:aliveCount("Red"))

	for n = Config.Match.GetReadyTime, 1, -1 do
		self:set("Countdown", n)
		task.wait(1)
	end
	self:set("Countdown", 0)
	for _, e in self.participants do
		local c = e.player and e.player.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.Anchored = false end
	end

	self:set("State", "Live"); self:set("PointLive", true)
	self.pointLive = true
	self.armed = false; self.notified = false
	if Config.Bots.Enabled then
		for _, e in self.participants do
			if e.model then
				task.spawn(BotService.Run, e.model, e.team, self.folder, function(team) return self:enemiesOf(team) end, function() return self.pointLive end)
			end
		end
	end
	self.botSince = nil
	local armAt = os.clock() + Config.Match.Buzzer.ArmDelay
	local armed = false
	while true do
		local dt = task.wait(0.1)
		self.timeLeft -= dt
		self:set("TimeLeft", math.max(0, math.ceil(self.timeLeft)))
		if Config.Match.Buzzer.Enabled and not armed and os.clock() >= armAt then armed = true; self.armed = true end
		local b, r = self:aliveCount("Blue"), self:aliveCount("Red")
		self:set("AliveBlue", b); self:set("AliveRed", r)
		if (b == 0 or r == 0) and not self.notified then self.notified = true; self:set("Message", "ELIMINATED - TOUCH THE BUZZER TO SCORE") end
		local survivor = (r == 0 and b > 0 and "Blue") or (b == 0 and r > 0 and "Red") or nil
		if survivor and self:isBotTeam(survivor) then
			self.botSince = self.botSince or os.clock()
			if os.clock() - self.botSince >= Config.Bots.BuzzerDelay then self.buzzerWinner = survivor end
		else
			self.botSince = nil
		end
		if self.buzzerWinner then break end
		if Config.Match.ScoreOnWipe and (b == 0 or r == 0) then break end
		if not Config.Match.ScoreOnWipe and b == 0 and r == 0 then break end
		if self.timeLeft <= 0 or not self:hasRealPlayers() then break end
	end
	self.pointLive = false
	self:set("PointLive", false)
	self:setPrompts(false)

	local b, r = self:aliveCount("Blue"), self:aliveCount("Red")
	local winner, reason = self.buzzerWinner, "BUZZER"
	if not winner and Config.Match.ScoreOnWipe then
		if b > 0 and r == 0 then winner, reason = "Blue", "ELIMINATION"
		elseif r > 0 and b == 0 then winner, reason = "Red", "ELIMINATION" end
	end
	if winner then
		self.scores[winner] += 1
		self:set("BlueScore", self.scores.Blue); self:set("RedScore", self.scores.Red)
		for p, team in self.matchPlayers do
			if team == winner then self.teamPoints[p] = (self.teamPoints[p] or 0) + 1 end
		end
		local who = self.buzzerPlayer and (" - " .. self.buzzerPlayer.DisplayName) or ""
		self:set("Message", winner:upper() .. " TEAM SCORES  (" .. reason .. who .. ")")
		self:set("Winner", winner)
		self:fire(Remotes.Feedback, "FeedLine", winner:upper() .. " TEAM SCORED  (" .. reason .. ")")
	else
		self:set("Message", self.timeLeft <= 0 and "TIME EXPIRED" or "POINT DRAW")
		self:set("Winner", "")
	end
	self:set("State", "PointOver")
	task.wait(Config.Match.PointEndDelay)
end

function Arena:rewardPlayers(winner)
	local R = Config.Rewards
	for player, team in self.matchPlayers do
		if player.Parent == Players then
			local won = team == winner
			local kills = player:GetAttribute("Kills") or 0
			local pts = self.teamPoints[player] or 0
			local function total(t)
				return t.Participation + (won and t.Win or t.Loss) + t.PerElimination * kills + t.PerPointWon * pts
			end
			local xp, coins = total(R.XP), total(R.Coins)
			local leveled = PlayerData.AddRewards(player, xp, coins)
			Remotes.Feedback:FireClient(player, "Rewards", xp, coins, leveled, won)
		end
	end
end

function Arena:returnToLobby()
	local list = {}
	for p in self.matchPlayers do table.insert(list, p) end
	for _, e in self.participants do if e.player then table.insert(list, e.player) end end
	for _, p in list do
		if p.Parent == Players then
			p:SetAttribute("InPoint", false); p:SetAttribute("ArenaId", nil); p:SetAttribute("PadId", nil)
			p.Team = nil
			task.spawn(function() pcall(function() p:LoadCharacterAsync() end) end)
		end
	end
	BotService.Clear(self.bots)
	self.participants = {}
	self.matchPlayers = {}
	self.teamPoints = {}
end

function Arena:runMatch()
	self.scores.Blue, self.scores.Red = 0, 0
	self.timeLeft = Config.Match.Length
	self.pointNumber = 0
	self.matchPlayers = {}
	self.teamPoints = {}
	self:set("BlueScore", 0); self:set("RedScore", 0); self:set("TimeLeft", self.timeLeft); self:set("Winner", "")
	for _, p in self:members() do p:SetAttribute("Kills", 0); p:SetAttribute("Deaths", 0) end

	repeat
		self:runPoint()
		local target = Config.Match.PointsToWin
		if target and (self.scores.Blue >= target or self.scores.Red >= target) then break end
	until self.timeLeft <= 0 or not self:hasRealPlayers()

	local winner = self.scores.Blue > self.scores.Red and "Blue" or self.scores.Red > self.scores.Blue and "Red" or nil
	self:rewardPlayers(winner)
	self:set("Winner", winner or "Draw")
	local score = self.scores.Blue .. " - " .. self.scores.Red
	self:set("Message", winner and (winner:upper() .. " TEAM WINS THE MATCH  " .. score) or ("MATCH DRAWN  " .. score))
	self:set("State", "MatchOver")
	task.wait(Config.Match.ResultsTime)
	self:returnToLobby()
end

function Arena:loop()
	while true do
		self:set("State", "Lobby"); self:set("PointLive", false); self:set("Countdown", 0)
		self:set("BlueScore", 0); self:set("RedScore", 0); self:set("TimeLeft", Config.Match.Length); self:set("Winner", "")
		self:set("Message", "Step on a pad to join")
		while #self:members() == 0 do task.wait(0.5) end
		local t = Config.Match.LobbyCountdown
		while t > 0 and #self:members() > 0 do
			self:set("Message", "Match starts in " .. t)
			task.wait(1); t -= 1
		end
		if t <= 0 and #self:members() > 0 then self:runMatch() end
	end
end

---------------------------------------------------------------- join pads (replaces any team menu)
local function padKey(pad) return pad:GetAttribute("ArenaId") .. ":" .. pad.Name end

local function insidePad(pad, pos)
	local lp = pad.CFrame:PointToObjectSpace(pos)
	return math.abs(lp.X) <= pad.Size.X / 2 and math.abs(lp.Z) <= pad.Size.Z / 2 and lp.Y > -3 and lp.Y < 8
end

local lastRefusal = {}

local function updatePads()
	local pads = CollectionService:GetTagged("JoinPad")
	local counts = {}
	for _, p in Players:GetPlayers() do
		local k = p:GetAttribute("PadId")
		if k then counts[k] = (counts[k] or 0) + 1 end
	end
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("DataLoaded") and not p:GetAttribute("InPoint") then
			local char = p.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local found
			if hrp and hum and hum.Health > 0 then
				for _, pad in pads do
					if insidePad(pad, hrp.Position) then found = pad; break end
				end
			end
			local current = p:GetAttribute("PadId")
			local foundKey = found and padKey(found)
			if foundKey ~= current then
				if current then
					counts[current] = math.max(0, (counts[current] or 1) - 1)
					p.Team = nil; p:SetAttribute("ArenaId", nil); p:SetAttribute("PadId", nil)
				end
				if found then
					local arena = arenas[found:GetAttribute("ArenaId")]
					local team = found:GetAttribute("Team")
					local refusal
					if (counts[foundKey] or 0) >= (found:GetAttribute("Capacity") or Config.Match.PadCapacity) then refusal = "This pad is full"
					elseif arena and arena:teamCount(team) >= Config.Match.MaxPerTeam then refusal = team .. " team is full" end
					if refusal then
						if lastRefusal[p] ~= foundKey then lastRefusal[p] = foundKey; notify(p, refusal) end
					elseif arena then
						lastRefusal[p] = nil
						p.Team = Teams[team]; p:SetAttribute("ArenaId", arena.id); p:SetAttribute("PadId", foundKey)
						counts[foundKey] = (counts[foundKey] or 0) + 1
						Remotes.Feedback:FireClient(p, "Joined", arena.name, team)
						for _, m in arena:members() do
							Remotes.Feedback:FireClient(m, "FeedLine", p.DisplayName:upper() .. " JOINED " .. team:upper() .. " TEAM")
						end
					end
				else
					lastRefusal[p] = nil
				end
			end
		end
	end
	for _, pad in pads do
		local gui = pad:FindFirstChild("PadGui")
		local c = gui and gui:FindFirstChild("Count")
		if c then c.Text = (counts[padKey(pad)] or 0) .. "/" .. (pad:GetAttribute("Capacity") or Config.Match.PadCapacity) end
	end
end

local function updateSigns()
	for id, arena in arenas do
		local station = hub:FindFirstChild("Station_" .. id)
		local sign = station and station:FindFirstChild("ArenaSign")
		local gui = sign and sign:FindFirstChild("SignGui")
		if gui then
			local state = arena.folder:GetAttribute("State")
			local text
			if state == "Lobby" then
				text = #arena:members() == 0 and "WAITING FOR PLAYERS" or (arena.folder:GetAttribute("Message") or "STARTING")
			elseif state == "MatchOver" then text = "MATCH OVER"
			else
				local t = arena.folder:GetAttribute("TimeLeft") or 0
				text = string.format("IN PROGRESS  %d:%02d", t // 60, t % 60)
			end
			gui.Status.Text = text
			gui.Score.Text = string.format("BLUE %d - %d RED", arena.folder:GetAttribute("BlueScore") or 0, arena.folder:GetAttribute("RedScore") or 0)
		end
	end
end

---------------------------------------------------------------- players
local function onCharacterAdded(player, char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	hum.Died:Connect(function()
		if player:GetAttribute("InPoint") then
			local arena = arenas[player:GetAttribute("ArenaId")]
			if arena and arena.pointLive then arena:eliminate(char, nil) end
		else
			task.delay(3, function()
				if player.Parent == Players and player.Character == char and not player:GetAttribute("InPoint") then
					pcall(function() player:LoadCharacterAsync() end)
				end
			end)
		end
	end)
end

local function onPlayerAdded(player)
	player:SetAttribute("Kills", 0); player:SetAttribute("Deaths", 0); player:SetAttribute("InPoint", false)
	player.CharacterAdded:Connect(function(char) onCharacterAdded(player, char) end)
	task.spawn(function()
		while player.Parent == Players and player.Presence ~= Enum.PlayerPresence.Connected do
			player:GetPropertyChangedSignal("Presence"):Wait()
		end
		if player.Parent == Players and not player.Character then
			pcall(function() player:LoadCharacterAsync() end)
		end
	end)
end

function ArenaService.Init()
	for _, n in TEAM_NAMES do ensureTeam(n) end
	MarkerService.OnEliminate = function(model, shooter, ball)
		local arena = arenas[ball.arenaId]
		if arena and arena.pointLive and (shooter == nil or shooter:GetAttribute("InPoint")) then arena:eliminate(model, shooter, ball.botName, ball.team) end
	end
	for _, folder in arenasRoot:GetChildren() do
		if folder:GetAttribute("ArenaId") then arenas[folder.Name] = Arena.new(folder) end
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, p in Players:GetPlayers() do task.spawn(onPlayerAdded, p) end
	Players.PlayerRemoving:Connect(function(p) lastRefusal[p] = nil end)

	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= 0.2 then
			acc = 0
			updatePads(); updateSigns()
		end
	end)
end

return ArenaService
