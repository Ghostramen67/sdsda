local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain
local Signal = main:GetModule("Signal")
local pageChanged = Signal.new()
local activePage


-- << VARIABLES >>
local subPageOrders = {
	--["About"] = {"Info", "Updates", "Credits", "Details"};
	["About"] = {"Soon"};
	["Revenue"] = {"Soon"};
	["Commands"] = {"Commands"};
	["Boost"] = {"Buy"};
	["Moderation"] = {"Ranks", "Server Ranks", "Banland"};
	["Settings"] = {"Custom"};
}
local mainFrame = main.gui.MainFrame
local dragBar = mainFrame.DragBar
local TopBarButton = main.gui.CustomTopBar.ImageButton
local pages = mainFrame.Pages
local currentPage = pages.Home
local guiDe = true
local mainFrameClosed = Instance.new("BindableEvent")



-- << LOCAL FUNCTIONS >>
local function displayHomeArrowIcons(status)
	for a,b in pairs(mainFrame.Pages.Home:GetChildren()) do
		if b:FindFirstChild("Arrow") then
			b.Arrow.Visible = status
		end
	end
end

local function updateDragBar(specificPage, forceHideBack)
	local ourPage = specificPage or currentPage
	local hideBack = if forceHideBack ~= nil then forceHideBack else currentPage:GetAttribute("HideBack")
	local isHome = ourPage.Name == "Home"
	local homePos = UDim2.new(0.04, 0, 0.15, 0)
	if isHome then
		dragBar.Left.Title.Text = "Dashboard"
		dragBar.Left.Back.Visible = false
		dragBar.Left.Gap2.Visible = false
		dragBar.Left.Nanoblox.Visible = true
		dragBar.Left.Title.Position = homePos
		displayHomeArrowIcons(true)
	else
		if hideBack then
			dragBar.Left.Back.Visible = false
			dragBar.Left.Title.Position = homePos
			dragBar.Left.Gap2.Visible = true
		else
			dragBar.Left.Back.Visible = true
			dragBar.Left.Title.Position = UDim2.new(0.15, 0, 0.15, 0)
			dragBar.Left.Gap2.Visible = false
		end
		local pageName = ourPage.Name
		if pageName == "Boost" then
			pageName = "Unlock"
		end
		dragBar.Left.Nanoblox.Visible = false
		dragBar.Left.Title.Text = pageName --string.upper(ourPage.Name)
		displayHomeArrowIcons(false)
	end
end

-- Update searchbar
local function updateSearchbar(page, visible)
	local searchBar = page:FindFirstChild("SearchBar")
	if searchBar then
		local isVisible = visible
		if isVisible == nil then
			isVisible = searchBar.Visible
		end
		if searchBar.Visible ~= isVisible then
			searchBar.Visible = isVisible
		end
		local subPageYScale = (isVisible and 0.92) or 1
		for _, subPage in pairs(page:GetChildren()) do
			if subPage:IsA("ScrollingFrame") then
				subPage.Size = UDim2.new(1, 0, subPageYScale, 0)
			end
		end
	end
end

local function tweenPages(tweenOutPosition, tweenInPage, instantTween)
	local tweenTime
	if instantTween then
		tweenTime = 0
	else
		tweenTime = 0.3
	end
	local tweenInfoSlide = TweenInfo.new(tweenTime, Enum.EasingStyle.Quad)
	local oldPage = currentPage
	local tweenOut =  main.tweenService:Create(currentPage, tweenInfoSlide, {Position = tweenOutPosition})
	local tweenIn = main.tweenService:Create(tweenInPage, tweenInfoSlide, {Position = UDim2.new(0, 0, 0, 0)})
	if tweenInPage.Name == "Home" then
		tweenInPage.Position = UDim2.new(-1,0,0,0)
	else
		tweenInPage.Position = UDim2.new(1,0,0,0)
		if tweenInPage.Name == "Moderation" then
			spawn(function() main:GetModule("PageModeration"):UpdatePages() end)
		end
	end
	if oldPage.Name == "Home" and not instantTween then
		updateSearchbar(tweenInPage, true)
	end
	tweenInPage.Visible = true
	tweenOut:Play()
	tweenIn:Play()
	currentPage = tweenInPage
	activePage = tweenInPage.Name
	pageChanged:Fire(tweenInPage.Name)
	updateDragBar()
	tweenIn.Completed:Wait()
	oldPage.Visible = false
