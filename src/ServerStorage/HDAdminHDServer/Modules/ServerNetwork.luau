local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain



-- << LOCAL VARIABLES >>
local broadcastData = {}
local pollData = {}
local alertData = {}
local pollCount = 0
local topics = {
	DisplayPollResultsToServer = "DisplayPollResultsToServer";
	BeginPoll = "BeginPoll";
	GetAmountOfServers = "GetAmountOfServers";
	GlobalAlert = "GlobalAlert";
	GlobalCommands = "GlobalCommands"
}



-- << REMOTE LIMITS / SANITY CHECKS >>
local remoteRefreshRate = 5
local remoteLimits = {
	["RemoteFunction"] = 20;
	["RemoteEvent"] = 10;
}
local sanityChecks = {}

local function checkRemoteLimit(player, remote)
	local remoteType = remote.ClassName
	local remoteLimit = remoteLimits[remoteType]
	if not sanityChecks[player] then
		sanityChecks[player] = {}
	end
	local requests = sanityChecks[player][remote]
	if not requests then
		requests = 1
		sanityChecks[player][remote] = requests
	else
		sanityChecks[player][remote] = requests + 1
	end
	if requests > remoteLimit then
		main:GetModule("cf"):FormatAndFireError(player, "RequestsLimit")
		if remoteType == "RemoteFunction" then
			wait(1)
		end
		return false
	end
	return true
end

coroutine.wrap(function()
	while true do
		wait(remoteRefreshRate)
		sanityChecks = {}
	end
end)()



