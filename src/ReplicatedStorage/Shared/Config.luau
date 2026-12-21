--[[ =========================================================================
	CENTRAL CONFIG - every tunable number, sound slot and animation slot lives here.
	Leave "" for anything you have not made yet; empty slots are skipped safely.
============================================================================ ]]
local Config = {}

Config.Game = { Title = "TOURNAMENT PAINTBALL", Mode = "X-BALL" }

Config.Match = {
	Length = 420,              -- live seconds per match (7:00)
	LobbyCountdown = 10,       -- seconds after the first player steps on a pad
	GetReadyTime = 5,          -- countdown before every point
	PointEndDelay = 4,
	ResultsTime = 6,           -- winner banner shown before everyone is sent back to the lobby
	MaxPerTeam = 5,
	PadCapacity = 3,           -- people per join pad (2 pads per team)
	BotsFillEmptyTeam = true,  -- practice bots stand in for an empty team
	BotsPerTeam = 3,
	FriendlyFire = false,
	ScoreOnWipe = false, -- eliminating everyone does NOT score; survivors must touch the enemy buzzer pad.        -- team scores when every opponent has been hit
	PointsToWin = 5, -- first team to 5 points wins the match;         -- set a number to end the match early
	Buzzer = { Enabled = true, HoldTime = 0.4, ArmDelay = 3 }, -- hit the enemy buzzer to score (X-Ball)
}

-- YOU fill these in. Every value defaults to 0 so nothing is awarded until you decide.
Config.Rewards = {
	XP =    { Participation = 0, Win = 0, Loss = 0, PerElimination = 0, PerPointWon = 0 },
	Coins = { Participation = 0, Win = 0, Loss = 0, PerElimination = 0, PerPointWon = 0 },
}

Config.Levels = {
	MaxLevel = 100,
	XPForLevel = function(level) return 100 + (level - 1) * 50 end, -- XP needed to go from `level` to `level + 1`
}

Config.Movement = {
	RunSpeed = 18, SprintSpeed = 26, CrouchSpeed = 8,
	Stamina = { Max = 100, Drain = 33.4, Regen = 22, RegenDelay = 0.8, MinToSprint = 15 }, -- sprint lasts 3 seconds (100 / 33.4); refills in about 4.5s after a short delay
	Slide = { Speed = 34, Duration = 0.85, Cooldown = 1.4, StaminaCost = 12, MinSpeed = 18, CameraOffset = Vector3.new(0, -2.3, 0) },
	CrouchOffset = Vector3.new(0, -1.6, 0),
	Dive = { Speed = 30, Up = 15, Duration = 0.85, Recover = 0.4, Cooldown = 2.5, StaminaCost = 25, MinSpeed = 18, CameraOffset = Vector3.new(0, -2.8, 0) }, --  (slot for later)
}

Config.Teams = {
	Blue = { Color = BrickColor.new("Bright blue"), Rgb = Color3.fromRGB(54, 120, 235) },
	Red = { Color = BrickColor.new("Bright red"), Rgb = Color3.fromRGB(232, 60, 60) },
}

-- Add arenas here, then run the arena builder (or duplicate an Arena folder in Workspace.Arenas).
Config.Arenas = {
	{ Id = "Arena1", Name = "DESERT SPEEDBALL", Layout = "Speedball", Theme = "Desert" },
	{ Id = "Arena2", Name = "PRO FIELD", Layout = "Pro", Theme = "Turf" },
}

Config.Ballistics = { Drag = 0.45, MaxFlightTime = 3, BallRadius = 0.2 }
-- Camera kick: per-marker `Recoil = Vector2.new(pitchDegrees, yawJitterDegrees)`. Basic stays 0 (no kick).
Config.Camera = { RecoilRecovery = 12 }

-- Snap / lean (hold Q or E). Shots come from the leaned camera, so you can peek and snap-shoot from a bunker.
Config.Lean = { Amount = 1.5, Roll = 9, Speed = 12 }

