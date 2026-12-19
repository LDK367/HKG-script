local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local function getEnvTable()
	if type(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			return env
		end
	end
	return _G
end

local envTable = getEnvTable()

local function httpGet(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and #res > 0 then
		return res
	end

	local req = (type(request) == "function" and request)
		or (type(http_request) == "function" and http_request)
		or (type(http) == "table" and type(http.request) == "function" and http.request)
		or (type(syn) == "table" and type(syn.request) == "function" and syn.request)

	if req then
		local rOk, rRes = pcall(function()
			return req({ Url = url, Method = "GET" })
		end)
		if rOk and type(rRes) == "table" and type(rRes.Body) == "string" and #rRes.Body > 0 then
			return rRes.Body
		end
	end

	local gOk, gRes = pcall(function()
		return HttpService:GetAsync(url)
	end)
	if gOk and type(gRes) == "string" and #gRes > 0 then
		return gRes
	end

	error("HttpGet unavailable for: " .. tostring(url))
end

local LOGO_ASSET_ID = "rbxassetid://87203593621460"
local PLAYER_THUMB_URL = string.format(
	"rbxthumb://type=AvatarBust&id=%d&w=420&h=420",
	LocalPlayer.UserId
)

local function loadWindUI()
	local urls = {
		"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
		"https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua",
	}
	for _, url in ipairs(urls) do
		local ok, source = pcall(httpGet, url)
		if ok and type(source) == "string" and #source > 200 then
			local fn, compileErr = loadstring(source)
			if fn then
				local runOk, ui = pcall(fn)
				if runOk and type(ui) == "table" then
					return ui
				end
				warn("[HKG] WindUI runtime err: " .. tostring(ui))
			else
				warn("[HKG] WindUI compile err: " .. tostring(compileErr))
			end
		end
	end
	return nil
end

local WindUI = loadWindUI()
if not WindUI then
	warn("[HKG] Không thể tải WindUI.")
	return
end

local function getPlayerAvatar(userId, thumbType, thumbSize)
	local ok, url = pcall(function()
		return Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)
	end)
	if ok and type(url) == "string" and url ~= "" then
		return url
	end
	return string.format("rbxthumb://type=AvatarBust&id=%d&w=420&h=420", userId)
end

local combatConfig = {
	enabled = false,
	hideVoid = false,
	autoNextTarget = true,
	wallComboAnywhere = false,
	distance = 5,
	height = 1.5,
	antiVoid = true,
	mode = "behind",
	targetMode = "random",
	selected = {},
	selectedUserIds = {},
	orbitSpeed = 5
}

local walkspeedConfig = {
	enabled = false,
	speed = 16
}

local fixLagConfig = {
	enabled = false
}

local uiSettings = {
	language = "vi",
	theme = "purple",
	scalePercent = 100,
	autoLoadConfig = false
}

local THEMES = {
	purple = {
		Name = "HKGPurpleBlack",
		Accent = Color3.fromHex("8B5CF6"),
		Primary = Color3.fromHex("A855F7"),
		Secondary = Color3.fromHex("1E1433"),
		Background = Color3.fromHex("0B0812"),
		Surface = Color3.fromHex("140E21"),
		Text = Color3.fromHex("F5F3FF"),
		TextSecondary = Color3.fromHex("B7A8DF"),
		Border = Color3.fromHex("5B21B6"),
	},
	emerald = {
		Name = "HKGEmeraldDark",
		Accent = Color3.fromHex("10B981"),
		Primary = Color3.fromHex("34D399"),
		Secondary = Color3.fromHex("0E2922"),
		Background = Color3.fromHex("07120F"),
		Surface = Color3.fromHex("0C1E19"),
		Text = Color3.fromHex("ECFDF5"),
		TextSecondary = Color3.fromHex("9EE0C8"),
		Border = Color3.fromHex("047857"),
	},
	crimson = {
		Name = "HKGCrimsonDark",
		Accent = Color3.fromHex("F43F5E"),
		Primary = Color3.fromHex("FB7185"),
		Secondary = Color3.fromHex("2B1019"),
		Background = Color3.fromHex("12070B"),
		Surface = Color3.fromHex("1E0C13"),
		Text = Color3.fromHex("FFF1F2"),
		TextSecondary = Color3.fromHex("F0A6B3"),
		Border = Color3.fromHex("BE123C"),
	},
	ocean = {
		Name = "HKGOceanDark",
		Accent = Color3.fromHex("0EA5E9"),
		Primary = Color3.fromHex("38BDF8"),
		Secondary = Color3.fromHex("0F2235"),
		Background = Color3.fromHex("071019"),
		Surface = Color3.fromHex("0C1B2A"),
		Text = Color3.fromHex("F0F9FF"),
		TextSecondary = Color3.fromHex("9BCBE8"),
		Border = Color3.fromHex("0369A1"),
	},
}

for _, themeSpec in pairs(THEMES) do
	pcall(function()
		if WindUI.AddTheme then
			WindUI:AddTheme(themeSpec)
		end
	end)
end

local KING_TECH_KEY = "CleanFeets911"

local LOCALE = {
	vi = {
		windowTitle = "HKG Official",
		windowAuthor = "Version 2",
		tabInfo = "Thông tin (Info)",
		tabCombat = "Tấn công (Attack)",
		tabTechHelp = "Tech",
		tabMoveset = "Moveset",
		tabUtility = "Tiện ích (Utility)",
		tabMisc = "Khác (Misc)",
		tabSettings = "Cài đặt (Settings)",

		secProfile = "Hồ sơ người chơi",
		profileDesc = "ID: %d • Tuổi tài khoản: %d ngày • Gói: %s",
		secStatusEnv = "Trạng thái & Môi trường",
		statusReadyTitle = "Trạng thái: Sẵn sàng",
		statusReadyDesc = "HKG Official V2 đang chạy ổn định",
		statusLiveTitle = "Trạng thái: Ổn định • %s",
		statusLiveDesc = "FPS: %d • Ping: %d ms • %s",
		dayPhase = "Ban ngày",
		nightPhase = "Ban đêm",
		shadowsOn = "Bóng đổ: Bật",
		shadowsOff = "Bóng đổ: Tắt",
		lightingLoadingTitle = "Ánh sáng & Thời gian: Đang cập nhật...",
		lightingLoadingDesc = "Đang lấy thông số từ bản đồ...",
		lightingLiveTitle = "Ánh sáng: Độ sáng %.1f • Giờ %.2f",
		lightingLiveDesc = "Môi trường (%d, %d, %d) • Phơi sáng %.2f",
		versionTitle = "Phiên bản",
		versionDesc = "HKG Official • Version 2",

		secCombat = "Tấn công",
		attackToggle = "Attack",
		attackDesc = "Bám mục tiêu, hỗ trợ tấn công và chỉ đổi mục tiêu khi mục tiêu chết/rời",
		wallComboToggle = "Wall combo anywhere",
		wallComboDesc = "Kích hoạt Wall Combo ở mọi vị trí",
		targetModeDropdown = "Chế độ chọn mục tiêu",
		targetModeDesc = "Chọn cách lấy mục tiêu chiến đấu",
		tmRandom = "Ngẫu nhiên",
		tmNearest = "Gần nhất",
		tmLock = "Khóa mục tiêu",
		lockListDropdown = "Danh sách khóa mục tiêu",
		lockListDesc = "Chọn một hoặc nhiều người chơi để khóa",
		lockListEmpty = "Không có người chơi khác trong máy chủ",
		attachModeDropdown = "Chế độ vị trí bám",
		attachModeDesc = "Chọn kiểu bám vào mục tiêu",
		amBehind = "Sau lưng",
		amOrbit = "Xoay quanh",
		amDown = "Bên dưới",
		distanceSlider = "Khoảng cách",
		distanceDesc = "Khoảng cách bám tính theo studs",
		heightSlider = "Độ cao",
		heightDesc = "Độ cao tương đối so với mục tiêu",
		orbitSpeedSlider = "Tốc độ xoay",
		orbitSpeedDesc = "Tốc độ quay quanh khi dùng chế độ Xoay quanh",

		secTechHelp = "Tech",
		kingsTechTitle = "King tech",
		kingsTechDesc = "Ghi chú: Khả dụng ở PC tốt • Mobile sẽ lỗi.\nNhấn để chạy ngay King tech (bản mới).",
		kingsTechErr = "Không thể chạy King tech.",
		kingsTechKeyTitle = "Key= (CleanFeets911  )",
		kingsTechKeyDesc = "Nhấn để copy chữ trong ngoặc: CleanFeets911",
		kingsTechKeyCopied = "Đã copy Key: CleanFeets911",
		kingsTechKeyFail = "Executor không hỗ trợ clipboard. Key: CleanFeets911",
		suppaTechTitle = "suppa tech",
		suppaTechDesc = "Nhấn để chạy ngay suppa tech",
		suppaTechErr = "Không thể chạy suppa tech.",
		instantLethalTitle = "Instant lethal",
		instantLethalDesc = "Sử dụng một lần Instant lethal",
		instantLethalUseLabel = "Sử dụng",
		instantLethalUsedLabel = "Đã dùng ✓",
		instantLethalErr = "Không thể chạy Instant lethal.",
		instantTwistedTitle = "Instant Twisted",
		instantTwistedDesc = "Chú thích: Chỉ nhân vật Garou mới có tác dụng.",
		instantTwistedUseLabel = "Sử dụng",
		instantTwistedErr = "Không thể chạy Instant Twisted.",
		secMoveset = "Moveset",
		ichoTitle = "icho",
		ichoDesc = "Sử dụng nhân vật saitama\nLưu ý! chỉ máy mạnh mới sử dụng tốt",
		ichoUseLabel = "Sử dụng",
		ichoRunErr = "Không thể chạy moveset icho.",
		gokuTitle = "GOKU",
		gokuDesc = "sử dụng saitama",
		gokuUseLabel = "Sử dụng",
		gokuRunErr = "Không thể chạy moveset GOKU.",
		nekoSukunaTitle = "Neko SuKuna",
		nekoSukunaDesc = "Dạng Sukuna nữ giới",
		nekoSukunaUseLabel = "Sử dụng",
		nekoSukunaRunErr = "Không thể chạy moveset Neko SuKuna.",
		sansTitle = "Sans",
		sansDesc = "Moveset Sans",
		sansUseLabel = "Sử dụng",
		sansRunErr = "Không thể chạy moveset Sans.",
		secMisc = "Khác",
		miscTitle = "Khác",
		miscPlaceholder = "Đang sẵn sàng cho các tiện ích mở rộng khác",

		secUtility = "Tiện ích",
		antiVoidToggle = "Anti Void",
		antiVoidDesc = "Chống rơi vực và bảo vệ khỏi hố sâu",
		hideVoidToggle = "Hide void",
		hideVoidDesc = "Ẩn nhân vật xuống vùng sâu an toàn",
		invisibleToggle = "Invisible",
		invisibleDesc = "Làm mờ / tàng hình nhân vật",
		walkspeedToggle = "Walkspeed",
		walkspeedDesc = "Ghi đè tốc độ di chuyển của nhân vật",
		walkspeedSlider = "Tốc độ di chuyển",
		walkspeedSliderDesc = "Điều chỉnh giá trị Walkspeed (0 - 300)",
		fixLagToggle = "Fix lag",
		fixLagDesc = "Xoá VFX nặng, cây/lá TSB, chống mảnh nổ gây lag và giảm đồ hoạ vừa",

		floatTogglePrefix = "Nút nổi: %s",
		floatToggleDesc = "Hiển thị nút nổi bật/tắt kéo thả được cho %s",
		onState = "BẬT",
		offState = "TẮT",

		secConfig = "Cấu hình lưu & tải",
		autoLoadToggle = "Tự động tải cấu hình",
		autoLoadDesc = "Tự khôi phục chức năng, nút nổi và thông số đã lưu khi mở",
		saveConfigBtn = "Lưu cấu hình hiện tại",
		saveConfigDesc = "Lưu toàn bộ công tắc, nút nổi, chế độ và thanh trượt",
		loadConfigBtn = "Tải cấu hình đã lưu",
		loadConfigDesc = "Áp dụng ngay cấu hình đã lưu trước đó",
		resetConfigBtn = "Đặt lại mặc định",
		resetConfigDesc = "Khôi phục toàn bộ cài đặt về ban đầu",

		secAppearance = "Giao diện & Kích thước",
		themeDropdown = "Màu sắc menu",
		themeDesc = "Đổi bảng màu hiển thị của menu",
		themePurple = "Tím & Đen",
		themeEmerald = "Ngọc lục bảo",
		themeCrimson = "Hồng ngọc",
		themeOcean = "Xanh đại dương",
		scaleSlider = "Độ to nhỏ menu (%)",
		scaleDesc = "Chỉnh kích thước cửa sổ vừa chuẩn mặc định (80% - 110%)",

		secLanguage = "Ngôn ngữ",
		languageDropdown = "Ngôn ngữ giao diện",
		languageDesc = "Chuyển đổi giữa Tiếng Việt và Tiếng Anh",
		langVi = "Tiếng Việt",
		langEn = "English",

		notifySaved = "Đã lưu cấu hình thành công.",
		notifyLoaded = "Đã tải cấu hình thành công.",
		notifyNoConfig = "Chưa có cấu hình nào được lưu.",
		notifyReset = "Đã đặt lại cấu hình mặc định.",
		notifyLangVi = "Đã chuyển giao diện sang Tiếng Việt.",
		notifyLangEn = "Switched interface language to English.",
	},
	en = {
		windowTitle = "HKG Official",
		windowAuthor = "Version 2",
		tabInfo = "Info (Thông tin)",
		tabCombat = "Attack (Tấn công)",
		tabTechHelp = "Tech",
		tabMoveset = "Moveset",
		tabUtility = "Utility (Tiện ích)",
		tabMisc = "Khác (Misc)",
		tabSettings = "Settings (Cài đặt)",

		secProfile = "Player Profile",
		profileDesc = "ID: %d • Account Age: %d days • Membership: %s",
		secStatusEnv = "Status & Environment",
		statusReadyTitle = "Status: Ready",
		statusReadyDesc = "HKG Official V2 is running smoothly",
		statusLiveTitle = "Status: Stable • %s",
		statusLiveDesc = "FPS: %d • Ping: %d ms • %s",
		dayPhase = "Day",
		nightPhase = "Night",
		shadowsOn = "Shadows: On",
		shadowsOff = "Shadows: Off",
		lightingLoadingTitle = "Lighting & Time: Updating...",
		lightingLoadingDesc = "Reading map environment data...",
		lightingLiveTitle = "Lighting: Brightness %.1f • Time %.2f",
		lightingLiveDesc = "Ambient (%d, %d, %d) • Exposure %.2f",
		versionTitle = "Version",
		versionDesc = "HKG Official • Version 2",

		secCombat = "Attack",
		attackToggle = "Attack",
		attackDesc = "Follow target, assist attack, and only switch when target dies/leaves",
		wallComboToggle = "Wall combo anywhere",
		wallComboDesc = "Trigger Wall Combo from any position",
		targetModeDropdown = "Target Mode",
		targetModeDesc = "Select how combat targets are chosen",
		tmRandom = "Random",
		tmNearest = "Nearest",
		tmLock = "Target Lock",
		lockListDropdown = "Locked Targets List",
		lockListDesc = "Select one or more players to lock",
		lockListEmpty = "No other players in server",
		attachModeDropdown = "Position Mode",
		attachModeDesc = "Select how you attach to the target",
		amBehind = "Behind",
		amOrbit = "Orbit",
		amDown = "Down",
		distanceSlider = "Distance",
		distanceDesc = "Attach distance in studs",
		heightSlider = "Height",
		heightDesc = "Height offset relative to target",
		orbitSpeedSlider = "Orbit Speed",
		orbitSpeedDesc = "Rotation speed when using Orbit mode",

		secTechHelp = "Tech",
		kingsTechTitle = "King tech",
		kingsTechDesc = "Note: Works best on PC • Mobile will error.\nClick to run latest King tech.",
		kingsTechErr = "Failed to run King tech.",
		kingsTechKeyTitle = "Key= (CleanFeets911  )",
		kingsTechKeyDesc = "Click to copy text inside parentheses: CleanFeets911",
		kingsTechKeyCopied = "Copied Key: CleanFeets911",
		kingsTechKeyFail = "Clipboard unavailable. Key: CleanFeets911",
		suppaTechTitle = "suppa tech",
		suppaTechDesc = "Click to run suppa tech immediately",
		suppaTechErr = "Failed to run suppa tech.",
		instantLethalTitle = "Instant lethal",
		instantLethalDesc = "One-time use Instant lethal",
		instantLethalUseLabel = "Use",
		instantLethalUsedLabel = "Used ✓",
		instantLethalErr = "Failed to run Instant lethal.",
		instantTwistedTitle = "Instant Twisted",
		instantTwistedDesc = "Note: Only works with the Garou character.",
		instantTwistedUseLabel = "Use",
		instantTwistedErr = "Failed to run Instant Twisted.",
		secMoveset = "Moveset",
		ichoTitle = "icho",
		ichoDesc = "Sử dụng nhân vật saitama\nLưu ý! chỉ máy mạnh mới sử dụng tốt",
		ichoUseLabel = "Use",
		ichoRunErr = "Failed to run icho moveset.",
		gokuTitle = "GOKU",
		gokuDesc = "use saitama",
		gokuUseLabel = "Use",
		gokuRunErr = "Failed to run GOKU moveset.",
		nekoSukunaTitle = "Neko SuKuna",
		nekoSukunaDesc = "Female Sukuna form",
		nekoSukunaUseLabel = "Use",
		nekoSukunaRunErr = "Failed to run Neko SuKuna moveset.",
		sansTitle = "Sans",
		sansDesc = "Sans Moveset",
		sansUseLabel = "Use",
		sansRunErr = "Failed to run Sans moveset.",
		secMisc = "Misc",
		miscTitle = "Misc",
		miscPlaceholder = "Ready for miscellaneous utilities",

		secUtility = "Utility",
		antiVoidToggle = "Anti Void",
		antiVoidDesc = "Prevent falling into void and deep pits",
		hideVoidToggle = "Hide void",
		hideVoidDesc = "Hide character in a deep safe zone",
		invisibleToggle = "Invisible",
		invisibleDesc = "Make character transparent / invisible",
		walkspeedToggle = "Walkspeed",
		walkspeedDesc = "Override character movement speed",
		walkspeedSlider = "Movement Speed",
		walkspeedSliderDesc = "Adjust Walkspeed value (0 - 300)",
		fixLagToggle = "Fix lag",
		fixLagDesc = "Remove heavy VFX, TSB trees/leaves, curb debris spikes and mildly lower graphics",

		floatTogglePrefix = "Float Button: %s",
		floatToggleDesc = "Show a draggable toggle button for %s",
		onState = "ON",
		offState = "OFF",

		secConfig = "Config Save & Load",
		autoLoadToggle = "Auto Load Config",
		autoLoadDesc = "Automatically restore saved toggles, float buttons, and values on start",
		saveConfigBtn = "Save Current Config",
		saveConfigDesc = "Save all toggles, float buttons, modes, and sliders",
		loadConfigBtn = "Load Saved Config",
		loadConfigDesc = "Apply previously saved configuration now",
		resetConfigBtn = "Reset to Default",
		resetConfigDesc = "Restore all settings to default values",

		secAppearance = "Appearance & Size",
		themeDropdown = "Menu Color Theme",
		themeDesc = "Switch menu color palette",
		themePurple = "Purple & Black",
		themeEmerald = "Emerald Dark",
		themeCrimson = "Crimson Dark",
		themeOcean = "Ocean Dark",
		scaleSlider = "Menu Size (%)",
		scaleDesc = "Adjust standard window dimensions (80% - 110%)",

		secLanguage = "Language",
		languageDropdown = "Interface Language",
		languageDesc = "Switch between Vietnamese and English",
		langVi = "Tiếng Việt",
		langEn = "English",

		notifySaved = "Configuration saved.",
		notifyLoaded = "Configuration loaded.",
		notifyNoConfig = "No saved configuration found.",
		notifyReset = "Settings reset to default.",
		notifyLangVi = "Đã chuyển giao diện sang Tiếng Việt.",
		notifyLangEn = "Switched interface language to English.",
	}
}

local function L(key)
	local langPack = LOCALE[uiSettings.language] or LOCALE.vi
	return langPack[key] or LOCALE.vi[key] or key
end

local BASE_WIDTH = 640
local BASE_HEIGHT = 470
local BASE_SIDEBAR = 196

local okWin, Window = pcall(function()
	return WindUI:CreateWindow({
		Title = "HKG Official",
		Icon = LOGO_ASSET_ID,
		Author = L("windowAuthor"),
		Folder = "HKG_Official_V2",
		Theme = "Dark",
		Transparent = true,
		Resizable = true,
		SideBarWidth = BASE_SIDEBAR,
		Size = UDim2.fromOffset(BASE_WIDTH, BASE_HEIGHT),
		HideSearchBar = true,
		Acrylic = false,
	})
end)
if not okWin or not Window then
	warn("[HKG] CreateWindow lỗi: " .. tostring(Window))
	return
end

local function notify(titleText, contentText)
	pcall(function()
		if WindUI.Notify then
			WindUI:Notify({
				Title = titleText,
				Content = contentText,
				Duration = 2.5,
			})
		end
	end)
end

local function copyToClipboard(text)
	local copyFn = (type(setclipboard) == "function" and setclipboard)
		or (type(toclipboard) == "function" and toclipboard)
		or (type(set_clipboard) == "function" and set_clipboard)
	if copyFn then
		local ok = pcall(copyFn, text)
		if ok then return true end
	end
	return false
end

pcall(function()
	if CoreGui:FindFirstChild("HKG_FloatingFeatureButtons_V2") then
		CoreGui.HKG_FloatingFeatureButtons_V2:Destroy()
	end
end)

local floatGui = Instance.new("ScreenGui")
floatGui.Name = "HKG_FloatingFeatureButtons_V2"
floatGui.ResetOnSpawn = false
floatGui.IgnoreGuiInset = true
floatGui.DisplayOrder = 120
pcall(function() floatGui.Parent = CoreGui end)
if not floatGui.Parent then
	floatGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local floatRegistry = {}
local floatIndexCounter = 0

local function getCurrentThemePalette()
	local spec = THEMES[uiSettings.theme] or THEMES.purple
	return {
		bg = spec.Background,
		surface = spec.Surface,
		secondary = spec.Secondary,
		accent = spec.Accent,
		primary = spec.Primary,
		text = spec.Text,
		sub = spec.TextSecondary,
		border = spec.Border,
	}
end

local function clampFrameToViewport(frame)
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
	if not vp or vp.X <= 0 or vp.Y <= 0 then return end
	local w = frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.X or 152
	local h = frame.AbsoluteSize.Y > 0 and frame.AbsoluteSize.Y or 38
	local maxX = math.max(8, vp.X - w - 8)
	local maxY = math.max(8, vp.Y - h - 8)
	local x = math.clamp(frame.Position.X.Offset, 8, maxX)
	local y = math.clamp(frame.Position.Y.Offset, 8, maxY)
	frame.Position = UDim2.fromOffset(x, y)
end

local function bindSmoothDragAndClick(frame, clickTarget, onTapCallback)
	local activeInput = nil
	local dragging = false
	local movedBeyondThreshold = false
	local dragStartPos = Vector2.zero
	local frameStartOffset = Vector2.zero
	local DRAG_THRESHOLD = 6

	local function beginDrag(input)
		if activeInput ~= nil then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		activeInput = input
		dragging = true
		movedBeyondThreshold = false
		dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
		frameStartOffset = Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
	end

	local function updateDrag(input)
		if not dragging or input ~= activeInput then return end
		local curPos = Vector2.new(input.Position.X, input.Position.Y)
		local delta = curPos - dragStartPos
		if delta.Magnitude >= DRAG_THRESHOLD then
			movedBeyondThreshold = true
		end
		if movedBeyondThreshold then
			frame.Position = UDim2.fromOffset(
				frameStartOffset.X + delta.X,
				frameStartOffset.Y + delta.Y
			)
		end
	end

	local function endDrag(input)
		if input ~= activeInput then return end
		local wasTap = dragging and (not movedBeyondThreshold)
		activeInput = nil
		dragging = false
		if movedBeyondThreshold then
			clampFrameToViewport(frame)
		end
		movedBeyondThreshold = false
		if wasTap and type(onTapCallback) == "function" then
			onTapCallback()
		end
	end

	frame.InputBegan:Connect(beginDrag)
	clickTarget.InputBegan:Connect(beginDrag)

	UserInputService.InputChanged:Connect(function(input)
		if input == activeInput and (
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		) then
			updateDrag(input)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input == activeInput then
			endDrag(input)
		end
	end)
end

local function applyFloatingThemeStyle(entry)
	if not entry or not entry.frame or not entry.frame.Parent then return end
	local pal = getCurrentThemePalette()
	local active = entry.getActive()

	entry.frame.BackgroundColor3 = active and pal.secondary or pal.surface
	entry.frame.BackgroundTransparency = active and 0.14 or 0.24
	if entry.stroke then
		entry.stroke.Color = active and pal.primary or pal.border
		entry.stroke.Transparency = active and 0.15 or 0.35
	end
	if entry.badge then
		entry.badge.BackgroundColor3 = active and pal.accent or pal.bg
		entry.badge.BackgroundTransparency = active and 0.15 or 0.35
		entry.badge.TextColor3 = active and Color3.fromRGB(255, 255, 255) or pal.sub
	end
	if entry.titleLabel then
		entry.titleLabel.TextColor3 = active and pal.text or pal.sub
	end
end

local function refreshFloatingEntryText(entry)
	if not entry or not entry.frame or not entry.frame.Parent then return end
	local active = entry.getActive()
	local labelText = entry.getName()
	if entry.titleLabel then
		entry.titleLabel.Text = labelText
	end
	if entry.badge then
		entry.badge.Text = active and L("onState") or L("offState")
	end
	applyFloatingThemeStyle(entry)
end

local function registerFloatingFeature(key, getNameFn, getActiveFn, setActiveFn)
	floatIndexCounter += 1
	local idx = floatIndexCounter

	local defaultPos = UDim2.fromOffset(
		24 + ((idx - 1) % 3) * 160,
		110 + math.floor(((idx - 1) % 5) / 3) * 46
	)

	local frame = Instance.new("Frame")
	frame.Name = "Float_" .. key
	frame.Size = UDim2.fromOffset(152, 38)
	frame.Position = defaultPos
	frame.Visible = false
	frame.Active = true
	frame.BorderSizePixel = 0
	frame.Parent = floatGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 1.3
	uiStroke.Parent = frame

	local logoImg = Instance.new("ImageLabel")
	logoImg.Size = UDim2.fromOffset(20, 20)
	logoImg.Position = UDim2.fromOffset(8, 9)
	logoImg.BackgroundTransparency = 1
	logoImg.Image = LOGO_ASSET_ID
	logoImg.ScaleType = Enum.ScaleType.Fit
	logoImg.Parent = frame

	local logoCorner = Instance.new("UICorner")
	logoCorner.CornerRadius = UDim.new(0, 5)
	logoCorner.Parent = logoImg

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -72, 1, 0)
	titleLabel.Position = UDim2.fromOffset(33, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 10
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	titleLabel.Parent = frame

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.fromOffset(34, 22)
	badge.Position = UDim2.new(1, -40, 0.5, -11)
	badge.Font = Enum.Font.GothamBlack
	badge.TextSize = 9
	badge.BorderSizePixel = 0
	badge.Parent = frame

	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(0, 6)
	badgeCorner.Parent = badge

	local clickBtn = Instance.new("TextButton")
	clickBtn.Size = UDim2.fromScale(1, 1)
	clickBtn.BackgroundTransparency = 1
	clickBtn.Text = ""
	clickBtn.AutoButtonColor = false
	clickBtn.Active = true
	clickBtn.Parent = frame

	local entry = {
		key = key,
		frame = frame,
		defaultPos = defaultPos,
		stroke = uiStroke,
		titleLabel = titleLabel,
		badge = badge,
		getName = getNameFn,
		getActive = getActiveFn,
		setActive = setActiveFn,
		shown = false,
	}

	bindSmoothDragAndClick(frame, clickBtn, function()
		local nextVal = not entry.getActive()
		entry.setActive(nextVal)
		refreshFloatingEntryText(entry)
	end)

	floatRegistry[key] = entry
	refreshFloatingEntryText(entry)

	return {
		setVisible = function(vis)
			entry.shown = (vis == true)
			frame.Visible = entry.shown
			if entry.shown then
				clampFrameToViewport(frame)
			end
			refreshFloatingEntryText(entry)
		end,
		isVisible = function()
			return entry.shown
		end,
		setPosition = function(x, y)
			if type(x) == "number" and type(y) == "number" then
				frame.Position = UDim2.fromOffset(x, y)
				clampFrameToViewport(frame)
			end
		end,
		resetPosition = function()
			frame.Position = entry.defaultPos
			clampFrameToViewport(frame)
		end,
		sync = function()
			refreshFloatingEntryText(entry)
		end,
	}
end

local function refreshAllFloatingButtons()
	for _, entry in pairs(floatRegistry) do
		refreshFloatingEntryText(entry)
	end
end

local CONFIG_FILE_PATH = "HKG_Official_V2/config_v2.json"
local memoryConfigStore = nil
local invisWanted = false

local autoLoadToggle, saveConfigBtn, loadConfigBtn, resetConfigBtn
local scaleSlider, themeDropdown, languageDropdown
local attackToggle, wallComboToggle, targetModeDropdown, lockListDropdown, attachModeDropdown
local distanceSlider, heightSlider, orbitSpeedSlider
local kingsTechBtn, kingsTechKeyBtn, suppaTechBtn, instantLethalBtn, instantLethalCard, instantTwistedBtn, instantTwistedCard
local antiVoidToggle, hideVoidToggle, invisibleToggle, walkspeedToggle, walkspeedSlider, fixLagToggle

local function collectVisibleFloats()
	local list = {}
	for key, entry in pairs(floatRegistry) do
		if entry.shown then
			table.insert(list, key)
		end
	end
	return list
end

local function collectFloatPositions()
	local map = {}
	for key, entry in pairs(floatRegistry) do
		if entry.frame then
			map[key] = {
				x = math.floor(entry.frame.Position.X.Offset),
				y = math.floor(entry.frame.Position.Y.Offset),
			}
		end
	end
	return map
end

local function buildConfigPayload()
	local lockedIds = {}
	for plr, isOn in pairs(combatConfig.selected) do
		if isOn and typeof(plr) == "Instance" and plr:IsA("Player") then
			table.insert(lockedIds, plr.UserId)
		end
	end
	for _, uid in ipairs(combatConfig.selectedUserIds) do
		if not table.find(lockedIds, uid) then
			table.insert(lockedIds, uid)
		end
	end

	return {
		combat = {
			enabled = combatConfig.enabled,
			hideVoid = combatConfig.hideVoid,
			autoNextTarget = combatConfig.autoNextTarget,
			wallComboAnywhere = combatConfig.wallComboAnywhere,
			distance = combatConfig.distance,
			height = combatConfig.height,
			antiVoid = combatConfig.antiVoid,
			mode = combatConfig.mode,
			targetMode = combatConfig.targetMode,
			selectedUserIds = lockedIds,
			orbitSpeed = combatConfig.orbitSpeed,
		},
		walkspeed = {
			enabled = walkspeedConfig.enabled,
			speed = walkspeedConfig.speed,
		},
		fixLag = {
			enabled = fixLagConfig.enabled,
		},
		invisibleWanted = invisWanted,
		visibleFloats = collectVisibleFloats(),
		floatPositions = collectFloatPositions(),
		ui = {
			language = uiSettings.language,
			theme = uiSettings.theme,
			scalePercent = uiSettings.scalePercent,
			autoLoadConfig = uiSettings.autoLoadConfig,
		}
	}
end

local function writeSavedConfig(payload)
	local encoded = HttpService:JSONEncode(payload)
	memoryConfigStore = encoded
	if type(writefile) == "function" then
		pcall(function()
			if type(makefolder) == "function" and type(isfolder) == "function" then
				if not isfolder("HKG_Official_V2") then
					makefolder("HKG_Official_V2")
				end
			end
			writefile(CONFIG_FILE_PATH, encoded)
		end)
	end
end

local function readSavedConfig()
	local raw = nil
	if type(isfile) == "function" and type(readfile) == "function" then
		pcall(function()
			if isfile(CONFIG_FILE_PATH) then
				raw = readfile(CONFIG_FILE_PATH)
			end
		end)
	end
	if (not raw or raw == "") and memoryConfigStore then
		raw = memoryConfigStore
	end
	if not raw or raw == "" then
		return nil
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	return ok and type(decoded) == "table" and decoded or nil
end

local function syncLockedPlayersFromIds()
	table.clear(combatConfig.selected)
	local idSet = {}
	for _, uid in ipairs(combatConfig.selectedUserIds) do
		idSet[tonumber(uid)] = true
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and idSet[plr.UserId] then
			combatConfig.selected[plr] = true
		end
	end
end

local deepY = -4000.2
local deepCFrame = CFrame.new(9, deepY, 9)
local surfaceVoidCFrame = CFrame.new(100, -506.8, 90)

local currentTargetPlayer = nil
local hideVoidRestoreCFrameValue = nil
local lastSafeCFramePos = nil
local lastTeleportTime = 0
local isRetryActive = false
local spawnLocationCache = {}
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true

local wallComboActive = false

local function getCharRoot(char)
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function getCharHum(char)
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function triggerWallDesync(character, duration)
	if not combatConfig.wallComboAnywhere or wallComboActive or not character then return end
	if not getCharRoot(character) then return end

	wallComboActive = true
	local start = tick()
	local maxTime = duration or 0.6
	repeat
		local r = getCharRoot(character)
		if r then
			envTable.hkgwalldesync = {
				CFrame = r.CFrame * CFrame.new(0, -0.5, 0) * CFrame.Angles(math.rad(-90), 0, 0)
			}
		end
		task.wait()
	until tick() >= start + maxTime or not combatConfig.wallComboAnywhere
	envTable.hkgwalldesync = nil
	wallComboActive = false
end

RunService.Heartbeat:Connect(function()
	local char = LocalPlayer.Character
	local root = getCharRoot(char)
	local hum = getCharHum(char)

	if char and root and hum and hum.Health > 0 and envTable.hkgwalldesync then
		local originalCF = root.CFrame
		local originalVel = root.AssemblyLinearVelocity
		local desyncCF = envTable.hkgwalldesync.CFrame

		if desyncCF then
			root.CFrame = desyncCF
			RunService.RenderStepped:Wait()
			root.CFrame = originalCF
			root.AssemblyLinearVelocity = originalVel
		end
	end
end)

local function hookWallComboCharacter(character)
	if not character then return end

	character.AttributeChanged:Connect(function(attribute)
		if not combatConfig.wallComboAnywhere or wallComboActive then return end
		if attribute == "Combo" and character:GetAttribute("Combo") == 5 then
			task.spawn(triggerWallDesync, character, 0.6)
		end
	end)

	character.DescendantAdded:Connect(function(desc)
		if not combatConfig.wallComboAnywhere then return end
		if desc:IsA("ObjectValue") and desc.Name:lower() == "wallcombo" then
			task.spawn(triggerWallDesync, character, desc:GetAttribute("DeleteMe") or 0.6)
		end
	end)
end

if LocalPlayer.Character then
	hookWallComboCharacter(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(newChar)
	envTable.hkgwalldesync = nil
	wallComboActive = false
	hookWallComboCharacter(newChar)
end)

local baseSpeedByHum = setmetatable({}, { __mode = "k" })
local walkspeedHumConn = nil

local function captureBaseWalkspeed(hum)
	if not hum then return end
	if not baseSpeedByHum[hum] then
		local sp = hum.WalkSpeed
		if type(sp) == "number" and sp > 0 then
			baseSpeedByHum[hum] = sp
		else
			baseSpeedByHum[hum] = 16
		end
	end
end

local function applyWalkspeedNow()
	local hum = getCharHum(LocalPlayer.Character)
	if not hum or hum.Health <= 0 then return end
	captureBaseWalkspeed(hum)

	if walkspeedConfig.enabled then
		local targetSpeed = math.clamp(tonumber(walkspeedConfig.speed) or 16, 0, 300)
		if hum.WalkSpeed ~= targetSpeed then
			hum.WalkSpeed = targetSpeed
		end
	end
end

local function restoreOriginalWalkspeed()
	local hum = getCharHum(LocalPlayer.Character)
	if not hum then return end
	local orig = baseSpeedByHum[hum]
	if type(orig) ~= "number" or orig <= 0 then
		orig = 16
	end
	pcall(function()
		hum.PlatformStand = false
		hum.WalkSpeed = orig
	end)
end

local function setWalkspeedEnabled(on)
	walkspeedConfig.enabled = (on == true)
	if walkspeedConfig.enabled then
		applyWalkspeedNow()
	else
		restoreOriginalWalkspeed()
	end
	refreshAllFloatingButtons()
end

local function bindWalkspeedCharacter(char)
	if walkspeedHumConn then
		walkspeedHumConn:Disconnect()
		walkspeedHumConn = nil
	end
	if not char then return end
	local hum = char:WaitForChild("Humanoid", 8)
	if not hum then return end
	captureBaseWalkspeed(hum)
	if walkspeedConfig.enabled then
		applyWalkspeedNow()
	end
	walkspeedHumConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if not hum.Parent or hum.Health <= 0 then return end
		if walkspeedConfig.enabled then
			local targetSpeed = math.clamp(tonumber(walkspeedConfig.speed) or 16, 0, 300)
			if hum.WalkSpeed ~= targetSpeed then
				hum.WalkSpeed = targetSpeed
			end
		elseif not baseSpeedByHum[hum] and hum.WalkSpeed > 0 then
			baseSpeedByHum[hum] = hum.WalkSpeed
		end
	end)
