--[[
    Ketamine UI — key loader

    The library itself isn't published. This loader sends your access key to the
    Ketamine auth server, which returns the library only for a valid key.

    Usage:
        local Ketamine = loadstring(game:HttpGet("https://raw.githubusercontent.com/dnswire/ketamine-ui/main/loader.lua"))()

    With no key set, a key window opens: paste your key and press Continue. Once
    it's accepted, the window hands off to the Ketamine loading animation.
    Scripts can still skip the window with getgenv().KETAMINE_KEY = "KTM-...".

    Discord-locked keys: the window walks you through signing in with the Discord
    account linked to the key. A token saved as ketamine_trust.txt in your
    executor's folder skips that for 24 hours. "Remember this key" saves the key
    as ketamine_key.txt in the same folder.

    Only the key (and that token, if you have one) is sent. Nothing about you or
    your game is collected.
--]]

local BASE_URL   = "https://ketamine-ui.vercel.app"
local LINK_URL   = BASE_URL .. "/link.html"
local KEY_FILE   = "ketamine_key.txt"
local TRUST_FILE = "ketamine_trust.txt"

local HttpService  = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local Players      = game:GetService("Players")
local env = (typeof(getgenv) == "function" and getgenv()) or _G

local function fail(message)
	error("[Ketamine] " .. message, 0)
end

--============================================================================--
--  Executor helpers
--============================================================================--

local httpRequest = (typeof(syn) == "table" and syn.request)
	or (typeof(http) == "table" and http.request)
	or (typeof(http_request) == "function" and http_request)
	or (typeof(request) == "function" and request)
	or (typeof(fluxus) == "table" and fluxus.request)
if typeof(httpRequest) ~= "function" then
	fail("your executor has no request() function, which is needed to check your key")
end

local clipboard = (typeof(setclipboard) == "function" and setclipboard)
	or (typeof(toclipboard) == "function" and toclipboard)
	or (typeof(setrbxclipboard) == "function" and setrbxclipboard)
local canFiles = typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"

local function readFile(name)
	if not canFiles then return nil end
	local ok, value = pcall(function() return isfile(name) and readfile(name) or nil end)
	if ok and type(value) == "string" and #value > 0 then return value end
	return nil
end
local function writeFile(name, data)
	if canFiles then pcall(writefile, name, data) end
end
local function deleteFile(name)
	if canFiles and typeof(delfile) == "function" then pcall(function() if isfile(name) then delfile(name) end end) end
end
local function copy(text)
	return clipboard ~= nil and (pcall(clipboard, text)) or false
end

--============================================================================--
--  Talking to the auth server
--============================================================================--

local function post(path, payload)
	local ok, response = pcall(httpRequest, {
		Url = BASE_URL .. path,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode(payload),
	})
	if not ok or type(response) ~= "table" then return 0, "couldn't reach the auth server", {} end
	return tonumber(response.StatusCode) or 0, tostring(response.Body or ""), response.Headers or {}
end

local function header(headers, name)
	for k, v in pairs(headers) do
		if string.lower(tostring(k)) == name then return v end
	end
	return nil
end

local function explain(status, body)
	if status == 401 then return "That key isn't valid." end
	if status == 403 then
		if body == "key expired" then return "That key has expired." end
		if body == "key revoked" then return "That key has been revoked." end
		if body:find("link your Discord", 1, true) then return "Link your Discord to this key first (Link Discord below)." end
		return body
	end
	if status == 404 then return "Verification expired. Try again." end
	if status == 429 then return "Too many attempts. Wait a minute." end
	if status == 0 then return "Couldn't reach the server. Check your connection." end
	return "Server error (" .. tostring(status) .. "). Try again."
end

-- Checks a key. ui (optional) gets onVerify(url) and isCancelled() for Discord-locked keys.
-- Returns true, librarySource  or  false, message
local function checkKey(key, ui)
	local status, body = post("/api/load", { key = key, trust = readFile(TRUST_FILE) })
	if status == 200 then return true, body end
	if status ~= 428 then return false, explain(status, body) end

	local info = HttpService:JSONDecode(body)
	if ui and ui.onVerify then ui.onVerify(info.verify_url) else
		copy(info.verify_url)
		print("[Ketamine] Verify with Discord to continue: " .. tostring(info.verify_url))
	end
	local deadline = os.clock() + (tonumber(info.expires_in) or 300)
	while os.clock() < deadline do
		task.wait(2)
		if ui and ui.isCancelled and ui.isCancelled() then return false, "cancelled" end
		local s, b, headers = post("/api/verify", { key = key, code = info.code })
		if s == 200 then
			local trust = header(headers, "x-ketamine-trust")
			if trust then writeFile(TRUST_FILE, trust) end
			return true, b
		elseif s == 403 then
			return false, "That Discord account doesn't own this key."
		elseif s ~= 202 then
			return false, explain(s, b)
		end
	end
	return false, "Verification timed out. Try again."
