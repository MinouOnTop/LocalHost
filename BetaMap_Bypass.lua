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
local previousWatchTable = shared.BetaMapWatchTable or (shared.BetaMapBypass and shared.BetaMapBypass.watchTable)
if shared.BetaMapBypass then
	pcall(shared.BetaMapBypass.detach)
end

local BetaMapBypass = {
	unloaded = false,
	hooksInstalled = false,
	watchTable = previousWatchTable,
}

-- Constants.
local WATCH_READY_TIMEOUT = 5
local BLOCKED_ACTIONS = {
	["Change Inventory Width"] = true,
	["Get Inventory Width"] = true,
	["Character Movestate Sync"] = true,
	["Get Binocular State"] = true,
	["Network Clock Step"] = true,
	["Sorry Mate, Wrong Path :/"] = true,
}

-- Services.
local replicatedFirst = game:GetService("ReplicatedFirst")

-- State.
local oldCheck = nil
local oldDigest = nil
local oldNote = nil
local oldSend = nil
local hookedAudits = {}

---Find the Telemetry watch registry table from Telemetry.Digest upvalues.
---@param digestFn function
---@return table
local function findWatchTable(digestFn)
	if not (debug and debug.getupvalues and type(digestFn) == "function") then
		return nil
	end

	for _, upval in next, debug.getupvalues(digestFn) do
		if type(upval) == "table" then
			for _, entry in next, upval do
				if type(entry) == "table" and type(entry.Fingerprint) == "string" and type(entry.Fn) == "function" then
					return upval
				end
			end
		end
	end

	return nil
end

---Neutralize client crash handlers registered inside Network.Add.
---@param addFn function
local function neutralizeCrashHandlers(addFn)
	if not (debug and debug.getupvalues and type(addFn) == "function") then
		return
	end

	for _, upval in next, debug.getupvalues(addFn) do
		if type(upval) == "table" and type(upval["Network Wait"]) == "function" then
			if type(upval["Did You Hear What Steve Jobs Died From?"]) == "function" then
				upval["Did You Hear What Steve Jobs Died From?"] = function() end
			end
			if type(upval["\r"]) == "function" then
				upval["\r"] = function()
					return true
				end
			end
			return
		end
	end
end

---Hook the Telemetry auditCaller upvalue referenced by Network.Send or Packets.Encode.
---@param targetFn function
---@param wrap function
local function hookAuditUpvalue(targetFn, wrap)
	if not (hookfunction and debug and debug.getupvalues and debug.info and type(targetFn) == "function") then
		return
	end

	for _, upval in next, debug.getupvalues(targetFn) do
		if type(upval) == "function" and not hookedAudits[upval] then
			local source = debug.info(upval, "s")
			if type(source) == "string" and string.find(source, "Telemetry", 1, true) then
				hookedAudits[upval] = true
				local oldAudit = nil
				oldAudit = hookfunction(upval, wrap(function(...)
					local hubActive = shared.BetaMapHub and not shared.BetaMapHub.unloaded
					if BetaMapBypass.unloaded and not hubActive then
						return oldAudit(...)
					end
					return
				end))
			end
		end
	end
end

---Install C-closure hooks on Telemetry, Packets, and Network without unfreezing module tables.
---@param networkLib table
---@param packetsLib table
---@param telemetryLib table
---@param watchTable table
local function installHooks(networkLib, packetsLib, telemetryLib, watchTable)
	if BetaMapBypass.hooksInstalled then
		return
	end
	BetaMapBypass.hooksInstalled = true

	local wrap = newcclosure or function(fn)
		return fn
	end

	-- Preserve clean module fingerprints for StateReport.Digest before hooking watched functions.
	if hookfunction and type(telemetryLib.Digest) == "function" and watchTable then
		oldDigest = hookfunction(telemetryLib.Digest, wrap(function(...)
			if BetaMapBypass.unloaded then
				return oldDigest(...)
			end

			local keys = {}
			for key in next, watchTable do
				table.insert(keys, key)
			end
			table.sort(keys)

			local digest = nil
			for _, key in next, keys do
				local entry = watchTable[key]
				if entry and entry.Fingerprint then
					digest = packetsLib:Hash(key .. "=" .. entry.Fingerprint, digest)
				end
			end

			return digest or 0
		end))
	end

	-- Disable periodic Telemetry:Check() scans (fingerprints, ItemData hash, and getfenv(0) globals).
	if hookfunction and type(telemetryLib.Check) == "function" then
		oldCheck = hookfunction(telemetryLib.Check, wrap(function(...)
			if BetaMapBypass.unloaded then
				return oldCheck(...)
			end
			return
		end))
	end

	-- Block detection flags (1..15) while keeping CanaryCode (16) intact for packet checksums.
	if hookfunction and type(packetsLib.Note) == "function" then
		local canaryCode = packetsLib.CanaryCode or 16
		oldNote = hookfunction(packetsLib.Note, wrap(function(self, code, ...)
			if not BetaMapBypass.unloaded and code ~= canaryCode then
				return
			end
			return oldNote(self, code, ...)
		end))
	end

	-- Neutralize caller source audits before blocking outbound detection actions.
	hookAuditUpvalue(networkLib.Send, wrap)
	hookAuditUpvalue(networkLib.Fetch, wrap)
	hookAuditUpvalue(packetsLib.Encode, wrap)

	if hookfunction and type(networkLib.Send) == "function" then
		oldSend = hookfunction(networkLib.Send, wrap(function(self, action, ...)
			if not BetaMapBypass.unloaded and BLOCKED_ACTIONS[action] then
				return
			end
			return oldSend(self, action, ...)
		end))
	end

	neutralizeCrashHandlers(networkLib.Add)
end

---Mark bypass hooks inactive on unload.
function BetaMapBypass.detach()
	BetaMapBypass.unloaded = true
end

---Wait for the game Framework and attach bypass hooks.
function BetaMapBypass.init()
	local frameworkModule = replicatedFirst:WaitForChild("Framework", 30)
	local framework = frameworkModule and require(frameworkModule)
	if not framework then
		return warn("Framework not found.")
	end

	framework:WaitForLoaded()
	framework:WaitForReady()

	local networkLib = framework.require("Libraries", "Network")
	local packetsLib = framework.require("Libraries", "Packets")
	local telemetryLib = framework.require("Libraries", "Telemetry")

	-- Wait for Telemetry.onClientReady to populate all module fingerprints before hooking.
	local watchTable = findWatchTable(telemetryLib.Digest) or BetaMapBypass.watchTable
	BetaMapBypass.watchTable = watchTable
	shared.BetaMapWatchTable = watchTable
	if watchTable then
		local deadline = os.clock() + WATCH_READY_TIMEOUT
		while not watchTable["Telemetry.Check"] and os.clock() < deadline do
			task.wait()
		end
	end

	installHooks(networkLib, packetsLib, telemetryLib, watchTable)
end

---Handle initialization errors cleanly.
---@param err string
local function onInitializeError(err)
	warn("BetaMapBypass failed to initialize.")
	warn(err)
	warn(debug.traceback())
	BetaMapBypass.detach()
end

shared.BetaMapBypass = BetaMapBypass
xpcall(BetaMapBypass.init, onInitializeError)

return BetaMapBypass
