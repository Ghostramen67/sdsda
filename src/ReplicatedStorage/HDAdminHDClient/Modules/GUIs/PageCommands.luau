local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain


-- << VARIABLES >>
local pages = main.gui.MainFrame.Pages
local frame = pages.Commands
local pages = {
	commands = frame.Commands;
	--voiceChat = frame.VoiceChat;
	morphs = frame.Morphs;
	details = pages.About.Details;
}
local templateC1 = pages.commands.TemplateOne
local templateC2 = pages.commands.TemplateTwo
local templateGamepass = pages.commands.TemplateGamepass
local templateM = pages.morphs.Template
local infoOrder = {"Aliases", "Undo", "Desc", "Rank", "Loop", "Tags"}--, "Credit"}
local infoMatch = {"Aliases", "UnFunction", "Description", "Rank", "Loopable", "Tags", "Contributors"}



-- << SETUP SEARCH BAR >>
local searchDe = true
local searchFrame = frame.SearchBar.Frame
local textBox = searchFrame.TextBox
local cancelButton = searchFrame.CancelButton
local function searchUpdated()
	task.spawn(function()
		local page = pages.commands
		local functionName = "Create".. page.Name
		module[functionName]()
		page.CanvasPosition = Vector2.new(0, 0)
	end)
end
local function textChanged()
	local text = textBox.Text
	cancelButton.Visible = (text ~= "" and text ~= " ")
end
cancelButton.MouseButton1Click:Connect(function()
	textBox.Text = ""
	textChanged()
	searchUpdated()
end)
textBox:GetPropertyChangedSignal("Text"):Connect(textChanged)
textBox.FocusLost:Connect(function(enterPressed)
	if not enterPressed then
		task.wait(0.1)
	end
	searchUpdated()
end)
function module:SetSearchText(text)
	textBox.Text = text
	textChanged()
	searchUpdated()
end
function module:GetSearchText(text)
	return textBox.Text
end
function module:GetCommandTemplate()
	return templateC1, templateM
end



