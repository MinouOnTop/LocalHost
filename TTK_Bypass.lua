-- TTK Testing [NEW WEAPONS] Anti-Cheat Bypass & Detection Neutralizer
-- Targets: IntegrityController.luau & _.luau
-- Author: Mr.mistake

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LogService = game:GetService("LogService")
local LocalPlayer = Players.LocalPlayer

local function log(msg)
	-- Silent internal log, do not print exploit keywords to LogService
end

-- ============================================================================
-- 1. NEUTRALIZE INTEGRITYCONTROLLER TELEMETRY
-- IntegrityController uses an internal report table `u14`.
-- If u14[flag] is true, `send(flag)` returns immediately without calling FireServer.
-- Upvalue path: IntegrityController.Probe -> u125 -> send -> u14.
-- No functions are hooked, preserving debug.info(fn, "s") and debug.info(fn, "l")
-- to ensure SELF_HOOK and Probe() checks pass 100%.
-- ============================================================================
local function neutralizeIntegrityController()
	local success, IntegrityController = pcall(function()
		return require(ReplicatedStorage.Modules.Client.Controllers.IntegrityController)
	end)

	if not success or type(IntegrityController) ~= "table" then
		return false, "IntegrityController not found"
	end

	local probeFn = IntegrityController.Probe
	if type(probeFn) ~= "function" then
		return false, "Probe function missing"
	end

	local probeUpvals = debug.getupvalues(probeFn)
	local u125 = probeUpvals[1]
	if type(u125) ~= "function" then
		return false, "u125 scanner missing"
	end

	local u125Upvals = debug.getupvalues(u125)
	local sendFn = u125Upvals[2]
	if type(sendFn) ~= "function" then
		return false, "send function missing"
	end

	local sendUpvals = debug.getupvalues(sendFn)
	local u14 = sendUpvals[1]
	if type(u14) ~= "table" then
		return false, "u14 flag table missing"
	end

	-- Suppress all known detection flags
	local ALL_FLAGS = {
		"ENV_GLOBAL", "FENV_SRC", "CANARY", "MM_INDEX", "MM_NAMECALL", "MM_NOTC",
		"FIRESERVER_HOOK", "RECOIL_S_LOW", "PCALL_HOOK", "BODYMOVER", "WALKSPEED",
		"CFG_TAMPER", "GUI_SIG", "FN_HOOK", "SELF_HOOK", "LOG_EXACT", "LOG_CHUNK",
		"LOG_SIG", "IC_STALL"
	}

	for _, flag in ipairs(ALL_FLAGS) do
		u14[flag] = true
	end

	-- Set metatable __index so any newly added flag is automatically suppressed
	pcall(function()
		setmetatable(u14, {
			__index = function(t, k)
				return true
			end
		})
	end)

	return true, "IntegrityController suppressed"
end

-- ============================================================================
-- 2. NEUTRALIZE WATCHDOG SCRIPT (_.luau)
-- _.luau runs a loop verifying IntegrityController.Probe() and sends SELF_HOOK
-- or IC_STALL via an internal table `u8`.
-- Strict matching: ONLY target PlayerScripts._ (report closure at line 41).
-- Never use generic patterns like "%._" which corrupt React packages (_Index).
-- ============================================================================
local function neutralizeWatchdog()
	if not getgc then return false, "getgc unavailable" end

	local count = 0
	local target = "PlayerScripts._"
	for _, obj in ipairs(getgc(true)) do
		if type(obj) == "function" then
			local src = ""
			pcall(function() src = debug.info(obj, "s") end)
			if typeof(src) == "string" and (src:sub(-#target) == target or string.find(src, "PlayerScripts%._$")) then
				local fnName = ""
				pcall(function() fnName = debug.info(obj, "n") end)
				local line = 0
				pcall(function() line = debug.info(obj, "l") end)
				if fnName == "report" or line == 41 then
					local upvals = debug.getupvalues(obj)
					for idx, upv in pairs(upvals) do
						if type(upv) == "table" then
							pcall(function()
								upv["SELF_HOOK"] = true
								upv["IC_STALL"] = true
								setmetatable(upv, {
									__index = function() return true end
								})
								count = count + 1
							end)
						end
					end
				end
			end
		end
	end

	return count > 0, "Watchdog suppressed (" .. count .. " table)"
end

-- ============================================================================
-- 3. NEUTRALIZE LOG UPLOADER (SessionDiagnostics)
-- Server requests client console history via SessionDiagnostics RemoteEvent.
-- Disabling the OnClientEvent connections prevents uploading local logs.
-- ============================================================================
local function neutralizeDiagnostics()
	local success, res = pcall(function()
		local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
		local combat = remotes and remotes:WaitForChild("Combat", 5)
		local diag = combat and combat:WaitForChild("SessionDiagnostics", 5)
		if diag and getconnections then
			for _, conn in ipairs(getconnections(diag.OnClientEvent)) do
				conn:Disable()
			end
			return true
		end
		return false
	end)
	return success and res
end

-- ============================================================================
-- 4. CLEAN ENVIRONMENT / RUNTIME SANITIZATION
-- Ensures getfenv(1..8) does not expose executor globals to IntegrityController
-- ============================================================================
local function sanitizeEnvironment()
	local SENSITIVE_GLOBALS = {
		"getgenv", "getrenv", "getsenv", "getreg", "getgc", "hookfunction",
		"hookmetamethod", "replaceclosure", "getrawmetatable", "setrawmetatable",
		"setreadonly", "make_writeable", "islclosure", "iscclosure", "checkcaller",
		"newcclosure", "getnamecallmethod", "getcallingscript", "getconnections",
		"firesignal", "fireclickdetector", "fireproximityprompt", "firetouchinterest",
		"http_request", "syn", "fluxus", "KRNL_LOADED", "secure_load",
		"is_synapse_function", "identifyexecutor", "getexecutorname", "setclipboard",
		"writefile", "readfile", "appendfile", "listfiles", "setthreadidentity",
		"getthreadidentity", "setidentity", "decompile", "saveinstance",
		"getscriptbytecode", "dumpstring"
	}

	-- Clean Roblox environment if polluted
	pcall(function()
		if getrenv then
			local renv = getrenv()
			for _, key in ipairs(SENSITIVE_GLOBALS) do
				if rawget(renv, key) ~= nil then
					rawset(renv, key, nil)
				end
			end
		end
	end)
end

-- ============================================================================
-- INITIALIZE BYPASS
-- ============================================================================
local okIC, msgIC = neutralizeIntegrityController()
local okWD, msgWD = neutralizeWatchdog()
local okDiag = neutralizeDiagnostics()
sanitizeEnvironment()

return {
	IntegrityController = okIC,
	Watchdog = okWD,
	Diagnostics = okDiag,
}
