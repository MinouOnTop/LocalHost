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
if shared.BloxStrikeBypass then
	pcall(shared.BloxStrikeBypass.detach)
end

local BloxStrikeBypass = {
	unloaded = false,
	hooksInstalled = false,
}

-- Constants.
local REMOTES_FOLDER_NAME = "Remotes"
local BAC_REMOTE_NAME = "BAC"

-- Services.
local playersService = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")

-- State.
local localPlayer = playersService.LocalPlayer or playersService.PlayerAdded:Wait()
local bacRemote = nil
local oldNamecall = nil
local oldKick = nil
local oldRemove = nil
local connections = {}

---Cache the BAC remote without calling FindFirstChild inside hooks.
local function cacheRemotes()
	local remotesFolder = replicatedStorage:FindFirstChild(REMOTES_FOLDER_NAME)
	bacRemote = remotesFolder and remotesFolder:FindFirstChild(BAC_REMOTE_NAME)

	if not bacRemote then
		table.insert(connections, replicatedStorage.DescendantAdded:Connect(function(descendant)
			if descendant.Name == BAC_REMOTE_NAME and descendant:IsA("RemoteEvent") then
				bacRemote = descendant
			end
		end))
	end
end

---Install C-closure namecall, Kick, and Remove hooks that pass BAC stack and trap checks.
local function installHooks()
	if BloxStrikeBypass.hooksInstalled then
		return
	end
	BloxStrikeBypass.hooksInstalled = true

	local wrap = newcclosure or function(fn)
		return fn
	end

	-- Block LocalPlayer Kick/Remove and BAC FireServer while letting game:Kick/LoadAnimation error normally.
	if hookmetamethod and getnamecallmethod and checkcaller then
		oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			if not BloxStrikeBypass.unloaded and not checkcaller() then
				local method = getnamecallmethod()
				if self == localPlayer and (method == "Kick" or method == "Remove") then
					return
				end
				if bacRemote and self == bacRemote and method == "FireServer" then
					return
				end
			end

			return oldNamecall(self, ...)
		end))
	end

	-- Block direct LocalPlayer.Kick calls.
	if hookfunction and checkcaller and localPlayer.Kick then
		oldKick = hookfunction(localPlayer.Kick, wrap(function(self, ...)
			if not BloxStrikeBypass.unloaded and not checkcaller() and self == localPlayer then
				return
			end
			return oldKick(self, ...)
		end))
	end

	-- Block direct LocalPlayer.Remove calls triggered by Sigma hitbox checks.
	if hookfunction and checkcaller and localPlayer.Remove then
		oldRemove = hookfunction(localPlayer.Remove, wrap(function(self, ...)
			if not BloxStrikeBypass.unloaded and not checkcaller() and self == localPlayer then
				return
			end
			return oldRemove(self, ...)
		end))
	end
end

---Clean up connections and mark hooks inactive.
function BloxStrikeBypass.detach()
	BloxStrikeBypass.unloaded = true
	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(connections)
end

---Initialize all bypass guards.
function BloxStrikeBypass.init()
	cacheRemotes()
	installHooks()
end

---Handle initialization errors cleanly.
---@param err string
local function onInitializeError(err)
	warn("BloxStrikeBypass failed to initialize.")
	warn(err)
	warn(debug.traceback())
	BloxStrikeBypass.detach()
end

shared.BloxStrikeBypass = BloxStrikeBypass
xpcall(BloxStrikeBypass.init, onInitializeError)

return BloxStrikeBypass
