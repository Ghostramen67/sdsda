-- << RETRIEVE FRAMEWORK >>
local main = require(game:GetService("ReplicatedStorage"):WaitForChild("HDAdminSetup", 999)):GetMain(true)
--
local starterCharacter = script.Parent.HDAdminStarterCharacter
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
--local character = 

--
main:Initialize("Client")


-- << SETUP >>
main:GetModule("GUIs"):UpdateFont()
main:GetModule("PageAbout"):UpdateRankName()
main:GetModule("PageAbout"):UpdateProfileIcon()
main:GetModule("PageAbout"):CreateUpdates()
main:GetModule("PageAbout"):UpdateContributors()
main:GetModule("PageAbout"):CreateCredits()
main:GetModule("PageCommands"):CreateCommands()
main:GetModule("PageCommands"):CreateMorphs()
main:GetModule("PageCommands"):CreateDetails()
main:GetModule("PageModeration"):SetupRanks()



-- << LOAD ASSETS >>
--[[
local assetsToLoad = {main.gui}
main.contentProvider:PreloadAsync(assetsToLoad)
--]]