end


-- << SETUP >>
mainFrame.Visible = false

--Hover and select home buttons
local hovering = nil
for a,b in pairs(pages.Home:GetChildren()) do
	if b:IsA("TextButton") then
		local fade = b.Fade
		local function pressButton()
			if guiDe then
				guiDe = false
				local pageIn = pages:FindFirstChild(b.Name)
				if pageIn then
					tweenPages(UDim2.new(-1,0,0,0), pageIn)
				end
				guiDe = true
			end
		end
		local rankBlocker = b:FindFirstChild("RankBlocker")
		b.MouseButton1Click:Connect(function()
			if rankBlocker and rankBlocker.Visible then
				return
			end
			pressButton()
		end)
		b.InputBegan:Connect(function(input)
			main.tweenService:Create(fade, TweenInfo.new(0.2), {BackgroundTransparency = 0.95}):Play()
		end)
		b.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Keyboard then
				return
			end
			main.tweenService:Create(fade, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
		end)
	end
end

-- Navigate SubPages (using NavigateButtons)
local function navigateNewPage(page, oldPos, newPos, direction, instantTween)
	local tweenTime
	if instantTween then
		tweenTime = 0
	else
		tweenTime = 0.3
	end
	local tweenInfo = TweenInfo.new(tweenTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local subPageNames = subPageOrders[page.Name]
	local pageOut
	if tonumber(oldPos) then
		local reference = subPageNames[oldPos]
		pageOut = reference and page[reference]
	end
	local reference = subPageNames[newPos]
	local pageIn = reference and page[reference]
	if not pageIn then
		return
	end
	local startX
	if pageOut and pageOut:IsA("ScrollingFrame") then
		pageOut.ScrollBarImageTransparency = 1
	end
	if pageIn:IsA("ScrollingFrame") then
		pageIn.ScrollBarImageTransparency = 0
	end
	--
	updateSearchbar(page)
	--
	for i,v in pairs(subPageNames) do
		local subPage = page[v]
		if subPage ~= pageIn and subPage ~= pageOut then
			subPage.Position = UDim2.new(-2,0,subPage.Position.Y.Scale,0)
		end
	end
	--
	if direction == "Right" then
		startX = 1
	elseif direction == "Left" then
		startX = -1
	end
	local endX = startX*-1
	if page:FindFirstChild("NavigateButtons") then
		page.NavigateButtons.TextLabel.Text = pageIn.Name --string.upper(pageIn.Name)
	end
	pageIn.Position = UDim2.new(startX, 0, pageIn.Position.Y.Scale, pageIn.Position.Y.Offset)
	local tweenIn = main.tweenService:Create(pageIn, tweenInfo, {Position = UDim2.new(0,0,pageIn.Position.Y.Scale,0)})
	tweenIn:Play()
	if pageOut then
		local tweenOut = main.tweenService:Create(pageOut, tweenInfo, {Position = UDim2.new(endX,0,pageOut.Position.Y.Scale,0)})
		tweenOut:Play()
		spawn(function()
			tweenOut.Completed:Wait()
			if pageOut.Position.X.Scale == endX then
				pageOut.Position = UDim2.new(-2,0,pageOut.Position.Y.Scale,0)
			end
		end)
	end
end
for a,b in pairs(pages:GetChildren()) do
	if b:FindFirstChild("NavigateButtons") then
		local pos = 1
		local pageX = 0
		local subPages = subPageOrders[b.Name]
		for i,v in pairs(subPages) do
			local subPage = b[v]
			if i == 1 then
				b.NavigateButtons.TextLabel.Text = v --string.upper(v)
			else
				pageX = 1
			end
			subPage.Position = UDim2.new(pageX,0,subPage.Position.Y.Scale,0)
			subPage.Visible = true
		end
		for c,d in pairs(b.NavigateButtons:GetChildren()) do
			if d:IsA("TextButton") then
				d.MouseButton1Down:Connect(function()
					local oldPos = pos
					if d.Name == "Right" then
						pos = pos + 1
						if pos > #subPages then
							pos = 1
						end
					elseif d.Name == "Left" then
						pos = pos - 1
						if pos < 1 then
							pos = #subPages
						end
					end
					navigateNewPage(b, oldPos, pos, d.Name)
				end)
			end
		end
	end
end

local left = dragBar.Left
local right = dragBar.Right
local function applyCallback(button, callback)
	button.MouseButton1Down:Connect(function(...)
		if guiDe then
			guiDe = false
			callback(button)
			guiDe = true
		end
	end)
end
applyCallback(left.Back, function()
	tweenPages(UDim2.new(1,0,0,0), pages.Home)
end)
applyCallback(right.Minimise, function(button)
	if button.TextLabel.Text == "-" then
		main.tweenService:Create(pages, TweenInfo.new(0.5), {Position = UDim2.new(0,0,-0.79,0)}):Play()
		button.TextLabel.Text = "+"
	else
		pages.Parent.Visible = true
		main.tweenService:Create(pages, TweenInfo.new(0.5), {Position = UDim2.new(0,0,0.1,0)}):Play()
		button.TextLabel.Text = "-"
	end
end)
applyCallback(right.Close, function()
	module:CloseMainFrame()
end)

local CmdBar = main:GetModule("CmdBar")
local cmdbarButton = right.ToggleCmdbar
local originalTransparency = cmdbarButton.BackgroundTransparency
local function updateCmdbarToggle()
	if CmdBar.isOpen then
		cmdbarButton.BackgroundTransparency = 0.25
	else
		cmdbarButton.BackgroundTransparency = originalTransparency
	end
	local rank = main.pdata.Rank
	local isOpen = rank > 0 and activePage == "Commands" and main.device == "Computer"
	cmdbarButton.Visible = isOpen
end
applyCallback(cmdbarButton, function()
	updateCmdbarToggle()
	if CmdBar.isOpen then
		CmdBar:CloseCmdBar()
	else
		CmdBar:OpenCmdBar()
	end
	updateCmdbarToggle()
end)
CmdBar.cmdbarToggled:Connect(updateCmdbarToggle)
task.defer(function()
	local rankChanged = main:GetModule("cf"):GetRankChangedSignal()
	rankChanged:Connect(updateCmdbarToggle)
end)
pageChanged:Connect(updateCmdbarToggle)
		


-- << FUNCTIONS >>
--Open MainFrame
function module:OpenMainFrame()
	local icons = main:GetModule("TopbarIcons")
	local dashboardIcon = icons.Dashboard
	local commandsIcon = icons.Commands
	if not (commandsIcon.isEnabled and commandsIcon.isSelected) then 
		dashboardIcon:select()
	end
end
		
--Close MainFrame
function module:CloseMainFrame()
	local icons = main:GetModule("TopbarIcons") 
	icons.Dashboard:deselect()
	icons.Commands:deselect()
end
task.defer(function()
	local icons = main:GetModule("TopbarIcons") 
	icons.Dashboard:bindEvent("deselected", function()
		mainFrameClosed:Fire()
	end)
	icons.Commands:bindEvent("deselected", function()
		mainFrameClosed:Fire()
	end)
end)
module:CloseMainFrame()
updateDragBar()

--Show a specific page
local pagesWithBackDisabled = {}
function module:ShowSpecificPage(pageName, subPageName, previousPageName, previousSubPageName, forceKeepSearchBar, ignorePrompt)
	local returnToPrevious = false
	if pageName == "Boost" and subPageName == "Buy" then
		if not ignorePrompt then
			if previousPageName ~= true then
				task.defer(function()
					local cf = main:GetModule("cf")
					if not cf:HasBooster() then
						cf:PromptGamepass(main.player, "Booster")
					end
				end)
			end
			if previousPageName ~= false then
				returnToPrevious = true
			end
		end
		mainFrameClosed.Event:Once(function()
			main:GetModule("PageBooster"):OfferOnClose()
			main:GetModule("GUIs"):ShowSpecificPage("Commands")
		end)
	end
	if previousPageName then
		returnToPrevious = true
		if typeof(previousPageName) ~= "string" then
			previousPageName = nil
		end
	end
	for a,b in pairs(pages:GetChildren()) do
		if b.Name == pageName then
			local thisPage = b
			if returnToPrevious then
				local displaySearchbar = forceKeepSearchBar == true
				updateSearchbar(thisPage, displaySearchbar)
				mainFrameClosed.Event:Once(function()
					local PageCommands = main:GetModule("PageCommands")
					local currentText = PageCommands:GetSearchText()
					if currentText == "Booster" then
						PageCommands:SetSearchText("")
						main:GetModule("PageBooster"):OfferOnClose()
					end
					updateSearchbar(thisPage, true)
				end)
				if previousPageName then
					local override = dragBar.Left.Back.BackOverride
					local connection
					local function endConnection()
						if connection then
							connection:Disconnect()
							connection = nil
							override.Visible = false
							--main:GetModule("PageCommands"):SetSearchText("")
						end
					end
					override.Visible = true
					connection = override.MouseButton1Down:Connect(function()
						endConnection()
						local wasDisabled = pagesWithBackDisabled[previousPageName] == true
						module:ShowSpecificPage(previousPageName, previousSubPageName, wasDisabled, nil, nil, true)
					end)
					mainFrameClosed.Event:Once(endConnection)
					thisPage:SetAttribute("HideBack", nil)
				else
					thisPage:SetAttribute("HideBack", true)
					pagesWithBackDisabled[pageName] = true
					mainFrameClosed.Event:Once(function()
						task.wait()
						thisPage:SetAttribute("HideBack", nil)
						pagesWithBackDisabled[pageName] = nil
						updateDragBar(thisPage)
					end)
				end
				updateDragBar(thisPage)
			end
			if pageName == "Boost" and subPageName == "Buy" then
				thisPage:SetAttribute("HideBack", true)
			end
			if currentPage == b then
				b.Visible = true
				updateDragBar(thisPage)
			else
				tweenPages(UDim2.new(-1,0,0,0), b, true)
			end
			local subPages = subPageOrders[b.Name]
			if subPages then
				local oldPos
				local newPos
				for i,v in pairs(subPages) do
					local subPage = b[v]
					if subPage.Name == subPageName then
						newPos = i
					elseif subPage.Position.X.Scale == 0 then
						oldPos = i
					end
				end
				--
				if oldPos == nil then
					for i = 1, #subPages do
						if i ~= newPos then
							oldPos = i
						end
					end
				end
				--
				if pageName == "Moderation" and currentPage.Name == "Moderation" then
					spawn(function() main:GetModule("PageModeration"):UpdatePages() end)
				end
				if subPageName ~= nil then
					module:OpenMainFrame()
				end
				if b:FindFirstChild("NavigateButtons") then
					navigateNewPage(b, oldPos, newPos, "Left", true)
				end
			end
		else
			b.Visible = false	
		end
	end
	activePage = pageName
	pageChanged:Fire(pageName)
end
module:ShowSpecificPage("Home")



-- << WARNINGS >>
--CloseX
local function showLoading(warningFrame, status)
	if status then
		warningFrame.LoadingButton.Visible = true
		warningFrame.MainButton.Visible = false
	else
		warningFrame.LoadingButton.Visible = false
		warningFrame.MainButton.Visible = true
	end
end
for _, warningFrame in pairs(main.warnings:GetChildren()) do
	warningFrame.CloseX.MouseButton1Down:Connect(function()
		main.warnings.Visible = false
	end)
	local button = warningFrame:FindFirstChild("MainButton")
	if button then
		local buttonDe = true
		button.MouseButton1Down:Connect(function()
			if buttonDe then
				buttonDe = false
				if warningFrame.Name == "BuyFrame" then
					local productId = button.ProductId.Value
					local productType = button.ProductType.Value
					if productType == "Gamepass" then
						main:GetModule("cf"):PromptGamepass(main.player, productId)
					else
						main.marketplaceService:PromptPurchase(main.player, productId)
					end
				elseif warningFrame.Name == "UnBan" then
					showLoading(warningFrame, true)
					main.signals.RequestCommandModification:InvokeServer(main.pdata.Prefix.."undirectban "..warningFrame.PlrName.Text)
					main:GetModule("PageModeration"):CreateBanland()
					showLoading(warningFrame, false)
					main.warnings.Visible = false
				elseif warningFrame.Name == "PermRank" then
					showLoading(warningFrame, true)
					local userName = warningFrame.PlrName.Text
					local id = main:GetModule("cf"):GetUserId(userName)
					main.signals.RemovePermRank:InvokeServer{id, userName}
					main:GetModule("PageModeration"):CreateRanks()
					showLoading(warningFrame, false)
					main.warnings.Visible = false
				elseif warningFrame.Name == "Teleport" then
					showLoading(warningFrame, true)
					local placeId = warningFrame.MainButton.PlaceId.Value
					main.teleportService:Teleport(placeId)
					main.teleportService.TeleportInitFailed:Wait()
					showLoading(warningFrame, false)
				end
				buttonDe = true
			end
		end)
	end
end
main.warnings.Visible = false



-- << DISPLAY CERTAIN PAGES >>
function module:DisplayPagesAccordingToRank(updateCommands)
	local homePage = pages and pages:FindFirstChild("Home")
	if not homePage then
		return
	end
	for pageName, rankId in pairs(main.settings.RankRequiredToViewPage) do
		local pageButton = homePage:FindFirstChild(pageName)
		rankId = tonumber(rankId)
		if not rankId then
			rankId = 0
		end
		if pageButton then
			local rankBlocker = pageButton.RankBlocker
			if pageName ~= "About" and main.pdata.Rank < rankId then
				local rankName = main:GetModule("cf"):GetRankName(rankId)
				rankBlocker.Visible = true
				rankBlocker.Active = false
				rankBlocker.TextLabel.Text = rankName.."+"
				for _, child in pairs(rankBlocker:GetChildren()) do
					if child:IsA("GuiObject") then
						child.Visible = false
					end
				end
				if not rankBlocker:GetAttribute("WarningActive") then
					rankBlocker:SetAttribute("WarningActive", true)
					rankBlocker.MouseButton1Click:Connect(function()
						main:GetModule("Notices"):Notice("Error", main.hdAdminCoreName, `Rank '{rankName}' is required to view this page.`)
						main:GetModule("cf"):CheckPromptRank(rankId)
					end)
				end
			else
				pageButton.RankBlocker.Visible = false
			end
		end
	end
end

function module:UpdateFont()
	-- v2 is being re-written in Fusion and with inbuilt theme support
	-- this will be a gazillion times more optimal than doing this,
	-- but sometimes you have to do what you have to do when working with
	-- a 10 year old codebase
	task.defer(function()
		local count = 0
		local font = main.settings.AppFont
		if not font then
			return
		end
		local fontFace
		local fontType = typeof(font)
		if fontType == "number" then
			fontFace = Font.fromId(font)
		elseif fontType == "EnumItem" then
			fontFace = Font.fromEnum(font)
		elseif fontType == "string" then
			if not font:match("rbxasset") then
				fontFace = Font.fromName(font)
			end
		end
		if not fontFace then
			fontFace = Font.new(font)
		end
		if fontFace.Family == "rbxasset://fonts/families/SourceSansPro.json" then
			return
		end
		for _, child in pairs(main.gui:GetDescendants()) do
			if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
				local parent = child.Parent
				local parentName = parent and parent.Name
				if parentName ~= "Minimise" and parentName ~= "Close" then
					child.FontFace = fontFace
					count += 1
					if count % 20 == 0 then
						task.wait()
					end
				end
			end
		end
		main:GetModule("PageCommands"):CreateCommands()
	end)
end




-- << HIDE MENU TEMPLATES >>
local menuTemplates = main.gui.MenuTemplates
for a,b in pairs(menuTemplates:GetChildren()) do
	if b:IsA("Frame") then
		b.Visible = false
	end
end




return module