-- << REMOTE HANDLER>>
for _, object in pairs(main.signals:GetChildren()) do
	
	--Remove functions
	if object:IsA("RemoteFunction") then
		local rfunction = object
		function rfunction.OnServerInvoke(player,args,...)
			local pdata = main.pd[player]
			if pdata then
				
				--Sanity Checks
				local withinLimit = checkRemoteLimit(player, object)
				local cf = main:GetModule("cf")

				---------------------------------------------
				if rfunction.Name == "RetrieveData" then
					
					if not main.initialized then
						main.signals.Initialized.Event:Wait()
					end
					if not pdata or not pdata.SetupData then
						local waited = 0
						repeat
							wait(0.1)
							waited += 0.1
							pdata = main.pd[player]
						until (pdata and pdata.SetupData) or not player.Parent or waited >= 30
					end
					if not pdata or not pdata.SetupData then
						return
					end
					local permissions = main.permissions
					local specificUsersRank = main.settings.RankRequiredToViewRankType.specificusers or 5
					if pdata.Rank < specificUsersRank then
						permissions = {}
						for key, value in pairs(main.permissions) do
							if key ~= "specificUsers" then
								permissions[key] = value
							end
						end
					end
					local dataToReturn = {
						["pdata"] = pdata;
						permissions = permissions;
						commandInfo = main.commandInfo;
						commandRanks = main.commandRanks;
						infoOnAllCommands = main.infoOnAllCommands;
						["settings"] = {
							Ranks = main.settings.Ranks;
							UniversalPrefix = main.settings.UniversalPrefix;
							ChatPrefix = main.settings.ChatPrefix;
							Colors = main.settings.Colors;
							AppThemes = main.settings.AppThemes;
							Cmdbar = main.settings.Cmdbar;
							Cmdbar2 = main.settings.Cmdbar2;
							ViewBanland = main.settings.ViewBanland;
							DisableAllNotices = main.settings.DisableAllNotices;
							RankRequiredToViewPage = main.settings.RankRequiredToViewPage;
							ShowOnlyUsableAndBuyableCommands = main.settings.ShowOnlyUsableAndBuyableCommands;
							OnlyShowUsableCommands = main.settings.OnlyShowUsableCommands;
							CommandLimits = main.settings.CommandLimits;
							RankRequiredToViewIcon = main.settings.RankRequiredToViewIcon;
							RankRequiredToViewDashboardIcon = main.settings.RankRequiredToViewDashboardIcon;
							RankRequiredToViewCommandsIcon = main.settings.RankRequiredToViewCommandsIcon;
							AppFont = main.settings.AppFont;
							};
						morphNames = main.morphNames;
						toolNames = main.toolNames;
						ownerName = main.ownerName;
						ownerId = main.ownerId;
						gameName = main.gameName;
						hdAdminGroup = main.hdAdminGroup;
						};
					return dataToReturn
				
				
				---------------------------------------------	
				elseif rfunction.Name == "RequestCommand" or rfunction.Name == "RequestCommandSilent" then
					if typeof(args) ~= "string" then
						args = ""
					end
					args = string.sub(args, 1, 420) -- We don't people flooding items like titles with over 20,000 characters for example
					local requestUID = "UID-"..math.random(1, 99999)
					player:SetAttribute("LastCommandUID", requestUID)
					task.delay(0.2, function()
						if player:GetAttribute("LastCommandUID") == requestUID then
							player:SetAttribute("LastCommandUID", nil)
						end
					end)
					local success, isUndoing, ignoreBubblePrompt, override = main:GetModule("Parser"):ParseMessage(player, args, "Modification", ...)
					local char = player.Character
					if rfunction.Name == "RequestCommandSilent" then
						ignoreBubblePrompt = true
					end
					if success and char and not isUndoing and not ignoreBubblePrompt then
						task.defer(function()
							local newArgs = override
							if typeof(override) ~= "string" then
								newArgs = main:GetModule("cf"):FilterBroadcast(args, player)
							end
							main.signals.ForceBubbleChat:FireClient(player, {player, newArgs})
						end)
					end
					return success
				
				
				---------------------------------------------
				elseif rfunction.Name == "RequestCommandModification" then
					if typeof(args) == "string" then
						args = string.sub(args, 1, 420) -- We don't people flooding items like titles with over 20,000 characters for example
					end
					local success = main:GetModule("Parser"):ParseMessage(player, args, false, ...)
					return success

				
				elseif rfunction.Name == "RetrieveGamepasses" then
					local gamepassesByRank
					for i = 1, 30 do 
						gamepassesByRank = main.permissions.gamepassesByRank
						if gamepassesByRank then
							break
						end
						task.wait(1)
					end
					return gamepassesByRank

				---------------------------------------------
				elseif rfunction.Name == "RetrieveOfferStartTime" then
					local pdata = main.pd[player]
					if not pdata then
						return nil
					end
					local offerStartTime = pdata.OfferStartTime
					if not offerStartTime and args then
						local timeNow = os.time()
						offerStartTime = timeNow
						main:GetModule("PlayerData"):ChangeStat(player, "OfferStartTime", offerStartTime)
					end
					return offerStartTime

				---------------------------------------------	
				elseif rfunction.Name == "ChangeSetting" then
					local settingName = args[1]
					local settingValue = main.settings[settingName]
					local newValue = args[2]
					if main:GetModule("cf"):FindValue(main.validSettings, settingName) then
						local VerifyUtil = main:GetModule("VerifyUtil")
						if not VerifyUtil.isDataStoreSafe(newValue) then
							return "Value is not permitted in Data Store"
						elseif not VerifyUtil.isWithinMaxSize(newValue, 16) then
							return "Value is too large!"
						elseif settingName == "Prefix" then
							if #newValue ~= 1 then
								return "Prefix can only be 1 character!"
							--elseif newValue == main.settings.UniversalPrefix then
								--return "Cannot set to the UniversalPrefix!"
							--elseif newValue == main.settings.ChatPrefix then
								--return "Cannot set to the ChatPrefix!"
							end
						elseif string.sub(settingName, -7) == "SoundId" and not main:GetModule("cf"):CheckIfValidSound(newValue) then
							return "Invalid sound!"
						elseif tonumber(settingValue) and not tonumber(newValue) then
							return "Invalid number!"
						end
						main:GetModule("PlayerData"):ChangeStat(player, settingName, newValue)
						return "Success" 
					end
				
				
				---------------------------------------------	
				elseif rfunction.Name == "RestoreDefaultSettings" then
					local success = "Success"
					for i,v in pairs(main.validSettings) do
						local originalSetting = main.settings[v]
						if originalSetting ~= nil then
							main:GetModule("PlayerData"):ChangeStat(player, v, originalSetting)
						else
							success = "Error"
						end
					end
					return success
					
					
				---------------------------------------------
				elseif rfunction.Name == "RetrieveServerRanks" then
					local serverRankInfo = {}
					for i, plr in pairs(main.players:GetChildren()) do
						local pdata = main.pd[plr]
						if pdata and pdata.Rank > 0 then
							local rankType = main.rankTypes[main:GetModule("cf"):GetRankType(plr)]
							table.insert(serverRankInfo, {Player = plr, RankId = pdata.Rank, RankType = rankType})
						end
					end
					return serverRankInfo
					
				
				---------------------------------------------
				elseif rfunction.Name == "RetrieveBanland" then
					local banlandInfo = {{},{}}
					local pdata = main.pd[player]
					if pdata and pdata.Rank >= main.settings.ViewBanland then
						local allServerBans = {}
						local allServerBanRecordsToMerge = {main.sd.Banland.Records, main.settingsBanRecords}
						for _, records in pairs(allServerBanRecordsToMerge) do
							for i, record in pairs(records) do
								table.insert(allServerBans, record)
							end
						end
						local toScan = {main.serverBans, allServerBans}
						local timeNow = os.time()
						local usersAdded = {}
						for section, records in pairs(toScan) do
							for i, record in pairs(records) do
								local banTime = record.BanTime
								if (not tonumber(banTime) or timeNow < (banTime-30)) and not usersAdded[record.UserId] then
									usersAdded[record.UserId] = true
									table.insert(banlandInfo[section], record)
								end
							end
						end
					end
					return banlandInfo 
					
				
				---------------------------------------------
				elseif rfunction.Name == "RetrieveRanksInfo" then
					
					local permRanksInfo = {}
					local ranks = {}
					local permissions = {}
					local pdata = main.pd[player]
					if pdata and main.sd.PermRanks  then
						
						--PermRanksInfo
						if pdata.Rank >= (main.settings.RankRequiredToViewRankType.specificusers or 5) then
							permRanksInfo = main.sd.PermRanks.Records
						end
						
						--Ranks
						for i,v in pairs(main.settings.Ranks) do
							local rankId = v[1]
							if pdata.Rank >= (main.settings.RankRequiredToViewRank[rankId] or 0) then
								table.insert(ranks, v)
							end
						end
						
						--Permissions
						for pName, pDetails in pairs(main.permissions) do
							pName = string.lower(pName)
							local pRank = main.settings.RankRequiredToViewRankType[pName]
							if pdata.Rank >= (pRank or 0) then
								permissions[pName] = pDetails
							end
						end
						
					end
					
					return {
						["PermRanks"] = permRanksInfo;
						["Ranks"] = ranks;
						["Permissions"] = permissions;
					} 
					
				
				---------------------------------------------
				elseif rfunction.Name == "ReplyToPrivateMessage" then
					-- Private messages are one way now. Roblox only allows two way messages
					-- through TextChatService, so this remote does nothing
					return nil
				
				
				
				---------------------------------------------
				elseif rfunction.Name == "RemovePermRank" then
					if pdata.Rank >= main.settings.RankRequiredToViewRankType.specificusers and pdata.Rank >= main.commandRanks.permrank then
						local userId = tonumber(args[1])
						local userName = args[2]
						if not userId then
							return
						end
						local record = main.sd.PermRanks.Records[main:GetModule("cf"):FindUserIdInRecord(main.sd.PermRanks.Records, userId)]
						-- The caller has to outrank the record
						if record and pdata.Rank < 5 and pdata.Rank <= (tonumber(record.Rank) or 0) then
							record = nil
						end
						if record then
							record.RemoveRank = true
							main:GetModule("SystemData"):ModifyRecord("PermRanks", userId, record)
							main:GetModule("cf"):FormatAndFireNotice(player, "RemovePermRank", userName)
						end
					end
				
				
				---------------------------------------------
				elseif rfunction.Name == "RetrieveAlertData" then
					if not withinLimit then
						return
					end
					if pdata.Rank >= main.commandRanks.globalalert then
						if not cf:CanUserChat(player) then
							cf:FormatAndFireError(player, "SenderCannotChat")
							return
						end
						if cf:RefuseIfTextLimited(player, "Message", false) then
							return
						end
						local data = {
							["Title"] = main:GetModule("cf"):FilterBroadcast(args.Title or "", player),
							["Message"] = main:GetModule("cf"):FilterBroadcast(args.Message or "", player),
							["CallerDetails"] = {
								player.Name,
								player.DisplayName,
								player.UserId,
								main:GetModule("cf"):GetRankName(pdata.Rank),
							},
							["Server"] = args.Server,
							["PlayerArg"] = args.PlayerArg
							}
						alertData[player] = data
						return data
					end
				
				
				---------------------------------------------
				elseif rfunction.Name == "ExecuteAlert" then
					if not withinLimit then
						return
					end
					local data = alertData[player]
					if data then
						local successMessage = "Alert successful!"
						local server = data.Server
						local requiredRank = if server == "All" then main.commandRanks.globalalert else main.commandRanks.alert
						if pdata.Rank < (requiredRank or 4) then
							return false, "Rank too low"
						end
						if server == "All" and game.VIPServerOwnerId ~= 0 and main.blacklistedVipServerCommands["globalalert"] then
							cf:FormatAndFireError(player, "ParserInvalidVipServer", "globalAlert")
							return false, "Not in private servers"
						end
						if not cf:CanUserChat(player) then
							cf:FormatAndFireError(player, "SenderCannotChat")
							return false, "Cannot chat"
						end
						if cf:RefuseIfTextLimited(player, "Message", true) then
							return false, "Text limit"
						end
						-- Cleared before anything goes out so one Retrieve sends once
						alertData[player] = nil
						
						-- << GLOBAL VOTE >>
						if server == "All" then
							successMessage = "Global "..successMessage
							local success, warning = pcall(function()
								return main.messagingService:PublishAsync(topics.GlobalAlert, data)
							end)
							if not success then
								return false, warning
							end
						
						
						-- << SERVER VOTE >>
						else
							local targetPlayers = main:GetModule("Qualifiers"):ParseQualifier(data.PlayerArg, player)
							for plr,_ in pairs(targetPlayers) do
								main.signals.CreateAlert:FireClient(plr, {data.Title, data.Message, data.CallerDetails})
							end
							
							
						end
						main.signals.Notice:FireClient(player, {main.hdAdminCoreName, successMessage})
						return true
					end
					main:GetModule("cf"):FormatAndFireError(player, "AlertFail")
					return false, "Alert failed"
				
				---------------------------------------------
				elseif rfunction.Name == "RetrievePollData" then
					if not withinLimit then
						return
					end
					if pdata.Rank >= main.commandRanks.vote then
						if not cf:CanUserChat(player) then
							cf:FormatAndFireError(player, "SenderCannotChat")
							return
						end
						if cf:RefuseIfTextLimited(player, "Message", false) then
							return
						end
						pollCount = pollCount + 1
						--local server = (type(args.Server) == "boolean" and args.Server) or true
						local voteTime = tonumber(args.VoteTime)
						if not voteTime then
							voteTime = 20
						elseif voteTime > 60 then
							voteTime = 60
						elseif voteTime < 1 then
							voteTime = 1
						end
						local question = main:GetModule("cf"):FilterBroadcast(args.Question or "", player)
						local answers = {}
						for i, answer in pairs(args.Answers) do
							if i > 10 then
								break
							end
							table.insert(answers, main:GetModule("cf"):FilterBroadcast(answer or "", player))
						end
						if #answers < 1 then
							return "Must have at least 1 answer!"
						end
						local senderId = player.UserId
						local senderName = player.Name
						local data = {
							["VoteTime"] = voteTime,
							["Question"] = question,
							["Answers"] = answers,
							["Server"] = args.Server,
							["ShowResultsTo"] = args.ShowResultsTo,
							["PlayerArg"] = args.PlayerArg,
							["SenderName"] = player.Name,
							["PollId"] = pollCount
							}
						pollData[player] = data
						return data
					end
				
				
				---------------------------------------------
				elseif rfunction.Name == "ExecutePoll" then
					if not withinLimit then
						return
					end
					local data = pollData[player]
					if data then
						local successMessage = "Poll successful! The results will appear shortly."
						local server = data.Server
						if server == "All" and game.VIPServerOwnerId ~= 0 and main.blacklistedVipServerCommands["globalvote"] then
							cf:FormatAndFireError(player, "ParserInvalidVipServer", "globalVote")
							return false, "Not in private servers"
						end
						if not cf:CanUserChat(player) then
							cf:FormatAndFireError(player, "SenderCannotChat")
							return false, "Cannot chat"
						end
						
						-- << GLOBAL VOTE >>
						if server == "All" then
							if pdata.Rank >= main.commandRanks.globalvote then
								if cf:RefuseIfTextLimited(player, "Message", true) then
									return false, "Text limit"
								end
								pollData[player] = nil
								successMessage = "Global "..successMessage

								--Setup topic and SubscribeAsync
								local scores = {}
								for i = 1, #data.Answers+1 do
									table.insert(scores, 0)
								end
								-- The job id keeps two servers' polls apart, a bare counter collided
								local uniquePollTopic = "Poll"..game.JobId..data.PollId
								data.UniquePollTopic = uniquePollTopic
								local serversResponded = 0
								local success, subFunc = pcall(function()
									return main.messagingService:SubscribeAsync(uniquePollTopic, function(message)
										local serverScores = message.Data
										if typeof(serverScores) ~= "table" or #serverScores ~= #scores then
											return
										end
										for i,v in pairs(serverScores) do
											if typeof(v) == "number" and scores[i] then
												scores[i] = scores[i] + v
											end
										end
										serversResponded = serversResponded + 1
									end)
								end)
								if not success then
									return false, subFunc
								end
								
								--Begin polls for all servers
								local success, warning = pcall(function()
									return main.messagingService:PublishAsync(topics.BeginPoll, data)
								end)
								if not success then
									return false, warning
								end
								
								task.defer(function()
									local totalServers = main:GetModule("cf"):GetAmountOfServers()
									for i = 1, data.VoteTime+2 do
										task.wait(1)
										if serversResponded >= totalServers then
											break
										end
									end
									subFunc:Disconnect()
									
									--Calculate results
									local highestScore = 0
									for i,v in pairs(scores) do
										if v > highestScore then
											highestScore = v
										end
									end
									data.Results = {}
									for i = 1, #data.Answers+1 do
										local answer = data.Answers[i]
										local answerVotes = scores[i]
										table.insert(data.Results, {
												Answer = answer or "Did Not Vote";
												Votes = answerVotes;
												Percentage = answerVotes/highestScore;
											}
										)
									end
									
									--Display results
									if data.ShowResultsTo == "You" then
										main:GetModule("cf"):DisplayPollResults(player, data)
									else
										local success, warning = pcall(function()
											main.messagingService:PublishAsync(topics.DisplayPollResultsToServer, data)
										end)
										if not success then
											return false, warning
										end
									end
								end)
								
								return true
								
							end
						
						
						-- << SERVER VOTE >>
						elseif pdata.Rank >= main.commandRanks.vote then
							if cf:RefuseIfTextLimited(player, "Message", true) then
								return false, "Text limit"
							end
							pollData[player] = nil
							spawn(function()
								--Get participants
								local targetPlayers = main:GetModule("Qualifiers"):ParseQualifier(data.PlayerArg, player)
								local participants = {}
								for plr,_ in pairs(targetPlayers) do
									table.insert(participants, plr)
								end
								
								--Setup poll and retrieve data
								local newData = main:GetModule("cf"):BeginPoll(data, participants)
								
								--Display results
								local showResultsToTable = participants
								if data.ShowResultsTo == "You" then
									showResultsToTable = {player}
								end
								for i, plr in pairs(showResultsToTable) do
									main:GetModule("cf"):DisplayPollResults(plr, data)
								end
							end)
							
							
						else
							return false
						end
						pollData[player] = nil
						main.signals.Notice:FireClient(player, {main.hdAdminCoreName, successMessage})
						return true
					end
					main:GetModule("cf"):FormatAndFireError(player, "PollFail")
					
				---------------------------------------------
				elseif rfunction.Name == "RetrieveBroadcastData" then
					if not withinLimit then
						return
					end
					if pdata.Rank >= main.commandRanks.globalannouncement then
						if not cf:CanUserChat(player) then
							cf:FormatAndFireError(player, "SenderCannotChat")
							return
						end
						if cf:RefuseIfTextLimited(player, "Message", false) then
							return
						end
						local title = args.Title
						local displayFrom = args.DisplayFrom
						local color = args.Color
						local message = args.Message
						if title ~= "Global Announcement" then
							title = main:GetModule("cf"):FilterBroadcast(title, player)
						end
						if type(displayFrom) ~= "boolean" then
							displayFrom = true
						end
						color = main:GetModule("cf"):GetColorFromString(color:match("%a+"))
						if not color then
							color = Color3.fromRGB(255,255,255)
						end
						color = {color.r, color.g, color.b}
						message = main:GetModule("cf"):FilterBroadcast(message, player)
						local senderId = player.UserId
						local senderName = player.Name
						local data = {
							["Title"] = title,
							["DisplayFrom"] = displayFrom,
							["Color"] = color,
							["Message"] = message,
							["SenderId"] = player.UserId,
							["SenderName"] = player.Name
							}
						broadcastData[player] = data
						return data
					end --RetrievePollData
				
				
				---------------------------------------------
				elseif rfunction.Name == "ExecuteBroadcast" then
					if not withinLimit then
						return
					end
					if pdata.Rank >= main.commandRanks.globalannouncement then
						local data = broadcastData[player]
						if data then
							if game.VIPServerOwnerId ~= 0 and main.blacklistedVipServerCommands["globalannouncement"] then
								cf:FormatAndFireError(player, "ParserInvalidVipServer", "globalAnnouncement")
								return false, "Not in private servers"
							end
							if not cf:CanUserChat(player) then
								cf:FormatAndFireError(player, "SenderCannotChat")
								return false, "Cannot chat"
							end
							if cf:RefuseIfTextLimited(player, "Message", true) then
								return false, "Text limit"
							end
							broadcastData[player] = nil
							main:GetModule("SystemData"):UpdateStat("Broadcast", "BroadcastData", data)
							main:GetModule("SystemData"):UpdateStat("Broadcast", "BroadcastTime", os.time())
							main:GetModule("SystemData"):UpdateStat("Broadcast", "BroadcastId", math.random(1,10000000))
							main:GetModule("cf"):FormatAndFireNotice(player, "BroadcastSuccessful")
							broadcastData[player] = nil
							return true
						end
					end
					main:GetModule("cf"):FormatAndFireNotice(player, "BroadcastFailed")
					return false, "Broadcast failed"
					
				---------------------------------------------
				elseif rfunction.Name == "GetPing" then
					return args
					
				---------------------------------------------
				elseif rfunction.Name == "GetEmotes" then
					local emotes = main:GetModule("cf"):GetEmotes(player)
					return emotes

				---------------------------------------------
				elseif rfunction.Name == "GetAnimationId" then
					local emoteId = args
					if typeof(emoteId) ~= "number" and typeof(emoteId) ~= "string" then
						return
					end
					local isValid = main:GetModule("cf"):IsValidUGC(emoteId, player)
					if not isValid then
						return
					end
					local animId = main:GetModule("cf"):GetAnimationId(emoteId)
					return animId
					
				---------------------------------------------
				elseif rfunction.Name == "FavoriteUGC" then
					local LIMIT = 50
					if typeof(args) ~= "table" then
						return false, "Invalid"
					end
					local assetId = tonumber(args[1])
					local shouldFavorite = if args[2] == true then true else false
					local shouldUpdate = if args[3] == true then true else false
					local isValid = main:GetModule("cf"):IsValidUGC(assetId, player)
					if not isValid then
						return false, "Invalid Avatar AssetId"
					end
					local favoritedUGC = pdata.FavoritedUGC or {}
					local count = 0
					for _, _ in favoritedUGC do
						count += 1
					end
					local stringId = tostring(assetId)
					if shouldFavorite and count >= LIMIT then
						return false, `Can only favorite max {LIMIT} items - remove some then retry.`
					end
					local assetName
					local function getNameFromPlrEmotes(plr)
						local emotes = main:GetModule("cf"):GetEmotes(plr)
						for _, emote in emotes do
							local emoteId = emote.id
							if emoteId == assetId then
								local emoteName = emote.name
								assetName = emoteName
								return true
							end
						end
						return false
					end
					if not getNameFromPlrEmotes(player) then
						local Players = game:GetService("Players")
						for _, plr in Players:GetPlayers() do
							if plr ~= player and getNameFromPlrEmotes(plr) then
								break
							end
						end
					end
					if not assetName then
						return false, "Unable to find name for asset"
					end
					if not shouldUpdate then
						return true
					end
					local record = {addedTime = os.time(), name = assetName}
					if shouldFavorite then
						favoritedUGC[stringId] = record
					else
						record = nil
						favoritedUGC[stringId] = nil
					end
					main:GetModule("PlayerData"):ChangeStat(player, "FavoritedUGC", favoritedUGC)
					return true, record

				---------------------------------------------
				
				end
			end
		end
			
		
		
		
		
		
		
		
		
		
		
		
		
	--Remote events
	elseif object:IsA("RemoteEvent") then
		local revent = object
		revent.OnServerEvent:Connect(function(player, value, args)
			local pdata = main.pd[player]
			if pdata and checkRemoteLimit(player, object) then
				---------------------------------------------
				if revent.Name == "ReplicateEffect" then
					local commandName = value
					local command = typeof(commandName) == "string" and main.commands[string.lower(commandName)]
					-- Only the laser eyes shape is relayed
					local character = player.Character
					local isLaserShape = typeof(args) == "table" and #args == 2
						and typeof(args[1]) == "CFrame" and typeof(args[2]) == "CFrame"
						and character ~= nil and character:FindFirstChild("HDLaserTarget", true) ~= nil
					if command and command.ReplicationEffect and isLaserShape then
						for i, plr in pairs(main.players:GetChildren()) do
							local plrHead = main:GetModule("cf"):GetHead(plr)
							if plr ~= player and plrHead and player:DistanceFromCharacter(plrHead.Position) <= 100 then
								main.signals.ReplicationEffectClientCommand:FireClient(plr, {commandName, player, args})
							end
						end
					end
				
				
				---------------------------------------------
				elseif revent.Name == "UpdateSavedVersion" then
					local VERSION = main:GetModule("VERSION")
					local latestVersion = VERSION.getLatestVersion()
					local plrVersion = pdata.LastCheckedVersion
					if plrVersion ~= latestVersion then
						main:GetModule("PlayerData"):ChangeStat(player, "LastCheckedVersion", latestVersion)
					end


				---------------------------------------------
				elseif revent.Name == "PurchaseAccessory" then
					local isValid = main:GetModule("cf"):IsValidUGC(value, player)
					if not isValid then
						return
					end
					local success, warning = pcall(function()
						return main.marketplaceService:PromptBulkPurchase(player, {{Type = Enum.MarketplaceProductType.AvatarAsset, Id = tostring(value)}}, {})
					end)
					

				---------------------------------------------
				elseif revent.Name == "JoinGroup" then
					-- Minimal validation, as only a temporary value to overcome
					-- Roblox's 60 second InGroup cache. No important
					-- verification is handled via this
					if not player:GetAttribute("HDJoinedGroup") then
						player:SetAttribute("HDJoinedGroup", true)
					end

					---------------------------------------------
				elseif revent.Name == "BulkPurchaseFinished" then
					local accessoryId = tonumber(value)
					local lastCheck = player:GetAttribute("HDCheckActive")
					if lastCheck then
						return
					end
					if not accessoryId or (accessoryId ~= main.accessories.Booster and accessoryId ~= main.accessories.Booster2) then
						return
					end
					player:SetAttribute("HDCheckActive", true)
					task.delay(3, function()
						player:SetAttribute("HDCheckActive", nil)
					end)
					task.spawn(function()
						for _ = 1, 5 do
							local success, owns = pcall(function()
								return main.marketplaceService:PlayerOwnsAsset(player, accessoryId)
							end)
							if success and owns then
								if player.Parent and main.pd[player] then
									main:GetModule("cf"):CheckAndRankToBooster(player, main.pd[player], accessoryId)
								end
								return
							end
							task.wait(1)
						end
					end)


					---------------------------------------------
				end
			end
		end)
	end
	
