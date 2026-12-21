--[[ Cosmetic gear: team jerseys and masks. Masks come from ServerStorage.Prototypes.Masks.<Id> (replace with your models). ]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local GearService = {}
local JERSEY_PARTS = { "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "RightUpperArm", "RightLowerArm", "Torso", "Left Arm", "Right Arm" }
local PANTS_PARTS = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot", "Left Leg", "Right Leg" }

function GearService.ApplyJersey(character, teamName)
	local team = Config.Teams[teamName]
	if not team then return end
	for _, name in JERSEY_PARTS do
		local p = character:FindFirstChild(name)
		if p and p:IsA("BasePart") then p.Color = team.Rgb end
	end
	for _, name in PANTS_PARTS do
		local p = character:FindFirstChild(name)
		if p and p:IsA("BasePart") then p.Color = Color3.fromRGB(30, 30, 34) end
	end
end

function GearService.ApplyMask(player)
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	if not head then return end
	local old = char:FindFirstChild("Mask"); if old then old:Destroy() end
	local profile = PlayerData.Get(player)
	local id = profile and profile.EquippedMask or "Standard"
	local def = Config.Masks[id] or Config.Masks.Standard
	local protos = ServerStorage:FindFirstChild("Prototypes")
	local folder = protos and protos:FindFirstChild("Masks")
	local template = folder and (folder:FindFirstChild(id) or folder:FindFirstChild("Standard"))
	if not template then return end
	local mask = template:Clone()
	mask.Name = "Mask"
	for _, d in mask:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false; d.CanCollide = false; d.Massless = true
			if d:GetAttribute("Tint") then d.Color = def.Color end
		end
	end
	mask:PivotTo(head.CFrame * CFrame.new(0, 0.02, -0.02))
	local primary = mask.PrimaryPart or mask:FindFirstChildWhichIsA("BasePart")
	local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = primary; w.Parent = primary
	mask.Parent = char
end

function GearService.Apply(player, teamName)
	local char = player.Character
	if not char then return end
	GearService.ApplyJersey(char, teamName)
	GearService.ApplyMask(player)
end

return GearService
