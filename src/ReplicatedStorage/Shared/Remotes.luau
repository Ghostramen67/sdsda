--[[ Creates remotes on the server, waits for them on the client. Usage: Remotes.Fire:FireServer(...) ]]
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EVENTS = { "Fire", "Reload", "Projectile", "Impact", "Eliminated", "Feedback", "ClearSplats", "SetFireMode" }
local FUNCTIONS = { "GetProfile", "Purchase", "Equip" }

local folder
if RunService:IsServer() then
	folder = ReplicatedStorage:FindFirstChild("Remotes")
	if not folder then
		folder = Instance.new("Folder"); folder.Name = "Remotes"; folder.Parent = ReplicatedStorage
	end
	for _, name in EVENTS do
		if not folder:FindFirstChild(name) then
			local r = Instance.new("RemoteEvent"); r.Name = name; r.Parent = folder
		end
	end
	for _, name in FUNCTIONS do
		if not folder:FindFirstChild(name) then
			local r = Instance.new("RemoteFunction"); r.Name = name; r.Parent = folder
		end
	end
	local old = folder:FindFirstChild("SelectTeam"); if old then old:Destroy() end
else
	folder = ReplicatedStorage:WaitForChild("Remotes")
end

return setmetatable({}, { __index = function(_, key) return folder:WaitForChild(key) end })