end

local function run(source)
	local chunk, compileErr = loadstring(source)
	if not chunk then fail("the library failed to load: " .. tostring(compileErr)) end
	return chunk()
end

--============================================================================--
--  Key window
--============================================================================--

local C = {
	shell = Color3.fromRGB(10, 10, 12), card = Color3.fromRGB(19, 19, 23), input = Color3.fromRGB(9, 9, 11),
	elev = Color3.fromRGB(27, 27, 33), hover = Color3.fromRGB(36, 36, 44), border = Color3.fromRGB(48, 48, 58),
	subtle = Color3.fromRGB(34, 34, 41), text = Color3.fromRGB(244, 244, 247), text2 = Color3.fromRGB(176, 176, 188),
	muted = Color3.fromRGB(134, 134, 148), accent = Color3.fromRGB(94, 234, 212), ok = Color3.fromRGB(74, 222, 128),
	bad = Color3.fromRGB(251, 113, 133), discord = Color3.fromRGB(88, 101, 242),
}

-- Tabler icons (MIT) from the Molto registry: { spritesheet, x, y }
local SHEETS = {
	"rbxassetid://110003049542328", "rbxassetid://73369589615016",
	"rbxassetid://90108085132184",  "rbxassetid://84797897423859",
}
local ICONS = {
	key = { 3, 225, 425 }, discord = { 1, 675, 375 }, copy = { 2, 150, 600 }, check = { 1, 850, 900 },
	x = { 4, 650, 875 }, alert = { 1, 225, 75 }, spinner = { 3, 725, 125 },
}

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do inst[k] = v end
	if parent then inst.Parent = parent end
	return inst
end
local function corner(parent, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, parent) end
local function stroke(parent, color) return new("UIStroke", { Color = color, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent) end
local function icon(parent, name, size, color)
	local spec = ICONS[name]
	return new("ImageLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size),
		Image = SHEETS[spec[1]], ImageRectOffset = Vector2.new(spec[2], spec[3]), ImageRectSize = Vector2.new(24, 24),
		ImageColor3 = color,
	}, parent)
