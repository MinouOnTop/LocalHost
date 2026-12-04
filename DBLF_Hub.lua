-- Main Game (PlaceId 14708667104) Hub
-- Uses Obsidian UI (ui.txt) with bypass, Kill Aura, and Auto Combo Extender

if not shared then
	return warn("No shared, no script.")
end

loadstring("getfenv().LPH_NO_VIRTUALIZE = function(...) return ... end")()

getfenv().PP_SCRAMBLE_NUM = function(...) return ... end
getfenv().PP_SCRAMBLE_STR = function(...) return ... end
getfenv().PP_SCRAMBLE_RE_NUM = function(...) return ... end

if shared.DBLFHub and shared.DBLFHub.detach then
	pcall(shared.DBLFHub.detach)
end

local DBLFHub = {
	unloaded = false,
	hooksInstalled = false,
}

-- Constants.
local OBSIDIAN_REPO = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local SENSITIVE_GLOBALS = {
	"getgenv", "getrenv", "getsenv", "getreg", "getgc", "hookfunction",
	"hookmetamethod", "replaceclosure", "getrawmetatable", "setrawmetatable",
	"setreadonly", "make_writeable", "islclosure", "iscclosure", "checkcaller",
	"newcclosure", "getnamecallmethod", "getcallingscript", "getconnections",
	"firesignal", "fireclickdetector", "fireproximityprompt", "firetouchinterest",
	"http_request", "request", "syn", "fluxus", "KRNL_LOADED", "secure_load",
	"is_synapse_function", "identifyexecutor", "getexecutorname", "setclipboard",
	"writefile", "readfile", "appendfile", "listfiles", "setthreadidentity",
	"getthreadidentity", "setidentity", "decompile", "saveinstance",
	"getscriptbytecode", "dumpstring"
}
local NPC_CONTAINERS = { "NPCs", "Quests", "Trainers", "Bosses", "TOPBosses" }
local GAME_CODES = {
	"UPDATE15", "19kLikesBruh", "8800LikesTy", "SorryForDelayOf7150",
	"SubscribeToVenonSabio!", "MiniUpd2", "FIXINGBUGS", "YOSHAAAA",
	"Patch14.1", "FollowRobokosStudiosTiktok!", "4300InterestedUPD15",
	"Follow_ISonDevISI", "Follow_Knuppsama"
}
local BOSS_TARGETS = {
	{ name = "Nearest Any Boss", bossNames = nil, bossPos = nil },
	{ name = "Saibaman (Desert)", bossNames = { "SaibamanRandola", "Saibaman" }, bossPos = Vector3.new(-116, 17, -3357) },
	{ name = "Atacadao", bossNames = { "Atacadao" }, bossPos = Vector3.new(-356, 26, -875) },
	{ name = "Raditz", bossNames = { "Raditz" }, bossPos = Vector3.new(462, 4, -3045) },
	{ name = "Nappa", bossNames = { "Nappa" }, bossPos = Vector3.new(1462, 94, -3920) },
	{ name = "Krillin", bossNames = { "Krillin" }, bossPos = Vector3.new(1252, 25, -820) },
	{ name = "Vegeta (Earth)", bossNames = { "Vegeta" }, bossPos = Vector3.new(139, 340, -4612) },
	{ name = "Kid Gohan (Namek)", bossNames = { "KidGohan" }, bossPos = Vector3.new(-49128, 16693, -15918) },
	{ name = "Frieza (Namek)", bossNames = { "Frieza" }, bossPos = Vector3.new(-50422, 16826, -12981) },
	{ name = "Android 17 & 18", bossNames = { "Android 17", "Android 18" }, bossPos = Vector3.new(-3079, 235, -12) },
	{ name = "Cell (CellArena)", bossNames = { "Cell" }, bossPos = Vector3.new(-1585, 12, -1637) },
	{ name = "Goku (Earth)", bossNames = { "Goku" }, bossPos = Vector3.new(430, 52, -235) },
	{ name = "Goku (Time Chamber)", bossNames = { "Goku" }, bossPos = Vector3.new(-4505, 872, -42617) },
	{ name = "Vegeta (Time Chamber)", bossNames = { "Vegeta" }, bossPos = Vector3.new(22289, 872, -42788) },
	{ name = "Piccolo Awakened (RR Base)", bossNames = { "PiccoloAwakened", "Piccolo Awakened" }, bossPos = Vector3.new(4307, 128, -5294) },
	{ name = "Cell Max (RR Base)", bossNames = { "CellMax" }, bossPos = Vector3.new(4025, 87, -4636) },
	{ name = "Moro (Namek)", bossNames = { "MORO", "Moro" }, bossPos = Vector3.new(-49064, 16693, -13635) },
	{ name = "Broly / Gogeta (Artic)", bossNames = { "Broly", "Gogeta" }, bossPos = Vector3.new(-2434, 0, 4717) },
	{ name = "Goku Black (Future)", bossNames = { "GokuBlack", "Goku Black" }, bossPos = Vector3.new(-55458, 51867, -58752) },
	{ name = "Zamasu / Black Zamasu (Future)", bossNames = { "Zamasu", "Black Zamasu" }, bossPos = Vector3.new(-54238, 51984, -59483) },
	{ name = "Beerus (Beerus Planet)", bossNames = { "Beerus" }, bossPos = Vector3.new(-3293, 267, -18947) },
	{ name = "Vegeta (Beerus Planet)", bossNames = { "Vegeta" }, bossPos = Vector3.new(-2018, 271, -19786) },
	{ name = "Golden Frieza", bossNames = { "GoldenFrieza", "Golden Frieza", "Frieza" }, bossPos = Vector3.new(1256, 71, 678) },
	{ name = "Kid Buu", bossNames = { "KidBuu" }, bossPos = Vector3.new(-21476, 1197, -20817) },
	{ name = "Infinite Health Dummy", bossNames = { "InfiniteHealthDummy" }, bossPos = nil },
}
local QUEST_TARGETS = {
	{ name = "None (No Quest)", questId = nil, npcPos = nil },
	{ name = "SaibamanQuest [Repeatable]", questId = "SaibamanQuest", npcPos = Vector3.new(-115, 17, -3356) },
	{ name = "Vegeta [Repeatable - Goku]", questId = "Vegeta", npcPos = Vector3.new(430, 52, -235) },
	{ name = "GokuChamber [Repeatable]", questId = "GokuChamber", npcPos = Vector3.new(-4505, 872, -42617) },
	{ name = "VegetaChamber [Repeatable]", questId = "VegetaChamber", npcPos = Vector3.new(22289, 872, -42788) },
	{ name = "PiccoloQuest [Repeatable]", questId = "PiccoloQuest", npcPos = Vector3.new(4656, 138, -5413) },
	{ name = "MoroQuest [Repeatable]", questId = "MoroQuest", npcPos = Vector3.new(-49064, 16693, -13635) },
	{ name = "Gogeta [Repeatable]", questId = "Gogeta", npcPos = Vector3.new(-2434, 0, 4717) },
	{ name = "GokuBlack [Repeatable]", questId = "GokuBlack", npcPos = Vector3.new(-55458, 51867, -58718) },
	{ name = "Trunks [Repeatable - Zamasu]", questId = "Trunks", npcPos = Vector3.new(-54250, 51984, -59483) },
	{ name = "Vegetto [Repeatable - Zamasu]", questId = "Vegetto", npcPos = Vector3.new(-55458, 51913, -59386) },
	{ name = "Whis [Repeatable - Beerus]", questId = "Whis", npcPos = Vector3.new(-3280, 267, -18974) },
	{ name = "VegetaDestructionKi [Repeatable]", questId = "VegetaDestructionKi", npcPos = Vector3.new(-2018, 271, -19786) },
	{ name = "UltraEgoQuestP3 [Repeatable]", questId = "UltraEgoQuestP3", npcPos = Vector3.new(430, 52, -235) },
	{ name = "AtacadaoQ [Daily]", questId = "AtacadaoQ", altQuestId = "AtacadaoQ2", npcPos = Vector3.new(105, 26, -487) },
	{ name = "AtacadaoQ2 [Daily]", questId = "AtacadaoQ2", npcPos = Vector3.new(105, 26, -487) },
	{ name = "OracleDailyQuest [Daily - Beerus]", questId = "OracleDailyQuest", npcPos = Vector3.new(-3226, 268, -18881) },
	{ name = "GohanGoldenFriezaDaily [Daily]", questId = "GohanGoldenFriezaDaily", npcPos = Vector3.new(1256, 71, 678) },
	{ name = "WhisDailyQuest [Daily]", questId = "WhisDailyQuest", npcPos = Vector3.new(-3280, 267, -18974) },
	{ name = "FarmerWithShotgunOneTime [Once - Raditz]", questId = "FarmerWithShotgunOneTime", npcPos = Vector3.new(1449, 3, -1622) },
	{ name = "VegetaBeginnerQuestP2 [Once - Vegeta]", questId = "VegetaBeginnerQuestP2", npcPos = Vector3.new(430, 52, -235) },
	{ name = "VegetaBeginnerQuestP4 [Once - KidGohan]", questId = "VegetaBeginnerQuestP4", npcPos = Vector3.new(430, 52, -235) },
	{ name = "FriezaQuestOneTime [Once - Frieza]", questId = "FriezaQuestOneTime", npcPos = Vector3.new(-50430, 16799, -14282) },
	{ name = "AndroidsOnceQuest [Once - 17 & 18]", questId = "AndroidsOnceQuest", npcPos = Vector3.new(-3722, 112, -233) },
	{ name = "CellQuestOneTime [Once - Cell]", questId = "CellQuestOneTime", npcPos = Vector3.new(-1269, 0, -1218) },
	{ name = "GohanSuperPerfectCell [Once - Cell]", questId = "GohanSuperPerfectCell", npcPos = Vector3.new(-1593, 2, -1146) },
	{ name = "PiccoloQuestOneTime [Once - Piccolo]", questId = "PiccoloQuestOneTime", npcPos = Vector3.new(3794, 183, -5567) },
	{ name = "MoroQuestOneTime [Once - Moro]", questId = "MoroQuestOneTime", npcPos = Vector3.new(-49064, 16693, -13635) },
	{ name = "FusedZamasuOneTime [Once - Zamasu]", questId = "FusedZamasuOneTime", npcPos = Vector3.new(-55461, 51852, -59296) },
	{ name = "MaiFutureQuest [Once - Future]", questId = "MaiFutureQuest", npcPos = Vector3.new(-56108, 51851, -58970) },
	{ name = "TrunksFutureOnceQuest [Once - Future]", questId = "TrunksFutureOnceQuest", npcPos = Vector3.new(-54250, 51984, -59483) },
	{ name = "BeerusPlanetBeerusFirstTime [Once - Beerus]", questId = "BeerusPlanetBeerusFirstTime", npcPos = Vector3.new(-3280, 267, -18974) },
	{ name = "ShinKidBuuQuest [Once - Kid Buu]", questId = "ShinKidBuuQuest", npcPos = Vector3.new(-21476, 1197, -20817) },
	{ name = "GohanBlancoQuest [Once - Gohan]", questId = "GohanBlancoQuest", npcPos = Vector3.new(-53776, 51874, -59737) },
	{ name = "TaoPaiPaiQuestOneTime [Once - Tao]", questId = "TaoPaiPaiQuestOneTime", npcPos = Vector3.new(-3063, 3, -1419) },
}
local BOSS_TARGET_NAMES = {}
local BOSS_TARGET_MAP = {}
for _, target in ipairs(BOSS_TARGETS) do
	table.insert(BOSS_TARGET_NAMES, target.name)
	BOSS_TARGET_MAP[target.name] = target
