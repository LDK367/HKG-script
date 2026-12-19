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
	local req = (type(request) == "function" and request)
		or (type(http_request) == "function" and http_request)
		or (type(http) == "table" and type(http.request) == "function" and http.request)
		or (type(syn) == "table" and type(syn.request) == "function" and syn.request)

	if req then
		local rOk, rRes = pcall(req, { Url = url, Method = "GET" })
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

	local ok, res = pcall(function()
		local fn = game.HttpGet
		if type(fn) == "function" then
			return fn(game, url)
		end
		return nil
	end)
	if ok and type(res) == "string" and #res > 0 then
		return res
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
	enabled = true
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
		fixLagToggle = "Fix lag (Luôn bật)",
		fixLagDesc = "Luôn xoá cây/hoa/lá/VFX/mảnh nổ TSB vĩnh viễn và làm mượt đồ hoạ",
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
		fixLagToggle = "Fix lag (Always On)",
		fixLagDesc = "Always purge TSB trees/flowers/leaves/VFX/debris and keep graphics smooth",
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
			WindUI:Notify({ Title = titleText, Content = contentText, Duration = 2.5 })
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
		bg = spec.Background, surface = spec.Surface, secondary = spec.Secondary,
		accent = spec.Accent, primary = spec.Primary, text = spec.Text,
		sub = spec.TextSecondary, border = spec.Border,
	}
end

local function clampFrameToViewport(frame)
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
	if not vp or vp.X <= 0 or vp.Y <= 0 then return end
	local w = frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.X or 152
	local h = frame.AbsoluteSize.Y > 0 and frame.AbsoluteSize.Y or 38
	frame.Position = UDim2.fromOffset(
		math.clamp(frame.Position.X.Offset, 8, math.max(8, vp.X - w - 8)),
		math.clamp(frame.Position.Y.Offset, 8, math.max(8, vp.Y - h - 8))
	)
end

local function bindSmoothDragAndClick(frame, clickTarget, onTapCallback)
	local activeInput, dragging, moved = nil, false, false
	local startPos, startOffset = Vector2.zero, Vector2.zero
	local DRAG_THRESHOLD = 6

	local function beginDrag(input)
		if activeInput ~= nil then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		activeInput, dragging, moved = input, true, false
		startPos = Vector2.new(input.Position.X, input.Position.Y)
		startOffset = Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
	end

	frame.InputBegan:Connect(beginDrag)
	clickTarget.InputBegan:Connect(beginDrag)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startPos
			if delta.Magnitude >= DRAG_THRESHOLD then moved = true end
			if moved then frame.Position = UDim2.fromOffset(startOffset.X + delta.X, startOffset.Y + delta.Y) end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input == activeInput then
			local wasTap = dragging and (not moved)
			activeInput, dragging = nil, false
			if moved then clampFrameToViewport(frame) end
			moved = false
			if wasTap and type(onTapCallback) == "function" then onTapCallback() end
		end
	end)
end

local function refreshFloatingEntryText(entry)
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
		entry.badge.Text = active and L("onState") or L("offState")
		entry.badge.BackgroundColor3 = active and pal.accent or pal.bg
		entry.badge.BackgroundTransparency = active and 0.15 or 0.35
		entry.badge.TextColor3 = active and Color3.fromRGB(255, 255, 255) or pal.sub
	end
	if entry.titleLabel then
		entry.titleLabel.Text = entry.getName()
		entry.titleLabel.TextColor3 = active and pal.text or pal.sub
	end
end

local function refreshAllFloatingButtons()
	for _, entry in pairs(floatRegistry) do
		refreshFloatingEntryText(entry)
	end
end

