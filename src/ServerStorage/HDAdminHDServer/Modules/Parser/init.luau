local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain
local settings = main.settings



-- << VARIABLES >>
local commandDebounce = main.settings.CommandDebounce
main.functionsInLoop = {}
main.commandsExecuted = {}
main.commandsExecutedDivider = 10
main.groupCommandLimit = {}

-- Setup loop
coroutine.wrap(function()
	while true do
		wait(60/main.commandsExecutedDivider)
		main.commandsExecuted = {}
	end
end)()



-- << LOCAL FUNCTIONS >>
local function checkPrefix(character, pdata)
	local incorrectPrefixes = {
		[":"] = true;
	}
	if main.infoOnAllCommands.Prefixes[character] or character == pdata.Prefix or (settings.WarnIncorrectPrefix and incorrectPrefixes[character]) then --Included the last argument as new players confuse ; with :
		return true
	else
		return false
	end
end



-- << FUNCTIONS >>
function module:ParseMessage(speaker, originalMessage, directlyFromChat, extraDetails)
	local success = false
	local isUndoing = false
	local waitForPreFunction = false
	local ignoreBubblePrompt = false
	local override = nil
	local message = string.gsub(string.lower(originalMessage), "%c", "")
	
	--Silent commands ignore as they are registered under ChatCommand listener
	if string.sub(message,1,3) == "/e " then
		return
	end
	
	--Check if first character is a valid prefix
	local speakerData = main.pd[speaker]
	if not speakerData then
		return
	end
	if not checkPrefix(string.sub(message,1,1), speakerData) then
		main.signals.PlayerChattedIgnoreCommands:Fire(speaker, originalMessage)
		
	else
		
		--Convert message into batches
		local batches = {}
		local batchStarts = {1}
		local batchKeyLength = #settings.BatchKey
		if batchKeyLength < 1 then
			batchKeyLength = 1
		end
		for i = 1, #message do
			local character = string.sub(message,i,i)
			if i > 2 and checkPrefix(character, speakerData) then
				local batchCharacter = string.sub(message, i-1-batchKeyLength, i-2)
				if settings.BatchKey == "" or batchCharacter then
					table.insert(batchStarts, i)
				end
			end
		end
		for i, bStart in pairs(batchStarts) do
			local bEnd = batchStarts[i+1]
			if bEnd then
				if settings.BatchKey == "" then
					bEnd = bEnd - 2
				else
					bEnd = bEnd - 3 - #settings.BatchKey
				end
			else
				bEnd = #message
			end
			local batch = string.sub(message, bStart, bEnd)
			table.insert(batches, batch)
		end
		
		--Check and execute each batch
		for batchPos, msg in pairs(batches) do
			wait()
			
			--Split message into commandName and arguments
			local args = {}
			msg:gsub('([^'..settings.SplitKey..']+)',function(c) args[#args+1] = string.lower(c) end);
			local firstArg = args[1] or ""
			local commandPrefix, commandName = string.sub(firstArg,1,1), string.sub(firstArg,2)
			table.remove(args,1)
			
			-- If the firstArg (e.g. "/helicopter") matches an override, then
			-- replace the commandName with the overrides original commandName
			-- Only replace with the override if an exact command doesn't exist 
			-- *and* if the primaryPrefix is not the same as the overridePrefix
			local overrides = main.infoOnAllCommands["Override"] or {}
			local realCommandName = overrides[firstArg]
			if realCommandName then
				local stringFirstArg = tostring(firstArg)
				local overridePrefix = stringFirstArg:sub(1, 1)
				local overrideName = stringFirstArg:sub(2):lower()
				local commandAlreadyExists = main.commands[overrideName] or main.infoOnAllCommands["Aliases"][overrideName]
				local speakerRank = tonumber(speakerData.Rank) or 0
				local blockOverride = commandAlreadyExists and speakerData.Prefix == overridePrefix and speakerRank > 0
				if not blockOverride then
					commandName = realCommandName
				end
			end
			
			--Loop commands
			local loops = 1
			local finalArg = tonumber(args[#args])
			if string.sub(commandName,1,4) == "loop" then
				commandName = string.sub(commandName,5)
				if finalArg then
					loops = finalArg
				end
				if loops > 100 or not finalArg then
					loops = 100
				end
			end
			
			-- Check if alias and convert to commandName
			local originalAlias
			local originalAliasOrCommandName = commandName
			local commandNameFromUndoAlias = main.infoOnAllCommands["UndoAliases"][commandName]
			local commandNameFromAlias = commandNameFromUndoAlias or main.infoOnAllCommands["Aliases"][commandName]
			if commandNameFromAlias then
				originalAlias = commandName
				commandName = string.lower(commandNameFromAlias)
			end
			
			--Check if UnFunction
			local unFunction = false
			if commandNameFromUndoAlias then
				unFunction = true
				isUndoing = true
				loops = 1
			elseif string.sub(commandName,1,2) == "un" then
				local unCommandName = string.sub(commandName,3)
				local unCommandNameFromAlias = main.infoOnAllCommands["Aliases"][unCommandName]
				if unCommandNameFromAlias then
					originalAlias = unCommandName
					unCommandName = string.lower(unCommandNameFromAlias)
				end
				local unCommand = main.commands[unCommandName]
				if unCommand and (type(unCommand.UnFunction) == "function" or unCommand.ClientCommand or unCommand.ClientCommandToActivate) then
					unFunction = true
					isUndoing = true
					commandName = unCommandName
					loops = 1
				end
			end
			
			local errorNotice
			local forceKeepErrorNotice
			local command = main.commands[commandName]
			if not command then
				if main:GetModule("cf"):CheckRankExists(commandName) then
					errorNotice = main:GetModule("cf"):FormatNotice("ParserInvalidCommandRank", commandName, settings.Prefix, commandName)
				elseif #commandName > 3 then
					errorNotice = main:GetModule("cf"):FormatNotice("ParserInvalidCommandNormal", commandName)
				end
			else
				if not command.Loopable and loops > 1 then
					loops = 1
				end
				
				--Setup debounces
				local commandDebounceName = commandName
				if command.OriginalName then
					commandDebounceName = command.OriginalName
				end
				if main.functionsInLoop[commandDebounceName] == nil then
					main.functionsInLoop[commandDebounceName] = {}
				end
				
				--Check if using right prefix for the command
				local tryPrefix = speakerData.Prefix
				local tryName = commandName
				if command.Prefixes[1] == main.settings.UniversalPrefix then
					tryPrefix = main.settings.UniversalPrefix
				elseif command.Prefixes[1] == main.settings.ChatPrefix then
					tryPrefix = main.settings.ChatPrefix
				end
				
				-- Group limits
				local blockGroupMessage = false
				local limitGroupPerMinute = command.LimitGroupPerMinute
				local groups = command.Groups or {}
				if limitGroupPerMinute then
					local groupLimits = main.groupCommandLimit[speaker]
					if not groupLimits then
						groupLimits = {}
						main.groupCommandLimit[speaker] = groupLimits
					end
					for _, groupName in pairs(groups) do
						local executionsInfo = groupLimits[groupName]
						local timeNow = os.time()
						local expireTime = executionsInfo and executionsInfo[2]
						if expireTime and timeNow >= expireTime then
							executionsInfo = nil
						end
						if not executionsInfo then
							expireTime = timeNow+30
							executionsInfo = {0, expireTime}
						end
						local executions = executionsInfo[1]
						if executions >= math.ceil(limitGroupPerMinute/2) then
							local waitTime = expireTime - timeNow
							blockGroupMessage = `Wait {waitTime} seconds to use this command again.`
						end
						executions += 1
						executionsInfo[1] = executions
						groupLimits[groupName] = executionsInfo
					end
				end
				
				-- Ignore chat prompt
				if command.IgnoreBubblePrompt then
					ignoreBubblePrompt = true
				end
				
				-- Return override in chat prompt
				local commandOverride = command.Override
				if typeof(commandOverride) == "string" then
					override = commandOverride
				end
				
				if commandPrefix ~= speakerData.Prefix and commandPrefix ~= main.settings.UniversalPrefix and commandPrefix ~= main.settings.ChatPrefix then
					if originalAlias then
						tryName = originalAlias
					end
					errorNotice = main:GetModule("cf"):FormatNotice("ParserInvalidPrefix", tryPrefix, tryName)
				
				--Check if VIPServer and using permRank
				elseif game.VIPServerOwnerId ~= 0 and main.blacklistedVipServerCommands[string.lower(command.Name)] then
					errorNotice = main:GetModule("cf"):FormatNotice("ParserInvalidVipServer", command.Name)
						
				--Check if Booster command and Speaker has Booster OR rank >= 4
				elseif command.IsBooster and (not speakerData.Booster) and not isUndoing then-- or (--[[commandPrefix ~= main.settings.UniversalPrefix and --]]speakerData.Rank < 4)) then
					errorNotice = nil --main:GetModule("cf"):FormatNotice("ParserInvalidBooster")
					main:GetModule("PlayerData"):ChangeStat(speaker, "BoosterStatusStamp", os.time())
					main.signals.ShowPage:FireClient(speaker, {"Boost", "Buy"})
						
				--Check if Loop command and Speaker has permission to use
				elseif loops > 1 and speakerData.Rank < settings.LoopCommands then
					errorNotice = main:GetModule("cf"):FormatNotice("ParserInvalidLoop")
				
				--Check if speaker has permission to use command
				elseif not command.IsBooster and speakerData.Rank < command.Rank then
					local stringRank = tostring(command.Rank)
					local gamepassesByRank = main.permissions.gamepassesByRank or {}
					local details = gamepassesByRank[stringRank]
					local firstDetail
					if details then
						for _, detail in pairs(details) do
							firstDetail = detail
							break
						end
					end
					if firstDetail then
						local passName = firstDetail.Name
						local passId = firstDetail.GamepassId
						errorNotice = main:GetModule("cf"):FormatNotice("ParserBuyRank", passName)
						forceKeepErrorNotice = true
						task.defer(function()
							main.modules.cf:PromptGamepass(speaker, passId)
						end)
					else
						errorNotice = main:GetModule("cf"):FormatNotice("ParserInvalidRank", commandName)
					end
				
				--Check for command block
				elseif not unFunction and main.commandBlocks[speaker] then
					errorNotice = main:GetModule("cf"):FormatNotice("ParserCommandBlock")
				
				--Command limit
				elseif main.commandsExecuted[speaker] and main.commandsExecuted[speaker] >= main.settings.CommandLimitPerMinute/main.commandsExecutedDivider and speakerData.Rank < main.settings.IgnoreCommandLimitPerMinute then
					errorNotice = main:GetModule("cf"):FormatNotice("CommandLimitPerMinute")
					main.signals.Error:FireClient(speaker, errorNotice)
					return
						
				-- Group Command Limit
				elseif blockGroupMessage then
					errorNotice = {
						main.hdAdminCoreName,
						blockGroupMessage,
					};
					main.signals.Error:FireClient(speaker, errorNotice)
					return
						
				-- Blocked by game owner
				elseif command.DisabledByOwner then
					errorNotice = main:GetModule("cf"):FormatNotice("DisabledByOwner")
					main.signals.Error:FireClient(speaker, errorNotice)
					return
					
				else
					
					local executedSignal = main:GetModule("API").commandExecuted
					local displayCommandName = commandName
					if isUndoing then
						displayCommandName = "un"..displayCommandName
					end
					executedSignal:Fire(speaker, displayCommandName, args)
					main.commandsExecuted[speaker] = main.commandsExecuted[speaker] or 0
					main.commandsExecuted[speaker] = main.commandsExecuted[speaker] + 1
								
					--Record in logs
					coroutine.wrap(function()
						local messageToRecord = commandName--msg
						if loops > 1 then
							messageToRecord = "loop"..messageToRecord
						end
						if unFunction then
							messageToRecord = "un"..messageToRecord
						end
						messageToRecord = tryPrefix..messageToRecord
						-- Only the command name is kept. Typed words can never go in a log
						if #msg > #messageToRecord then
							messageToRecord = messageToRecord.." …"
						end
						table.insert(main.logs.command, {speakerName = speaker.Name, timeAdded = os.time(), message = messageToRecord})
					end)()
					
					--Process arguments (e.g. rank, color, text, etc)
					local commandArgs = command.Args
					local originalArgs = args
					local forceExit
					originalAlias = originalAlias or commandName
					args, forceExit = main:GetModule("Arguments"):Process(commandArgs, args, commandPrefix, command.Name, speaker, speakerData, originalMessage, originalAlias, batches, batchPos, command, originalAliasOrCommandName)
					if forceExit then
						return
					end

					-- Roblox limits text one player shows to others to one a minute
					local textClass = not unFunction and main:GetModule("cf"):GetTextClass(command)
					if textClass and not textClass.AtRunTime then
						local shouldConsume = not textClass.PeekOnly
						if textClass.ReasonArg then
							local reason = args[textClass.ReasonArg]
							local trimmed = typeof(reason) == "string" and reason:match("^%s*(.-)%s*$") or ""
							if trimmed == "" then
								shouldConsume = false
								textClass = nil
							end
						end
						if textClass and main:GetModule("cf"):RefuseIfTextLimited(speaker, textClass.Surface, shouldConsume) then
							return
						end
					end
					
					-- Fire speakers client to undo UI based executions
					if unFunction then
						local realCommandName = command.Name
						main.signals.UndoCommand:FireClient(speaker, {realCommandName, groups})
					end
					
					--Decide how to execute the command (and on which plrs if applicable)
					if commandArgs[1] == "player" and (commandName ~= "directban" or not unFunction) then
						local targetPlayers = main:GetModule("Qualifiers"):GetTargetPlayers(speaker, args, originalArgs, commandPrefix, command.Prefixes, commandName)
						
						if command.Teleport then
							
							local individual
							if commandName == "bring" then
								individual = speaker
							else
								individual = main:GetModule("Qualifiers"):GetTargetPlayers(speaker, {args[1]}, originalArgs, commandPrefix, command.Prefixes, commandName, true)
							end
							local targetPlayersTable = {}
							for plr, _ in pairs(targetPlayers) do
								if plr ~= individual then
									table.insert(targetPlayersTable, plr)
								end
							end
							command.Function(speaker, {targetPlayersTable, individual})
							success = true
							
						else
							local plrChangeInfo = {
								Ranked = {};
								Unranked = {};
							}
							local totalPlrs = 0
							for plr, _ in pairs(targetPlayers) do
								totalPlrs = totalPlrs + 1
							end
							local plrsRemaining = 0
							
							for plr, _ in pairs(targetPlayers) do
								
								--Check Rig
								local humanoid = main:GetModule("cf"):GetHumanoid(plr)
								local rr = command.RequiresRig
								if humanoid and rr and humanoid.RigType ~= rr then
									local rrName = "R15"
									if rr == Enum.HumanoidRigType.R6 then
										rrName = "R6"
									end
									errorNotice = main:GetModule("cf"):FormatNotice("ParserInvalidRigType", plr.Name, rrName)
									
								--Check if punished
								elseif command.BlockWhenPunished and main:GetModule("cf"):IsPunished(plr) then
									errorNotice = main:GetModule("cf"):FormatNotice("ParserPlrPunished", plr.Name)
								
								else
									local plrData = main.pd[plr]
									
									-- Check for RankLock. If so, is plr's rank greater than speaker's?
									if not command.RankLock or (plrData and speakerData.Rank > plrData.Rank) then
										
										--Only the run command if not already running (and commandDebounce enabled)
										if not commandDebounce or not main.functionsInLoop[commandDebounceName][plr] then
											
											--Add in 'plr' argument to args
											local plrArgs = {plr}
											for i,v in pairs(args) do
												table.insert(plrArgs, v)
											end
											
											success = true
											if command.PreFunction and not isUndoing then
												waitForPreFunction = true
											end
											task.defer(function()
												main.functionsInLoop[commandDebounceName][plr] = 0
												plrsRemaining = plrsRemaining + 1
												for i = 1, loops do
													------------------------------------
													local other = {FromClient = not directlyFromChat, ExtraDetails = extraDetails, UnFunction = unFunction}
													local returnInfo = main:GetModule("cf"):ExecuteCommand(speaker, plrArgs, command, other)
													--success = true
													------------------------------------
													if returnInfo == "Ranked" or returnInfo == "Unranked" then
														table.insert(plrChangeInfo[returnInfo], plr)
													end
													if returnInfo == "Aborted" then
														success = false
													end
													if command.PreFunction then
														waitForPreFunction = false
													end
													wait(0.1)
													local humanoid = main:GetModule("cf"):GetHumanoid(plr)
													if humanoid and humanoid.Health < 1 then					
														plr.CharacterAdded:Wait()
														wait(0.1)
													end
													if plr == nil or not main.functionsInLoop[commandDebounceName][plr] then
														break
													end
												end
												plrsRemaining = plrsRemaining - 1
												main.functionsInLoop[commandDebounceName][plr] = nil
											end)
										end
										
									elseif totalPlrs <= 1 then
										if commandName == "directban" then
											commandName = "ban"
										end
										main:GetModule("cf"):FormatAndFireError(speaker, "ParserPlayerRankBlocked", commandName, plr.Name)
										
									end
								end
							end
							spawn(function()
								repeat wait(0.1) until plrsRemaining == 0
								if #plrChangeInfo.Ranked > 0 then
									local targetRankName = main:GetModule("cf"):GetRankName(args[1])
									local amount = "1 person"
									if #plrChangeInfo.Ranked > 1 then
										amount = #plrChangeInfo.Ranked.." people"
									end
									local notice = main:GetModule("cf"):FormatNotice("ParserSpeakerRank", command.Name, amount, targetRankName)
									main.signals.Notice:FireClient(speaker, notice)
								end	
								if #plrChangeInfo.Unranked > 0 then
									local amount = "1 person."
									if #plrChangeInfo.Unranked > 1 then
										amount = #plrChangeInfo.Unranked.." people."
									end
									local notice = main:GetModule("cf"):FormatNotice("ParserSpeakerUnrank", amount)
								end
								--main.playersRanked[speaker] = nil
								--main.playersUnranked[speaker] = nil
							end)
						end
						
					elseif not main.functionsInLoop[commandDebounceName][speaker] or unFunction then
						main.functionsInLoop[commandDebounceName][speaker] = true
						-------------------------------
						local other = {FromClient = not directlyFromChat, ExtraDetails = extraDetails, UnFunction = unFunction}
						local returnInfo = main:GetModule("cf"):ExecuteCommand(speaker, args, command, other)
						success = true
						-------------------------------
						main.functionsInLoop[commandDebounceName][speaker] = nil
						
					end
				
				end
				
			end
			
			--Speaker error message
			local hideCoreNoticesIfBelowRank = main.settings.HideWarningsIfBelowRank
			local hideNoticeRank = tonumber(hideCoreNoticesIfBelowRank) or 0
			local hideCoreNotices = speakerData.Rank < hideNoticeRank
			if errorNotice and (not hideCoreNotices or forceKeepErrorNotice) then
				main.signals.Error:FireClient(speaker, errorNotice)
			end
			
		end
	
	end
	for i = 1, 100 do
		if not waitForPreFunction then
			break
		end
		task.wait(0.04)
	end
	return success, isUndoing, ignoreBubblePrompt, override
end









return module