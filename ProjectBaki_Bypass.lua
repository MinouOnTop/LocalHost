-- Project Baki (PlaceId 5951002734) Client Protection & Bypass
-- Generated from live MCP inspection

if not shared then
	return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local evidence = {
	placeId = game.PlaceId,
	jobId = game.JobId,
	strippedGlobals = {},
	disabledConnections = {},
	blockedCalls = {},
}

local function recordEvidence(category, entry)
	table.insert(evidence[category], entry)
	if writefile then
		pcall(function()
			local line = string.format("[%.3f] %s: %s\n", os.clock(), category, tostring(entry))
			if appendfile and isfile and isfile("ProjectBaki_Bypass_Log.txt") then
				appendfile("ProjectBaki_Bypass_Log.txt", line)
			else
				writefile("ProjectBaki_Bypass_Log.txt", line)
			end
		end)
	end
end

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

local function sanitizeEnvironment()
	if not getrenv then
		return false
	end

	local renv = getrenv()
	for _, key in ipairs(SENSITIVE_GLOBALS) do
		if rawget(renv, key) ~= nil then
			rawset(renv, key, nil)
			recordEvidence("strippedGlobals", key)
		end
	end

	return true
end

local function installNamecallShield()
	if not (hookmetamethod and getnamecallmethod and checkcaller) then
		return false
	end

	local frankReport = ReplicatedStorage:FindFirstChild("FrankHitboxReport")
	local oldNamecall
	oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		if not checkcaller() then
			local method = getnamecallmethod()
			if self == LocalPlayer and method == "Kick" then
				local src = debug.info(2, "s")
				recordEvidence("blockedCalls", "Namecall Kick from " .. tostring(src))
				return
			end
			if frankReport and self == frankReport and method == "FireServer" then
				local src = debug.info(2, "s")
				recordEvidence("blockedCalls", "FrankHitboxReport:FireServer from " .. tostring(src))
				return
			end
		end

		return oldNamecall(self, ...)
	end))

	if hookfunction and LocalPlayer.Kick then
		local oldKick
		oldKick = hookfunction(LocalPlayer.Kick, newcclosure(function(self, ...)
			if not checkcaller() and self == LocalPlayer then
				local src = debug.info(2, "s")
				recordEvidence("blockedCalls", "Direct Kick from " .. tostring(src))
				return
			end
			return oldKick(self, ...)
		end))
	end

	return true
end

local function disableHumanoidGuards(character)
	if not (character and getconnections) then
		return false
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
	if not humanoid then
		return false
	end

	for _, prop in ipairs({ "WalkSpeed", "JumpPower" }) do
		for _, conn in ipairs(getconnections(humanoid:GetPropertyChangedSignal(prop))) do
			local fn = conn.Function
			local src = fn and tostring(debug.info(fn, "s")) .. ":" .. tostring(debug.info(fn, "l")) or "c"
			conn:Disable()
			recordEvidence("disabledConnections", prop .. " -> " .. src)
		end
	end

	return true
end

local okEnv = sanitizeEnvironment()
local okNamecall = installNamecallShield()
local okGuards = disableHumanoidGuards(LocalPlayer.Character)

LocalPlayer.CharacterAdded:Connect(function(character)
	disableHumanoidGuards(character)
end)

shared.ProjectBakiEvidence = evidence

return {
	Environment = okEnv,
	NamecallShield = okNamecall,
	HumanoidGuards = okGuards,
	Evidence = evidence,
}
