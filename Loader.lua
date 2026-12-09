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
local KEY_SYSTEM_ENABLED = true
local LUARMOR_SDK_URL = "https://sdkapi-public.luarmor.net/library.lua"
local GET_KEY_URL = "https://ads.luarmor.net/get_key?for=2_Day_Key-zDZxVtnTeaiN"
local KEY_SAVE_FOLDER = "LocalHost"
local KEY_SAVE_FILE = "LocalHost/key.txt"
local DISCORD_URL = "https://discord.gg/XYCPWHmgJD"

-- Services.
local coreGui = game:GetService("CoreGui")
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
		name = "Basketball Zero",
		placeIds = { 129230994638464 },
		gameIds = { 7028566528 },
		keywords = { "basketball: zero", "basketball zero" },
		urls = { "https://api.luarmor.net/files/v4/loaders/da2caa12de17d18a58bb9244ae3380a5.lua" },
		detect = function()
			return replicatedStorage:FindFirstChild("Basketball") ~= nil
				and workspaceService:FindFirstChild("Hoops") ~= nil
				and replicatedStorage:FindFirstChild("Controllers") ~= nil
		end,
	},
	{
		name = "Cold War",
		placeIds = { 13687899540 },
		gameIds = { 4750561026 },
		keywords = { "cold war" },
		urls = { "https://api.luarmor.net/files/v4/loaders/547ef686e8bf9ef8a03e312a71396a718.lua" },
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
		urls = { "https://api.luarmor.net/files/v4/loaders/1faa102d2481814e81fe50be0be090a58.lua" },
		detect = function()
			local objects = workspaceService:FindFirstChild("Objects")
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			return objects ~= nil and objects:FindFirstChild("Effects") ~= nil and remotes ~= nil and remotes:FindFirstChild("Client") ~= nil
		end,
	},
	{
		name = "Rivals",
		placeIds = { 17625359962, 18126510175, 71874690745115, 117398147513099, 129604661913557, 133215910299950 },
		gameIds = { 6035872082 },
		keywords = { "rivals" },
		urls = { "https://api.luarmor.net/files/v4/loaders/7e7f66ad6f6f57521fabe28f8d674eb1.lua" },
		detect = function()
			local modules = replicatedStorage:FindFirstChild("Modules")
			local remotes = replicatedStorage:FindFirstChild("Remotes")
			local dataFolder = remotes and remotes:FindFirstChild("Data")
			return modules ~= nil
				and modules:FindFirstChild("ItemLibrary") ~= nil
				and dataFolder ~= nil
				and dataFolder:FindFirstChild("RedeemCode") ~= nil
		end,
	},
}

---Fetch remote text using the executor custom request function first.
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

	local okGet, body = pcall(game.HttpGet, game, url)
	if okGet and type(body) == "string" and body ~= "" then
		return body
	end

	error("Failed to fetch " .. tostring(url))
end

---Compile and run a Luau source string.
---@param source string
---@param label string
local function executeSource(source, label)
	local chunk, err = loadstring(source)
	if not chunk then
		error("Compile failed for " .. tostring(label) .. ": " .. tostring(err))
	end
	return chunk()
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

	error("Could not load " .. tostring(fileName) .. (remoteErr and (": " .. tostring(remoteErr)) or ""))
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

---Trim leading and trailing whitespace while preserving internal spaces.
---@param text string
---@return string
local function trimWhitespace(text)
	return string.match(text, "^%s*(.-)%s*$") or ""
end

---Read any saved key from disk or script_key global.
---@return string?
local function getInitialKey()
	local env = getgenv and getgenv() or _G
	if type(env.script_key) == "string" then
		local trimmed = trimWhitespace(env.script_key)
		if trimmed ~= "" then
			return trimmed
		end
	end

	if isfile and readfile and isfile(KEY_SAVE_FILE) then
		local ok, content = pcall(readfile, KEY_SAVE_FILE)
		if ok and type(content) == "string" then
			local trimmed = trimWhitespace(content)
			if trimmed ~= "" then
				return trimmed
			end
		end
	end

	return nil
end

---Persist a valid key to disk for future executions.
---@param key string
local function saveKey(key)
	if makefolder and isfolder and not isfolder(KEY_SAVE_FOLDER) then
		pcall(makefolder, KEY_SAVE_FOLDER)
	end
	if writefile then
		pcall(writefile, KEY_SAVE_FILE, key)
	end
end

