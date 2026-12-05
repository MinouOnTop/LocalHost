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
local replicatedFirst = game:GetService("ReplicatedFirst")
local replicatedStorage = game:GetService("ReplicatedStorage")
local starterGui = game:GetService("StarterGui")
local workspaceService = game:GetService("Workspace")

-- State.
local entries = {
	{
		name = "Apocalypse Rising 2",
		placeIds = { 863266079, 90014710188160 },
		gameIds = { 358276974 },
		keywords = { "apocalypse rising", "beta map" },
		urls = { "https://api.luarmor.net/files/v4/loaders/f409b3f6ace0bec61f1f836ba63236aa.lua" },
		detect = function()
			return replicatedFirst:FindFirstChild("Framework") ~= nil
				and workspaceService:FindFirstChild("Zombies") ~= nil
				and workspaceService:FindFirstChild("Vehicles") ~= nil
		end,
	},
	{
		name = "BloxStrike",
		placeIds = { 114234929420007 },
		gameIds = { 7633926880 },
		keywords = { "bloxstrike", "blox strike" },
		urls = { "https://api.luarmor.net/files/v4/loaders/6904f1ba72e43f1b4293ace303b69213.lua" },
		detect = function()
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			return remotes ~= nil and remotes:FindFirstChild("BAC") ~= nil
		end,
	},
	{
		name = "Cold War",
		placeIds = { 13687899540 },
		gameIds = { 4750561026 },
		keywords = { "cold war" },
		urls = { "https://api.luarmor.net/files/v4/loaders/547ef686e8bf9ef8a03e312a7396a718.lua" },
		detect = function()
			local lp = playersService.LocalPlayer
			local ps = lp and lp:FindFirstChild("PlayerScripts")
			return ps ~= nil and ps:FindFirstChild("BallisticsClient") ~= nil
		end,
	},
	{
		name = "Jujutsu Infinite",
		placeIds = { 10450270085 },
		gameIds = { 3808223175 },
		keywords = { "jujutsu infinite" },
		urls = { "https://api.luarmor.net/files/v4/loaders/1faa102d2481814e81fe50be0be90a58.lua" },
		detect = function()
			local objects = workspaceService:FindFirstChild("Objects")
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			return objects ~= nil and objects:FindFirstChild("Effects") ~= nil and remotes ~= nil and remotes:FindFirstChild("Client") ~= nil
		end,
	},
	{
		name = "Military Tycoon",
		placeIds = { 7180042682 },
		gameIds = { 2788648141 },
		keywords = { "military tycoon" },
		urls = { "https://api.luarmor.net/files/v4/loaders/e9aa460a4189367196e41fe1d4f37a0c.lua" },
		detect = function()
			local events = replicatedStorage:FindFirstChild("Events")
			return workspaceService:FindFirstChild("PlayerTycoons") ~= nil and events ~= nil and events:FindFirstChild("CC") ~= nil
		end,
	},
	{
		name = "Street Life Remastered",
		placeIds = { 114307646578245 },
		gameIds = {},
		keywords = { "street life" },
		urls = { "https://api.luarmor.net/files/v4/loaders/ad63ca55b6cc86ea3ea2a97d01fba929.lua" },
		detect = function()
			local modules = replicatedStorage:FindFirstChild("Modules")
			return modules ~= nil and modules:FindFirstChild("StretchAim") ~= nil
		end,
	},
	{
		name = "TTK",
		placeIds = { 120189115846709 },
		gameIds = { 10090256806 },
		keywords = { "ttk" },
		urls = { "https://api.luarmor.net/files/v4/loaders/ab2fbbd49ac85560730314c1b74b1196.lua" },
		detect = function()
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			local combat = remotes and remotes:FindFirstChild("Combat")
			return combat ~= nil and combat:FindFirstChild("TickHoldFlag") ~= nil
		end,
	},
	{
		name = "Voxel Wars",
		placeIds = { 78884249003161 },
		gameIds = { 10773416193 },
		keywords = { "voxel wars", "voxelwars" },
		urls = { "https://api.luarmor.net/files/v4/loaders/a87315d95234f166ef5018fbd9d86de3.lua" },
		detect = function()
			local voxel = replicatedStorage:FindFirstChild("Voxel")
			return voxel ~= nil and voxel:FindFirstChild("VR") ~= nil and replicatedStorage:FindFirstChild("Game") ~= nil
		end,
	},
}

---Fetch remote text using the executor custom request function.
---@param url string
---@return string
local function fetchUrl(url)
	local req = request or http_request or (syn and syn.request)
	if req then
		local ok, response = pcall(req, {
			Url = url,
			Method = "GET",
		})

		if ok and response and (not response.StatusCode or response.StatusCode < 400) and type(response.Body) == "string" and response.Body ~= "" then
			return response.Body
		end
	end

	return game:HttpGet(url)
end

---Read a script from the remote base URL first, falling back to local files.
---@param fileName string
---@return string
local function readScriptSource(fileName)
	local remoteErr = nil
	if REMOTE_BASE_URL ~= "" then
		local encodedName = string.gsub(fileName, " ", "%%20")
		local ok, remoteSource = pcall(fetchUrl, REMOTE_BASE_URL .. encodedName)
		if ok and type(remoteSource) == "string" and remoteSource ~= "" then
			return remoteSource
		end
		remoteErr = remoteSource
	end

	if isfile and readfile then
		local folderPath = LOCAL_FOLDER ~= "" and (LOCAL_FOLDER .. "/" .. fileName) or fileName
		if isfile(folderPath) then
			return readfile(folderPath)
		end
		if isfile(fileName) then
			return readfile(fileName)
		end
	end

	error("Failed to load " .. tostring(fileName) .. (remoteErr and (": " .. tostring(remoteErr)) or ""))
end

---Compile and execute a Lua source string with labeled errors.
---@param source string
---@param label string
local function executeSource(source, label)
	local chunk, compileErr = loadstring(source)
	if not chunk then
		error("Failed to compile " .. label .. ": " .. tostring(compileErr))
	end

	local ok, runErr = pcall(chunk)
	if not ok then
		error("Runtime error in " .. label .. ": " .. tostring(runErr))
	end
end

---Execute a script entry's URL list or file list in order.
---@param entry table
local function runEntry(entry)
	if entry.urls then
		for _, url in ipairs(entry.urls) do
			executeSource(fetchUrl(url), entry.name)
		end
	end

	if entry.files then
		for _, fileName in ipairs(entry.files) do
			executeSource(readScriptSource(fileName), fileName)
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

---Notify the user softly without opening a script picker.
---@param message string
local function notifyStatus(message)
	pcall(function()
		starterGui:SetCore("SendNotification", {
			Title = "LocalHost Loader",
			Text = message,
			Duration = 5,
		})
	end)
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

	local msg = "Unsupported game (PlaceId " .. tostring(game.PlaceId) .. ")."
	warn("[LocalHost Loader] " .. msg)
	notifyStatus(msg)
end

---This is called when initialization errors.
---@param err string
local function onInitializeError(err)
	warn("Failed to initialize LocalHost Loader.")
	warn(err)
	warn(debug.traceback())
	notifyStatus("Error: " .. tostring(err))
end

shared.LocalHostLoader = Loader
xpcall(initializeLoader, onInitializeError)

return Loader
