local module = {}


-- << RETRIEVE FRAMEWORK >>
local main = _G.HDAdminMain



-- << VARIABLES >>
local screen_changing = 0
local initialised = false
local framesToAdapt = {
	[main.gui.MainFrame] = 0.78;
	[main.gui.MenuTemplates.Template5] = 0.78;
	[main.gui.MenuTemplates.Template6] = 0.78;
	[main.gui.MenuTemplates.Template7] = 0.78;
	[main.gui.MenuTemplates.Template9] = 0.78;
	[main.gui.MenuTemplates.Template10] = 1.17;
	[main.gui.MenuTemplates.Template11] = 1.17;
	[main.gui.MenuTemplates.Template12] = 0.78;
	[main.gui.MenuTemplates.Template16] = 0.78;
	--[main.gui.MenuTemplates.Template13] = 2;
	}
local deviceFrameSizes = {
	["Phone"] = 0.9;
	["PhoneVertical"] = 0.5;
	["Tablet"] = 0.7;
	["TabletVertical"] = 0.6;
	["Computer"] = 0.6;
	}



-- << LOCAL FUNCTIONS >>
local function updateUIs()
	local frameSize = deviceFrameSizes["Computer"]
	local playerGui = main.gui.Parent
	local isVertical = main.gui.AbsoluteSize.Y > main.gui.AbsoluteSize.X
	local isMobile = main.device == "Mobile"
	local isVerticalMobile = isVertical and isMobile
	if isMobile then
		if main.tablet then
			frameSize = deviceFrameSizes["Tablet"]
			if isVertical then
				frameSize = deviceFrameSizes["TabletVertical"]
			end
		else
			frameSize = deviceFrameSizes["Phone"]
			if isVertical then
				frameSize = deviceFrameSizes["PhoneVertical"]
			end
		end
	end
	for frame, aspectRatio in pairs(framesToAdapt) do
		local currentFrameSize = frameSize
		if aspectRatio > 1 then
			currentFrameSize = frameSize/1.5
		end
		frame.Position = UDim2.new(0,0,(1-currentFrameSize)/2,0)
		frame.Size = UDim2.new(0,0,currentFrameSize,0)
		local absoluteX = frame.AbsoluteSize.Y * aspectRatio
		local customYScalePos = frame:GetAttribute("CustomYScalePos")
		local yScalePos = (not isVerticalMobile and customYScalePos) or 0.5
		frame.Position = UDim2.new(yScalePos, -absoluteX/2, frame.Position.Y.Scale, frame.Position.Y.Offset)
		frame.Size = UDim2.new(0, absoluteX, frame.Size.Y.Scale, frame.Size.Y.Offset)
	end
end

local function screenChanged()
	screen_changing = screen_changing + 1
	wait(0.5)
	screen_changing = screen_changing - 1
	if screen_changing == 0 then
		-----------
		updateUIs()
		-----------
		main:GetModule("PageAbout"):CreateCredits()
	end
end



-- << SETUP >>
main.gui.Changed:Connect(function(prop)
	if prop == "AbsoluteSize" then
		screenChanged()
	end
end)
updateUIs()



return module