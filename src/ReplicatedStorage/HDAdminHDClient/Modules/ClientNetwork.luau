local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain



-- << VARIABLES >>
local topBarFrame = main.gui.CustomTopBar
local firstTimeUsing = true



-- << SETUP >>
for _,revent in pairs(main.signals:GetChildren()) do
	if revent:IsA("RemoteEvent") then
		revent.OnClientEvent:Connect(function(args)
			if not main.initialized then main.client.Signals.Initialized.Event:Wait() end
			
			---------------------------------------------
			if revent.Name == "ChangeStat" then
				local statName, newValue = args[1], args[2]
				main.pdata[statName] = newValue
			
			elseif revent.Name == "InsertStat" then
				local locationName, newValue = args[1], args[2]
				table.insert(main.pdata[locationName], newValue)
				
			elseif revent.Name == "RemoveStat" then
				local locationName, newValue = args[1], args[2]
				for i,v in pairs(main.pdata[locationName]) do
					if tostring(v) == tostring(newValue) then
						table.remove(main.pdata[locationName], i)
						break
					end
				end
				
			elseif revent.Name == "BecomeControlled" then
				local enabled = args[1]
				local localPlayer = main.player
				local playerscripts = localPlayer.PlayerScripts
				local playerModule = require(playerscripts:WaitForChild("PlayerModule", 3))
				local controls = playerModule and playerModule:GetControls()
				local char = localPlayer.Character
				local animate = char and char:FindFirstChild("Animate")
				if controls then
					if enabled then
						if animate then
							animate.Enabled = false
						end
						controls:Disable()
					else
						controls:Enable()
						if animate then
							animate.Enabled = true
						end
					end
				end
				
			elseif revent.Name == "ViewPlayer" then
				local plr = args[1]
				local humanoid = main:GetModule("cf"):GetHumanoid(plr)
				if humanoid then
					main:GetModule("cf"):SetCameraSubject(humanoid)
				end
				local localPlayer = main.player
				local char = localPlayer.Character
				local animate = char and char:FindFirstChild("Animate")
				if animate then
					animate.Enabled = false
					task.wait()
					animate.Enabled = true
				end
			
			elseif revent.Name == "SetResetButtonCallbackEnabled" then
				local StarterGui = game:GetService("StarterGui")
				local RunService = game:GetService("RunService")
				local success = false
				for i = 1, 100 do
					success = pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", args)
					if success then
						break
					else
						RunService.Heartbeat:Wait()
					end
				end
				
			elseif revent.Name == "JoinGroup" then
				local groupId, noticeText = args[1], args[2]
				local GroupService = game:GetService("GroupService")
				main:GetModule("Notices"):Notice("Notice", main.hdAdminCoreName, noticeText)
				local success, result = pcall(function()
					return GroupService:PromptJoinAsync(groupId)
				end)
				if success and result ~= Enum.GroupMembershipStatus.None then
					main.signals.JoinGroup:FireServer()
					main:GetModule("Notices"):Notice("Notice", main.hdAdminCoreName, "Successfully joined!")
				end
				
			elseif revent.Name == "UndoCommand" then
				main:GetModule("PageCommands"):UpdateRunCommandIndicator(unpack(args))
				
			elseif revent.Name == "ForceBubbleChat" then
				local plr = args[1]
				local char = plr and plr.Character
				local args = args[2]
				if char and args then
					main.textChatService:DisplayBubble(char, args)
				end
			
			elseif revent.Name == "SystemMessage" then
				local generalChannel: TextChannel = main.textChatService:WaitForChild("TextChannels").RBXGeneral
				generalChannel:DisplaySystemMessage(args)
				
			elseif revent.Name == "Notice" or revent.Name == "Error" then
				main:GetModule("Notices"):Notice(revent.Name, args[1], args[2], args[3])
					
			elseif revent.Name == "ShowPage" then
				local pageName = args[1]
				local typeName = args[2]
				main:GetModule("GUIs"):ShowSpecificPage(pageName, typeName, nil, nil, nil, firstTimeUsing)
				if firstTimeUsing then
					firstTimeUsing = false
				end
				
			elseif revent.Name == "UpdateIceBlock" then
				local item, hrp = args[1], args[2]
				if item and hrp then
					item.CFrame = hrp.CFrame * CFrame.new(0, 0.8, 0)
				end
				
			elseif revent.Name == "ShowCommands" then
				main:GetModule("PageCommands"):SetSearchText(args[1])
				task.wait()
				main:GetModule("GUIs"):ShowSpecificPage("Commands", "Commands", args[2], nil, args[3])
				
			elseif revent.Name == "ShowBannedUser" then
				main:GetModule("GUIs"):ShowSpecificPage("Moderation", "Banland")
				if type(args) == "table" then
					main:GetModule("cf"):ShowBannedUser(args)
				end
			
			elseif revent.Name == "SetCameraSubject" then
				main:GetModule("cf"):SetCameraSubject(args)
				
			elseif revent.Name == "ChartsHttpNotice" then
				if args == true then
					main:GetModule("Notices"):Notice("Notice", main.hdAdminCoreName, "Your game was successfully added to the HD Admin Charts!")
				else
					main:GetModule("Notices"):Notice("Error", main.hdAdminCoreName, "HttpService disabled: Unable to join HD Admin Charts. Click to add.", {"CallFunctionOnClick", function()
						main:GetModule("cf"):CreateNewCommandMenu("purchase", nil, 15)
					end})
				end
				
			elseif revent.Name == "Clear" then
				main:GetModule("Messages"):ClearMessageContainer()
				
			elseif revent.Name == "ShowWarning" then
				main:GetModule("cf"):ShowWarning(args)
				
			elseif revent.Name == "UpdateBanland" then
				main:GetModule("PageModeration"):CreateBanland()
			
			elseif revent.Name == "Message" then
				main:GetModule("Messages"):Message(args)
			
			elseif revent.Name == "Hint" then
				main:GetModule("Messages"):Hint(args)
				
			elseif revent.Name == "GlobalAnnouncement" then
				main:GetModule("Messages"):GlobalAnnouncement(args)
			
			elseif revent.Name == "SetCoreGuiEnabled" then
				main.starterGui:SetCoreGuiEnabled(Enum.CoreGuiType[args[1]], args[2])
			
			elseif revent.Name == "CreateLog" then
				main:GetModule("cf"):CreateNewCommandMenu(args[1], args[2], 5)
			
			elseif revent.Name == "CreateAlert" then
				main:GetModule("cf"):CreateNewCommandMenu("alert", args, 8, true)
			
			elseif revent.Name == "PromptGamepass" then
				main:GetModule("cf"):PromptGamepass(main.player, args)
				
			elseif revent.Name == "UpdatePageBoostStatus" then
				main:GetModule("PageBooster"):UpdateBoostStatus(args[1], args[2])
				
			elseif revent.Name == "CheckOffer" then
				local wasPurchased = args
				if main.pdata.Rank < 4 or wasPurchased then
					main:GetModule("PageBooster"):CheckOffer(wasPurchased)
				end
				
			elseif revent.Name == "CreateBanMenu" then
				main:GetModule("cf"):CreateNewCommandMenu("banMenu", args, 6)
				
			elseif revent.Name == "CreateEmotesMenu" then
				main:GetModule("cf"):CreateNewCommandMenu("emotes", nil, 16)
			
			elseif revent.Name == "CreatePollMenu" then
				main:GetModule("cf"):CreateNewCommandMenu("pollMenu", args, 9)
			
			elseif revent.Name == "CreateMenu" then
				main:GetModule("cf"):CreateNewCommandMenu(args.MenuName, args.Data, args.TemplateId)
			
			elseif revent.Name == "CreateCommandMenu" then
				local title = args[1]
				local details = args[2]
				local menuType = args[3]
				main:GetModule("cf"):CreateNewCommandMenu(title, details, menuType)
			
			elseif revent.Name == "RankChanged" then
				main:GetModule("cf"):RankChangedUpdater()
				
			elseif revent.Name == "PlaySoundInstance" then
				local soundInstance = args
				if soundInstance then
					soundInstance:Play()
				end
			
			elseif revent.Name == "AddEmoteDetail" then
				local emoteDetail = args
				local emotes = main:GetModule("cf"):GetEmotes()
				local alreadyExists = false
				local ourId = emoteDetail.id
				local stringId = tostring(ourId)
				for _, emote in emotes do
					local thisId = emote.id
					if tostring(thisId) == stringId then
						alreadyExists = true
						break
					end
				end
				if not alreadyExists then
					table.insert(emotes, emoteDetail)
				end
				main:GetModule("cf"):RegisterEmoteId(ourId)
				
			elseif revent.Name == "ExecuteClientCommand" then
				local speaker, args, commandName, other = args[1], args[2], args[3], args[4]
				local unFunction = other.UnFunction
				local functionType = "Function"
				if unFunction then
					functionType = "UnFunction"
				end
				local clientCommand = main:GetModule("ClientCommands")[commandName]
				if clientCommand then
					local Function = clientCommand[functionType]
					if Function then
						Function(speaker, args, clientCommand)
					end
				end
			
			elseif revent.Name == "ReplicationEffectClientCommand" then
				local commandName = args[1]
				local speaker = args[2]
				local rArgs = args[3]
				local clientCommand = main:GetModule("ClientCommands")[commandName]
				if clientCommand then
					local replicationEffect = clientCommand.ReplicationEffect
					if replicationEffect then
						replicationEffect(speaker, rArgs, clientCommand)
					end
				end
				
			elseif revent.Name == "ActivateClientCommand" then
				local commandName = args[1]
				local extraDetails = args[2]
				local args = args[3]
				--Custom speed
				local speed = extraDetails and ((extraDetails.Speed ~= 0 and extraDetails.Speed) or nil)
				if speed then
					main.commandSpeeds[commandName] = speed
					local oldMenu = main.gui:FindFirstChild("CommandMenufly")
					main:GetModule("cf"):DestroyCommandMenuFrame(oldMenu)
				end
				--Deactivate other flight commands 
				if main.commandSpeeds[commandName] then
					for otherCommandName, _ in pairs(main.commandSpeeds) do
						if otherCommandName ~= commandName then
							main:GetModule("cf"):DeactivateCommand(otherCommandName)
						end
					end
				end
				--Activate command
				main.commandsAllowedToUse[commandName] = true
				main:GetModule("cf"):ActivateClientCommand(commandName, extraDetails)
				--Setup command menu
				local menuDetails, menuType
				for menuTypeName, menuCommands in pairs(main.commandsWithMenus) do
					menuDetails = menuCommands[commandName]
					if menuDetails then
						menuType = tonumber(menuTypeName:match("%d+"))
						break
					end
				end
				if menuDetails then
					main:GetModule("cf"):CreateNewCommandMenu(commandName, menuDetails, menuType, nil, args)
				end
			
			elseif revent.Name == "DeactivateClientCommand" then
				main:GetModule("cf"):DeactivateCommand(args[1])
			
			elseif revent.Name == "FadeInIcon" then
				--[[
				local topBarFrame = main.gui.CustomTopBar
				local imageButton = topBarFrame.ImageButton
				imageButton.ImageTransparency = 1
				main.tweenService:Create(imageButton, TweenInfo.new(1), {ImageTransparency = 0}):Play()
				--]]
				
			elseif revent.Name == "ChangeMainVariable" then
				main[args[1]] = args
				
			elseif revent.Name == "BindAudioEmitter" then
				local audioEmitter = args[1]
				local audioSource = args[2]
				if not audioEmitter then
					return
				end
				local listener = Instance.new("AudioListener")
				listener.Name = "HDAudioListener"
				listener.Parent = workspace.Camera
				local audioOutput = Instance.new("AudioDeviceOutput")
				audioOutput.Parent = listener
				local wire = Instance.new("Wire")
				wire.Parent = audioOutput
				wire.SourceInstance = listener
				wire.TargetInstance = audioOutput
				local wire = Instance.new("Wire")
				wire.Parent = listener
				wire.SourceInstance = listener
				wire.TargetInstance = audioEmitter
				local hasCleaned = false
				local function cleanup()
					if hasCleaned then
						return
					end
					hasCleaned = true
					listener:Destroy()
				end
				audioEmitter.Destroying:Once(cleanup)
				audioSource:Play()
				audioSource.Ended:Once(cleanup)
				
			end
			---------------------------------------------
			
		end)
	
	
	
	
	
	
	
	
	elseif revent:IsA("RemoteFunction") then
		function revent.OnClientInvoke(args)
			if not main.initialized then main.client.Signals.Initialized.Event:Wait() end
			
			---------------------------------------------
			if revent.Name == "GetLocalDate" then
				return os.date("*t", args)
				
				
			end
		end
	
	
	
	
	
	
	end
end
			



return module