---Extract the 32-character Luarmor script ID from an entry.
---@param entry table
---@return string?
local function extractLuarmorScriptId(entry)
	if type(entry.scriptId) == "string" and entry.scriptId ~= "" then
		return entry.scriptId
	end
	if entry.urls then
		for _, url in ipairs(entry.urls) do
			local id = string.match(url, "/loaders/([%w]+)%.lua")
			if id then
				return id
			end
		end
	end
	return nil
end

---Verify a key against Luarmor SDK for the matched entry.
---@param entry table
---@param key string
---@return boolean, string, table?
local function verifyLuarmorKey(entry, key)
	local scriptId = extractLuarmorScriptId(entry)
	if not scriptId then
		return false, "Missing Luarmor script ID for " .. tostring(entry.name) .. "."
	end

	local okSdk, luarmor = pcall(function()
		return executeSource(fetchUrl(LUARMOR_SDK_URL), "LuarmorSDK")
	end)
	if not okSdk or type(luarmor) ~= "table" then
		return false, "Failed to load Luarmor SDK."
	end

	luarmor.script_id = scriptId
	local okCheck, status = pcall(luarmor.check_key, key)
	if not okCheck or type(status) ~= "table" then
		return false, "Key check failed. Try again."
	end

	local code = status.code
	if code == "KEY_VALID" or code == "SEC_GRANTED" then
		return true, "Key valid! Loading " .. tostring(entry.name) .. "...", luarmor
	elseif code == "KEY_HWID_LOCKED" or code == "SEC_DEVICE_LOCKED" then
		return false, "HWID mismatch. Reset HWID in Discord."
	elseif code == "KEY_EXPIRED" then
		return false, "Key expired. Get a new 2-day key."
	elseif code == "KEY_INVALID" or code == "SEC_BAD_KEY" then
		return false, "Invalid key. Check your key and try again."
	end

	return false, tostring(status.message or code or "Key verification failed.")
end

---Save key and execute the matching game entry via Luarmor.
---@param entry table
---@param key string
---@param luarmor table?
local function launchAuthenticated(entry, key, luarmor)
	local env = getgenv and getgenv() or _G
	env.script_key = key
	saveKey(key)

	if luarmor and type(luarmor.load_script) == "function" then
		luarmor.load_script()
	else
		runEntry(entry)
	end

	Loader.loaded = true
end

