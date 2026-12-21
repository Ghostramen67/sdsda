-- Annoyingly HD Admin chat customization is severely limited with the new
-- TextChatService as the only way of modifying chat and bubble color correctly
-- is via .OnIncomingMessage and .OnBubbleAdded which are single use callbacks.
-- I can't tap into these for HD Admin as it would potentially intefer with
-- the developers own custom callback functions. I can overcome this with future
-- applications like Nanoblox which can include documentation to enable/disable this,
-- however HD Admin is too widely used and with too little documentation and
-- communication/update channels to make this safe to implement. For now, the only
-- properties I will provide support in modifying is message.PrefixText which I can
-- do within the .SendingMessage event.



local module = {}



-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain



-- This fixes a bug within TextChatService that prevents
-- TextChatCommands from showing
task.defer(function()
	local char = main.player.Character or main.player.CharacterAdded:Wait()
	task.wait(1)
	local TextChatService = game:GetService("TextChatService")
	local command = Instance.new("TextChatCommand")
	command.PrimaryAlias = "/zzz"
	command.Enabled = true
	command.AutocompleteVisible = true
	command.Name = "FixChat"
	command.Parent = TextChatService
	task.delay(0.25, function()
		command.Enabled = false
		command.AutocompleteVisible = false
		task.wait(0.25)
		command:Destroy()
	end)
end)

-- This setsup ChatService related functions
local TextChatService = main.TextChatService
local function bindToEvent(eventName)
	TextChatService[eventName]:Connect(function(message)
		local textSource = message.TextSource
		local sourcePlayer = textSource and main.players:FindFirstChild(textSource.Name)
		if not sourcePlayer then
			return
		end
		local hdChatConfigEnabled = sourcePlayer:GetAttribute("HDChatConfigEnabled")
		if not hdChatConfigEnabled then
			return
		end
		local function escapeRich(value)
			return tostring(value):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
		end
		local chatTag = sourcePlayer:GetAttribute("ChatTag")
		local chatTagColor = sourcePlayer:GetAttribute("ChatTagColor")
		local chatName = sourcePlayer:GetAttribute("ChatName")
		local chatNameColor = sourcePlayer:GetAttribute("ChatNameColor")
		if message.TextSource then
			local tagPrefix = chatTag and `[{escapeRich(chatTag)}]`
			if tagPrefix and chatTagColor then
				tagPrefix = `<font color='#{chatTagColor:ToHex()}'>{tagPrefix}</font>`
			end
			local nameLabel = if chatName then `{escapeRich(chatName)} (@{sourcePlayer.Name})` else sourcePlayer.DisplayName
			local namePrefix = `{nameLabel}:`
			if namePrefix and chatNameColor then
				namePrefix = `<font color='#{chatNameColor:ToHex()}'>{namePrefix}</font>`
			end
			local finalPrefix = namePrefix
			if tagPrefix then
				finalPrefix = tagPrefix.." "..namePrefix
			end
			--
			local prefixText = message.PrefixText
			local prefixTextMinusRich = string.match(prefixText, "<.*>(.*)<.*>")
			if not chatTag and prefixTextMinusRich then
				-- This is in case the developer has already added their own prefix text
				-- and we need to capture the start and end of their prefix text
				local ts,te = string.find(string.reverse(prefixText),string.reverse(prefixTextMinusRich))
				local s,e = string.len(prefixText)-te+1,string.len(prefixText)-ts+1
				if s and e then
					local startCapture = string.sub(prefixText, 1, s-1)
					local startCaptureMinusRich = string.match(startCapture, "<.*>(.*)<.*>")
					local endCapture = string.sub(prefixText, e+1)
					if startCaptureMinusRich then
						startCapture = startCapture.." "
					end
					finalPrefix = startCapture..finalPrefix..endCapture
				end
			end
			--
			message.PrefixText = finalPrefix
		end
		return message
	end)
end
bindToEvent("SendingMessage")
bindToEvent("MessageReceived")


-- Generate chat commands
local alreadyCreated = {}
local function createChatCommand(primaryAlias)
	if alreadyCreated[primaryAlias] then
		return
	end
	alreadyCreated[primaryAlias] = true
	local textChatCommand = Instance.new("TextChatCommand")
	textChatCommand.AutocompleteVisible = true
	textChatCommand.Enabled = true
	textChatCommand.PrimaryAlias = primaryAlias
	textChatCommand.Parent = TextChatService
end
function module:GenerateChatCommands()
	for _, primaryAlias in pairs(main.infoOnAllCommands.ChatCommands) do
		createChatCommand(primaryAlias)
	end
end

-- Initial welcome prompt
local alreadySent = false
local RunService = game:GetService("RunService")
local isRunning = not RunService:IsStudio()
function module:DecideWelcomePrompt()
	createChatCommand("/dance")
	createChatCommand("/backflip")
	createChatCommand("/commands")
	createChatCommand("/helicopter")
	createChatCommand("/plane")
end




--[[
TextChatService.OnChatWindowAdded = function(message: TextChatMessage)
	return properties
end

TextChatService.OnBubbleAdded = function(message)
	if not message.TextSource then
		return
	end
	local player = main.players:GetPlayerByUserId(message.TextSource.UserId)
	if not player then
		return
	end

	-- This modifies the bubble
	local properties = Instance.new("BubbleChatMessageProperties")
	local bubbleTextColor = player:GetAttribute("BubbleTextColor")
	if bubbleTextColor then
		properties.TextColor3 = bubbleTextColor
	end
	local bubbleBackgroundColor = player:GetAttribute("BubbleBackgroundColor")
	if bubbleBackgroundColor then
		properties.BackgroundColor3 = bubbleBackgroundColor
	end

	return properties
end
--]]



return module