local function registerFloatingFeature(key, getNameFn, getActiveFn, setActiveFn)
	floatIndexCounter += 1
	local idx = floatIndexCounter
	local defaultPos = UDim2.fromOffset(24 + ((idx - 1) % 3) * 160, 110 + math.floor(((idx - 1) % 5) / 3) * 46)

	local frame = Instance.new("Frame")
	frame.Name = "Float_" .. key
	frame.Size = UDim2.fromOffset(152, 38)
	frame.Position = defaultPos
	frame.Visible = false
	frame.Active = true
	frame.BorderSizePixel = 0
	frame.Parent = floatGui
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke", frame)
	stroke.Thickness = 1.3

	local logo = Instance.new("ImageLabel", frame)
	logo.Size = UDim2.fromOffset(20, 20)
	logo.Position = UDim2.fromOffset(8, 9)
	logo.BackgroundTransparency = 1
	logo.Image = LOGO_ASSET_ID
	logo.ScaleType = Enum.ScaleType.Fit
	Instance.new("UICorner", logo).CornerRadius = UDim.new(0, 5)

	local titleLabel = Instance.new("TextLabel", frame)
	titleLabel.Size = UDim2.new(1, -72, 1, 0)
	titleLabel.Position = UDim2.fromOffset(33, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 10
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd

	local badge = Instance.new("TextLabel", frame)
	badge.Size = UDim2.fromOffset(34, 22)
	badge.Position = UDim2.new(1, -40, 0.5, -11)
	badge.Font = Enum.Font.GothamBlack
	badge.TextSize = 9
	badge.BorderSizePixel = 0
	Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

	local clickBtn = Instance.new("TextButton", frame)
	clickBtn.Size = UDim2.fromScale(1, 1)
	clickBtn.BackgroundTransparency = 1
	clickBtn.Text = ""
	clickBtn.AutoButtonColor = false
	clickBtn.Active = true

	local entry = {
		key = key, frame = frame, defaultPos = defaultPos, stroke = stroke,
		titleLabel = titleLabel, badge = badge, getName = getNameFn,
		getActive = getActiveFn, setActive = setActiveFn, shown = false,
	}
	bindSmoothDragAndClick(frame, clickBtn, function()
		entry.setActive(not entry.getActive())
		refreshFloatingEntryText(entry)
	end)
	floatRegistry[key] = entry
	refreshFloatingEntryText(entry)

	return {
		setVisible = function(vis) entry.shown = (vis == true); frame.Visible = entry.shown; if entry.shown then clampFrameToViewport(frame) end; refreshFloatingEntryText(entry) end,
		setPosition = function(x, y) if type(x) == "number" and type(y) == "number" then frame.Position = UDim2.fromOffset(x, y); clampFrameToViewport(frame) end end,
		resetPosition = function() frame.Position = entry.defaultPos; clampFrameToViewport(frame) end,
	}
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

local function getCharRoot(char) return char and char:FindFirstChild("HumanoidRootPart") end
local function getCharHum(char) return char and char:FindFirstChildOfClass("Humanoid") end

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

-- Fix lag tối ưu: luôn bật, xoá cây/hoa/lá/VFX/mảnh nổ vĩnh viễn, không nút nổi riêng
local fixLagConn = nil
local fixLagSweepRunning = false
local fixLagPurgeLoopRunning = false
local fixLagProcessed = setmetatable({}, { __mode = "k" })
local savedLighting = nil

local FOLIAGE_TOKENS = {
	"tree", "leaf", "leaves", "bush", "foliage", "flower", "flowers",
	"petal", "grass", "plant", "branch", "bark", "canopy", "vine",
	"shrub", "fern", "moss", "cay", "hoa", "la", "co"
}

local DEBRIS_TOKENS = {
	"debris", "rubble", "crater", "shard", "explosion", "blast",
	"smoke", "dust", "vfx", "effect", "fx", "shockwave", "sparks"
}

local function matchesToken(strLower, tokens)
	if not strLower or strLower == "" then return false end
	for _, tok in ipairs(tokens) do
		if strLower == tok
			or strLower:find("^" .. tok .. "[_%-%s%d]")
			or strLower:find("[_%-%s]" .. tok .. "$")
			or strLower:find("[_%-%s]" .. tok .. "[_%-%s%d]")
		then
			return true
		end
	end
	return false
end

local function isProtectedInstance(inst)
	local p = inst
	while p and p ~= workspace do
		if p == virtualFloorPart then return true end
		if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return true end
		if p:IsA("Camera") or p:IsA("SpawnLocation") then return true end
		p = p.Parent
	end
	return false
end

local function applySmoothGraphics()
	if not savedLighting then
		savedLighting = {
			GlobalShadows = Lighting.GlobalShadows,
			EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
			EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
			FogEnd = Lighting.FogEnd,
			Brightness = Lighting.Brightness,
		}
	end
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0
		Lighting.FogEnd = 100000
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") then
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
			terrain.WaterTransparency = 0.65
			terrain.Decoration = false
		end
	end)
	pcall(function()
		local renderSettings = settings() and (settings():FindFirstChildOfClass("RenderSettings") or settings().Rendering)
		if renderSettings and renderSettings.QualityLevel ~= nil then
			renderSettings.QualityLevel = Enum.QualityLevel.Level01
		end
	end)
end

local function purgeFoliageModel(model)
	if not model or not model.Parent or isProtectedInstance(model) then return end
	local ok = pcall(function()
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Transparency = 1
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
				d.CastShadow = false
			elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
				d.Enabled = false
			end
		end
		model:Destroy()
	end)
	if not ok then
		pcall(function() model.Parent = nil end)
	end
end

local function optimizeObjectForLag(obj)
	if not obj or not obj.Parent or fixLagProcessed[obj] then return end
	if isProtectedInstance(obj) then
		fixLagProcessed[obj] = true
		return
	end

	if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
		or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
		fixLagProcessed[obj] = true
		pcall(function()
			obj.Enabled = false
			if obj:IsA("ParticleEmitter") then obj.Rate = 0; obj:Clear() end
			obj:Destroy()
		end)
		return
	end

	if obj:IsA("Explosion") then
		fixLagProcessed[obj] = true
		pcall(function() obj.Visible = false; obj.BlastPressure = 0; obj:Destroy() end)
		return
	end

	local n = obj.Name:lower()
	local parent = obj.Parent
	local pn = parent and parent.Name:lower() or ""

	if obj:IsA("Model") and matchesToken(n, FOLIAGE_TOKENS) then
		fixLagProcessed[obj] = true
		purgeFoliageModel(obj)
		return
	end

	if obj:IsA("Decal") or obj:IsA("Texture") then
		if matchesToken(n, FOLIAGE_TOKENS) or matchesToken(n, DEBRIS_TOKENS) or matchesToken(pn, FOLIAGE_TOKENS) then
			fixLagProcessed[obj] = true
			pcall(function() obj:Destroy() end)
		end
		return
	end

	if obj:IsA("BasePart") then
		if matchesToken(n, FOLIAGE_TOKENS) or matchesToken(pn, FOLIAGE_TOKENS) then
			fixLagProcessed[obj] = true
			if parent and parent:IsA("Model") and parent ~= workspace and matchesToken(pn, FOLIAGE_TOKENS) then
				purgeFoliageModel(parent)
			else
				pcall(function()
					obj.Transparency = 1
					obj.CanCollide = false
					obj.CanTouch = false
					obj.CanQuery = false
					obj.CastShadow = false
					obj:Destroy()
				end)
			end
			return
		end

		if matchesToken(n, DEBRIS_TOKENS) or matchesToken(pn, DEBRIS_TOKENS) then
			fixLagProcessed[obj] = true
			pcall(function() obj:Destroy() end)
			return
		end

		fixLagProcessed[obj] = true
		pcall(function()
			obj.CastShadow = false
			if obj.Material == Enum.Material.Glass or obj.Material == Enum.Material.ForceField or obj.Material == Enum.Material.Neon then
				obj.Material = Enum.Material.SmoothPlastic
			end
		end)
	end
end

local function sweepWorkspaceOnce()
	if fixLagSweepRunning then return end
	fixLagSweepRunning = true
	task.spawn(function()
		local all = workspace:GetDescendants()
		for i = 1, #all do
			optimizeObjectForLag(all[i])
			if i % 250 == 0 then task.wait() end
		end
		fixLagSweepRunning = false
	end)
end

