local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain
local load = main.loadModule
local cf = load("cf")
local credits = load("Credits")
local updates = load("Updates")



-- << VARIABLES >>
local pages = main.gui.MainFrame.Pages
local frame = pages.About
local info = frame.Info
local updatesFrame = frame.Updates
local creditsFrame = frame.Credits
local soon = frame.Soon


-- << LINKS AND THE V2 SECTION >>
local V1_STORE_URL = "create.roblox.com/store/asset/88440273815249/HD-Admin-v131"
local TRY_URL = "roblox.com/games/start?placeId=106966695720565"
local BANNER_IMAGE = "rbxassetid://130389915526594"
local BANNER_RATIO = 1230 / 675
local ROW_HEIGHT = 0.085 -- of the page
local GAP = 0.012 -- of the page, between rows
local soonInfo = soon.Info
do
	local list = soonInfo:FindFirstChildOfClass("UIListLayout")
	local messageFrame = soonInfo.MessageFrame
	local linkFrame = soonInfo.LinkFrame
	local versionInfo = soonInfo.VersionInfo
	if list then
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.VerticalAlignment = Enum.VerticalAlignment.Center
	end
	for order, row in pairs({versionInfo, messageFrame, linkFrame}) do
		row.LayoutOrder = order
	end

	messageFrame.Message2.Text = "✅ <b>Compliant with Oct 2026 TextChatService updates</b>"
	local gate = linkFrame.TextBox:FindFirstChildOfClass("LocalScript")
	if gate then
		gate:Destroy()
	end
	linkFrame.TextBox.Text = V1_STORE_URL

	local spacer = Instance.new("Frame")
	spacer.Name = "Spacer"
	spacer.LayoutOrder = 4
	spacer.BackgroundTransparency = 1
	spacer.Parent = soonInfo

	local announce = messageFrame:Clone()
	announce.Name = "V2Message"
	announce.LayoutOrder = 5
	announce.Message2.Text = "<b>We've released HD Admin v2 into Beta:</b>"
	announce.Parent = soonInfo

	local tryLink = linkFrame:Clone()
	tryLink.Name = "TryLink"
	tryLink.LayoutOrder = 6
	local scriptInClone = tryLink.TextBox:FindFirstChildOfClass("LocalScript")
	if scriptInClone then
		scriptInClone:Destroy()
	end
	tryLink.TextBox.Text = TRY_URL
	tryLink.Parent = soonInfo

	local banner = Instance.new("ImageLabel")
	banner.Name = "Banner"
	banner.LayoutOrder = 7
	banner.BackgroundTransparency = 1
	banner.Image = BANNER_IMAGE
	banner.ScaleType = Enum.ScaleType.Fit
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = BANNER_RATIO
	ratio.AspectType = Enum.AspectType.FitWithinMaxSize
	ratio.DominantAxis = Enum.DominantAxis.Width
	ratio.Parent = banner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = banner
	banner.Parent = soonInfo

	local rows = {versionInfo, messageFrame, linkFrame, announce, tryLink}
	local function relayout()
		local pageHeight = soonInfo.AbsoluteSize.Y
		if pageHeight <= 0 then
			return
		end
		local rowPx = math.floor(pageHeight * ROW_HEIGHT)
		local gapPx = math.max(3, math.floor(pageHeight * GAP))
		if list then
			list.Padding = UDim.new(0, gapPx)
		end
		for _, row in pairs(rows) do
			row.Size = UDim2.new(1, 0, 0, rowPx)
		end
		spacer.Size = UDim2.new(1, 0, 0, gapPx * 2)
		local used = rowPx * #rows + gapPx * 2 + gapPx * (#rows + 1)
		banner.Size = UDim2.new(1, 0, 0, math.max(rowPx * 2, pageHeight - used))
	end
	soonInfo:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
	task.defer(relayout)
end



-- << NOTIFY OF VERSION CHANGE >>
local home = pages.Home
local homeAbout = home.About
local aboutNotice = homeAbout.Notice
task.defer(function()
	local VERSION = main:GetModule("VERSION")
	local appVersion = VERSION.getAppVersion()
	local latestVersion = VERSION.getLatestVersion()
	local isUpToDate = VERSION.isUpToDate()
	local lastCheckedVersion = main.pdata.LastCheckedVersion
	local ourRank = main:GetModule("cf"):WaitForLoadedRank()
	local hasBeenNotifiedOfLatestUpdate = lastCheckedVersion == latestVersion
	local labelText = if isUpToDate then `✅  <b>{appVersion}</b> - Your HD Admin is up-to-date!` else `⚠️  <b>{appVersion}</b> - Your HD Admin requires updating`
	local labelColor = if isUpToDate then Color3.fromRGB(85, 255, 127) else Color3.fromRGB(255, 83, 83)
	local versionInfo = soonInfo.VersionInfo
	local topbarIcons = main:GetModule("TopbarIcons")
	local dashboardIcon = topbarIcons.Dashboard
	versionInfo.TextLabel.Text = labelText
	versionInfo.BackgroundColor3 = labelColor
	versionInfo.UIStroke.Color = labelColor
	if not hasBeenNotifiedOfLatestUpdate and ourRank and ourRank >= 1 and main.userInputService.KeyboardEnabled then
		if dashboardIcon then
			local Signal = main:GetModule("Signal")
			local customClearSignal = Signal.new()
			dashboardIcon:notify(customClearSignal)
			aboutNotice.Visible = true
			frame:GetPropertyChangedSignal("Visible"):Once(function()
				customClearSignal:Fire()
				aboutNotice.Visible = false
				main.signals.UpdateSavedVersion:FireServer()
			end)
		end
	end
	if not isUpToDate and ourRank == 5 then
		task.delay(2, function()
			main:GetModule("Notices"):Notice("Notice", main.hdAdminCoreName, `A new version of HD Admin is available. Enable AutoUpdate to benefit from the latest changes.`, {"CallFunctionOnClick", function()
				main:GetModule("GUIs"):ShowSpecificPage("About", "Soon")
			end})
		end)
	end
end)


