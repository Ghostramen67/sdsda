--[[ Server entry point. Everything lives in ServerScriptService.Services. Systems start here and per-player
     setup (data, leaderboard, character, marker) happens as each player loads in. ]]
local Players = game:GetService("Players")
Players.CharacterAutoLoads = false -- the arena controller decides when and where characters spawn

local Services = script.Parent:WaitForChild("Services")
local PlayerData = require(Services:WaitForChild("PlayerData"))
local MarkerService = require(Services:WaitForChild("MarkerService"))
local ArenaService = require(Services:WaitForChild("ArenaService"))

PlayerData.Init()
MarkerService.Init()
ArenaService.Init()