local function enforceAlwaysFixLag()
	fixLagConfig.enabled = true
	applySmoothGraphics()
	sweepWorkspaceOnce()
	if not fixLagConn then
		fixLagConn = workspace.DescendantAdded:Connect(function(desc)
			task.defer(optimizeObjectForLag, desc)
		end)
	end
	if not fixLagPurgeLoopRunning then
		fixLagPurgeLoopRunning = true
		task.spawn(function()
			while true do
				task.wait(4)
				for _, folderName in ipairs({ "Thrown", "Debris", "Effects", "VFX", "Map", "Foliage", "Trees" }) do
					local container = workspace:FindFirstChild(folderName)
					if container then
						for _, child in ipairs(container:GetChildren()) do
							if child:IsA("Model") and matchesToken(child.Name:lower(), FOLIAGE_TOKENS) then
								purgeFoliageModel(child)
							elseif folderName == "Debris" or folderName == "VFX" or folderName == "Effects" then
								pcall(function() child:Destroy() end)
							end
						end
					end
				end
			end
		end)
	end
end

enforceAlwaysFixLag()

local baseSpeedByHum = setmetatable({}, { __mode = "k" })
local walkspeedHumConn = nil

local function captureBaseWalkspeed(hum)
	if hum and not baseSpeedByHum[hum] then
		baseSpeedByHum[hum] = (type(hum.WalkSpeed) == "number" and hum.WalkSpeed > 0) and hum.WalkSpeed or 16
	end
end

local function applyWalkspeedNow()
	local hum = getCharHum(LocalPlayer.Character)
	if not hum or hum.Health <= 0 then return end
	captureBaseWalkspeed(hum)
	if walkspeedConfig.enabled then
		local targetSpeed = math.clamp(tonumber(walkspeedConfig.speed) or 16, 0, 300)
		if hum.WalkSpeed ~= targetSpeed then hum.WalkSpeed = targetSpeed end
	end
end

local function restoreOriginalWalkspeed()
	local hum = getCharHum(LocalPlayer.Character)
	if not hum then return end
	pcall(function()
		hum.PlatformStand = false
		hum.WalkSpeed = baseSpeedByHum[hum] or 16
	end)
end

local function setWalkspeedEnabled(on)
	walkspeedConfig.enabled = (on == true)
	if walkspeedConfig.enabled then applyWalkspeedNow() else restoreOriginalWalkspeed() end
	refreshAllFloatingButtons()
end

local function bindWalkspeedCharacter(char)
	if walkspeedHumConn then walkspeedHumConn:Disconnect(); walkspeedHumConn = nil end
	if not char then return end
	local hum = char:WaitForChild("Humanoid", 8)
	if not hum then return end
	captureBaseWalkspeed(hum)
	if walkspeedConfig.enabled then applyWalkspeedNow() end
	walkspeedHumConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if hum.Parent and hum.Health > 0 and walkspeedConfig.enabled then
			local targetSpeed = math.clamp(tonumber(walkspeedConfig.speed) or 16, 0, 300)
			if hum.WalkSpeed ~= targetSpeed then hum.WalkSpeed = targetSpeed end
		end
	end)
end
if LocalPlayer.Character then task.spawn(bindWalkspeedCharacter, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(char) task.wait(0.05); task.spawn(bindWalkspeedCharacter, char) end)

local fallenLockConnection = nil
local NAN_HEIGHT = tonumber("nan") or (math.huge - math.huge)
local function setFallenLockState(on)
	if fallenLockConnection then fallenLockConnection:Disconnect(); fallenLockConnection = nil end
	if on then
		pcall(function() workspace.FallenPartsDestroyHeight = NAN_HEIGHT end)
		fallenLockConnection = workspace:GetPropertyChangedSignal("FallenPartsDestroyHeight"):Connect(function()
			local h = workspace.FallenPartsDestroyHeight
			if h == h then pcall(function() workspace.FallenPartsDestroyHeight = NAN_HEIGHT end) end
		end)
	else
		pcall(function() workspace.FallenPartsDestroyHeight = -500 end)
	end
end
setFallenLockState(combatConfig.antiVoid)

local spawnLocationCache = {}
for _, v in ipairs(workspace:GetDescendants()) do
	if v:IsA("SpawnLocation") and v.CanCollide and v.Transparency < 1 then table.insert(spawnLocationCache, v) end
end
workspace.DescendantAdded:Connect(function(v)
	if v:IsA("SpawnLocation") and v.CanCollide and v.Transparency < 1 then table.insert(spawnLocationCache, v) end
end)

local deepY = -4000.2
local deepCFrame = CFrame.new(9, deepY, 9)
local surfaceVoidCFrame = CFrame.new(100, -506.8, 90)
local currentTargetPlayer, hideVoidRestoreCFrameValue, lastSafeCFramePos = nil, nil, nil
local lastTeleportTime, isRetryActive = 0, false
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true

local wallComboActive = false
local function triggerWallDesync(character, duration)
	if not combatConfig.wallComboAnywhere or wallComboActive or not character or not getCharRoot(character) then return end
	wallComboActive = true
	local start = tick()
	repeat
		local r = getCharRoot(character)
		if r then envTable.hkgwalldesync = { CFrame = r.CFrame * CFrame.new(0, -0.5, 0) * CFrame.Angles(math.rad(-90), 0, 0) } end
		task.wait()
	until tick() >= start + (duration or 0.6) or not combatConfig.wallComboAnywhere
	envTable.hkgwalldesync = nil
	wallComboActive = false
end

local function hookWallComboCharacter(character)
	if not character then return end
	character.AttributeChanged:Connect(function(attribute)
		if combatConfig.wallComboAnywhere and not wallComboActive and attribute == "Combo" and character:GetAttribute("Combo") == 5 then
			task.spawn(triggerWallDesync, character, 0.6)
		end
	end)
	character.DescendantAdded:Connect(function(desc)
		if combatConfig.wallComboAnywhere and desc:IsA("ObjectValue") and desc.Name:lower() == "wallcombo" then
			task.spawn(triggerWallDesync, character, desc:GetAttribute("DeleteMe") or 0.6)
		end
	end)
end
if LocalPlayer.Character then hookWallComboCharacter(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(newChar) envTable.hkgwalldesync = nil; wallComboActive = false; hookWallComboCharacter(newChar) end)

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