end

if LocalPlayer.Character then
	task.spawn(bindWalkspeedCharacter, LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(0.05)
	task.spawn(bindWalkspeedCharacter, char)
end)

RunService.Heartbeat:Connect(function()
	if walkspeedConfig.enabled then
		applyWalkspeedNow()
	end
end)
RunService.Stepped:Connect(function()
	if walkspeedConfig.enabled then
		applyWalkspeedNow()
	end
end)

local fixLagConn = nil
local fixLagRunningBatch = false
local savedLighting = nil

local TREE_KEYWORDS = {
	"tree", "leaf", "leaves", "bush", "foliage", "grass",
	"plant", "branch", "bark", "canopy", "vine", "shrub", "cay", "la"
}

local DEBRIS_KEYWORDS = {
	"debris", "rubble", "crater", "rock", "boulder",
	"shard", "explosion", "blast", "smoke", "dust", "vfx", "effect", "fx"
}

local function hasKeyword(nameLower, list)
	for _, kw in ipairs(list) do
		if nameLower:find(kw, 1, true) then
			return true
		end
	end
	return false
end

local function isInsideAnyCharacter(inst)
	local p = inst
	while p and p ~= workspace do
		if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then
			return true
		end
		p = p.Parent
	end
	return false
end

local function applyMildGraphics(on)
	if on then
		if not savedLighting then
			savedLighting = {
				GlobalShadows = Lighting.GlobalShadows,
				EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
				EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
				FogEnd = Lighting.FogEnd,
			}
		end
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.EnvironmentDiffuseScale = 0.25
			Lighting.EnvironmentSpecularScale = 0.25
			Lighting.FogEnd = 100000
		end)
		pcall(function()
			for _, eff in ipairs(Lighting:GetChildren()) do
				if eff:IsA("BlurEffect") or eff:IsA("SunRaysEffect") or eff:IsA("DepthOfFieldEffect") or eff:IsA("BloomEffect") then
					eff.Enabled = false
				end
			end
		end)
		pcall(function()
			local terrain = workspace:FindFirstChildOfClass("Terrain")
			if terrain then
				terrain.WaterWaveSize = 0
				terrain.WaterWaveSpeed = 0
				terrain.WaterReflectance = 0
				terrain.WaterTransparency = 0.5
			end
		end)
	else
		if savedLighting then
			pcall(function()
				Lighting.GlobalShadows = savedLighting.GlobalShadows
				Lighting.EnvironmentDiffuseScale = savedLighting.EnvironmentDiffuseScale
				Lighting.EnvironmentSpecularScale = savedLighting.EnvironmentSpecularScale
				Lighting.FogEnd = savedLighting.FogEnd
			end)
		end
	end
