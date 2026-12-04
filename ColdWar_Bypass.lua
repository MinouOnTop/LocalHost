-- Check for table shared between executions.
if not shared then
	return warn("No shared, no script.")
end

-- Initialize Luraph globals if they do not exist.
loadstring("getfenv().LPH_NO_VIRTUALIZE = function(...) return ... end")()
getfenv().PP_SCRAMBLE_NUM = function(...) return ... end
getfenv().PP_SCRAMBLE_STR = function(...) return ... end
getfenv().PP_SCRAMBLE_RE_NUM = function(...) return ... end

-- Detach previous instance before reinitializing.
if shared.ColdWarBypass then
	pcall(shared.ColdWarBypass.detach)
end

local ColdWarBypass = {
	unloaded = false,
	hooksInstalled = false
}

-- Constants.
local BLOCKED_REMOTE_NAME = "StreamingHint"

-- Services.
local playersService = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")

-- State.
local localPlayer = playersService.LocalPlayer or playersService.PlayerAdded:Wait()
local streamingHint = nil
local oldNamecall = nil
local connections = {}
local hookedClosures = {}

---Cache the StreamingHint remote pointer without calling FindFirstChild in hooks.
local function cacheStreamingHint()
	local remotesFolder = replicatedStorage:FindFirstChild("Remotes")
	if remotesFolder then
		streamingHint = remotesFolder:FindFirstChild(BLOCKED_REMOTE_NAME)
		if not streamingHint then
			table.insert(connections, remotesFolder.ChildAdded:Connect(function(child)
				if child.Name == BLOCKED_REMOTE_NAME and child:IsA("RemoteEvent") then
					streamingHint = child
				end
			end))
		end
	end
end

---Check whether a function belongs to PlayerModule using debug.info only.
---@param fn function
---@return boolean
local function isPlayerModuleClosure(fn)
	if type(fn) ~= "function" or not islclosure(fn) then
		return false
	end
	local src = debug.info(fn, "s")
	return type(src) == "string" and string.find(src, "PlayerModule", 1, true) ~= nil
end

---Check whether a constant table contains all required entries.
---@param constants table
---@param required table
---@return boolean
local function hasAllConstants(constants, required)
	for _, needed in ipairs(required) do
		local found = false
		for _, value in pairs(constants) do
			if value == needed then
				found = true
				break
			end
		end
		if not found then
			return false
		end
	end
	return true
end

---Hook a Lua closure once and store its original function for detach.
---@param fn function
---@param replacement function
local function hookTargetClosure(fn, replacement)
	if hookedClosures[fn] then
		return
	end
	hookedClosures[fn] = hookfunction(fn, replacement)
end

---Find PlayerModule closures matching required constants.
---@param required table
---@return table
local function findClosuresByConstants(required)
	if filtergc then
		local okFilter, matches = pcall(filtergc, "function", {
			Constants = required
		}, false)
		if okFilter and type(matches) == "table" then
			local filtered = {}
			for _, fn in ipairs(matches) do
				if isPlayerModuleClosure(fn) then
					table.insert(filtered, fn)
				end
			end
			return filtered
		end
	end

	local getConstantsFn = (debug and debug.getconstants) or getconstants
	local results = {}
	if not (getgc and getConstantsFn) then
		return results
	end

	for _, obj in ipairs(getgc(false)) do
		if isPlayerModuleClosure(obj) then
			local okConst, constants = pcall(getConstantsFn, obj)
			if okConst and type(constants) == "table" and hasAllConstants(constants, required) then
				table.insert(results, obj)
			end
		end
	end
	return results
end

---Install network hooks to drop StreamingHint while preserving MovementPing.
local function installNetworkHooks()
	if ColdWarBypass.hooksInstalled then
		return
	end
	ColdWarBypass.hooksInstalled = true

	cacheStreamingHint()

	local wrap = newcclosure or function(f)
		return f
	end

	if hookmetamethod and getnamecallmethod then
		oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			if not ColdWarBypass.unloaded and not checkcaller() then
				local method = getnamecallmethod()
				if method == "FireServer" and streamingHint and self == streamingHint then
					return
				end
				if method == "Kick" and self == localPlayer then
					return
				end
			end
			return oldNamecall(self, ...)
		end))
	end
end

---Neutralize PlayerModule detection closures while keeping MovementPing counter active.
local function neutralizePlayerModule()
	if not hookfunction then
		return
	end

	local getConstantsFn = (debug and debug.getconstants) or getconstants
	for _, fn in ipairs(findClosuresByConstants({ "ImageLabel", "ImageButton", "Decal" })) do
		hookTargetClosure(fn, function() end)
	end

	for _, fn in ipairs(findClosuresByConstants({ "Remotes", "RemoteEvent" })) do
		local isPing = false
		if getConstantsFn then
			local okConst, constants = pcall(getConstantsFn, fn)
			if okConst and type(constants) == "table" and hasAllConstants(constants, { "tostring" }) then
				isPing = true
			end
		end
		if not isPing then
			hookTargetClosure(fn, function() end)
		end
	end

	for _, fn in ipairs(findClosuresByConstants({ "Animation", "AnimationId", "LoadAnimation" })) do
		hookTargetClosure(fn, function() end)
	end

	for _, fn in ipairs(findClosuresByConstants({ "UnequipTools", "EquipTool" })) do
		hookTargetClosure(fn, function()
			return true
		end)
	end
end

---Restore hooks and clean up state.
function ColdWarBypass.detach()
	ColdWarBypass.unloaded = true

	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(connections)

	if oldNamecall and hookmetamethod then
		pcall(hookmetamethod, game, "__namecall", oldNamecall)
		oldNamecall = nil
	end

	if hookfunction then
		for fn, original in pairs(hookedClosures) do
			pcall(hookfunction, fn, original)
		end
	end
	table.clear(hookedClosures)
	ColdWarBypass.hooksInstalled = false
end

---Initialize Cold War bypass protections.
local function initializeScript()
	installNetworkHooks()
	neutralizePlayerModule()
end

---Handle initialization errors.
---@param err string
local function onInitializeError(err)
	warn("Failed to initialize ColdWarBypass.")
	warn(err)
	warn(debug.traceback())
	ColdWarBypass.detach()
end

shared.ColdWarBypass = ColdWarBypass
xpcall(initializeScript, onInitializeError)
