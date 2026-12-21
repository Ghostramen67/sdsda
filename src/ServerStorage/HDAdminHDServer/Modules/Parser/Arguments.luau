local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain
local settings = main.settings



-- << VARIABLES >>
local memberships = {
	nbc = Enum.MembershipType.None;
	bc = Enum.MembershipType.BuildersClub;
	tbc = Enum.MembershipType.TurboBuildersClub;
	obc = Enum.MembershipType.OutrageousBuildersClub;
	};

local materials = main.materials



-- << FUNCTIONS >>
function module:Process(commandArgsReal, args, commandPrefix, commandName, speaker, speakerData, originalMessage, originalAlias, batches, batchPos, command, originalAliasOrCommandName)
	local argsToReturn = {}
	local commandArgs = {}
	local UP = false
	local forceExit = false
	if commandPrefix == main.settings.UniversalPrefix or commandPrefix == main.settings.ChatPrefix then
		--UP = true
	end
	for i,v in pairs(commandArgsReal) do
		if i ~= 1 or v ~= "player" or not UP then
			table.insert(commandArgs, v)
		end
	end
	for i,v in pairs(commandArgs) do
		local argToProcess = args[i]
		
		if v == "rank" then
			local finalRankId = 6 -- Any rank higher than 5 will not be given
			if argToProcess ~= nil then
				for _, rankDetails in pairs(main.settings.Ranks) do
					local rankId = rankDetails[1]
					local rankName = rankDetails[2]
					if string.lower(rankName) == argToProcess then
						finalRankId = rankId
						break
					end
				end
				if finalRankId == 6 then
					for _, rankDetails in pairs(main.settings.Ranks) do
						local rankId = rankDetails[1]
						local rankName = rankDetails[2]
						if string.sub(string.lower(rankName),1,#argToProcess) == argToProcess then
							finalRankId = rankId
							break
						end
					end
				end
			end
			argToProcess = finalRankId
			
		elseif v == "colour" or v == "color" or v == "color3" or v == "colorinput" then
			local finalColor
			if argToProcess ~= nil then
				local rgb = {}
				argToProcess:gsub("([^,]+)",function(c) table.insert(rgb, tonumber(c)) end);
				if #rgb == 3 then
					finalColor = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
				else
					finalColor = main:GetModule("cf"):GetColorFromString(argToProcess)
				end
			end
			if not finalColor then
				if v == "colorinput" then
					finalColor = nil
				else
					if commandName == "laserEyes" then
						finalColor = speakerData.LaserColor
					else
						finalColor = Color3.fromRGB(255,255,255)
					end
				end
			end
			argToProcess = finalColor
			
		elseif v == "number" or v == "audioid" or v == "placeid" or v == "assetid" or v == "bundleid" or v == "gamepassid" or v == "integer" or v == "studs" or v == "speed" or v == "intensity" or v == "fogendnumber" or v == "fogstartnumber" or v == "number2" or v == "number3" or v == "number4" then
			local NUMBER_LIMIT = 10000
			local NUMBER_MIN = -1000
			local originalArg = tonumber(argToProcess)
			if originalArg ~= originalArg then -- This mean's its NaN
				originalArg = 1
			end
			local defaultValue = 0
			if v == "number2" then
				defaultValue = 0.5
			elseif v == "number3" then
				defaultValue = 10
			elseif v == "number4" then
				defaultValue = 25
			elseif v == "fogendnumber" then
				defaultValue = 100
			elseif v == "fogstartnumber" then
				defaultValue = 0
			end
			argToProcess = originalArg or defaultValue
			local key = (command.IsAnimation and "animations") or commandName
			local limitDetails = main.settings.CommandLimits[key]
			if limitDetails then
				local limit = limitDetails.Limit
				local minimum = limitDetails.Minimum
				local ingoreRank = limitDetails.IgnoreLimit
				if limitDetails.SilentlyChange then
					if not originalArg then
						argToProcess = 1
					end
					if limit and minimum then
						argToProcess = math.clamp(argToProcess, minimum, limit)
					end
				elseif argToProcess > limit and speakerData.Rank < ingoreRank then
					local rankName = main:GetModule("cf"):GetRankName(ingoreRank)
					main:GetModule("cf"):FormatAndFireError(speaker, "CommandLimit", v, limit, rankName)
					forceExit = true
				end
			end
			if v ~= "audioid" and v ~= "gamepassid" and v ~= "placeid" and v ~= "assetid" and v ~= "bundleid" then
				if argToProcess > NUMBER_LIMIT then
					argToProcess = NUMBER_LIMIT
				elseif argToProcess < NUMBER_MIN then
					argToProcess = NUMBER_MIN
				end
			end
			
		elseif v == "animspeed" then
			argToProcess = tonumber(argToProcess) or 1
			if argToProcess > 2 then
				argToProcess = 2
			elseif argToProcess <= 0.5 then
				argToProcess = 0.5
			end
			
		elseif v == "boolean" then
			argToProcess = ((argToProcess == "on" or argToProcess == "true") and true) or false
			
		elseif v == "value" then
			local number = tonumber(argToProcess)
			if number then
				argToProcess = number
			end
		
		elseif v == "stat" or v == "statname" then
			local finalStatName = ""
			local leaderstats = speaker:FindFirstChild("leaderstats")
			if leaderstats then
				for _,stat in pairs(leaderstats:GetChildren()) do
					local statName = string.lower(stat.Name)
					if string.sub(statName, 1, #argToProcess) == argToProcess then
						finalStatName = stat.Name
						break
					end
				end
			end
			argToProcess = finalStatName
			
		elseif v == "scale" or v == "scale2" or v == "scale3" then
			argToProcess = tonumber(argToProcess)
			if not argToProcess then
				if v == "scale2" then
					argToProcess = 3
				elseif v == "scale3" then
					argToProcess = 1.5
				else
					argToProcess = 1
				end
			end
			local scaleLimit = main.settings.ScaleLimit
			local ignoreRank = main.settings.IgnoreScaleLimit
			if argToProcess > scaleLimit and speakerData.Rank < ignoreRank then
				local rankName = main:GetModule("cf"):GetRankName(ignoreRank)
				main:GetModule("cf"):FormatAndFireError(speaker, "ScaleLimit", scaleLimit, rankName)
				forceExit = true
			elseif argToProcess > 50 then
				argToProcess = 100
			end
			--
			
		elseif v == "degrees" or v == "degree" or v == "rotation" then
			argToProcess = tonumber(argToProcess) or 180
		
		elseif v == "team" then
			local selectedTeam
			for _,team in pairs(main.teams:GetChildren()) do
				local teamName = string.lower(team.Name)
				if argToProcess == nil or string.sub(teamName, 1, #argToProcess) == argToProcess then
					selectedTeam = team
					break
				end
			end
			argToProcess = selectedTeam
		
		elseif v == "teamcolor" then
			local teamColor
			for _,team in pairs(main.teams:GetChildren()) do
				local teamName = string.lower(team.Name)
				if string.sub(teamName, 1, #argToProcess) == argToProcess then
					teamColor = team.TeamColor
					break
				end
			end
			argToProcess = teamColor
		
		elseif v == "word" then
			argToProcess = argToProcess
			
		elseif v == "text" or v == "singletext" or v == "string" or v == "reason" or v == "question" or v == "teamname" or v == "code" or v == "emotename" or v == "emotenameorid" then
			local searchStartIndex = #originalAliasOrCommandName + 1
			local ourArgIndex = table.find(commandArgsReal, v)
			if ourArgIndex and ourArgIndex > 0 then
				for i = 1, ourArgIndex do
					if i >= ourArgIndex then
						break
					end
					local ourArg = args[i]
					if ourArg and typeof(ourArg) == "string" then
						searchStartIndex += #ourArg + #settings.SplitKey
					end
				end
			end
			local minStartPos = argToProcess and string.lower(originalMessage):find(argToProcess, searchStartIndex)
			if minStartPos then
				local newOriginalMessage = string.sub(originalMessage, minStartPos)
				local startPos, endPos = string.lower(newOriginalMessage):find(argToProcess, 1, true)
				local message = string.sub(newOriginalMessage, startPos)
				if batchPos ~= #batches then
					local removeFrom = batchPos+1
					for i,v in pairs(batches) do
						if i >= removeFrom then
							table.remove(batches,removeFrom)
						end
					end
				end
				argToProcess = string.sub(argToProcess, 1, 420) -- We don't people flooding items like titles with over 20,000 characters for example
				message = string.sub(message, 1, 420)
				if v == "singletext" or v == "emotename" or v == "emotenameorid" then
					local originalMessage = message
					message = originalMessage:match("^(.+)%s")
					if not message then
						message = originalMessage
					end
				end
				if v == "code" or v == "emotename" or v == "emotenameorid" or v == "teamname" or message:match("^%s*$") then
					-- Codes, emote names and team names are matched, never shown, so they skip the checks
					argToProcess = message
				elseif not main:GetModule("cf"):CanUserChat(speaker) then
					-- Roblox decides who may show text to other players
					main:GetModule("cf"):FormatAndFireError(speaker, "SenderCannotChat")
					forceExit = true
					argToProcess = " "
				else
					-- Numbers are filtered like any other text so they used to skip the filter
					argToProcess = main:GetModule("cf"):FilterBroadcast(message, speaker)
				end
			else
				argToProcess = " "
			end
			
		elseif v == "answers" then
			local newArgs = {}
			if argToProcess then
				argToProcess:gsub('([^,]+)',function(c) newArgs[#newArgs+1] = c end);
				argToProcess = newArgs
			end
			
		elseif v == "material" then
			local finalMaterial = Enum.Material.Plastic
			for i, materialName in pairs(materials) do
				if argToProcess and (argToProcess == string.sub(string.lower(materialName),1,#argToProcess)) then
					finalMaterial = Enum.Material[materialName]
					break
				end
			end
			argToProcess = finalMaterial
		
		elseif v == "userid" or v == "playerid" or v == "plrid" then
			if argToProcess == nil then
				argToProcess = 1
			end
			local userId = tonumber(argToProcess)
			if not userId then
				local userName = string.lower(argToProcess)
				for i, plr in pairs(main.players:GetChildren()) do
					local plrName = string.lower(plr.Name)
					if string.sub(plrName, 1, #userName) == userName then
						userId = plr.UserId
					end
				end
				if not userId then
					userId = main:GetModule("cf"):GetUserId(argToProcess)
				end
			end
			argToProcess = userId
		
		elseif v == "tools" or v == "gears" or v == "tool" or v == "gear" then
			local toolName = argToProcess
			if not toolName then
				toolName = "all"
			end
			argToProcess = {}
			for i,v in pairs(main.listOfTools) do
				if not v or not toolName then
					continue
				end
				if toolName == "all" or string.lower(string.sub(v.Name, 1, #toolName)) == toolName then
					table.insert(argToProcess, v)
				end
			end
		
		elseif v == "morph" then
			local morphName = argToProcess
			argToProcess = nil
			if morphName then
				for i,v in pairs(main.server.Morphs:GetChildren()) do
					local mName = string.lower(v.Name)
					if mName == morphName then
						argToProcess = v
						break
					elseif string.sub(mName, 1, #morphName) == morphName then
						argToProcess = v
					end
				end
			end
			
		end
		if forceExit then
			break
		end
		table.insert(argsToReturn, argToProcess)
	end
	
	return argsToReturn, forceExit
end



return module