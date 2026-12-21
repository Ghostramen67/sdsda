--[[

This service allows for the cross-server communication of data, such
as Bans, PermRanks and GlobalBroadcasts. It's been re-designed in 2025
to scale for over 150,000 concurrent servers to now support HD Admin
within Roblox's top games.

This incorporates all three cross-server-communication tools,
DataStores, MessagingService & MemoryStores, where:
	- The first is used for persistence and source of truth
	- Second for notifying other servers of changes (so that polling
	  can be avoided)
	- and Third for the temporary hosting and sharing of these changes
	  in data due to its larger size limits (i.e. 64kb per key vs 1kb
	  for MessagingService). 

This system users minimal resources and has a negligable impact on
the budgets (DataStores, MemoryStores, etc) within your experience.

Credit to @yHasteeD and @do_small for their feedback and help developing
and testing this system.

]]



-- CONFIG
local DATA_NAME = "HDAdminSystemData"
local CATEGORIES = {"Banland", "PermRanks", "Broadcast"}
local SEND_COOLDOWN = 10 -- How often can changes be published globally per category from this server
local PARTITIONS = 5
local HASH_EXPIRY = 55



-- LOCAL
local module = {}
local main = _G.HDAdminMain
local pendingChanges = {}
local loadedCallbacks = {}
local dataHasLoaded = false
local Signal = main:GetModule("Signal")
local dataLoadedSignal = Signal.new()



-- LOCAL FUNCTIONS
local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()
local function checkServerPlayers()
	for player, pdata in pairs(main.pd) do
		main:GetModule("PlayerHandler"):UpdatePermRecord(player)
	end
end
local function retryIndefinitely(callback)
	-- This retries until successful with expoenential backoff
	local retryWaitTime = 3
	while true do
		local success, result = pcall(callback)
		if success or isStudio then
			return result
		end
		task.wait(retryWaitTime)
		retryWaitTime *= 2
	end
end
local function getRecords(data)
	local records = data.Records
	if not records then
		records = {}
		data.Records = records
	end
	return records
end
local function findUserIdInRecord(data, userId)
	local records = getRecords(data)
	local pos = main:GetModule("cf"):FindUserIdInRecord(records, userId)
	return pos, records
end
local function writeChanges(data, changes)
	if typeof(data) ~= "table" or typeof(changes) ~= "table" then
		return
	end
	for _, change in changes do
		local action, key, value = change[1], change[2], change[3]
		local valueIsTable = typeof(value) == "table"
		if action == "insert" and valueIsTable then
			local records = getRecords(data)
			table.insert(records, value)
		elseif action == "modify" and valueIsTable then
			local pos, records = findUserIdInRecord(data, key)
			local record = pos and records[pos]
			if record then
				for k,v in pairs(value) do
					record[k] = v
				end
			end
		elseif action == "remove" then
			local pos, records = findUserIdInRecord(data, key)
			if pos then
				table.remove(records, pos)
			end
		elseif action == "update" then
			data[key] = value
		end
	end
end
local function actOnChanges(category)
	local data = main.sd[category]
	if typeof(data) ~= "table" then
		return
	end
	local timeNow = os.time()
	if category == "Broadcast" then
		local broadcastTime = data.BroadcastTime
		if broadcastTime > timeNow - 30 then
			main.signals.GlobalAnnouncement:FireAllClients(data.BroadcastData)
		end
	end
	--
end
local function updateData(category)
	local data = main.sd[category]
	if typeof(data) ~= "table" then
		return
	end
	checkServerPlayers()
	local records = data.Records
	if not records then
		return
	end
	for i, record in pairs(records) do
		local userId = record.UserId
		if userId then
			task.defer(function()
				record.Name = main:GetModule("cf"):GetName(userId)
			end)
		end
	end
end



-- MEMORY STORE HANDLER
local MemoryStoreService = game:GetService("MemoryStoreService")
local _, hashMap = pcall(function()
	return MemoryStoreService:GetHashMap(DATA_NAME)
end)



-- MESSAGING SERVICE HANDLER
local MessagingService = game:GetService("MessagingService")
local actionUIDsFromThisServer = {}
local function messageReceived(message)
	local information = typeof(message) == "table" and message.Data
	if typeof(information) ~= "table" then
		return
	end
	local category = information[1]
	local actionUID = information[2]
	if not actionUIDsFromThisServer[actionUID] then
		-- Retrieve partition if not the sending server
		local ourPartition = math.random(1, PARTITIONS)
		local ourFinalUID = actionUID..ourPartition
		local changes = retryIndefinitely(function()
			return hashMap:GetAsync(ourFinalUID)
		end)
		writeChanges(main.sd[category], changes)
	end
	actOnChanges(category)
	updateData(category)
end
task.defer(function()
	retryIndefinitely(function()
		return MessagingService:SubscribeAsync(DATA_NAME, messageReceived)
	end)
end)