-- Exhibition AI (like the game's Exhibition mode). Bots take cover, peek and shoot back.
Config.Bots = {
	Enabled = true, MoveSpeed = 12, Reaction = 0.65, Spread = 3.2, SightRange = 150,
	FireInterval = 0.14, BurstMin = 3, BurstMax = 6, BurstPause = 0.7, BuzzerDelay = 25,
}

-- Masks (gear). Prototype models live in ServerStorage.Prototypes.Masks.<Id> - replace them with your own.
Config.Masks = {
	Standard = { Name = "Standard Mask", Price = 0, Color = Color3.fromRGB(24, 24, 28) },
	Crimson = { Name = "Crimson Mask", Price = 200, Color = Color3.fromRGB(150, 20, 32) },
	Arctic = { Name = "Arctic Mask", Price = 300, Color = Color3.fromRGB(224, 224, 230) },
}
Config.MaskOrder = { "Standard", "Crimson", "Arctic" }

Config.Paint = {
	MaxSplats = 90,
	SplatTextures = {},        -- optional decal asset ids; when filled, they replace the procedural splat
	FloorBreakChance = 0,      -- 0 = balls that hit the floor always bounce and stay
	GroundBalls = { Enabled = true, BounceHeight = 0.2, BounceTime = 0.3, RollDistance = { 0.4, 1.2 }, Max = 500 }, -- they stay forever (oldest removed past Max)
}

--[[ Paintball types. Add yours here; players unlock/equip them in the loadout.
	Color / SplatTexture / TrailColor / SpeedMult are read by the gameplay scripts. ]]
Config.Paintballs = {
	Standard = { Name = "Standard", Price = 0, Color = Color3.fromRGB(232, 222, 48), SpeedMult = 1, SplatTexture = "", TrailColor = nil },
	Pink = { Name = "Hot Pink", Price = 200, Color = Color3.fromRGB(255, 80, 150), SpeedMult = 1, SplatTexture = "", TrailColor = nil },
	Cyan = { Name = "Ice Cyan", Price = 200, Color = Color3.fromRGB(70, 220, 255), SpeedMult = 1, SplatTexture = "", TrailColor = nil },
}
Config.PaintballOrder = { "Standard", "Pink", "Cyan" }

--[[ SOUND SLOTS - paste "rbxassetid://..." ]]
Config.Sounds = {
	Shot = "", ShotRamp = "", Empty = "", LowAmmo = "", Reload = "", ReloadEnd = "",
	BunkerHit = "", SurfaceHit = "", NetHit = "", FloorBounce = "", SplatPlayer = "",
	Hit = "",          -- you hit an opponent
	GotHit = "",       -- you were hit
	Eliminated = "",
	CountdownTick = "", CountdownGo = "",
	PointWin = "", PointLose = "", MatchWin = "", MatchLose = "",
	Slide = "", SprintStart = "", Footstep = "", BuzzerPress = "",
	PadJoin = "", PadLeave = "", UIClick = "", LevelUp = "",
	Whistle = "", Horn = "", FireModeSwitch = "", HandSwap = "", Lean = "", Dive = "", BotShot = "",
}

--[[ ANIMATION SLOTS - paste "rbxassetid://..." (R15). Played on the local character's Animator. ]]
Config.Animations = {
	Reload = "", FireLeft = "", FireRight = "", Slide = "", Crouch = "", Dive = "",
	Eliminated = "", Ready = "", Countdown = "", Win = "", Lose = "", HandSwap = "", Idle = "",
	-- locomotion loops: played automatically while you stand / run / sprint / crouch
	Run = "", Sprint = "", CrouchIdle = "", CrouchWalk = "", LeanLeft = "", LeanRight = "", FireModeSwitch = "",
}
Config.AnimationSettings = { -- optional per-animation overrides
	Slide = { Priority = Enum.AnimationPriority.Action4 },
	Eliminated = { Priority = Enum.AnimationPriority.Action4 },
	Countdown = { Looped = true },
	Crouch = { Looped = true },
	Idle = { Looped = true, Priority = Enum.AnimationPriority.Idle },
	Run = { Looped = true, Priority = Enum.AnimationPriority.Movement },
	Sprint = { Looped = true, Priority = Enum.AnimationPriority.Movement },
	CrouchIdle = { Looped = true, Priority = Enum.AnimationPriority.Movement },
	CrouchWalk = { Looped = true, Priority = Enum.AnimationPriority.Movement },
}

--[[ Markers. Model: ServerStorage.Markers.<Id> (falls back to Basic).
	Ramp = { MinDelay, Steps, Window } makes the fire rate climb while the trigger is pulled quickly (10.5 BPS = 0.095). ]]
Config.Markers = {
	Basic = {
		Name = "Basic Marker", Price = 0, Desc = "Reliable starter marker.",
		Hopper = 200, Total = 400, ReloadTime = 2.4, FireDelay = 0.22, Speed = 240, Gravity = 0.28, Lifetime = 3,
		Spread = 1.2, MoveSpread = 2.0, SprintSpread = 3.0, SlideSpread = 2.5, CrouchMult = 0.7, ShotSpread = 0.06, MaxHeat = 8,
		Recoil = Vector2.zero,
	},
	Tactical = {
		Name = "Tactical Marker", Price = 600, Desc = "Ramping trigger, flatter shots.",
		Hopper = 200, Total = 600, ReloadTime = 2.0, FireDelay = 0.14, Speed = 270, Gravity = 0.24, Lifetime = 3,
		Spread = 1.0, MoveSpread = 1.8, SprintSpread = 2.6, SlideSpread = 2.2, CrouchMult = 0.7, ShotSpread = 0.07, MaxHeat = 8,
		Ramp = { MinDelay = 0.11, Steps = 8, Window = 0.4 }, Recoil = Vector2.new(0.35, 0.12),
	},
	Elite = {
		Name = "Elite Marker", Price = 1500, Desc = "Tournament 10.5 BPS ramping.",
		Hopper = 250, Total = 800, ReloadTime = 1.7, FireDelay = 0.13, Speed = 300, Gravity = 0.2, Lifetime = 3,
		Spread = 0.8, MoveSpread = 1.6, SprintSpread = 2.4, SlideSpread = 2.0, CrouchMult = 0.65, ShotSpread = 0.08, MaxHeat = 9,
		Ramp = { MinDelay = 0.095, Steps = 10, Window = 0.4 }, Recoil = Vector2.new(0.5, 0.18),
	},
}
Config.MarkerOrder = { "Basic", "Tactical", "Elite" }

Config.Skins = {
	Default = { Name = "Stealth Black", Price = 0, Color = Color3.fromRGB(28, 28, 32) },
	Aqua = { Name = "Aqua", Price = 150, Color = Color3.fromRGB(0, 170, 200) },
	Crimson = { Name = "Crimson", Price = 150, Color = Color3.fromRGB(190, 30, 45) },
	Lime = { Name = "Toxic Lime", Price = 250, Color = Color3.fromRGB(120, 210, 40) },
	Gold = { Name = "Champion Gold", Price = 500, Color = Color3.fromRGB(230, 180, 40) },
}
Config.SkinOrder = { "Default", "Aqua", "Crimson", "Lime", "Gold" }

Config.LowAmmoThreshold = 40
Config.PodSize = 100 -- the pod counter in the HUD shows reserve paintballs / PodSize

function Config.GetFireDelay(stats, consecutive, mode)
	if mode == "Semi" then return stats.FireDelay end
	local ramp = stats.Ramp
	if not ramp then return stats.FireDelay end
	local a = math.clamp(consecutive / ramp.Steps, 0, 1)
	return stats.FireDelay + (ramp.MinDelay - stats.FireDelay) * a
end

return Config