local function isCurrentTargetValid()
	if not currentTargetPlayer then return false end
	local ok, valid = pcall(function()
		if not currentTargetPlayer.Parent or not isPlayerAlive(currentTargetPlayer) then return false end
		local char = currentTargetPlayer.Character
		if not char or not char.Parent or not char:FindFirstChild("HumanoidRootPart") then return false end
		if combatConfig.targetMode == "lock" then return combatConfig.selected[currentTargetPlayer] == true end
		return true
	end)
	return ok and valid
end

local function acquireNewTarget(force)
	if not force and isCurrentTargetValid() then return currentTargetPlayer end
	local candidates = {}
	if combatConfig.targetMode == "lock" then
		for plr, on in pairs(combatConfig.selected) do
			if on and typeof(plr) == "Instance" and plr:IsA("Player") and isPlayerAlive(plr) then table.insert(candidates, plr) end
		end
		if #candidates == 0 then currentTargetPlayer = nil; return nil end
	else
		for _, p in ipairs(Players:GetPlayers()) do
			if isPlayerAlive(p) then table.insert(candidates, p) end
		end
	end
	if #candidates == 0 then currentTargetPlayer = nil; return nil end
	if combatConfig.targetMode == "nearest" then
		local myHRP = getCharRoot(LocalPlayer.Character)
		if myHRP then
			table.sort(candidates, function(a, b)
				local ra, rb = getCharRoot(a.Character), getCharRoot(b.Character)
				return (ra and (ra.Position - myHRP.Position).Magnitude or math.huge) < (rb and (rb.Position - myHRP.Position).Magnitude or math.huge)
			end)
		end
		currentTargetPlayer = candidates[1]
	else
		currentTargetPlayer = candidates[math.random(1, #candidates)]
	end
	return currentTargetPlayer
end

task.spawn(function()
	while task.wait(0.12) do
		if combatConfig.enabled and combatConfig.autoNextTarget and not isCurrentTargetValid() then acquireNewTarget(true) end
	end
end)

local function computeCombatPosAndLook(tP)
	local dist, h, mode = combatConfig.distance or 5, combatConfig.height or 1.5, combatConfig.mode or "behind"
	local basePos = tP.Position
	if mode == "orbit" then
		local t = tick() * (combatConfig.orbitSpeed or 5)
		return basePos + Vector3.new(math.cos(t) * dist, h, math.sin(t) * dist), basePos
	elseif mode == "down" then
		return basePos - Vector3.new(0, dist + 0.5, 0), basePos
	end
	return basePos - (tP.CFrame.LookVector * dist) + Vector3.new(0, h, 0), basePos
end

local setter = (type(sethiddenproperty) == "function" and sethiddenproperty)
	or (type(set_hidden_property) == "function" and set_hidden_property)
	or (type(set_hidden_prop) == "function" and set_hidden_prop) or nil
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

local AC = { Enabled = false, Offset = CFrame.new(0, 1.5, 5), TargetHRP = nil, MyHRP = nil, MyHum = nil, CharConn = nil, TargetPlayer = nil }
local function bindAttachChar(char)
	AC.MyHRP = char:WaitForChild("HumanoidRootPart", 5)
	AC.MyHum = char:WaitForChild("Humanoid", 5)
	if AC.MyHRP then setPhysRep(AC.MyHRP, nil) end
end
if LocalPlayer.Character then bindAttachChar(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(bindAttachChar)

local function attachTo(plr)
	if not plr or plr == LocalPlayer or (AC.TargetPlayer == plr and AC.Enabled) then return end
	if AC.CharConn then AC.CharConn:Disconnect(); AC.CharConn = nil end
	AC.TargetPlayer, AC.Enabled = plr, true
	AC.TargetHRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") or nil
	AC.CharConn = plr.CharacterAdded:Connect(function(c) task.wait(0.2); AC.TargetHRP = c:FindFirstChild("HumanoidRootPart") end)
	if hasSimRadius then pcall(function() setsimulationradius(100000, 100000) end) end
	if setter then pcall(setter, LocalPlayer, "MaximumSimulationRadius", 100000); pcall(setter, LocalPlayer, "SimulationRadius", 100000) end
end

local function detach()
	if not AC.Enabled then return end
	AC.Enabled, AC.TargetHRP, AC.TargetPlayer = false, nil, nil
	if AC.CharConn then AC.CharConn:Disconnect(); AC.CharConn = nil end
	if AC.MyHRP then
		setPhysRep(AC.MyHRP, nil)
		AC.MyHRP.CanCollide = true
		if AC.MyHum then AC.MyHum.PlatformStand = false; pcall(function() AC.MyHum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
	end
	if walkspeedConfig.enabled then applyWalkspeedNow() else restoreOriginalWalkspeed() end
end

-- Gom toàn bộ logic bám + wall desync + anti-void + walkspeed về 1 Heartbeat duy nhất
RunService.Heartbeat:Connect(function()
	local character = LocalPlayer.Character
	local root = getCharRoot(character)
	local hum = getCharHum(character)
	if not character or not root or not hum or hum.Health <= 0 then return end

	if walkspeedConfig.enabled then applyWalkspeedNow() end

	if envTable.hkgwalldesync and envTable.hkgwalldesync.CFrame then
		local originalCF, originalVel = root.CFrame, root.AssemblyLinearVelocity
		root.CFrame = envTable.hkgwalldesync.CFrame
		RunService.RenderStepped:Wait()
		root.CFrame = originalCF
		root.AssemblyLinearVelocity = originalVel
	end

	if combatConfig.antiVoid then
		local now = tick()
		raycastParams.FilterDescendantsInstances = { character }
		local pos, vel = root.Position, root.AssemblyLinearVelocity
		if pos.Y < -50 then
			virtualFloorPart.Position = Vector3.new(pos.X, pos.Y - 12, pos.Z)
		else
			virtualFloorPart.Position = Vector3.new(0, -50000, 0)
		end
		if (hum:GetState() == Enum.HumanoidStateType.Running or hum:GetState() == Enum.HumanoidStateType.Landed) and math.abs(vel.Y) < 10 and pos.Y > -85 then
			local groundCheck = workspace:Raycast(pos, Vector3.new(0, -15, 0), raycastParams)
			if groundCheck and groundCheck.Instance and groundCheck.Instance.CanCollide then lastSafeCFramePos = root.CFrame end
		end
		if (pos.Y < -85 or (vel.Y < -400 and pos.Y < 150)) and not combatConfig.hideVoid and (now - lastTeleportTime) > 0.4 then
			lastTeleportTime = now
			local targetCF = lastSafeCFramePos or (spawnLocationCache[1] and (spawnLocationCache[1].CFrame + Vector3.new(0, 5, 0))) or CFrame.new(0, 100, 0)
			root.CFrame = targetCF
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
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

	if combatConfig.enabled and isCurrentTargetValid() then
		local tP = currentTargetPlayer.Character.HumanoidRootPart
		local finalPos, lookAtPos = computeCombatPosAndLook(tP)
		if AC.Enabled then
			hum.PlatformStand = true
			root.CanCollide = false
			setPhysRep(root, tP)
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(finalPos, lookAtPos)
	end
end)

task.spawn(function()
	local lastTarget = nil
	while task.wait(0.15) do
		local sEnabled = combatConfig.enabled == true
		local sTarget = isCurrentTargetValid() and currentTargetPlayer or nil
		if sEnabled and sTarget and not combatConfig.hideVoid then
			if sTarget ~= lastTarget or not AC.Enabled then lastTarget = sTarget; attachTo(sTarget) end
		else
			if AC.Enabled then detach() end
			if not sEnabled then lastTarget = nil end
		end
	end
end)

local isInvisible, invisConnections = false, {}
local function applyTransparencyToPart(part)
	if not part:IsA("BasePart") or part.Name == "HumanoidRootPart" or part.Transparency == 1 or part.Name:lower():find("hitbox") then return end
	part.LocalTransparencyModifier = 0.5
	table.insert(invisConnections, part:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
		if isInvisible and part.LocalTransparencyModifier ~= 0.5 then part.LocalTransparencyModifier = 0.5 end
	end))
end
local function enableInvisible()
	if isInvisible or not LocalPlayer.Character then return end
	isInvisible = true
	for _, desc in ipairs(LocalPlayer.Character:GetDescendants()) do applyTransparencyToPart(desc) end
	table.insert(invisConnections, LocalPlayer.Character.DescendantAdded:Connect(function(d) if isInvisible then applyTransparencyToPart(d) end end))
end
local function disableInvisible()
	if not isInvisible then return end
	isInvisible = false
	for _, c in ipairs(invisConnections) do pcall(function() c:Disconnect() end) end
	table.clear(invisConnections)
	if LocalPlayer.Character then
		for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.LocalTransparencyModifier = 0 end
		end
	end
end
LocalPlayer.CharacterAdded:Connect(function(char) task.wait(0.1); if invisWanted then enableInvisible() end end)

local function setHideVoidState(on)
	combatConfig.hideVoid = (on == true)
	local rootPart = getCharRoot(LocalPlayer.Character)
	if combatConfig.hideVoid then
		if rootPart then hideVoidRestoreCFrameValue = rootPart.CFrame; rootPart.CFrame = deepCFrame; rootPart.AssemblyLinearVelocity = Vector3.zero end
	elseif rootPart then
		local restore = hideVoidRestoreCFrameValue; hideVoidRestoreCFrameValue = nil
		rootPart.CFrame = restore or CFrame.new(rootPart.Position.X, math.max(5, rootPart.Position.Y), rootPart.Position.Z)
		rootPart.AssemblyLinearVelocity = Vector3.zero
	end
	refreshAllFloatingButtons()
end

local function safeRunRemote(url, errKey, titleKey)
	local ok, err = pcall(function()
		local fn = loadstring(httpGet(url))
		if fn then fn() end
	end)
	if not ok then warn("[HKG] " .. tostring(err)); notify(L(titleKey), L(errKey)); return false end
	return true
end

local Info = Window:Tab({ Title = L("tabInfo"), Icon = "user-round" })
Info:Section({ Title = L("secProfile"), TextSize = 14 })
local avatarCard = Info:Paragraph({
	Title = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")",
	Desc = string.format(L("profileDesc"), LocalPlayer.UserId, LocalPlayer.AccountAge or 0, tostring(LocalPlayer.MembershipType):gsub("Enum%.MembershipType%.", "")),
	Image = PLAYER_THUMB_URL,
})
task.spawn(function()
	local img = getPlayerAvatar(LocalPlayer.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size420x420)
	if avatarCard and avatarCard.Set then pcall(function() avatarCard:Set({ Image = img }) end) end
end)
Info:Divider()
Info:Section({ Title = L("secStatusEnv"), TextSize = 14 })
local statusParagraph = Info:Paragraph({ Title = L("statusReadyTitle"), Desc = L("statusReadyDesc"), Image = "activity" })
local lightingParagraph = Info:Paragraph({ Title = L("lightingLoadingTitle"), Desc = L("lightingLoadingDesc"), Image = "sparkles" })
Info:Paragraph({ Title = L("versionTitle"), Desc = L("versionDesc"), Image = "shield" })

task.spawn(function()
	while Window do
		task.wait(2)
		local dt = RunService.RenderHeartbeat:Wait()
		local fps = math.floor(1 / math.max(dt or (1 / 60), 1 / 240))
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		local phase = (Lighting.ClockTime >= 6 and Lighting.ClockTime < 18) and L("dayPhase") or L("nightPhase")
		local shadow = Lighting.GlobalShadows and L("shadowsOn") or L("shadowsOff")
		pcall(function()
			statusParagraph:Set({ Title = string.format(L("statusLiveTitle"), phase), Desc = string.format(L("statusLiveDesc"), fps, ping, shadow) })
			lightingParagraph:Set({ Title = string.format(L("lightingLiveTitle"), Lighting.Brightness, Lighting.ClockTime), Desc = string.format(L("lightingLiveDesc"), Lighting.Ambient.R * 255, Lighting.Ambient.G * 255, Lighting.Ambient.B * 255, Lighting.ExposureCompensation) })
		end)
	end
end)

local Combat = Window:Tab({ Title = L("tabCombat"), Icon = "swords" })
Combat:Section({ Title = L("secCombat"), TextSize = 14 })

local isSyncingUI = false
local floatToggleControllers = {}

local function addFloat(parentTab, key, nameKey, getFn, setFn, refFn)
	local ctrl = registerFloatingFeature(key, function() return L(nameKey) end, getFn, function(v)
		setFn(v)
		local tgl = refFn()
		if tgl and tgl.Set then isSyncingUI = true; pcall(function() tgl:Set(v) end); isSyncingUI = false end
	end)
	floatToggleControllers[key] = ctrl
	parentTab:Toggle({
		Title = string.format(L("floatTogglePrefix"), L(nameKey)),
		Desc = string.format(L("floatToggleDesc"), L(nameKey)),
		Value = false,
		Callback = function(v) if not isSyncingUI then ctrl.setVisible(v == true) end end,
	})
end

local function setAttackState(on)
	combatConfig.enabled = (on == true)
	if combatConfig.enabled then currentTargetPlayer = nil; acquireNewTarget(true) else currentTargetPlayer = nil; detach() end
	refreshAllFloatingButtons()
end

attackToggle = Combat:Toggle({ Title = L("attackToggle"), Desc = L("attackDesc"), Value = false, Callback = function(v) if not isSyncingUI then setAttackState(v == true) end end })
addFloat(Combat, "attack", "attackToggle", function() return combatConfig.enabled end, setAttackState, function() return attackToggle end)

wallComboToggle = Combat:Toggle({ Title = L("wallComboToggle"), Desc = L("wallComboDesc"), Value = false, Callback = function(v) if not isSyncingUI then combatConfig.wallComboAnywhere = (v == true); refreshAllFloatingButtons() end end })
addFloat(Combat, "wallCombo", "wallComboToggle", function() return combatConfig.wallComboAnywhere end, function(v) combatConfig.wallComboAnywhere = v; refreshAllFloatingButtons() end, function() return wallComboToggle end)

local playerLabelToInstance = {}
local function getPlayerLockChoices()
	table.clear(playerLabelToInstance)
	local names = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Parent then
			local label = plr.DisplayName .. " (@" .. plr.Name .. ")"
			playerLabelToInstance[label] = plr
			table.insert(names, label)
		end
	end
	if #names == 0 then table.insert(names, L("lockListEmpty")) end
	return names
end

targetModeDropdown = Combat:Dropdown({
	Title = L("targetModeDropdown"), Desc = L("targetModeDesc"),
	Values = { L("tmRandom"), L("tmNearest"), L("tmLock") }, Value = L("tmRandom"),
	Callback = function(v)
		local s = type(v) == "table" and v[1] or v
		combatConfig.targetMode = (s == LOCALE.vi.tmNearest or s == LOCALE.en.tmNearest) and "nearest" or ((s == LOCALE.vi.tmLock or s == LOCALE.en.tmLock) and "lock" or "random")
		acquireNewTarget(true)
	end,
})
lockListDropdown = Combat:Dropdown({
	Title = L("lockListDropdown"), Desc = L("lockListDesc"), Values = getPlayerLockChoices(), Value = {}, Multi = true, AllowNone = true,
	Callback = function(list)
		table.clear(combatConfig.selected); table.clear(combatConfig.selectedUserIds)
		if type(list) == "table" then
			for _, lbl in ipairs(list) do
				local plr = playerLabelToInstance[lbl]
				if plr then combatConfig.selected[plr] = true; table.insert(combatConfig.selectedUserIds, plr.UserId) end
			end
		end
		if #combatConfig.selectedUserIds > 0 then combatConfig.targetMode = "lock" end
		acquireNewTarget(true)
	end,
})
attachModeDropdown = Combat:Dropdown({
	Title = L("attachModeDropdown"), Desc = L("attachModeDesc"),
	Values = { L("amBehind"), L("amOrbit"), L("amDown") }, Value = L("amBehind"),
	Callback = function(v)
		local s = type(v) == "table" and v[1] or v
		combatConfig.mode = (s == LOCALE.vi.amOrbit or s == LOCALE.en.amOrbit) and "orbit" or ((s == LOCALE.vi.amDown or s == LOCALE.en.amDown) and "down" or "behind")
	end,
})
distanceSlider = Combat:Slider({ Title = L("distanceSlider"), Desc = L("distanceDesc"), Step = 0.5, Value = { Min = 0, Max = 50, Default = 5 }, Callback = function(v) combatConfig.distance = tonumber(v) or 5 end })
heightSlider = Combat:Slider({ Title = L("heightSlider"), Desc = L("heightDesc"), Step = 0.5, Value = { Min = -20, Max = 20, Default = 1.5 }, Callback = function(v) combatConfig.height = tonumber(v) or 1.5 end })
orbitSpeedSlider = Combat:Slider({ Title = L("orbitSpeedSlider"), Desc = L("orbitSpeedDesc"), Step = 0.5, Value = { Min = 1, Max = 30, Default = 5 }, Callback = function(v) combatConfig.orbitSpeed = tonumber(v) or 5 end })

local TechTab = Window:Tab({ Title = L("tabTechHelp"), Icon = "sparkles" })
TechTab:Section({ Title = L("secTechHelp"), TextSize = 14 })
TechTab:Button({ Title = L("kingsTechTitle"), Desc = L("kingsTechDesc"), Callback = function() safeRunRemote("https://raw.githubusercontent.com/JairoShiLaBu/K1NGTechLatestVersion/refs/heads/main/Obfuscated.lua", "kingsTechErr", "kingsTechTitle") end })
TechTab:Button({ Title = L("kingsTechKeyTitle"), Desc = L("kingsTechKeyDesc"), Callback = function() notify(L("kingsTechTitle"), copyToClipboard(KING_TECH_KEY) and L("kingsTechKeyCopied") or L("kingsTechKeyFail")) end })
TechTab:Button({ Title = L("suppaTechTitle"), Desc = L("suppaTechDesc"), Callback = function() safeRunRemote("https://raw.githubusercontent.com/alanbeikers9/scripts-ofuzado-actualizado/refs/heads/main/tech%20supa.lua", "suppaTechErr", "suppaTechTitle") end })
local lethalUsed, lethalBtn
lethalBtn = TechTab:Button({
	Title = L("instantLethalUseLabel"), Desc = L("instantLethalDesc"),
	Callback = function()
		if lethalUsed then return end; lethalUsed = true
		pcall(function() if lethalBtn.SetTitle then lethalBtn:SetTitle(L("instantLethalUsedLabel")) end end)
		safeRunRemote("https://raw.githubusercontent.com/Cyborg883/InstantLethalRevamp/refs/heads/main/Protected_6977817281150270.lua", "instantLethalErr", "instantLethalTitle")
	end,
})
TechTab:Button({
	Title = L("instantTwistedTitle"), Desc = L("instantTwistedDesc"),
	Callback = function()
		local encoded = table.concat({ "aHR0cHM6Ly9yYXcuZ2l0aHVidXNlcmNvbnRlbnQuY29tL2xldHVh", "bmtpZXQwOTgxMjM0NS1jbXlrL1Rlc3RraWJhL3JlZnMvaGVhZHMv", "bWFpbi9lZGZhMzg1ZWY1YzQ3ZDNhLmx1YQ==" })
		local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		encoded = encoded:gsub("[^" .. b .. "=]", "")
		local url = (encoded:gsub(".", function(x)
			if x == "=" then return "" end
			local r, f = "", (b:find(x) - 1)
			for i = 6, 1, -1 do r = r .. (f % 2^i - f % 2^(i - 1) > 0 and "1" or "0") end
			return r
		end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
			if #x ~= 8 then return "" end
			local c = 0
			for i = 1, 8 do c = c + (x:sub(i, i) == "1" and 2^(8 - i) or 0) end
			return string.char(c)
		end))
		safeRunRemote(url, "instantTwistedErr", "instantTwistedTitle")
	end,
})

local Moveset = Window:Tab({ Title = L("tabMoveset"), Icon = "shirt" })
Moveset:Section({ Title = L("secMoveset"), TextSize = 14 })
Moveset:Button({ Title = L("ichoTitle"), Desc = L("ichoDesc"), Callback = function() safeRunRemote("https://raw.githubusercontent.com/sparksnaps/Ichigo-Moveset-TSB-W.I.P/refs/heads/main/Lua", "ichoRunErr", "ichoTitle") end })
Moveset:Button({ Title = L("gokuTitle"), Desc = L("gokuDesc"), Callback = function() safeRunRemote("https://raw.githubusercontent.com/NetlessScripter/THE-Script/refs/heads/main/Goku%20Finalized", "gokuRunErr", "gokuTitle") end })
Moveset:Button({ Title = L("nekoSukunaTitle"), Desc = L("nekoSukunaDesc"), Callback = function() safeRunRemote("https://raw.githubusercontent.com/sparksnaps/Fem-Sukuna/refs/heads/main/Lua", "nekoSukunaRunErr", "nekoSukunaTitle") end })
Moveset:Button({ Title = L("sansTitle"), Desc = L("sansDesc"), Callback = function() safeRunRemote("https://pastefy.app/EU9b4abX/raw", "sansRunErr", "sansTitle") end })

local Utility = Window:Tab({ Title = L("tabUtility"), Icon = "layers" })
Utility:Section({ Title = L("secUtility"), TextSize = 14 })

antiVoidToggle = Utility:Toggle({ Title = L("antiVoidToggle"), Desc = L("antiVoidDesc"), Value = true, Callback = function(v) if not isSyncingUI then combatConfig.antiVoid = (v == true); setFallenLockState(combatConfig.antiVoid); refreshAllFloatingButtons() end end })
addFloat(Utility, "antiVoid", "antiVoidToggle", function() return combatConfig.antiVoid end, function(v) combatConfig.antiVoid = v; setFallenLockState(v); refreshAllFloatingButtons() end, function() return antiVoidToggle end)

hideVoidToggle = Utility:Toggle({ Title = L("hideVoidToggle"), Desc = L("hideVoidDesc"), Value = false, Callback = function(v) if not isSyncingUI then setHideVoidState(v == true) end end })
addFloat(Utility, "hideVoid", "hideVoidToggle", function() return combatConfig.hideVoid end, setHideVoidState, function() return hideVoidToggle end)

invisibleToggle = Utility:Toggle({ Title = L("invisibleToggle"), Desc = L("invisibleDesc"), Value = false, Callback = function(v) if not isSyncingUI then invisWanted = (v == true); if invisWanted then enableInvisible() else disableInvisible() end; refreshAllFloatingButtons() end end })
addFloat(Utility, "invisible", "invisibleToggle", function() return invisWanted end, function(v) invisWanted = v; if v then enableInvisible() else disableInvisible() end; refreshAllFloatingButtons() end, function() return invisibleToggle end)

walkspeedToggle = Utility:Toggle({ Title = L("walkspeedToggle"), Desc = L("walkspeedDesc"), Value = false, Callback = function(v) if not isSyncingUI then setWalkspeedEnabled(v == true) end end })
addFloat(Utility, "walkspeed", "walkspeedToggle", function() return walkspeedConfig.enabled end, setWalkspeedEnabled, function() return walkspeedToggle end)
walkspeedSlider = Utility:Slider({ Title = L("walkspeedSlider"), Desc = L("walkspeedSliderDesc"), Step = 1, Value = { Min = 0, Max = 300, Default = 16 }, Callback = function(v) walkspeedConfig.speed = tonumber(v) or 16; applyWalkspeedNow() end })

-- Fix lag luôn bật, không có nút nổi riêng
fixLagToggle = Utility:Toggle({
	Title = L("fixLagToggle"), Desc = L("fixLagDesc"), Value = true,
	Callback = function()
		if isSyncingUI then return end
		isSyncingUI = true
		pcall(function() fixLagToggle:Set(true) end)
		isSyncingUI = false
		enforceAlwaysFixLag()
	end,
})

local Misc = Window:Tab({ Title = L("tabMisc"), Icon = "layout-grid" })
Misc:Section({ Title = L("secMisc"), TextSize = 14 })
Misc:Paragraph({ Title = L("miscTitle"), Desc = L("miscPlaceholder"), Image = "layout-grid" })

local Settings = Window:Tab({ Title = L("tabSettings"), Icon = "settings" })
Settings:Section({ Title = L("secConfig"), TextSize = 14 })

local function buildConfigPayload()
	return {
		combat = { enabled = combatConfig.enabled, hideVoid = combatConfig.hideVoid, mode = combatConfig.mode, targetMode = combatConfig.targetMode, distance = combatConfig.distance, height = combatConfig.height, orbitSpeed = combatConfig.orbitSpeed, antiVoid = combatConfig.antiVoid, wallComboAnywhere = combatConfig.wallComboAnywhere },
		walkspeed = { enabled = walkspeedConfig.enabled, speed = walkspeedConfig.speed },
		fixLag = { enabled = true },
		invisibleWanted = invisWanted,
		ui = { language = uiSettings.language, theme = uiSettings.theme, scalePercent = uiSettings.scalePercent, autoLoadConfig = uiSettings.autoLoadConfig },
	}
end

local function writeSavedConfig(payload)
	local encoded = HttpService:JSONEncode(payload)
	memoryConfigStore = encoded
	if type(writefile) == "function" then
		pcall(function()
			if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("HKG_Official_V2") then makefolder("HKG_Official_V2") end
			writefile(CONFIG_FILE_PATH, encoded)
		end)
	end
end

local function readSavedConfig()
	local raw = memoryConfigStore
	if type(isfile) == "function" and type(readfile) == "function" then
		pcall(function() if isfile(CONFIG_FILE_PATH) then raw = readfile(CONFIG_FILE_PATH) end end)
	end
	if not raw or raw == "" then return nil end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
	return ok and type(decoded) == "table" and decoded or nil
end

autoLoadToggle = Settings:Toggle({ Title = L("autoLoadToggle"), Desc = L("autoLoadDesc"), Value = false, Callback = function(v) uiSettings.autoLoadConfig = (v == true); writeSavedConfig(buildConfigPayload()) end })
saveConfigBtn = Settings:Button({ Title = L("saveConfigBtn"), Desc = L("saveConfigDesc"), Callback = function() writeSavedConfig(buildConfigPayload()); notify(L("windowTitle"), L("notifySaved")) end })
loadConfigBtn = Settings:Button({
	Title = L("loadConfigBtn"), Desc = L("loadConfigDesc"),
	Callback = function()
		local cfg = readSavedConfig()
		if not cfg then notify(L("windowTitle"), L("notifyNoConfig")); return end
		if type(cfg.walkspeed) == "table" then walkspeedConfig.speed = tonumber(cfg.walkspeed.speed) or 16; setWalkspeedEnabled(cfg.walkspeed.enabled == true) end
		if type(cfg.combat) == "table" then combatConfig.antiVoid = (cfg.combat.antiVoid ~= false); setFallenLockState(combatConfig.antiVoid); setHideVoidState(cfg.combat.hideVoid == true) end
		enforceAlwaysFixLag()
		notify(L("windowTitle"), L("notifyLoaded"))
	end,
})
resetConfigBtn = Settings:Button({
	Title = L("resetConfigBtn"), Desc = L("resetConfigDesc"),
	Callback = function()
		combatConfig.enabled, combatConfig.hideVoid, combatConfig.wallComboAnywhere = false, false, false
		combatConfig.distance, combatConfig.height, combatConfig.orbitSpeed, combatConfig.antiVoid = 5, 1.5, 5, true
		walkspeedConfig.enabled, walkspeedConfig.speed, invisWanted = false, 16, false
		setWalkspeedEnabled(false); disableInvisible(); setFallenLockState(true); setHideVoidState(false); enforceAlwaysFixLag()
		writeSavedConfig(buildConfigPayload())
		notify(L("windowTitle"), L("notifyReset"))
	end,
})

Settings:Divider()
Settings:Section({ Title = L("secAppearance"), TextSize = 14 })
themeDropdown = Settings:Dropdown({
	Title = L("themeDropdown"), Desc = L("themeDesc"),
	Values = { L("themePurple"), L("themeEmerald"), L("themeCrimson"), L("themeOcean") }, Value = L("themePurple"),
	Callback = function(v)
		local s = type(v) == "table" and v[1] or v
		uiSettings.theme = (s == LOCALE.vi.themeEmerald or s == LOCALE.en.themeEmerald) and "emerald"
			or ((s == LOCALE.vi.themeCrimson or s == LOCALE.en.themeCrimson) and "crimson"
			or ((s == LOCALE.vi.themeOcean or s == LOCALE.en.themeOcean) and "ocean" or "purple"))
		local spec = THEMES[uiSettings.theme]
		pcall(function() if WindUI.SetTheme then WindUI:SetTheme(spec.Name) end end)
		refreshAllFloatingButtons()
	end,
})
scaleSlider = Settings:Slider({
	Title = L("scaleSlider"), Desc = L("scaleDesc"), Step = 5, Value = { Min = 80, Max = 110, Default = 100 },
	Callback = function(v)
		local f = math.clamp(tonumber(v) or 100, 80, 110) / 100
		pcall(function() if Window.SetSize then Window:SetSize(UDim2.fromOffset(math.floor(BASE_WIDTH * f), math.floor(BASE_HEIGHT * f))) end end)
	end,
})

Settings:Divider()
Settings:Section({ Title = L("secLanguage"), TextSize = 14 })
languageDropdown = Settings:Dropdown({
	Title = L("languageDropdown"), Desc = L("languageDesc"), Values = { L("langVi"), L("langEn") }, Value = L("langVi"),
	Callback = function(v)
		local s = type(v) == "table" and v[1] or v
		uiSettings.language = (s == LOCALE.en.langEn) and "en" or "vi"
		refreshAllFloatingButtons()
		notify(L("windowTitle"), uiSettings.language == "en" and L("notifyLangEn") or L("notifyLangVi"))
	end,
})

local initialSaved = readSavedConfig()
if initialSaved and type(initialSaved.ui) == "table" and initialSaved.ui.autoLoadConfig == true then
	if type(initialSaved.walkspeed) == "table" then walkspeedConfig.speed = tonumber(initialSaved.walkspeed.speed) or 16; setWalkspeedEnabled(initialSaved.walkspeed.enabled == true) end
	if type(initialSaved.combat) == "table" then combatConfig.antiVoid = (initialSaved.combat.antiVoid ~= false); setFallenLockState(combatConfig.antiVoid); setHideVoidState(initialSaved.combat.hideVoid == true) end
end
enforceAlwaysFixLag()
Window:SelectTab(1)