end

local function optimizeObjectForLag(obj)
	if not obj or not obj.Parent then return end
	if isInsideAnyCharacter(obj) then return end

	if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
		or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
		pcall(function()
			obj.Enabled = false
			if obj:IsA("ParticleEmitter") then
				obj.Rate = 0
				obj:Clear()
			end
		end)
		return
	end

	if obj:IsA("Explosion") then
		pcall(function()
			obj.Visible = false
			obj.BlastPressure = 0
			obj:Destroy()
		end)
		return
	end

	if obj:IsA("Decal") or obj:IsA("Texture") then
		local n = obj.Name:lower()
		if hasKeyword(n, DEBRIS_KEYWORDS) or hasKeyword(n, TREE_KEYWORDS) then
			pcall(function() obj.Transparency = 1 end)
		end
		return
	end

	if obj:IsA("BasePart") then
		local n = obj.Name:lower()
		local parentName = obj.Parent and obj.Parent.Name:lower() or ""

		if hasKeyword(n, TREE_KEYWORDS) or hasKeyword(parentName, TREE_KEYWORDS) then
			pcall(function()
				obj.Transparency = 1
				obj.CanCollide = false
				obj.CastShadow = false
			end)
			return
		end

		if hasKeyword(n, DEBRIS_KEYWORDS) or hasKeyword(parentName, DEBRIS_KEYWORDS) then
			local parentObj = obj.Parent
			if parentObj and (parentObj.Name == "Thrown" or parentObj.Name == "Debris" or parentObj.Name == "Effects" or parentObj.Name == "VFX") then
				pcall(function() obj:Destroy() end)
				return
			end
			pcall(function()
				obj.CastShadow = false
				obj.Material = Enum.Material.Plastic
			end)
			return
		end

		pcall(function()
			obj.CastShadow = false
			if obj.Material == Enum.Material.Glass or obj.Material == Enum.Material.ForceField or obj.Material == Enum.Material.Neon then
				obj.Material = Enum.Material.SmoothPlastic
			end
		end)
	end
end