end
local function tween(inst, time, props, style)
	local t = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function guiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local ok = pcall(function()
		local probe = Instance.new("Folder")
		probe.Parent = game:GetService("CoreGui")
		probe:Destroy()
	end)
	if ok then return game:GetService("CoreGui") end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function keyWindow(prefill, initialMessage)
	local gui = new("ScreenGui", { Name = "KetamineKeyPrompt", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	gui.Parent = guiParent()

	local card = new("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 252),
		BackgroundColor3 = C.card, GroupTransparency = 1,
	}, gui)
	corner(card, 14)
	stroke(card, C.border)
	local scale = new("UIScale", { Scale = 0.94 }, card)
	-- accent hairline along the top edge
	local hair = new("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, card)
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1) }) }, hair)

	-- Header
	local tile = new("Frame", { Position = UDim2.fromOffset(20, 20), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = C.accent, BackgroundTransparency = 0.88 }, card)
	corner(tile, 9)
	local tileIcon = icon(tile, "key", 18, C.accent)
	tileIcon.AnchorPoint = Vector2.new(0.5, 0.5); tileIcon.Position = UDim2.fromScale(0.5, 0.5)
	new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(68, 20), Size = UDim2.new(1, -110, 0, 18),
		Text = "Ketamine", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSansBold, TextSize = 16, TextColor3 = C.text }, card)
	local subtitle = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(68, 39), Size = UDim2.new(1, -110, 0, 16),
		Text = "Enter your access key", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSans, TextSize = 13, TextColor3 = C.muted }, card)
	local closeBtn = new("TextButton", { AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 18),
		Size = UDim2.fromOffset(26, 26), BackgroundColor3 = C.elev }, card)
	corner(closeBtn, 7)
	local closeIcon = icon(closeBtn, "x", 12, C.text2)
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5); closeIcon.Position = UDim2.fromScale(0.5, 0.5)

	-- Key view
	local keyView = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 1, -72) }, card)
	local box = new("TextBox", {
		Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -40, 0, 36), BackgroundColor3 = C.input,
		Text = prefill or "", PlaceholderText = "KTM-...", PlaceholderColor3 = C.muted, ClearTextOnFocus = false,
		Font = Enum.Font.RobotoMono, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
	}, keyView)
	corner(box, 8)
	local boxStroke = stroke(box, C.border)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, box)

	local remember = canFiles
	local rememberBtn = new("TextButton", { AutoButtonColor = false, Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 46),
		Size = UDim2.fromOffset(170, 18), Visible = canFiles }, keyView)
	local check = new("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(0, 1), BackgroundColor3 = C.accent }, rememberBtn)
	corner(check, 4)
	local checkStroke = stroke(check, C.border)
	local checkIcon = icon(check, "check", 12, C.shell)
	checkIcon.AnchorPoint = Vector2.new(0.5, 0.5); checkIcon.Position = UDim2.fromScale(0.5, 0.5)
	new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 1, 0),
		Text = "Remember this key", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSans, TextSize = 13, TextColor3 = C.text2 }, rememberBtn)
	local function paintRemember()
		check.BackgroundColor3 = remember and C.accent or C.input
		checkIcon.Visible = remember
		checkStroke.Color = remember and C.accent or C.border
	end
	paintRemember()
	rememberBtn.MouseButton1Click:Connect(function() remember = not remember; paintRemember() end)

	local status = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 70), Size = UDim2.new(1, -40, 0, 18),
		Text = initialMessage or "", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSans, TextSize = 13,
		TextColor3 = C.bad, TextTruncate = Enum.TextTruncate.AtEnd }, keyView)

	local continueBtn = new("TextButton", { AutoButtonColor = false, Text = "", Position = UDim2.fromOffset(20, 96), Size = UDim2.new(1, -40, 0, 36),
		BackgroundColor3 = C.accent }, keyView)
	corner(continueBtn, 8)
	local continueLbl = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "Continue",
		Font = Enum.Font.BuilderSansBold, TextSize = 14, TextColor3 = C.shell }, continueBtn)
	local spinner = icon(continueBtn, "spinner", 16, C.shell)
	spinner.AnchorPoint = Vector2.new(0.5, 0.5); spinner.Position = UDim2.new(0.5, -44, 0.5, 0); spinner.Visible = false

	local linkBtn = new("TextButton", { AutoButtonColor = false, Text = "", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 142), Size = UDim2.fromOffset(120, 18) }, keyView)
	local linkIcon = icon(linkBtn, "discord", 14, C.muted)
	linkIcon.AnchorPoint = Vector2.new(0, 0.5); linkIcon.Position = UDim2.new(0, 4, 0.5, 0)
	local linkLbl = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 1, 0),
		Text = "Link Discord", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSans, TextSize = 12, TextColor3 = C.muted }, linkBtn)

	-- Discord verify view
	local verifyView = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 1, -72), Visible = false }, card)
	local vIcon = icon(verifyView, "discord", 28, C.discord)
	vIcon.AnchorPoint = Vector2.new(0.5, 0); vIcon.Position = UDim2.new(0.5, 0, 0, 2)
	new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 38), Size = UDim2.new(1, -40, 0, 36), TextWrapped = true,
		Text = "Open the link in your browser and sign in with the Discord account linked to this key.",
		Font = Enum.Font.BuilderSans, TextSize = 13, TextColor3 = C.text2 }, verifyView)
	local copyBtn = new("TextButton", { AutoButtonColor = false, Text = "", Position = UDim2.fromOffset(20, 84), Size = UDim2.new(0.5, -24, 0, 34),
		BackgroundColor3 = C.discord }, verifyView)
	corner(copyBtn, 8)
	local copyIcon = icon(copyBtn, "copy", 14, C.text)
	copyIcon.AnchorPoint = Vector2.new(0, 0.5); copyIcon.Position = UDim2.new(0, 14, 0.5, 0)
	local copyLbl = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -40, 1, 0),
		Text = "Copy link", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSansBold, TextSize = 13, TextColor3 = C.text }, copyBtn)
	local cancelBtn = new("TextButton", { AutoButtonColor = false, Text = "Cancel", Position = UDim2.new(0.5, 4, 0, 84), Size = UDim2.new(0.5, -24, 0, 34),
		BackgroundColor3 = C.elev, Font = Enum.Font.BuilderSansBold, TextSize = 13, TextColor3 = C.text }, verifyView)
	corner(cancelBtn, 8)
	stroke(cancelBtn, C.border)
	local waitIcon = icon(verifyView, "spinner", 14, C.muted)
	waitIcon.AnchorPoint = Vector2.new(0, 0.5); waitIcon.Position = UDim2.new(0.5, -72, 0, 142)
	new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, -52, 0, 142), Size = UDim2.fromOffset(140, 16),
		Text = "Waiting for Discord...", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSans, TextSize = 12, TextColor3 = C.muted }, verifyView)

	-- Behaviour
	local busy, result, verifyUrl, cancelled, closed = false, nil, nil, false, false
	local spin = RunService.RenderStepped:Connect(function(dt)
		spinner.Rotation = (spinner.Rotation + dt * 360) % 360
		waitIcon.Rotation = (waitIcon.Rotation + dt * 360) % 360
	end)

	local function setStatus(text, color) status.Text = text or ""; status.TextColor3 = color or C.bad end
	local function shake()
		local base = card.Position
		for _, dx in ipairs({ -8, 7, -5, 3, 0 }) do
			card.Position = UDim2.new(base.X.Scale, base.X.Offset + dx, base.Y.Scale, base.Y.Offset)
			task.wait(0.04)
		end
		card.Position = base
	end
	local function setBusy(on)
		busy = on
		spinner.Visible = on
		continueLbl.Text = on and "Checking..." or "Continue"
		box.TextEditable = not on
	end
	local function showVerify(url)
		verifyUrl = url
		cancelled = false
		subtitle.Text = "Verify with Discord"
		keyView.Visible = false
		verifyView.Visible = true
		copyLbl.Text = copy(url) and "Link copied" or "Copy link"
		print("[Ketamine] Verify with Discord: " .. tostring(url))
	end
	local function showKeyView()
		subtitle.Text = "Enter your access key"
		verifyView.Visible = false
		keyView.Visible = true
	end

	local function submit()
		if busy or closed then return end
		local key = string.gsub(box.Text, "^%s*(.-)%s*$", "%1")
		if key == "" then setStatus("Paste your key first."); task.spawn(shake); return end
		setStatus("")
		setBusy(true)
		local ok, res = checkKey(key, { onVerify = showVerify, isCancelled = function() return cancelled or closed end })
		setBusy(false)
		if closed then return end
		if ok then
			if remember then writeFile(KEY_FILE, key) else deleteFile(KEY_FILE) end
			result = res
		else
			showKeyView()
			if res ~= "cancelled" then
				setStatus(res)
				task.spawn(shake)
				if res:find("isn't valid", 1, true) or res:find("revoked", 1, true) or res:find("expired", 1, true) then deleteFile(KEY_FILE) end
			end
		end
	end

	continueBtn.MouseButton1Click:Connect(function() task.spawn(submit) end)
	box.FocusLost:Connect(function(enter) if enter then task.spawn(submit) end end)
	copyBtn.MouseButton1Click:Connect(function() if verifyUrl then copyLbl.Text = copy(verifyUrl) and "Link copied" or "Copy failed" end end)
	cancelBtn.MouseButton1Click:Connect(function() cancelled = true; showKeyView(); setStatus("Verification cancelled.", C.muted) end)
	linkBtn.MouseButton1Click:Connect(function() linkLbl.Text = copy(LINK_URL) and "Link copied" or LINK_URL end)
	closeBtn.MouseButton1Click:Connect(function() closed = true end)
	for _, b in ipairs({ continueBtn, copyBtn, cancelBtn, closeBtn }) do
		local base = b.BackgroundColor3
		b.MouseEnter:Connect(function() b.BackgroundColor3 = base:Lerp(Color3.new(1, 1, 1), 0.1) end)
		b.MouseLeave:Connect(function() b.BackgroundColor3 = base end)
	end
	box.Focused:Connect(function() boxStroke.Color = C.accent end)
	box.FocusLost:Connect(function() boxStroke.Color = C.border end)

	-- Entrance
	tween(card, 0.35, { GroupTransparency = 0 })
	tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	if prefill and prefill ~= "" then task.spawn(submit) else pcall(function() box:CaptureFocus() end) end

	while not result and not closed do task.wait(0.05) end

	if result then
		-- Success: show a check, then fade out so the Ketamine splash takes over
		continueBtn.BackgroundColor3 = C.ok
		continueLbl.Text = "Welcome"
		spinner.Visible = false
		subtitle.Text = "Key accepted"
		tileIcon.Image = SHEETS[ICONS.check[1]]; tileIcon.ImageRectOffset = Vector2.new(ICONS.check[2], ICONS.check[3])
		task.wait(0.45)
		tween(card, 0.3, { GroupTransparency = 1 })
		tween(scale, 0.3, { Scale = 0.96 })
		task.wait(0.32)
	else
		tween(card, 0.2, { GroupTransparency = 1 })
		task.wait(0.22)
	end
	spin:Disconnect()
	gui:Destroy()
	if not result then fail("key window closed") end
	return result
end

--============================================================================--
--  Main
--============================================================================--

-- A key set in the script loads without the window (the window opens only if it fails)
local scriptKey = env.KETAMINE_KEY
if type(scriptKey) == "string" and scriptKey ~= "" and not scriptKey:find("PASTE", 1, true) then
	local status, body = post("/api/load", { key = scriptKey, trust = readFile(TRUST_FILE) })
	if status == 200 then return run(body) end
	if status == 428 then return run(keyWindow(scriptKey)) end
	return run(keyWindow(scriptKey, explain(status, body)))
end

-- Otherwise: the key window, pre-filled (and auto-checked) with a remembered key
return run(keyWindow(readFile(KEY_FILE)))