end
local QUEST_TARGET_NAMES = {}
local QUEST_TARGET_MAP = {}
for _, quest in ipairs(QUEST_TARGETS) do
	table.insert(QUEST_TARGET_NAMES, quest.name)
	QUEST_TARGET_MAP[quest.name] = quest
end

-- Services.
local httpService = game:GetService("HttpService")
local playersService = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local workspaceService = game:GetService("Workspace")

-- State.
local localPlayer = playersService.LocalPlayer or playersService.PlayerAdded:Wait()
local library = nil
local options = nil
local toggles = nil
local connections = {}
local disabledCombatConns = {}
local disabledSpeedConns = {}
local hookedFlyFuncs = setmetatable({}, { __mode = "k" })
local hookedFlyChars = setmetatable({}, { __mode = "k" })
local lastFlyHookCheck = 0
local appliedSpeedLock = false
local origGetClientEnemies = nil
local origGetInput = nil
local origGetRootCFrame = nil
local combatQueryBound = false
local callbacksSaved = false
local oldNamecall = nil
local oldKick = nil
local lastSafeCFrame = nil
local lastAuraTick = 0
local lastKiBlastTick = 0
local lastQuestTry = 0
local lastStreamTry = 0
local lastFarmStatusTick = 0
local questHoldUntil = 0
local useAltQuestNext = false
local redeemingCodes = false
local remotesFolder = nil
local combatRemotes = nil
local activateCombatRemote = nil
local combatQueryV2Remote = nil
local getClientEnemiesRemote = nil
local getInputRemote = nil
local kiBlastRemote = nil
local giveQuestsRemote = nil
local questRemoverRemote = nil
local webhookRemote = nil
local adminAuditRemote = nil
local getRootCFrameRemote = nil
local clientSpeedChangerRemote = nil

---Fetch remote text using the custom request function.
---@param url string
---@return string
local function fetchUrl(url)
	local req = request or http_request or (syn and syn.request)
	if not req then
		error("No custom request function available.")
	end

	local response = req({
		Url = url,
		Method = "GET",
	})

	if not response or (response.StatusCode and response.StatusCode >= 400) then
		error("HTTP request failed for " .. tostring(url))
	end

	return response.Body
end

---Load an Obsidian module through the custom request function.
---@param path string
---@return any
local function loadObsidian(path)
	local source = fetchUrl(OBSIDIAN_REPO .. path)
	local chunk, err = loadstring(source)
	if not chunk then
		error(err)
	end
	return chunk()
end

---Strip executor globals from getrenv to prevent environment detection.
local function sanitizeEnvironment()
	if not getrenv then
		return
	end

	local renv = getrenv()
	for _, key in ipairs(SENSITIVE_GLOBALS) do
		if rawget(renv, key) ~= nil then
			rawset(renv, key, nil)
		end
	end
end

