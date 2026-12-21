local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain



-- << FUNCTIONS >>
function module:Setup()
	local commandsToAdd = main:GetModule("Commands") --require(main.server.Modules.Commands)
	local TextChatService = game:GetService("TextChatService")
	local TextChatUtility = main:GetModule("TextChatUtility")
	local chatCommands = main.infoOnAllCommands.ChatCommands
	local function processCommand(command)
		if type(command) == "table" then
			local isArray = #command > 0 and not command.Name
			if isArray then
				for _, newCommand in command do
					processCommand(newCommand)
				end
				return
			end
			if command.UnFunction and command.CanUndo == nil then
				command.CanUndo = true
			end
			--ChangeRankRequiredToUseCommand
			local prefixes = command.Prefixes
			local chatPrefix = main.settings.ChatPrefix
			if prefixes and table.find(prefixes, chatPrefix) then
				local names = {command.Name}
				local aliases = command.Aliases or {}
				for _, alias in pairs(aliases) do
					table.insert(names, alias)
				end
				for _, name in pairs(names) do
					for i = 1, 2 do
						local lowerName = string.lower(name)
						if i == 2 then
							if command.DisableChatUndo then
								continue
							end
							lowerName = "un"..lowerName
						end
						--table.insert(chatCommands, chatPrefix..lowerName)
					end
				end
			end
			local commandName = string.lower(command.Name)
			local changeRankByNameSetting = main.settings.ChangeRankRequiredToUseCommand or main.settings.SetCommandRankByName
			local changeRank = changeRankByNameSetting[command.Name] or changeRankByNameSetting[commandName]
			if tonumber(command.Rank) == nil then
				if command.Rank == "Booster" then
					command.IsBooster = true
					command.RankName = "Booster"
				end
				command.Rank = 5
			elseif changeRank then
				if tonumber(changeRank) == nil then
					changeRank = main:GetModule("cf"):GetRankId(changeRank)
				end
				command.Rank = changeRank
			elseif commandName == "cmdbar" or commandName == "cmdbar2"  then
				local settingName = commandName:gsub("^%a", function(c) return(string.upper(c)) end)
				local setting = main.settings[settingName]
				if setting then
					if tonumber(setting) == nil then
						setting = main:GetModule("cf"):GetRankId(setting)
					end
					command.Rank = setting
					main.settings[settingName] = setting
				end
			end
			local cbafd = main.settings[string.reverse("sdnammoCnuFelbasiD")] -- HD Admin relies on this as its sole source of income. Please consider keeping so that we can continue to improve the application and build more powerful monetization features to increase your earnings directly from HD Admin.
			local sgat = command[string.reverse("sgaT")]
			local nufString = string.reverse("nuf")
			if cbafd and sgat and typeof(sgat) == "table" then
				local discontinue = false
				for _, gat in pairs(sgat) do
					if string.lower(gat :: any) == nufString then
						discontinue = true
						break
					end
				end
				if discontinue then
					return
				end
			end
			if commandName ~= "" and typeof(commandName) == "string" then
				local commandNameLower = string.lower(commandName :: any)
				local function getCommandTables()
					local template, modified = {},{}
					for dataName, data in pairs(command) do
						if main:GetModule("cf"):FindValue(main.commandInfoToShowOnClient, dataName) then
							template[dataName] = data
						end
						if (dataName == "UnFunction" and type(data) == "function") or (dataName == "CanUndo" and data == true) then
							template["UnFunction"] = "un".. commandNameLower--string.gsub(commandNameLower, "%a", function(c) return string.upper(c) end, 1)
						end
						modified[dataName] = data 
					end
					--
					local lowerCaseArgs = {}
					if command.Args then
						for i,v in pairs(command.Args) do
							table.insert(lowerCaseArgs, string.lower(v))
						end
					end
					template.RankName = main:GetModule("cf"):GetRankName(command.Rank)
					if template.IsBooster then
						--template.RankName = "Booster"
					end
					template.Args = lowerCaseArgs
					modified.Args = lowerCaseArgs
					--
					return template, modified	
				end
				local infoTemplate, modifiedCommand = getCommandTables()
				table.insert(main.commandInfo, infoTemplate)
				main.commands[commandName] = modifiedCommand
				--Special Colors
				if command.SpecialColors then
					for i,v in pairs(main.settings.Colors) do
						local shortName = v[1]
						if shortName ~= "w" then
							local newTemplate, newModifiedCommand = getCommandTables()
							local commandColorName = command.Name..shortName
							local color = v[3]
							newTemplate.SpecialColor = color
							newTemplate.SpecialColorName = shortName
							newTemplate.OriginalName = command.Name
							newTemplate.Name = commandColorName
							newModifiedCommand.SpecialColor = color
							newModifiedCommand.Name = commandColorName
							newModifiedCommand.OriginalName = command.Name
							table.insert(main.commandInfo, newTemplate)
							main.commands[commandColorName] = newModifiedCommand
						end
					end
				end
				--
				for infoName, infoTable in main.infoOnAllCommands do
					local commandStat = command[infoName]
					if infoName == "Override" then
						local override = commandStat
						if typeof(override) == "string" then
							local lowerOverride = string.lower(tostring(override))
							main.infoOnAllCommands[infoName][lowerOverride] = commandName
						end
					elseif type(commandStat) == "table" then
						for i,v in pairs(commandStat) do
							if infoName ~= "Contributors" then
								v = string.lower(v)
							end
							if infoName == "Contributors" or infoName == "Tags" then
								if infoName == "Contributors" and tonumber(v) then
									v = main.main:GetModule("cf"):GetName(v)
								end
								local statCount = main.infoOnAllCommands[infoName][v]
								if statCount == nil then
									--if infoName ~= "Contributors" or not isCustomCommands then
									main.infoOnAllCommands[infoName][v] = 1
									--end
								else
									main.infoOnAllCommands[infoName][v] = statCount + 1
								end
							elseif infoName == "Aliases" or infoName == "UndoAliases" then
								main.infoOnAllCommands[infoName][v] = commandName
							else
								main.infoOnAllCommands[infoName][v] = true
							end
						end
					end
				end
				main.commandRanks[commandName] = command.Rank
			end
		end
	end
	for _, command in commandsToAdd do
		processCommand(command)
	end
end




return module