---Display the key prompt UI and wait for valid key entry.
---@param entry table
---@param initialMessage string?
local function promptForKey(entry, initialMessage)
	local parentGui = (gethui and gethui()) or coreGui
	local existing = parentGui:FindFirstChild("LocalHostKeySystem")
	if existing then
		existing:Destroy()
	end

	local getKeyUrl = entry.getKeyUrl or GET_KEY_URL

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LocalHostKeySystem"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = parentGui

	local card = Instance.new("Frame")
	card.Size = UDim2.fromOffset(380, 220)
	card.Position = UDim2.new(0.5, -190, 0.5, -110)
	card.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	card.BorderSizePixel = 0
	card.Active = true
	card.Draggable = true
	card.Parent = screenGui

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 10)
	cardCorner.Parent = card

	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color = Color3.fromRGB(68, 120, 255)
	cardStroke.Thickness = 1.4
	cardStroke.Parent = card

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -46, 0, 38)
	title.Position = UDim2.fromOffset(14, 4)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 16
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(240, 244, 255)
	title.Text = "LocalHost Key System | " .. tostring(entry.name)
	title.Parent = card

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(28, 28)
	closeBtn.Position = UDim2.new(1, -36, 0, 8)
	closeBtn.BackgroundColor3 = Color3.fromRGB(38, 42, 52)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 14
	closeBtn.TextColor3 = Color3.fromRGB(220, 225, 235)
	closeBtn.Text = "X"
	closeBtn.Parent = card
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -28, 0, 24)
	statusLabel.Position = UDim2.fromOffset(14, 44)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextSize = 13
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.TextColor3 = initialMessage and Color3.fromRGB(255, 110, 110) or Color3.fromRGB(165, 175, 195)
	statusLabel.Text = initialMessage or "Enter your key or get 2-day access."
	statusLabel.Parent = card

	local keyBox = Instance.new("TextBox")
	keyBox.Size = UDim2.new(1, -28, 0, 38)
	keyBox.Position = UDim2.fromOffset(14, 76)
	keyBox.BackgroundColor3 = Color3.fromRGB(30, 33, 42)
	keyBox.Font = Enum.Font.GothamMedium
	keyBox.TextSize = 14
	keyBox.TextColor3 = Color3.fromRGB(240, 244, 255)
	keyBox.PlaceholderColor3 = Color3.fromRGB(115, 125, 145)
	keyBox.PlaceholderText = "Paste key here..."
	keyBox.Text = ""
	keyBox.ClearTextOnFocus = false
	keyBox.Parent = card
	Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 8)

	local verifyBtn = Instance.new("TextButton")
	verifyBtn.Size = UDim2.new(1, -28, 0, 38)
	verifyBtn.Position = UDim2.fromOffset(14, 124)
	verifyBtn.BackgroundColor3 = Color3.fromRGB(68, 120, 255)
	verifyBtn.Font = Enum.Font.GothamBold
	verifyBtn.TextSize = 14
	verifyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	verifyBtn.Text = "Verify Key"
	verifyBtn.Parent = card
	Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 8)

	local getKeyBtn = Instance.new("TextButton")
	getKeyBtn.Size = UDim2.new(0.5, -18, 0, 34)
	getKeyBtn.Position = UDim2.fromOffset(14, 172)
	getKeyBtn.BackgroundColor3 = Color3.fromRGB(38, 42, 52)
	getKeyBtn.Font = Enum.Font.GothamSemibold
	getKeyBtn.TextSize = 13
	getKeyBtn.TextColor3 = Color3.fromRGB(230, 235, 245)
	getKeyBtn.Text = "Get 2-Day Key"
	getKeyBtn.Parent = card
	Instance.new("UICorner", getKeyBtn).CornerRadius = UDim.new(0, 8)

	local discordBtn = Instance.new("TextButton")
	discordBtn.Size = UDim2.new(0.5, -18, 0, 34)
	discordBtn.Position = UDim2.new(0.5, 4, 0, 172)
	discordBtn.BackgroundColor3 = Color3.fromRGB(38, 42, 52)
	discordBtn.Font = Enum.Font.GothamSemibold
	discordBtn.TextSize = 13
	discordBtn.TextColor3 = Color3.fromRGB(230, 235, 245)
	discordBtn.Text = "Buy $5 Lifetime"
	discordBtn.Parent = card
	Instance.new("UICorner", discordBtn).CornerRadius = UDim.new(0, 8)

	local checking = false
	verifyBtn.MouseButton1Click:Connect(function()
		if checking then
			return
		end

		local inputKey = trimWhitespace(keyBox.Text or "")
		if inputKey == "" then
			statusLabel.TextColor3 = Color3.fromRGB(255, 110, 110)
			statusLabel.Text = "Please enter a key first."
			return
		end

		checking = true
		verifyBtn.Text = "Checking..."
		statusLabel.TextColor3 = Color3.fromRGB(165, 175, 195)
		statusLabel.Text = "Verifying key with Luarmor..."

		local valid, message, luarmor = verifyLuarmorKey(entry, inputKey)
		if valid then
			statusLabel.TextColor3 = Color3.fromRGB(110, 245, 150)
			statusLabel.Text = message
			task.wait(0.2)
			screenGui:Destroy()
			launchAuthenticated(entry, inputKey, luarmor)
		else
			statusLabel.TextColor3 = Color3.fromRGB(255, 110, 110)
			statusLabel.Text = message
			verifyBtn.Text = "Verify Key"
			checking = false
		end
	end)

	getKeyBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			pcall(setclipboard, getKeyUrl)
		end
		statusLabel.TextColor3 = Color3.fromRGB(120, 200, 255)
		statusLabel.Text = "2-Day key link copied to clipboard."
	end)

	discordBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			pcall(setclipboard, DISCORD_URL)
		end
		statusLabel.TextColor3 = Color3.fromRGB(120, 200, 255)
		statusLabel.Text = "Discord invite copied to clipboard."
	end)

	closeBtn.MouseButton1Click:Connect(function()
		screenGui:Destroy()
	end)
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

---Initialize the loader, verify the Luarmor key if enabled, and execute the matching game hub.
local function initializeLoader()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local matched = detectEntry()
	if not matched then
		local msg = "Unsupported game (PlaceId " .. tostring(game.PlaceId) .. ")."
		warn("[LocalHost Loader] " .. msg)
		notifyStatus(msg)
		return
	end

	if KEY_SYSTEM_ENABLED then
		local savedKey = getInitialKey()
		if savedKey then
			local valid, message, luarmor = verifyLuarmorKey(matched, savedKey)
			if valid then
				launchAuthenticated(matched, savedKey, luarmor)
				return
			end
			promptForKey(matched, message)
			return
		end
		promptForKey(matched)
		return
	end

	runEntry(matched)
	Loader.loaded = true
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
