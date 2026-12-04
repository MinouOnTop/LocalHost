-- Check for table that is shared between executions.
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
local OBSIDIAN_REPO = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"

-- Services.
local marketplaceService = game:GetService("MarketplaceService")

-- State.
local entries = {
	{
		name = "Military Tycoon",
		placeIds = { 7180042682 },
		gameIds = { 2788648141 },
		keywords = { "military tycoon" },
		files = { "MilitaryTycoon_Bypass.lua", "MilitaryTycoon_Hub.lua" },
	},
	{
		name = "Project Baki",
		placeIds = { 5951002734 },
		gameIds = {},
		keywords = { "project baki" },
		files = { "ProjectBaki_Bypass.lua", "ProjectBaki_Hub.lua" },
	},
	{
		name = "DBLF",
		placeIds = { 14708667104 },
		gameIds = {},
		keywords = { "dblf" },
		files = { "DBLF_Hub.lua" },
	},
	{
		name = "Apocalypse Rising",
		placeIds = {},
		gameIds = {},
		keywords = { "apocalypse rising" },
		files = { "Apocalypse_rising_Hub.lua" },
	},
	{
		name = "Backrooms",
		placeIds = {},
		gameIds = {},
		keywords = { "backrooms" },
		files = { "BackroomsHub.lua" },
	},
	{
		name = "BloxStrike",
		placeIds = {},
		gameIds = {},
		keywords = { "bloxstrike", "blox strike" },
		files = { "BloxStrike_Bypass.lua", "BloxStrike_Hub.lua" },
	},
	{
		name = "Bug Evolution",
		placeIds = {},
		gameIds = {},
		keywords = { "bug evolution" },
		files = { "BugEvolution_bug.lua" },
	},
	{
		name = "Chess Bot",
		placeIds = {},
		gameIds = {},
		keywords = { "chess" },
		files = { "ChessBot_hub.lua" },
	},
	{
		name = "Cold War",
		placeIds = {},
		gameIds = {},
		keywords = { "cold war" },
		files = { "ColdWar_Bypass.lua", "ColdWar_Hub.lua" },
	},
	{
		name = "Electric State",
		placeIds = {},
		gameIds = {},
		keywords = { "electric state" },
		files = { "ElectricState_hub.lua" },
	},
	{
		name = "Fight In A Town",
		placeIds = {},
		gameIds = {},
		keywords = { "fight in a town" },
		files = { "FightInATown_hub.lua" },
	},
	{
		name = "Hypershot",
		placeIds = {},
		gameIds = {},
		keywords = { "hypershot" },
		files = { "Hypershot_hub.lua" },
	},
	{
		name = "Jujutsu Infinite",
		placeIds = {},
		gameIds = {},
		keywords = { "jujutsu infinite" },
		files = { "JujutsuInfinite_Bypass.lua", "JujutsuInfinite_Hub.lua" },
	},
	{
		name = "KAT",
		placeIds = {},
		gameIds = {},
		keywords = { "kat" },
		files = { "KAT_Hub.lua" },
	},
	{
		name = "Street Life Remastered",
		placeIds = {},
		gameIds = {},
		keywords = { "street life" },
		files = { "StreetLifeRemastered_hub.lua" },
	},
	{
		name = "Super Nations",
		placeIds = {},
		gameIds = {},
		keywords = { "super nations" },
		files = { "SuperNations_hub.lua" },
	},
	{
		name = "TTK",
		placeIds = {},
		gameIds = {},
		keywords = { "ttk" },
		files = { "TTK_Bypass.lua", "TTK_Hub.lua" },
	},
	{
		name = "Violence District",
		placeIds = {},
		gameIds = {},
		keywords = { "violence district" },
		files = { "ViolenceDistrict_Hub.txt" },
	},
	{
		name = "Voxel Wars",
		placeIds = {},
		gameIds = {},
		keywords = { "voxel" },
		files = { "VoxelWars_SilentAim.lua" },
	},
	{
		name = "Zombies",
		placeIds = {},
		gameIds = {},
		keywords = { "zombies" },
		files = { "Zombies_Bypass.lua", "Zombies_SilentAim.lua" },
	},
	{
		name = "Beta Map Bypass",
		placeIds = {},
		gameIds = {},
		keywords = {},
		files = { "BetaMap_Bypass.lua" },
	},
}

---Fetch remote text using the executor custom request function.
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
		return fetchUrl(REMOTE_BASE_URL .. fileName)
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

---Find a matching entry for the active PlaceId, GameId, or place name.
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

	return nil
end

---Open a manual game picker using Obsidian if auto-detection finds no match.
local function openManualPicker()
	local source = fetchUrl(OBSIDIAN_REPO .. "Library.lua")
	local loader, err = loadstring(source)
	if not loader then
		error("Failed to load Obsidian picker: " .. tostring(err))
	end

	local library = loader()
	local window = library:CreateWindow({
		Title = "Potent Loader",
		Footer = "By Minou | Potassium",
		NotifySide = "Right",
		ShowCustomCursor = true,
	})

	local mainTab = window:AddTab("Games", "gamepad-2")
	local leftGroup = mainTab:AddLeftGroupbox("Select Script", "folder")

	for _, entry in ipairs(entries) do
		leftGroup:AddButton(entry.name, function()
			library:Unload()
			runEntry(entry)
		end)
	end
end

---Initialize the loader by matching the active game or opening the manual picker.
local function initializeLoader()
	local matched = detectEntry()
	if matched then
		runEntry(matched)
		Loader.loaded = true
		return
	end

	openManualPicker()
	Loader.loaded = true
end

---This is called when initialization errors.
---@param err string
local function onInitializeError(err)
	warn("Failed to initialize Loader.")
	warn(err)
	warn(debug.traceback())
end

shared.PotentLoader = Loader
xpcall(initializeLoader, onInitializeError)

return Loader
