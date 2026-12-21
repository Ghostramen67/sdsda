-- LOCAL
local main = _G.HDAdminMain
local playerGui = main.playerGui
local replicatedStorage = game:GetService("ReplicatedStorage")
local hdDirectory = replicatedStorage:FindFirstChild("HDAdmin")
local topbarPlus = hdDirectory and hdDirectory:FindFirstChild("Topbar+")

-- This allows for backwards compatibility with v1 until Nanoblox is released
if topbarPlus then
	local iconController = require(topbarPlus.IconController)
	local hdIcon = iconController:createIcon("HDAdmin", 4882428756, 0)
	hdIcon:setToggleMenu(main.gui.MainFrame)
	local commandsIcon = iconController:createIcon("HDCommands", 81506631564371, 0)
	return {
		Dashboard = hdIcon,
		Commands = commandsIcon,
	}
end

-- Now use TopbarPlus as normal
local topbarPlus = main.client.Assets.Icon
local mainFrame = main.gui.MainFrame
local Icon = require(topbarPlus)
local hdIcon = Icon.new()
	:setImage(139559302589584, "deselected")
	:setImage(90888779036359, "selected")
	:setImageScale(0.45, "deselected")
	:setImageScale(0.45, "selected")
	:bindToggleItem(mainFrame)
	:setOrder(0)
	--:setRight()
	:setEnabled(false)

local commandsIcon = Icon.new()
	:setImage(81506631564371, "deselected")
	:setImage(111054392340110, "selected")
	:setImageScale(0.55, "deselected")
	:setImageScale(0.55, "selected")
	:bindEvent("selected", function()
		task.defer(function()
			mainFrame.Visible = true
			main:GetModule("GUIs"):ShowSpecificPage("Commands", "Commands", true, nil, true)
		end)
	end)
	:bindEvent("deselected", function()
		mainFrame.Visible = false
	end)
	--:setRight()
	:setOrder(0)
	:setEnabled(false)
	

return {
	Dashboard = hdIcon,
	Commands = commandsIcon,
}