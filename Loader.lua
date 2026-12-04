-- LocalHost Loader | By Minou
if not shared then
	return warn("No shared, no script.")
end

-- Initialize Luraph globals if they do not exist.
loadstring("getfenv().LPH_NO_VIRTUALIZE = function(...) return ... end")()

getfenv().PP_SCRAMBLE_NUM = function(...) return ... end
getfenv().PP_SCRAMBLE_STR = function(...) return ... end
getfenv().PP_SCRAMBLE_RE_NUM = function(...) return ... end

local Loader = {
	loaded = false,
}

-- Constants.
local LOCAL_FOLDER = "after hour"
local REMOTE_BASE_URL = "https://raw.githubusercontent.com/MinouOnTop/LocalHost/refs/heads/main/"

-- Services.
local marketplaceService = game:GetService("MarketplaceService")
local playersService = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local workspaceService = game:GetService("Workspace")

-- State.
local entries = {
	{
		name = "Military Tycoon",
		placeIds = { 7180042682 },
		gameIds = { 2788648141 },
		keywords = { "military tycoon" },
		files = { "MilitaryTycoon_Hub.lua" },
		detect = function()
			local events = replicatedStorage:FindFirstChild("Events")
			return workspaceService:FindFirstChild("PlayerTycoons") ~= nil and events ~= nil and events:FindFirstChild("CC") ~= nil
		end,
	},
	{
		name = "Project Baki",
		placeIds = { 5951002734 },
		gameIds = {},
		keywords = { "project baki" },
		files = { "ProjectBaki_Hub.lua" },
		detect = function()
			return replicatedStorage:FindFirstChild("FrankHitboxReport") ~= nil
		end,
	},
	{
		name = "DBLF",
		placeIds = { 14708667104, 7446466648 },
		gameIds = {},
		keywords = { "dblf", "dragon ball: legendary forces", "legendary forces" },
		files = { "DBLF_Hub.lua" },
		detect = function()
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			return remotes ~= nil and remotes:FindFirstChild("AdminPanelAudit") ~= nil and remotes:FindFirstChild("ClientSpeedChanger") ~= nil
		end,
	},
	{
		name = "Apocalypse Rising",
		placeIds = { 863266079 },
		gameIds = {},
		keywords = { "apocalypse rising" },
		files = { "Apocalypse_rising_Hub.lua" },
		detect = function()
			return false
		end,
	},
	{
		name = "BloxStrike",
		placeIds = { 114234929420007 },
		gameIds = {},
		keywords = { "bloxstrike", "blox strike" },
		files = { "BloxStrike_Hub.lua" },
		detect = function()
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			return remotes ~= nil and remotes:FindFirstChild("BAC") ~= nil
		end,
	},
	{
		name = "Chess Bot",
		placeIds = { 6096593129, 107293527715424 },
		gameIds = {},
		keywords = { "chess" },
		files = { "ChessBot_hub.lua" },
		detect = function()
			local lp = playersService.LocalPlayer
			local gui = lp and lp:FindFirstChild("PlayerGui")
			local client = gui and gui:FindFirstChild("Client")
			return client ~= nil and client:FindFirstChild("MatchClient") ~= nil
		end,
	},
	{
		name = "Cold War",
		placeIds = { 13687899540 },
		gameIds = {},
		keywords = { "cold war" },
		files = { "ColdWar_Hub.lua" },
		detect = function()
			local lp = playersService.LocalPlayer
			local ps = lp and lp:FindFirstChild("PlayerScripts")
			return ps ~= nil and ps:FindFirstChild("BallisticsClient") ~= nil
		end,
	},
	{
		name = "Electric State",
		placeIds = { 2262441883 },
		gameIds = {},
		keywords = { "electric state" },
		files = { "ElectricState_hub.lua" },
		detect = function()
			local events = replicatedStorage:FindFirstChild("Events")
			return events ~= nil and events:FindFirstChild("MenuActionEvent") ~= nil and events:FindFirstChild("ToolsEvent") ~= nil
		end,
	},
	{
		name = "Fight In A Town",
		placeIds = { 8839087061 },
		gameIds = {},
		keywords = { "fight in a town" },
		files = { "FightInATown_hub.lua" },
		detect = function()
			local lp = playersService.LocalPlayer
			local ps = lp and lp:FindFirstChild("PlayerScripts")
			local client = ps and ps:FindFirstChild("Client")
			local controllers = client and client:FindFirstChild("Controllers")
			return controllers ~= nil and controllers:FindFirstChild("CharacterReplicationController") ~= nil
		end,
	},
	{
		name = "Hypershot",
		placeIds = { 17516596118 },
		gameIds = {},
		keywords = { "hypershot" },
		files = { "Hypershot_hub.lua" },
		detect = function()
			local entity = replicatedStorage:FindFirstChild("Entity")
			return entity ~= nil and entity:FindFirstChild("EntityClient") ~= nil and entity:FindFirstChild("Hitboxes") ~= nil
		end,
	},
	{
		name = "Jujutsu Infinite",
		placeIds = { 10450270085 },
		gameIds = {},
		keywords = { "jujutsu infinite" },
		files = { "JujutsuInfinite_Hub.lua" },
		detect = function()
			local objects = workspaceService:FindFirstChild("Objects")
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			return objects ~= nil and objects:FindFirstChild("Effects") ~= nil and remotes ~= nil and remotes:FindFirstChild("Client") ~= nil
		end,
	},
	{
		name = "KAT",
		placeIds = { 621129760 },
		gameIds = {},
		keywords = { "knife ability test", "kat" },
		files = { "KAT_Hub.lua" },
		detect = function()
			local lp = playersService.LocalPlayer
			local gui = lp and lp:FindFirstChild("PlayerGui")
			local gameUi = gui and gui:FindFirstChild("GameUI")
			return workspaceService:FindFirstChild("WorldIgnore") ~= nil and gameUi ~= nil and gameUi:FindFirstChild("Barrier") ~= nil
		end,
	},
	{
		name = "Street Life Remastered",
		placeIds = { 114307646578245 },
		gameIds = {},
		keywords = { "street life" },
		files = { "StreetLifeRemastered_hub.lua" },
		detect = function()
			local modules = replicatedStorage:FindFirstChild("Modules")
			return modules ~= nil and modules:FindFirstChild("StretchAim") ~= nil
		end,
	},
	{
		name = "Super Nations",
		placeIds = { 10658258369 },
		gameIds = {},
		keywords = { "super nations", "supernations" },
		files = { "SuperNations_hub.lua" },
		detect = function()
			return replicatedStorage:FindFirstChild("ResourceRemotes") ~= nil and replicatedStorage:FindFirstChild("HitboxConfig") ~= nil
		end,
	},
	{
		name = "TTK",
		placeIds = { 120189115846709 },
		gameIds = {},
		keywords = { "ttk" },
		files = { "TTK_Hub.lua" },
		detect = function()
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			local combat = remotes and remotes:FindFirstChild("Combat")
			return combat ~= nil and combat:FindFirstChild("TickHoldFlag") ~= nil
		end,
	},
	{
		name = "Violence District",
		placeIds = { 93978595733734 },
		gameIds = {},
		keywords = { "violence district" },
		files = { "ViolenceDistrict_Hub.txt" },
		detect = function()
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			local killers = remotes and remotes:FindFirstChild("Killers")
			return killers ~= nil and killers:FindFirstChild("FlingReport") ~= nil
		end,
	},
}