-- << UPDATES >>
function module:UpdateRankName()
	
end
function module:UpdateProfileIcon()
	
end
local displayNewUpdatesFor = 86400*10.5
local template1 = updatesFrame.Template
template1.Visible = false
function module:CreateUpdates()
	cf:ClearPage(updatesFrame)
	local totalLabels = 0
	for _, updateGroup in pairs(updates) do
		local updateTime = 0
		totalLabels = totalLabels + #updateGroup
		for i,v in pairs(updateGroup) do
			local label = template1:Clone()
			if i == 1 then
				updateTime = v[1]
				label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				label.TextLabel.Text = v[2]
				label.BackgroundTransparency = 0.93
			else
				label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				label.BackgroundTransparency = 1
				if i % 2 == 0 then
					label.BackgroundTransparency -= 0.01
				end
				label.TextLabel.Text = v[1]
				if updateTime > os.time() - displayNewUpdatesFor then
					label.New.Visible = true
					label.TextLabel.Position = UDim2.new(0.16, 0,0.15, 0)
					label.TextLabel.Size = UDim2.new(0.8, 0,0.7, 0)
				end
			end
			label.Visible = true
			label.Parent = updatesFrame
		end
	end
	updatesFrame.CanvasSize = UDim2.new(0,0,0,totalLabels*template1.AbsoluteSize.Y)
end



-- << CREDITS >>
local template2 = creditsFrame.Template
template2.Visible = false
--Update contributors
function module:UpdateContributors()
	-- The Team
	--[[local groupInfo = main.hdAdminGroup.Info
	for roleName, roleInfo in pairs(groupInfo.Roles) do
		if roleInfo.Name then
			table.insert(credits[1], {})
		end
	end--]]
	
	-- Command Contributors
	local commandContriubtorsToAdd = {}
	for userName, amount in pairs(main.infoOnAllCommands.Contributors) do
		table.insert(commandContriubtorsToAdd, {userName, amount})
	end
	table.sort(commandContriubtorsToAdd, function(a,b) return a[2] > b[2] end)
	for i,v in pairs(commandContriubtorsToAdd) do
		local newRow = {v[1], {"Commands: ".. v[2]}}
		table.insert(credits[3], newRow)
	end
end
--MainFunction
function module:CreateCredits()
	cf:ClearPage(creditsFrame)
	local totalY = 0
	for _, updateGroup in pairs(credits) do
		local aspectRatio = 6
		for i,v in pairs(updateGroup) do
			local label
			if i == 1 then
				label = template1:Clone()
				aspectRatio = v[1]
				label.BackgroundTransparency = 0.93
				label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				label.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
				label.TextLabel.Text = v[2]
				label.Parent = creditsFrame
			else
				label = template2:Clone()
				label.Parent = creditsFrame
				label.UIAspectRatioConstraint.AspectRatio = aspectRatio
				label.BackgroundTransparency = 1
				if i % 2 == 0 then
					label.BackgroundTransparency -= 0.01
				end
				label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				label.PlrName.Text = v[1]
				label.PlayerImage.Image = cf:GetUserImage(cf:GetUserId(v[1]))
				local labelSizeX = label.PlayerImage.AbsoluteSize.Y
				label.PlayerImage.Size = UDim2.new(0,labelSizeX,1,0)
				for i = 1,3 do
					local descLabel = label:FindFirstChild("Desc"..i)
					if descLabel then
						local desc = v[2][i]
						if desc then
							descLabel.Text = desc
						else
							descLabel.Text = ""
						end
						local xOffset = labelSizeX*1.15
						local yScalePos
						local yScaleSize
						local yScaleSize2
						if aspectRatio <= 5 then
							yScalePos = 0.33+((i-1)*0.25)
							yScaleSize = 0.255
							yScaleSize2 = 0.31
						else
							yScalePos = 0.36+((i-1)*0.25)
							yScaleSize = 0.26 -- Size
							yScaleSize2 = 0.32 -- Pos
						end
						descLabel.Position = UDim2.new(0, xOffset, yScalePos, 0)
						descLabel.Size = UDim2.new(0.75, 0, yScaleSize, 0)
						label.PlrName.Position = UDim2.new(0, xOffset, label.PlrName.Position.Y.Scale, label.PlrName.Position.Y.Offset)
						label.PlrName.Size = UDim2.new(0.75, 0, yScaleSize2, 0)
					end
				end
			end
			label.Name = "Label"
			label.Visible = true
			totalY = totalY + label.AbsoluteSize.Y
		end
	end
	creditsFrame.CanvasSize = UDim2.new(0,0,0,totalY)
end



return module