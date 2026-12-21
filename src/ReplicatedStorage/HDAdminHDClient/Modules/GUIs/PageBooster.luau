--[[

When a user purchases a gamepass you sell through HD Admin,
it will also recommend HD Admin's donation accessory, which
you receive 40% of, and HD Admin 30%.

The revenue from this not only increases your games revenue,
it provides an income for HD Admin so that we can continue
to build a better application and provide regular updates.
A large portion of this revenue is also invested into
open-source projects for the Roblox community.

For example, we're using this income to:

	1. 	Regularly update HD Admin:
		https://devforum.roblox.com/t/hd-admin-updates/3446058
		
	2. 	Invest into open-source initiatives like TopbarPlus:
		https://devforum.roblox.com/t/topbarplus/1017485
		
	3.	Re-write and re-build HD Admin from the ground up with
		modern programming practices and tools. Hop into #announcements
		of our community server to see some previews:
		https://www.roblox.com/communities/4676369/HD-Admin

Please also become familiar with HD Admin's license:
https://github.com/nanoblox/hd-admin/blob/main/LICENSE.md

If there's any changes you'd like to make to HD Admin don't
hesitate to get in touch with us via the social links of the model:
https://create.roblox.com/store/asset/857927023/HD-Admin

Many thanks for your support,

Ben, ForeverHD

--]]



-- LOCAL
local main = _G.HDAdminMain
local module = {}
local frame = main.gui.MainFrame.Pages["Boost"]
local page = frame.Buy
local banner = page.Banner
local buttons = banner.Buttons
local unlock = buttons.Unlock
local unlocked = buttons.Unlocked
local unlockLabel = unlock.TextLabel
local discountBanner = banner.Fade.Discount
local discountCounter = discountBanner.Counter
local discountLabel = unlock.Discount
local isDiscount = false
local OFFER_TIME = 900 -- 15 minutes
local ORIGINAL_PRICE = 599
local OFFER_PRICE = 479
local startedOffer = false
local realOfferStartTime = nil
local checkDebounce = true
local function getOfferStartTime(updateOnServer)
	local success, offerStartTime = pcall(function()
		return main.signals.RetrieveOfferStartTime:InvokeServer(updateOnServer)
	end)
	if success then
		realOfferStartTime = offerStartTime
		return offerStartTime
	end
	return nil
end
function module:UpdateBoostStatus(ownsBoost)
	local ChatHandler = main:GetModule("ChatHandler")
	ChatHandler:DecideWelcomePrompt(ownsBoost)
end
function module:OfferOnClose()
	if realOfferStartTime == nil and checkDebounce then
		checkDebounce = false
		module:CheckOffer(false, true)
		task.delay(0.2, function()
			checkDebounce = true
		end)
	end
end
function module:CheckOffer(wasPurchased, useDefaultMessage)
	local offerStartTime = getOfferStartTime(false) or 0
	local offerValid
	local function updatePage()
		local timeNow = os.time()
		local timeRemaining = offerStartTime + OFFER_TIME - timeNow
		offerValid = timeNow - offerStartTime <= OFFER_TIME and not unlocked.Visible
		discountBanner.Visible = offerValid
		discountLabel.Visible = offerValid
		unlockLabel.Text = (offerValid and OFFER_PRICE) or ORIGINAL_PRICE
		if offerValid and not startedOffer then
			task.spawn(function()
				startedOffer = true
				for i = timeRemaining, 0, -1 do
					local digitialRemaining = string.format("%02i:%02i", math.floor(i / 60), i % 60)
					discountCounter.Text = "<b>"..digitialRemaining.."</b>"
					if unlocked.Visible then
						break
					end
					task.wait(1)
				end
				discountBanner.Visible = false
				discountLabel.Visible = false
				unlockLabel.Text = ORIGINAL_PRICE
			end)
		end
	end
	updatePage()
	
	--[[
		
		Disabling these violates the HD Admin LICENSE:
		https://github.com/nanoblox/hd-admin/blob/main/LICENSE.md
		
		If you would like to discuss changes to this, message
		``foreverhd`` via the Social Links below:
		https://create.roblox.com/store/asset/857927023/HD-Admin
		
		For more info please read the comment at the top of this module
		
	]]
	
	local noticeMessage = nil
	if not unlocked.Visible then
		if wasPurchased == true and (offerValid or offerStartTime == 0) then
			noticeMessage = "Get 20% off more commands. Click to view."
		elseif wasPurchased == false and (offerValid or offerStartTime == 0 or useDefaultMessage == true) then
			noticeMessage = "Get 20% off Chat Commands. Click to view."
		elseif useDefaultMessage == true or typeof(wasPurchased) == "boolean" then
			noticeMessage = "Unlock bonus Chat Commands. Click to view."
		end
	end
	if noticeMessage then
		main:GetModule("Notices"):Notice("Notice", "System", noticeMessage, {"CallFunctionSpecialOnClick", function()
			offerStartTime = getOfferStartTime(true)
			updatePage()
			main:GetModule("GUIs"):ShowSpecificPage("Boost", "Buy", nil, nil, nil, true)
		end})
	end
end
local function updateBuyVisible(forceTrue)
	local ownsBoost = forceTrue or main.modules.cf:HasBooster()
	unlock.Visible = not ownsBoost
	unlocked.Visible = ownsBoost
	local ChatHandler = main:GetModule("ChatHandler")
	if ownsBoost then
		ChatHandler:GenerateChatCommands()
	end
	if forceTrue then
		module:UpdateBoostStatus(ownsBoost)
	end
end
task.defer(updateBuyVisible)
task.defer(module.UpdateBoostStatus)
task.defer(module.CheckOffer)
unlock.MouseButton1Down:Connect(function()
	main.modules.cf:PromptGamepass(main.player, "Booster")
end)
main.marketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
	if player == main.player and (passId == main.products.Booster or passId == main.products.Donor) and wasPurchased then
		updateBuyVisible(true)
	end
end)
main.marketplaceService.PromptBulkPurchaseFinished:Connect(function(player, status, results)
	if player == main.player and status == Enum.MarketplaceBulkPurchasePromptStatus.Completed then
		local validId1 = tostring(main.accessories.Booster)
		local validId2 = tostring(main.accessories.Booster2)
		local items = results.Items
		local doesMatch = false
		if items then
			for _, item in pairs(items) do
				local stringId = tostring(item.id)
				if (stringId == validId1 or stringId == validId2) and item.status == Enum.MarketplaceItemPurchaseStatus.Success then
					doesMatch = stringId
					break
				end
			end
		end
		if doesMatch then
			updateBuyVisible(true)
			main.signals.BulkPurchaseFinished:FireServer(doesMatch)
			main:GetModule("Notices"):Notice("Notice", "System", "Successfully purchased Chat Command! Click to use.", {"OpenCommands", "Booster"})
		end
	end
end)


-- View button
local view = buttons.View.TextButton
function module:ShowBoostCommands()
	main:GetModule("GUIs"):ShowSpecificPage("Commands", "Commands", "Boost", "Buy")
	main:GetModule("PageCommands"):SetSearchText("Booster")
end
view.MouseButton1Down:Connect(function()
	module:ShowBoostCommands()
end)


return module