---Fetch remote text using the executor custom request function.
---@param url string
---@return string
local function fetchUrl(url)
	local req = request or http_request or (syn and syn.request)
	if req then
		local response = req({
			Url = url,
			Method = "GET",
		})

		if not response or (response.StatusCode and response.StatusCode >= 400) then
			error("HTTP request failed for " .. tostring(url))
		end

		return response.Body
	end

	return game:HttpGet(url)
end

---Read a script from local executor workspace or remote base URL.
---@param fileName string
---@return string
local function readScriptSource(fileName)
	if isfile and readfile then
		local folderPath = LOCAL_FOLDER ~= "" and (LOCAL_FOLDER .. "/" .. fileName) or fileName
		if isfile(folderPath) then
			return readfile(folderPath)
		end
		if isfile(fileName) then
			return readfile(fileName)
		end
	end

	if REMOTE_BASE_URL ~= "" then
		local encodedName = string.gsub(fileName, " ", "%%20")
		return fetchUrl(REMOTE_BASE_URL .. encodedName)
	end

	error("Script file not found locally or remotely: " .. tostring(fileName))
end

---Execute a script entry's file list in order.
---@param entry table
local function runEntry(entry)
	for _, fileName in ipairs(entry.files) do
		local source = readScriptSource(fileName)
		local chunk, compileErr = loadstring(source, "@" .. fileName)
		if not chunk then
			error("Failed to compile " .. fileName .. ": " .. tostring(compileErr))
		end

		local ok, runErr = pcall(chunk)
		if not ok then
			error("Runtime error in " .. fileName .. ": " .. tostring(runErr))
		end
	end
end

---Get the current place name in lowercase for fallback matching.
---@return string
local function getPlaceNameLower()
	local ok, info = pcall(marketplaceService.GetProductInfo, marketplaceService, game.PlaceId)
	if ok and type(info) == "table" and type(info.Name) == "string" then
		return string.lower(info.Name)
	end
	return ""
end

---Find a matching entry by PlaceId, GameId, place name, or game instances.
---@return table?
local function detectEntry()
	local placeId = game.PlaceId
	local gameId = game.GameId

	for _, entry in ipairs(entries) do
		if table.find(entry.placeIds, placeId) or table.find(entry.gameIds, gameId) then
			return entry
		end
	end

	local placeName = getPlaceNameLower()
	if placeName ~= "" then
		for _, entry in ipairs(entries) do
			for _, keyword in ipairs(entry.keywords) do
				if string.find(placeName, keyword, 1, true) then
					return entry
				end
			end
		end
	end

	for _, entry in ipairs(entries) do
		if type(entry.detect) == "function" then
			local ok, hit = pcall(entry.detect)
			if ok and hit == true then
				return entry
			end
		end
	end

	return nil
end

---Initialize the loader and silently execute the matching game hub.
local function initializeLoader()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local matched = detectEntry()
	if matched then
		runEntry(matched)
		Loader.loaded = true
		return
	end

	warn("[LocalHost Loader] Unsupported game (PlaceId " .. tostring(game.PlaceId) .. ").")
end

---This is called when initialization errors.
---@param err string
local function onInitializeError(err)
	warn("Failed to initialize LocalHost Loader.")
	warn(err)
	warn(debug.traceback())
end

shared.LocalHostLoader = Loader
xpcall(initializeLoader, onInitializeError)

return Loader
