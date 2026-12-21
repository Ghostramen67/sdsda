local module = {}


local main = _G.HDAdminMain

--Purchase and receive gamepasses
local function ownsGamepass(player, gamepassId)
	for _ = 1, 5 do
		local success, owns = pcall(function()
			return main.marketplaceService:UserOwnsGamePassAsync(player.UserId, gamepassId)
		end)
		if success and owns then
			return true
		end
		task.wait(1)
	end
	return false
end

main.marketplaceService.PromptGamePassPurchaseFinished:Connect(function(player,assetId,isPurchased)
	local pdata = main.pd[player]
	local validGamepass = main.permissions.gamepasses[tostring(assetId)]
	if validGamepass and pdata then
		if isPurchased then
			task.spawn(function()
				if not ownsGamepass(player, assetId) then
					-- Not owned as far as Roblox can tell. If it was a real purchase the
					-- join path grants it next time
					main:GetModule("cf"):Notice(player, main.hdAdminCoreName, "Purchase received. Rejoin to receive your rank if it hasn't appeared.")
					return
				end
				if not player.Parent or not main.pd[player] then
					return
				end
				pdata = main.pd[player]
				if not main:GetModule("cf"):FindValue(pdata.Gamepasses, assetId) then
					main:GetModule("PlayerData"):InsertStat(player, "Gamepasses", assetId)
				end
				main:GetModule("cf"):RankPlayerSimple(player, validGamepass.Rank)
				if not main:GetModule("cf"):FindValue(main.products, assetId) then
					main:GetModule("cf"):FormatAndFireNotice(player, "UnlockRank", main:GetModule("cf"):GetRankName(validGamepass.Rank))
				end
				main:GetModule("cf"):CheckAndRankToBooster(player, pdata, assetId)
			end)
		end
		local wasPurchased = isPurchased
		if typeof(wasPurchased) ~= "boolean" then
			wasPurchased = false
		end
		main.signals.CheckOffer:FireClient(player, wasPurchased)
	end
end)


return module