-- Check for table that is shared between executions.
if not shared then
	return warn("No shared, no script.")
end

-- Initialize Luraph globals if they do not exist.
loadstring("getfenv().LPH_NO_VIRTUALIZE = function(...) return ... end")()

getfenv().PP_SCRAMBLE_NUM = function(...) return ... end
getfenv().PP_SCRAMBLE_STR = function(...) return ... end
getfenv().PP_SCRAMBLE_RE_NUM = function(...) return ... end

local JujutsuBypass = {
	active = false,
	connections = {},
	originalOnClientInvoke = nil,
	oldNamecall = nil,
	oldKick = nil,
	oldFireProximityPrompt = nil
}

-- Services.
local playersService = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local workspaceService = game:GetService("Workspace")

-- State.
local localPlayer = playersService.LocalPlayer

---Disable Collect prompts inside an Effects instance so bait items cannot trigger.
---@param instance Instance
local function neutralizeBaitDrop(instance)
	if not instance then
		return
	end

	-- Bait drops use a ProximityPrompt named Collect inside workspace.Objects.Effects.
	local prompt = instance:FindFirstChild("Collect", true)
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.Enabled = false
		prompt.MaxActivationDistance = 0
	end
end

---Watch workspace.Objects.Effects for newly spawned bait drops.
local function setupBaitGuard()
	local objectsFolder = workspaceService:FindFirstChild("Objects")
	if not objectsFolder then
		return
	end

	local effectsFolder = objectsFolder:FindFirstChild("Effects")
	if not effectsFolder then
		return
	end

	for _, child in ipairs(effectsFolder:GetChildren()) do
		neutralizeBaitDrop(child)
	end

	local addedConn = effectsFolder.ChildAdded:Connect(function(child)
		if JujutsuBypass.active then
			task.defer(neutralizeBaitDrop, child)
		end
	end)
	table.insert(JujutsuBypass.connections, addedConn)
end

---Block fireproximityprompt calls targeting bait items under workspace.Objects.Effects.
local function setupPromptHook()
	if type(fireproximityprompt) ~= "function" or type(hookfunction) ~= "function" then
		return
	end

	local objectsFolder = workspaceService:FindFirstChild("Objects")
	local effectsFolder = objectsFolder and objectsFolder:FindFirstChild("Effects")

	JujutsuBypass.oldFireProximityPrompt = hookfunction(fireproximityprompt, function(prompt, ...)
		if JujutsuBypass.active and typeof(prompt) == "Instance" then
			if effectsFolder and prompt:IsDescendantOf(effectsFolder) then
				return
			end
		end

		return JujutsuBypass.oldFireProximityPrompt(prompt, ...)
	end)
end

---Guard CollectChest.OnClientInvoke so it never returns 0 to the server.
local function setupCollectChestGuard()
	local remotesFolder = replicatedStorage:FindFirstChild("Remotes")
	local clientFolder = remotesFolder and remotesFolder:FindFirstChild("Client")
	local collectChest = clientFolder and clientFolder:FindFirstChild("CollectChest")
	if not collectChest or not collectChest:IsA("RemoteFunction") then
		return
	end

	local currentCallback = nil
	if type(getcallbackmember) == "function" then
		local ok, cb = pcall(getcallbackmember, collectChest, "OnClientInvoke")
		if ok and type(cb) == "function" then
			currentCallback = cb
		end
	end

	JujutsuBypass.originalOnClientInvoke = currentCallback

	-- Returning 0 when Model is passed trips the server BanWave ChestCollectFlag check.
	collectChest.OnClientInvoke = function(model, ...)
		if currentCallback then
			local result = currentCallback(model, ...)
			if result == 0 then
				return 1
			end
			return result
		end

		if not model then
			local playerGui = localPlayer:FindFirstChild("PlayerGui")
			local lootGui = playerGui and playerGui:FindFirstChild("Loot")
			return (lootGui and lootGui.Enabled) and 1 or -1
		end

		return 1
	end
end

---Block client-side LocalPlayer:Kick calls via namecall and direct function hook.
local function setupKickGuard()
	if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if JujutsuBypass.active and self == localPlayer and method == "Kick" then
				return
			end
			return oldNamecall(self, ...)
		end)
		JujutsuBypass.oldNamecall = oldNamecall
	end

	if type(hookfunction) == "function" and localPlayer and type(localPlayer.Kick) == "function" then
		local oldKick
		oldKick = hookfunction(localPlayer.Kick, function(self, ...)
			if JujutsuBypass.active and self == localPlayer then
				return
			end
			return oldKick(self, ...)
		end)
		JujutsuBypass.oldKick = oldKick
	end
end

---Clean up connections and deactivate guards on re-execution.
function JujutsuBypass.detach()
	JujutsuBypass.active = false

	for _, conn in ipairs(JujutsuBypass.connections) do
		if conn and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(JujutsuBypass.connections)
end

---Initialize all Jujutsu Infinite detection guards.
local function initializeScript()
	if shared.JujutsuBypass then
		shared.JujutsuBypass.detach()
	end

	shared.JujutsuBypass = JujutsuBypass
	JujutsuBypass.active = true

	setupBaitGuard()
	setupPromptHook()
	setupCollectChestGuard()
	setupKickGuard()
end

---This is called when initialization errors.
---@param error string
local function onInitializeError(error)
	warn("Failed to initialize.")
	warn(error)
	warn(debug.traceback())
	JujutsuBypass.detach()
end

xpcall(initializeScript, onInitializeError)