---Cache game remotes once outside hook hot paths.
local function cacheRemotes()
	remotesFolder = replicatedStorage:WaitForChild("Remotes")
	webhookRemote = remotesFolder:FindFirstChild("Webhook")
	adminAuditRemote = remotesFolder:FindFirstChild("AdminPanelAudit")
	getRootCFrameRemote = remotesFolder:FindFirstChild("GetRootPartCFrame")
	clientSpeedChangerRemote = remotesFolder:FindFirstChild("ClientSpeedChanger")
	kiBlastRemote = remotesFolder:FindFirstChild("kiblast")
	giveQuestsRemote = remotesFolder:FindFirstChild("giveQuests")
	questRemoverRemote = remotesFolder:FindFirstChild("QuestRemover")

	local assets = replicatedStorage:WaitForChild("Assets")
	combatRemotes = assets:WaitForChild("Combat"):WaitForChild("CombatAssets"):WaitForChild("CombatRemotes")
	activateCombatRemote = combatRemotes:WaitForChild("ActivateCombat")
	combatQueryV2Remote = combatRemotes:WaitForChild("CombatQueryV2")
	getClientEnemiesRemote = combatRemotes:WaitForChild("GetClientEnemies")
	getInputRemote = combatRemotes:WaitForChild("GetInput")
end

---Get the local character, humanoid, and root part safely.
---@return Model, Humanoid, BasePart
local function getCharacterParts()
	local character = localPlayer.Character
	if not character then
		return nil, nil, nil
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	return character, humanoid, rootPart
end

---Check whether a target model passes Kill Aura and Auto Combo filters.
---@param model Model
---@param myChar Model
---@return Humanoid, BasePart
local function validateTarget(model, myChar)
	if not model or model == myChar or not model:IsA("Model") then
		return nil, nil
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid") or model:FindFirstChild("TutorialHumanoid")
	local rootPart = model:FindFirstChild("HumanoidRootPart")
	if not (humanoid and rootPart and humanoid.Health > 0) then
		return nil, nil
	end

	local owner = playersService:GetPlayerFromCharacter(model)
	if owner then
		if toggles and toggles.TargetPlayers and not toggles.TargetPlayers.Value then
			return nil, nil
		end
		local backpack = owner:FindFirstChild("Backpack")
		if toggles and toggles.IgnoreTransforming and toggles.IgnoreTransforming.Value then
			if backpack and backpack:FindFirstChild("transformando") and backpack.transformando.Value then
				return nil, nil
			end
		end
		if toggles and toggles.IgnoreSafeZone and toggles.IgnoreSafeZone.Value then
			if backpack and backpack:FindFirstChild("InSafeZone") and backpack.InSafeZone.Value then
				return nil, nil
			end
		end
	else
		if toggles and toggles.TargetNPCs and not toggles.TargetNPCs.Value then
			return nil, nil
		end
		local parentName = model.Parent and model.Parent.Name
		if (parentName == "Quests" or parentName == "NPCs" or parentName == "Trainers") and model:FindFirstChildWhichIsA("ProximityPrompt", true) then
			return nil, nil
		end
	end

	if toggles and toggles.IgnoreIFrames and toggles.IgnoreIFrames.Value then
		if model:GetAttribute("IFrames") then
			return nil, nil
		end
	end

	return humanoid, rootPart
end

---Collect all valid target humanoids and root parts within a radius.
---@param origin Vector3
---@param radius number
---@return table, table, BasePart
local function collectTargetsInRadius(origin, radius)
	local myChar = localPlayer.Character
	local seen = {}
	local hitHumanoids = {}
	local hitCFrames = {}
	local closestRoot = nil
	local closestDist = radius

	local function checkModel(model)
		if seen[model] then
			return
		end
		seen[model] = true

		local humanoid, rootPart = validateTarget(model, myChar)
		if not humanoid then
			return
		end

		local dist = (rootPart.Position - origin).Magnitude
		if dist <= radius then
			table.insert(hitHumanoids, humanoid)
			hitCFrames[rootPart:GetFullName()] = rootPart.CFrame
			if dist < closestDist then
				closestDist = dist
				closestRoot = rootPart
			end
		end
	end

	for _, player in ipairs(playersService:GetPlayers()) do
		if player ~= localPlayer and player.Character then
			checkModel(player.Character)
		end
	end

	for _, folderName in ipairs(NPC_CONTAINERS) do
		local folder = workspaceService:FindFirstChild(folderName)
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				checkModel(child)
			end
		end
	end

	for _, child in ipairs(workspaceService:GetChildren()) do
		if child:IsA("Model") and (child:FindFirstChildOfClass("Humanoid") or child:FindFirstChild("TutorialHumanoid")) then
			checkModel(child)
		end
	end

	return hitHumanoids, hitCFrames, closestRoot
end

---Toggle default CombatQueryV2 OnClientEvent listeners to avoid client lunge and delays.
---@param overrideActive boolean
local function setCombatQueryOverride(overrideActive)
	if not (getconnections and combatQueryV2Remote) then
		return
	end

	if overrideActive then
		for _, conn in ipairs(getconnections(combatQueryV2Remote.OnClientEvent)) do
			local fn = conn.Function
			local isOwn = fn and isexecutorclosure and isexecutorclosure(fn)
			if not isOwn and conn.Enabled then
				conn:Disable()
				table.insert(disabledCombatConns, conn)
			end
		end
	else
		for _, conn in ipairs(disabledCombatConns) do
			pcall(function()
				conn:Enable()
			end)
		end
		table.clear(disabledCombatConns)
	end
end

---Toggle ClientSpeedChanger OnClientEvent listeners when speed bypass is active.
---@param bypassActive boolean
local function setSpeedBypassState(bypassActive)
	if not (getconnections and clientSpeedChangerRemote) then
		return
	end

	if bypassActive then
		for _, conn in ipairs(getconnections(clientSpeedChangerRemote.OnClientEvent)) do
			local fn = conn.Function
			local isOwn = fn and isexecutorclosure and isexecutorclosure(fn)
			if not isOwn and conn.Enabled then
				conn:Disable()
				table.insert(disabledSpeedConns, conn)
			end
		end
	else
		for _, conn in ipairs(disabledSpeedConns) do
			pcall(function()
				conn:Enable()
			end)
		end
		table.clear(disabledSpeedConns)
	end
end

---Install C-closure metamethod and function hooks for bypasses.
local function installHooks()
	if DBLFHub.hooksInstalled then
		return
	end
	DBLFHub.hooksInstalled = true

	local wrap = newcclosure or function(fn)
		return fn
	end

	if hookmetamethod and getnamecallmethod and checkcaller then
		oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			if not DBLFHub.unloaded and not checkcaller() then
				local method = getnamecallmethod()
				if self == localPlayer and method == "Kick" then
					return
				end
				if toggles and toggles.BlockTelemetry and toggles.BlockTelemetry.Value then
					if method == "FireServer" and (self == webhookRemote or self == adminAuditRemote) then
						return
					end
				end
			end

			return oldNamecall(self, ...)
		end))
	end

	if hookfunction and checkcaller and localPlayer.Kick then
		oldKick = hookfunction(localPlayer.Kick, wrap(function(self, ...)
			if not DBLFHub.unloaded and not checkcaller() and self == localPlayer then
				return
			end
			return oldKick(self, ...)
		end))
	end
end

---Hook CalculateSpeed in CharacterModules.Fly via filtergc to apply Fly Speed Multiplier.
---@param targetCharacter Model?
---@return boolean
local function hookFlySpeed(targetCharacter)
	if not (filtergc and hookfunction) then
		return false
	end

	local wrap = newcclosure or function(fn)
		return fn
	end

	local ok, matches = pcall(filtergc, "function", {
		Constants = { "ServerForcedSpeed", "MentorMovementMultiplier" },
	})
	if not ok or type(matches) ~= "table" then
		return false
	end

	local hookedNew = false
	for _, fn in ipairs(matches) do
		if type(fn) == "function" and not hookedFlyFuncs[fn] then
			local src = debug.info(fn, "s") or ""
			if src:find("Fly") then
				hookedFlyFuncs[fn] = true
				hookedNew = true
				local oldCalc
				oldCalc = hookfunction(fn, wrap(function(boosting)
					local speed = oldCalc(boosting)
					if not DBLFHub.unloaded and toggles and toggles.FlySpeedMultiEnabled and toggles.FlySpeedMultiEnabled.Value then
						local mult = options and options.FlySpeedMulti and options.FlySpeedMulti.Value or 1
						return speed * mult
					end
					return speed
				end))
			end
		end
	end

	if hookedNew and targetCharacter then
		hookedFlyChars[targetCharacter] = true
	end

	return hookedNew