-- HTTPSERVICE CHARTS HANDLER
task.defer(function()
	local URL = "https://charts.nanoblox.com/advertise"
	local TOKEN = "9wBvsg7pM7nt" -- This is to limit web scrapers
	local CHARTS_KEY = "AlreadyPromptedCharts"
	local CHARTS_EXPIRY = 86400
	local Players = game:GetService("Players")
	local function notifyOwner(wasSuccess)
		local hasFoundOwner = false
		local function findOwner()
			for _, player in Players:GetPlayers() do
				local hd = main:GetModule("API")
				local plrRankId = hd:GetRank(player)
				if plrRankId and plrRankId >= 5 and not hasFoundOwner then
					hasFoundOwner = true
					local pdata = main.pd[player]
					local function fireClient()
						main.signals.ChartsHttpNotice:FireClient(player, wasSuccess)
					end
					if wasSuccess == false then
						fireClient()
					elseif pdata and not pdata.AddedToChartsNotice then
						main:GetModule("PlayerData"):ChangeStat(player, "AddedToChartsNotice", true)
						fireClient()
					end
					return player
				end
			end
		end
		task.delay(5, findOwner)
		task.delay(30, findOwner)
	end
	local hasPrompted = retryIndefinitely(function()
		return hashMap:GetAsync(CHARTS_KEY)
	end)
	if hasPrompted then
		return
	end
	local HttpService = game:GetService("HttpService")
	local body = HttpService:JSONEncode({experience_id = game.GameId})
	local success, result = pcall(function()
		return HttpService:PostAsync(
			URL,
			body,
			Enum.HttpContentType.ApplicationJson,
			false,
			{["Authorization"] = TOKEN}
		)
	end)
	if not success then
		local stringResult = tostring(result)
		if main.settings.ChartsNotice ~= false and stringResult:match("Http requests are not enabled") then
			notifyOwner(false)
		end
		return
	end
	retryIndefinitely(function()
		return hashMap:SetAsync(CHARTS_KEY, true, CHARTS_EXPIRY)
	end)
	notifyOwner(true)
end)



-- DATASTORE HANDLER
local dataVersion = main.settings.SystemDataStoreVersion or "V1.0"
local _, systemDataStore = pcall(function()
	return main.dataStoreService:GetDataStore(DATA_NAME..dataVersion)
end)
local function dataTemplate(key)
	if key == "Banland" or key == "PermRanks" then
		return{
			Records = {};
		}
	elseif key == "Broadcast" then
		return{
			BroadcastData = {};
			BroadcastTime = 0;
		}
	end
end
local systemsLoaded = 0
for i, category in CATEGORIES do

	-- Set initial templates
	local ourData = dataTemplate(category)
	main.sd[category] = ourData

	task.defer(function()

		-- Load systemData only ever once
		-- Repeat with exponential backoff until success or isStudio
		local retryWaitTime = 3
		local loadedData = retryIndefinitely(function()
			return systemDataStore:GetAsync(category)
		end)

		-- Merge template with loadedData
		if typeof(loadedData) == "table" then
			for k, v in loadedData do
				if typeof(v) == "table" then
					local existingTable = ourData[k]
					if not existingTable then
						existingTable = {}
						ourData[k] = existingTable
					end
					for k2, v2 in v do
						existingTable[k2] = v2
					end
				else
					ourData[k] = v
				end
			end
		end

		-- Update data (such as the Names of users)
		updateData(category)

		systemsLoaded += 1
		if systemsLoaded == #CATEGORIES then
			dataHasLoaded = true
			dataLoadedSignal:Fire()
		end

	end)
end



-- PUBLIC FUNCTIONS
function module:_ProcessPending(category)

	-- We defer by a small amount in case a bulk change is made
	-- (such as multiple users being banned together)
	local changes = pendingChanges[category]
	task.delay(0.1, function()
		pendingChanges[category] = {}

		-- Update records into datastore from this server so that
		-- there is always a source of truth
		retryIndefinitely(function()
			return systemDataStore:UpdateAsync(category, function(data)
				writeChanges(data, changes)
				return data
			end)
		end)

		-- Generate a UID which will represent these changes
		local actionUID = main:GetModule("cf"):GenerateUID()

		-- Now set these changes to our hash map for every partition
		-- We partition to prevent hitting global request limits for a
		-- single key within games that have over 150,000 servers
		retryIndefinitely(function()
			for i = 1, PARTITIONS do
				hashMap:SetAsync(actionUID..i, changes, HASH_EXPIRY)
			end
		end)

		-- Now we use messagingService to inform all other servers
		-- of the changes that are available to grab
		actionUIDsFromThisServer[actionUID] = true
		retryIndefinitely(function()
			return MessagingService:PublishAsync(DATA_NAME, {category, actionUID})
		end)
		task.delay(HASH_EXPIRY, function()
			actionUIDsFromThisServer[actionUID] = nil
		end)

		-- Repeat again after SEND_COOLDOWN if new items are pending
		if #pendingChanges[category] == 0 then
			pendingChanges[category] = nil
			return
		end
		task.wait(SEND_COOLDOWN)
		module:_ProcessPending(category)

	end)
end

function module:_AddToPending(category, action, key, record)
	local pendingCollection = pendingChanges[category]
	local change = {action, key, record}
	writeChanges(main.sd[category], {change})
	if not pendingCollection then
		pendingCollection = {}
		pendingChanges[category] = pendingCollection
		module:_ProcessPending(category)
	end
	table.insert(pendingCollection, change)
end

function module:UpdateStat(category, key, value)
	module:_AddToPending(category, "update", key, value)
end

function module:InsertRecord(category, userId, record)
	module:_AddToPending(category, "insert", userId, record)
end

function module:ModifyRecord(category, userId, record)
	module:_AddToPending(category, "modify", userId, record)
end

function module:RemoveRecord(category, userId)
	module:_AddToPending(category, "remove", userId, nil)
end

function module:CheckSeverPlayers()
	checkServerPlayers()
end

function module:GetRecord(category, userId)
	local data = main.sd[category]
	if not data then
		return nil
	end
	local pos, records = findUserIdInRecord(data, userId)
	local record = pos and records[pos]
	if not record then
		return nil
	end
	return record
end

function module:OnLoaded(callback)
	if dataHasLoaded then
		task.spawn(callback)
	else
		dataLoadedSignal:Once(function()
			task.defer(callback)
		end)
	end
end



return module