-- << COMMANDS >>
--Create command labels
local creatingCommands = false
local requestingDebounce = false
local Signal = main:GetModule("Signal")
local groupInvokedSignal = Signal.new()
local arrowTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Circular)
local activeCommandIndicators = {}
local hasSortedCommands = false
local function sortCommands(commands)
	-- This randomly puts a different emote to the top each day so
	-- that discovery can be roughly equally spread
	local topItemPool = {}
	local topItemPos = nil
	if not commands then
		return
	end
	if hasSortedCommands then
		return
	end
	hasSortedCommands = true
	for i, command in commands do
		command._pos = i
		if not command.SortRandomToTop then
			continue
		end
		if topItemPos == nil then
			topItemPos = i
		end
		table.insert(topItemPool, command)
	end
	if not topItemPos then
		return
	end
	local SECONDS_IN_CYCLE = 43200 -- 1/2 day
	local userId = main.player.UserId
	local randomSeed = math.floor((os.time()) / SECONDS_IN_CYCLE) * (userId)
	main:GetModule("cf"):SetSeed(randomSeed)
	local todaysTopItem = topItemPool[math.random(1, #topItemPool)]
	local topNameLower = tostring(todaysTopItem.Name):lower()
	table.sort(commands, function(commandA, commandB)
		local overrideA = commandA.Override
		local overrideB = commandB.Override
		local nameA = (overrideA and overrideA:sub(2)) or commandA.Name
		local nameB = (overrideB and overrideB:sub(2)) or commandB.Name
		local nameLowerA = tostring(nameA):lower()
		local nameLowerB = tostring(nameB):lower()
		local isAlsoEmoteA = commandA.SortRandomToTop or commandA.EmoteId
		local isAlsoEmoteB = commandB.SortRandomToTop or commandB.EmoteId
		if nameLowerA == topNameLower and isAlsoEmoteB then
			return true
		end
		if nameLowerB == topNameLower and isAlsoEmoteA then
			return false
		end
		local posA = commandA._pos or 9999
		local posB = commandB._pos or 9999
		return posA < posB
	end)
end
function module:UpdateRunCommandIndicator(commandName, commandGroups)
	local ourFunc
	local ourGroups = commandGroups or {}
	for command, updateFunc in pairs(activeCommandIndicators) do
		if command.Name == commandName then
			ourFunc = updateFunc
			break
		end
		local updateCommandGroups = command.Groups
		if updateCommandGroups then
			for _, groupName in pairs(ourGroups) do
				if table.find(updateCommandGroups, groupName) then
					command.ShowRevoke = nil
					ourFunc = updateFunc
					break
				end
			end
		end
	end
	if ourFunc then
		ourFunc(nil, true)
	end
end
local settingUpCommandsId = 0
function module:SetupCommands(commands, page, totalLabels)
	local ourRank = main.pdata.Rank or 0
	local function updateRotation(label, isExpanded, instantly)
		local rotation = (isExpanded and 0) or 90
		local arrow = label.Arrow
		if instantly then
			arrow.Rotation = rotation
		else
			main.tweenService:Create(arrow, arrowTweenInfo, {Rotation = rotation}):Play()
		end
	end
	settingUpCommandsId += 1
	local ourSetupId = settingUpCommandsId
	local yBound = templateC1.TextLabel.TextBounds.Y
	for i, command in commands do
		if i % 20 == 0 then
			task.wait()
		end
		if settingUpCommandsId ~= ourSetupId then
			return
		end
		local displayName = command.Name
		local override = command.Override
		if override then
			displayName = override:sub(2)
		end
		local commandRank = command.Rank or 5
		totalLabels = totalLabels + 1
		local labelId 
		if page.Name == "Buy" then
			labelId = "AE Command"..totalLabels
		else
			labelId = main:GetModule("cf"):GenerateTagFromId(totalLabels)
		end
		local label = templateC1:Clone()
		label.BackgroundColor3 = main:GetModule("cf"):GetLabelBackgroundColor(i)
		label.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		local UP = false
		local commandPrefixes = command.Prefixes
		if commandPrefixes and (commandPrefixes[1] == main.settings.UniversalPrefix or commandPrefixes[1] == main.settings.ChatPrefix) then
			UP = true
			label.TextLabel.Text = main.settings.ChatPrefix..displayName --main.settings.UniversalPrefix..command.Name
		else
			label.TextLabel.Text = main.pdata.Prefix..displayName
		end
		-------------
		--[[
		spawn(function()
			wait(0.1)
			local boundX = label.TextLabel.TextBounds.X
			if command.SpecialColor then
				label.TextLabel.Text = command.OriginalName
				spawn(function()
					wait(0.1)
					local newBoundX = label.TextLabel.TextBounds.X
					local colorLabel = label.TextLabel:Clone()
					colorLabel.ZIndex = colorLabel.ZIndex + 2
					colorLabel.Position = label.TextLabel.Position + UDim2.new(0, newBoundX, 0, 0)
					colorLabel.TextColor3 = command.SpecialColor
					colorLabel.Name = "ColorLabel"
					colorLabel.Text = command.SpecialColorName
					colorLabel.Parent = label
				end)
			end
			local newDetail = {}
			local detaialsLabel = label.TextLabel:Clone()
			detaialsLabel.Position = label.TextLabel.Position + UDim2.new(0, boundX+5, 0, 0)
			detaialsLabel.TextColor3 = Color3.fromRGB(175, 175, 175)
			detaialsLabel.Name = "DetailsLabel"
			for i,v in pairs(command.Args) do
				if (not UP or v ~= "player") and v ~= "details" then
					if v == "playerarg" then
						v = "player"
					end
					table.insert(newDetail, "<"..v..">")
				end
			end
			detaialsLabel.Text = table.concat(newDetail, "  ")
			detaialsLabel.Parent = label
		end)
		--]]
		local textLabel = label.TextLabel
		local textBounds = main.textService:GetTextSize(
		    textLabel.Text,
		    yBound,
		    Enum.Font.Roboto,
		    textLabel.AbsoluteSize
		)
		--
		task.defer(function()
			local emoteId = command.EmoteId
			if command.IsBooster and emoteId then
				local cf = main:GetModule("cf")
				local emotesDict = cf:GetEmotesDict()
				if emotesDict[tostring(emoteId)] then
					cf:SetupUnlockUGC(emoteId, label.UnlockUGC)
					cf:SetupFavoriteUGC(emoteId, label.FavoriteUGC)
				end
			end
		end)
		--
		if command.SpecialColor then
			local originalName = command.OriginalName
			local colorHex = command.SpecialColor:ToHex()
			local colorText = command.SpecialColorName
			local colorTag = `<font color="#{colorHex}">{colorText}</font>`
			textLabel.RichText = true
			textLabel.Text = originalName..colorTag
			--[[
			local newTextBounds = main.textService:GetTextSize(
			    textLabel.Text,
			  	yBound,
				Enum.Font.Roboto,
			    textLabel.AbsoluteSize
			)
			local colorLabel = textLabel:Clone()
			colorLabel.ZIndex = colorLabel.ZIndex + 2
			colorLabel.Position = textLabel.Position + UDim2.new(0, newTextBounds.X, 0, 0)
			colorLabel.TextColor3 = command.SpecialColor
			colorLabel.Name = "ColorLabel"
			colorLabel.Text = command.SpecialColorName
			colorLabel.Parent = label
			--]]
		end
		local newDetail = {}
		local detailsLabel = textLabel:Clone()
		detailsLabel.Position = textLabel.Position + UDim2.new(0, textBounds.X+5, 0, 0)
		detailsLabel.TextColor3 = Color3.fromRGB(175, 175, 175)
		detailsLabel.Name = "DetailsLabel"
		for i,v in pairs(command.Args) do
			--if (not UP or v ~= "player") and v ~= "details" then
			if (not command.IsBooster or v ~= "player") and v ~= "details" then
				if v == "playerarg" then
					v = "player"
				elseif v == "userid" then
					v = "userId/username"
				end
				table.insert(newDetail, "<"..v..">")
			end
		end
		detailsLabel.Text = if command.IsBooster then "" else table.concat(newDetail, "  ")
		detailsLabel.Parent = label
		------------
		label.Name = labelId
		updateRotation(label, false, true)
		label.Visible = true
		local info = {}
		--
		local function pressButton()
			if #info > 0 then
				page.CanvasSize = page.CanvasSize - UDim2.new(0,0,0,#info*templateC2.AbsoluteSize.Y)
				for i,v in pairs(info) do
					v:Destroy()
				end
				info = {}
			end
			if label.Arrow.Rotation == 90 then
				updateRotation(label, true)
				local amount = 0
				local undoAliases = command.UndoAliases
				for i,v in pairs(infoOrder) do
					local detail = command[infoMatch[i]]
					if detail and ((type(detail) ~= "table" and type(detail) ~= "string") or #detail > 0) then
						amount = amount + 1
						local infoPart = templateC2:Clone()
						infoPart.Name = labelId.." Info"..main.alphabet[amount]
						infoPart.Title.Text = v..":"
						if amount%2 == 0 then
							infoPart.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
						else
							infoPart.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
						end
						local infoTextLabel = infoPart.TextLabel
						infoPart.Parent = page
						--------------------------------------------------
						local prefix = main.pdata.Prefix
						if UP then
							prefix = main.settings.ChatPrefix --main.settings.UniversalPrefix
						end
						if v == "Loop" then
							if detail == true then
								infoTextLabel.Text = "Yes"
							else
								infoTextLabel.Text = "No"
							end
						elseif v == "Undo" and not undoAliases then
							infoTextLabel.Text = prefix..command.UnFunction
						elseif v == "Alias" or v == "Undos" or (undoAliases and v == "Undo") then
							local newDetail = {}
							local thisDetail = detail
							if v == "Undo" then
								thisDetail = undoAliases
							end
							for i,v in pairs(thisDetail) do
								table.insert(newDetail, prefix..v)
							end
							if v == "Undo" then
								local unName = command.UnFunction
								if unName then
									table.insert(newDetail, prefix..unName)
								end
							end
							infoTextLabel.Text = table.concat(newDetail, " | ")
						elseif type(detail) == "table" then
							infoTextLabel.Text = table.concat(detail, ", ")
						elseif v == "Rank" then
							if command.RankName == "Booster" then
								infoTextLabel.Text = command.Rank
							else
								infoTextLabel.Text = command.Rank.." (".. command.RankName .. ")"
							end
						else
							infoTextLabel.Text = detail
							if v == "Desc" then
								local titleSize = infoPart.Title.AbsoluteSize
								local infoSize = infoPart.AbsoluteSize
								local newY = (infoPart.Title.AbsolutePosition.Y - infoPart.AbsolutePosition.Y)/2
								local absoluteSize = infoTextLabel.AbsoluteSize
								local fontSize = absoluteSize.Y
								local textFont = infoTextLabel.Font
								local bounds = Vector2.new(absoluteSize.X, absoluteSize.Y*100)
								local textSize = main.textService:GetTextSize(detail, fontSize, Enum.Font.Roboto, bounds)
								infoPart.UIAspectRatioConstraint:Destroy()
								infoTextLabel.Size = UDim2.new(0, textSize.X, 0, textSize.Y)
								infoPart.Title.Size = UDim2.new(0, titleSize.X, 0, titleSize.Y)
								infoPart.Size = UDim2.new(0, infoSize.X, 0, infoSize.Y + (textSize.Y - math.ceil(absoluteSize.Y)))
								infoPart.Title.Position = UDim2.new(infoPart.Title.Position.X.Scale, 0, 0.5, 0)
								infoPart.TextLabel.Position = UDim2.new(infoPart.TextLabel.Position.X.Scale, 0, 0.5, 0)
							end
						end
						--------------------------------------------------
						infoPart.Visible = true
						table.insert(info, infoPart)
					end
				end
				local increase = #info*templateC2.AbsoluteSize.Y
				page.CanvasSize = page.CanvasSize + UDim2.new(0,0,0,increase)
				if label.AbsolutePosition.Y > page.AbsolutePosition.Y + page.AbsoluteSize.Y - increase/1.5 then
					page.CanvasPosition = page.CanvasPosition + Vector2.new(0,increase)
				end
			else
				updateRotation(label, false)
			end
		end
		local expandButton = label.Expand
		if command.IsBooster then
			expandButton.Visible = false
			label.Arrow.Visible = false
		end
		if main.device == "Mobile" then
			expandButton.MouseButton1Click:Connect(function()
				pressButton()
			end)
		else
			expandButton.MouseButton1Click:Connect(function()
				pressButton()
			end)
		end
		
		-- UI Command executions
		local runButton = label.RunCommand
		local runIcon = label.RunIcon
		local pendingIcon = label.PendingIcon
		local revokeIcon = label.RevokeIcon
		main:GetModule("PageCommands"):SetupUICommandRunner(label, command)
		
		-- Fade out non-useable commands
		local fadeValue = 0
		local canExecuteCommand = (ourRank >= commandRank or command.IsBooster) and not command.DisabledByOwner
		if not canExecuteCommand then
			fadeValue = 0.5
		end
		runIcon.ImageTransparency = fadeValue
		pendingIcon.ImageTransparency = fadeValue
		textLabel.TextTransparency = fadeValue
		detailsLabel.TextTransparency = fadeValue
		
		-- Have size of RunButton be upto the end of the command label
		local upToPos = textLabel.Position + UDim2.new(0, textBounds.X, 0, 0)
		local runSize = UDim2.new(upToPos.X.Scale, upToPos.X.Offset+3, 0.9, 0)
		runButton.Size =  runSize
		runButton.Position = UDim2.new(0, 0, 0.5, 0)
		runButton.AnchorPoint = Vector2.new(0, 0.5)
		expandButton.Size = UDim2.new(1 - runSize.X.Scale, -runSize.X.Offset, 0.9, 0)
		expandButton.AnchorPoint = Vector2.new(1, 0.5)
		expandButton.Position = UDim2.new(1, 0, 0.5, 0)
		
		-- Update command status
		module:UpdateRunCommandIndicator(command.Name)
		
		label.Parent = page
	end
	return totalLabels
end

function module:SetupUICommandRunner(label, command, customArgs)
	local runButton = label.RunCommand
	local runIcon = label.RunIcon
	local pendingIcon = label.PendingIcon
	local revokeIcon = label.RevokeIcon
	local additionalArgs = customArgs or ""
	runIcon.Visible = true
	pendingIcon.Visible = true
	local commandName = command.Name
	local ourGroups = command.Groups or {}
	local totalGroups = #ourGroups
	local updateRunButton
	local function showRevoke()
		pendingIcon.Visible = false
		revokeIcon.Visible = true
		activeCommandIndicators[command] = updateRunButton
	end
	updateRunButton = function(forceIsRevoking, forceSkipToUndone, startRevoke)
		if forceIsRevoking or startRevoke then
			command.ShowRevoke = nil
		end
		local isRevoking = revokeIcon.Visible
		if forceSkipToUndone then
			isRevoking = true
		end
		if forceIsRevoking ~= nil then
			isRevoking = forceIsRevoking
		end
		if forceIsRevoking == nil and not isRevoking and requestingDebounce then
			return
		end
		local isRequesting = false
		if not requestingDebounce and not forceSkipToUndone then
			requestingDebounce = true
			isRequesting = true
		end
		if isRevoking then
			activeCommandIndicators[command] = nil
		end
		runIcon.Visible = false
		runButton.Visible = false
		revokeIcon.Visible = false
		pendingIcon.Visible = true
		task.defer(function()
			if forceSkipToUndone then
				return
			end
			repeat
				pendingIcon.Rotation += 15
				task.wait(0.001)
			until runIcon.Visible or revokeIcon.Visible or not pendingIcon.Visible
			pendingIcon.Rotation = 0
		end)
		local undoSegment = ""
		if isRevoking then
			undoSegment = "un"
		end
		--
		local firstPrefix = command.Prefixes[1]
		local prefix = main.pdata.Prefix
		if firstPrefix and (firstPrefix == main.settings.ChatPrefix or firstPrefix == main.settings.UniversalPrefix) then
			prefix = firstPrefix
		end
		local commandString = prefix..undoSegment..commandName..additionalArgs
		local textChannels = main.textChatService:FindFirstChild("TextChannels")
		local generalChannel = textChannels and textChannels.RBXGeneral
			--[[
			if not isRevoking and generalChannel then
				task.defer(function()
					generalChannel:SendAsync(commandString)
				end)
			end--]]
		if forceIsRevoking == nil then
			for _, groupName in pairs(ourGroups) do
				groupInvokedSignal:Fire(groupName)
			end
		end
		local success = true
		if forceIsRevoking ~= true and not forceSkipToUndone then
			success = main.signals.RequestCommand:InvokeServer(commandString)
		end
		if forceIsRevoking ~= true and not forceSkipToUndone then
			task.wait(0.5)
		end
		if not success and not forceSkipToUndone then
			isRevoking = not isRevoking
		end
		if command.CanUndo and not isRevoking then
			command.ShowRevoke = additionalArgs
			showRevoke()
		else
			runIcon.Visible = true
			activeCommandIndicators[command] = nil
		end
		runButton.Visible = true
		if isRequesting then
			requestingDebounce = false
		end
	end
	runButton.MouseButton1Click:Connect(function()
		if command.ShowRevoke == additionalArgs and revokeIcon.Visible == true then
			updateRunButton(nil, nil, true)
		else
			updateRunButton()
		end
	end)
	task.defer(function()
		for i = 1, 20 do
			if command.ShowRevoke == additionalArgs then
				showRevoke()
				break
			end
			task.wait(0.1)
		end
	end)
	if totalGroups > 0 then
		groupInvokedSignal:Connect(function(invokingGroupName)
			for _, groupName in pairs(ourGroups) do
				if invokingGroupName == groupName and revokeIcon.Visible then
					updateRunButton(true)
					return
				end
			end
		end)
	end
end

local ranksToGamepasses
local previousSearchText
local previousCanvasY = 0
function module:CreateCommands()
	if not creatingCommands then
		creatingCommands = true
		sortCommands(main.commandInfo)
		
		previousCanvasY = pages.commands.CanvasPosition.Y
		main:GetModule("cf"):ClearPage(pages.commands)
		
		-- Get gamepass details
		local gamepasses = main:GetModule("cf"):GetGamepasses()
		
		--Organise commands
		local rankPositions = {}
		local ranks = {}
		local totalLabels = 0
		local searchTextBox = frame.SearchBar.Frame.TextBox
		local searchText = frame.SearchBar.Frame.TextBox.Text
		local function getRankName(command)
			local rankName = (command.IsBooster and "Booster") or command.RankName or "Unknown"
			return rankName
		end
		local boosterExists = false
		for i, rankDetails in pairs(main.settings.Ranks) do
			local rankName = rankDetails[2]
			if rankName == "Booster" then
				boosterExists = true
			end
		end
		if not boosterExists then
			table.insert(main.settings.Ranks, {
				5.1, "Booster", {}
			})
		end
		for i, rankDetails in pairs(main.settings.Ranks) do
			local rankId = rankDetails[1]
			local rankName = rankDetails[2]
			table.insert(ranks, {rankId, rankName, {}})
			rankPositions[rankName] = i
		end
		for _, command in pairs(main.commandInfo) do
			if command.IgnoreDisplay then
				continue
			end
			if command.IsBooster and tostring(searchText):lower() ~= "booster" then
				continue
			end
			local aliasMatch = false
			local cName = string.lower(command.Name)
			local rankName = getRankName(command)
			local rankNameLower = string.lower(rankName)
			local searchTextLower = string.lower(searchText)
			if rankNameLower == searchTextLower then
				aliasMatch = true
			end
			--
			if #searchText > 0 then
				local cAliases = command.Aliases
				if typeof(cAliases) == "table" then
					for i,alias in cAliases do
						if string.lower(string.sub(searchText, 1, #alias)) == alias then
							aliasMatch = true
							break
						end
					end
				end
			end
			--
			if string.match(cName, searchText) or aliasMatch then
				local rankName = getRankName(command)
				local groupPos = rankPositions[rankName]
				if not groupPos then
					local missingRankId = command.Rank
					for i, rankDetails in pairs(main.settings.Ranks) do
						local rankId = rankDetails[1]
						local rankName = rankDetails[2]
						if rankId > missingRankId then
							groupPos = rankPositions[rankName]
							break
						end
					end
				end
				if groupPos then
					table.insert(ranks[groupPos][3], command)
				end
			end
		end
		
		local ourRank = main.pdata.Rank or 0
		for _, rankGroupDetails in pairs(ranks) do
			local rankId = rankGroupDetails[1]
			local rankName = rankGroupDetails[2]
			local commands = rankGroupDetails[3]
			local canViewThisCommand = true
			local stringRank = tostring(rankId)
			local ranksGamepasses = gamepasses[stringRank]
			local showBuyable = main.settings.ShowOnlyUsableAndBuyableCommands
			if showBuyable or main.settings.OnlyShowUsableCommands then
				if main.pdata.Rank < rankId and rankName ~= "Booster" then
					if not(showBuyable and ranksGamepasses) then
						canViewThisCommand = false
					end
				end
			end
			if #commands > 0 and canViewThisCommand then
				local rankLabel = templateC1:Clone()
				rankLabel.BackgroundColor3 = Color3.fromRGB(95, 95, 95)
				rankLabel.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
				if rankId == 5 then
					rankLabel.TextLabel.Text = rankName
				elseif rankName == "Booster" then
					rankLabel.TextLabel.Text = "Type /commands to view"
				else
					rankLabel.TextLabel.Text = rankName.." +"
				end
				totalLabels = totalLabels + 1
				rankLabel.Name = main:GetModule("cf"):GenerateTagFromId(totalLabels)
				rankLabel.TextLabel.Position = UDim2.new(0.04, 0 ,0.5, 0)
				rankLabel.Arrow:Destroy()
				rankLabel.Visible = true
				rankLabel.Parent = pages.commands
				----------------------------
				if ranksGamepasses then
					for stringGamepassId, detail in pairs(ranksGamepasses) do
						local gamepassId = tonumber(stringGamepassId)
						local gamepassFrame = templateGamepass:Clone()
						gamepassFrame.Name = main:GetModule("cf"):GenerateTagFromId(totalLabels)
						gamepassFrame.Parent = pages.commands
						totalLabels = totalLabels + 1
						gamepassFrame.ItemTitle.Text = detail.Name
						gamepassFrame.ItemImage.Image = "rbxassetid://"..detail.IconImageAssetId
						gamepassFrame.ItemDesc.Text = `Unlock {rankName} commands`
						gamepassFrame.Unlock.Visible = true
						gamepassFrame.Visible = true
						local unlock = gamepassFrame.Unlock
						local unlocked = gamepassFrame.Unlocked
						local isListening = false
						local function updateUnlock(forceValue)
							local ownsGamepass = forceValue
							unlock.Visible = false
							unlocked.Visible = true
							if forceValue == nil then
								ownsGamepass = main.marketplaceService:UserOwnsGamePassAsync(main.player.UserId, gamepassId)
							end
							unlock.Visible = not ownsGamepass
							unlocked.Visible = ownsGamepass
							if not ownsGamepass and not isListening then
								isListening = true
								unlock.MouseButton1Click:Connect(function()
									main:GetModule("cf"):PromptGamepass(main.player, gamepassId)
								end)
								--[[
								main.marketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
									if player == main.player and passId == gamepassId and wasPurchased then
										updateUnlock(true)
									end
								end)
								--]]
							end
						end
						task.spawn(updateUnlock)
					end
				end
				------------------------------------------------------------------------------
				totalLabels = module:SetupCommands(commands, pages.commands, totalLabels)
				------------------------------------------------------------------------------
			end
		end
		
		--Canvas size
		if previousSearchText == searchText and previousCanvasY then
			local function updateCanvas()
				pages.commands.CanvasPosition = Vector2.new(0, previousCanvasY)
			end
			updateCanvas()
			task.defer(updateCanvas)
		end
		previousSearchText = searchText
		--pages.commands.CanvasSize = UDim2.new(0,0,0,totalLabels*templateC1.AbsoluteSize.Y)
		
		coroutine.wrap(function()
			wait(0.5)
			creatingCommands = false
		end)()
	end
end



-- << MORPHS >>
function module:CreateVoiceChat()
	--[[
	main:GetModule("cf"):ClearPage(pages.voiceChat)
	
	--Organise morphs
	local voiceChatList = {}
	local searchText = frame.SearchBar.Frame.TextBox.Text
	for morphName,_ in pairs(main.morphNames) do
		local cName = string.lower(morphName)
		if string.match(cName, searchText) then
			table.insert(voiceChatList, morphName)
		end
	end
	table.sort(morphsList)
	table.insert(morphsList, 1, main.pdata.Prefix.. "morph <player> <morphName>")
				
	--Create morph labels
	for i,morphName in pairs(morphsList) do
		local label = templateM:Clone()
		if i == 1 then
			label.BackgroundColor3 = Color3.fromRGB(95, 95, 95)
			label.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			label.BackgroundColor3 = main:GetModule("cf"):GetLabelBackgroundColor(i)
			label.TextLabel.TextColor3 = Color3.fromRGB(235, 235, 235)
		end
		label.TextLabel.Text = morphName
		label.Name = morphName
		label.Visible = true
		label.Parent = pages.morphs
	end
	
	--Canvas size
	pages.morphs.CanvasSize = UDim2.new(0,0,0,#morphsList*templateM.AbsoluteSize.Y)
	--]]
end



-- << MORPHS >>
function module:CreateMorphs()
	main:GetModule("cf"):ClearPage(pages.morphs)
	
	--Organise morphs
	local morphsList = {}
	local searchText = frame.SearchBar.Frame.TextBox.Text
	for morphName,_ in pairs(main.morphNames) do
		local cName = string.lower(morphName)
		if string.match(cName, searchText) then
			table.insert(morphsList, morphName)
		end
	end
	table.sort(morphsList)
	table.insert(morphsList, 1, main.pdata.Prefix.. "morph <player> <morphName>")
				
	--Create morph labels
	for i,morphName in pairs(morphsList) do
		local label = templateM:Clone()
		if i == 1 then
			label.BackgroundColor3 = Color3.fromRGB(95, 95, 95)
			label.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			label.BackgroundColor3 = main:GetModule("cf"):GetLabelBackgroundColor(i)
			label.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		end
		label.TextLabel.Text = morphName
		label.Name = morphName
		label.Visible = true
		label.Parent = pages.morphs
	end
	
	--Canvas size
	pages.morphs.CanvasSize = UDim2.new(0,0,0,#morphsList*templateM.AbsoluteSize.Y)
end




-- << DETAILS >>
local details = {
	
	{
	{0, "Colors"};
	};
	
	{
	{0, "Qualifiers (select certain players)"};
	{"Me"};
	{"All"};
	{"Random"};
	{"Admins/NonAdmins"};
	{"Friends/NonFriends"};
	{"NBC/BC/TBC/OBC/Premium(prem)"};
	{"R6/R15"};
	{"Rthro/NonRthro"};
	{"@(RankName)"};
	{"%(TeamName)"};
	};
	
	{
	{0, "Shortcuts"};
	{"' (Quote) to toggle cmdbar (computer)"};
	{"; (Semicolon) to toggle cmdbar2 (computer)"};
	--{"Double-jump to toggle flight (m & c)"};
	};
	
	{
	{0, "Tips"};
	{"/e for silent commands   (/e ;jump me)"};
	{"Batch commands   (;jump me ;kill me)"};
	{"Select multiple players   (;jump me,bc,r15)"};
	{"Shorten names   (;jump ForeverHD = ;jump for)"};
	{"Cases do not matter   (;jUmP mE = ;jump me)"};
	};
	
}
local colorId
for i,v in pairs(details) do
	if v[1][1] == 0 and v[1][2] == "Colors" then
		colorId = i
	end
end
for i, colorInfo in pairs(main.settings.Colors) do
	local shortName = colorInfo[1]
	local fullName = colorInfo[2]
	local tag = {fullName.." ("..shortName..")"}
	table.insert(details[colorId], tag)
	table.insert(main.colors, fullName)
end

function module:CreateDetails()
	main:GetModule("cf"):ClearPage(pages.details)
	
	--Create labels
	local totalLabels = 0
	for _, detailGroup in pairs(details) do
		for i,v in pairs(detailGroup) do
			local label = templateM:Clone()
			if i == 1 then
				label.BackgroundTransparency = 0.93
				label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				label.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
				label.TextLabel.Text = v[2]
			else
				label.BackgroundTransparency = 1
				if i % 2 == 0 then
					label.BackgroundTransparency -= 0.01
				end
				label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				label.TextLabel.Text = v[1]
			end
			label.Visible = true
			label.Parent = pages.details
			totalLabels = totalLabels + 1
		end
	end
	
	--Canvas size
	pages.details.CanvasSize = UDim2.new(0,0,0,totalLabels*templateM.AbsoluteSize.Y)
end
	



return module