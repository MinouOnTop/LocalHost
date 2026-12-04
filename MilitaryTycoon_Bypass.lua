-- Check for table that is shared between executions.
if not shared then
	return warn("No shared, no script.")
end

-- Initialize Luraph globals if they do not exist.
loadstring("getfenv().LPH_NO_VIRTUALIZE = function(...) return ... end")()

getfenv().PP_SCRAMBLE_NUM = function(...) return ... end
getfenv().PP_SCRAMBLE_STR = function(...) return ... end
getfenv().PP_SCRAMBLE_RE_NUM = function(...) return ... end

-- Detach previous instance before reinitializing.
if shared.MilitaryTycoonBypass then
	pcall(shared.MilitaryTycoonBypass.detach)
end

local MilitaryTycoonBypass = {
	unloaded = false,
	hooksInstalled = false,
}

-- Constants.
local EVENTS_FOLDER_NAME = "Events"
local CC_REMOTE_NAME = "CC"

-- Services.
local playersService = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")

-- State.
local localPlayer = playersService.LocalPlayer or playersService.PlayerAdded:Wait()
local ccRemote = nil
local oldNamecall = nil
local oldFireServer = nil
local oldKick = nil
local connections = {}

---Cache the CC remote without calling FindFirstChild inside hooks.
local function cacheRemotes()
	local eventsFolder = replicatedStorage:FindFirstChild(EVENTS_FOLDER_NAME)
	ccRemote = eventsFolder and eventsFolder:FindFirstChild(CC_REMOTE_NAME)

	if not ccRemote then
		table.insert(connections, replicatedStorage.DescendantAdded:Connect(function(descendant)
			if descendant.Name == CC_REMOTE_NAME and descendant:IsA("RemoteEvent") then
				ccRemote = descendant
			end
		end))
	end
end

---Install C-closure hooks to block CC detection reports and client kicks.
local function installHooks()
	if MilitaryTycoonBypass.hooksInstalled then
		return
	end
	MilitaryTycoonBypass.hooksInstalled = true

	local wrap = newcclosure or function(fn)
		return fn
	end

	-- Block FireServer on CC and Kick on LocalPlayer through __namecall.
	if hookmetamethod and getnamecallmethod then
		oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			if MilitaryTycoonBypass.unloaded then
				return oldNamecall(self, ...)
			end

			local method = getnamecallmethod()
			if not checkcaller() then
				if self == ccRemote and (method == "FireServer" or method == "fireServer") then
					return nil
				end

				if self == localPlayer and (method == "Kick" or method == "kick") then
					return nil
				end
			end

			return oldNamecall(self, ...)
		end))
	end

	-- Block direct CC.FireServer(CC, ...) calls.
	if hookfunction and ccRemote then
		oldFireServer = hookfunction(ccRemote.FireServer, wrap(function(self, ...)
			if not MilitaryTycoonBypass.unloaded and not checkcaller() and self == ccRemote then
				return nil
			end

			return oldFireServer(self, ...)
		end))
	end

	-- Block direct LocalPlayer.Kick(LocalPlayer, ...) calls.
	if hookfunction then
		oldKick = hookfunction(localPlayer.Kick, wrap(function(self, ...)
			if not MilitaryTycoonBypass.unloaded and not checkcaller() and self == localPlayer then
				return nil
			end

			return oldKick(self, ...)
		end))
	end
end

---Initialize the Military Tycoon bypass.
local function initializeBypass()
	MilitaryTycoonBypass.unloaded = false
	cacheRemotes()
	installHooks()
	shared.MilitaryTycoonBypass = MilitaryTycoonBypass
end

---Detach hooks and clean up connections.
function MilitaryTycoonBypass.detach()
	MilitaryTycoonBypass.unloaded = true

	for _, connection in ipairs(connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	table.clear(connections)

	if hookmetamethod and oldNamecall then
		pcall(hookmetamethod, game, "__namecall", oldNamecall)
		oldNamecall = nil
	end

	if hookfunction and oldFireServer and ccRemote then
		pcall(hookfunction, ccRemote.FireServer, oldFireServer)
		oldFireServer = nil
	end

	if hookfunction and oldKick then
		pcall(hookfunction, localPlayer.Kick, oldKick)
		oldKick = nil
	end

	MilitaryTycoonBypass.hooksInstalled = false
end

---This is called when initialization errors.
---@param err string
local function onInitializeError(err)
	warn("Failed to initialize MilitaryTycoonBypass.")
	warn(err)
	warn(debug.traceback())
	MilitaryTycoonBypass.detach()
end

xpcall(initializeBypass, onInitializeError)

return MilitaryTycoonBypass