end

---Attach CombatQueryV2, GetClientEnemies, GetInput, and GetRootPartCFrame handlers.
local function installCombatAndRemoteOverrides()
	if getClientEnemiesRemote then
		if not callbacksSaved then
			pcall(function()
				local getter = getcallbackvalue or getcallbackmember
				origGetClientEnemies = getter and getter(getClientEnemiesRemote, "OnClientInvoke")
			end)
		end
		getClientEnemiesRemote.OnClientInvoke = function(...)
			if not DBLFHub.unloaded and toggles and toggles.KillAuraEnabled and toggles.KillAuraEnabled.Value then
				local _, _, rootPart = getCharacterParts()
				if rootPart then
					local radius = options and options.KillAuraRadius and options.KillAuraRadius.Value or 35
					local hits, cframes = collectTargetsInRadius(rootPart.Position, radius)
					return hits, cframes
				end
				return {}, {}
			end
			if origGetClientEnemies then
				return origGetClientEnemies(...)
			end
			return {}, {}
		end
	end

	if getInputRemote then
		if not callbacksSaved then
			pcall(function()
				local getter = getcallbackvalue or getcallbackmember
				origGetInput = getter and getter(getInputRemote, "OnClientInvoke")
			end)
		end
		getInputRemote.OnClientInvoke = function(...)
			if not DBLFHub.unloaded and toggles and toggles.AutoComboExtender and toggles.AutoComboExtender.Value then
				return true
			end
			if origGetInput then
				return origGetInput(...)
			end
			return false
		end
	end

	if getRootCFrameRemote then
		if not callbacksSaved then
			pcall(function()
				local getter = getcallbackvalue or getcallbackmember
				origGetRootCFrame = getter and getter(getRootCFrameRemote, "OnClientInvoke")
			end)
		end
		getRootCFrameRemote.OnClientInvoke = function(part)
			if not DBLFHub.unloaded and toggles and toggles.SpoofRootCFrame and toggles.SpoofRootCFrame.Value then
				if not part and lastSafeCFrame then
					return lastSafeCFrame
				end
			end
			if origGetRootCFrame then
				return origGetRootCFrame(part)
			end
			local _, _, rootPart = getCharacterParts()
			if not part and rootPart then
				return rootPart.CFrame
			end
			return part and part.CFrame or nil
		end
	end

	callbacksSaved = true

	if combatQueryV2Remote and not combatQueryBound then
		combatQueryBound = true
		table.insert(connections, combatQueryV2Remote.OnClientEvent:Connect(function(kind, token, targetChar)
			if DBLFHub.unloaded then
				return
			end

			local myChar, _, rootPart = getCharacterParts()
			if not (myChar and rootPart and targetChar == myChar) then
				return
			end

			if kind == "Hit" then
				local radius = 12
				if toggles and toggles.KillAuraEnabled and toggles.KillAuraEnabled.Value then
					radius = options and options.KillAuraRadius and options.KillAuraRadius.Value or 35
				end

				local hits = collectTargetsInRadius(rootPart.Position, radius)
				combatQueryV2Remote:FireServer("Hit", token, hits)
			elseif kind == "Input" then
				if toggles and toggles.AutoComboExtender and toggles.AutoComboExtender.Value then
					combatQueryV2Remote:FireServer("Input", token, true)
				end
			end
		end))
	end
end

---Keep character animations stopped when silent idle aura is enabled.
---@param character Model
local function bindSilentAnimator(character)
	local humanoid = character:WaitForChild("Humanoid", 5)
	local animator = humanoid and humanoid:WaitForChild("Animator", 5)
	if not animator then
		return
	end

	table.insert(connections, animator.AnimationPlayed:Connect(function(track)
		if DBLFHub.unloaded then
			return
		end
		if not (toggles and toggles.KillAuraEnabled and toggles.KillAuraEnabled.Value and toggles.KillAuraSilent and toggles.KillAuraSilent.Value) then
			return
		end

		local animName = track.Animation and track.Animation.Name or ""
		local priority = track.Priority
		if priority == Enum.AnimationPriority.Action or priority == Enum.AnimationPriority.Action2 or priority == Enum.AnimationPriority.Action3 or priority == Enum.AnimationPriority.Action4 or animName:find("Punch") or animName:find("Hit") or animName:find("KiBlast") or animName:find("Kick") then
			track:Stop(0)
		end
	end))
end

---Build a lookup set of already-redeemed codes from LocalPlayer.Codes.RedeemedCodes.
---@return table
local function getRedeemedSet()
	local redeemed = {}
	local codesFolder = localPlayer:FindFirstChild("Codes")
	local redeemedValue = codesFolder and codesFolder:FindFirstChild("RedeemedCodes")
	if not (redeemedValue and type(redeemedValue.Value) == "string") then
		return redeemed
	end

	local ok, decoded = pcall(httpService.JSONDecode, httpService, redeemedValue.Value)
	if ok and type(decoded) == "table" then
		for _, codeStr in ipairs(decoded) do
			if type(codeStr) == "string" then
				redeemed[codeStr] = true
			end
		end
	end

	return redeemed
end

