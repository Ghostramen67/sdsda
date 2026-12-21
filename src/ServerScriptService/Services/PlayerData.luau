--[[ Coins, XP, level, unlocks and equipped loadout. Persistent via DataStore (fails safe when API access is off).
     Also builds the leaderstats the moment a player joins, and flags DataLoaded for the client loading screen. ]]
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local PlayerData = {}
local profiles = {}
local canSave = {}
local store
pcall(function() store = DataStoreService:GetDataStore("PaintballProfile_v2") end)

local function defaultProfile()
	return {
		Coins = 0, XP = 0,
		Markers = { Basic = true }, Skins = { Default = true }, Paintballs = { Standard = true }, Masks = { Standard = true },
		EquippedMarker = "Basic", EquippedSkin = "Default", EquippedPaintball = "Standard", EquippedMask = "Standard",
	}
end

local function reconcile(profile, saved)
	if type(saved) ~= "table" then return profile end
	if type(saved.Coins) == "number" then profile.Coins = math.max(0, math.floor(saved.Coins)) end
	if type(saved.XP) == "number" then profile.XP = math.max(0, math.floor(saved.XP)) end
	for key, catalog in { Markers = Config.Markers, Skins = Config.Skins, Paintballs = Config.Paintballs, Masks = Config.Masks } do
		if type(saved[key]) == "table" then
			for id, v in saved[key] do if catalog[id] and v == true then profile[key][id] = true end end
		end
	end
	if profile.Markers[saved.EquippedMarker] then profile.EquippedMarker = saved.EquippedMarker end
	if profile.Skins[saved.EquippedSkin] then profile.EquippedSkin = saved.EquippedSkin end
	if profile.Paintballs[saved.EquippedPaintball] then profile.EquippedPaintball = saved.EquippedPaintball end
	if profile.Masks[saved.EquippedMask] then profile.EquippedMask = saved.EquippedMask end
	return profile
end

local function levelFromXP(xp)
	local level, remaining = 1, xp
	local need = Config.Levels.XPForLevel(level)
	while level < Config.Levels.MaxLevel and remaining >= need do
		remaining -= need; level += 1; need = Config.Levels.XPForLevel(level)
	end
	return level, remaining, need
end

local function publish(player)
	local p = profiles[player]
	if not p then return end
	local level, inLevel, need = levelFromXP(p.XP)
	player:SetAttribute("Coins", p.Coins); player:SetAttribute("XP", p.XP)
	player:SetAttribute("Level", level); player:SetAttribute("XPInLevel", inLevel); player:SetAttribute("XPNeeded", need)
end

local function createLeaderstats(player)
	if player:FindFirstChild("leaderstats") then return end
	local folder = Instance.new("Folder"); folder.Name = "leaderstats"
	for _, name in { "Level", "Coins", "Kills" } do
		local v = Instance.new("IntValue"); v.Name = name; v.Value = name == "Level" and 1 or 0; v.Parent = folder
		local function sync() v.Value = player:GetAttribute(name) or v.Value end
		player:GetAttributeChangedSignal(name):Connect(sync)
	end
	folder.Parent = player
end

function PlayerData.Load(player)
	createLeaderstats(player)
	local profile = defaultProfile()
	local safe = false
	if store then
		local ok, result = pcall(function() return store:GetAsync(tostring(player.UserId)) end)
		if ok then
			profile = reconcile(profile, result); safe = true
		else
			warn("[PlayerData] load failed (progress will not be saved this session): " .. tostring(result))
		end
	end
	if player.Parent ~= Players then return end
	profiles[player] = profile
	canSave[player] = safe
	publish(player)
	player:SetAttribute("DataLoaded", true)
end

function PlayerData.Save(player)
	local p = profiles[player]
	if not (p and store and canSave[player]) then return end
	local ok, err = pcall(function() store:SetAsync(tostring(player.UserId), p) end)
	if not ok then warn("[PlayerData] save failed: " .. tostring(err)) end
end

function PlayerData.Get(player) return profiles[player] end

function PlayerData.Snapshot(player)
	local t0 = os.clock()
	while not profiles[player] and player.Parent == Players and os.clock() - t0 < 8 do task.wait(0.2) end
	local p = profiles[player]
	if not p then return nil end
	return {
		Coins = p.Coins, XP = p.XP, Markers = p.Markers, Skins = p.Skins, Paintballs = p.Paintballs, Masks = p.Masks,
		EquippedMarker = p.EquippedMarker, EquippedSkin = p.EquippedSkin, EquippedPaintball = p.EquippedPaintball, EquippedMask = p.EquippedMask,
	}
end

--[[ Central reward function. Returns true if the player gained a level. ]]
function PlayerData.AddRewards(player, xp, coins)
	local p = profiles[player]
	if not p then return false end
	local before = levelFromXP(p.XP)
	p.XP += math.max(0, math.floor(xp or 0))
	p.Coins += math.max(0, math.floor(coins or 0))
	publish(player)
	task.spawn(PlayerData.Save, player)
	return levelFromXP(p.XP) > before
end

local catalogs = {
	Marker = { Config.Markers, "Markers", "EquippedMarker" },
	Skin = { Config.Skins, "Skins", "EquippedSkin" },
	Paintball = { Config.Paintballs, "Paintballs", "EquippedPaintball" },
	Mask = { Config.Masks, "Masks", "EquippedMask" },
}

local function purchase(player, kind, id)
	local p = profiles[player]
	local c = type(kind) == "string" and catalogs[kind]
	if not p or not c or type(id) ~= "string" then return false, "Invalid request" end
	local item = c[1][id]
	if not item then return false, "Unknown item" end
	if p[c[2]][id] then return false, "Already unlocked" end
	if p.Coins < item.Price then return false, "Not enough coins" end
	p.Coins -= item.Price
	p[c[2]][id] = true
	publish(player)
	task.spawn(PlayerData.Save, player)
	return true, item.Name .. " unlocked"
end

local function equip(player, kind, id)
	local p = profiles[player]
	local c = type(kind) == "string" and catalogs[kind]
	if not p or not c or type(id) ~= "string" then return false, "Invalid request" end
	if not c[1][id] or not p[c[2]][id] then return false, "Locked" end
	p[c[3]] = id
	task.spawn(PlayerData.Save, player)
	return true, "Equipped"
end

function PlayerData.Init()
	local function onAdded(player)
		createLeaderstats(player)
		task.spawn(PlayerData.Load, player)
	end
	Players.PlayerAdded:Connect(onAdded)
	for _, player in Players:GetPlayers() do onAdded(player) end
	Players.PlayerRemoving:Connect(function(player)
		PlayerData.Save(player)
		profiles[player] = nil; canSave[player] = nil
	end)
	game:BindToClose(function()
		for _, player in Players:GetPlayers() do PlayerData.Save(player) end
	end)
	Remotes.GetProfile.OnServerInvoke = function(player) return PlayerData.Snapshot(player) end
	Remotes.Purchase.OnServerInvoke = function(player, kind, id)
		local ok, msg = purchase(player, kind, id)
		return ok, msg, PlayerData.Snapshot(player)
	end
	Remotes.Equip.OnServerInvoke = function(player, kind, id)
		local ok, msg = equip(player, kind, id)
		return ok, msg, PlayerData.Snapshot(player)
	end
end

return PlayerData