end



-- << MESSAGING SERVICE >>
spawn(function()
	--testSub:Disconnect()
	for _, topicName in pairs(topics) do
		main.messagingService:SubscribeAsync(topicName, function(message)
			local data = message.Data
			
			if topicName == "BeginPoll" then
				local newData, scores = main:GetModule("cf"):BeginPoll(data)
				main.messagingService:PublishAsync(data.UniquePollTopic, scores)
				
			elseif topicName == "DisplayPollResultsToServer" then
				for i, plr in pairs(main.players:GetChildren()) do
					main:GetModule("cf"):DisplayPollResults(plr, data)
				end	
			
			elseif topicName == "GetAmountOfServers" then
				local topicName = data
				main.messagingService:PublishAsync(topicName)
			
			elseif topicName == "GlobalAlert" then
				for i,plr in pairs(main.players:GetChildren()) do
					main.signals.CreateAlert:FireClient(plr, {data.Title, data.Message, data.CallerDetails})
				end
			
			elseif topicName == "GlobalCommands" then
				local data = message.Data
				-------------------------------------------
				if data.Name == "globalPlace" then
					local placeId = data.PlaceId
					local placeName = data.PlaceName
					for i, plr in pairs(main.players:GetChildren()) do
						local notice = {
							"Global Teleport",
							"Click to teleport to "..placeName.." ["..placeId.."]",
							{"Teleport", placeId},
						}
						main.signals.Notice:FireClient(plr, notice)
					end
				end
				
				
				-------------------------------------------
				if data.Name == "globalForcePlace" then
					local placeId = data.PlaceId
					local placeName = data.PlaceName
					for i, plr in pairs(main.players:GetChildren()) do
						main.teleportService:Teleport(placeId, plr)
					end
				end
				
				
				-------------------------------------------
			end--]]
		end)
	end
end)



return module