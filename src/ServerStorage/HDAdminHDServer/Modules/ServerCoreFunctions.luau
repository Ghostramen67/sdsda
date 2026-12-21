-- Referenced by doing ``main:GetModule("cf")``




-- << LOCAL >>
local main = _G.HDAdminMain
local module = {}
local hdsettings = main.settings
local module = {}
local danceIdsLooped = {}
local emoteIdsUnlooped = {}
local registeredIds = {}
local validSoundEmotes = {}



-- << FUNCTIONS >>
function module:CreateSoundEmoteCommand(name, details)
	validSoundEmotes[name] = true
	if details.localSoundId and not details.desc then
		details.desc = "Plays sound locally (not to other players)"
	end
	local bundleId = tonumber(details.bundleId)
	local commandsToReturn = {}
	local groups = {"Dance"}
	if bundleId then
		--table.insert(groups, "Bundle")
	end
	local placeHolderId = details.emoteId or 0
	table.insert(commandsToReturn, {
		Name = name;
		Aliases	= {};
		Prefixes = {hdsettings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = groups;
		Description = details.desc or "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		SortRandomToTop = placeHolderId;
		--------
		ClientCommandToActivate = true;
		IsAnimation = true;
		ClientCommandCaller = "dance";
		CanUndo = true;
		--------
		Args = {"Player"};
		PreFunction = function(speaker, args)
			local plr = args[1]
			if details.groupExclusive == true and main:GetModule("cf"):CheckWithinHDGroupAsync(plr) == false then
				return "Abort"
			end
		end,
		Function = function(speaker, args)
			local plr = args[1]
			local localSoundId = details.localSoundId
			local soundId = details.soundId or localSoundId
			if typeof(soundId) == "table" then
				soundId = soundId[math.random(1, #soundId :: any)]
			end
			if typeof(soundId) == "table" then
				local t = soundId
				for k, v in t do
					if k == "id" then
						soundId = soundId.id
					else
						details[k] = v
					end
				end
			end
			local emoteIdOrName = details.emoteId or name
			main.modules.cf:RunEmote(plr, emoteIdOrName, {speed = details.speed})
			if soundId then
				main.modules.cf:PlayTorsoSound(plr, soundId, details)
			end
			local particlesName = details.particles
			if particlesName then
				local torso = main:GetModule("cf"):GetTorso(plr)
				local particles = main.server.Assets:FindFirstChild(particlesName)
				if torso and particles then
					for _, attachment in particles:GetChildren() do
						if attachment:IsA("Attachment") and attachment.Name:match("HD_") then
							attachment:Clone().Parent = torso
						end
					end
				end
			end
			local character = plr and plr.Character
			if details.anchor and character then
				local hrp = main:GetModule("cf"):GetHRP(plr)
				hrp:SetAttribute("WasAnchoredByEmote", true)
				hrp.Anchored = true
			end
			if bundleId and character then
				local BundleUtility = main:GetModule("BundleUtility")
				character:SetAttribute("HDAnimBundleApplied", true)
				BundleUtility.apply(plr, bundleId)
			end
			local bundleProperties = details.bundleProperties
			if details.clearAccessories then
				main:GetModule("MorphHandler"):ClearAccessories(plr)
			end
			if bundleProperties then
				character:SetAttribute("HDAnimBundleApplied", true)	
				main:GetModule("MorphHandler"):ChangeProperties(plr, bundleProperties)
			end
			if not details.ignoreVoice then
				main.modules.cf:PlayTextToSpeech(plr, name)
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main.modules.cf:StopAnimations(plr)
		end;
		--
	})
	local danceEmoteId = details.emoteId
	if danceEmoteId then
		local names = {name}
		if details.isDance then
			table.insert(names, tostring(name).."Dance")
		end
		table.insert(commandsToReturn, main.modules.cf:RegisterDanceCommand(danceEmoteId, names, {Looped = true}))
	end
	return commandsToReturn
end

local cachedTextToAudioSources = {}
function module:PlayTextToSpeech(player, text, voice)
	
	if typeof(text) ~= "string" then
		return
	end
	
	local hrp = main.modules.cf:GetHRP(player)
	if not hrp then
		return
	end
	
	-- Either use already created item, or create new one
	-- It's important to cache these, to limit request budgets
	-- within the game server
	local audioTextToSpeech = cachedTextToAudioSources[text]
	if not audioTextToSpeech then
		audioTextToSpeech = Instance.new("AudioTextToSpeech")
		cachedTextToAudioSources[text] = audioTextToSpeech
		audioTextToSpeech.Name = text
		audioTextToSpeech.Text = text
		audioTextToSpeech.VoiceId = voice or "9"
		audioTextToSpeech.Speed = 1.25
		audioTextToSpeech.PlaybackSpeed = 1.25
		audioTextToSpeech.Parent = main.client.Assets
	end
	
	-- AudioEmitters seem to randomly produce distorted sounds,
	-- which even after investing, such as (https://devforum.roblox.com/t/-/3739522/2),
	-- I can't seem to find a solid fix, so I've temporary replaced
	-- with DeviceOutput which doesn't have spatial sound, but at
	-- least doesn't distort the audio in unpleasant ways
	local voiceParent = hrp
	local audioEmitter = Instance.new("AudioDeviceOutput")
	audioEmitter.Name = text
	audioEmitter.Parent = voiceParent
	--[[
	audioEmitter:SetDistanceAttenuation({
		[0] = 0.5,
		[5] = 0.5,
		[35] = 0,
	})--]]
	
	-- Wire TTS to AudioEmitter (spatialized sound)
	local wire = Instance.new("Wire")
	wire.Name = "HDWire"
	wire.SourceInstance = audioTextToSpeech
	wire.TargetInstance = audioEmitter
	wire.Parent = audioEmitter

	-- Play on clients
	-- Disabled for FireAllClients for now, will potentially add back later
	-- after getting community feedback
	--main.signals.BindAudioEmitter:FireAllClients({audioEmitter, audioTextToSpeech})
	main.signals.BindAudioEmitter:FireClient(player, {audioEmitter, audioTextToSpeech})
	task.delay(5, function()
		audioEmitter:Destroy()
	end)
end

function module:CheckWithinHDGroupAsync(player)
	local GROUP_ID = 4676369
	if player:GetAttribute("HDJoinedGroup") or player:IsInGroupAsync(GROUP_ID) then
		return true
	end
	main.signals.JoinGroup:FireClient(player, {GROUP_ID, `Group exclusive command - join HD Admin to unlock!`})
	return false
end

function module:SetTorsoSoundSpeed(plr, speed)
	local hrp = main:GetModule("cf"):GetHRP(plr)
	local torsoSound = hrp and hrp:FindFirstChild("HDTorsoSound")
	if torsoSound then
		local difference = speed - 1
		local newSpeed = 1 + (difference/2)
		torsoSound.PlaybackSpeed = newSpeed or 1
	end
end

function module:StopTorsoSound(plr)
	local hrp = main:GetModule("cf"):GetHRP(plr)
	local torsoSound = hrp and hrp:FindFirstChild("HDTorsoSound")
	if torsoSound then
		torsoSound:Destroy()
	end
end

function module:StopTorsoParticles(plr)
	local torso = main:GetModule("cf"):GetTorso(plr)
	if torso then
		for _, attachment in torso:GetChildren() do
			if attachment:IsA("Attachment") and attachment.Name:match("HD_") then
				attachment:Destroy()
			end
		end
	end
	local hrp = main:GetModule("cf"):GetHRP(plr)
	if hrp:GetAttribute("WasAnchoredByEmote") then
		hrp:SetAttribute("WasAnchoredByEmote", nil)
		hrp.Anchored = false
	end
end

function module:PlayTorsoSound(plr, soundId, details)
	local extra = details or {}
	local hrp = main:GetModule("cf"):GetHRP(plr)
	if not hrp then
		return
	end
	local torsoSound = hrp:FindFirstChild("HDTorsoSound")
	local volume = extra.volume or 0.25
	local isLooped = extra.playOnce ~= true
	if not torsoSound then
		torsoSound = Instance.new("Sound")
		torsoSound.Name = "HDTorsoSound"
		torsoSound.Volume = volume
		torsoSound.Looped = isLooped
		torsoSound.RollOffMaxDistance = 30
		torsoSound.RollOffMinDistance = 5
		torsoSound.Parent = hrp
		Instance.new("EqualizerSoundEffect", torsoSound)
	end
	torsoSound.SoundId = "rbxassetid://"..soundId
	local startTime = extra.startTime
	if startTime then
		torsoSound.TimePosition = startTime
	end
	if extra.localSoundId then
		main.signals.PlaySoundInstance:FireClient(plr, torsoSound)
	else
		torsoSound:Play()
	end
	return torsoSound
end

function module:IsValidUGC(ugcID, optionalPlayer)
	-- We must verify every ID before prompt because we don't want the client
	-- to prompt accessories that may be exclusive/limited to the game
	-- HD Admin is running in
	local accessoryId = tonumber(ugcID)
	for k, v in pairs(main.accessories) do
		if v == accessoryId then
			return true
		end
	end
	local registeredIds = main:GetModule("cf"):GetRegisteredIds()
	if registeredIds[tostring(accessoryId)] then
		return true
	end
	local emotes = main:GetModule("cf"):GetEmotes(optionalPlayer)
	for _, emote in emotes do
		local emoteId = emote.id
		if emoteId == accessoryId then
			return true
		end
	end
	return false
end

function module:RunEmote(plr, givenName, details)
	local extra = details or {}
	local givenNameLower = tostring(givenName):lower()
	local emotes = main:GetModule("cf"):GetEmotes(plr)
	local emoteNamesLowerToId = {}
	local stringEmoteIdsToName = {}
	for _, emoteDetail in emotes do
		local emoteId = emoteDetail.id
		local stringId = tostring(emoteId)
		local emoteNameLower = string.lower(emoteDetail.name)
		emoteNamesLowerToId[emoteNameLower] = emoteId
		stringEmoteIdsToName[stringId] = emoteNameLower
	end
	local function getEmoteId()
		local givenEmoteId = tonumber(givenName)
		if givenEmoteId then
			local stringId = tostring(givenEmoteId)
			local lowerName = stringEmoteIdsToName[stringId]
			if lowerName then
				givenName = lowerName
				givenNameLower = lowerName
				return givenEmoteId
			end
			-- It's important we verify the given ID is an actual ID before
			-- adding it as an emote
			local MarketplaceService = game:GetService("MarketplaceService")
			local success, info = pcall(function()
				return MarketplaceService:GetProductInfo(givenEmoteId)
			end)
			if success and typeof(info) == "table" then
				if info.AssetTypeId == Enum.AssetType.EmoteAnimation.Value then
					local infoName = info.Name or "Unknown"
					local normalizedName = main:GetModule("cf"):normalizeName(infoName)
					local emoteDetail = {
						id = givenEmoteId, name = normalizedName
					}
					table.insert(emotes, emoteDetail)
					main.signals.AddEmoteDetail:FireAllClients(emoteDetail)
					task.wait(0.1)
					return givenEmoteId
				end
			end
		end
		local emoteId = emoteNamesLowerToId[givenNameLower]
		if emoteId then
			return emoteId
		end
		for _, emoteDetail in emotes do
			local emoteId = emoteDetail.id
			local emoteNameLower = string.lower(emoteDetail.name)
			if emoteNameLower:sub(1, #givenNameLower) == givenNameLower then
				return emoteId
			end
		end
		for _, emoteDetail in emotes do
			local emoteId = emoteDetail.id
			local emoteNameLower = string.lower(emoteDetail.name)
			if emoteNameLower:match(givenNameLower) then
				return emoteId
			end
		end
	end
	local emoteId = getEmoteId()
	if not emoteId then
		local totalEmotes = #emotes
		local emoteDetail = emotes[math.random(1, totalEmotes)]
		emoteId = emoteDetail.id
	end
	local ServerCoreFunctions = main:GetModule("cf")
	main:GetModule("cf"):RunDanceCommand(
		plr,
		emoteId,
		true,
		extra.speed or 1,
		false,
		false,
		true
	)
end

function module:RunDanceCommand(plr, emoteId, isLooped, speed, isAnimationId, isFromClient, isCustomRank)
	local finalEmote = {Id = emoteId, IsAnimationId = isAnimationId}
	local prevDance = plr:GetAttribute("HDPrevDance")
	local stopCheck = isFromClient and prevDance
	local newEmoteId = emoteId
	if stopCheck then
		local wasAnimationId = plr:GetAttribute("HDPrevDanceWasAnimId")
		newEmoteId = tonumber(prevDance)
		finalEmote = {Id = newEmoteId, IsAnimationId = wasAnimationId}
	end
	if not newEmoteId then
		local emotesGroup = (isLooped and danceIdsLooped) or emoteIdsUnlooped
		local randomIndex = math.random(1, #emotesGroup)
		finalEmote = emotesGroup[randomIndex]
	end
	local animationKey = "EmoteId"
	if finalEmote.IsAnimationId or isAnimationId then
		animationKey = "AnimationId"
	end
	if not isFromClient then
		if isCustomRank then
			main:GetModule("cf"):CheckFirstTimeUsing(plr, "HDFirstTimeUsingCustom", function()
				--main.signals.CreateEmotesMenu:FireClient(plr)
			end)
		else
			main:GetModule("cf"):CheckFirstTimeUsing(plr)
		end
	end
	plr:SetAttribute("HDPrevDance", finalEmote.Id)
	plr:SetAttribute("HDPrevDanceWasAnimId", finalEmote.IsAnimationId)
	main.modules.cf:PlayAnimation(plr, {
		[animationKey] = finalEmote.Id,
		Looped = isLooped,
		Speed = speed,
		StopCheck = stopCheck,
	})
end

function module:GetRegisteredIds()
	return registeredIds
end

function module:RegisterDanceCommand(emoteId, names, extra)
	names = names or {}
	local extra = extra or {}
	local emoteName = names[1] or names[2] or "unknown"
	local danceName = names[2] or emoteName
	local override = names[1] or emoteName
	if emoteId then
		for i, alias in names do
			-- We convert the command name into "booster"...name,
			-- then we separately display its run-name as its original
			-- This allows us to run booster commands for example called
			-- "/helicopter", without interferring with the real and
			-- different ;helicopter command
			local firstLetter = (alias:sub(1,1)):upper()
			local remaining = alias:sub(2)
			local newAlias = "booster"..firstLetter..remaining
			names[i] = newAlias
		end
	end
	local name = table.remove(names, 1)
	local nameLower = string.lower(name)
	local settings = main.settings
	local isLooped = false
	if extra.Looped then
		isLooped = true
	end
	if emoteId then
		registeredIds[tostring(emoteId)] = true
		local item = {Id = emoteId, IsAnimationId = extra.IsAnimationId}
		if isLooped then
			if danceName:lower():match("dance") then
				table.insert(danceIdsLooped, item)
			end
		else
			table.insert(emoteIdsUnlooped, item)
		end
		if not item.IsAnimationId and isLooped then
			local emotes = main:GetModule("Emotes") or {}
			local alreadyExists = false
			for _, emoteToCheck in emotes do
				local idToCheck = emoteToCheck.id
				if idToCheck == emoteId then
					alreadyExists = true
					break
				end
			end
			if not alreadyExists then
				table.insert(emotes, {id = emoteId, name = emoteName})
			end
		end
	end
	local customRank = extra and extra.Rank
	local function getPrefixes()
		if customRank then
			return {hdsettings.Prefix}
		end
		return {hdsettings.ChatPrefix, hdsettings.UniversalPrefix}
	end
	local rank = customRank or "Booster"
	return {
		Name = name;
		Override = "/"..tostring(override);
		Aliases	= names;
		Prefixes = getPrefixes();
		Rank = rank;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Dance"};
		Description = "";
		Contributors = {"ForeverHD"};
		DisableChatUndo = (emoteId and true);
		ClientCommandToActivate = isLooped;
		IsAnimation = true;
		ClientCommandCaller = "dance";
		CanUndo = isLooped;
		EmoteId = emoteId;
		--IgnoreBubblePrompt = not isLooped;
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player", "Speed"};
		Function = function(speaker, args, command, details)
			local plr = args[1]
			local speed = args[2]
			local finalEmote = {Id = emoteId, IsAnimationId = extra.IsAnimationId}
			module:RunDanceCommand(plr, emoteId, isLooped, speed, extra.IsAnimationId, details.FromClient, customRank)
			if validSoundEmotes[override] then
				main.modules.cf:PlayTextToSpeech(plr, override)
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main.modules.cf:StopAnimations(plr)
		end;
		--
	};
end

function module:CheckFirstTimeUsing(player, customAttribute, customCallback)
	local attribute = customAttribute or "HDFirstTimeUsing"
	if typeof(player) == "Instance" and player:IsA("Player") and not player:GetAttribute(attribute) then
		player:SetAttribute(attribute, true)
		if customCallback then
			customCallback()
		else
			main.signals.ShowCommands:FireClient(player, {"Booster", true, false})
		end
	end
end

function module:StopAnimations(player, cancelIfSameId)
	local checkPreviousId = tonumber(cancelIfSameId)
	local character = player.Character
	if character then
		for _, child in pairs(character:GetChildren()) do
			if child:GetAttribute("HDAnimation") then
				local childId = tonumber(child.AnimationId:match("%d+"))
				if childId == checkPreviousId then
					return child
				end
				child:Destroy()
				main.modules.cf:StopTorsoSound(player)
				main.modules.cf:StopTorsoParticles(player)
			end
		end
		if character:GetAttribute("HDAnimBundleApplied") then
			local BundleUtility = main:GetModule("BundleUtility")
			character:SetAttribute("HDAnimBundleApplied", nil)
			BundleUtility.unapply(player)
		end
	end
end

function module:PlayAnimation(player, details)
	local animationId = details.AnimationId
	local emoteId = details.EmoteId
	if emoteId and not animationId then
		animationId = main:GetModule("cf"):GetAnimationId(emoteId)
		if not animationId then
			return
		end
		details.AnimationId = animationId
	end
	local stopCheck
	if details.StopCheck then
		stopCheck = animationId
	end
	local isSameAnimation = main.modules.cf:StopAnimations(player, stopCheck)
	local speed = details.Speed or 1
	if isSameAnimation then
		main.modules.cf:SetTorsoSoundSpeed(player, speed)
		isSameAnimation:SetAttribute("HDSpeed", speed)
		return
	end
	local looped = details.Looped
	if typeof(looped) ~= "boolean" then
		looped = false
	end
	local animTrack, animation = main.modules.cf:LoadTrack(player, animationId)
	if not animTrack then
		return
	end
	local weight = (looped and 98) or 99
	animTrack.Looped = looped
	animTrack.Priority = Enum.AnimationPriority.Core
	animTrack:Play(1, weight, speed)
	main.modules.cf:SetTorsoSoundSpeed(player, speed)
	animation:SetAttribute("HDSpeed", speed)
	animation:GetAttributeChangedSignal("HDSpeed"):Connect(function()
		local newSpeed = animation:GetAttribute("HDSpeed")
		animTrack:AdjustSpeed(newSpeed)
	end)
	local humanoid = main.modules.cf:GetHumanoid(player)
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not looped and animator then
		local length
		for i = 1, 200 do
			length = animTrack.Length
			if length and length > 0 then
				length = length - animTrack.TimePosition
				break
			end
			task.wait(0.02)
		end
		local fadeTime = 1
		if not length then
			length = 0
			fadeTime = 0
		end
		local trackCount = animation:GetAttribute("TrackCount") or 0
		trackCount += 1
		animation:SetAttribute("TrackCount", trackCount)
		task.delay(length-fadeTime, function()
			if animation.Parent then
				animTrack:AdjustWeight(-1)
				animTrack.Priority = Enum.AnimationPriority.Core
				animTrack:Stop(fadeTime)
			end
			task.delay(fadeTime, function()
				local trackCount = animation:GetAttribute("TrackCount") or 1
				trackCount -= 1
				animation:SetAttribute("TrackCount", trackCount)
				if trackCount <= 0 then
					animation:Destroy()
				end
			end)
		end)
	end
	if looped then
		animation:SetAttribute("HDDance", true)
	end
	return animTrack
end

function module:LoadTrack(player, animationId)
	local humanoid = main.modules.cf:GetHumanoid(player)
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return
	end
	local animation = Instance.new("Animation")
	animation:SetAttribute("HDAnimation", true)
	animation.Name = "HD-"..animationId
	animation.AnimationId = "rbxassetid://"..animationId
	animation.Parent = player.Character
	task.wait() -- Necessary for weird Roblox animator quirk which stops the same animation from being played again
	local track = animator:LoadAnimation(animation)
	animation.Destroying:Once(function()
		track:AdjustWeight(0)
		track.Priority = Enum.AnimationPriority.Core
		track:Stop()
		track:Destroy()
	end)
	return track, animation
end

function module:RequestCommand(player, message)
	if player:GetAttribute("LastCommandUID") then
		return
	end

	-- player.Chatted processes ">" as "&gt;" and "<" as "&lt;"
	-- e.g., if someone chatted ">kill me", it produces "&gt;kill me"
	-- This reverts this behaviour so that these characters can be used as prefixes
	message = string.gsub(message, "&gt;", ">")
	message = string.gsub(message, "&lt;", "<")

	-- Now begin parsing
	main.signals.PlayerChatted:Fire(player, message)
	main:GetModule("Parser"):ParseMessage(player, message, true)
end

function module:GetProductInfo(AssetId, InfoType)
    local Success, Value = pcall(main.marketplaceService.GetProductInfo, main.marketplaceService, AssetId, InfoType or Enum.InfoType.Asset)
    return Success and Value
end

function module:SaveMap(speaker)
	local mapBackup = main.ss:FindFirstChild("HDAdminMapBackup")
	if mapBackup then
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		main.mapBackupTerrain = terrain and terrain:CopyRegion(terrain.MaxExtents)
		if speaker then
			main:GetModule("cf"):FormatAndFireNotice(speaker, "SaveMap1")
		end
		mapBackup:ClearAllChildren()
		for a,b in pairs(workspace:GetChildren()) do
			if not b:IsA("Terrain") and b.Archivable and b.Name ~= "HD Admin" and not b:IsA("Script") and not main.players:GetPlayerFromCharacter(b) then
				local copy = b:Clone()
				copy.Parent = mapBackup
			end
		end
		if speaker then
			main:GetModule("cf"):FormatAndFireNotice(speaker, "SaveMap2")
		end
	end
end

-- << TEXT LIMITS >>
-- Roblox allows admin modules to show one player's text to others only when it is filtered
-- and limited to one update a minute
local TEXT_LIMIT_SECONDS = 60
local TEXT_CLASS = {
	-- Message: sent straight away so the command spends the minute
	m = {Surface = "Message"},
	systemmessage = {Surface = "Message"},
	servermessage = {Surface = "Message"},
	serverhint = {Surface = "Message"},
	h = {Surface = "Message"},
	notice = {Surface = "Message"},
	privatemessage = {Surface = "Message"},
	alert = {Surface = "Message"},
	-- Message: opens a menu so the command only checks and the remote that sends spends it
	vote = {Surface = "Message", PeekOnly = true},
	globalvote = {Surface = "Message", PeekOnly = true},
	globalalert = {Surface = "Message", PeekOnly = true},
	globalannouncement = {Surface = "Message", PeekOnly = true},
	-- Text that stays on display for everyone
	name = {Surface = "SurfaceText"},
	title = {Surface = "SurfaceText"},
	createteam = {Surface = "SurfaceText"},
	change = {Surface = "SurfaceText", AtRunTime = true}, -- only a string stat shows words, the command decides
	-- Text attached to chat
	chattag = {Surface = "ChatText"},
	chatname = {Surface = "ChatText"},
	-- Kick and ban reasons (an empty reason never spends the minute)
	kick = {Surface = "Reason", ReasonArg = 2},
	directban = {Surface = "Reason", ReasonArg = 2},
	ban = {Surface = "Reason", PeekOnly = true, ReasonArg = 2},
	timeban = {Surface = "Reason", PeekOnly = true, ReasonArg = 3},
	permban = {Surface = "Reason", PeekOnly = true, ReasonArg = 2},
	-- Joining an existing team shows nothing new
	team = false,
}
local TEXT_ARG_TYPES = {text = true, singletext = true, string = true, reason = true, question = true}
local textLimits = {}
local lastConsumed = {}
local SAME_RUN_SECONDS = 1.5 -- a command run on several targets spends the minute once

function module:GetTextClass(command)
	local commandName = string.lower(command.Name)
	local class = TEXT_CLASS[commandName]
	if class ~= nil then
		return class or nil
	end
	for _, argName in pairs(command.Args or {}) do
		if TEXT_ARG_TYPES[string.lower(argName)] then
			return {Surface = "Message"}
		end
	end
	return nil
end

function module:FormatSecondsLeft(seconds)
	seconds = math.max(1, math.ceil(seconds))
	if seconds == 1 then
		return "1 second"
	end
	return seconds.." seconds"
end

-- Seconds left on this sender's minute for a surface or nil when they can send now
function module:TextLimitSecondsLeft(player, surface)
	local userLimits = textLimits[player.UserId]
	local untilClock = userLimits and userLimits[surface]
	if not untilClock then
		return nil
	end
	local left = untilClock - os.clock()
	if left <= 0 then
		userLimits[surface] = nil
		return nil
	end
	return left
end

-- Spends the minute and returns the seconds left instead when it is already spent
function module:TryConsumeTextLimit(player, surface, allowSameRun)
	local left = module:TextLimitSecondsLeft(player, surface)
	if left then
		local userConsumed = lastConsumed[player.UserId]
		local consumedAt = userConsumed and userConsumed[surface]
		if allowSameRun and consumedAt and os.clock() - consumedAt < SAME_RUN_SECONDS then
			return nil
		end
		return left
	end
	local userLimits = textLimits[player.UserId]
	if not userLimits then
		userLimits = {}
		textLimits[player.UserId] = userLimits
	end
	userLimits[surface] = os.clock() + TEXT_LIMIT_SECONDS
	local userConsumed = lastConsumed[player.UserId]
	if not userConsumed then
		userConsumed = {}
		lastConsumed[player.UserId] = userConsumed
	end
	userConsumed[surface] = os.clock()
	return nil
end

-- Gives the minute back when a command refused the text after the parser spent it
function module:RefundTextLimit(player, surface)
	local userLimits = textLimits[player.UserId]
	if userLimits then
		userLimits[surface] = nil
	end
end

function module:ClearTextLimits(player)
	textLimits[player.UserId] = nil
	lastConsumed[player.UserId] = nil
end

-- Fires the matching cooldown notice and returns true when the sender was refused
function module:RefuseIfTextLimited(player, surface, consume, allowSameRun)
	local left
	if consume then
		left = module:TryConsumeTextLimit(player, surface, allowSameRun)
	else
		left = module:TextLimitSecondsLeft(player, surface)
	end
	if not left then
		return false
	end
	module:FormatAndFireError(player, "TextLimit"..surface, module:FormatSecondsLeft(left))
	return true
end

-- Roblox decides who may send text to others
function module:CanUserChat(player)
	local TextChatService = game:GetService("TextChatService")
	local success, canChat = pcall(function()
		return TextChatService:CanUserChatAsync(player.UserId)
	end)
	return success and canChat == true
end

function module:CanDirectMessage(sender, target)
	local TextChatService = game:GetService("TextChatService")
	local success, allowed = pcall(function()
		return TextChatService:CanUsersDirectChatAsync(sender.UserId, {target.UserId})
	end)
	if not success or typeof(allowed) ~= "table" then
		return false
	end
	for _, userId in pairs(allowed) do
		if userId == target.UserId then
			return true
		end
	end
	return false
end



-- The sell commands only prompt products that belong to this game: one configured in the
-- settings or one whose creator is the game's creator
function module:IsOwnProduct(productId, infoType, configured)
	if typeof(configured) == "table" and (configured[tostring(productId)] or configured[tonumber(productId)]) then
		return true
	end
	local success, info = pcall(function()
		return main.marketplaceService:GetProductInfo(productId, infoType)
	end)
	if not success or typeof(info) ~= "table" or typeof(info.Creator) ~= "table" then
		return false
	end
	local creator = info.Creator
	local creatorId = tonumber(creator.CreatorTargetId) or tonumber(creator.Id)
	if game.CreatorType == Enum.CreatorType.Group then
		return creator.CreatorType == "Group" and creatorId == game.CreatorId
	end
	return creator.CreatorType == "User" and creatorId == game.CreatorId
end



function module:ExecuteCommand(speaker, args, command, other)
	other = other or {}
	local returnInfo
	local extraDetails = other.ExtraDetails
	extraDetails = extraDetails or {}
	if other.FromClient then
		extraDetails.FromClient = true
	end
	local unFunction = other.UnFunction
	local clientCommand = command.ClientCommand
	local clientCommandToActivate = command.ClientCommandToActivate
	local commandName = command.ClientCommandCaller or command.Name
	
	--Decide if Undo or Normal function
	local functionTypes = {Function = "Function", PreFunction = "PreFunction"}
	if unFunction then
		for funcType, value in pairs(functionTypes) do
			functionTypes[funcType] = "Un"..value
		end
	end
	
	--Check for PreFunctions
	local PreFunction = command[functionTypes.PreFunction]
	if PreFunction then
		local newArgs, newExtraDetails = PreFunction(speaker, args, command, extraDetails)
		if newArgs == "Abort" then
			return "Aborted"
		end
		args = newArgs or args
		extraDetails = newExtraDetails or extraDetails
	end
	
	--Client Commands
	local plrToFireTo = speaker
	local checkForPlr = args[1]
	if checkForPlr and type(checkForPlr) == "userdata" and typeof(checkForPlr) == "Instance" and checkForPlr.Parent == main.players and not command.FireToSpeaker then
		plrToFireTo = checkForPlr
	end
	if clientCommand then
		if command.FireAllClients then
			main.signals.ExecuteClientCommand:FireAllClients{speaker, args, command.Name, other}
		else
			main.signals.ExecuteClientCommand:FireClient(plrToFireTo, {speaker, args, command.Name, other})
		end
	elseif clientCommandToActivate then
		if unFunction then
			main.pd[plrToFireTo].CommandsActive[commandName] = nil
			main.signals.DeactivateClientCommand:FireClient(plrToFireTo, {commandName, nil})
		else
			local key = "Speed" --command.Args[2]
			extraDetails[key] = command.Name ~= "emote" and tonumber(args[2])
			main.pd[plrToFireTo].CommandsActive[commandName] = true
			main.signals.ActivateClientCommand:FireClient(plrToFireTo, {commandName, extraDetails})
		end
	end
	
	--Execute Command Function
	local Function = command[functionTypes.Function]
	if Function then
		returnInfo = Function(speaker, args, command, extraDetails)
	end
	
	return returnInfo
end

function module:FormatAndFireError2(plr, noticeName, extraDetails, ...)
	local notice = main:GetModule("cf"):FormatNotice2(noticeName, extraDetails, ...)
	main.signals.Error:FireClient(plr, notice)
end

function module:FormatAndFireError(plr, noticeName, ...)
	local notice = main:GetModule("cf"):FormatNotice(noticeName, ...)
	main.signals.Error:FireClient(plr, notice)
end

function module:FormatAndFireNotice2(plr, noticeName, extraDetails, ...)
	local notice = main:GetModule("cf"):FormatNotice2(noticeName, extraDetails, ...)
	main.signals.Notice:FireClient(plr, notice)
end

function module:FormatAndFireNotice(plr, noticeName, ...)
	local notice = main:GetModule("cf"):FormatNotice(noticeName, ...)
	main.signals.Notice:FireClient(plr, notice)
end

function module:Error(player, title, message)
	main.signals.Error:FireClient(player, {title, message})
end

function module:Notice(player, title, message)
	main.signals.Notice:FireClient(player, {title, message})
end

function module:GetAmountOfServers()
	local topicId = "GetServers".. math.random(1,100000)
	local totalServers = 0
	local subFunc = main.messagingService:SubscribeAsync(topicId, function(message)
		totalServers = totalServers + 1
	end)
	main.messagingService:PublishAsync("GetAmountOfServers", topicId)
	wait(0.5)
	subFunc:Disconnect()
	return totalServers
end

function module:DisplayPollResults(plr, data)
	main.signals.CreateMenu:FireClient(plr, {MenuName = "pollResults", Data = data, TemplateId = 11})
end
function module:BeginPoll(data, participants)
	if participants == nil then
		participants = {}
		for i,plr in pairs(main.players:GetChildren()) do
			table.insert(participants, plr)
		end
	end
	
	local validPlayers = {}
	local votes = {}
	local totalParticipants = #participants
	
	--Setup remote
	local remote = Instance.new("RemoteEvent")
	remote.Name = "HDAdminPoll"..data.PollId
	remote.OnServerEvent:Connect(function(plr, answerId)
		if typeof(answerId) ~= "number" or answerId ~= math.floor(answerId) or answerId < 1 or answerId > #data.Answers then
			return
		end
		if validPlayers[plr] then
			votes[plr] = answerId
		end
	end)
	remote.Parent = workspace
	data.Remote = remote
	
	--Vote players
	for i, plr in pairs(participants) do
		validPlayers[plr] = true
		main.signals.CreateMenu:FireClient(plr, {MenuName = "poll", Data = data, TemplateId = 10})
	end
	for i = 1, (data.VoteTime + 1) do
		wait(1)
		local totalVotes = 0
		for plr, answerId in pairs(votes) do
			totalVotes = totalVotes + 1
		end
		if totalVotes >= totalParticipants then
			break
		end
	end
	
	--Calculate results
	local scores = {}
	for i = 1, #data.Answers do
		table.insert(scores, 0)
	end
	data.Results = {}
	local totalVotes = 0
	local highestScore = 0
	for plr, answerId in pairs(votes) do
		local score = scores[answerId] + 1
		if score > highestScore then
			highestScore = score
		end
		scores[answerId] = score
		totalVotes = totalVotes + 1
	end
	local didNotVote = totalParticipants - totalVotes
	if didNotVote > highestScore then
		highestScore = didNotVote
	end
	for i,answer in pairs(data.Answers) do
		local answerVotes = scores[i]
		table.insert(data.Results, {
				Answer = answer;
				Votes = answerVotes;
				Percentage = answerVotes/highestScore;
			}
		)
	end
	table.insert(scores, didNotVote)
	table.insert(data.Results, {
		Answer = "Did Not Vote";
		Votes = didNotVote;
		Percentage = didNotVote/highestScore;
	})
	
	--Clean up
	remote:Destroy()
	
	--Return data
	return data, scores
		
end

function module:GetBannedUserDetails(plrArg)
	local toScan = {main.serverBans, main.sd.Banland.Records}
	local timeNow = os.time()
	local wanted = string.lower(tostring(plrArg or ""))
	local prefixMatch, prefixRecord, prefixCount = nil, nil, 0
	for section, records in pairs(toScan) do
		for i, record in pairs(records) do
			local banTime = record.BanTime
			if not tonumber(banTime) or timeNow < (banTime-30) then
				local userName = main:GetModule("cf"):GetName(record.UserId)
				local lowerName = string.lower(userName)
				local details = {userName, record.UserId, record.Reason, record.BannedBy}
				if lowerName == wanted then
					return details, record
				elseif #wanted > 0 and string.sub(lowerName, 1, #wanted) == wanted then
					prefixCount += 1
					prefixMatch, prefixRecord = details, record
				end
			end
		end
	end
	if prefixCount == 1 then
		return prefixMatch, prefixRecord
	end
	return nil
end

function module:GetBanMessage(userId, record, ignoreTime)
	
	local plr = main.players:GetPlayerByUserId(userId)
	local untilString = "."
	local banDateString = "⌛ Expires: Never"
	if record.BanTime ~= "Infinite" then
		if ignoreTime then
			banDateString = "⌛ Expires: See Above"
		else
			-- The server's own clock, in UTC
			local banTime = record.BanTime
			local serverDate = os.date("!*t", banTime)
			local success, dateString = pcall(function()
				return main:GetModule("cf"):GetBanDateString({}, serverDate)
			end)
			if not success then
				dateString = "See the ban list"
			end
			banDateString = `⌛ Expires: {dateString}`
		end
	end
	local serverType = "all servers"
	if record.Server == "Current" then
		serverType = "this server"
	end
	local reason = record.Reason
	if reason == "" or reason == " " then
		reason = "Empty"
	end
	
	local banRow = ("🚫 You're banned from %s  🚫"):format((record.Server == "Current" and "this server") or "all servers")
	local expireRow = banDateString
	local reasonRow = ("💬 Reason: '%s'"):format(tostring(reason))
	local banMessage = "\n"..banRow.."\n\n"..expireRow.."\n\n"..reasonRow.."\n"
	
	return banMessage
end

function module:BanPlayer(userIdIncoming, record)
	local userId = tonumber(userIdIncoming)
	local plr = main.players:GetPlayerByUserId(userId)
	--Check if ban expired
	local banTime = record.BanTime
	if tonumber(banTime) and os.time() > (banTime-30) then
		local server = record.Server
		if server == "Current" then
			local recordToRemovePos = main:GetModule("cf"):FindUserIdInRecord(main.serverBans, record.UserId)
			if recordToRemovePos then
				table.remove(main.serverBans, recordToRemovePos)
			end
		else
			main:GetModule("SystemData"):RemoveRecord("Banland", userId)
		end
	-- Ban player
	else
		local banMessage = module:GetBanMessage(userId, record)
		if plr then
			plr:Kick(banMessage)
		end
	end
end

function module:UpdateBanPlayerArg(speaker, plrArg)
	local _, targetPlayersArray, individual = main.modules.Qualifiers:ParseQualifier(plrArg, speaker)
	if individual and #targetPlayersArray > 0 then
		plrArg = targetPlayersArray[1].Name
	end
	return plrArg
end

function module:FindUserIdInRecord(records, userId)
	for i,record in pairs(records) do
		if tostring(record["UserId"]) == tostring(userId) then
			return i
		end
	end
	return false
end

function module:GetLog(logName)
	local log = {}
	for _,record in pairs(main.logs[logName]) do
		local newRecord = {}
		for detailName, detail in pairs(record) do
			newRecord[detailName] = detail
		end
		table.insert(log, 1, newRecord)
	end
	return log
end

function module:PrivateMessage(sender, targetPlr, message)
	-- Roblox only allows two way messages through TextChatService
	main:GetModule("cf"):FormatAndFireNotice2(targetPlr, "ReceivedPM", {"PM", sender, message}, sender.Name)
end

function module:GetStat(plr, statName)
	if statName then
		local leaderstats = plr:FindFirstChild("leaderstats")
		if leaderstats then
			local stat = leaderstats:FindFirstChild(statName)
			if stat then
				return stat
			end
		end
	end
end

function module:GetColorFromString(argToProcess)
	local finalColor
	if argToProcess then
		argToProcess = string.lower(argToProcess)
		for i, colorInfo in pairs(main.settings.Colors) do
			local shortName = string.lower(colorInfo[1])
			if (argToProcess == shortName) then
				finalColor = colorInfo[3]
				break
			end
		end
		if not finalColor then
			for i, colorInfo in pairs(main.settings.Colors) do
				local fullName = string.lower(colorInfo[2])
				if (argToProcess == string.sub(fullName,1,#argToProcess)) then
					finalColor = colorInfo[3]
					break
				end
			end
		end
	end
	return finalColor
end

function module:RemoveControlPlr(controller)
	if controller and main.pd[controller] then
		local controlPlr = main.pd[controller].Items["ControlPlr"]
		if controlPlr then
			local originalCFrame = controlPlr.FakePlayer.Head.CFrame
			controlPlr:Destroy()
			main.pd[controller].Items["ControlPlr"] = nil
			main:GetModule("MorphHandler"):BecomeTargetPlayer(controller, controller.UserId)
			local controllerHead = main:GetModule("cf"):GetHead(controller)
			local fakeName = main:GetModule("cf"):GetFakeName(controller)
			if controllerHead and fakeName then
				fakeName:Destroy()
				controllerHead.Transparency = 0
				controllerHead.CFrame = originalCFrame
			end
		end
	end
end

function module:RemoveUnderControl(plr)
	local underControl = main.pd[plr].Items["UnderControl"]
	if underControl then
		underControl:Destroy()
		main.pd[plr].Items["UnderControl"] = nil
		local plrHumanoid = main:GetModule("cf"):GetHumanoid(plr)
		if plrHumanoid then
			main.signals.SetCameraSubject:FireClient(plr, (plrHumanoid))
			--main:GetModule("cf"):SetTransparency(plr.Character, 0, true)
			--main:GetModule("cf"):Movement(true, plr)
			plr.Character.Parent = workspace
		end
	end
end

function module:TeleportPlayers(plrsToTeleport, targetPlr)
	local targetHead = main:GetModule("cf"):GetHead(targetPlr)
	if targetHead then
		local totalPlrs = #plrsToTeleport
		local gap = 2
		for i,plr in pairs(plrsToTeleport) do
			local head = main:GetModule("cf"):GetHead(plr)
			local targetCFrame = targetHead.CFrame * CFrame.new(-(totalPlrs*(gap/2))+(i*gap)-(gap/2), 0, -4) * CFrame.Angles(0, math.rad(180), 0)
			if head then
				main:GetModule("cf"):UnSeatPlayer(plr)
				head.CFrame = targetCFrame
			end
		end
	end
end

function module:ConvertCharacterToRig(plr, rigType)
	--
	local humanoid = main:GetModule("cf"):GetHumanoid(plr)
	local head = main:GetModule("cf"):GetHead(plr)
	if humanoid and head then
		local newRig = main.server.Assets["Rig"..rigType]:Clone()
		local newHumanoid = newRig.Humanoid
		local originalCFrame = head.CFrame
		newRig.Name = plr.Name
		for a,b in pairs(plr.Character:GetChildren()) do
			if b:IsA("Accessory") or b:IsA("Pants") or b:IsA("Shirt") or b:IsA("ShirtGraphic") or b:IsA("BodyColors") then
				b.Parent = newRig
			elseif b.Name == "Head" and b:FindFirstChild("face") then
				newRig.Head.face.Texture = b.face.Texture
			end
		end
		plr.Character = newRig
		newRig.Parent = workspace
		newRig.Head.CFrame = originalCFrame
		--local desc = main.players:GetHumanoidDescriptionFromUserId(plr.UserId)
		--newHumanoid:ApplyDescription(desc, Enum.AssetTypeVerification.Always)
		main.signals.ChangeMainVariable:FireClient(plr, {"humanoidRigType", Enum.HumanoidRigType[rigType]})
	end
	--
end

function module:GetFakeName(plr)
	for a,b in pairs(plr.Character:GetChildren()) do
		if b:IsA("Model") and b:FindFirstChild("FakeHumanoid") then
			return b
		end
	end
end

function module:CreateFakeName(plr, name)
	local head = main:GetModule("cf"):GetHead(plr)
	if head then
		local fakeName = module:GetFakeName(plr)
		if not fakeName then
			fakeName = Instance.new("Model")
			local fakeHead = head:Clone()
			fakeHead.Name = "Head"
			fakeHead.Parent = fakeName
			fakeHead.face.Transparency = 1
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = fakeHead
			weld.Part1 = head
			weld.Parent = fakeHead
			local fakeHumanoid = Instance.new("Humanoid")
			fakeHumanoid.Name = "FakeHumanoid"
			fakeHumanoid.Parent = fakeName
			fakeName.Parent = plr.Character
			head.Transparency = 1
		end
		if name then
			fakeName.Name = name
		end
	end
end

function module:RemoveEffect(plr, effectType)
	local effectName = "HDAdmin"..effectType
	if plr.Character then
		for a,b in pairs(plr.Character:GetDescendants()) do
			if b.Name == effectName then
				b:Destroy()
				break
			end
		end
	end
end

function module:CreateEffect(plr, effectType)
	local hrp = main:GetModule("cf"):GetHRP(plr)
	local targetParent = hrp
	if effectType == "ForceField" then
		targetParent = plr.Character
	end
	if hrp then
		local effectName = "HDAdmin"..effectType
		local effect = targetParent:FindFirstChild(effectName)
		if not effect then
			effect = Instance.new(effectType)
			effect.Name = effectName
			effect.Parent = targetParent
		end
	end
end

function module:UnFreeze(args)
	local plr = args[1]
	local itemName = "FreezeBlock"
	local item = main.pd[plr].Items[itemName]
	if item then
		local char = plr.Character
		local previousHead = char:GetAttribute("PreviousHeadId")
		local desc = main:GetModule("cf"):GetDescription(plr)
		if previousHead and desc and char then
			local headId = char:GetAttribute("PreviousHeadId", previousHead)
			if headId then
				char:SetAttribute("PreviousHeadId", nil)
				main:GetModule("MorphHandler"):ChangeProperty(plr, "Head", headId)
			end
		end
		main.pd[plr].Items[itemName] = nil
		main:GetModule("cf"):Movement(true, plr)
		item:Destroy()
	end
	local plr = args[1]
	if plr and plr.Character then
		main:GetModule("cf"):AnchorModel(plr.Character, false)
	end
end

function module:FilterString(text, fromPlayer, playerTo)
	local TextService = game:GetService("TextService")
	local success, result = pcall(function()
		return TextService:FilterStringAsync(text, fromPlayer.UserId)
	end)
	if not success then
		return "####"
	end
	local success, filteredText = pcall(function()
		return result:GetNonChatStringForUserAsync(playerTo.UserId)
	end)
	if not success then
		return "####"
	end
	return filteredText
end

function module:FilterBroadcast(text, fromPlayer)
	local TextService = game:GetService("TextService")
	local success, result = pcall(function()
		return TextService:FilterStringAsync(text, fromPlayer.UserId, Enum.TextFilterContext.PublicChat)
	end)
	if not success then
		return "####"
	end
	local success, filteredText = pcall(function()
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if not success then
		return "####"
	end
	return filteredText
end

function module:BoosterNotice(player, pdata)
	if not pdata.PromptedBooster then
		main:GetModule("PlayerData"):ChangeStat(player, "PromptedBooster", true)
		--main:GetModule("cf"):FormatAndFireNotice(player, "WelcomeBooster")
	end
end

function module:CheckAndRankToBooster(player, pdata, gamepassOrAssetId, ignorePrompt)
	gamepassOrAssetId = tostring(gamepassOrAssetId)
	if not pdata.Booster and (gamepassOrAssetId == tostring(main.products.Booster) or gamepassOrAssetId == tostring(main.accessories.Booster) or gamepassOrAssetId == tostring(main.accessories.Booster2) or gamepassOrAssetId == tostring(main.products.Donor)) then
		main:GetModule("PlayerData"):ChangeStat(player, "Booster", true)
		if not ignorePrompt then
			module:BoosterNotice(player, pdata)
		end
	end
end

function module:Unrank(plr, unrankedFromId)
	main:GetModule("PlayerData"):ChangeStat(plr, "Rank", 0)
	main.serverAdmins[plr.Name] = nil
	main:GetModule("PlayerData"):ChangeStat(plr, "SaveRank", false)
	task.defer(function()
		local unrankedFromName = unrankedFromId ~= nil and main:GetModule("cf"):GetRankName(unrankedFromId)
		if unrankedFromName then
			main:GetModule("cf"):FormatAndFireNotice(plr, "UnRankFrom", unrankedFromName)
		else
			main:GetModule("cf"):FormatAndFireNotice(plr, "UnRank")
		end
	end)
	return("Unranked")
end

function module:GetRankType(plr)
	local rankType = "Server"
	local pdata = main.pd[plr]
	if pdata then
		if pdata.AutomaticRank then
			rankType ="Auto"
		elseif pdata.SaveRank == true then
			rankType = "Perm"
		elseif main.serverAdmins[plr.Name] == nil then
			rankType = "Temp"
		end
	end
	return rankType
end

function module:SetRank(plr, speakerUserId, rankId, rankType)
	main:GetModule("PlayerData"):ChangeStat(plr, "Rank", rankId)
	main:GetModule("PlayerData"):ChangeStat(plr, "AutomaticRank", false)
	local stringRankType = "rank"
	if rankType == "Server" then
		main.serverAdmins[plr.Name] = rankId
	elseif rankType == "Perm" then
		main:GetModule("PlayerData"):ChangeStat(plr, "PermRankedBy", speakerUserId)
		main:GetModule("PlayerData"):ChangeStat(plr, "SaveRank", true)
		main.serverAdmins[plr.Name] = nil
		stringRankType = "permRank"
		task.defer(function()
			main:GetModule("PlayerHandler"):UpdatePermRecord(plr)
		end)
	elseif rankType == "Temp" then
		main.serverAdmins[plr.Name] = nil
		stringRankType = "tempRank"
	end
	local targetRankName = main:GetModule("cf"):GetRankName(rankId)
	main:GetModule("cf"):FormatAndFireNotice(plr, "SetRank", stringRankType, targetRankName)
end

function module:RankPlayerCommand(speaker, args, commandRankType)
	local plr = args[1]
	local targetRankId = args[2]
	local plrRank = main.pd[plr].Rank
	local speakerRank = main.pd[speaker].Rank
	if targetRankId == 0 then
		module:Unrank(plr)
		return("Unranked")
	elseif speakerRank > targetRankId then
		module:SetRank(plr, speaker.UserId, targetRankId, commandRankType)
		return("Ranked")
	end
end

function module:RankPlayerSimple(player, newRank, automaticRank)
	local pdata = main.pd[player]
	if tonumber(newRank) == nil then
		newRank = main:GetModule("cf"):GetRankId(newRank)
	end
	if pdata and pdata.Rank <= newRank then
		if automaticRank then
			local prevAutoRank = pdata.AutomaticRank or 0
			if prevAutoRank <= newRank then
				main:GetModule("PlayerData"):ChangeStat(player, "AutomaticRank", newRank)
			end
		end
		if pdata.Rank < newRank then
			main:GetModule("PlayerData"):ChangeStat(player, "Rank", newRank)
		end
	end
end



return module