local function setFixLagState(on)
	fixLagConfig.enabled = (on == true)

	if fixLagConn then
		fixLagConn:Disconnect()
		fixLagConn = nil
	end

	applyMildGraphics(fixLagConfig.enabled)

	if not fixLagConfig.enabled then
		refreshAllFloatingButtons()
		return
	end

	if not fixLagRunningBatch then
		fixLagRunningBatch = true
		task.spawn(function()
			local all = workspace:GetDescendants()
			for i = 1, #all do
				if not fixLagConfig.enabled then break end
				optimizeObjectForLag(all[i])
				if i % 120 == 0 then
					task.wait()
				end
			end
			fixLagRunningBatch = false
		end)
	end

	fixLagConn = workspace.DescendantAdded:Connect(function(desc)
		if not fixLagConfig.enabled then return end
		optimizeObjectForLag(desc)
	end)

	refreshAllFloatingButtons()
end

local fallenLockConnection = nil
local NAN_HEIGHT = tonumber("nan") or (math.huge - math.huge)
local function setFallenLockState(on)
	if fallenLockConnection then
		fallenLockConnection:Disconnect()
		fallenLockConnection = nil
	end
	if on then
		pcall(function() workspace.FallenPartsDestroyHeight = NAN_HEIGHT end)
		fallenLockConnection = workspace:GetPropertyChangedSignal("FallenPartsDestroyHeight"):Connect(function()
			local h = workspace.FallenPartsDestroyHeight
			if h == h then
				pcall(function() workspace.FallenPartsDestroyHeight = NAN_HEIGHT end)
			end
		end)
	else
		pcall(function() workspace.FallenPartsDestroyHeight = -500 end)
	end
end
setFallenLockState(combatConfig.antiVoid)

local virtualFloorPart = workspace:FindFirstChild("HKG_AntiVoidFloor")
if not virtualFloorPart then
	virtualFloorPart = Instance.new("Part")
	virtualFloorPart.Name = "HKG_AntiVoidFloor"
	virtualFloorPart.Size = Vector3.new(2048, 2, 2048)
	virtualFloorPart.Anchored = true
	virtualFloorPart.CanCollide = true
	virtualFloorPart.Transparency = 1
	virtualFloorPart.Parent = workspace
end

local function isValidSpawnLocation(obj)
	return obj and obj:IsA("SpawnLocation") and obj.CanCollide and obj.Transparency < 1
end
for _, v in ipairs(workspace:GetDescendants()) do
	if isValidSpawnLocation(v) then
		table.insert(spawnLocationCache, v)
	end
end
workspace.DescendantAdded:Connect(function(v)
	if isValidSpawnLocation(v) then
		table.insert(spawnLocationCache, v)
	end
end)

local lastHPByHum = setmetatable({}, { __mode = "k" })
local function bindAntiVoidCharacter(char)
	if not char then return end
	local hum = char:WaitForChild("Humanoid", 8)
	local hrp = char:WaitForChild("HumanoidRootPart", 8)
	if not hum or not hrp then return end

	lastHPByHum[hum] = hum.Health

	local hpConn
	hpConn = hum:GetPropertyChangedSignal("Health"):Connect(function()
		if not hum.Parent or not hrp.Parent then
			if hpConn then hpConn:Disconnect() end
			return
		end
		if combatConfig.antiVoid and hum.Health <= 0 and (lastHPByHum[hum] or 0) > 0 and hrp.Position.Y <= 0 then
			hum.Health = lastHPByHum[hum]
		elseif hum.Health > 0 then
			lastHPByHum[hum] = hum.Health
		end
	end)
end

