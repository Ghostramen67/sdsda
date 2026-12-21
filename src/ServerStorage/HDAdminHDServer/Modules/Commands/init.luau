local main = _G.HDAdminMain
local settings = main.settings
local BundleUtility = main:GetModule("BundleUtility")
local RegisterBundleCommand = BundleUtility.register
local cf = main:GetModule("cf")
local TextChatUtility = main:GetModule("TextChatUtility")
local verifyCanUpdate = TextChatUtility.verifyCanUpdate
local verifiedRank = 1 --(verifyCanUpdate() and 0) or 1


local module = {
	
	----------------------------------- (1) VIP COMMANDS -----------------------------------
	{
		Name = "emotes";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "Displays the emotes menu";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main.signals.CreateEmotesMenu:FireClient(plr)
		end;
		--
	};


	-----------------------------------
	{
		Name = "emote";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Dance"};
		Description = "Plays the given emote or selects a random one from the emotesMenu";
		Contributors = {"ForeverHD"};
		ClientCommandToActivate = true;
		IsAnimation = true;
		ClientCommandCaller = "dance";
		CanUndo = true;
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player", "EmoteNameOrId"};
		Function = function(speaker, args)
			local plr = args[1]
			local givenName = args[2]
			main:GetModule("cf"):RunEmote(plr, givenName)
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):StopAnimations(plr)
		end;
		--
	};


	-----------------------------------
	
	cf:CreateSoundEmoteCommand("aura", {emoteId = 79795305221612, anchor = true, particles = "AuraParticles", localSoundId = 1836763934, volume = 0.6});
	cf:CreateSoundEmoteCommand("helicopter", {emoteId = 110553756436163, soundId = 132629684548138, volume = 0.25});
	cf:CreateSoundEmoteCommand("plane", {emoteId = 134913783169182, soundId = 72366538392902, volume = 0.4});
	cf:CreateSoundEmoteCommand("tank", {emoteId = 85076031433488, soundId = 8213082259, volume = 0.55});
	cf:CreateSoundEmoteCommand("car", {emoteId = 115407270129592, soundId = 5830439961, volume = 0.8});
	cf:CreateSoundEmoteCommand("ratDance", {emoteId = 83606297144428, bundleId = 1598818, groupExclusive = true, --[[bundleProperties = {HatAccessory = 140149417591336},--]] isDance = true, localSoundId = 112903678064836, volume = 0.8, startTime = 18});
	cf:CreateSoundEmoteCommand("cuteSit", {emoteId = 129668542320076, ignoreVoice = true}),
	cf:CreateSoundEmoteCommand("fakeDeath", {bundleProperties = {Head = 76018488308272}, emoteId = 107498554725527, ignoreVoice = true, soundId = 79348298352567, volume = 0.75, playOnce = true});
	cf:CreateSoundEmoteCommand("hide", {emoteId = 84868707350198, playOnce = true, ignoreVoice = true});
	cf:CreateSoundEmoteCommand("box", {emoteId = 73500261613116, playOnce = true, ignoreVoice = true, soundId = 85730811347567, volume = 0.7});
	cf:CreateSoundEmoteCommand("dog", {emoteId = 84198855496510, ignoreVoice = true, soundId = {4064828797, 4064874742, 4064885665}, volume = 0.5, playOnce = true});
	cf:CreateSoundEmoteCommand("worm", {emoteId = 108956933782219, bundleId = 394523, groupExclusive = true, soundId = 9119560688, volume = 0.3});
	cf:CreateSoundEmoteCommand("takeTheL", {emoteId = 75633408126191, isDance = true, localSoundId = 1840443935, volume = 0.8, startTime = 11.1});
	cf:CreateSoundEmoteCommand("fryDance", {clearAccessories = true, isDance = true, bundleProperties = {--[[Shirt = 887977581, Pants = 685516474, --]]Head = 15093053680, HatAccessory = 95980053615304}, emoteId = 124799741487022, volume = 0.75, localSoundId = {72920812093264, 135862064486942}});
	--cf:CreateSoundEmoteCommand("californiaGurls", {emoteId = 00000, isDance = true, volume = 0.75, localSoundId = 00000}); --electropop
	cf:CreateSoundEmoteCommand("phase", {emoteId = 79653736088166, ignoreVoice = true, groupExclusive = true, soundId = 9125516670, volume = 0.4, speed = 2});

	-----------------------------------
	{
		Name = "ice";
		Aliases	= {};
		UndoAliases = {"thaw"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args, self)
			local plr = args[1]
			local previousCFrame = args[2]
			local itemName = "FreezeBlock"
			local hrp = main:GetModule("cf"):GetHRP(plr)
			local humanoid = main:GetModule("cf"):GetHumanoid(plr)
			local char = plr.Character
			if main.pd[plr].Items[itemName] == nil and hrp then
				local item = main.server.Assets.FreezeBlock:Clone()
				item.Name = plr.Name.."'s "..itemName
				item.CanCollide = false
				main.pd[plr].Items[itemName] = item
				char.PrimaryPart = char.HumanoidRootPart
				local previousHead = char:GetAttribute("PreviousHeadId")
				local desc = main:GetModule("cf"):GetDescription(plr)
				if not previousHead and desc then
					char:SetAttribute("PreviousHeadId", desc.Head)
				end
				local dynamicHeads = {132855169242647, 92366739937004, 15046070721, 139399623574323, 18731068680, 98817764899949}
				local headId = dynamicHeads[math.random(1,#dynamicHeads)]
				task.defer(function()
					main:GetModule("MorphHandler"):ChangeProperty(plr, "Head", headId)
				end)
				local hrpCFrame
				local function updateBlock()
					hrpCFrame = hrp.CFrame
					item.CFrame = hrpCFrame * CFrame.new(0, 0.8, 0)
					main.signals.UpdateIceBlock:FireAllClients({item, hrp})
				end
				if previousCFrame then
					hrp.CFrame = previousCFrame
					task.wait()
				end
				main:GetModule("cf"):AnchorModel(char, true)
				item.Parent = workspace
				updateBlock()
				task.delay(0.01, updateBlock)
				plr.CharacterAdded:Once(function()
					if item.Parent then
						main:GetModule("cf"):UnFreeze(args)
						task.wait()
						self.Function(speaker, {plr, hrpCFrame}, self)
					end
				end)
			end
		end;
		UnFunction = function(speaker, args)
			main:GetModule("cf"):UnFreeze(args)
		end;
		--
	};


	-----------------------------------
	{
		Name = "jail";
		Aliases	= {"jailCell","jc"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local itemName = "JailCell"
			local head = main:GetModule("cf"):GetHead(plr)
			if main.pd[plr].Items[itemName] == nil and head then
				local item = main.server.Assets[itemName]:Clone()
				item.Name = plr.Name.."'s "..itemName
				item.PrimaryPart = item.Union
				item:SetPrimaryPartCFrame(head.CFrame * CFrame.new(0,-0.2,0))
				main.pd[plr].Items[itemName] = item
				item.Parent = workspace
				main:GetModule("Extensions"):SetupItem(plr, itemName)
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local itemName = "JailCell"
			local item = main.pd[plr].Items[itemName]
			if item then
				main.pd[plr].Items[itemName] = nil
				item:Destroy()
			end
		end;
		--
	};


	-----------------------------------
	
	RegisterBundleCommand("Buffify", 594200, {Rank = 1, RemoveBodyParts = {"Head"}}),
	RegisterBundleCommand("Wormify", 394523, {Rank = 1}),
	RegisterBundleCommand("Chibify", 6470, {Rank = 1}),
	RegisterBundleCommand("Plushify", 3416, {Rank = 1, RemoveBodyParts = {"Head"}, ScaleHead = 1.15}),
	RegisterBundleCommand("Freakify", 1186597, {Rank = 1}),
	RegisterBundleCommand("Frogify", 386731, {Rank = 1}),
	RegisterBundleCommand("Spongify", 393419, {Rank = 1}),
	RegisterBundleCommand("Bigify", 455999, {Rank = 1}),
	RegisterBundleCommand("Creepify", 946396, {Rank = 1}),
	RegisterBundleCommand("Dinofy", 369985, {Rank = 1, IgnoreAccessories = {"Hair"}}),
	RegisterBundleCommand("Fatify", 637696, {Rank = 1}),
	--
	-----------------------------------
	{
		Name = "size";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"HeadSize", "CharSize"};
		Description = "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player", "Scale3"};
		Function = function(speaker, args)
			local plr = args[1]
			local size = args[2]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {DepthScale = 1*size, HeightScale = 1*size, WidthScale = 1*size, HeadScale = 1*size})
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {DepthScale = 1, HeightScale = 1, WidthScale = 1, HeadScale = 1})
		end;
		--
	};


	-----------------------------------
	{
		Name = "glass";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Material"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local char = plr.Character
			if char then
				main:GetModule("cf"):SetFakeBodyParts(char, {Color = Color3.fromRGB(255, 255, 255), Material = Enum.Material.Glass, Transparency = 0.5})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ClearFakeBodyParts(plr.Character)
		end;
		--
	};


	-----------------------------------
	{
		Name = "neon";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Material"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local char = plr.Character
			if char then
				main:GetModule("cf"):SetFakeBodyParts(char, {Color = Color3.fromRGB(180, 180, 180), Material = Enum.Material.Neon, Transparency = 0})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ClearFakeBodyParts(plr.Character)
		end;
		--
	};


	-----------------------------------
	{
		Name = "shine";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Material"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local char = plr.Character
			if char then
				main:GetModule("cf"):SetFakeBodyParts(char, {Reflectance = 0, Material = Enum.Material.Neon, Transparency = 0.5})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ClearFakeBodyParts(plr.Character)
		end;
		--
	};


	-----------------------------------
	{
		Name = "ghost";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Material"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local char = plr.Character
			if char then
				main:GetModule("cf"):SetFakeBodyParts(char, {Reflectance = 0, Color = Color3.fromRGB(255, 255, 255), Material = Enum.Material.SmoothPlastic, Transparency = 0.7})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ClearFakeBodyParts(plr.Character)
		end;
		--
	};


	-----------------------------------
	{
		Name = "gold";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Material"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local char = plr.Character
			if char then
				main:GetModule("cf"):SetFakeBodyParts(char, {Reflectance = 0.5, Color = Color3.fromRGB(255, 176, 0), Material = Enum.Material.SmoothPlastic, Transparency = 0})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ClearFakeBodyParts(plr.Character)
		end;
		--
	};


	-----------------------------------
	{
		Name = "spin";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "Number"};
		Function = function(speaker, args)
			local plr = args[1]
			local number = args[2]
			if number == 0 then
				number = 14
			end
			local head = main:GetModule("cf"):GetHead(plr)
			if head then
				local spin1 = head:FindFirstChild("HDAdminSpin1")
				local spin2 = head:FindFirstChild("HDAdminSpin2")
				if not spin1 then
					spin1 = Instance.new("BodyAngularVelocity")
					spin1.MaxTorque = Vector3.new(300000, 300000, 300000)
					spin1.P = 300
					spin1.Name = "HDAdminSpin1"
					spin1.Parent = head
					spin2 = Instance.new("BodyGyro")
					spin2.MaxTorque = Vector3.new(400000, 0, 400000)
					spin2.D = 500
					spin2.P = 300
					spin2.Name = "HDAdminSpin2"
					spin2.Parent = head
				end
				spin1.AngularVelocity = Vector3.new(0,number,0)
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local head = main:GetModule("cf"):GetHead(plr)
			if head then
				local spin1 = head:FindFirstChild("HDAdminSpin1")
				local spin2 = head:FindFirstChild("HDAdminSpin2")
				if spin1 then
					spin1:Destroy()
					spin2:Destroy()
				end
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "bigHead";
		Aliases	= {"bhead"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"HeadSize"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ChangeProperty(plr, "HeadScale", 1.75)
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			BundleUtility.unapply(plr)
		end;
		--
	};


	-----------------------------------
	{
		Name = "smallHead";
		Aliases	= {"shead"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"HeadSize"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ChangeProperty(plr, "HeadScale", 0.7)
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			BundleUtility.unapply(plr)
		end;
		--
	};
	
	-----------------------------------
	{
		Name = "dwarf";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"HeadSize", "CharSize"};
		Description = "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local size = 1
			main:GetModule("MorphHandler"):ChangeProperties(plr, {DepthScale = 0.75*size, HeightScale = 0.5*size, WidthScale = 0.75*size, HeadScale = 1.4*size})
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {DepthScale = 1, HeightScale = 1, WidthScale = 1, HeadScale = 1})
		end;
		--
	};


	-----------------------------------
	{
		Name = "giantDwarf";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"HeadSize", "CharSize"};
		Description = "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local size = 3
			main:GetModule("MorphHandler"):ChangeProperties(plr, {DepthScale = 0.75*size, HeightScale = 0.5*size, WidthScale = 0.65*size, HeadScale = 1.4*size})
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {DepthScale = 1, HeightScale = 1, WidthScale = 1, HeadScale = 1})
		end;
		--
	};


	-----------------------------------
	{
		Name = "squash";
		Aliases	= {"flat", "flatten"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {HeightScale = 0.1, HeadScale = 0.5})
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {HeightScale = 1, HeadScale = 1})
		end;
		--
	};


	-----------------------------------
	{
		Name = "width";
		Aliases	= {"wScale", "widthScale"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"CharWidth"};
		Description = "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player", "Scale2"};
		Function = function(speaker, args)
			local plr = args[1]
			local number = args[2]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {WidthScale = number})
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {WidthScale = 1})
		end;
		--
	};


	-----------------------------------
	{
		Name = "fat";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"CharWidth"};
		Description = "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {WidthScale = 2, DepthScale = 1.5})
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {WidthScale = 1, DepthScale = 1})
		end;
		--
	};


	-----------------------------------
	{
		Name = "thin";
		Aliases	= {"skinny"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"CharWidth"};
		Description = "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {WidthScale = 0.2, DepthScale = 0.2})
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("MorphHandler"):ChangeProperties(plr, {WidthScale = 1, DepthScale = 1})
		end;
		--
	};


	-----------------------------------
	{
		Name = "fire";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):CreateEffect(plr, "Fire")
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):RemoveEffect(plr, "Fire")
		end;
		--
	};


	-----------------------------------
	{
		Name = "smoke";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):CreateEffect(plr, "Smoke")
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):RemoveEffect(plr, "Smoke")
		end;
		--
	};


	-----------------------------------
	{
		Name = "sparkles";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):CreateEffect(plr, "Sparkles")
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):RemoveEffect(plr, "Sparkles")
		end;
		--
	};


	-----------------------------------
	{
		Name = "jump";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local humanoid = main:GetModule("cf"):GetHumanoid(plr)
			if humanoid then
				humanoid.Jump = true
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "sit";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local humanoid = main:GetModule("cf"):GetHumanoid(plr)
			if humanoid then
				humanoid.Sit = true
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "invisible";
		Aliases	= {"invis"};
		UndoAliases = {"visible"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			if plr.Character then
				main:GetModule("cf"):SetTransparency(plr.Character, 1)
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			if plr.Character then
				main:GetModule("cf"):SetTransparency(plr.Character, 0)
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "paint";
		Aliases	= {"color","colour",};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "Color"};
		Function = function(speaker, args)
			local plr = args[1]
			local color = args[2]
			if plr.Character then
				main:GetModule("MorphHandler"):ClearProperty(plr, "Shirt")
				main:GetModule("MorphHandler"):ClearProperty(plr, "Pants")
				main:GetModule("MorphHandler"):ChangeAllBodyColors(plr, color)
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			BundleUtility.unapply(plr)
		end;
		--
	};


	-----------------------------------
	{
		Name = "material";
		Aliases	= {"mat","surface",};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Material"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "Material"};
		Function = function(speaker, args)
			local plr = args[1]
			local material = args[2]
			local char = plr.Character
			if char then
				main:GetModule("cf"):SetFakeBodyParts(char, {Material = material})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ClearFakeBodyParts(plr.Character)
		end;
		--
	};


	-----------------------------------
	{
		Name = "reflectance";
		Aliases	= {"ref","shiny"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Material"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "Number"};
		Function = function(speaker, args)
			local plr = args[1]
			local number = args[2]
			local char = plr.Character
			if char then
				main:GetModule("cf"):SetFakeBodyParts(char, {Reflectance = number})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ClearFakeBodyParts(plr.Character)
		end;
		--
	};


	-----------------------------------
	{
		Name = "transparency";
		Aliases	= {"trans",};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"Material"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "Number2"};
		Function = function(speaker, args)
			local plr = args[1]
			local number = args[2]
			local char = plr.Character
			if char then
				main:GetModule("cf"):SetFakeBodyParts(char, {Transparency = number})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ClearFakeBodyParts(plr.Character)
		end;
		--
	};


	-----------------------------------
	{
		Name = "nightVision";
		Aliases	= {"nv"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		CanUndo = true;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		ClientCommand = true;
		--
	};


	-----------------------------------
	{
		Name = "laserEyes";
		Aliases	= {"le", "lazerEyes"};
		Prefixes = {settings.Prefix, settings.ChatPrefix, settings.UniversalPrefix};
		Rank = verifiedRank;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "This command is sold separately to support the development of this admin panel.";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "Color"};
		ClientCommandToActivate = true;
		ReplicationEffect = true;
		PreFunction = function(speaker, args)
			local plr = args[1]
			local productId = main.products.LaserEyes
			if not(main.marketplaceService:UserOwnsGamePassAsync(plr.UserId, productId) or main.marketplaceService:UserOwnsGamePassAsync(plr.UserId, main.products.Donor)) then
				task.defer(function()
					main:GetModule("cf"):PromptGamepass(plr, productId)
				end)
				return "Abort"
			end
			local pdata = main.pd[plr]
			local head = main:GetModule("cf"):GetHead(plr)
			local humanoid = main:GetModule("cf"):GetHumanoid(plr)
			if head and pdata and humanoid then
				local color = args[2]
				if color then
					main:GetModule("PlayerData"):ChangeStat(plr, "LaserColor", color)
				end
				local char = head.Parent
				for _, instance in pairs(char:GetChildren()) do
					if instance:GetAttribute("HDAdminLaser") then
						instance:Destroy()
					end
				end
				local laserGroup = main.server.Assets.LaserGroup:Clone()
				local laserTarget = laserGroup.HDLaserTarget
				local leftEye = laserGroup.HDLeftEye
				local rightEye = laserGroup.HDRightEye
				for a,b in pairs(laserTarget:GetDescendants()) do
					if b:IsA("Beam") then
						b.Color = ColorSequence.new(pdata.LaserColor)
					end
				end
				for a,b in pairs(leftEye:GetChildren()) do
					if b:IsA("Part") then
						b.Color = pdata.LaserColor
					end
				end
				for a,b in pairs(rightEye:GetChildren()) do
					if b:IsA("Part") then
						b.Color = pdata.LaserColor
					end
				end
				for a,b in pairs(laserGroup:GetChildren()) do
					if b:IsA("Accessory") then
						humanoid:AddAccessory(b)
					else
						b.Parent = char
					end
					b:SetAttribute("HDAdminLaser", true)
				end
				local tweenTime = 2
				main.tweenService:Create(leftEye.Handle, TweenInfo.new(tweenTime), {Transparency = 0}):Play()
				main.tweenService:Create(rightEye.Handle, TweenInfo.new(tweenTime), {Transparency = 0}):Play()
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local head = main:GetModule("cf"):GetHead(plr)
			if head then
				local char = head.Parent
				for _, instance in pairs(char:GetChildren()) do
					if instance:GetAttribute("HDAdminLaser") then
						instance:Destroy()
					end
				end
			end
		end;
		--
	};

	-----------------------------------
	{
		Name = "ping";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "Returns your ping (latency) in ms";
		Contributors = {"ForeverHD", "Exo_Byte"};
		--
		Args = {"Player"};
		ClientCommand = true;
		--
	};


	-----------------------------------
	
	{
	Name = "cmdbar";
	Aliases	= {"commandBar"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	ClientCommand = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "cmdbar2";
	Aliases	= {"commandBar2"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	ClientCommandToActivate = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "refresh";
	Aliases	= {"re"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "Clears all effects and loops from the player";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		for commandName, people in pairs(main.functionsInLoop) do
			if people[plr] then
				main.functionsInLoop[commandName][plr] = nil
			end
		end
		local originalCFrame
		local head = main:GetModule("cf"):GetHead(plr)
		if head then
			originalCFrame = head.CFrame
		end
		plr:LoadCharacter()
		local head = plr.Character:WaitForChild("Head")
		if originalCFrame then
			head.CFrame = originalCFrame
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "respawn";
	Aliases	= {"res"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		plr:LoadCharacter()
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "shirt";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "AssetId"};
	Function = function(speaker, args)
		local plr = args[1]
		local id = args[2]
		if id == 0 then
			id = 10663383736
		end
		main:GetModule("MorphHandler"):ChangeProperty(plr, "Shirt", id)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "pants";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "AssetId"};
	Function = function(speaker, args)
		local plr = args[1]
		local id = args[2]
		if id == 0 then
			id = 10577469597
		end
		main:GetModule("MorphHandler"):ChangeProperty(plr, "Pants", id)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "hat";
	Aliases	= {"accessory"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "AssetId"};
	Function = function(speaker, args)
		local plr = args[1]
		local id = args[2]
		main:GetModule("MorphHandler"):AddAccessory(plr, id)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "clearHats";
	Aliases	= {"clrHats", "clearAccessories", "clrAccessories", "removeHats", "removeAccessories",};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		main:GetModule("MorphHandler"):ClearAccessories(plr)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "face";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "AssetId"};
	Function = function(speaker, args)
		local plr = args[1]
		local id = args[2]
		main:GetModule("MorphHandler"):ChangeProperty(plr, "Face", id)
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "head";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "AssetId"};
		Function = function(speaker, args)
			local plr = args[1]
			local id = args[2]
			main:GetModule("MorphHandler"):ChangeProperty(plr, "Head", id)
		end;
		--
	};


	-----------------------------------
	{
	Name = "warp";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = true;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	ClientCommand = true;
	Function = function(speaker, args)
		wait(7.5)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "blur";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	CanUndo = true;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Number"};
	ClientCommand = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "hideGuis";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	ClientCommand = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "showGuis";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	ClientCommand = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "freeze";
	Aliases	= {"anchor"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		if plr and plr.Character then
			main:GetModule("cf"):AnchorModel(plr.Character, true)
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		if plr and plr.Character then
			main:GetModule("cf"):AnchorModel(plr.Character, false)
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "name";
	Aliases	= {"fakeName"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Text"};
	Function = function(speaker, args)
		local plr = args[1]
		local text = args[2]
		if not text then
			text = "Example Fake Name"
		end
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			main.signals.Notice:FireClient(plr, {main.hdAdminCoreName, `Updated display name to '{text}'`})
			humanoid.DisplayName = text
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			local displayName = plr.DisplayName
			main.signals.Notice:FireClient(plr, {main.hdAdminCoreName, `Reset display name to '{displayName}'`})
			humanoid.DisplayName = displayName
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "hideName";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			main.signals.Notice:FireClient(plr, {main.hdAdminCoreName, `Your display name has been hidden from other players`})
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			main.signals.Notice:FireClient(plr, {main.hdAdminCoreName, `Your display name is now visible to other players`})
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "bodyTypeScale";
	Aliases	= {"btScale"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	RequiresRig = Enum.HumanoidRigType.R15;
	--
	Args = {"Player", "Scale"};
	Function = function(speaker, args)
		local plr = args[1]
		local number = args[2]
		main:GetModule("MorphHandler"):ChangeProperties(plr, {BodyTypeScale = number})
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		main:GetModule("MorphHandler"):ChangeProperties(plr, {BodyTypeScale = 0.3})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "depth";
	Aliases	= {"dScale", "depthScale"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	RequiresRig = Enum.HumanoidRigType.R15;
	--
	Args = {"Player", "Scale2"};
	Function = function(speaker, args)
		local plr = args[1]
		local number = args[2]
		main:GetModule("MorphHandler"):ChangeProperties(plr, {DepthScale = number})
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		main:GetModule("MorphHandler"):ChangeProperties(plr, {DepthScale = 1})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "headSize";
	Aliases	= {"headScale"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Groups = {"HeadSize"};
	Description = "";
	Contributors = {"ForeverHD"};
	RequiresRig = Enum.HumanoidRigType.R15;
	--
	Args = {"Player", "Scale2"};
	Function = function(speaker, args)
		local plr = args[1]
		local number = args[2]
		main:GetModule("MorphHandler"):ChangeProperties(plr, {HeadScale = number})
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		main:GetModule("MorphHandler"):ChangeProperties(plr, {HeadScale = 1})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "height";
	Aliases	= {"hScale", "heightScale"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	RequiresRig = Enum.HumanoidRigType.R15;
	--
	Args = {"Player", "Scale"};
	Function = function(speaker, args)
		local plr = args[1]
		local number = args[2]
		main:GetModule("MorphHandler"):ChangeProperties(plr, {HeightScale = number})
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		main:GetModule("MorphHandler"):ChangeProperties(plr, {HeightScale = 1})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "hipHeight";
	Aliases	= {"hip"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--RequiresRig = Enum.HumanoidRigType.R15;
	--
	Args = {"Player", "Scale"};
	Function = function(speaker, args)
		local plr = args[1]
		local number = args[2]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			humanoid.HipHeight = number
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			main:GetModule("MorphHandler"):UpdateHipHeight(plr.Character)
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "potatoHead";
		Aliases	= {"phead"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"HeadSize"};
		Description = "";
		Contributors = {"ForeverHD"};
		RequiresRig = Enum.HumanoidRigType.R15;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local MorphHandler = main:GetModule("MorphHandler")
			MorphHandler:ChangeProperty(plr, "Head", 14917727535)
			MorphHandler:ChangeProperty(plr, "HeadScale", 3)
			task.defer(function()
				MorphHandler:ClearAccessories(plr)
				local neck = main:GetModule("cf"):GetNeck(plr)
				if neck then
					cf:SetNeckOffset(neck, cf:GetNeckOffset(neck) * CFrame.Angles(0, 0, math.rad(90)) * CFrame.new(0.5, -0.9, 0))
				end
			end)
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			BundleUtility.unapply(plr)
		end;
		--
	};


	-----------------------------------
	{
	Name = "char";
	Aliases	= {"become"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "UserId"};
	Function = function(speaker, args)
		local plr = args[1]
		local userId = args[2]
		main:GetModule("MorphHandler"):BecomeTargetPlayer(plr, userId)
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local userId = plr.UserId
		main:GetModule("MorphHandler"):BecomeTargetPlayer(plr, userId)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "morph";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "This is now deprecated and only uses morphs by the game developer";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Morph"};
	Function = function(speaker, args)
		local plr = args[1]
		local morph = args[2]
		if morph then
			main:GetModule("MorphHandler"):Morph(plr, morph)
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "view";
	Aliases	= {"watch","spectate"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	ClientCommand = true;
	FireToSpeaker = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "bundle";
	Aliases	= {"package"};
	Prefixes = {settings.Prefix};
	Rank = 1;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "BundleId"};
	Function = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		local bundleId = args[2]
		main:GetModule("MorphHandler"):ApplyBundle(humanoid, bundleId)
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "forceField";
		Aliases	= {"ff"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):CreateEffect(plr, "ForceField")
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):RemoveEffect(plr, "ForceField")
		end;
		--
	};

	-----------------------------------
	{
		Name = "cmds";
		Aliases	= {"commands"};
		Prefixes = {settings.Prefix};
		Rank = 1;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			main.signals.ShowCommands:FireClient(speaker, {"", true, true})
		end;
		--
	};


	-----------------------------------
	
	
	
	
	
	
	
	
	----------------------------------- (2) MOD COMMANDS -----------------------------------
	{
	Name = "h";
	Aliases	= {"hint"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	SpecialColors = true;
	--
	Args = {"Text"};
	Function = function(speaker, args, self)
		--
		local hType = "Standard"
		local mDesc = args[1] or ""
		if mDesc == "" or mDesc == " " then
			mDesc = "Empty message"
		end
		local hDesc = speaker.Name..": "..mDesc
		local hDescColor = self.SpecialColor
		if not hDescColor then
			hDescColor = Color3.fromRGB(255,255,255)
		end
		--
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Hint:FireClient(plr, {hType, hDesc, hDescColor})
		end
		wait(main:GetModule("cf"):GetMessageTime(hDesc))
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "fly";
	Aliases	= {"flight"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	CanUndo = true;
	Tags = {"fun"};
	Groups = {"Flight"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Speed"};
	ClientCommandToActivate = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "fly2";
	Aliases	= {"flight2"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	CanUndo = true;
	Tags = {"fun"};
	Groups = {"Flight"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Speed"};
	ClientCommandToActivate = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "noclip";
	Aliases	= {};
	UndoAliases = {"clip"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	CanUndo = true;
	Tags = {};
	Groups = {"Flight"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Speed"};
	ClientCommandToActivate = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "noclip2";
	Aliases	= {"flight2"};
	UndoAliases = {"clip2"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	CanUndo = true;
	Tags = {};
	Groups = {"Flight"};
	Description = "Similar to the original noclip, however other clients can see you whilst noclipping.";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Speed"};
	ClientCommandToActivate = true;
	--
	};
	
	
	-----------------------------------
	{
	Name = "speed";
	Aliases	= {"ws", "walkSpeed"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Groups = {"WalkSpeed"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Number4"};
	Function = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			humanoid.WalkSpeed = args[2]
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			humanoid.WalkSpeed = main.starterPlayer.CharacterWalkSpeed
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "fast";
		Aliases	= {"ws", "walkSpeed"};
		Prefixes = {settings.Prefix};
		Rank = 2;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"WalkSpeed"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local humanoid = main:GetModule("cf"):GetHumanoid(plr)
			if humanoid then
				humanoid.WalkSpeed = 50
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local humanoid = main:GetModule("cf"):GetHumanoid(plr)
			if humanoid then
				humanoid.WalkSpeed = main.starterPlayer.CharacterWalkSpeed
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "slow";
		Aliases	= {"ws", "walkSpeed"};
		Prefixes = {settings.Prefix};
		Rank = 2;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"WalkSpeed"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local humanoid = main:GetModule("cf"):GetHumanoid(plr)
			if humanoid then
				humanoid.WalkSpeed = 5
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			local humanoid = main:GetModule("cf"):GetHumanoid(plr)
			if humanoid then
				humanoid.WalkSpeed = main.starterPlayer.CharacterWalkSpeed
			end
		end;
		--
	};


	-----------------------------------
	{
	Name = "jumpHeight";
	Aliases	= {"jumpPower", "jp", "jh"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Groups = {"JumpPower"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Number"};
	Function = function(speaker, args)
		local plr = args[1]
		local value = args[2]
		main:GetModule("cf"):SetJumpHeight(plr, value)
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local value = args[2]
		main:GetModule("cf"):SetJumpHeight(plr, main.starterPlayer.CharacterJumpHeight)
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "superJump";
		Aliases	= {"sJump"};
		Prefixes = {settings.Prefix};
		Rank = 2;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"JumpPower"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):SetJumpHeight(plr, 100)
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):SetJumpHeight(plr, main.starterPlayer.CharacterJumpHeight)
		end;
		--
	};


	-----------------------------------
	{
		Name = "heavyJump";
		Aliases	= {"hJump"};
		Prefixes = {settings.Prefix};
		Rank = 2;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Groups = {"JumpPower"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):SetJumpHeight(plr, 3)
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):SetJumpHeight(plr, main.starterPlayer.CharacterJumpHeight)
		end;
		--
	};


	-----------------------------------
	{
		Name = "danceCommands";
		Override = "/commands";
		Aliases	= {};
		Prefixes = {settings.Prefix, settings.ChatPrefix, settings.UniversalPrefix};
		Rank = 0;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		DisableChatUndo = true;
		IgnoreDisplay = true;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			main.signals.ShowCommands:FireClient(speaker, {"Booster", true, false})
		end;
		--
	};


	-----------------------------------
	{
		Name = "boost";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 0;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		DisableChatUndo = true;
		IgnoreDisplay = true;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			main.signals.ShowPage:FireClient(speaker, {"Boost", "Buy"})
		end;
		--
	};


	-----------------------------------
	{
	Name = "health";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Number"};
	Function = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			local newHealth = args[2]
			if newHealth < 1 then
				newHealth = 1
			end
			humanoid.MaxHealth = newHealth
			humanoid.Health = newHealth
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "heal";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			humanoid.Health = humanoid.MaxHealth
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "god";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			humanoid.MaxHealth = math.huge
			humanoid.Health = humanoid.MaxHealth
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			humanoid.MaxHealth = 100
			humanoid.Health = humanoid.MaxHealth
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "damage";
	Aliases	= {"dmg"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Number3"};
	Function = function(speaker, args)
		local plr = args[1]
		local humanoid = main:GetModule("cf"):GetHumanoid(plr)
		if humanoid then
			humanoid:TakeDamage(args[2])
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "kill";
	Aliases	= {"die", "commitNotAlive"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = true;
	Tags = {"Abusive"};
	Description = "Kills the player.";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		local char = plr.Character
		if char then
			char:BreakJoints()
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "teleport";
	Aliases	= {"tp"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	Teleport = true;
	--
	Args = {"Player", "Individual"};
	Function = function(speaker, args)
		local plrsToTeleport = args[1]
		local targetPlr = args[2]
		main:GetModule("cf"):TeleportPlayers(plrsToTeleport, targetPlr)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "bring";
	Aliases	= {"br"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	Teleport = true;
	--
	Args = {"Player", "Individual"};
	Function = function(speaker, args)
		local plrsToTeleport = args[1]
		local targetPlr = args[2]
		main:GetModule("cf"):TeleportPlayers(plrsToTeleport, targetPlr)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "to";
	Aliases	= {"br"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	Teleport = true;
	--
	Args = {"Player", "Individual"};
	Function = function(speaker, args)
		local plrsToTeleport = {speaker}
		local targetPlr = args[1][1]
		main:GetModule("cf"):TeleportPlayers(plrsToTeleport, targetPlr)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "apparate";
	Aliases	= {"ap", "skip"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "Teleports the player x studs forward (8 default)";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Studs"};
	Function = function(speaker, args)
		local plr = args[1]
		local studs = -((args[2] ~= 0 and args[2]) or 8)
		local head = main:GetModule("cf"):GetHead(plr)
		if head then
			head.CFrame = head.CFrame * CFrame.new(0,0,studs)
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "handTo";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		if speaker.Character then
			local plr = args[1]
			local tool = speaker.Character:FindFirstChildOfClass("Tool")
			if tool ~= nil and tool.Name ~= "Building Tools" then
				tool:Clone().Parent = plr.Backpack
				speaker.Character.Humanoid:UnequipTools()
				tool:Destroy()
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "give";
	Aliases	= {"tool"};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Tools"};
	Function = function(speaker, args)
		local plr = args[1]
		if plr.Character then
			local tools = args[2]
			for i,v in pairs(tools) do
				v:Clone().Parent = plr.Backpack
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "sword";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		if plr.Character then
			local swordClone = main.server.Tools.Sword:Clone()
			swordClone.Parent = plr.Backpack
			swordClone.SwordScript.Disabled = false
			swordClone.MouseIcon.Disabled = false
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "gear";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD", "ProbableAI"};
	--
	Args = {"Player", "AssetId"};
	Function = function(speaker, args)
		local plr = args[1]
        local gearId = args[2]
        local pdata = main.pd[plr]
        if main:GetModule("cf"):FindValue(main.settings.GearBlacklist, gearId) and pdata and pdata.Rank < main.settings.IgnoreGearBlacklist then
            main:GetModule("cf"):FormatAndFireError(speaker, "GearBlacklist", gearId)
            return
        end

        local ProductInfo = main:GetModule("cf"):GetProductInfo(gearId, Enum.InfoType.Asset)
        if not ProductInfo or ProductInfo.AssetTypeId ~= 19 then
            return main:GetModule("cf"):FormatAndFireError(speaker, "GearBlacklist", gearId)
        end

        local success, model = pcall(function() return(main.insertService:LoadAsset(gearId)) end)
        if success then
            local tool = model:FindFirstChildOfClass("Tool")
            if tool then
                tool.Parent = plr.Backpack
            end
            model:Destroy()
        end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "explode";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		local hrp = main:GetModule("cf"):GetHRP(plr)
		if hrp then
			local explosion = Instance.new("Explosion")
			explosion.Position = hrp.Position
			explosion.Parent = plr.Character
			explosion.DestroyJointRadiusPercent = 0
			plr.Character:BreakJoints()
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "title";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Groups = {"Title"};
	Description = "";
	Contributors = {"ForeverHD"};
	SpecialColors = true;
	--
	Args = {"Player", "Text"};
	Function = function(speaker, args, self)
		local plr = args[1]
		local color = self.SpecialColor
		if not color then
			color = Color3.fromRGB(255,255,255)
		end
		local text = args[2]
		if not text then
			text = "Title"
		end
		local head = main:GetModule("cf"):GetHead(plr)
		if head then
			local titleName = "HDAdminTitle"
			local title = head:FindFirstChild(titleName)
			if not title then
				title = main.server.Assets.Title:Clone()
				title.Name = titleName
				title.Parent = head
			end
			title.TextLabel.Text = text
			title.TextLabel.TextColor3 = color
			local h,s,v = color:ToHSV()
			title.TextLabel.TextStrokeColor3 = Color3.fromHSV(h, s, v*0.2)
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local head = main:GetModule("cf"):GetHead(plr)
		if head then
			local title = head:FindFirstChild("HDAdminTitle")
			if title then
				title:Destroy()
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "fling";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 2;
	RankLock = false;
	Loopable = true;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local speakerHrp = main:GetModule("cf"):GetHRP(speaker)
		local plr = args[1]
		local plrHrp = main:GetModule("cf"):GetHRP(plr)
		local plrHumanoid = main:GetModule("cf"):GetHumanoid(plr)
		if speakerHrp and plrHrp and plrHumanoid then
			local flingDistance = 50--math.random(14,20)
			local speakerPos = speakerHrp.Position
			local plrPos = plrHrp.Position
			local bodyPosition = Instance.new("BodyPosition")
			bodyPosition.MaxForce = Vector3.new(10000000, 10000000, 10000000)
			bodyPosition.Name = "HDAdminFlingBP"
			bodyPosition.D = 450
			bodyPosition.P = 10000
			if plr == speaker then
				plrPos = (plrHrp.CFrame * CFrame.new(0,0,-4)).p
			end
			local direction = (plrPos - speakerPos).Unit
			bodyPosition.Position = plrPos + Vector3.new(direction.X, 1.4, direction.Z) * flingDistance
			--
			local spin = Instance.new("BodyAngularVelocity")
			spin.MaxTorque = Vector3.new(300000, 300000, 300000)
			spin.P = 300
			spin.AngularVelocity = Vector3.new(10, 10 ,10)
			spin.Name = "HDAdminFlingSpin"
			spin.Parent = plrHrp
			main.debris:AddItem(spin, 0.1)
			--
			bodyPosition.Parent = plrHrp
			main.debris:AddItem(bodyPosition, 0.1)
			plrHumanoid.PlatformStand = true
			task.wait(5)
			plrHumanoid.PlatformStand = false

		end
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "r15";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 2;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):ConvertCharacterToRig(plr, "R15")
			task.defer(function()
				BundleUtility.unapply(plr)
			end)
		end;
		--
	};


	-----------------------------------
	{
		Name = "r6";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 2;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):ConvertCharacterToRig(plr, "R6")
			task.defer(function()
				BundleUtility.unapply(plr)
			end)
		end;
		--
	};


	-----------------------------------
	
	
	
	
	
	
	
	
	
	
	
	----------------------------------- (3) ADMIN COMMANDS -----------------------------------
	{
		Name = "chatTag";
		Aliases	= {"ctag"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "SingleText", "ColorInput"};
		Function = function(speaker, args)
			local plr = args[1]
			local text = args[2] or "ExampleTag"
			local color = args[3] or Color3.fromRGB(255, 85, 127)
			if text then
				plr:SetAttribute("ChatTag", text)
			end
			if color then
				plr:SetAttribute("ChatTagColor", color)
			end
			if color or text then
				plr:SetAttribute("HDChatConfigEnabled", true)
			end
			if plr == speaker then
				main.signals.Notice:FireClient(speaker, {main.hdAdminCoreName, "Updated chat tag!"})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			plr:SetAttribute("ChatTag", nil)
			plr:SetAttribute("ChatTagColor", nil)
			if plr == speaker then
				main.signals.Notice:FireClient(speaker, {main.hdAdminCoreName, "Reset chat tag!"})
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "chatTagColor";
		Aliases	= {"tagColor"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "ColorInput"};
		Function = function(speaker, args)
			local plr = args[1]
			local color = args[2] or Color3.fromRGB(255, 170, 127)
			if color then
				plr:SetAttribute("HDChatConfigEnabled", true)
				plr:SetAttribute("ChatTagColor", color)
			end
			if plr == speaker then
				main.signals.Notice:FireClient(speaker, {main.hdAdminCoreName, "Updated chat tag color!"})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			plr:SetAttribute("ChatTagColor", nil)
			if plr == speaker then
				main.signals.Notice:FireClient(speaker, {main.hdAdminCoreName, "Reset chat tag color!"})
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "chatName";
		Aliases	= {"cname"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "SingleText", "ColorInput"};
		Function = function(speaker, args)
			local plr = args[1]
			local text = args[2] or "FakeName"
			local color = args[3] or Color3.fromRGB(85, 255, 127)
			if text then
				plr:SetAttribute("ChatName", text)
			end
			if color then
				plr:SetAttribute("ChatNameColor", color)
			end
			if text or color then
				plr:SetAttribute("HDChatConfigEnabled", true)
			end
			if plr == speaker then
				main.signals.Notice:FireClient(speaker, {main.hdAdminCoreName, "Updated chat name!"})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			plr:SetAttribute("ChatName", nil)
			plr:SetAttribute("ChatNameColor", nil)
			if plr == speaker then
				main.signals.Notice:FireClient(speaker, {main.hdAdminCoreName, "Reset chat name!"})
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "chatNameColor";
		Aliases	= {"nameColor"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player", "ColorInput"};
		Function = function(speaker, args)
			local plr = args[1]
			local color = args[2] or Color3.fromRGB(130, 222, 255)
			if color then
				plr:SetAttribute("HDChatConfigEnabled", true)
				plr:SetAttribute("ChatNameColor", color)
			end
			if plr == speaker then
				main.signals.Notice:FireClient(speaker, {main.hdAdminCoreName, "Updated chat name color!"})
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			plr:SetAttribute("ChatNameColor", nil)
			if plr == speaker then
				main.signals.Notice:FireClient(speaker, {main.hdAdminCoreName, "Reset chat name color!"})
			end
		end;
		--
	};


	-----------------------------------
	{
	Name = "m";
	Aliases	= {"message"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	SpecialColors = true;
	--
	Args = {"Text"};
	Function = function(speaker, args, self)
		--
		local mType = "Standard"
		local mTitle = "Message from "..speaker.Name
		local mSubTitle = main:GetModule("cf"):GetRankName(main.pd[speaker].Rank)
		local mDesc = args[1] or ""
		if mDesc == "" or mDesc == " " then
			mDesc = "Empty message"
		end
		local mDescColor = self.SpecialColor
		if not mDescColor then
			mDescColor = Color3.fromRGB(255,255,255)
		end
		--
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Message:FireClient(plr, {speaker, mType, mTitle, mSubTitle, mDesc, mDescColor})
		end
		wait(main:GetModule("cf"):GetMessageTime(mDesc))
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "systemMessage";
		Aliases	= {"systemChat", "systemChat", "sc"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Text"};
		Function = function(speaker, args)
			local text = args[1]
			if text == "" or text == " " then
				text = "Example System Message"
			end
			if #text > 0 then
				main.signals.SystemMessage:FireAllClients(text)
			end
		end;
		--
	};


	-----------------------------------
	{
	Name = "serverMessage";
	Aliases	= {"sm", "smessage"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Text"};
	Function = function(speaker, args)
		--
		local mType = "Server"
		local mTitle = "Server Message"
		local mSubTitle = main:GetModule("cf"):GetRankName(main.pd[speaker].Rank)
		local mDesc = args[1] or "Empty message"
		local mDescColor = Color3.fromRGB(255,255,255)
		--
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Message:FireClient(plr, {speaker, mType, mTitle, mSubTitle, mDesc, mDescColor})
		end
		wait(main:GetModule("cf"):GetMessageTime(mDesc))
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "serverHint";
	Aliases	= {"sh", "shint"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--f"
	Args = {"Text"};
	Function = function(speaker, args)
		--
		local hType = "Server"
		local hDesc = "Server: "..args[1]
		local hDescColor = Color3.fromRGB(255,255,255)
		--
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Hint:FireClient(plr, {hType, hDesc, hDescColor})
		end
		wait(main:GetModule("cf"):GetMessageTime(hDesc))
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "countdown";
	Aliases	= {"countdown1"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Number"};
	Function = function(speaker, args)
		--
		local hType = "Countdown"
		local hDesc = args[1]
		local hDescColor = Color3.fromRGB(255,255,255)
		--
		if hDesc == 0 then
			hDesc = 10
		elseif hDesc < 1 then
			hDesc = 1
		end
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Hint:FireClient(plr, {hType, hDesc, hDescColor})
		end
		wait(hDesc+1)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "countdown2";
	Aliases	= {"countdownM"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Number"};
	Function = function(speaker, args)
		--
		local mType = "Countdown"
		local mDesc = args[1]
		local mDescColor = Color3.fromRGB(255,255,255)
		--
		if mDesc == 0 then
			mDesc = 10
		elseif mDesc < 1 then
			mDesc = 1
		end
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Message:FireClient(plr, {nil, mType, nil, mType, mDesc, mDescColor})
		end
		wait(mDesc+1)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "notice";
	Aliases	= {"n"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Text"};
	Function = function(speaker, args)
		local plr = args[1]
		local text = args[2] or "Empty message"
		main.signals.Notice:FireClient(plr, {"Notice", text})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "privateMessage";
	Aliases	= {"pm"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Text"};
	Function = function(speaker, args)
		local plr = args[1]
		local message = args[2] or "Empty message"
		if not main:GetModule("cf"):CanDirectMessage(speaker, plr) then
			main:GetModule("cf"):FormatAndFireError(speaker, "PairRefused", plr.Name)
			main:GetModule("cf"):RefundTextLimit(speaker, "Message")
			return
		end
		main:GetModule("cf"):PrivateMessage(speaker, plr, message)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "alert";
	Aliases	= {"warn"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Text"};
	Function = function(speaker, args)
		local plr = args[1]
		local message = args[2] or "Empty message"
		main.signals.CreateAlert:FireClient(plr, {"Alert from "..speaker.Name, message, {
			speaker.DisplayName,
			speaker.Name,
			speaker.UserId,
		}
		})
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "clone";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "Creates a clone of the specified player";
		Contributors = {"i_ncendiarism", "ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			local char = plr.Character
			local hrp = main:GetModule("cf"):GetHRP(plr)
			if hrp then
				local clone = main:GetModule("cf"):CreateClone(char)
				local humanoid = clone:WaitForChild("Humanoid")
				humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
				humanoid.HealthDisplayDistance = 25
				humanoid.NameDisplayDistance = 25
				local cloneHrp = clone:WaitForChild("HumanoidRootPart")
				cloneHrp.CFrame = hrp.CFrame * CFrame.new(0, 5, 0)
				clone.Parent = main.workspaceFolder
				clone.Name = speaker.Name
				task.defer(function()
					local MAKE_DENSE = PhysicalProperties.new(99, 0.5, 1, 0.3, 1)
					for _, part in pairs(clone:GetChildren()) do
						if part:IsA("BasePart") then
							part.CustomPhysicalProperties = MAKE_DENSE
						end
					end
				end)
			end
		end;
	};


	-----------------------------------
	{
		Name = "insert";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"AssetId"};
		Function = function(speaker, args)
			local assetId = args[1]
			local success, model = pcall(function() return(main.insertService:LoadAsset(assetId)) end)
			local hrp = main:GetModule("cf"):GetHRP(speaker)
			if success and hrp then
				main:GetModule("cf"):Notice(speaker, main.hdAdminCoreName, "Successfully inserted asset: ".. assetId)
				local modelSize = model:GetExtentsSize()
				local part = Instance.new("Part")
				part.Anchored = true
				part.CanCollide = false
				part.Transparency = 1
				part.Size = modelSize
				part.CFrame = model:GetModelCFrame()
				part.Parent = model
				model.PrimaryPart = part
				model.Parent = main.workspaceFolder
				model:SetPrimaryPartCFrame(hrp.CFrame * CFrame.new(0, modelSize.Y/2-hrp.Size.Y*1.5, modelSize.Z/2-4) * CFrame.fromEulerAnglesXYZ(0, math.rad(180), 0))
			else
				main:GetModule("cf"):Error(speaker, main.hdAdminCoreName, "Failed to load: ".. assetId..". Can only load Catalog items or assets owned by the game owner.")
			end
		end;
		--
	};


	-----------------------------------
	{
		Name = "clear";
		Aliases	= {"clr"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "Clears all clones and inserted items in workspace";
		Contributors = {"ForeverHD"};
		--
		Args = {};
		Function = function(speaker, args)
			main.workspaceFolder:ClearAllChildren()
		end;
	};


	-----------------------------------
	{
	Name = "tempRank";
	Aliases	= {"tRank"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = true;
	Loopable = false;
	Tags = {"Ranks"};
	Description = "Ranks a player (until player leaves)";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Rank"};
	Function = function(speaker, args)
		return(main:GetModule("cf"):RankPlayerCommand(speaker, args, "Temp"))
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "rank";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = true;
	Loopable = false;
	Tags = {"Ranks"};
	Description = "Ranks a player (for the given server)";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Rank"};
	Function = function(speaker, args)
		return(main:GetModule("cf"):RankPlayerCommand(speaker, args, "Server"))
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "unRank";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = true;
	Loopable = false;
	Tags = {"Ranks"};
	Description = "Sets the players rank to 0 (NonAdmin)";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		return(main:GetModule("cf"):Unrank(plr))
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "music";
	Aliases	= {"sound", "audio"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"AudioId"};
	Function = function(speaker, args)
		local soundId = args[1]
		local soundName = "HDAdminSound"
		local sound = workspace:FindFirstChild(soundName)
		if not sound then
			sound = Instance.new("Sound")
			sound.Looped = true
			sound.Name = soundName
			sound.Parent = workspace
		else
			sound:Stop()
		end
		sound.Volume = 0.5
		sound.Pitch = 1
		sound:ClearAllChildren()
		local info = main:GetModule("cf"):GetProductInfo(soundId)
		if info.Created ~= "null" and info.AssetTypeId == 3 then
			sound.SoundId = "rbxassetid://"..soundId
			sound:Play()
			main.signals.Hint:FireAllClients{"Standard", "Now playing '"..info.Name.."' ("..soundId..")", Color3.fromRGB(255,255,255)}
			return
		else
			main.signals.Hint:FireClient(speaker, {"Standard", "Invalid SoundId", Color3.fromRGB(255,255,255)})
		end
	end;
	UnFunction = function(speaker, args)
		local sound = workspace:FindFirstChild("HDAdminSound")
		if sound then
			sound:Stop()
		end
	end
	--
	};
	
	
	-----------------------------------
	{
	Name = "pitch";
	Aliases	= {"playbackSpeed"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Number"};
	Function = function(speaker, args)
		local number = args[1]
		local sound = workspace:FindFirstChild("HDAdminSound")
		if sound then
			sound.Pitch = number
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "volume";
	Aliases	= {"loudness"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Number"};
	Function = function(speaker, args)
		local number = args[1]
		local sound = workspace:FindFirstChild("HDAdminSound")
		if sound then
			sound.Volume = number
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "buildingTools";
	Aliases	= {"btools"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"GigsD4X"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		if plr.Character then
			for i,v in pairs(main.server.Assets.BuildingTools:GetChildren()) do
				local toolClone = v:Clone()
				toolClone.Parent = plr.Backpack
				-- Only load scripts within building tools once this command is executed to be doubly sure
				-- no vulerabilities accidentally work their way into HD Admin
				for _, child in pairs(toolClone:GetDescendants()) do
					if child:IsA("Script") then
						child.Enabled = true
					end
				end
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	
	{
		Name = "ranks";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			main.signals.ShowPage:FireClient(speaker, {"Moderation", "Ranks"})
		end;
		--
	};


	-----------------------------------
	{
		Name = "banland";
		Aliases	= {"banlist"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args)
			main.signals.ShowPage:FireClient(speaker, {"Moderation", "Banland"})
		end;
		--
	};


	-----------------------------------
	{
		Name = "logs";
		Aliases	= {"commandLogs"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {};
		Function = function(speaker, args)
			local log = main:GetModule("cf"):GetLog("command")
			main.signals.CreateLog:FireClient(speaker, {"commandLogs", log})
		end;
		--
	};


	-----------------------------------
	{
		Name = "chatLogs";
		Aliases	= {"clogs"};
		Prefixes = {settings.Prefix};
		Rank = 3;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {};
		Function = function(speaker, args)
			-- Roblox no longer allows chat to be read outside TextChatService. Moderators
			-- get read-only chat from Roblox instead
			main:GetModule("cf"):FormatAndFireNotice(speaker, "ChatLogsRemoved")
		end;
		--
	};

	-----------------------------------
	{
	Name = "sellGamepass";
	Aliases	= {"sell", "prompt"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "GamepassId"};
	Function = function(speaker, args)
		local plr = args[1]
		local id = args[2]
		local success
		if id > 0 and main:GetModule("cf"):IsOwnProduct(id, Enum.InfoType.GamePass, main.permissions.gamepasses) then
			success = pcall(function()
				main:GetModule("cf"):PromptGamepass(plr, id)
			end)
		end
		if not success then
			main.signals.Error:FireClient(speaker, {main.hdAdminCoreName, "Invalid gamepassId"})
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "sellAsset";
	Aliases	= {"sell2", "prompt2"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "AssetId"};
	Function = function(speaker, args)
		local plr = args[1]
		local id = args[2]
		if id > 0 and main:GetModule("cf"):IsOwnProduct(id, Enum.InfoType.Asset, main.permissions.assets) then
			pcall(function() main.marketplaceService:PromptPurchase(plr, id) end)
		else
			main.signals.Error:FireClient(speaker, {main.hdAdminCoreName, "Only this game's own products can be sold"})
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "team";
	Aliases	= {"joinTeam"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "TeamName"};
	Function = function(speaker, args)
		local plr = args[1]
		local teamName = args[2] or ""
		local tofindNameLower = string.lower(teamName)
		local length = #teamName
		local teamToJoin
		for _, teamInstance in pairs(main.teams:GetChildren()) do
			local nameLower = string.lower(teamInstance.Name)
			local subName = string.sub(nameLower, 1, length)
			if teamInstance:IsA("Team") and length > 0 and subName == tofindNameLower then
				teamToJoin = teamInstance
			end
		end
		if teamToJoin then
			plr.Team = teamToJoin
			plr.TeamColor = teamToJoin.TeamColor
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "change";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Stat", "String"};
	Function = function(speaker, args)
		local plr = args[1]
		local statName = args[2]
		local value = args[3]
		local stat = main:GetModule("cf"):GetStat(plr, statName)
		if stat then
			if stat:IsA("IntValue") or stat:IsA("NumberValue") then
				if tonumber(value) then
					stat.Value = value
				end
			else
				if main:GetModule("cf"):RefuseIfTextLimited(speaker, "SurfaceText", true, true) then
					return
				end
				stat.Value = value
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "add";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Stat", "Value"};
	Function = function(speaker, args)
		local plr = args[1]
		local statName = args[2]
		local value = args[3]
		local stat = main:GetModule("cf"):GetStat(plr, statName)
		if stat then
			if stat:IsA("IntValue") or stat:IsA("NumberValue") and tonumber(value) then
				stat.Value = stat.Value + value
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "subtract";
	Aliases	= {"sub"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Stat", "Value"};
	Function = function(speaker, args)
		local plr = args[1]
		local statName = args[2]
		local value = args[3]
		local stat = main:GetModule("cf"):GetStat(plr, statName)
		if stat then
			if stat:IsA("IntValue") or stat:IsA("NumberValue") and tonumber(value) then
				stat.Value = stat.Value - value
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "resetStats";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		local leaderstats = plr:FindFirstChild("leaderstats")
		if leaderstats then
			for _,stat in pairs(leaderstats:GetChildren()) do
				if stat:IsA("IntValue") or stat:IsA("NumberValue") then
					stat.Value = 0
				elseif stat:IsA("BoolValue") then
					stat.Value = false
				end
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "time";
	Aliases	= {"clockTime","ct","timeOfDay", "tod"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Number"};
	Function = function(speaker, args)
		local number = args[1]
		main.lighting.ClockTime = number
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "mute";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		main.signals.SetCoreGuiEnabled:FireClient(plr,{"Chat", false})
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		main.signals.SetCoreGuiEnabled:FireClient(plr,{"Chat", true})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "kick";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = true;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Text"};
	Function = function(speaker, args)
		local plr = args[1]
		local reason = tostring(args[2] or ""):match("^%s*(.-)%s*$")
		local kickMessage = "Kicked by an admin\n\nReason: '"..reason.."'\n"
		if #reason < 1 then
			kickMessage = "Kicked by an admin"
		end
		plr:Kick(kickMessage)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "place";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "PlaceId"};
	Function = function(speaker, args)
		local plr = args[1]
		local placeId = args[2]
		local placeInfo = main:GetModule("cf"):GetProductInfo(placeId)
		local placeName = placeInfo.Name
		if placeName then
			main:GetModule("cf"):FormatAndFireNotice2(plr, "ClickToTeleport", {"Teleport", placeId}, placeName, placeId)
		else
			main.signals.Error:FireClient(speaker, {main.hdAdminCoreName, placeId.." is an invalid placeId"})
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "punish";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		if plr and plr.Character then
			plr.Character.Parent = nil
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		if plr and plr.Character then
			plr.Character.Parent = workspace
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "disco";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	EndDisco = main.client.Signals.EndDisco;
	IsRunning = false;
	--
	Args = {};
	Function = function(speaker, args, self)
		if self.IsRunning then
			return
		end
		local propertiesToChange = {"Ambient", "OutdoorAmbient", "FogColor"}
		local originalAmbients = {}
		local tween
		local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear)
		local targetHues = {3/3, 2/3, 1/3}
		for i,v in pairs(propertiesToChange) do
			originalAmbients[v] = main.lighting[v]
		end
		self.IsRunning = true
		task.defer(function()
			self.EndDisco.Event:Once(function()
				self.IsRunning = false
			end)
			while self.IsRunning do
				for i = 1, #targetHues do
					if not self.IsRunning then
						break
					end
					local targetValue = targetHues[i]
					local newPropValues = {}
					for i,v in pairs(propertiesToChange) do
						newPropValues[v] = Color3.fromHSV(targetValue, 1, 1)
					end
					tween = main.tweenService:Create(main.lighting, tweenInfo, newPropValues)
					tween:Play()
					tween.Completed:Wait()
				end
			end
			tween:Cancel()
			tween:Destroy()
			for propName, originalValue in pairs(originalAmbients) do
				main.lighting[propName] = originalValue
			end
		end)
	end;
	UnFunction = function(speaker, args, self)
		self.EndDisco:Fire()
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "fog";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	SavedAtmosphere = nil;
	--
	Args = {"FogEndNumber", "FogStartNumber"};
	Function = function(speaker, args, self)
		local atmosphere = main.lighting:FindFirstChildOfClass("Atmosphere")
		if atmosphere then
			if not self.SavedAtmosphere then
				self.SavedAtmosphere = atmosphere:Clone()
			end
			atmosphere:Destroy()
		end
		main.tweenService:Create(main.lighting, TweenInfo.new(2), {FogEnd = args[1]}):Play()
	end;
	UnFunction = function(speaker, args, self)
		local atmosphere = self.SavedAtmosphere
		if atmosphere then
			atmosphere.Parent = main.lighting
			self.SavedAtmosphere = nil
		end
		main.tweenService:Create(main.lighting, TweenInfo.new(2), {FogEnd = 100000, FogStart = 0}):Play()
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "fogColor";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	PreviousColor = nil;
	--
	Args = {"Color"};
	Function = function(speaker, args, self)
		if not self.PreviousColor then
			self.PreviousColor = main.lighting.FogColor
		end
		main.tweenService:Create(main.lighting, TweenInfo.new(2), {FogColor = args[1]}):Play()
	end;
	UnFunction = function(speaker, args, self)
		local previousColor = self.PreviousColor
		if previousColor then
			self.PreviousColor = nil
			main.tweenService:Create(main.lighting, TweenInfo.new(2), {FogColor = previousColor}):Play()
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "vote";
	Aliases	= {"poll"};
	Prefixes = {settings.Prefix};
	Rank = 3;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "Displays the poll menu.";
	Contributors = {"ForeverHD"};
	--
	Args = {"PlayerArg", "Answers", "Question"};
	Function = function(speaker, args)
		local plrArg = args[1]
		local answers = args[2]
		local question = args[3]
		main.signals.CreatePollMenu:FireClient(speaker, {targetPlayer = plrArg, server = "All", answers = answers, question = question})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "lockPlayer";
	Aliases	= {"lockPlr", "lockp", "lock"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {""};
	Description = "Locks all parts with the specified player.";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		local char = plr and plr.Character
		if char then
			for a,b in pairs(char:GetDescendants()) do
				if b:IsA("BasePart") then
					b.Locked = true
				end
			end
		end
	end;
	UnFunction = function(speaker, args)
		local plr = args[1]
		local char = plr and plr.Character
		if char then
			for a,b in pairs(char:GetDescendants()) do
				if b:IsA("BasePart") then
					b.Locked = false
				end
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	
	
	
	
	
	
	
	
	
	
	----------------------------------- (4) HEADADMIN COMMANDS -----------------------------------
	{
		Name = "control";
		Aliases	= {"hijak"};
		Prefixes = {settings.Prefix};
		Rank = 4;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		Function = function(speaker, args, self)
			local plr = args[1]
			if speaker ~= plr then
				local function clearPrevious(person)
					if person:GetAttribute("HDIsControlling") or person:GetAttribute("HDBeingControlledBy") then
						person:SetAttribute("HDIsControlling", nil)
						person:SetAttribute("HDBeingControlledBy", nil)
						task.wait(0.1)
					end
				end
				clearPrevious(plr)
				clearPrevious(speaker)
				speaker:SetAttribute("HDIsControlling", plr.Name)
				plr:SetAttribute("HDBeingControlledBy", speaker.Name)
				local function createClone(input)
					input.Archivable = true
					local clone = input:Clone()
					clone.Parent = workspace
					local animate = clone:FindFirstChild("Animate")
					if animate then
						for i,v in pairs(clone.Animate:GetChildren()) do
							local anim = (v:GetChildren()[1])
							if anim and v.Name == "idle" then
								local track = clone.Humanoid:LoadAnimation(anim)
								track:Play()
							end
						end
					end
					return clone
				end
				local speakerChar = speaker.Character
				local plrChar = plr.Character
				local plrClone = createClone(plrChar)
				local speakerClone = createClone(speakerChar)
				local becomingChar = plrChar
				plrClone.Parent = main.replicatedStorage
				speaker.Character = becomingChar
				main.signals.BecomeControlled:FireClient(plr, {true})
				main.signals.ViewPlayer:FireClient(speaker, {plr})
				for _, part in pairs(becomingChar:GetDescendants()) do
					if part:IsA("BasePart") then
						part:SetNetworkOwner(speaker)
					end
				end
				local connections = {}
				local hasCleanedUp = false
				local function cleanup()
					if not hasCleanedUp then
						hasCleanedUp = true
						if speaker.Parent then
							local speakerHRP = speaker.Character:FindFirstChild("HumanoidRootPart")
							local plrHRP = plrClone:FindFirstChild("HumanoidRootPart")
							if speakerHRP and plrHRP then
								plrHRP.CFrame = speakerHRP.CFrame
							end
							speaker:SetAttribute("HDIsControlling", nil)
							speaker.Character = speakerClone
							task.defer(function()
								main.signals.ViewPlayer:FireClient(speaker, {speaker})
							end)
						else
							speakerClone:Destroy()
						end
						if plr.Parent then
							main.signals.SetResetButtonCallbackEnabled:FireClient(plr, true)
							plr:SetAttribute("HDBeingControlledBy", nil)
							plrClone.Parent = workspace
							plr.Character = plrClone
							main.signals.BecomeControlled:FireClient(plr, {false})
							task.defer(function()
								main.signals.ViewPlayer:FireClient(plr, {plr})
							end)
						else
							plrClone:Destroy()
						end
						for _, connection in pairs(connections) do
							connection:Disconnect()
						end
					end
				end
				main.signals.SetResetButtonCallbackEnabled:FireClient(plr, false)
				table.insert(connections, speaker:GetAttributeChangedSignal("HDIsControlling"):Connect(cleanup))
				table.insert(connections, plr:GetAttributeChangedSignal("HDBeingControlledBy"):Connect(cleanup))
				table.insert(connections, speaker.AncestryChanged:Connect(function()
					if not speaker.Parent then
						cleanup()
					end
				end))
				table.insert(connections, plr.AncestryChanged:Connect(function()
					if not plr.Parent then
						cleanup()
					end
				end))
				table.insert(connections, speaker.CharacterAdded:Connect(function()
					cleanup()
				end))
				table.insert(connections, plr.CharacterAdded:Connect(function()
					cleanup()
					task.delay(0.2, function()
						self.Function(speaker, args, self)
					end)
				end))
			end
		end;
		UnFunction = function(speaker, args)
			local plr = args[1]
			plr:SetAttribute("HDIsControlling", nil)
			plr:SetAttribute("HDBeingControlledBy", nil)
		end;
		--
	};


	-----------------------------------
	{
		Name = "chatHijacker";
		Aliases	= {"bchat"};
		Prefixes = {settings.Prefix};
		Rank = 4;
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "";
		Contributors = {"ForeverHD"};
		--
		Args = {"Player"};
		ClientCommandToActivate = true;
		--
	};


	-----------------------------------
	{
	Name = "lockMap";
	Aliases	= {"lockM"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {""};
	Description = "Locks all parts in workspace, preventing players from selecting and editing parts.";
	Contributors = {"ForeverHD"};
	--
	Args = {};
	Function = function(speaker, args)
		for a,b in pairs(workspace:GetDescendants()) do
			if b:IsA("BasePart") then
				b.Locked = true
			end
		end
	end;
	UnFunction = function(speaker, args)
		for a,b in pairs(workspace:GetDescendants()) do
			if b:IsA("BasePart") then
				b.Locked = false
			end
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "saveMap";
	Aliases	= {"backupMap"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {""};
	Description = "Saves a copy of the map which can be restored using the ;loadMap command";
	Contributors = {"ForeverHD"};
	--
	Args = {};
	Function = function(speaker, args)
		main:GetModule("cf"):SaveMap(speaker)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "loadMap";
	Aliases	= {"restoreMap"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {""};
	Description = "Restores the last saved copy of the map. Use ;saveMap to backup a copy of the map. A default copy is saved at the start of the game.";
	Contributors = {"ForeverHD"};
	--
	Args = {};
	Function = function(speaker, args)
		local mapBackup = main.ss:FindFirstChild("HDAdminMapBackup")
		if mapBackup then
			main.signals.Hint:FireAllClients{"Standard", "Restoring map...", Color3.fromRGB(255,255,255)}
			for a,b in pairs(workspace:GetChildren()) do
				if not b:IsA("Terrain") and b.Archivable and b.Name ~= "HD Admin" and not b:IsA("Script") and not main.players:GetPlayerFromCharacter(b) then
					b:Destroy()
				end
			end
			local terrainBackup = main.mapBackupTerrain
			if terrainBackup then
				local terrain = workspace:FindFirstChildOfClass("Terrain")
				terrain:Clear()
				terrain:PasteRegion(terrainBackup, terrain.MaxExtents.Min, true)
			end
			local mapBackupClone = mapBackup:Clone()
			mapBackupClone.Parent = workspace
			for a,b in pairs(mapBackupClone:GetChildren()) do
				b.Parent = workspace
			end
			local newWorkspaceFolder = workspace:FindFirstChild("HDAdminWorkspaceFolder")
			if newWorkspaceFolder then
				main.workspaceFolder = newWorkspaceFolder
			end
			mapBackupClone:Destroy()
			main.signals.Hint:FireAllClients{"Standard", "Map successfully restored!", Color3.fromRGB(255,255,255)}
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "createTeam";
	Aliases	= {"cTeam"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {""};
	Description = "Creates a new team";
	Contributors = {"ForeverHD"};
	--
	Args = {"Color", "TeamName"};
	Function = function(speaker, args)
		local team = Instance.new("Team")
		local teamName = args[2]
		if teamName == "" or teamName == " " then
			teamName = "Unnamed"
		end
		team.TeamColor = BrickColor.new(args[1])
		team.Name = teamName
		team.AutoAssignable = false
		team.Parent = main.teams
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "removeTeam";
	Aliases	= {"rTeam"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {""};
	Description = "Removes an existing team";
	Contributors = {"ForeverHD"};
	--
	Args = {"Team"};
	Function = function(speaker, args)
		local team = args[1]
		if team then
			team:Destroy()
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "permRank";
	Aliases	= {"pRank"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = true;
	Loopable = false;
	Tags = {"Ranks"};
	Description = "Ranks a player (permanently across all servers)";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "Rank"};
	Function = function(speaker, args)
		return(main:GetModule("cf"):RankPlayerCommand(speaker, args, "Perm"))
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "crash";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {"fun"};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player"};
	Function = function(speaker, args)
		local plr = args[1]
		local crash = main.server.Assets.Crash:Clone()
		crash.Parent = plr.PlayerGui
		crash.Disabled = false
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "forcePlace";
	Aliases	= {"fplace"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"Player", "PlaceId"};
	Function = function(speaker, args)
		local plr = args[1]
		local placeId = args[2]
		local placeInfo = main:GetModule("cf"):GetProductInfo(placeId)
		local placeName = placeInfo.Name
		if placeName then
			main.teleportService:Teleport(args[2], plr)
		else
			--main.signals.Error:FireClient(speaker, {main.hdAdminCoreName, placeId.." is an invalid placeId!"})
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "shutdown";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {};
	Function = function(speaker, args)
		local kickMessage = "The server has been shutdown by "..speaker.Name
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Message:FireClient(plr, {nil, "Shutdown", "Server Shutdown", "", "Shutting down server...", Color3.fromRGB(255,255,255)})
		end
		wait(3)
		for i, plr in pairs(main.players:GetChildren()) do
			plr:Kick(kickMessage)
		end
		main.players.PlayerAdded:Connect(function(plr)
			plr:Kick(kickMessage)
		end)
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "serverLock";
	Aliases	= {"slock"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "Locks the server for players lower than the given rank";
	Contributors = {"ForeverHD"};
	--
	Args = {"Rank"};
	Function = function(speaker, args)
		local rank = args[1]
		if rank < 1 or rank > 5 then
			rank = 4
		end
		main.ranksAllowedToJoin = rank
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Hint:FireClient(plr, {"Standard", "The server has been locked for ranks below '".. main:GetModule("cf"):GetRankName(rank).."'", Color3.fromRGB(255,255,255)})
		end
	end;
	UnFunction = function(speaker, args)
		main.ranksAllowedToJoin = 0
		for i, plr in pairs(main.players:GetChildren()) do
			main.signals.Hint:FireClient(plr, {"Standard", "The server has been unlocked", Color3.fromRGB(255,255,255)})
		end
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "ban";
	Aliases	= {};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "Displays the ban menu.";
	Contributors = {"ForeverHD"};
	--
	Args = {"PlayerArg", "Reason"};
	Function = function(speaker, args)
		local plrArg = main:GetModule("cf"):UpdateBanPlayerArg(speaker, args[1])
		main.signals.CreateBanMenu:FireClient(speaker, {targetPlayer = plrArg, server = "All", length = "Infinite", reason = args[2]})
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "timeBan";
		Aliases	= {"tBan"};
		Prefixes = {settings.Prefix};
		Rank = 4;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "Displays the ban menu.";
		Contributors = {"ForeverHD"};
		--
		Args = {"PlayerArg", "?m?h?d", "Reason"};
		Function = function(speaker, args)
			local plrArg = main:GetModule("cf"):UpdateBanPlayerArg(speaker, args[1])
			main.signals.CreateBanMenu:FireClient(speaker, {targetPlayer = plrArg, server = "All", length = "Time", timeDetails = args[2], reason = args[3]})
		end;
		--
	};


	-----------------------------------
	{
	Name = "directBan";
	Aliases	= {"dBan"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = true;
	Loopable = false;
	CanUndo = false;
	Tags = {};
	Description = "Directly bans a player, instead of displaying the ban menu.";
	Contributors = {"ForeverHD"};
	--
	Args = {"PlayerArg", "Reason", "Details"};
	Function = function(speaker, args, self, details)
		local playerArg = args[1]
		if playerArg == "" or playerArg == " " then
			playerArg = "me"
		end
		local _, targetPlayersArray, individual = main:GetModule("Qualifiers"):ParseQualifier(playerArg, speaker, {}, true)
		local userIdsToBan = {}
		if individual then
			local plrName = targetPlayersArray[1]
			local userId = main:GetModule("cf"):GetUserId(plrName)
			table.insert(userIdsToBan, userId)
		else
			for i, plr in pairs(targetPlayersArray) do
				table.insert(userIdsToBan, plr.UserId)
			end
		end
		local speakerData = main.pd[speaker]
		local speakerRank = speakerData.Rank
		for i, userId in pairs(userIdsToBan) do
			if userId > 1 then
				local reason = args[2]
				local plr = main.players:GetPlayerByUserId(userId)
				local username = (plr and plr.Name) or main:GetModule("cf"):GetName(userId)
				--
				if not details then
					details = {}
				end
				local server = details.server
				local length = details.length
				local lengthTime = details.lengthTime
				local banAlts = details.banAlts
				if server == nil then
					server = "Current"
				end
				if length == nil then
					length = "Infinite"
				end
				if lengthTime == nil then
					lengthTime = "0m1h0d"
				end
				if banAlts == nil then
					banAlts = "Yes"
				end
				--
				local totalTimeInSeconds = 0
				lengthTime:gsub("%d+%a", function(c)
					local d = tonumber(c:match("%d+"))
					if d then
						local timeType = c:match("%a")
						local amount = main:GetModule("cf"):GetTimeAmount(timeType, d)
						totalTimeInSeconds = totalTimeInSeconds + amount
					end
					return
				end)
				--
				local plrData = main.pd[plr]
				local plrRank = math.huge
				if plrData then
					plrRank = plrData.Rank
				else
					if userId ~= main.ownerId then
						local success
						success, plrData = main:GetModule("PlayerData"):GetData(speaker, 1, userId)
						plrRank = plrData and tonumber(plrData.Rank)
						local specificRank = tonumber(main.permissions.specificUsers[username])
						if plrRank and specificRank and specificRank > plrRank then
							plrRank = specificRank
						end
					end
				end
				--
				local errorStart = "Failed to ban "..username..": "
				if totalTimeInSeconds < 1 and length ~= "Infinite" then
					main:GetModule("cf"):FormatAndFireError(speaker, "BanFailLength", errorStart)
				elseif server ~= "Current" and game.VIPServerOwnerId ~= 0 and (main.blacklistedVipServerCommands["permban"] or main.blacklistedVipServerCommands["pban"]) then 
					main:GetModule("cf"):FormatAndFireError(speaker, "BanFailVIPServer", errorStart)
				elseif server ~= "Current" and speakerData and speakerData.Rank < main.commandRanks.permban then
					main:GetModule("cf"):FormatAndFireError(speaker, "BanFailAllServers")
				elseif not plrRank then
					main:GetModule("cf"):FormatAndFireError(speaker, "BanFailDataNotFound", errorStart)
				elseif speakerRank <= plrRank then
					main:GetModule("cf"):FormatAndFireError(speaker, "BanFailPermission", username)
				else
					local banTime = "Infinite"
					local banDuration = -1
					if length == "Time" then
						banTime = os.time() + totalTimeInSeconds
						banDuration = totalTimeInSeconds
					end
					local record = {
						UserId = userId;
						BanTime = banTime;
						Reason = reason;
						Server = server;
						BannedBy = speaker.UserId;
					}
					if main:GetModule("cf"):FindUserIdInRecord(main.serverBans, userId) or main:GetModule("cf"):FindUserIdInRecord(main.sd.Banland.Records, userId) then
						main:GetModule("cf"):FormatAndFireError(speaker, "BanFailAlreadyBanned", errorStart)
					else
						
						-- This applies the new Roblox Ban API which enables
						-- Alt accounts to be banned and bans to be managed
						-- from the game's configuration page.
						local banMessage = main:GetModule("cf"):GetBanMessage(userId, record, true)
						local excludeAlts = banAlts == "No"
						local banConfigType = {
							UserIds = {userId},
							Duration = banDuration,
							DisplayReason = banMessage,
							PrivateReason = banMessage,
							ExcludeAltAccounts = excludeAlts,
							ApplyToUniverse = true
						}
						local isCurrent = server == "Current"
						local success, warning = true, nil
						if not isCurrent then
							success, warning = pcall(function()
								return main.players:BanAsync(banConfigType)
							end)
							if not success then
								if warning:match("inappropriate") then
									warning = "Inappropriate ban reason. Please edit and retry."
								end
							end
						end
						
						-- This applies the classic HD Ban which is logged in a datastore
						if not success then
							main:GetModule("cf"):FormatAndFireError(speaker, "BanFailRobloxRejected", errorStart, warning)
						else
							if isCurrent then
								table.insert(main.serverBans, record)
								main:GetModule("cf"):BanPlayer(userId, record)
							else
								main:GetModule("SystemData"):InsertRecord("Banland", userId, record)
							end
							main:GetModule("cf"):FormatAndFireNotice(speaker, "BanSuccess", username)
						end
					end
				end
			end
		end
		main.signals.UpdateBanland:FireClient(speaker)
	end;
	UnFunction = function(speaker, args)
		local plrArg = args[1]
		local banDetails, record = main:GetModule("cf"):GetBannedUserDetails(plrArg)
		--targetName, targetId, targetReason, record
		
		-- This removes the banned player from
		-- the new Roblox API
		local userId = banDetails and banDetails[2]
		if not userId then
			userId = main:GetModule("cf"):GetUserId(plrArg)
		end
		local success, warning
		if not userId then
			success, warning = false, "Invalid user"
		else
			local unbanConfigType = {
				UserIds = {userId},
				ApplyToUniverse = true
			}
			success, warning = pcall(function()
				return main.players:UnbanAsync(unbanConfigType)
			end)
		end
		if not success then
			local username = main:GetModule("cf"):GetName(userId)
			local errorStart = "Failed to unban "..username..": "
			main:GetModule("cf"):FormatAndFireError(speaker, "BanFailRobloxRejected", errorStart, warning)
			return
		end
		
		-- This unbans the player as normally from HD
		if banDetails then
			record.BanTime = os.time()
			if record.Server ~= "Current" then
				main:GetModule("SystemData"):ModifyRecord("Banland", record.UserId, record)
			end
			main:GetModule("cf"):FormatAndFireNotice(speaker, "UnBanSuccess", banDetails[1])
		end
		
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "unban";
		Aliases	= {};
		Prefixes = {settings.Prefix};
		Rank = 4;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "Displays the unban menu.";
		Contributors = {"ForeverHD"};
		--
		Args = {"PlayerArg"};
		Function = function(speaker, args)
			local plrArg = args[1]
			local banDetails = main:GetModule("cf"):GetBannedUserDetails(plrArg)
			main.signals.ShowBannedUser:FireClient(speaker, banDetails)
		end;
		--
	};


	-----------------------------------
	{
	Name = "globalAnnouncement";
	Aliases	= {"ga","broadcast"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "Broadcasts a message to all servers.";
	Contributors = {"ForeverHD"};
	--
	Args = {};
	Function = function(speaker, args)
		main.signals.CreateCommandMenu:FireClient(speaker, {"broadcast", {}, 7})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "globalVote";
	Aliases	= {"gv", "gVote", "globalPoll", "gPoll", "gp"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "Displays the poll menu.";
	Contributors = {"ForeverHD"};
	--
	Args = {"PlayerArg", "Answers", "Question"};
	Function = function(speaker, args)
		local plrArg = args[1]
		local answers = args[2]
		local question = args[3]
		main.signals.CreatePollMenu:FireClient(speaker, {targetPlayer = plrArg, server = "All", answers = answers, question = question})
	end;
	--
	};
	
	
	-----------------------------------
	{
	Name = "globalAlert";
	Aliases	= {"gat", "gAlert"};
	Prefixes = {settings.Prefix};
	Rank = 4;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "Displays the alert menu.";
	Contributors = {"ForeverHD"};
	--
	Args = {"Text"};
	Function = function(speaker, args)
		local message = args[1]
		main.signals.CreateMenu:FireClient(speaker, {MenuName = "alertMenu", Data = {targetPlayer = "all", server = "All", message = message}, TemplateId = 12})
	end;
	--
	};
	
	
	-----------------------------------
	{
		Name = "follow";
		Aliases	= {"join", "joinServer"};
		Prefixes = {settings.Prefix};
		Rank = 4;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "Teleports you to the specified player's server (if they are in the same game as you).";
		Contributors = {"ForeverHD"};
		--
		Args = {"UserId"};
		Function = function(speaker, args)
			local userId = args[1]
			local success, errorMessage, _, placeId, jobId = pcall(function() return game:GetService("TeleportService"):GetPlayerPlaceInstanceAsync(userId) end)
			if success and placeId and jobId then
				main.teleportService:TeleportToPlaceInstance(
					placeId,
					jobId,
					speaker
				)
			else
				local playerName = main:GetModule("cf"):GetName(userId)
				main:GetModule("cf"):FormatAndFireError(speaker, "FollowFail", tostring(playerName))
			end
		end;
		--
	};


	-----------------------------------
	
	
	
	
	
	
	
	
	
	
	----------------------------------- (5) OWNER COMMANDS -----------------------------------
	{
	Name = "globalPlace";
	Aliases	= {"gPlace", "gp"};
	Prefixes = {settings.Prefix};
	Rank = 5;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"PlaceId"};
	Function = function(speaker, args, self)
		local placeId = args[1]
		local placeInfo = main:GetModule("cf"):GetProductInfo(placeId)
		local placeName = placeInfo.Name
		if placeName then
			main.messagingService:PublishAsync("GlobalCommands", {Name = self.Name, PlaceId = placeId, PlaceName = placeName})
		end
	end;
	--
	};
	
	
	
	
	-----------------------------------
	{
	Name = "globalForcePlace";
	Aliases	= {"gForcePlace", "gfp"};
	Prefixes = {settings.Prefix};
	Rank = 5;
	RankLock = false;
	Loopable = false;
	Tags = {};
	Description = "";
	Contributors = {"ForeverHD"};
	--
	Args = {"PlaceId"};
	Function = function(speaker, args, self)
		local placeId = args[1]
		local placeInfo = main:GetModule("cf"):GetProductInfo(placeId)
		local placeName = placeInfo.Name
		if placeName then
			main.messagingService:PublishAsync("GlobalCommands", {Name = self.Name, PlaceId = placeId})
		end
	end;
	--
	};
	
	
	
	
	-----------------------------------
	{
		Name = "permBan";
		Aliases	= {"pBan"};
		Prefixes = {settings.Prefix};
		Rank = 5;
		RankLock = false;
		Loopable = false;
		Tags = {};
		Description = "Displays the ban menu.";
		Contributors = {"ForeverHD"};
		--
		Args = {"PlayerArg", "Reason"};
		Function = function(speaker, args)
			local plrArg = main:GetModule("cf"):UpdateBanPlayerArg(speaker, args[1])
			main.signals.CreateBanMenu:FireClient(speaker, {targetPlayer = plrArg, server = "All", length = "Infinite", reason = args[2]})
		end;
		--
	};


	-----------------------------------

	
	
	
	
	
	
	
	
	
	
	----------------------------------- BOOSTER COMMANDS -----------------------------------

	cf:RegisterDanceCommand(132367660388476, {"shake"}, {Looped = true});
	cf:RegisterDanceCommand(5938365243, {"dolphin", "dance0"}, {Looped = true});
	cf:RegisterDanceCommand(4212499637, {"dorky", "dance1"}, {Looped = true});
	cf:RegisterDanceCommand(3716636630, {"monkey", "dance2"}, {Looped = true});
	cf:RegisterDanceCommand(5917570207, {"floss", "dance3"}, {Looped = true});
	cf:RegisterDanceCommand(3576747102, {"aroundTown", "dance4"}, {Looped = true});
	cf:RegisterDanceCommand(139021427684680, {"touchDance", "dance5"}, {Looped = true});
	cf:RegisterDanceCommand(79312439851071, {"hotToGo", "dance6"}, {Looped = true});
	cf:RegisterDanceCommand(3934988903, {"fancyFeet", "dance7"}, {Looped = true});
	cf:RegisterDanceCommand(14353423348, {"bouncy", "dance8"}, {Looped = true});
	cf:RegisterDanceCommand(3570535774, {"topRock", "dance9"}, {Looped = true});
	
	-----------------------------------
	cf:RegisterDanceCommand(false, {"dance"}, {Looped = true});
	cf:RegisterDanceCommand(false, {"emota‎‎‎‎‎"}, {Looped = false});
	-----------------------------------
	
	cf:RegisterDanceCommand(3994127840, {"cheer"});
	cf:RegisterDanceCommand(15694504637, {"backflip"});
	cf:RegisterDanceCommand(3360689775, {"salute"});
	cf:RegisterDanceCommand(3576717965, {"shy"});
	cf:RegisterDanceCommand(4849502101, {"sad"});
	cf:RegisterDanceCommand(5230661597, {"bored"});
	cf:RegisterDanceCommand(3994130516, {"flex"});
	cf:RegisterDanceCommand(15506506103, {"brag"});
	cf:RegisterDanceCommand(3576719440, {"tpose"});
	cf:RegisterDanceCommand(10214418283, {"vpose"});
	cf:RegisterDanceCommand(4391211308, {"ypose"});
	cf:RegisterDanceCommand(4212496830, {"zombieHands"});
	cf:RegisterDanceCommand(18524331128, {"roar"});
	cf:RegisterDanceCommand(4849497510, {"handBlast"});
	cf:RegisterDanceCommand(3570649048, {"jumpingJacks"});
	cf:RegisterDanceCommand(15506499986, {"guitarAir"});
	cf:RegisterDanceCommand(10214406616, {"flare", "flair"});
	cf:RegisterDanceCommand(14353421343, {"faceFrame"});
	cf:RegisterDanceCommand(16276506814, {"samba"});
	cf:RegisterDanceCommand(4849499887, {"happy"});
	
	-----------------------------------
	
	RegisterBundleCommand("Buff", 594200, {RemoveBodyParts = {"Head"}}),
	RegisterBundleCommand("Snowman", 173035),
	RegisterBundleCommand("Wormy", 394523),
	RegisterBundleCommand("Skeleton", 4778),
	RegisterBundleCommand("Chibi", 6470),
	RegisterBundleCommand("Plush", 3416, {RemoveBodyParts = {"Head"}, ScaleHead = 1.15}),
	RegisterBundleCommand("Chunky", 637696),
	RegisterBundleCommand("Crab", 464998, {IgnoreAccessories = nil}),
	RegisterBundleCommand("Spider", 340256, {IgnoreAccessories = {"Back"}}),
	RegisterBundleCommand("Frog", 386731),
	RegisterBundleCommand("Rat", 1598818, {IgnoreAccessories = true}),
	RegisterBundleCommand("Hamster", 8232),
	RegisterBundleCommand("Capybara", 295597),
	RegisterBundleCommand("Penguin", 319025, {IgnoreBodyParts = true}),
	RegisterBundleCommand("Duck", 394166, {IgnoreAccessories = {"Hat", "Hair"}}),
	RegisterBundleCommand("Goose", 310626, {IgnoreAccessories = true}),
	RegisterBundleCommand("Sponge", 393419),
	RegisterBundleCommand("Freak", 1186597),

	-----------------------------------
	
	{
		Name = "danceAndBundleReset";
		Override = "/reset";
		Aliases	= {};
		Prefixes = {settings.ChatPrefix, settings.UniversalPrefix};
		Rank = "Booster";
		RankLock = false;
		Loopable = false;
		Tags = {"fun"};
		Description = "Resets player to their original avatar and ends any HD animations";
		Contributors = {"ForeverHD"};
		IgnoreBubblePrompt = true;
		--
		Args = {"Player"};
		Function = function(speaker, args)
			local plr = args[1]
			main:GetModule("cf"):StopAnimations(plr)
			BundleUtility.unapply(plr)
		end;
		--
	};


	-----------------------------------
};






return module