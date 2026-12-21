--[[ Plays animations from Config.Animations. Empty ids are ignored, so you can add animations whenever you like. ]]
local Config = require(script.Parent:WaitForChild("Config"))

local AnimationPlayer = {}
local cache = setmetatable({}, { __mode = "k" })

local function animatorOf(character)
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	return hum and hum:FindFirstChildOfClass("Animator")
end

function AnimationPlayer.Play(character, name, fade)
	local id = Config.Animations[name]
	if not id or id == "" then return nil end
	local animator = animatorOf(character)
	if not animator then return nil end
	cache[animator] = cache[animator] or {}
	local track = cache[animator][name]
	if not track then
		local anim = Instance.new("Animation"); anim.AnimationId = id
		track = animator:LoadAnimation(anim)
		local s = Config.AnimationSettings[name]
		track.Priority = (s and s.Priority) or Enum.AnimationPriority.Action
		if s and s.Looped ~= nil then track.Looped = s.Looped end
		cache[animator][name] = track
	end
	track:Play(fade or 0.1)
	return track
end

function AnimationPlayer.Stop(character, name, fade)
	local animator = animatorOf(character)
	local track = animator and cache[animator] and cache[animator][name]
	if track then track:Stop(fade or 0.15) end
end

return AnimationPlayer