if LocalPlayer.Character then
	task.spawn(bindAntiVoidCharacter, LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(function(char)
	hideVoidRestoreCFrameValue = nil
	task.wait(0.05)
	task.spawn(bindAntiVoidCharacter, char)
end)

RunService.RenderStepped:Connect(function()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	if combatConfig.antiVoid and hrp.Position.Y < -50 then
		virtualFloorPart.Position = Vector3.new(hrp.Position.X, hrp.Position.Y - 12, hrp.Position.Z)
	else
		virtualFloorPart.Position = Vector3.new(0, -50000, 0)
	end

	if hum.Health > 0 then
		lastHPByHum[hum] = hum.Health
	end
end)

local function isPlayerAlive(player)
	if not player or player == LocalPlayer then return false end
	local ok, res = pcall(function()
		if not player.Parent then return false end
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		return hum and hrp and hum.Health > 0 and hum:GetState() ~= Enum.HumanoidStateType.Dead
	end)
	return ok and res
end

local function getLockedLivingPlayers()
	local list = {}
	for plr, on in pairs(combatConfig.selected) do
		if on and typeof(plr) == "Instance" and plr:IsA("Player") and plr.Parent and isPlayerAlive(plr) then
			table.insert(list, plr)
		end
	end
	return list
end

local function getAllLivingPlayers()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if isPlayerAlive(p) then
			table.insert(list, p)
		end
	end
	return list
end

local function getNearestPlayer(list)
	if not list or #list == 0 then return nil end
	local myChar = LocalPlayer.Character
	local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myHRP then return list[1] end

	local best, bestDist = nil, math.huge
	for _, p in ipairs(list) do
		local tHRP = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if tHRP then
			local d = (tHRP.Position - myHRP.Position).Magnitude
			if d < bestDist then
				bestDist = d
				best = p
			end
		end
	end
	return best or list[1]
end

local function isCurrentTargetValid()
	if not currentTargetPlayer then return false end
	local ok, valid = pcall(function()
		if not currentTargetPlayer.Parent or not isPlayerAlive(currentTargetPlayer) then return false end
		local char = currentTargetPlayer.Character
		if not char or not char.Parent or not char:FindFirstChild("HumanoidRootPart") then return false end
		if combatConfig.targetMode == "lock" then
			return combatConfig.selected[currentTargetPlayer] == true
		end
		return true
	end)
	return ok and valid
end

local function acquireNewTarget(force)
	if not force and isCurrentTargetValid() then return currentTargetPlayer end

	local candidates
	if combatConfig.targetMode == "lock" then
		candidates = getLockedLivingPlayers()
		if #candidates == 0 then
			currentTargetPlayer = nil
			return nil
		end
	else
		candidates = getAllLivingPlayers()
	end

	if #candidates == 0 then
		currentTargetPlayer = nil
		return nil
	end

	if #candidates == 1 then
		currentTargetPlayer = candidates[1]
		return currentTargetPlayer
	end

	if combatConfig.targetMode == "nearest" then
		currentTargetPlayer = getNearestPlayer(candidates)
		return currentTargetPlayer
	end

	local prev = currentTargetPlayer
	local pick, tries = nil, 0
	repeat
		pick = candidates[math.random(1, #candidates)]
		tries += 1
	until pick ~= prev or tries > 20
	currentTargetPlayer = pick
	return currentTargetPlayer
end

task.spawn(function()
	while task.wait(0.12) do
		if combatConfig.enabled and combatConfig.autoNextTarget and not isCurrentTargetValid() then
			acquireNewTarget(true)
		end
	end
end)

local function computeCombatPosAndLook(tP)
	local dist = combatConfig.distance or 5
	local h = combatConfig.height or 1.5
	local mode = combatConfig.mode or "behind"
	local basePos = tP.Position

	if mode == "orbit" then
		local center = basePos
		local t = tick() * (combatConfig.orbitSpeed or 5)
		local pos = center + Vector3.new(math.cos(t) * dist, h, math.sin(t) * dist)
		return pos, center
	elseif mode == "down" then
		local pos = basePos - Vector3.new(0, dist + 0.5, 0)
		return pos, basePos
	else
		local look = tP.CFrame.LookVector
		local pos = basePos - (look * dist) + Vector3.new(0, h, 0)
		return pos, basePos
	end
end

local function applyPosition()
	local character = LocalPlayer.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then return end

	if combatConfig.antiVoid then
		local now = tick()
		raycastParams.FilterDescendantsInstances = {character}
		local pos = root.Position
		local vel = root.AssemblyLinearVelocity
		local velY = vel.Y
		local absX, absZ = math.abs(pos.X), math.abs(pos.Z)
		local state = humanoid:GetState()

		if (state == Enum.HumanoidStateType.Running or state == Enum.HumanoidStateType.Landed)
			and math.abs(velY) < 10 and absX < 8000 and absZ < 8000 and pos.Y > -85 then
			local groundCheck = workspace:Raycast(pos, Vector3.new(0, -15, 0), raycastParams)
			if groundCheck and groundCheck.Instance and groundCheck.Instance.CanCollide and groundCheck.Instance.AssemblyLinearVelocity.Magnitude < 50 then
				lastSafeCFramePos = root.CFrame
			end
		end

		local isFallingDeep = pos.Y < -85
		local isFlinging = velY < -400 and pos.Y < 150
		local isOutOfBounds = absX > 9500 or absZ > 9500
		if (isFallingDeep or isFlinging or isOutOfBounds) and not combatConfig.hideVoid and (now - lastTeleportTime) > 0.4 then
			local longRay = workspace:Raycast(pos, Vector3.new(0, -2000, 0), raycastParams)
			local isRealVoid = true
			if longRay and longRay.Instance and longRay.Instance.CanCollide then
				local pName = longRay.Instance.Name:lower()
				local parentName = longRay.Instance.Parent and longRay.Instance.Parent.Name:lower() or ""
				if not (pName:find("kill") or parentName:find("kill")) then isRealVoid = false end
			end
			if (pos - surfaceVoidCFrame.Position).Magnitude < 60 then isRealVoid = true end
			if isRealVoid then
				lastTeleportTime = now
				for _, obj in ipairs(character:GetDescendants()) do
					if obj:IsA("Constraint") then obj.Enabled = false end
				end
				root.AssemblyLinearVelocity = Vector3.new(vel.X, math.max(velY, -50), vel.Z)
				local targetCF, minDist = nil, math.huge
				for _, spawn in ipairs(spawnLocationCache) do
					local d = (pos - spawn.Position).Magnitude
					if d < minDist then minDist = d; targetCF = spawn.CFrame + Vector3.new(0, 5, 0) end
				end
				if lastSafeCFramePos and lastSafeCFramePos.Position.Y < -85 then lastSafeCFramePos = nil end
				targetCF = targetCF or lastSafeCFramePos or CFrame.new(0, 100, 0)
				local function performTeleport()
					root.CFrame = targetCF
					root.AssemblyLinearVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero
				end
				performTeleport()
				RunService.Heartbeat:Once(function()
					task.wait(0.05)
					if (root.Position - targetCF.Position).Magnitude > 25 and not isRetryActive then
						isRetryActive = true
						performTeleport()
						task.delay(0.5, function() isRetryActive = false end)
					end
				end)
			end
		end
	end

	if combatConfig.hideVoid then
		if combatConfig.enabled and isCurrentTargetValid() then
			local tp = currentTargetPlayer.Character.HumanoidRootPart.Position
			root.CFrame = CFrame.lookAt(Vector3.new(tp.X, deepY, tp.Z), Vector3.new(tp.X, tp.Y, tp.Z))
		else
			root.CFrame = deepCFrame
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		return
	end

	if not combatConfig.enabled or not isCurrentTargetValid() then return end

	local tP = currentTargetPlayer.Character.HumanoidRootPart
	local finalPos, lookAtPos = computeCombatPosAndLook(tP)

	root.CFrame = CFrame.lookAt(finalPos, lookAtPos)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end
RunService.Heartbeat:Connect(applyPosition)

local setter = (type(sethiddenproperty) == "function" and sethiddenproperty)
	or (type(set_hidden_property) == "function" and set_hidden_property)
	or (type(set_hidden_prop) == "function" and set_hidden_prop)
	or (type(_sethiddenproperty2) == "function" and _sethiddenproperty2) or nil
local hasInstanceHandle = (type(InstanceHandle) == "table" and type(InstanceHandle.new) == "function")
local hasSimRadius = (type(setsimulationradius) == "function")

local function setPhysRep(root, target)
	if not root or not setter then return end
	local ref = target
	if target and hasInstanceHandle then
		local ok, h = pcall(InstanceHandle.new, target)
		if ok and h then ref = h end
	end
	pcall(setter, root, "NetworkOwner", LocalPlayer)
	pcall(setter, root, "NetworkOwnershipRule", Enum.NetworkOwnership.Manual)
	pcall(setter, root, "PhysicsRepRootRef", ref)
	pcall(setter, root, "PhysicsRepRootPart", target)
	pcall(setter, root, "NetworkIsSleeping", false)
end

local AC = {
	Enabled = false,
	Offset = CFrame.new(0, 1.5, 5),
	TargetHRP = nil,
	MyHRP = nil,
	MyHum = nil,
	CharConn = nil,
	TargetPlayer = nil,
}

local function bindAttachChar(char)
	AC.MyHRP = char:WaitForChild("HumanoidRootPart", 5)
	AC.MyHum = char:WaitForChild("Humanoid", 5)
	if AC.MyHRP then setPhysRep(AC.MyHRP, nil) end
end
if LocalPlayer.Character then bindAttachChar(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(bindAttachChar)

local function attachTo(plr)
	if not plr or plr == LocalPlayer then return end
	if AC.TargetPlayer == plr and AC.Enabled then return end
	if AC.CharConn then AC.CharConn:Disconnect(); AC.CharConn = nil end

	AC.TargetPlayer = plr
	AC.Enabled = true
	AC.TargetHRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") or nil
	AC.CharConn = plr.CharacterAdded:Connect(function(c)
		task.wait(0.2)
		AC.TargetHRP = c:FindFirstChild("HumanoidRootPart")
	end)

	if hasSimRadius then pcall(function() setsimulationradius(100000, 100000) end) end
	if setter then
		pcall(setter, LocalPlayer, "MaximumSimulationRadius", 100000)
		pcall(setter, LocalPlayer, "SimulationRadius", 100000)
	end
end

local function detach()
	if not AC.Enabled then return end
	AC.Enabled = false
	AC.TargetHRP = nil
	AC.TargetPlayer = nil
	if AC.CharConn then AC.CharConn:Disconnect(); AC.CharConn = nil end
	if AC.MyHRP then
		setPhysRep(AC.MyHRP, nil)
		AC.MyHRP.CanCollide = true
		if AC.MyHum then
			AC.MyHum.PlatformStand = false
			pcall(function() AC.MyHum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		end
	end
	if walkspeedConfig.enabled then
		applyWalkspeedNow()
	else
		restoreOriginalWalkspeed()
	end
end

local function attachLoop()
	if not AC.MyHRP or not AC.MyHRP.Parent then return end
	if not AC.Enabled then return end
	if not combatConfig.enabled or combatConfig.hideVoid then return end

	if not AC.TargetHRP or not AC.TargetHRP.Parent then
		if AC.TargetPlayer and AC.TargetPlayer.Character then
			AC.TargetHRP = AC.TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
		end
		if not AC.TargetHRP then return end
	end

	if AC.MyHum then AC.MyHum.PlatformStand = true end
	AC.MyHRP.CanCollide = false

	setPhysRep(AC.MyHRP, AC.TargetHRP)

	local finalPos, lookAtPos = computeCombatPosAndLook(AC.TargetHRP)
	AC.MyHRP.AssemblyLinearVelocity = Vector3.zero
	AC.MyHRP.AssemblyAngularVelocity = Vector3.zero
	AC.MyHRP.CFrame = CFrame.lookAt(finalPos, lookAtPos)
end

RunService.PreSimulation:Connect(attachLoop)
RunService.RenderStepped:Connect(attachLoop)
RunService.Heartbeat:Connect(attachLoop)

task.spawn(function()
	local lastTarget = nil
	while task.wait(0.15) do
		local sEnabled = combatConfig.enabled == true
		local sTarget = isCurrentTargetValid() and currentTargetPlayer or nil
		local suppressed = (not sEnabled) or combatConfig.hideVoid

		AC.Offset = CFrame.new(0, combatConfig.height or 1.5, combatConfig.distance or 5)

		if sEnabled and sTarget and not suppressed then
			if sTarget ~= lastTarget or not AC.Enabled then
				lastTarget = sTarget
				attachTo(sTarget)
			end
		else
			if AC.Enabled then detach() end
			if not sEnabled then lastTarget = nil end
		end
	end
end)

local isProcessingInvis = false
local invisAnimTrack = nil
local lastInvisHumanoid = nil
local invisConnections = {}
local isInvisible = false
local invisTransparency = 0.5

local function applyTransparencyToPart(part)
	if not part:IsA("BasePart") then return end
	if part.Name == "HumanoidRootPart" or part.Transparency == 1 or part.Name:lower():find("hitbox") then return end
	part.LocalTransparencyModifier = invisTransparency
	local conn = part:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
		if not isInvisible then return end
		if part.LocalTransparencyModifier ~= invisTransparency then
			part.LocalTransparencyModifier = invisTransparency
		end
	end)
	table.insert(invisConnections, conn)
end

local function setupInvisibleForCharacter(char)
	for _, desc in ipairs(char:GetDescendants()) do
		applyTransparencyToPart(desc)
	end
	local conn = char.DescendantAdded:Connect(function(desc)
		if isInvisible then applyTransparencyToPart(desc) end
	end)
	table.insert(invisConnections, conn)
end

local function disableInvisible()
	if not isInvisible then return end
	isInvisible = false
	isProcessingInvis = false
	if invisAnimTrack then
		pcall(function()
			if invisAnimTrack.IsPlaying then invisAnimTrack:Stop() end
			invisAnimTrack:Destroy()
		end)
		invisAnimTrack = nil
	end
	lastInvisHumanoid = nil
	for _, conn in ipairs(invisConnections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(invisConnections)
	local char = LocalPlayer.Character
	if char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.LocalTransparencyModifier = 0
			end
		end
	end
end

local function enableInvisible()
	if isInvisible then return end
	local char = LocalPlayer.Character
	if not char then return end
	isInvisible = true
	isProcessingInvis = false
	setupInvisibleForCharacter(char)
end

LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(0.1)
	if invisWanted then
		isInvisible = true
		setupInvisibleForCharacter(char)
	end
end)

RunService.Heartbeat:Connect(function()
	if isProcessingInvis then return end
	isProcessingInvis = true

	local character = LocalPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local hrp = character and character:FindFirstChild("HumanoidRootPart")

	if not character or not hum or not hrp then
		isProcessingInvis = false
		return
	end

	if hum.Health <= 0 then
		if isInvisible then task.spawn(disableInvisible) end
		isProcessingInvis = false
		return
	end

	local currentAnim = nil
	if isInvisible then
		if lastInvisHumanoid ~= hum then
			if invisAnimTrack then
				pcall(function()
					if invisAnimTrack.IsPlaying then invisAnimTrack:Stop() end
					invisAnimTrack:Destroy()
				end)
				invisAnimTrack = nil
			end
			lastInvisHumanoid = hum
		end

		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			if not invisAnimTrack or invisAnimTrack.Parent == nil then
				local anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://71181015443030"
				invisAnimTrack = animator:LoadAnimation(anim)
				invisAnimTrack.Priority = Enum.AnimationPriority.Action4
				invisAnimTrack:Play()
				invisAnimTrack:AdjustSpeed(0)
				invisAnimTrack:AdjustWeight(2e9)
			end
			currentAnim = invisAnimTrack
			currentAnim.TimePosition = 13.45
		end
	end

	RunService.RenderStepped:Wait()

	if currentAnim and currentAnim.IsPlaying then
		pcall(function() currentAnim:Stop() end)
	end

	isProcessingInvis = false
end)

local function setHideVoidState(on)
	combatConfig.hideVoid = (on == true)
	local char = LocalPlayer.Character
	local rootPart = char and char:FindFirstChild("HumanoidRootPart")
	if combatConfig.hideVoid then
		if rootPart then
			hideVoidRestoreCFrameValue = rootPart.CFrame
			rootPart.CFrame = deepCFrame
			rootPart.AssemblyLinearVelocity = Vector3.zero
			rootPart.AssemblyAngularVelocity = Vector3.zero
		end
	else
		if not rootPart then return end
		local restore = hideVoidRestoreCFrameValue
		hideVoidRestoreCFrameValue = nil
		if restore then
			rootPart.CFrame = restore
		elseif combatConfig.enabled and isCurrentTargetValid() then
			local targetRoot = currentTargetPlayer.Character:FindFirstChild("HumanoidRootPart")
			if targetRoot then
				local finalPos, lookAtPos = computeCombatPosAndLook(targetRoot)
				rootPart.CFrame = CFrame.lookAt(finalPos, lookAtPos)
			end
		elseif rootPart.Position.Y < -100 then
			rootPart.CFrame = CFrame.new(rootPart.Position.X, 5, rootPart.Position.Z)
		end
		rootPart.AssemblyLinearVelocity = Vector3.zero
		rootPart.AssemblyAngularVelocity = Vector3.zero
	end
	refreshAllFloatingButtons()
end

local function executeKingsTech()
	local ok, err = pcall(function()
		loadstring(httpGet("https://raw.githubusercontent.com/JairoShiLaBu/K1NGTechLatestVersion/refs/heads/main/Obfuscated.lua"))()
	end)
	if not ok then
		warn("[HKG] " .. tostring(err))
		notify(L("kingsTechTitle"), L("kingsTechErr"))
		return false
	end
	return true
end

local function executeSuppaTech()
	local ok, err = pcall(function()
		loadstring(httpGet("https://raw.githubusercontent.com/alanbeikers9/scripts-ofuzado-actualizado/refs/heads/main/tech%20supa.lua"))()
	end)
	if not ok then
		warn("[HKG] " .. tostring(err))
		notify(L("suppaTechTitle"), L("suppaTechErr"))
		return false
	end
	return true
end

local instantLethalUsed = false

local function executeInstantLethal()
	local ok, err = pcall(function()
		loadstring(httpGet("https://raw.githubusercontent.com/Cyborg883/InstantLethalRevamp/refs/heads/main/Protected_6977817281150270.lua"))()
	end)
	if not ok then
		warn("[HKG] " .. tostring(err))
		notify(L("instantLethalTitle"), L("instantLethalErr"))
		return false
	end
	return true
end

local instantTwistedRunning = false

local function executeInstantTwisted()
	if instantTwistedRunning then return false end
	instantTwistedRunning = true
	local ok, err = pcall(function()
		local parts = {
			"aHR0cHM6Ly9yYXcuZ2l0aHVidXNlcmNvbnRlbnQuY29tL2xldHVh",
			"bmtpZXQwOTgxMjM0NS1jbXlrL1Rlc3RraWJhL3JlZnMvaGVhZHMv",
			"bWFpbi9lZGZhMzg1ZWY1YzQ3ZDNhLmx1YQ=="
		}
		local encoded = table.concat(parts)
		local b='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
		local function d(data)
			data = data:gsub('[^'..b..'=]', '')
			return (data:gsub('.', function(x)
				if x=='=' then return '' end
				local r,f='',(b:find(x)-1)
				for i=6,1,-1 do
					r=r..(f%2^i - f%2^(i-1) > 0 and '1' or '0')
				end
				return r
			end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
				if #x~=8 then return '' end
				local c=0
				for i=1,8 do
					c=c+(x:sub(i,i)=='1' and 2^(8-i) or 0)
				end
				return string.char(c)
			end))
		end
		loadstring(httpGet(d(encoded)))()
	end)
	task.delay(1, function()
		instantTwistedRunning = false
	end)
	if not ok then
		warn("[HKG] " .. tostring(err))
		notify(L("instantTwistedTitle"), L("instantTwistedErr"))
		return false
	end
	return true
end

local ichoTickBtn, ichoCard
local gokuTickBtn, gokuCard
local nekoSukunaTickBtn, nekoSukunaCard
local sansTickBtn, sansCard

local function executeIchoMoveset()
	local ok, err = pcall(function()
		loadstring(httpGet("https://raw.githubusercontent.com/sparksnaps/Ichigo-Moveset-TSB-W.I.P/refs/heads/main/Lua"))()
	end)
	if not ok then
		warn("[HKG] " .. tostring(err))
		notify(L("ichoTitle"), L("ichoRunErr"))
		return false
	end
	return true
end

local function executeGokuMoveset()
	local ok, err = pcall(function()
		loadstring(httpGet("https://raw.githubusercontent.com/NetlessScripter/THE-Script/refs/heads/main/Goku%20Finalized"))()
	end)
	if not ok then
		warn("[HKG] " .. tostring(err))
		notify(L("gokuTitle"), L("gokuRunErr"))
		return false
	end
	return true
end

local function executeNekoSukunaMoveset()
	local ok, err = pcall(function()
		loadstring(httpGet("https://raw.githubusercontent.com/sparksnaps/Fem-Sukuna/refs/heads/main/Lua"))()
	end)
	if not ok then
		warn("[HKG] " .. tostring(err))
		notify(L("nekoSukunaTitle"), L("nekoSukunaRunErr"))
		return false
	end
	return true
end

local function executeSansMoveset()
	local ok, err = pcall(function()
		loadstring(httpGet("https://pastefy.app/EU9b4abX/raw"))()
	end)
	if not ok then
		warn("[HKG] " .. tostring(err))
		notify(L("sansTitle"), L("sansRunErr"))
		return false
	end
	return true
end

local function refreshInstantLethalUI()
	if instantLethalCard and instantLethalCard.Set then
		pcall(function()
			instantLethalCard:Set({
				Title = L("instantLethalTitle"),
				Desc = L("instantLethalDesc"),
			})
		end)
	end
	if instantLethalBtn then
		local btnText = instantLethalUsed and L("instantLethalUsedLabel") or L("instantLethalUseLabel")
		pcall(function()
			if instantLethalBtn.SetTitle then instantLethalBtn:SetTitle(btnText) end
			if instantLethalBtn.Set then instantLethalBtn:Set({ Title = btnText }) end
		end)
	end
end

local function refreshInstantTwistedUI()
	if instantTwistedCard and instantTwistedCard.Set then
		pcall(function()
			instantTwistedCard:Set({
				Title = L("instantTwistedTitle"),
				Desc = L("instantTwistedDesc"),
			})
		end)
	end
	if instantTwistedBtn then
		local btnText = L("instantTwistedUseLabel")
		pcall(function()
			if instantTwistedBtn.SetTitle then instantTwistedBtn:SetTitle(btnText) end
			if instantTwistedBtn.Set then instantTwistedBtn:Set({ Title = btnText }) end
		end)
	end
end

local function refreshIchoUI()
	if ichoCard and ichoCard.Set then
		pcall(function()
			ichoCard:Set({
				Title = L("ichoTitle"),
				Desc = L("ichoDesc"),
			})
		end)
	end
	if ichoTickBtn then
		local btnText = L("ichoUseLabel")
		pcall(function()
			if ichoTickBtn.SetTitle then ichoTickBtn:SetTitle(btnText) end
			if ichoTickBtn.Set then ichoTickBtn:Set({ Title = btnText }) end
		end)
	end
end

local function refreshGokuUI()
	if gokuCard and gokuCard.Set then
		pcall(function()
			gokuCard:Set({
				Title = L("gokuTitle"),
				Desc = L("gokuDesc"),
			})
		end)
	end
	if gokuTickBtn then
		local btnText = L("gokuUseLabel")
		pcall(function()
			if gokuTickBtn.SetTitle then gokuTickBtn:SetTitle(btnText) end
			if gokuTickBtn.Set then gokuTickBtn:Set({ Title = btnText }) end
		end)
	end
end

local function refreshNekoSukunaUI()
	if nekoSukunaCard and nekoSukunaCard.Set then
		pcall(function()
			nekoSukunaCard:Set({
				Title = L("nekoSukunaTitle"),
				Desc = L("nekoSukunaDesc"),
			})
		end)
	end
	if nekoSukunaTickBtn then
		local btnText = L("nekoSukunaUseLabel")
		pcall(function()
			if nekoSukunaTickBtn.SetTitle then nekoSukunaTickBtn:SetTitle(btnText) end
			if nekoSukunaTickBtn.Set then nekoSukunaTickBtn:Set({ Title = btnText }) end
		end)
	end
end

local function refreshSansUI()
	if sansCard and sansCard.Set then
		pcall(function()
			sansCard:Set({
				Title = L("sansTitle"),
				Desc = L("sansDesc"),
			})
		end)
	end
	if sansTickBtn then
		local btnText = L("sansUseLabel")
		pcall(function()
			if sansTickBtn.SetTitle then sansTickBtn:SetTitle(btnText) end
			if sansTickBtn.Set then sansTickBtn:Set({ Title = btnText }) end
		end)
	end
end

local Info = Window:Tab({
	Title = L("tabInfo"),
	Icon = "user-round",
})

local secProfile = Info:Section({
	Title = L("secProfile"),
	TextSize = 14,
})

local accountAgeDays = LocalPlayer.AccountAge or 0
local membershipName = tostring(LocalPlayer.MembershipType):gsub("Enum%.MembershipType%.", "")

local function formatProfileDesc()
	return string.format(
		L("profileDesc"),
		LocalPlayer.UserId,
		accountAgeDays,
		membershipName
	)
end

local avatarCard = Info:Paragraph({
	Title = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")",
	Desc = formatProfileDesc(),
	Image = PLAYER_THUMB_URL,
})

task.spawn(function()
	local fetched = getPlayerAvatar(LocalPlayer.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size420x420)
	local finalImg = (fetched and fetched ~= "") and fetched or PLAYER_THUMB_URL
	if avatarCard and avatarCard.Set then
		pcall(function()
			avatarCard:Set({
				Title = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")",
				Desc = formatProfileDesc(),
				Image = finalImg,
			})
		end)
	end
end)

Info:Divider()

local secStatusEnv = Info:Section({
	Title = L("secStatusEnv"),
	TextSize = 14,
})

local statusParagraph = Info:Paragraph({
	Title = L("statusReadyTitle"),
	Desc = L("statusReadyDesc"),
	Image = "activity",
})

local lightingParagraph = Info:Paragraph({
	Title = L("lightingLoadingTitle"),
	Desc = L("lightingLoadingDesc"),
	Image = "sparkles",
})

local versionParagraph = Info:Paragraph({
	Title = L("versionTitle"),
	Desc = L("versionDesc"),
	Image = "shield",
})

local lastEnvSnapshot = nil
local function refreshStatusAndLighting()
	if not lastEnvSnapshot then
		pcall(function()
			statusParagraph:Set({
				Title = L("statusReadyTitle"),
				Desc = L("statusReadyDesc"),
			})
			lightingParagraph:Set({
				Title = L("lightingLoadingTitle"),
				Desc = L("lightingLoadingDesc"),
			})
		end)
		return
	end
	local s = lastEnvSnapshot
	pcall(function()
		statusParagraph:Set({
			Title = string.format(L("statusLiveTitle"), s.timePhase),
			Desc = string.format(L("statusLiveDesc"), s.fps, s.ping, s.shadowStatus),
		})
		lightingParagraph:Set({
			Title = string.format(L("lightingLiveTitle"), s.brightness, s.clockTime),
			Desc = string.format(L("lightingLiveDesc"), s.ambR, s.ambG, s.ambB, s.exposure),
		})
	end)
end

task.spawn(function()
	while Window do
		task.wait(2)
		local dt = RunService.RenderHeartbeat:Wait()
		local fps = math.floor(1 / math.max(dt or (1 / 60), 1 / 240))
		local ping = 0
		pcall(function()
			local net = Stats and Stats.Network
			local items = net and net.ServerStatsItem
			local item = items and items["Data Ping"]
			if item then
				ping = math.floor(item:GetValue())
			end
		end)

		local clockTime = Lighting.ClockTime
		local brightness = Lighting.Brightness
		local timePhase = (clockTime >= 6 and clockTime < 18) and L("dayPhase") or L("nightPhase")
		local shadowStatus = Lighting.GlobalShadows and L("shadowsOn") or L("shadowsOff")

		lastEnvSnapshot = {
			fps = fps,
			ping = ping,
			clockTime = clockTime,
			brightness = brightness,
			timePhase = timePhase,
			shadowStatus = shadowStatus,
			ambR = math.floor(Lighting.Ambient.R * 255),
			ambG = math.floor(Lighting.Ambient.G * 255),
			ambB = math.floor(Lighting.Ambient.B * 255),
			exposure = Lighting.ExposureCompensation,
		}
		refreshStatusAndLighting()
	end
end)

local Combat = Window:Tab({
	Title = L("tabCombat"),
	Icon = "swords",
})

local secCombat = Combat:Section({
	Title = L("secCombat"),
	TextSize = 14,
})

local targetModeCodeToLabel = {
	random = function() return L("tmRandom") end,
	nearest = function() return L("tmNearest") end,
	lock = function() return L("tmLock") end,
}

local attachModeCodeToLabel = {
	behind = function() return L("amBehind") end,
	orbit = function() return L("amOrbit") end,
	down = function() return L("amDown") end,
}

local function labelToTargetMode(lbl)
	if lbl == LOCALE.vi.tmNearest or lbl == LOCALE.en.tmNearest then return "nearest" end
	if lbl == LOCALE.vi.tmLock or lbl == LOCALE.en.tmLock then return "lock" end
	return "random"
end

local function labelToAttachMode(lbl)
	if lbl == LOCALE.vi.amOrbit or lbl == LOCALE.en.amOrbit then return "orbit" end
	if lbl == LOCALE.vi.amDown or lbl == LOCALE.en.amDown then return "down" end
	return "behind"
end

local playerLabelToInstance = {}
local function getPlayerLockChoices()
	table.clear(playerLabelToInstance)
	local names = {}
	local list = Players:GetPlayers()
	table.sort(list, function(a, b)
		return string.lower(a.DisplayName .. a.Name) < string.lower(b.DisplayName .. b.Name)
	end)
	for _, plr in ipairs(list) do
		if plr ~= LocalPlayer and plr.Parent then
			local label = plr.DisplayName .. " (@" .. plr.Name .. ")"
			playerLabelToInstance[label] = plr
			table.insert(names, label)
		end
	end
	if #names == 0 then
		table.insert(names, L("lockListEmpty"))
	end
	return names
end

local function getSelectedPlayerLabels()
	local chosen = {}
	for plr, isOn in pairs(combatConfig.selected) do
		if isOn and typeof(plr) == "Instance" and plr:IsA("Player") and plr.Parent then
			table.insert(chosen, plr.DisplayName .. " (@" .. plr.Name .. ")")
		end
	end
	return chosen
end

local isSyncingUI = false
local floatToggleControllers = {}

local function addFloatingToggleForFeature(parentTab, key, nameKey, getActiveFn, setActiveFn, uiToggleRefGetter)
	local controller = registerFloatingFeature(key, function() return L(nameKey) end, getActiveFn, function(nextVal)
		setActiveFn(nextVal)
		local tgl = uiToggleRefGetter()
		if tgl and tgl.Set then
			isSyncingUI = true
			pcall(function() tgl:Set(nextVal) end)
			isSyncingUI = false
		end
	end)
	floatToggleControllers[key] = controller

	local floatTgl = parentTab:Toggle({
		Title = string.format(L("floatTogglePrefix"), L(nameKey)),
		Desc = string.format(L("floatToggleDesc"), L(nameKey)),
		Value = false,
		Callback = function(v)
			if isSyncingUI then return end
			controller.setVisible(v == true)
		end,
	})

	return {
		floatToggle = floatTgl,
		controller = controller,
		nameKey = nameKey,
	}
end

local function setAttackState(on)
	combatConfig.enabled = (on == true)
	if combatConfig.enabled then
		currentTargetPlayer = nil
		acquireNewTarget(true)
	else
		currentTargetPlayer = nil
		detach()
	end
	refreshAllFloatingButtons()
end

attackToggle = Combat:Toggle({
	Title = L("attackToggle"),
	Desc = L("attackDesc"),
	Value = combatConfig.enabled,
	Callback = function(v)
		if isSyncingUI then return end
		setAttackState(v == true)
	end,
})
local attackFloatMeta = addFloatingToggleForFeature(Combat, "attack", "attackToggle", function() return combatConfig.enabled end, setAttackState, function() return attackToggle end)

local function setWallComboState(on)
	combatConfig.wallComboAnywhere = (on == true)
	if not combatConfig.wallComboAnywhere then
		envTable.hkgwalldesync = nil
		wallComboActive = false
	end
	refreshAllFloatingButtons()
end

wallComboToggle = Combat:Toggle({
	Title = L("wallComboToggle"),
	Desc = L("wallComboDesc"),
	Value = combatConfig.wallComboAnywhere,
	Callback = function(v)
		if isSyncingUI then return end
		setWallComboState(v == true)
	end,
})
local wallComboFloatMeta = addFloatingToggleForFeature(Combat, "wallCombo", "wallComboToggle", function() return combatConfig.wallComboAnywhere end, setWallComboState, function() return wallComboToggle end)

targetModeDropdown = Combat:Dropdown({
	Title = L("targetModeDropdown"),
	Desc = L("targetModeDesc"),
	Values = { L("tmRandom"), L("tmNearest"), L("tmLock") },
	Value = targetModeCodeToLabel[combatConfig.targetMode](),
	Callback = function(selectedVal)
		if isSyncingUI then return end
		local chosen = type(selectedVal) == "table" and selectedVal[1] or selectedVal
		combatConfig.targetMode = labelToTargetMode(chosen)
		currentTargetPlayer = nil
		acquireNewTarget(true)
	end,
})

lockListDropdown = Combat:Dropdown({
	Title = L("lockListDropdown"),
	Desc = L("lockListDesc"),
	Values = getPlayerLockChoices(),
	Value = getSelectedPlayerLabels(),
	Multi = true,
	AllowNone = true,
	Callback = function(selectedList)
		if isSyncingUI then return end
		table.clear(combatConfig.selected)
		table.clear(combatConfig.selectedUserIds)
		if type(selectedList) == "table" then
			for _, itemLabel in ipairs(selectedList) do
				local plr = playerLabelToInstance[itemLabel]
				if plr and plr.Parent then
					combatConfig.selected[plr] = true
					table.insert(combatConfig.selectedUserIds, plr.UserId)
				end
			end
		end
		if #combatConfig.selectedUserIds > 0 then
			combatConfig.targetMode = "lock"
			isSyncingUI = true
			pcall(function() targetModeDropdown:Select(L("tmLock")) end)
			isSyncingUI = false
		end
		currentTargetPlayer = nil
		acquireNewTarget(true)
	end,
})

attachModeDropdown = Combat:Dropdown({
	Title = L("attachModeDropdown"),
	Desc = L("attachModeDesc"),
	Values = { L("amBehind"), L("amOrbit"), L("amDown") },
	Value = attachModeCodeToLabel[combatConfig.mode](),
	Callback = function(selectedVal)
		if isSyncingUI then return end
		local chosen = type(selectedVal) == "table" and selectedVal[1] or selectedVal
		combatConfig.mode = labelToAttachMode(chosen)
	end,
})

distanceSlider = Combat:Slider({
	Title = L("distanceSlider"),
	Desc = L("distanceDesc"),
	Step = 0.5,
	Value = { Min = 0, Max = 50, Default = combatConfig.distance },
	Callback = function(val)
		combatConfig.distance = math.clamp(tonumber(val) or 5, 0, 50)
		AC.Offset = CFrame.new(0, combatConfig.height or 1.5, combatConfig.distance or 5)
	end,
})

heightSlider = Combat:Slider({
	Title = L("heightSlider"),
	Desc = L("heightDesc"),
	Step = 0.5,
	Value = { Min = -20, Max = 20, Default = combatConfig.height },
	Callback = function(val)
		combatConfig.height = math.clamp(tonumber(val) or 1.5, -20, 20)
		AC.Offset = CFrame.new(0, combatConfig.height or 1.5, combatConfig.distance or 5)
	end,
})

orbitSpeedSlider = Combat:Slider({
	Title = L("orbitSpeedSlider"),
	Desc = L("orbitSpeedDesc"),
	Step = 0.5,
	Value = { Min = 1, Max = 30, Default = combatConfig.orbitSpeed },
	Callback = function(val)
		combatConfig.orbitSpeed = math.clamp(tonumber(val) or 5, 1, 30)
	end,
})

local TechHelp = Window:Tab({
	Title = L("tabTechHelp"),
	Icon = "sparkles",
})

local secTechHelp = TechHelp:Section({
	Title = L("secTechHelp"),
	TextSize = 14,
})

kingsTechBtn = TechHelp:Button({
	Title = L("kingsTechTitle"),
	Desc = L("kingsTechDesc"),
	Callback = function()
		executeKingsTech()
	end,
})

kingsTechKeyBtn = TechHelp:Button({
	Title = L("kingsTechKeyTitle"),
	Desc = L("kingsTechKeyDesc"),
	Callback = function()
		if copyToClipboard(KING_TECH_KEY) then
			notify(L("kingsTechTitle"), L("kingsTechKeyCopied"))
		else
			notify(L("kingsTechTitle"), L("kingsTechKeyFail"))
		end
	end,
})

suppaTechBtn = TechHelp:Button({
	Title = L("suppaTechTitle"),
	Desc = L("suppaTechDesc"),
	Callback = function()
		executeSuppaTech()
	end,
})

instantLethalCard = TechHelp:Paragraph({
	Title = L("instantLethalTitle"),
	Desc = L("instantLethalDesc"),
	Image = "zap",
})

instantLethalBtn = TechHelp:Button({
	Title = L("instantLethalUseLabel"),
	Desc = L("instantLethalDesc"),
	Callback = function()
		if instantLethalUsed then return end
		instantLethalUsed = true
		refreshInstantLethalUI()
		executeInstantLethal()
	end,
})

instantTwistedCard = TechHelp:Paragraph({
	Title = L("instantTwistedTitle"),
	Desc = L("instantTwistedDesc"),
	Image = "orbit",
})

instantTwistedBtn = TechHelp:Button({
	Title = L("instantTwistedUseLabel"),
	Desc = L("instantTwistedDesc"),
	Callback = function()
		executeInstantTwisted()
	end,
})

local Moveset = Window:Tab({
	Title = L("tabMoveset"),
	Icon = "shirt",
})

local secMoveset = Moveset:Section({
	Title = L("secMoveset"),
	TextSize = 14,
})

ichoCard = Moveset:Paragraph({
	Title = L("ichoTitle"),
	Desc = L("ichoDesc"),
	Image = "swords",
})

ichoTickBtn = Moveset:Button({
	Title = L("ichoUseLabel"),
	Desc = L("ichoDesc"),
	Callback = function()
		executeIchoMoveset()
	end,
})

gokuCard = Moveset:Paragraph({
	Title = L("gokuTitle"),
	Desc = L("gokuDesc"),
	Image = "flame",
})

gokuTickBtn = Moveset:Button({
	Title = L("gokuUseLabel"),
	Desc = L("gokuDesc"),
	Callback = function()
		executeGokuMoveset()
	end,
})

nekoSukunaCard = Moveset:Paragraph({
	Title = L("nekoSukunaTitle"),
	Desc = L("nekoSukunaDesc"),
	Image = "sparkles",
})

nekoSukunaTickBtn = Moveset:Button({
	Title = L("nekoSukunaUseLabel"),
	Desc = L("nekoSukunaDesc"),
	Callback = function()
		executeNekoSukunaMoveset()
	end,
})

sansCard = Moveset:Paragraph({
	Title = L("sansTitle"),
	Desc = L("sansDesc"),
	Image = "bone",
})

sansTickBtn = Moveset:Button({
	Title = L("sansUseLabel"),
	Desc = L("sansDesc"),
	Callback = function()
		executeSansMoveset()
	end,
})

local Utility = Window:Tab({
	Title = L("tabUtility"),
	Icon = "layers",
})

local secUtility = Utility:Section({
	Title = L("secUtility"),
	TextSize = 14,
})

local function setAntiVoidState(on)
	combatConfig.antiVoid = (on == true)
	setFallenLockState(combatConfig.antiVoid)
	refreshAllFloatingButtons()
end

antiVoidToggle = Utility:Toggle({
	Title = L("antiVoidToggle"),
	Desc = L("antiVoidDesc"),
	Value = combatConfig.antiVoid,
	Callback = function(v)
		if isSyncingUI then return end
		setAntiVoidState(v == true)
	end,
})
local antiVoidFloatMeta = addFloatingToggleForFeature(Utility, "antiVoid", "antiVoidToggle", function() return combatConfig.antiVoid end, setAntiVoidState, function() return antiVoidToggle end)

hideVoidToggle = Utility:Toggle({
	Title = L("hideVoidToggle"),
	Desc = L("hideVoidDesc"),
	Value = combatConfig.hideVoid,
	Callback = function(v)
		if isSyncingUI then return end
		setHideVoidState(v == true)
	end,
})
local hideVoidFloatMeta = addFloatingToggleForFeature(Utility, "hideVoid", "hideVoidToggle", function() return combatConfig.hideVoid end, setHideVoidState, function() return hideVoidToggle end)

local function setInvisibleState(on)
	invisWanted = (on == true)
	if invisWanted then
		enableInvisible()
	else
		disableInvisible()
	end
	refreshAllFloatingButtons()
end

invisibleToggle = Utility:Toggle({
	Title = L("invisibleToggle"),
	Desc = L("invisibleDesc"),
	Value = invisWanted,
	Callback = function(v)
		if isSyncingUI then return end
		setInvisibleState(v == true)
	end,
})
local invisibleFloatMeta = addFloatingToggleForFeature(Utility, "invisible", "invisibleToggle", function() return invisWanted end, setInvisibleState, function() return invisibleToggle end)

walkspeedToggle = Utility:Toggle({
	Title = L("walkspeedToggle"),
	Desc = L("walkspeedDesc"),
	Value = walkspeedConfig.enabled,
	Callback = function(v)
		if isSyncingUI then return end
		setWalkspeedEnabled(v == true)
	end,
})
local walkspeedFloatMeta = addFloatingToggleForFeature(Utility, "walkspeed", "walkspeedToggle", function() return walkspeedConfig.enabled end, setWalkspeedEnabled, function() return walkspeedToggle end)

walkspeedSlider = Utility:Slider({
	Title = L("walkspeedSlider"),
	Desc = L("walkspeedSliderDesc"),
	Step = 1,
	Value = { Min = 0, Max = 300, Default = walkspeedConfig.speed },
	Callback = function(val)
		walkspeedConfig.speed = math.clamp(tonumber(val) or 16, 0, 300)
		if walkspeedConfig.enabled then
			applyWalkspeedNow()
		end
	end,
})

fixLagToggle = Utility:Toggle({
	Title = L("fixLagToggle"),
	Desc = L("fixLagDesc"),
	Value = fixLagConfig.enabled,
	Callback = function(v)
		if isSyncingUI then return end
		setFixLagState(v == true)
	end,
})
local fixLagFloatMeta = addFloatingToggleForFeature(Utility, "fixLag", "fixLagToggle", function() return fixLagConfig.enabled end, setFixLagState, function() return fixLagToggle end)

local Misc = Window:Tab({
	Title = L("tabMisc"),
	Icon = "layout-grid",
})

local secMisc = Misc:Section({
	Title = L("secMisc"),
	TextSize = 14,
})

local miscPara = Misc:Paragraph({
	Title = L("miscTitle"),
	Desc = L("miscPlaceholder"),
	Image = "layout-grid",
})

local Settings = Window:Tab({
	Title = L("tabSettings"),
	Icon = "settings",
})

local secConfig = Settings:Section({
	Title = L("secConfig"),
	TextSize = 14,
})

local function applyMenuScale(percent)
	local clamped = math.clamp(tonumber(percent) or 100, 80, 110)
	uiSettings.scalePercent = clamped
	local factor = clamped / 100
	pcall(function()
		if Window.SetSize then
			Window:SetSize(UDim2.fromOffset(math.floor(BASE_WIDTH * factor), math.floor(BASE_HEIGHT * factor)))
		end
		if Window.SetSideBarWidth then
			Window:SetSideBarWidth(math.floor(BASE_SIDEBAR * factor))
		end
	end)
end

local function applyMenuTheme(themeKey)
	local spec = THEMES[themeKey] or THEMES.purple
	uiSettings.theme = themeKey
	pcall(function()
		if WindUI.SetTheme then
			WindUI:SetTheme(spec.Name)
		elseif Window.SetTheme then
			Window:SetTheme(spec.Name)
		end
	end)
	refreshAllFloatingButtons()
end

local themeCodeToLabel = {
	purple = function() return L("themePurple") end,
	emerald = function() return L("themeEmerald") end,
	crimson = function() return L("themeCrimson") end,
	ocean = function() return L("themeOcean") end,
}

local function labelToThemeCode(lbl)
	if lbl == LOCALE.vi.themeEmerald or lbl == LOCALE.en.themeEmerald then return "emerald" end
	if lbl == LOCALE.vi.themeCrimson or lbl == LOCALE.en.themeCrimson then return "crimson" end
	if lbl == LOCALE.vi.themeOcean or lbl == LOCALE.en.themeOcean then return "ocean" end
	return "purple"
end

local allFloatMetas = {
	attackFloatMeta,
	wallComboFloatMeta,
	antiVoidFloatMeta,
	hideVoidFloatMeta,
	invisibleFloatMeta,
	walkspeedFloatMeta,
	fixLagFloatMeta,
}

local function applyLanguage(langCode)
	uiSettings.language = (langCode == "en") and "en" or "vi"
	isSyncingUI = true

	pcall(function()
		if Window.SetTitle then Window:SetTitle(L("windowTitle")) end
		if Window.SetAuthor then Window:SetAuthor(L("windowAuthor")) end
		if Info and Info.SetTitle then Info:SetTitle(L("tabInfo")) end
		if Combat and Combat.SetTitle then Combat:SetTitle(L("tabCombat")) end
		if TechHelp and TechHelp.SetTitle then TechHelp:SetTitle(L("tabTechHelp")) end
		if Moveset and Moveset.SetTitle then Moveset:SetTitle(L("tabMoveset")) end
		if Utility and Utility.SetTitle then Utility:SetTitle(L("tabUtility")) end
		if Misc and Misc.SetTitle then Misc:SetTitle(L("tabMisc")) end
		if Settings and Settings.SetTitle then Settings:SetTitle(L("tabSettings")) end

		if secProfile and secProfile.SetTitle then secProfile:SetTitle(L("secProfile")) end
		if avatarCard and avatarCard.Set then
			avatarCard:Set({
				Title = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")",
				Desc = formatProfileDesc(),
			})
		end
		if secStatusEnv and secStatusEnv.SetTitle then secStatusEnv:SetTitle(L("secStatusEnv")) end
		refreshStatusAndLighting()
		if versionParagraph and versionParagraph.Set then
			versionParagraph:Set({ Title = L("versionTitle"), Desc = L("versionDesc") })
		end

		if secCombat and secCombat.SetTitle then secCombat:SetTitle(L("secCombat")) end
		if attackToggle and attackToggle.SetTitle then attackToggle:SetTitle(L("attackToggle")) end
		if attackToggle and attackToggle.SetDesc then attackToggle:SetDesc(L("attackDesc")) end
		if wallComboToggle and wallComboToggle.SetTitle then wallComboToggle:SetTitle(L("wallComboToggle")) end
		if wallComboToggle and wallComboToggle.SetDesc then wallComboToggle:SetDesc(L("wallComboDesc")) end

		if targetModeDropdown and targetModeDropdown.SetTitle then targetModeDropdown:SetTitle(L("targetModeDropdown")) end
		if targetModeDropdown and targetModeDropdown.SetDesc then targetModeDropdown:SetDesc(L("targetModeDesc")) end
		if targetModeDropdown and targetModeDropdown.Refresh then
			targetModeDropdown:Refresh({ L("tmRandom"), L("tmNearest"), L("tmLock") })
			targetModeDropdown:Select(targetModeCodeToLabel[combatConfig.targetMode]())
		end

		if lockListDropdown and lockListDropdown.SetTitle then lockListDropdown:SetTitle(L("lockListDropdown")) end
		if lockListDropdown and lockListDropdown.SetDesc then lockListDropdown:SetDesc(L("lockListDesc")) end
		if lockListDropdown and lockListDropdown.Refresh then
			lockListDropdown:Refresh(getPlayerLockChoices())
			lockListDropdown:Select(getSelectedPlayerLabels())
		end

		if attachModeDropdown and attachModeDropdown.SetTitle then attachModeDropdown:SetTitle(L("attachModeDropdown")) end
		if attachModeDropdown and attachModeDropdown.SetDesc then attachModeDropdown:SetDesc(L("attachModeDesc")) end
		if attachModeDropdown and attachModeDropdown.Refresh then
			attachModeDropdown:Refresh({ L("amBehind"), L("amOrbit"), L("amDown") })
			attachModeDropdown:Select(attachModeCodeToLabel[combatConfig.mode]())
		end

		if distanceSlider and distanceSlider.SetTitle then distanceSlider:SetTitle(L("distanceSlider")) end
		if distanceSlider and distanceSlider.SetDesc then distanceSlider:SetDesc(L("distanceDesc")) end
		if heightSlider and heightSlider.SetTitle then heightSlider:SetTitle(L("heightSlider")) end
		if heightSlider and heightSlider.SetDesc then heightSlider:SetDesc(L("heightDesc")) end
		if orbitSpeedSlider and orbitSpeedSlider.SetTitle then orbitSpeedSlider:SetTitle(L("orbitSpeedSlider")) end
		if orbitSpeedSlider and orbitSpeedSlider.SetDesc then orbitSpeedSlider:SetDesc(L("orbitSpeedDesc")) end

		if secTechHelp and secTechHelp.SetTitle then secTechHelp:SetTitle(L("secTechHelp")) end
		if kingsTechBtn and kingsTechBtn.SetTitle then kingsTechBtn:SetTitle(L("kingsTechTitle")) end
		if kingsTechBtn and kingsTechBtn.SetDesc then kingsTechBtn:SetDesc(L("kingsTechDesc")) end
		if kingsTechKeyBtn and kingsTechKeyBtn.SetTitle then kingsTechKeyBtn:SetTitle(L("kingsTechKeyTitle")) end
		if kingsTechKeyBtn and kingsTechKeyBtn.SetDesc then kingsTechKeyBtn:SetDesc(L("kingsTechKeyDesc")) end
		if suppaTechBtn and suppaTechBtn.SetTitle then suppaTechBtn:SetTitle(L("suppaTechTitle")) end
		if suppaTechBtn and suppaTechBtn.SetDesc then suppaTechBtn:SetDesc(L("suppaTechDesc")) end
		refreshInstantLethalUI()
		refreshInstantTwistedUI()
		if secMoveset and secMoveset.SetTitle then secMoveset:SetTitle(L("secMoveset")) end
		refreshIchoUI()
		refreshGokuUI()
		refreshNekoSukunaUI()
		refreshSansUI()
		if secMisc and secMisc.SetTitle then secMisc:SetTitle(L("secMisc")) end
		if miscPara and miscPara.Set then miscPara:Set({ Title = L("miscTitle"), Desc = L("miscPlaceholder") }) end

		if secUtility and secUtility.SetTitle then secUtility:SetTitle(L("secUtility")) end
		if antiVoidToggle and antiVoidToggle.SetTitle then antiVoidToggle:SetTitle(L("antiVoidToggle")) end
		if antiVoidToggle and antiVoidToggle.SetDesc then antiVoidToggle:SetDesc(L("antiVoidDesc")) end
		if hideVoidToggle and hideVoidToggle.SetTitle then hideVoidToggle:SetTitle(L("hideVoidToggle")) end
		if hideVoidToggle and hideVoidToggle.SetDesc then hideVoidToggle:SetDesc(L("hideVoidDesc")) end
		if invisibleToggle and invisibleToggle.SetTitle then invisibleToggle:SetTitle(L("invisibleToggle")) end
		if invisibleToggle and invisibleToggle.SetDesc then invisibleToggle:SetDesc(L("invisibleDesc")) end
		if walkspeedToggle and walkspeedToggle.SetTitle then walkspeedToggle:SetTitle(L("walkspeedToggle")) end
		if walkspeedToggle and walkspeedToggle.SetDesc then walkspeedToggle:SetDesc(L("walkspeedDesc")) end
		if walkspeedSlider and walkspeedSlider.SetTitle then walkspeedSlider:SetTitle(L("walkspeedSlider")) end
		if walkspeedSlider and walkspeedSlider.SetDesc then walkspeedSlider:SetDesc(L("walkspeedSliderDesc")) end
		if fixLagToggle and fixLagToggle.SetTitle then fixLagToggle:SetTitle(L("fixLagToggle")) end
		if fixLagToggle and fixLagToggle.SetDesc then fixLagToggle:SetDesc(L("fixLagDesc")) end

		for _, meta in ipairs(allFloatMetas) do
			if meta and meta.floatToggle then
				local featTitle = L(meta.nameKey)
				if meta.floatToggle.SetTitle then
					meta.floatToggle:SetTitle(string.format(L("floatTogglePrefix"), featTitle))
				end
				if meta.floatToggle.SetDesc then
					meta.floatToggle:SetDesc(string.format(L("floatToggleDesc"), featTitle))
				end
			end
		end

		if secConfig and secConfig.SetTitle then secConfig:SetTitle(L("secConfig")) end
		if autoLoadToggle and autoLoadToggle.SetTitle then autoLoadToggle:SetTitle(L("autoLoadToggle")) end
		if autoLoadToggle and autoLoadToggle.SetDesc then autoLoadToggle:SetDesc(L("autoLoadDesc")) end
		if saveConfigBtn and saveConfigBtn.SetTitle then saveConfigBtn:SetTitle(L("saveConfigBtn")) end
		if saveConfigBtn and saveConfigBtn.SetDesc then saveConfigBtn:SetDesc(L("saveConfigDesc")) end
		if loadConfigBtn and loadConfigBtn.SetTitle then loadConfigBtn:SetTitle(L("loadConfigBtn")) end
		if loadConfigBtn and loadConfigBtn.SetDesc then loadConfigBtn:SetDesc(L("loadConfigDesc")) end
		if resetConfigBtn and resetConfigBtn.SetTitle then resetConfigBtn:SetTitle(L("resetConfigBtn")) end
		if resetConfigBtn and resetConfigBtn.SetDesc then resetConfigBtn:SetDesc(L("resetConfigDesc")) end

		if secAppearance and secAppearance.SetTitle then secAppearance:SetTitle(L("secAppearance")) end
		if themeDropdown and themeDropdown.SetTitle then themeDropdown:SetTitle(L("themeDropdown")) end
		if themeDropdown and themeDropdown.SetDesc then themeDropdown:SetDesc(L("themeDesc")) end
		if themeDropdown and themeDropdown.Refresh then
			themeDropdown:Refresh({ L("themePurple"), L("themeEmerald"), L("themeCrimson"), L("themeOcean") })
			themeDropdown:Select((themeCodeToLabel[uiSettings.theme] or themeCodeToLabel.purple)())
		end
		if scaleSlider and scaleSlider.SetTitle then scaleSlider:SetTitle(L("scaleSlider")) end
		if scaleSlider and scaleSlider.SetDesc then scaleSlider:SetDesc(L("scaleDesc")) end

		if secLanguage and secLanguage.SetTitle then secLanguage:SetTitle(L("secLanguage")) end
		if languageDropdown and languageDropdown.SetTitle then languageDropdown:SetTitle(L("languageDropdown")) end
		if languageDropdown and languageDropdown.SetDesc then languageDropdown:SetDesc(L("languageDesc")) end
		if languageDropdown and languageDropdown.Refresh then
			languageDropdown:Refresh({ L("langVi"), L("langEn") })
			languageDropdown:Select(uiSettings.language == "en" and L("langEn") or L("langVi"))
		end
	end)

	refreshAllFloatingButtons()
	isSyncingUI = false
end

local function applyDecodedConfig(data, silent, resetPosIfMissing)
	if type(data) ~= "table" then
		if not silent then notify(L("windowTitle"), L("notifyNoConfig")) end
		return false
	end

	if type(data.ui) == "table" then
		if type(data.ui.autoLoadConfig) == "boolean" then
			uiSettings.autoLoadConfig = data.ui.autoLoadConfig
		end
		if type(data.ui.scalePercent) == "number" then
			uiSettings.scalePercent = math.clamp(data.ui.scalePercent, 80, 110)
		end
		if type(data.ui.theme) == "string" and THEMES[data.ui.theme] then
			uiSettings.theme = data.ui.theme
		end
		if type(data.ui.language) == "string" and LOCALE[data.ui.language] then
			uiSettings.language = data.ui.language
		end
	end

	if type(data.combat) == "table" then
		if type(data.combat.mode) == "string" then combatConfig.mode = data.combat.mode end
		if type(data.combat.targetMode) == "string" then combatConfig.targetMode = data.combat.targetMode end
		if type(data.combat.distance) == "number" then combatConfig.distance = math.clamp(data.combat.distance, 0, 50) end
		if type(data.combat.height) == "number" then combatConfig.height = math.clamp(data.combat.height, -20, 20) end
		if type(data.combat.orbitSpeed) == "number" then combatConfig.orbitSpeed = math.clamp(data.combat.orbitSpeed, 1, 30) end
		if type(data.combat.autoNextTarget) == "boolean" then combatConfig.autoNextTarget = data.combat.autoNextTarget end
		if type(data.combat.wallComboAnywhere) == "boolean" then combatConfig.wallComboAnywhere = data.combat.wallComboAnywhere end
		if type(data.combat.antiVoid) == "boolean" then combatConfig.antiVoid = data.combat.antiVoid end
		if type(data.combat.hideVoid) == "boolean" then combatConfig.hideVoid = data.combat.hideVoid end
		if type(data.combat.enabled) == "boolean" then combatConfig.enabled = data.combat.enabled end
		if type(data.combat.selectedUserIds) == "table" then
			combatConfig.selectedUserIds = data.combat.selectedUserIds
			syncLockedPlayersFromIds()
		end
	end

	if type(data.walkspeed) == "table" then
		if type(data.walkspeed.speed) == "number" then
			walkspeedConfig.speed = math.clamp(data.walkspeed.speed, 0, 300)
		end
		if type(data.walkspeed.enabled) == "boolean" then
			walkspeedConfig.enabled = data.walkspeed.enabled
		end
	end

	if type(data.fixLag) == "table" and type(data.fixLag.enabled) == "boolean" then
		fixLagConfig.enabled = data.fixLag.enabled
	end

	if type(data.invisibleWanted) == "boolean" then
		invisWanted = data.invisibleWanted
	end

	local visibleSet = {}
	if type(data.visibleFloats) == "table" then
		for _, k in ipairs(data.visibleFloats) do
			visibleSet[tostring(k)] = true
		end
	end

	local savedPositions = type(data.floatPositions) == "table" and data.floatPositions or {}

	applyLanguage(uiSettings.language)
	applyMenuTheme(uiSettings.theme)
	applyMenuScale(uiSettings.scalePercent)

	isSyncingUI = true
	pcall(function()
		if autoLoadToggle and autoLoadToggle.Set then autoLoadToggle:Set(uiSettings.autoLoadConfig) end
		if scaleSlider and scaleSlider.Set then scaleSlider:Set(uiSettings.scalePercent) end
		if themeDropdown and themeDropdown.Select then themeDropdown:Select((themeCodeToLabel[uiSettings.theme] or themeCodeToLabel.purple)()) end
		if languageDropdown and languageDropdown.Select then languageDropdown:Select(uiSettings.language == "en" and L("langEn") or L("langVi")) end

		if attackToggle and attackToggle.Set then attackToggle:Set(combatConfig.enabled) end
		if wallComboToggle and wallComboToggle.Set then wallComboToggle:Set(combatConfig.wallComboAnywhere) end
		if distanceSlider and distanceSlider.Set then distanceSlider:Set(combatConfig.distance) end
		if heightSlider and heightSlider.Set then heightSlider:Set(combatConfig.height) end
		if orbitSpeedSlider and orbitSpeedSlider.Set then orbitSpeedSlider:Set(combatConfig.orbitSpeed) end
		if targetModeDropdown and targetModeDropdown.Select then targetModeDropdown:Select(targetModeCodeToLabel[combatConfig.targetMode]()) end
		if attachModeDropdown and attachModeDropdown.Select then attachModeDropdown:Select(attachModeCodeToLabel[combatConfig.mode]()) end
		if lockListDropdown and lockListDropdown.Refresh then
			lockListDropdown:Refresh(getPlayerLockChoices())
			lockListDropdown:Select(getSelectedPlayerLabels())
		end

		if antiVoidToggle and antiVoidToggle.Set then antiVoidToggle:Set(combatConfig.antiVoid) end
		if hideVoidToggle and hideVoidToggle.Set then hideVoidToggle:Set(combatConfig.hideVoid) end
		if invisibleToggle and invisibleToggle.Set then invisibleToggle:Set(invisWanted) end
		if walkspeedToggle and walkspeedToggle.Set then walkspeedToggle:Set(walkspeedConfig.enabled) end
		if walkspeedSlider and walkspeedSlider.Set then walkspeedSlider:Set(walkspeedConfig.speed) end
		if fixLagToggle and fixLagToggle.Set then fixLagToggle:Set(fixLagConfig.enabled) end

		for key, ctrl in pairs(floatToggleControllers) do
			local posInfo = savedPositions[key]
			if type(posInfo) == "table" and type(posInfo.x) == "number" and type(posInfo.y) == "number" then
				ctrl.setPosition(posInfo.x, posInfo.y)
			elseif resetPosIfMissing then
				ctrl.resetPosition()
			end

			local shouldShow = visibleSet[key] == true
			ctrl.setVisible(shouldShow)
			if ctrl.floatToggle and ctrl.floatToggle.Set then
				ctrl.floatToggle:Set(shouldShow)
			end
		end
	end)
	isSyncingUI = false

	setFallenLockState(combatConfig.antiVoid)
	setHideVoidState(combatConfig.hideVoid)
	setFixLagState(fixLagConfig.enabled)
	if invisWanted then enableInvisible() else disableInvisible() end
	if walkspeedConfig.enabled then applyWalkspeedNow() else restoreOriginalWalkspeed() end
	if combatConfig.enabled then
		currentTargetPlayer = nil
		acquireNewTarget(true)
	else
		currentTargetPlayer = nil
		detach()
	end
	refreshAllFloatingButtons()

	if not silent then
		notify(L("windowTitle"), L("notifyLoaded"))
	end
	return true
end

autoLoadToggle = Settings:Toggle({
	Title = L("autoLoadToggle"),
	Desc = L("autoLoadDesc"),
	Value = uiSettings.autoLoadConfig,
	Callback = function(v)
		uiSettings.autoLoadConfig = (v == true)
		writeSavedConfig(buildConfigPayload())
	end,
})

saveConfigBtn = Settings:Button({
	Title = L("saveConfigBtn"),
	Desc = L("saveConfigDesc"),
	Callback = function()
		writeSavedConfig(buildConfigPayload())
		notify(L("windowTitle"), L("notifySaved"))
	end,
})

loadConfigBtn = Settings:Button({
	Title = L("loadConfigBtn"),
	Desc = L("loadConfigDesc"),
	Callback = function()
		local saved = readSavedConfig()
		applyDecodedConfig(saved, false, false)
	end,
})

resetConfigBtn = Settings:Button({
	Title = L("resetConfigBtn"),
	Desc = L("resetConfigDesc"),
	Callback = function()
		combatConfig.enabled = false
		combatConfig.hideVoid = false
		combatConfig.autoNextTarget = true
		combatConfig.wallComboAnywhere = false
		combatConfig.distance = 5
		combatConfig.height = 1.5
		combatConfig.antiVoid = true
		combatConfig.mode = "behind"
		combatConfig.targetMode = "random"
		table.clear(combatConfig.selected)
		table.clear(combatConfig.selectedUserIds)
		combatConfig.orbitSpeed = 5

		walkspeedConfig.enabled = false
		walkspeedConfig.speed = 16
		fixLagConfig.enabled = false
		invisWanted = false

		uiSettings.theme = "purple"
		uiSettings.scalePercent = 100
		uiSettings.language = "vi"

		applyDecodedConfig({
			combat = combatConfig,
			walkspeed = walkspeedConfig,
			fixLag = fixLagConfig,
			invisibleWanted = false,
			visibleFloats = {},
			floatPositions = {},
			ui = uiSettings,
		}, true, true)
		writeSavedConfig(buildConfigPayload())
		notify(L("windowTitle"), L("notifyReset"))
	end,
})

Settings:Divider()

secAppearance = Settings:Section({
	Title = L("secAppearance"),
	TextSize = 14,
})

themeDropdown = Settings:Dropdown({
	Title = L("themeDropdown"),
	Desc = L("themeDesc"),
	Values = { L("themePurple"), L("themeEmerald"), L("themeCrimson"), L("themeOcean") },
	Value = themeCodeToLabel[uiSettings.theme](),
	Callback = function(selectedVal)
		if isSyncingUI then return end
		local chosen = type(selectedVal) == "table" and selectedVal[1] or selectedVal
		applyMenuTheme(labelToThemeCode(chosen))
	end,
})

scaleSlider = Settings:Slider({
	Title = L("scaleSlider"),
	Desc = L("scaleDesc"),
	Step = 5,
	Value = { Min = 80, Max = 110, Default = uiSettings.scalePercent },
	Callback = function(val)
		if isSyncingUI then return end
		applyMenuScale(val)
	end,
})

Settings:Divider()

secLanguage = Settings:Section({
	Title = L("secLanguage"),
	TextSize = 14,
})

languageDropdown = Settings:Dropdown({
	Title = L("languageDropdown"),
	Desc = L("languageDesc"),
	Values = { L("langVi"), L("langEn") },
	Value = L("langVi"),
	Callback = function(selectedVal)
		if isSyncingUI then return end
		local chosen = type(selectedVal) == "table" and selectedVal[1] or selectedVal
		local nextLang = (chosen == LOCALE.en.langEn) and "en" or "vi"
		applyLanguage(nextLang)
		notify(L("windowTitle"), nextLang == "en" and L("notifyLangEn") or L("notifyLangVi"))
	end,
})

local function refreshPlayerDropdowns()
	syncLockedPlayersFromIds()
	if lockListDropdown and lockListDropdown.Refresh then
		isSyncingUI = true
		pcall(function()
			lockListDropdown:Refresh(getPlayerLockChoices())
			lockListDropdown:Select(getSelectedPlayerLabels())
		end)
		isSyncingUI = false
	end
end

Players.PlayerAdded:Connect(function()
	task.wait(0.1)
	refreshPlayerDropdowns()
end)

Players.PlayerRemoving:Connect(function(plr)
	combatConfig.selected[plr] = nil
	if plr == currentTargetPlayer then
		currentTargetPlayer = nil
		if combatConfig.enabled and combatConfig.autoNextTarget then
			acquireNewTarget(true)
		end
	end
	refreshPlayerDropdowns()
end)

local initialSaved = readSavedConfig()
if initialSaved and type(initialSaved.ui) == "table" and initialSaved.ui.autoLoadConfig == true then
	applyDecodedConfig(initialSaved, true, false)
end

Window:SelectTab(1)