---Fire PlayerGui.Settings.Codes.code for all unredeemed built-in and custom codes.
local function redeemAllCodes()
	if redeemingCodes or DBLFHub.unloaded then
		return
	end

	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	local settingsGui = playerGui and playerGui:FindFirstChild("Settings")
	local codesFrame = settingsGui and settingsGui:FindFirstChild("Codes")
	local codeRemote = codesFrame and codesFrame:FindFirstChild("code")
	if not (codeRemote and codeRemote:IsA("RemoteEvent")) then
		if options and options.CodesStatus then
			options.CodesStatus:SetText("Status: Codes remote missing")
		end
		return
	end

	redeemingCodes = true
	local redeemed = getRedeemedSet()
	local queue = {}
	local seen = {}

	for _, codeStr in ipairs(GAME_CODES) do
		if not redeemed[codeStr] and not seen[codeStr] then
			seen[codeStr] = true
			table.insert(queue, codeStr)
		end
	end

	local customText = options and options.CustomCodesInput and options.CustomCodesInput.Value or ""
	for token in string.gmatch(customText, "[^,%s]+") do
		if not redeemed[token] and not seen[token] then
			seen[token] = true
			table.insert(queue, token)
		end
	end

	if #queue == 0 then
		redeemingCodes = false
		if options and options.CodesStatus then
			options.CodesStatus:SetText("Status: All listed codes already redeemed")
		end
		return
	end

	task.spawn(function()
		for index, codeStr in ipairs(queue) do
			if DBLFHub.unloaded then
				break
			end
			if options and options.CodesStatus then
				options.CodesStatus:SetText(string.format("Status: %d/%d (%s)", index, #queue, codeStr))
			end
			pcall(function()
				codeRemote:FireServer(codeStr)
			end)
			if index < #queue then
				task.wait(1.15)
			end
		end

		redeemingCodes = false
		if not DBLFHub.unloaded and options and options.CodesStatus then
			options.CodesStatus:SetText(string.format("Status: Finished (%d tried)", #queue))
		end
		if library and library.Notify then
			pcall(function()
				library:Notify({
					Title = "Codes",
					Description = string.format("Tried %d unredeemed codes.", #queue),
					Time = 4,
				})
			end)
		end
	end)
end

---Resolve the active Boss target entry.
---@return table
local function getSelectedBossTarget()
	local name = options and options.TargetBoss and options.TargetBoss.Value
	return (name and BOSS_TARGET_MAP[name]) or BOSS_TARGETS[1]
end

---Resolve the active Quest target entry.
---@return table
local function getSelectedQuestTarget()
	local name = options and options.TargetQuest and options.TargetQuest.Value
	return (name and QUEST_TARGET_MAP[name]) or QUEST_TARGETS[1]
end

---Read the player's active quest ID and inQuest flag safely.
---@return boolean, string
local function getActiveQuestState()
	local backpack = localPlayer:FindFirstChild("Backpack")
	local inQuestVal = backpack and backpack:FindFirstChild("inQuest")
	local inQuest = inQuestVal and inQuestVal.Value == true or false

	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	local statsGui = playerGui and playerGui:FindFirstChild("stats")
	local questUi = statsGui and statsGui:FindFirstChild("QuestUI")
	local currentIdVal = questUi and questUi:FindFirstChild("CurrentQuestID")
	local currentId = currentIdVal and tostring(currentIdVal.Value or "") or ""

	return inQuest, currentId
end

---Update the Auto Farm status label at a bounded rate.
---@param text string
local function setFarmStatus(text)
	if options and options.FarmStatus then
		options.FarmStatus:SetText("Status: " .. text)
	end
end

---Move the local character cleanly while honoring CharacterCollisionGuard.
---@param character Model
---@param rootPart BasePart
---@param targetCFrame CFrame
local function teleportCharacterTo(character, rootPart, targetCFrame)
	if character:GetAttribute("CanTp") ~= true then
		character:SetAttribute("CanTp", true)
	end
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
	rootPart.CFrame = targetCFrame
end

---Request area streaming safely when moving across distant zones.
---@param position Vector3
local function requestStreamAt(position)
	local now = os.clock()
	if now - lastStreamTry < 1.5 then
		return
	end
	lastStreamTry = now
	pcall(function()
		localPlayer:RequestStreamAroundAsync(position)
	end)
end

---Find the nearest alive boss or NPC matching the selected boss target.
---@param bossTarget table
---@param origin Vector3
---@return Model, Humanoid, BasePart
local function findTargetBoss(bossTarget, origin)
	local myChar = localPlayer.Character
	local bestModel = nil
	local bestHum = nil
	local bestRoot = nil
	local bestDist = math.huge

	local nameLookup = nil
	if bossTarget and bossTarget.bossNames then
		nameLookup = {}
		for _, n in ipairs(bossTarget.bossNames) do
			nameLookup[string.lower(n)] = true
		end
	end

	local function evaluate(model)
		if not model or model == myChar or not model:IsA("Model") then
			return
		end
		if playersService:GetPlayerFromCharacter(model) then
			return
		end

		if nameLookup then
			if not nameLookup[string.lower(model.Name)] then
				return
			end
		end

		local hum = model:FindFirstChildOfClass("Humanoid") or model:FindFirstChild("TutorialHumanoid")
		local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
		if not (hum and root and hum.Health > 0) then
			return
		end

		local dist = (root.Position - origin).Magnitude
		if dist < bestDist then
			bestDist = dist
			bestModel = model
			bestHum = hum
			bestRoot = root
		end
	end

	for _, containerName in ipairs({ "Bosses", "TOPBosses" }) do
		local container = workspaceService:FindFirstChild(containerName)
		if container then
			for _, child in ipairs(container:GetChildren()) do
				evaluate(child)
			end
		end
	end

	if nameLookup then
		local questsFolder = workspaceService:FindFirstChild("Quests")
		if questsFolder then
			for _, child in ipairs(questsFolder:GetChildren()) do
				if not child:FindFirstChildWhichIsA("ProximityPrompt", true) then
					evaluate(child)
				end
			end
		end

		for _, child in ipairs(workspaceService:GetChildren()) do
			if child:IsA("Model") then
				evaluate(child)
			end
		end
	end

	return bestModel, bestHum, bestRoot
end

---Grab or repeat the selected quest when no matching quest is active.
---@param questTarget table
---@param character Model
---@param rootPart BasePart
---@return boolean
local function ensureSelectedQuest(questTarget, character, rootPart)
	if not (questTarget and questTarget.questId and giveQuestsRemote) then
		return true
	end

	local inQuest, currentId = getActiveQuestState()
	if inQuest and (currentId == questTarget.questId or (questTarget.altQuestId and currentId == questTarget.altQuestId)) then
		return true
	end

	local now = os.clock()
	if now - lastQuestTry < 1.5 then
		return false
	end
	lastQuestTry = now

	if inQuest and currentId ~= "" then
		if toggles and toggles.AutoCancelWrongQuest and toggles.AutoCancelWrongQuest.Value and questRemoverRemote then
			setFarmStatus("Cancelling " .. currentId)
			pcall(function()
				questRemoverRemote:FireServer()
			end)
			return false
		end
		setFarmStatus("Blocked by quest " .. currentId)
		return false
	end

	if toggles and toggles.MoveToNpcForQuest and toggles.MoveToNpcForQuest.Value and questTarget.npcPos then
		if (rootPart.Position - questTarget.npcPos).Magnitude > 18 then
			requestStreamAt(questTarget.npcPos)
			teleportCharacterTo(character, rootPart, CFrame.lookAt(questTarget.npcPos + Vector3.new(0, 3, 5), questTarget.npcPos))
			questHoldUntil = now + 0.35
		end
	end

	local chosenQuestId = questTarget.questId
	if questTarget.altQuestId and useAltQuestNext then
		chosenQuestId = questTarget.altQuestId
	end
	if questTarget.altQuestId then
		useAltQuestNext = not useAltQuestNext
	end

	setFarmStatus("Grabbing " .. chosenQuestId)
	pcall(function()
		giveQuestsRemote:FireServer(chosenQuestId)
	end)
	return false
end

---Run one Auto Farm step inside Heartbeat.
---@param now number
---@param character Model
---@param rootPart BasePart
local function stepAutoFarm(now, character, rootPart)
	local bossTarget = getSelectedBossTarget()
	local questTarget = getSelectedQuestTarget()
	if not bossTarget then
		return
	end

	if toggles and toggles.AutoEnableKillAura and toggles.AutoEnableKillAura.Value then
		if toggles.KillAuraEnabled and not toggles.KillAuraEnabled.Value then
			toggles.KillAuraEnabled:SetValue(true)
		end
	end

	if toggles and toggles.AutoGrabQuest and toggles.AutoGrabQuest.Value and questTarget and questTarget.questId then
		ensureSelectedQuest(questTarget, character, rootPart)
		if now < questHoldUntil then
			return
		end
	end

	local bossModel, bossHum, bossRoot = findTargetBoss(bossTarget, rootPart.Position)
	local dist = options and options.FarmDistance and options.FarmDistance.Value or 8
	local height = options and options.FarmHeight and options.FarmHeight.Value or 0

	if bossModel and bossRoot and bossHum then
		local standPos = bossRoot.Position - bossRoot.CFrame.LookVector * dist + Vector3.new(0, height, 0)
		teleportCharacterTo(character, rootPart, CFrame.lookAt(standPos, bossRoot.Position))
		if now - lastFarmStatusTick >= 0.25 then
			lastFarmStatusTick = now
			setFarmStatus(string.format("Fighting %s (%.0f HP)", bossModel.Name, bossHum.Health))
		end
	elseif bossTarget.bossPos then
		requestStreamAt(bossTarget.bossPos)
		local waitPos = bossTarget.bossPos + Vector3.new(0, math.max(height, 4), 0)
		if (rootPart.Position - waitPos).Magnitude > 12 then
			teleportCharacterTo(character, rootPart, CFrame.new(waitPos))
		else
			rootPart.AssemblyLinearVelocity = Vector3.zero
		end
		if now - lastFarmStatusTick >= 0.25 then
			lastFarmStatusTick = now
			setFarmStatus("Waiting for " .. bossTarget.name)
		end
	else
		if now - lastFarmStatusTick >= 0.25 then
			lastFarmStatusTick = now
			setFarmStatus("No alive boss found")
		end
	end
end

---Main Heartbeat step running bypass maintenance and Kill Aura.
local function onHeartbeat()
	if DBLFHub.unloaded then
		return
	end

	local character, humanoid, rootPart = getCharacterParts()
	if not (character and humanoid and rootPart and humanoid.Health > 0) then
		return
	end

	if toggles and toggles.BypassCollisionGuard and toggles.BypassCollisionGuard.Value then
		if character:GetAttribute("CanTp") ~= true then
			character:SetAttribute("CanTp", true)
		end
	end

	local now = os.clock()

	if toggles and toggles.FlySpeedMultiEnabled and toggles.FlySpeedMultiEnabled.Value then
		if not hookedFlyChars[character] and now - lastFlyHookCheck >= 0.5 then
			lastFlyHookCheck = now
			hookFlySpeed(character)
		end
	end

	local speedOverrideActive = toggles and toggles.BypassSpeedReset and toggles.BypassSpeedReset.Value and options and options.WalkSpeedOverride and options.WalkSpeedOverride.Value > 0
	local speedMultiActive = toggles and toggles.WalkSpeedMultiEnabled and toggles.WalkSpeedMultiEnabled.Value

	if toggles and toggles.BypassSpeedReset and toggles.BypassSpeedReset.Value then
		if character:GetAttribute("MovementGuardActive") then
			character:SetAttribute("MovementGuardActive", nil)
		end
		if not speedOverrideActive and not speedMultiActive and character:GetAttribute("IgnoreWalkSpeedChange") then
			character:SetAttribute("IgnoreWalkSpeedChange", nil)
		end
	end

	if speedOverrideActive or speedMultiActive then
		if character:GetAttribute("IgnoreWalkSpeedChange") ~= true then
			character:SetAttribute("IgnoreWalkSpeedChange", true)
		end
		appliedSpeedLock = true

		if speedOverrideActive then
			humanoid.WalkSpeed = options.WalkSpeedOverride.Value
		else
			local runningVal = character:FindFirstChild("Running")
			local isRunning = runningVal and runningVal.Value
			local lowHpVal = character:FindFirstChild("LowHP")
			local baseSpeed = (lowHpVal and lowHpVal.Value) and 7 or (isRunning and 40 or 12)
			local mult = options and options.WalkSpeedMulti and options.WalkSpeedMulti.Value or 1
			humanoid.WalkSpeed = baseSpeed * mult
		end
	elseif appliedSpeedLock then
		appliedSpeedLock = false
		if character:GetAttribute("IgnoreWalkSpeedChange") then
			character:SetAttribute("IgnoreWalkSpeedChange", nil)
		end
	end

	if not (toggles and toggles.SpoofRootCFrame and toggles.SpoofRootCFrame.Value) then
		lastSafeCFrame = rootPart.CFrame
	end

	if toggles and toggles.AutoFarmEnabled and toggles.AutoFarmEnabled.Value then
		stepAutoFarm(now, character, rootPart)
	end

	local needOverride = (toggles and toggles.KillAuraEnabled and toggles.KillAuraEnabled.Value) or (toggles and toggles.AutoComboExtender and toggles.AutoComboExtender.Value)
	if needOverride and #disabledCombatConns == 0 then
		setCombatQueryOverride(true)
	elseif not needOverride and #disabledCombatConns > 0 then
		setCombatQueryOverride(false)
	end

	-- Kill Aura loop.
	if toggles and toggles.KillAuraEnabled and toggles.KillAuraEnabled.Value then
		local radius = options and options.KillAuraRadius and options.KillAuraRadius.Value or 35
		local delaySec = options and options.KillAuraDelay and options.KillAuraDelay.Value or 0.12
		local hitHumanoids, _, closestRoot = collectTargetsInRadius(rootPart.Position, radius)

		if #hitHumanoids > 0 then
			if toggles.KillAuraSilent and toggles.KillAuraSilent.Value then
				local animator = humanoid:FindFirstChildOfClass("Animator")
				if animator then
					for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
						if track.Priority == Enum.AnimationPriority.Action or track.Priority == Enum.AnimationPriority.Action2 or track.Priority == Enum.AnimationPriority.Action3 or track.Priority == Enum.AnimationPriority.Action4 then
							track:Stop(0)
						end
					end
				end
			end

			if now - lastAuraTick >= delaySec and activateCombatRemote then
				lastAuraTick = now
				activateCombatRemote:FireServer()
			end

			if toggles.KillAuraKiBlast and toggles.KillAuraKiBlast.Value and closestRoot and kiBlastRemote then
				if now - lastKiBlastTick >= 0.27 then
					lastKiBlastTick = now
					kiBlastRemote:FireServer(closestRoot.Position)
				end
			end
		end
	end
end

---Build Obsidian UI matching ui.txt conventions.
local function buildUI()
	library = loadObsidian("Library.lua")
	local themeManager = loadObsidian("addons/ThemeManager.lua")
	local saveManager = loadObsidian("addons/SaveManager.lua")

	options = library.Options
	toggles = library.Toggles

	library.ForceCheckbox = false
	library.ShowToggleFrameInKeybinds = true

	---Write the embedded custom avatar PNG to workspace and resolve a Roblox asset URI.
	local function resolveWindowIcon()
		local defaultIcon = 95816097006870
		local iconFolder = "LocalHost"
		local iconPath = "LocalHost/window_avatar.png"
		local iconBase64 = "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"
		local assetFn = getcustomasset or getsynasset
		if not (assetFn and writefile) then
			return defaultIcon
		end
	
		local function decodeBase64(encoded)
			if crypt and type(crypt.base64decode) == "function" then
				return crypt.base64decode(encoded)
			end
			if base64 and type(base64.decode) == "function" then
				return base64.decode(encoded)
			end
			if type(base64_decode) == "function" then
				return base64_decode(encoded)
			end
	
			local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
			local clean = string.gsub(encoded, "[^" .. alphabet .. "=]", "")
			return (string.gsub(clean, ".", function(x)
				if x == "=" then
					return ""
				end
				local pos = string.find(alphabet, x, 1, true)
				if not pos then
					return ""
				end
				local r, f = "", pos - 1
				for i = 6, 1, -1 do
					r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0")
				end
				return r
			end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
				if #x ~= 8 then
					return ""
				end
				local c = 0
				for i = 1, 8 do
					c = c + (string.sub(x, i, i) == "1" and 2 ^ (8 - i) or 0)
				end
				return string.char(c)
			end))
		end
	
		local ok, result = pcall(function()
			if makefolder and (not isfolder or not isfolder(iconFolder)) then
				makefolder(iconFolder)
			end
	
			local rawBytes = decodeBase64(iconBase64)
			if type(rawBytes) == "string" and #rawBytes > 0 then
				writefile(iconPath, rawBytes)
				return assetFn(iconPath)
			end
	
			return defaultIcon
		end)
	
		if ok and type(result) == "string" and result ~= "" then
			return result
		end
	
		return defaultIcon
	end
	local window = library:CreateWindow({
		Title = "DBLF Hub",
		Footer = "By Minou | PlaceId 14708667104",
		Icon = resolveWindowIcon(),
		IconSize = UDim2.fromOffset(44, 44),
		NotifySide = "Right",
		ShowCustomCursor = true,
	})

	local tabs = {
		Combat = window:AddTab("Combat", "swords"),
		Farm = window:AddTab("Auto Farm", "crosshair"),
		Bypass = window:AddTab("Bypass", "shield"),
		["UI Settings"] = window:AddTab("UI Settings", "settings"),
	}

	local killAuraBox = tabs.Combat:AddGroupbox({
		Side = "Left",
		Name = "Kill Aura",
		IconName = "zap",
	})

	killAuraBox:AddToggle("KillAuraEnabled", {
		Text = "Enable Kill Aura",
		Default = false,
		Tooltip = "Hits all valid targets in radius via CombatQueryV2.",
	}):AddKeyPicker("KillAuraKey", {
		Default = "K",
		SyncToggleState = true,
		Mode = "Toggle",
		Text = "Kill Aura",
	})

	killAuraBox:AddToggle("KillAuraSilent", {
		Text = "Idle / Hide Animations",
		Default = true,
		Tooltip = "Stops combat animations and skips client lunge.",
	})

	killAuraBox:AddToggle("KillAuraKiBlast", {
		Text = "Supplement Ki Blast",
		Default = false,
		Tooltip = "Fires Ki Blasts at the closest target in radius.",
	})

	killAuraBox:AddSlider("KillAuraRadius", {
		Text = "Aura Radius",
		Default = 35,
		Min = 5,
		Max = 150,
		Rounding = 0,
		Suffix = " studs",
	})

	killAuraBox:AddSlider("KillAuraDelay", {
		Text = "Tick Delay",
		Default = 0.12,
		Min = 0.03,
		Max = 0.5,
		Rounding = 2,
		Suffix = "s",
	})

	killAuraBox:AddDivider()

	killAuraBox:AddToggle("TargetPlayers", {
		Text = "Target Players",
		Default = true,
	})

	killAuraBox:AddToggle("TargetNPCs", {
		Text = "Target NPCs / Bosses",
		Default = true,
	})

	killAuraBox:AddToggle("IgnoreIFrames", {
		Text = "Ignore IFrames",
		Default = true,
	})

	killAuraBox:AddToggle("IgnoreTransforming", {
		Text = "Ignore Transforming",
		Default = true,
	})

	killAuraBox:AddToggle("IgnoreSafeZone", {
		Text = "Ignore SafeZone",
		Default = true,
	})

	local autoComboBox = tabs.Combat:AddGroupbox({
		Side = "Right",
		Name = "Auto Combo",
		IconName = "flame",
	})

	autoComboBox:AddToggle("AutoComboExtender", {
		Text = "Auto Combo Extender",
		Default = true,
		Tooltip = "Passes CombatQueryV2 and GetInput QTEs instantly.",
	})

	local codesBox = tabs.Combat:AddGroupbox({
		Side = "Right",
		Name = "Codes",
		IconName = "gift",
	})

	codesBox:AddInput("CustomCodesInput", {
		Default = "",
		Numeric = false,
		Finished = false,
		ClearTextOnFocus = false,
		Text = "Extra Codes",
		Placeholder = "Optional comma separated codes",
	})

	codesBox:AddButton({
		Text = "Redeem All Codes",
		Func = redeemAllCodes,
		Tooltip = "Fires PlayerGui.Settings.Codes.code for unredeemed codes.",
	})

	codesBox:AddLabel("CodesStatus", {
		Text = "Status: Idle",
		DoesWrap = true,
	})

	local farmBox = tabs.Farm:AddGroupbox({
		Side = "Left",
		Name = "Quest & Boss Farm",
		IconName = "crosshair",
	})

	farmBox:AddDropdown("TargetBoss", {
		Values = BOSS_TARGET_NAMES,
		Default = 1,
		Multi = false,
		Searchable = true,
		Text = "Boss / NPC To Farm",
	})

	farmBox:AddDropdown("TargetQuest", {
		Values = QUEST_TARGET_NAMES,
		Default = 1,
		Multi = false,
		Searchable = true,
		Text = "Quest To Repeat Grab",
	})

	farmBox:AddToggle("AutoFarmEnabled", {
		Text = "Enable Auto Farm",
		Default = false,
		Tooltip = "Grabs selected quest, moves to boss, and clears with Kill Aura.",
		Callback = function(value)
			if not value then
				setFarmStatus("Idle")
			end
		end,
	}):AddKeyPicker("AutoFarmKey", {
		Default = "F6",
		SyncToggleState = true,
		Mode = "Toggle",
		Text = "Auto Farm",
	})

	farmBox:AddToggle("AutoGrabQuest", {
		Text = "Auto Grab Quest",
		Default = true,
		Tooltip = "Fires giveQuests automatically when idle.",
	})

	farmBox:AddToggle("AutoCancelWrongQuest", {
		Text = "Auto Cancel Other Quest",
		Default = false,
		Tooltip = "Fires QuestRemover if another quest is active.",
	})

	farmBox:AddToggle("MoveToNpcForQuest", {
		Text = "Move To NPC First",
		Default = true,
		Tooltip = "Moves near the quest NPC before firing giveQuests.",
	})

	farmBox:AddToggle("AutoEnableKillAura", {
		Text = "Auto Enable Kill Aura",
		Default = true,
	})

	farmBox:AddSlider("FarmDistance", {
		Text = "Boss Offset Distance",
		Default = 8,
		Min = 2,
		Max = 25,
		Rounding = 0,
		Suffix = " studs",
	})

	farmBox:AddSlider("FarmHeight", {
		Text = "Boss Height Offset",
		Default = 0,
		Min = -15,
		Max = 25,
		Rounding = 0,
		Suffix = " studs",
	})

	local farmControlsBox = tabs.Farm:AddGroupbox({
		Side = "Right",
		Name = "Quest & Teleport Controls",
		IconName = "compass",
	})

	farmControlsBox:AddLabel("FarmStatus", {
		Text = "Status: Idle",
		DoesWrap = true,
	})

	farmControlsBox:AddButton({
		Text = "Teleport To Selected Boss",
		Func = function()
			local character, _, rootPart = getCharacterParts()
			local bossTarget = getSelectedBossTarget()
			if not (character and rootPart and bossTarget) then
				return
			end
			local bossModel, _, bossRoot = findTargetBoss(bossTarget, rootPart.Position)
			if bossRoot then
				teleportCharacterTo(character, rootPart, CFrame.lookAt(bossRoot.Position - bossRoot.CFrame.LookVector * 8, bossRoot.Position))
				setFarmStatus("Teleported to " .. bossModel.Name)
			elseif bossTarget.bossPos then
				requestStreamAt(bossTarget.bossPos)
				teleportCharacterTo(character, rootPart, CFrame.new(bossTarget.bossPos + Vector3.new(0, 4, 0)))
				setFarmStatus("Teleported to spawn area")
			end
		end,
	})

	farmControlsBox:AddButton({
		Text = "Grab Selected Quest",
		Func = function()
			local character, _, rootPart = getCharacterParts()
			local questTarget = getSelectedQuestTarget()
			if not (character and rootPart and questTarget and questTarget.questId) then
				return
			end
			lastQuestTry = 0
			ensureSelectedQuest(questTarget, character, rootPart)
		end,
	})

	farmControlsBox:AddButton({
		Text = "Cancel Active Quest",
		Func = function()
			if questRemoverRemote then
				pcall(function()
					questRemoverRemote:FireServer()
				end)
				setFarmStatus("Cancelled active quest")
			end
		end,
	})

	local bypassBox = tabs.Bypass:AddGroupbox({
		Side = "Left",
		Name = "Detection Bypass",
		IconName = "shield-check",
	})

	bypassBox:AddToggle("BlockTelemetry", {
		Text = "Block Kick / Webhook / Audit",
		Default = true,
		Tooltip = "Blocks Kick, Webhook, and AdminPanelAudit FireServer.",
	})

	bypassBox:AddToggle("BypassCollisionGuard", {
		Text = "Bypass Collision Guard",
		Default = true,
		Tooltip = "Keeps CanTp active so CharacterCollisionGuard skips clamping.",
	})

	bypassBox:AddToggle("SpoofRootCFrame", {
		Text = "Spoof GetRootPartCFrame",
		Default = false,
		Tooltip = "Returns last safe CFrame when server invokes GetRootPartCFrame.",
	})

	bypassBox:AddToggle("BypassSpeedReset", {
		Text = "Bypass Speed Guard",
		Default = false,
		Tooltip = "Blocks ClientSpeedChanger and clears SkillMovementGuard.",
		Callback = function(value)
			local keepSpeedBypass = value or (toggles and toggles.WalkSpeedMultiEnabled and toggles.WalkSpeedMultiEnabled.Value)
			setSpeedBypassState(keepSpeedBypass)
		end,
	})

	bypassBox:AddSlider("WalkSpeedOverride", {
		Text = "WalkSpeed Override",
		Default = 0,
		Min = 0,
		Max = 150,
		Rounding = 0,
		Tooltip = "Set above 0 with Bypass Speed Guard active.",
	})

	local movementBox = tabs.Bypass:AddGroupbox({
		Side = "Right",
		Name = "Movement",
		IconName = "wind",
	})

	movementBox:AddToggle("FlySpeedMultiEnabled", {
		Text = "Fly Speed Multiplier",
		Default = false,
		Tooltip = "Scales CharacterModules.Fly CalculateSpeed output.",
	})

	movementBox:AddSlider("FlySpeedMulti", {
		Text = "Fly Speed Multi",
		Default = 2,
		Min = 1,
		Max = 10,
		Rounding = 1,
		Suffix = "x",
	})

	movementBox:AddToggle("WalkSpeedMultiEnabled", {
		Text = "Walk Speed Multiplier",
		Default = false,
		Tooltip = "Scales walk and run speed and persists across respawns.",
		Callback = function(value)
			local keepSpeedBypass = value or (toggles and toggles.BypassSpeedReset and toggles.BypassSpeedReset.Value)
			setSpeedBypassState(keepSpeedBypass)
		end,
	})

	movementBox:AddSlider("WalkSpeedMulti", {
		Text = "Walk Speed Multi",
		Default = 2,
		Min = 1,
		Max = 10,
		Rounding = 1,
		Suffix = "x",
	})

	local menuGroup = tabs["UI Settings"]:AddGroupbox({
		Side = "Left",
		Name = "Menu",
		IconName = "wrench",
	})
	menuGroup:AddToggle("KeybindMenuOpen", {
		Default = library.KeybindFrame.Visible,
		Text = "Open Keybind Menu",
		Callback = function(value)
			library.KeybindFrame.Visible = value
		end,
	})
	menuGroup:AddToggle("ShowCustomCursor", {
		Text = "Custom Cursor",
		Default = library.ShowCustomCursor,
		Callback = function(value)
			library.ShowCustomCursor = value
		end,
	})
	menuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
		Default = "RightShift",
		NoUI = true,
		Text = "Menu keybind",
	})
	menuGroup:AddButton("Unload", function()
		DBLFHub.detach()
	end)

	library.ToggleKeybind = options.MenuKeybind

	themeManager:SetLibrary(library)
	saveManager:SetLibrary(library)
	saveManager:IgnoreThemeSettings()
	saveManager:SetIgnoreIndexes({ "MenuKeybind" })
	themeManager:SetFolder("DBLFHub")
	saveManager:SetFolder("DBLFHub/MainGame")
	saveManager:BuildConfigSection(tabs["UI Settings"])
	themeManager:ApplyToTab(tabs["UI Settings"])
	saveManager:LoadAutoloadConfig()
end

---Clean up hooks, connections, callbacks, and UI.
function DBLFHub.detach()
	if DBLFHub.unloaded then
		return
	end
	DBLFHub.unloaded = true

	setCombatQueryOverride(false)
	setSpeedBypassState(false)
	if appliedSpeedLock and localPlayer.Character then
		pcall(function()
			localPlayer.Character:SetAttribute("IgnoreWalkSpeedChange", nil)
		end)
		appliedSpeedLock = false
	end

	for _, conn in ipairs(connections) do
		if conn and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(connections)

	if getClientEnemiesRemote and origGetClientEnemies then
		pcall(function()
			getClientEnemiesRemote.OnClientInvoke = origGetClientEnemies
		end)
	end
	if getInputRemote and origGetInput then
		pcall(function()
			getInputRemote.OnClientInvoke = origGetInput
		end)
	end
	if getRootCFrameRemote and origGetRootCFrame then
		pcall(function()
			getRootCFrameRemote.OnClientInvoke = origGetRootCFrame
		end)
	end

	if library and library.Unload then
		pcall(function()
			library:Unload()
		end)
	end

	shared.DBLFHub = nil
end

---Initialize bypasses, UI, and runtime loops.
local function initializeScript()
	sanitizeEnvironment()
	cacheRemotes()
	installHooks()
	hookFlySpeed(localPlayer.Character)
	buildUI()
	installCombatAndRemoteOverrides()

	if localPlayer.Character then
		bindSilentAnimator(localPlayer.Character)
	end

	table.insert(connections, localPlayer.CharacterAdded:Connect(function(character)
		lastFlyHookCheck = 0
		appliedSpeedLock = false
		bindSilentAnimator(character)
		local modules = character:WaitForChild("CharacterModules", 10)
		if modules then
			modules:WaitForChild("Fly", 10)
		end
		task.spawn(function()
			for _ = 1, 12 do
				if DBLFHub.unloaded or not character.Parent or hookedFlyChars[character] then
					break
				end
				hookFlySpeed(character)
				task.wait(0.4)
			end
		end)
		task.wait(0.3)
		if DBLFHub.unloaded then
			return
		end
		installCombatAndRemoteOverrides()
		local needOverride = (toggles and toggles.KillAuraEnabled and toggles.KillAuraEnabled.Value) or (toggles and toggles.AutoComboExtender and toggles.AutoComboExtender.Value)
		if needOverride then
			setCombatQueryOverride(true)
		end
		local keepSpeedBypass = (toggles and toggles.BypassSpeedReset and toggles.BypassSpeedReset.Value) or (toggles and toggles.WalkSpeedMultiEnabled and toggles.WalkSpeedMultiEnabled.Value)
		if keepSpeedBypass then
			setSpeedBypassState(true)
		end
	end))

	table.insert(connections, runService.Heartbeat:Connect(onHeartbeat))
	shared.DBLFHub = DBLFHub
end

---Error handler for top-level initialization.
---@param err string
local function onInitializeError(err)
	warn("DBLFHub failed to initialize.")
	warn(err)
	warn(debug.traceback())
	DBLFHub.detach()
end

xpcall(initializeScript, onInitializeError)
