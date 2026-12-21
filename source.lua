--============================================================================--
--  KETAMINE UI FRAMEWORK v3.9.1 — Roblox Luau
--  Monochrome Obsidian + Liquid Glass Edition
--
--  Features:
--    • Obsidian palette with signature Clinical Mint accent (live customizable)
--    • Liquid Glass uses cool surface tints and a soft rim, without scene blur.
--    • Monoline skeletal-formula logo of ketamine (C13H16ClNO), drawn from
--      real hexagon geometry, with a bond-by-bond draw-in on the splash
--    • Spacious 780x540 layout with dedicated Left Sidebar navigation
--    • Default open/close keybind: K (automatically ignored while typing)
--    • Modular Interactive ESP Preview Studio (Box/Corners/Fill, Chams,
--      Skeleton, Health/Armor Bars, Name/Distance/Weapon, Tracers, Head Dot,
--      Flags + RegisterLayer API to integrate any custom ESP)
--    • Full Config Manager (Flag registry, JSON Export/Import, Clipboard,
--      Save/Load/Overwrite/Delete with executor filesystem + memory fallback)
--    • Single unified RunService.RenderStepped 60fps lerp animation engine
--============================================================================--

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local HttpService      = game:GetService("HttpService")
local TextService      = game:GetService("TextService")
local GuiService       = game:GetService("GuiService")
local CoreGui          = game:GetService("CoreGui")

local Ketamine = {
	Name    = "Ketamine",
	Version = "3.9.1",
	Author  = "Ketamine UI",
}

-- Attribution. Stored as byte codes so a find-and-replace on the name doesn't strip it.
-- MIT licence: keep this credit when you reuse or modify the library.
local CREDIT = string.char(table.unpack({ 75, 101, 116, 97, 109, 105, 110, 101, 32, 85, 73, 32, 194, 183, 32, 100, 110, 115, 119, 105, 114, 101 }))
local CREDIT_URL = string.char(table.unpack({ 103, 105, 116, 104, 117, 98, 46, 99, 111, 109, 47, 100, 110, 115, 119, 105, 114, 101, 47, 107, 101, 116, 97, 109, 105, 110, 101, 45, 117, 105 }))
Ketamine.Credit = CREDIT .. " · " .. CREDIT_URL

--============================================================================--
--  Monochrome Obsidian Default Design Tokens
--============================================================================--

Ketamine.DefaultTheme = {
	-- Pure Neutral Carbon Surfaces
	Shell         = Color3.fromRGB(10, 10, 12),    -- #0A0A0C
	Sidebar       = Color3.fromRGB(14, 14, 17),    -- #0E0E11
	Card          = Color3.fromRGB(19, 19, 23),    -- #131317
	Input         = Color3.fromRGB(9, 9, 11),      -- #09090B
	Elevated      = Color3.fromRGB(27, 27, 33),    -- #1B1B21
	Hover         = Color3.fromRGB(36, 36, 44),    -- #24242C
	NavActive     = Color3.fromRGB(25, 25, 31),    -- #19191F

	-- Borders
	BorderSubtle  = Color3.fromRGB(34, 34, 41),    -- #222229
	BorderDefault = Color3.fromRGB(48, 48, 58),    -- #30303A
	NavBorder     = Color3.fromRGB(54, 54, 66),    -- #363642

	-- Indigo
	Accent        = Color3.fromRGB(145, 151, 255), -- #9197FF
	AccentDeep    = Color3.fromRGB(109, 114, 199),
	Success       = Color3.fromRGB(74, 222, 128),  -- #4ADE80
	Warning       = Color3.fromRGB(251, 191, 36),  -- #FBBF24
	Danger        = Color3.fromRGB(244, 63, 94),   -- #F43F5E
	DangerText    = Color3.fromRGB(251, 113, 133), -- #FB7185
	DangerBg      = Color3.fromRGB(36, 20, 26),    -- #24141A
	DangerBorder  = Color3.fromRGB(74, 35, 48),    -- #4A2330

	-- Crisp High-DPI Modern Typography (BuilderSans + RobotoMono)
	TextPrimary   = Color3.fromRGB(244, 244, 247), -- #F4F4F7
	TextSecondary = Color3.fromRGB(197, 199, 211),
	TextMuted     = Color3.fromRGB(161, 165, 183),

	-- Header shares the shell plane. Navigation stays opaque.
	GlassTint     = Color3.fromRGB(48, 58, 76),
	GlassLight    = Color3.fromRGB(213, 228, 249),
	GlassRim      = Color3.fromRGB(106, 116, 137),
	GlassTransparency = 0.25, -- maximum scene contribution at the lowest setting
	CardTransparency  = 0.32, -- fraction of shell transparency applied to a card
	WidgetTransparency = 0.55, -- fraction of shell transparency applied to fields
	Shadow        = Color3.fromRGB(2, 3, 7),

	FontRegular   = Enum.Font.BuilderSans,
	FontMedium    = Enum.Font.BuilderSansMedium,
	FontSemiBold  = Enum.Font.BuilderSansBold,
	FontMono      = Enum.Font.RobotoMono,

	AnimSpeed     = 14,
}

-- Built-in base themes: pass Theme = "Midnight" (or a table of overrides) to CreateWindow
Ketamine.Themes = {
	Obsidian = {},
	Indigo = { Accent = Ketamine.DefaultTheme.Accent },
	Arctic = { Accent = Color3.fromRGB(133, 220, 255), GlassTint = Color3.fromRGB(45, 61, 78) },
	Rose = { Accent = Color3.fromRGB(255, 143, 177), GlassTint = Color3.fromRGB(58, 39, 53) },
	Midnight = {
		Shell = Color3.fromRGB(9, 11, 18),    Sidebar = Color3.fromRGB(12, 15, 24),   Card = Color3.fromRGB(16, 20, 31),
		Input = Color3.fromRGB(8, 10, 16),    Elevated = Color3.fromRGB(24, 29, 44),  Hover = Color3.fromRGB(32, 39, 58),
		NavActive = Color3.fromRGB(21, 26, 40),
		BorderSubtle = Color3.fromRGB(30, 36, 54), BorderDefault = Color3.fromRGB(43, 51, 74), NavBorder = Color3.fromRGB(52, 62, 90),
		Accent = Color3.fromRGB(96, 165, 250),
	},
	Graphite = {
		Shell = Color3.fromRGB(22, 22, 25),   Sidebar = Color3.fromRGB(27, 27, 31),   Card = Color3.fromRGB(33, 33, 38),
		Input = Color3.fromRGB(19, 19, 22),   Elevated = Color3.fromRGB(43, 43, 49),  Hover = Color3.fromRGB(53, 53, 60),
		NavActive = Color3.fromRGB(40, 40, 46),
		BorderSubtle = Color3.fromRGB(47, 47, 54), BorderDefault = Color3.fromRGB(62, 62, 71), NavBorder = Color3.fromRGB(72, 72, 82),
		Accent = Color3.fromRGB(251, 191, 36),
	},
}

-- Preset palette
local ACCENT_PRESETS = {
	Color3.fromRGB(94, 234, 212),  -- Clinical Mint
	Color3.fromRGB(238, 238, 242), -- Monochrome Platinum
	Ketamine.DefaultTheme.Accent,
	Color3.fromRGB(167, 139, 250), -- Soft Violet
	Color3.fromRGB(251, 113, 133), -- Rose
	Color3.fromRGB(251, 191, 36),  -- Amber
}

--============================================================================--
--  Utilities (Math, Color, Keycodes, Instances, Filesystem)
--============================================================================--

local function lerp(a, b, t)
	return a + (b - a) * math.clamp(t, 0, 1)
end

local function easeOutCubic(t)
	t = math.clamp(t, 0, 1)
	return 1 - (1 - t) ^ 3
end

-- Exponential response across frame rates. A one-second step requests an instant update.
local function damp(value, goal, dt, rate)
	if dt >= 1 then return goal end
	local nextValue = goal + (value - goal) * math.exp(-dt * math.max(rate, 0))
	return math.abs(nextValue - goal) < 0.0001 and goal or nextValue
end

local function easeOutBack(t, overshoot)
	t = math.clamp(t, 0, 1)
	local c1 = overshoot or 1.2
	local c3 = c1 + 1
	return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end

local function easeInOutCubic(t)
	t = math.clamp(t, 0, 1)
	return t < 0.5 and 4 * t ^ 3 or 1 - (-2 * t + 2) ^ 3 / 2
end

local function easeInCubic(t)
	t = math.clamp(t, 0, 1)
	return t ^ 3
end

local function darkenColor(c, factor)
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, math.clamp(s * 1.05, 0, 1), math.clamp(v * factor, 0, 1))
end

local function colorToHex(c)
	return string.format("#%02X%02X%02X",
		math.floor(math.clamp(c.R * 255, 0, 255) + 0.5),
		math.floor(math.clamp(c.G * 255, 0, 255) + 0.5),
		math.floor(math.clamp(c.B * 255, 0, 255) + 0.5)
	)
end

local function hexToColor(hex)
	if type(hex) ~= "string" then return nil end
	hex = hex:gsub("#", ""):gsub("%s+", "")
	if #hex ~= 6 then return nil end
	local r = tonumber(hex:sub(1, 2), 16)
	local g = tonumber(hex:sub(3, 4), 16)
	local b = tonumber(hex:sub(5, 6), 16)
	if not (r and g and b) then return nil end
	return Color3.fromRGB(r, g, b)
end

local function formatKeyName(keyCode)
	if typeof(keyCode) ~= "EnumItem" then return tostring(keyCode) end
	local map = {
		RightShift   = "RShift",
		LeftShift    = "LShift",
		RightControl = "RCtrl",
		LeftControl  = "LCtrl",
		RightAlt     = "RAlt",
		LeftAlt      = "LAlt",
		Insert       = "Ins",
		Delete       = "Del",
		Backspace    = "Bksp",
		Escape       = "Esc",
	}
	return map[keyCode.Name] or keyCode.Name
end

local function resolveKeyCode(name)
	if typeof(name) == "EnumItem" then return name end
	if type(name) == "string" then
		local ok, kc = pcall(function() return Enum.KeyCode[name] end)
		if ok and kc then return kc end
	end
	return nil
end

--============================================================================--
--  Fonts: Enum.Font, Font objects, preset names and Creator Store asset IDs
--============================================================================--

-- Presets map a friendly name to anything resolveFontFamily understands.
-- Every entry here is a Roblox built-in font, so it always loads.
Ketamine.Fonts = {
	-- Interface (sans-serif)
	["Builder Sans"]  = Enum.Font.BuilderSans,
	["Gotham"]        = Enum.Font.Gotham,
	["Source Sans"]   = Enum.Font.SourceSans,
	["Roboto"]        = Enum.Font.Roboto,
	["Ubuntu"]        = Enum.Font.Ubuntu,
	["Nunito"]        = Enum.Font.Nunito,
	["Arimo"]         = Enum.Font.Arimo,
	["Titillium Web"] = Enum.Font.TitilliumWeb,
	["Josefin Sans"]  = Enum.Font.JosefinSans,
	["Jura"]          = Enum.Font.Jura,
	["Michroma"]      = Enum.Font.Michroma,
	-- Monospace (code)
	["Roboto Mono"]   = Enum.Font.RobotoMono,
	["Inconsolata"]   = Enum.Font.Code,
	-- Add Creator Store fonts by asset ID, e.g.:
	-- Ketamine.Fonts["JetBrains Mono"] = 1234567890
}

-- Resolve a font spec to a FontFace family string (or nil if unknown)
local function resolveFontFamily(spec, depth)
	depth = depth or 0
	if depth > 4 or spec == nil then return nil end
	local kind = typeof(spec)
	if kind == "Font" then return spec.Family end
	if kind == "EnumItem" then
		local ok, f = pcall(Font.fromEnum, spec)
		return ok and f and f.Family or nil
	end
	if kind == "number" then return "rbxassetid://" .. tostring(math.floor(tonumber(spec) or 0)) end
	if kind == "string" then
		if Ketamine.Fonts[spec] ~= nil and Ketamine.Fonts[spec] ~= spec then
			return resolveFontFamily(Ketamine.Fonts[spec], depth + 1)
		end
		if spec:match("^rbxassetid://%d+$") or spec:match("^rbxasset://") then return spec end
		if spec:match("^%d+$") then return "rbxassetid://" .. spec end
		local ok, item = pcall(function() return Enum.Font[spec] end)
		if ok and item then return resolveFontFamily(item, depth + 1) end
	end
	return nil
end

local function toFontFace(spec, weight)
	if typeof(spec) == "Font" and not weight then return spec end
	if typeof(spec) == "EnumItem" and not weight then
		local ok, f = pcall(Font.fromEnum, spec)
		if ok and f then return f end
	end
	local family = resolveFontFamily(spec)
	if not family then return nil end
	return Font.new(family, weight or Enum.FontWeight.Regular)
end

-- TextService:GetTextSize only takes Enum.Font; approximate custom fonts
local function measureFont(f, mono)
	if typeof(f) == "EnumItem" then return f end
	return mono and Enum.Font.RobotoMono or Enum.Font.BuilderSans
end

-- Set a font on a text object whether it is an Enum.Font or a Font object
local function setFont(inst, f)
	if typeof(f) == "Font" then inst.FontFace = f else inst.Font = f end
end

local function create(className, props, parent)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			if k == "Font" and typeof(v) == "Font" then
				inst.FontFace = v
			else
				inst[k] = v
			end
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function addCorner(parent, px)
	return create("UICorner", { CornerRadius = UDim.new(0, px or 6) }, parent)
end

local function addPill(parent)
	return create("UICorner", { CornerRadius = UDim.new(1, 0) }, parent)
end

local function addStroke(parent, color, thickness, transparency)
	return create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

-- Shared by search, text entry, dropdowns and the hex editor.
local function fieldBorder(T, control, focus)
	if not control.Interactable then return T.BorderSubtle end
	local state = control.GuiState
	local resting = state == Enum.GuiState.Hover and T.GlassRim or T.BorderDefault
	if state == Enum.GuiState.Press or GuiService.SelectedObject == control then focus = 1 end
	return resting:Lerp(T.Accent, math.clamp(focus, 0, 1) * 0.75)
end

local function accentInk(T, color)
	local a = color or T.Accent
	return (0.2126 * a.R + 0.7152 * a.G + 0.0722 * a.B > 0.5) and T.Shell or T.TextPrimary
end

-- Logical pixels before UIScale. The column gutter includes the scrollbar.
local spacing = { edge = 16, card = 14, row = 10, field = 10, gap = 8, bleed = 2, gutter = 6 }

local function addPadding(parent, t, r, b, l)
	return create("UIPadding", {
		PaddingTop    = UDim.new(0, t or 0),
		PaddingRight  = UDim.new(0, r or t or 0),
		PaddingBottom = UDim.new(0, b or t or 0),
		PaddingLeft   = UDim.new(0, l or r or t or 0),
	}, parent)
end

-- "Ketamine" -> "K E T A M I N E" for the splash; long titles stay as written
local function splashWordmark(title)
	title = tostring(title)
	local chars = {}
	for _, cp in utf8.codes(title) do chars[#chars + 1] = utf8.char(cp) end
	if #chars > 12 then return title end
	return string.upper(table.concat(chars, " "))
end

local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local ok = pcall(function() return CoreGui.Name end)
	if ok then
		local probe = Instance.new("Folder")
		local writable = pcall(function() probe.Parent = CoreGui end)
		probe:Destroy()
		if writable then return CoreGui end
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- Safe filesystem adapter (Executor FS with seamless in-memory fallback)
local function createConfigFS(folderName)
	local hasFS = (typeof(writefile) == "function"
		and typeof(readfile) == "function"
		and typeof(isfile) == "function"
		and typeof(listfiles) == "function")
	local memStore = {}

	if hasFS then
		pcall(function()
			if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
				if not isfolder(folderName) then makefolder(folderName) end
			end
		end)
	end

	local fs = { IsPersistent = hasFS, Folder = folderName }

	local function pathFor(name)
		local clean = tostring(name):gsub("[^%w%-_]", "_")
		if clean == "" then clean = "default" end
		return folderName .. "/" .. clean .. ".json", clean
	end

	function fs:Save(name, dataStr)
		local path, clean = pathFor(name)
		if hasFS then
			local ok, result = pcall(writefile, path, dataStr)
			if ok and result ~= false then
				memStore[clean] = nil
				return true, clean, true
			end
		end
		memStore[clean] = dataStr
		return true, clean, false
	end

	function fs:OnDisk(name)
		local _, clean = pathFor(name)
		return hasFS and memStore[clean] == nil
	end
	function fs:CleanName(name)
		local _, clean = pathFor(name)
		return clean
	end

	function fs:Load(name)
		local path, clean = pathFor(name)
		-- A failed overwrite leaves an older copy on disk.
		if memStore[clean] ~= nil then return memStore[clean] end
		if hasFS then
			local ok, exists = pcall(isfile, path)
			if ok and exists then
				local rok, content = pcall(readfile, path)
				if rok and type(content) == "string" then return content end
			end
		end
		return nil
	end

	function fs:Delete(name)
		local path, clean = pathFor(name)
		if hasFS then
			local ok, exists = pcall(isfile, path)
			if not ok then return false end
			if exists then
				if typeof(delfile) ~= "function" then return false end
				local deleted, result = pcall(delfile, path)
				if not deleted or result == false then return false end
			end
		end
		memStore[clean] = nil
		return true
	end

	function fs:List()
		local names, seen = {}, {}
		if hasFS then
			local ok, files = pcall(listfiles, folderName)
			if ok and type(files) == "table" then
				for _, f in ipairs(files) do
					local base = tostring(f):match("([^/\\]+)%.json$")
					if base and not seen[base] then
						seen[base] = true
						names[#names + 1] = base
					end
				end
			end
		end
		for k in pairs(memStore) do
			if not seen[k] then
				seen[k] = true
				names[#names + 1] = k
			end
		end
		table.sort(names)
		return names
	end

	return fs
end

--============================================================================--
--  Precision Pill-Capped Vector Segment Helper
--============================================================================--

local function drawSegment(parent, x1, y1, x2, y2, thickness, color, zIndex, transparency)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	local seg = create("Frame", {
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5),
		Size = UDim2.fromOffset(len + thickness, thickness),
		Rotation = math.deg(math.atan2(dy, dx)),
		BackgroundColor3 = color,
		BackgroundTransparency = transparency or 0,
		ZIndex = zIndex or 2,
	}, parent)
	addPill(seg)
	return seg
end

--============================================================================--
--  Ketamine Skeletal-Formula Logo
--  2-(2-chlorophenyl)-2-(methylamino)cyclohexan-1-one, monoline style:
--  Alternating inner bonds and a parallel carbonyl bond. Only the large
--  splash includes atom labels. Both compact marks share one drawing box.
--============================================================================--

local KETAMINE_MOLECULE = {
	Aspect = 1,
	-- Upright icon. The lower ketone ring and upper phenyl share a short bridge.
	Bonds = {
		{ .48, .57, .64, .66 }, { .64, .66, .64, .84 },
		{ .64, .84, .48, .93 }, { .48, .93, .32, .84 },
		{ .32, .84, .32, .66 }, { .32, .66, .48, .57 },
		{ .57, .41, .47, .24 }, { .47, .24, .57, .07 },
		{ .57, .07, .77, .07 }, { .77, .07, .87, .24 },
		{ .87, .24, .77, .41 }, { .77, .41, .57, .41 },
		{ .48, .57, .57, .41 },
		{ .32, .66, .16, .57, "double" },
		{ .48, .57, .36, .41 }, { .36, .41, .16, .41 },
		{ .77, .41, .88, .56 },
	},
	Aromatic = { .67, .24 },
	Kekule = { 7, 9, 11 },
	Atoms = {
		{ .16, .57, "O" },
		{ .36, .41, "NH" },
		{ .88, .56, "Cl" },
	},
}

-- Path2D.Transparency is locked to Roblox's own scripts, so Path2D lines fade by
-- blending their colour into the background behind them (recorded here per path)
local PATH_BG = setmetatable({}, { __mode = "k" })

local function buildKetamineLogo(parent, width, height, color, strokeWidth, detailLevel, zIndex, labelColor, bgColor)
	local M = KETAMINE_MOLECULE
	local showLabels = (detailLevel == "splash")
	local z = zIndex or 2

	local dw = math.min(width, height * M.Aspect)
	local dh = dw / M.Aspect
	local ox, oy = (width - dw) * 0.5, (height - dh) * 0.5
	local function pt(x, y) return ox + x * dw, oy + y * dh end

	local container = create("Frame", {
		Name = "KetamineMolecule",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(width, height),
		ZIndex = z,
	}, parent)

	local b1 = M.Bonds[1]
	local ax, ay = pt(b1[1], b1[2])
	local bx, by = pt(b1[3], b1[4])
	local bondLen = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
	local gap = showLabels and bondLen * 0.42 or 0

	local atomPts = {}
	for i, at in ipairs(M.Atoms) do
		local x, y = pt(at[1], at[2])
		atomPts[i] = { x, y, at[3] }
	end
	local function nearAtom(x, y)
		for _, at in ipairs(atomPts) do
			if math.abs(at[1] - x) < 0.5 and math.abs(at[2] - y) < 0.5 then return true end
		end
		return false
	end
	local function trimEnd(x1, y1, x2, y2)
		local L = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
		local t = (L - gap) / L
		return x1 + (x2 - x1) * t, y1 + (y2 - y1) * t
	end

	local strokes, labels = {}, {} -- strokes are in draw order (used by SetReveal)

	-- Collect every line first, then draw. Path2D gives smooth anti-aliased lines and
	-- lets a ring be one closed shape (clean joins); executors without it fall back to frames.
	local segs, extras = {}, {}
	local kekule = {}
	for _, i in ipairs(M.Kekule or {}) do kekule[i] = true end
	local ringCx, ringCy = pt(M.Aromatic[1], M.Aromatic[2])

	for bi, b in ipairs(M.Bonds) do
		local x1, y1 = pt(b[1], b[2])
		local x2, y2 = pt(b[3], b[4])
		if kekule[bi] then
			-- inner line of an aromatic double bond: both ends pulled toward the ring centre,
			-- far enough that it stays a separate line at small sizes
			local k = math.clamp((strokeWidth + 1.2) / (bondLen * 0.866), 0.26, 0.42)
			extras[#extras + 1] = { x1 + (ringCx - x1) * k, y1 + (ringCy - y1) * k, x2 + (ringCx - x2) * k, y2 + (ringCy - y2) * k }
		end
		if showLabels and nearAtom(x2, y2) then x2, y2 = trimEnd(x1, y1, x2, y2) end
		if showLabels and nearAtom(x1, y1) then x1, y1 = trimEnd(x2, y2, x1, y1) end
		if b[5] == "double" then
			local L = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
			local off = math.max(bondLen * 0.11, (strokeWidth + 1.0) * 0.5)
			local px, py = -(y2 - y1) / L * off, (x2 - x1) / L * off
			extras[#extras + 1] = { x1 + px, y1 + py, x2 + px, y2 + py }
			extras[#extras + 1] = { x1 - px, y1 - py, x2 - px, y2 - py }
		else
			segs[#segs + 1] = { x1, y1, x2, y2 }
		end
	end

	local hasPath = typeof(Path2DControlPoint) == "table" or typeof(Path2DControlPoint) == "userdata"
	if hasPath then
		hasPath = pcall(function() create("Path2D", {}, nil):Destroy() end)
	end

	local function same(ax, ay, bx2, by2) return math.abs(ax - bx2) < 0.01 and math.abs(ay - by2) < 0.01 end
	local function drawPath(points, closed)
		local path = create("Path2D", {
			Thickness = strokeWidth,
			Color3 = color,
			Closed = closed,
			ZIndex = z + 1,
		}, container)
		PATH_BG[path] = bgColor or Color3.new(0, 0, 0)
		local cps = {}
		-- Integer offsets distort short bonds differently at each icon size.
		local function point(x, y)
			cps[#cps + 1] = Path2DControlPoint.new(UDim2.fromScale(x / width, y / height))
		end
		for i, q in ipairs(points) do
			if closed and not showLabels then
				-- Sample a short quadratic around each vertex, keeping the bond runs straight.
				local prev, nextPt = points[(i - 2) % #points + 1], points[i % #points + 1]
				for j = 0, 4 do
					local t = j / 4
					local a, b = 0.14 * (1 - t)^2, 0.14 * t^2
					point(q[1] + a * (prev[1] - q[1]) + b * (nextPt[1] - q[1]),
						q[2] + a * (prev[2] - q[2]) + b * (nextPt[2] - q[2]))
				end
			else
				point(q[1], q[2])
			end
		end
		path:SetControlPoints(cps)
		strokes[#strokes + 1] = path
	end

	if hasPath then
		-- Merge consecutive bonds that share an end into polylines; closed loops become rings
		local poly = nil
		local function flush()
			if not poly then return end
			local n = #poly
			if n > 3 and same(poly[1][1], poly[1][2], poly[n][1], poly[n][2]) then
				table.remove(poly)
				drawPath(poly, true)
			else
				drawPath(poly, false)
			end
			poly = nil
		end
		for _, g in ipairs(segs) do
			if poly and same(poly[#poly][1], poly[#poly][2], g[1], g[2]) then
				poly[#poly + 1] = { g[3], g[4] }
			else
				flush()
				poly = { { g[1], g[2] }, { g[3], g[4] } }
			end
		end
		flush()
		for _, g in ipairs(extras) do drawPath({ { g[1], g[2] }, { g[3], g[4] } }, false) end
	else
		-- Fallback: rotated frames need whole-pixel widths to look even
		local lineW = math.max(1, math.floor(strokeWidth + 0.5))
		for _, g in ipairs(segs) do strokes[#strokes + 1] = drawSegment(container, g[1], g[2], g[3], g[4], lineW, color, z + 1, 0) end
		for _, g in ipairs(extras) do strokes[#strokes + 1] = drawSegment(container, g[1], g[2], g[3], g[4], lineW, color, z + 1, 0) end
	end


	-- Heteroatom labels only on the large splash mark.
	for _, at in ipairs(atomPts) do
		if showLabels then
			labels[#labels + 1] = create("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(at[1], at[2]),
				Size = UDim2.fromOffset(bondLen * 1.4, bondLen * 0.8),
				Text = at[3],
				TextColor3 = labelColor or color,
				Font = Enum.Font.RobotoMono,
				TextSize = math.max(9, math.floor(bondLen * 0.62 + 0.5)),
				ZIndex = z + 2,
			}, container)
		end
	end

	local baseTr, reveal, curColor = 0, 1, color
	local bg = bgColor or Color3.new(0, 0, 0)
	local function apply()
		local n = #strokes
		for i, st in ipairs(strokes) do
			local k = math.clamp(reveal * n - (i - 1), 0, 1) -- bonds appear one after another
			local tr = 1 - (1 - baseTr) * k
			if st:IsA("Path2D") then
				st.Color3 = curColor:Lerp(bg, tr)
				st.Visible = tr < 0.995
			elseif st:IsA("UIStroke") then
				st.Transparency = tr
			else
				st.BackgroundTransparency = tr
			end
		end
		local tail = math.clamp((reveal - 0.85) / 0.15, 0, 1) -- atoms land last
		local trTail = 1 - (1 - baseTr) * tail
		for _, l in ipairs(labels) do l.TextTransparency = trTail end
	end

	return {
		Container = container,
		SetColor = function(_, c)
			curColor = c
			for _, st in ipairs(strokes) do
				if st:IsA("UIStroke") then st.Color = c
				elseif not st:IsA("Path2D") then st.BackgroundColor3 = c end
			end
			apply()
			if not labelColor then
				for _, l in ipairs(labels) do l.TextColor3 = c end
			end
		end,
		SetTransparency = function(_, tr)
			baseTr = math.clamp(tr, 0, 1)
			apply()
		end,
		SetReveal = function(_, p)
			reveal = math.clamp(p, 0, 1)
			apply()
		end,
	}
end

local function compactLogo(parent, color, z, background)
	local mark = buildKetamineLogo(parent, 32, 32, color, 1.2, "header", z, nil, background)
	mark.Container.AnchorPoint = Vector2.new(0.5, 0.5)
	mark.Container.Position = UDim2.fromScale(0.5, 0.5)
	return mark
end

--============================================================================--
--  Crisp Anti-Aliased Lucide Vector Icons (Supports custom rbxassetid:// too)
--============================================================================--

-- Tabler icons (MIT) via the Molto icon registry: https://molto.pages.dev/icons/#tabler
-- Each entry is { spritesheet, x, y } for a 24x24 cell on that sheet.
local TABLER_SHEETS = {
	"rbxassetid://110003049542328", "rbxassetid://73369589615016",
	"rbxassetid://90108085132184",  "rbxassetid://84797897423859",
}
local TABLER_ICONS = {
	["adjustments-horizontal"] = { 1, 175, 25 },
	["eye"]          = { 2, 975, 250 },
	["bolt"]         = { 1, 325, 575 },
	["palette"]      = { 3, 575, 800 },
	["folder"]       = { 2, 800, 750 },
	["search"]       = { 4, 525, 100 },
	["terminal-2"]   = { 4, 800, 325 },
	["chevron-down"] = { 1, 975, 900 },
	["check"]        = { 1, 850, 900 },
	["minus"]        = { 3, 850, 250 },
	["x"]            = { 4, 650, 875 },
	["info-circle"]  = { 3, 0, 575 },
	["settings"]     = { 4, 575, 100 },
	["code"]         = { 2, 75, 600 },
	["keyboard"]     = { 3, 100, 550 },
	["typography"]   = { 4, 675, 600 },
	["sparkles"]     = { 4, 825, 0 },
	["hexagons"]     = { 3, 425, 50 },
}
-- Short names kept for compatibility (AddTab("General", "sliders") etc.)
local ICON_ALIASES = {
	sliders = "adjustments-horizontal", zap = "bolt", terminal = "terminal-2",
	chevron = "chevron-down", close = "x", info = "info-circle",
}

local function buildIcon(parent, name, size, color, zIndex)
	local img = create("ImageLabel", {
		Name = "Icon_" .. tostring(name or "icon"),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size),
		ImageColor3 = color,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = zIndex or 3,
	}, parent)
	local nameStr = tostring(name)
	if string.sub(nameStr, 1, 13) == "rbxassetid://" then
		img.Image = nameStr -- custom image
	else
		local key = ICON_ALIASES[name] or name
		local spec = TABLER_ICONS[key] or TABLER_ICONS["adjustments-horizontal"]
		img.Image = TABLER_SHEETS[spec[1]]
		img.ImageRectOffset = Vector2.new(spec[2], spec[3])
		img.ImageRectSize = Vector2.new(24, 24)
	end

	return {
		Frame = img,
		SetColor = function(_, c)
			img.ImageColor3 = c
		end,
	}
end

--============================================================================--
--  Window Class, Liquid Glass Engine & Flag/Config Registry
--============================================================================--

local WindowMT = {}
WindowMT.__index = WindowMT

local SectionMT = {}
SectionMT.__index = SectionMT

-- All drag coordinates are in the same space as GuiObject.AbsolutePosition.
-- Only the initiating touch (or left mouse button) can finish a drag.
local function bindDrag(win, handle, begin, move, finish)
	local pointer, start
	local function stop()
		if not pointer then return end
		pointer = nil
		if finish then finish() end
	end
	local function update(i)
		if not win.Visible or not win._gui.Enabled then stop(); return end
		move(i.Position - start)
	end
	handle.InputBegan:Connect(function(i)
		if pointer or not win.Visible or not handle.Interactable then return end
		if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if begin(i.Position) == false then return end
		pointer, start = i, i.Position
	end)
	table.insert(win._conns, UserInputService.InputChanged:Connect(function(i)
		if pointer and (i == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)) then
			update(i)
		end
	end))
	table.insert(win._conns, UserInputService.InputEnded:Connect(function(i)
		if pointer and (i == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == pointer.UserInputType)) then
			if i.UserInputState ~= Enum.UserInputState.Cancel then update(i) end
			stop()
		end
	end))
	table.insert(win._conns, UserInputService.WindowFocusReleased:Connect(stop))
	table.insert(win._stopDrags,stop)
	return stop
end

-- A visible modal button lets the Roblox camera release the real pointer.
-- The marker is visual only and never intercepts native input or changes the camera.
local function setupMenuCursor(win, button)
	local u = UserInputService
	local marker = create("Frame", {
		Name = "MenuCursor", AnchorPoint = Vector2.new(0.5,0.5),
		Size = UDim2.fromOffset(12,12), BackgroundTransparency = 1,
		Visible = false, Active = false, Interactable = false, ZIndex = 110,
	}, win._gui)
	addPill(marker)
	addStroke(marker,Color3.new(0,0,0),3)
	local ring = create("Frame", {
		Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, ZIndex = 111,
	},marker)
	addPill(ring)
	addStroke(ring,Color3.new(1,1,1),1.5)
	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5),
		Size = UDim2.fromOffset(4,4), BackgroundColor3 = win.Theme.Accent, ZIndex = 112,
	},ring)
	addPill(dot)
	addStroke(dot,Color3.new(0,0,0),1)
	win:_onAccent(function(c) dot.BackgroundColor3 = c end)
	local suspended, previous = false, nil
	function win:_releaseCursor()
		button.Modal = false
		marker.Visible = false
		if previous and u.MouseBehavior == Enum.MouseBehavior.Default then
			u.MouseBehavior = previous
		end
		previous = nil
	end
	table.insert(win._conns,u.WindowFocusReleased:Connect(function()
		suspended = true
		win:_releaseCursor()
	end))
	table.insert(win._conns,u.WindowFocused:Connect(function() suspended = false end))
	table.insert(win._animators,function()
		if suspended or not win.Visible or not win._main.Visible or not win._gui.Enabled or not u.MouseEnabled then
			if button.Modal or previous or marker.Visible then win:_releaseCursor() end
			return
		end
		if not button.Modal then button.Modal = true end
		if u.MouseBehavior ~= Enum.MouseBehavior.Default and not u:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			previous = u.MouseBehavior
			u.MouseBehavior = Enum.MouseBehavior.Default
		end
		marker.Visible = not u.MouseIconEnabled
		if marker.Visible then
			local p = u:GetMouseLocation() - GuiService:GetGuiInset() - win._gui.AbsolutePosition
			marker.Position = UDim2.fromOffset(p.X,p.Y)
			marker.Size = u:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and UDim2.fromOffset(9,9) or UDim2.fromOffset(12,12)
		end
	end)
end

function Ketamine:CreateWindow(opts)
	opts = opts or {}
	-- Auto-cleanup previous Ketamine instance on re-execution (prevents orphan RenderStepped loops)
	if _G and _G._KetamineActiveWindow and _G._KetamineActiveWindow.Destroy then
		pcall(function() _G._KetamineActiveWindow:Destroy() end)
	end
	local T = {}
	for k, v in pairs(self.DefaultTheme) do T[k] = v end
	local themeOverrides = opts.Theme
	if type(themeOverrides) == "string" then
		themeOverrides = self.Themes[themeOverrides] or {}
	end
	if type(themeOverrides) == "table" then
		for k, v in pairs(themeOverrides) do T[k] = v end
		if themeOverrides.Accent and not themeOverrides.AccentDeep then
			T.AccentDeep = darkenColor(T.Accent, 0.78)
		end
	end
	if typeof(opts.Accent) == "Color3" then
		T.Accent = opts.Accent
		T.AccentDeep = darkenColor(opts.Accent, 0.78)
	end
	-- Font = interface family, MonoFont = code family (preset name, Enum.Font, Font or asset ID)
	if opts.Font ~= nil then
		local r = toFontFace(opts.Font, Enum.FontWeight.Regular)
		if r then
			T.FontRegular  = r
			T.FontMedium   = toFontFace(opts.Font, Enum.FontWeight.Medium)
			T.FontSemiBold = toFontFace(opts.Font, Enum.FontWeight.Bold)
		else
			warn("[Ketamine] Unknown Font '" .. tostring(opts.Font) .. "', using the default")
		end
	end
	if opts.MonoFont ~= nil then
		local m = toFontFace(opts.MonoFont, Enum.FontWeight.Regular)
		if m then T.FontMono = m else warn("[Ketamine] Unknown MonoFont '" .. tostring(opts.MonoFont) .. "', using the default") end
	end

	local gui = create("ScreenGui", {
		Name = "Ketamine_" .. tostring(opts.Title or "UI"),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, getGuiParent())

	-- Larger spacious default dimensions: 780 x 540
	local MIN_W, MIN_H = 640, 420
	local winW = opts.Width or 780
	local winH = opts.Height or 540
	local sideW = 204

	local win = setmetatable({
		Title           = opts.Title or "Ketamine",
		Subtitle        = opts.Subtitle or "",
		Theme           = T,
		Visible         = true,
		ToggleKey       = opts.ToggleKey or Enum.KeyCode.K, -- Default open/close keybind: K
		SmoothMotion    = true,
		LiquidGlass     = opts.LiquidGlass == true,
		Scale           = 1.0,
		BackdropOpacity = 1.0,
		Flags           = {},
		ConfigFS        = createConfigFS(opts.ConfigFolder or "KetamineConfigs"),
		_gui            = gui,
		_tabs           = {},
		_activeTab      = nil,
		_animators      = {},
		_accentCallbacks = {},
		_glassTargets   = {},
		_conns          = {},
		_stopDrags      = {},
		_baseTheme = table.clone(T),
		_searchQuery    = "",
		_undo = {}, _redo = {}, _notices = {}, _recent = {}, _savedColors = {},
		_bindings = {}, _pinned = {}, _dependencies = {},
		_openAlpha      = 0,
		_glassT         = opts.LiquidGlass and 1 or 0,
		_loadingDone    = opts.SkipLoading == true,
		_destroyed      = false,
		_listeningKey   = false,
		_autoLoad       = opts.AutoLoad,
		_keybinds       = {},
	}, WindowMT)

	function win:_onAccent(fn)
		self._accentCallbacks[#self._accentCallbacks + 1] = fn
		fn(self.Theme.Accent, self.Theme.AccentDeep)
	end

	function win:_motion()
		return self.SmoothMotion and not self._reducedMotion
	end

	-- Older clients may not expose the system preference.
	pcall(function()
		local function updateMotion()
			win._reducedMotion = GuiService.ReducedMotionEnabled
		end
		updateMotion()
		win._conns[#win._conns + 1] = GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(updateMotion)
	end)

	-- Shade the existing surface, leaving its children and opacity independent.
	-- The two sidebar pieces share the same vertical ramp to avoid a join line.
	local function glassRamp(role, g)
		-- Stateful controls own their base colors, including danger and accent states.
		if role == "Widget" then
			local white = Color3.new(1, 1, 1)
			return ColorSequence.new({
				ColorSequenceKeypoint.new(0, white),
				ColorSequenceKeypoint.new(0.68, white:Lerp(T.GlassRim, 0.24 * g)),
				ColorSequenceKeypoint.new(1, white),
			})
		end
		local base = T[role]
		local mid = base:Lerp(T.GlassTint, g * (role == "Sidebar" and 0.20 or 0.31))
		local light = role == "Shell" and 0.105 or 0.055
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, mid:Lerp(T.GlassLight, light * g)),
			ColorSequenceKeypoint.new(0.16, mid:Lerp(T.GlassLight, 0.014 * g)),
			ColorSequenceKeypoint.new(0.58, mid:Lerp(T.Input, 0.22 * g)),
			ColorSequenceKeypoint.new(1, mid:Lerp(T.GlassLight, 0.025 * g)),
		})
	end

	local function makeSurface(frame, role, stroke)
		local border = role == "Card" and T.BorderSubtle or T.BorderDefault
		local shade = create("UIGradient", {
			Name = "GlassShade", Rotation = role == "Shell" and 72 or 90, Enabled = false,
		}, frame)
		local rim
		if stroke then
			rim = create("UIGradient", {
				Rotation = 58,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.02),
					NumberSequenceKeypoint.new(0.22, 0.53),
					NumberSequenceKeypoint.new(0.54, 0.84),
					NumberSequenceKeypoint.new(0.83, 0.68),
					NumberSequenceKeypoint.new(1, 0.29),
				}),
				Enabled = false,
			}, stroke)
		end
		return {
			frame = frame, role = role, stroke = stroke, border = border, rim = rim, shade = shade,
		}
	end

	function win:_registerGlassSurface(frame, role, stroke)
		local surface = makeSurface(frame, role, stroke)
		self._glassTargets[#self._glassTargets + 1] = surface
		self._materialDirty = true
		return surface.rim
	end

	-- Floating controls own their fades and may outlive the visible menu.
	-- Their existing animator owns this closure, so dismissed toasts aren't retained.
	function win:_floatingGlass(frame, stroke)
		local surface = makeSurface(frame, "Card", stroke)
		local last, palette
		return function(alpha, hover)
			local g = self._glassT
			if last ~= g or palette ~= self._palette then
				palette = self._palette
				last = g
				surface.shade.Enabled = g > 0
				if g > 0 then surface.shade.Color = glassRamp("Card", g) end
				frame.BackgroundColor3 = g > 0 and Color3.new(1, 1, 1) or T.Card
				if surface.rim then surface.rim.Enabled = g > 0 end
			end
			frame.BackgroundTransparency = lerp(1, self:_glassTransparency() * 0.72, alpha)
			if stroke then
				stroke.Color = T.BorderDefault:Lerp(T.NavBorder, hover or 0):Lerp(T.GlassLight, 0.39 * g)
			end
		end
	end

	function win:SetLiquidGlass(enabled)
		self.LiquidGlass = (enabled == true)
		self:_refreshDependencies()
	end

	function win:SetAccent(col)
		if self._profileChanged and not self._importing and col ~= self.Theme.Accent then self._profileChanged() end
		self.Theme.Accent = col
		self.Theme.AccentDeep = darkenColor(col, 0.78)
		for _, fn in ipairs(self._accentCallbacks) do
			pcall(fn, self.Theme.Accent, self.Theme.AccentDeep)
		end
	end

	function win:SetScale(s)
		local value = tonumber(s) or 1
		self._requestedScale = value == value and math.clamp(value, 0.5, 1.30) or 1
		self:_fitViewport()
	end

	function win:SetBackdropOpacity(alpha)
		local value = tonumber(alpha) or 1
		self.BackdropOpacity = value == value and math.clamp(value, 0.40, 1) or 1
	end

	function win:_registerFlag(flagName, widget, kind)
		if not flagName or flagName == "" then return end
		widget._flag = flagName
		self.Flags[flagName] = { widget = widget, kind = kind }
	end

	function win:ExportConfig()
		local data = { _version = Ketamine.Version, flags = {}, favorites = {}, colors = {},
			compact = self._compact == true, palette = self._palette or "", widgets = {}, shortcuts = {} }
		for _, editor in ipairs(self._editors or {}) do data.widgets[editor.name] = editor.read() end
		for obj in pairs(self._bindings) do
			if obj._shortcutKey then data.shortcuts[obj._id] = obj._shortcutKey.Name end
		end
		for key in pairs(self._pinned) do table.insert(data.favorites, key) end
		table.sort(data.favorites)
		for _, c in ipairs(self._savedColors) do table.insert(data.colors, colorToHex(c)) end
		for flag, entry in pairs(self.Flags) do
			local val = entry.widget:Get()
			if entry.kind == "color" and typeof(val) == "Color3" then
				data.flags[flag] = { __type = "Color3", hex = colorToHex(val) }
			elseif entry.kind == "keybind" and typeof(val) == "EnumItem" then
				data.flags[flag] = { __type = "KeyCode", name = val.Name }
			else
				data.flags[flag] = val
			end
		end
		return HttpService:JSONEncode(data)
	end

	function win:ImportConfig(jsonStr)
		local ok, parsed = pcall(function() return HttpService:JSONDecode(jsonStr) end)
		if not ok or type(parsed) ~= "table" or type(parsed.flags) ~= "table" then
			return false, "Invalid config JSON"
		end
		local applied = 0
		self._importing = true
		if type(parsed.compact) == "boolean" then self:SetCompact(parsed.compact) end
		if type(parsed.palette) == "string" then self:_applyPalette(parsed.palette, parsed.flags["ui.accent"] ~= nil or parsed.palette == "") end
		if type(parsed.widgets) == "table" then
			for _, editor in ipairs(self._editors or {}) do editor.restore(parsed.widgets[editor.name]) end
		end
		if type(parsed.favorites) == "table" then
			table.clear(self._pinned)
			for _, key in ipairs(parsed.favorites) do
				if type(key) == "string" then self._pinned[key] = true end
			end
		end
		if type(parsed.colors) == "table" then
			table.clear(self._savedColors)
			for _, hex in ipairs(parsed.colors) do
				local c = type(hex) == "string" and hexToColor(hex)
				if c then table.insert(self._savedColors, c) end
				if #self._savedColors >= 12 then break end
			end
		end
		for flag, raw in pairs(parsed.flags) do
			local entry = self.Flags[flag]
			if entry and entry.widget and entry.widget.Set then
				local value = raw
				if type(raw) == "table" and raw.__type then
					if entry.kind == "color" and raw.__type == "Color3" then
						value = hexToColor(raw.hex)
					elseif entry.kind == "keybind" and raw.__type == "KeyCode" then
						value = resolveKeyCode(raw.name)
					else
						continue
					end
				end
				if value ~= nil and pcall(entry.widget.Set, entry.widget, value) then
					applied += 1
				end
			end
		end
		if type(parsed.shortcuts) == "table" then
			for obj in pairs(self._bindings) do
				if obj._shortcutKey then obj._shortcutKey = nil; self._bindings[obj] = nil end
			end
			for _,tab in ipairs(self._tabs) do
				for _,sec in ipairs(tab._sections) do
					for _,obj in ipairs(sec._widgets) do
						local key = resolveKeyCode(parsed.shortcuts[obj._id])
						if key and key ~= Enum.KeyCode.Unknown and key ~= Enum.KeyCode.Escape
							and obj._editable and type(obj:Get()) == "boolean" and not self:_keyConflict(obj,key) then
							obj._shortcutKey = key
							self._bindings[obj] = true
						end
					end
				end
			end
		end
		self._importing = nil
		table.clear(self._undo)
		table.clear(self._redo)
		self:_refreshDependencies()
		return true, applied
	end

	--========================================================================--
	--  Main Window Shell (100% Native 2x Retina Frame — ZERO CanvasGroup!)
	--  • Never pixelates on open/close (no offscreen 1x CanvasGroup buffer)
	--  • Never reflows text (UIScale stays locked at win.Scale)
	--  • Smooth native transparency fade + 16px vertical glide
	--========================================================================--

	win._basePos = UDim2.fromScale(0.5, 0.5)
	win._openProg = 0

	local main = create("Frame", {
		Name = "KetamineShell",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = win._basePos,
		Size = UDim2.fromOffset(winW, winH),
		BackgroundColor3 = T.Shell,
		ClipsDescendants = true,
		Visible = false,
	}, gui)
	local shellRadius = 18
	addCorner(main, shellRadius)
	local mainStroke = addStroke(main, T.BorderDefault, 1)
	local mainScale = create("UIScale", { Scale = 1.0 }, main)
	win._main = main
	pcall(function()
		gui:SetAttribute("UILibrary", Ketamine.Credit)
		gui:SetAttribute("UILibraryVersion", Ketamine.Version)
		main:SetAttribute("UILibrary", Ketamine.Credit)
	end)

	local shellRim = win:_registerGlassSurface(main, "Shell", mainStroke)

	-- A transparent sibling casts a soft edge without darkening the scene inside.
	local shadow = create("Frame", {
		Name = "ShellShadow", AnchorPoint = main.AnchorPoint, Visible = false,
		BackgroundTransparency = 1, ZIndex = 1,
	}, gui)
	local shadowScale = create("UIScale", { Scale = 1 }, shadow)
	local shadows = {}
	for _, width in ipairs({ 1, 2, 3, 5, 7, 9, 12, 15 }) do
		local edge = create("Frame", {
			BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		}, shadow)
		addCorner(edge, shellRadius)
		shadows[#shadows + 1] = addStroke(edge, T.Shadow, width, 1)
	end
	main.ZIndex = 2

	local highlight = create("Frame", {
		Name = "InnerHighlight", BorderSizePixel = 0,
		Position = UDim2.fromOffset(shellRadius, 1), Size = UDim2.new(1, -2 * shellRadius, 0, 1),
		BackgroundColor3 = T.GlassLight, BackgroundTransparency = 1, ZIndex = 20,
	}, main)
	local reflection = create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.32, 0),
			NumberSequenceKeypoint.new(0.74, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, highlight)

	--========================================================================--
	--  Customizable Smooth Mouse-Tracking Ambient Cursor Glow
	--  22 ultra-fine feathered rings -> continuous Gaussian spotlight
	--========================================================================--

	win.CursorGlow = {
		Enabled    = (opts.CursorGlow ~= false),
		SyncAccent = true,
		Color      = opts.CursorGlowColor or T.Accent,
		Size       = math.clamp(tonumber(opts.CursorGlowSize) or 220, 80, 420),
		Intensity  = math.clamp(tonumber(opts.CursorGlowIntensity) or 1.0, 0.1, 2.5),
		Speed      = math.clamp(tonumber(opts.CursorGlowSpeed) or 11, 2, 30),
	}

	local cursorGlow = create("Frame", {
		Name = "CursorGlow",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(win.CursorGlow.Size, win.CursorGlow.Size),
		ZIndex = 1, -- behind content so it never washes text
	}, main)

	local glowRings = {}
	local RING_COUNT = 22
	for i = 1, RING_COUNT do
		local t = (i - 1) / (RING_COUNT - 1) -- 0 (outer) -> 1 (core)
		local r = create("Frame", {
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(math.floor(lerp(win.CursorGlow.Size, 16, t) + 0.5), math.floor(lerp(win.CursorGlow.Size, 16, t) + 0.5)),
			BackgroundColor3 = win.CursorGlow.Color,
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, cursorGlow)
		addPill(r)
		glowRings[i] = { frame = r, t = t, baseAlpha = lerp(0.002, 0.005, t * t) }
	end

	local function refreshGlowStyle()
		local col = win.CursorGlow.SyncAccent and T.Accent or win.CursorGlow.Color
		local diam = math.clamp(win.CursorGlow.Size, 80, 420)
		cursorGlow.Size = UDim2.fromOffset(diam, diam)
		for _, gr in ipairs(glowRings) do
			local sz = math.max(8, math.floor(lerp(diam, math.max(12, diam * 0.075), gr.t) + 0.5))
			gr.frame.Size = UDim2.fromOffset(sz, sz)
			gr.frame.BackgroundColor3 = col
		end
	end

	function win:SetCursorGlow(enabled)
		self.CursorGlow.Enabled = (enabled == true)
		self:_refreshDependencies()
	end
	function win:SetCursorGlowSyncAccent(sync)
		self.CursorGlow.SyncAccent = (sync == true)
		self:_refreshDependencies()
		refreshGlowStyle()
	end
	function win:SetCursorGlowColor(col)
		self.CursorGlow.Color = col
		refreshGlowStyle()
	end
	function win:SetCursorGlowSize(px)
		self.CursorGlow.Size = math.clamp(tonumber(px) or 220, 80, 420)
		refreshGlowStyle()
	end
	function win:SetCursorGlowIntensity(mult)
		self.CursorGlow.Intensity = math.clamp(tonumber(mult) or 1.0, 0.1, 2.5)
	end
	function win:SetCursorGlowSpeed(spd)
		self.CursorGlow.Speed = math.clamp(tonumber(spd) or 11, 2, 30)
	end

	win:_onAccent(function()
		if win.CursorGlow.SyncAccent then refreshGlowStyle() end
	end)

	local glowX, glowY, glowVis, glowInit = winW * 0.5, winH * 0.5, 0, false
	win._animators[#win._animators + 1] = function(dt)
		if not main.Visible or not win.Visible or not win:_motion() then
			glowInit, glowVis, cursorGlow.Visible = false, 0, false
			return false
		end
		if not win.CursorGlow.Enabled then
			if glowVis > 0.01 then
				glowVis = lerp(glowVis, 0, 1 - math.exp(-dt * 12))
				for _, gr in ipairs(glowRings) do
					gr.frame.BackgroundTransparency = 1 - (gr.baseAlpha * win.CursorGlow.Intensity * glowVis)
				end
			else
				cursorGlow.Visible = false
			end
			return false
		end
		-- GetMouseLocation() counts from the top of the screen (top bar included),
		-- AbsolutePosition counts from below the top bar, so remove the inset.
		local mp = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		local absP = main.AbsolutePosition
		local absS = main.AbsoluteSize
		local sc = math.max(win.Scale, 0.01)
		local lx = (mp.X - absP.X) / sc
		local ly = (mp.Y - absP.Y) / sc
		local wLocal = absS.X / sc
		local hLocal = absS.Y / sc
		local inside = lx >= 0 and lx <= wLocal and ly >= 0 and ly <= hLocal

		local fadeAlpha = 1 - math.exp(-dt * 9)
		local moveAlpha = 1 - math.exp(-dt * win.CursorGlow.Speed)
		glowVis = lerp(glowVis, inside and 1 or 0, fadeAlpha)
		if inside then
			if not glowInit then
				glowX, glowY, glowInit = lx, ly, true
			else
				glowX = lerp(glowX, lx, moveAlpha)
				glowY = lerp(glowY, ly, moveAlpha)
			end
			cursorGlow.Position = UDim2.fromOffset(glowX, glowY)
		elseif glowVis < 0.02 then
			glowInit = false
		end
		cursorGlow.Visible = glowVis > 0.01
		if cursorGlow.Visible then
			local mult = win.CursorGlow.Intensity * glowVis
			for _, gr in ipairs(glowRings) do
				gr.frame.BackgroundTransparency = math.clamp(1 - (gr.baseAlpha * mult), 0.82, 1)
			end
		end
		return false
	end

	--========================================================================--
	--  Left Sidebar Tab Rail (204px wide — inset 1px inside shell stroke)
	--========================================================================--

	local sidebar = create("Frame", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(0, sideW - 1, 1, -2),
		BackgroundColor3 = T.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, main)
	addCorner(sidebar, shellRadius - 1)
	-- The opaque join and sidebar share one tint, including during fades.
	local sidebarRightJoin = create("Frame", {
		BorderSizePixel = 0,
		Position = UDim2.new(1, 1 - shellRadius, 0, 0),
		Size = UDim2.new(0, shellRadius - 1, 1, 0),
		BackgroundColor3 = T.Sidebar,
		ZIndex = 2,
	}, sidebar)
	win._sidebar = sidebar
	win:_registerGlassSurface(sidebar, "Sidebar")
	win:_registerGlassSurface(sidebarRightJoin, "Sidebar")

	-- Clean vertical separator on right of sidebar
	create("Frame", {
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = T.BorderSubtle,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, sidebar)

	-- Center the title beside the mark unless a caller supplies a subtitle.
	local brandArea = create("Frame", {
		Name = "BrandHeader",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 76),
		ZIndex = 4,
	}, sidebar)

	-- Accent-tinted logo tile with the skeletal formula
	local emblemCard = create("Frame", {
		Name = "LogoTile",
		Position = UDim2.fromOffset(spacing.edge, 15),
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = T.Accent,
		BackgroundTransparency = 0.92,
		ZIndex = 4,
	}, brandArea)
	addCorner(emblemCard, 11)
	do
		local clicks, first = 0, 0
		emblemCard.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local now = os.clock()
			if now - first > 2 then clicks, first = 0, now end
			clicks += 1
			if clicks >= 5 then
				clicks = 0
				win:Notify({ Title = CREDIT, Message = CREDIT_URL .. "  ·  v" .. Ketamine.Version, Type = "accent", Duration = 6, Force = true })
			end
		end)
	end
	local emblemStroke = addStroke(emblemCard, T.Accent, 1, 0.68)

	local headerMol = compactLogo(emblemCard, T.Accent, 6, T.Sidebar:Lerp(T.Accent, 0.08))
	win:_onAccent(function(c)
		emblemCard.BackgroundColor3 = c
		emblemStroke.Color = c
		headerMol:SetColor(c)
	end)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(72, win.Subtitle == "" and 29 or 19),
		Size = UDim2.new(1, -88, 0, 18),
		Text = win.Title,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontSemiBold,
		TextSize = 15,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, brandArea)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(72, 39),
		Size = UDim2.new(1, -88, 0, 14),
		Text = win.Subtitle,
		Visible = win.Subtitle ~= "",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontRegular,
		TextSize = 11,
		TextColor3 = T.TextMuted,
		ZIndex = 6,
	}, brandArea)

	create("Frame", {
		Position = UDim2.fromOffset(16, 76),
		Size = UDim2.new(1, -32, 0, 1),
		BackgroundColor3 = T.BorderSubtle,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, sidebar)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 90),
		Size = UDim2.fromOffset(150, 14),
		Text = "Navigation",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontSemiBold,
		TextSize = 11,
		TextColor3 = T.TextMuted,
		ZIndex = 4,
	}, sidebar)

	-- Keep the native rounded caps, drag behavior and canvas sizing.
	function win:_styleScrollbar(scroll)
		scroll.ScrollBarThickness = 2
		scroll.ScrollBarImageColor3 = T.TextSecondary
		scroll.ScrollBarImageTransparency = 0.8
		local hover, activeUntil, strength = false, 0, 0
		scroll.MouseEnter:Connect(function() hover = true end)
		scroll.MouseLeave:Connect(function() hover = false end)
		scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			activeUntil = os.clock() + 0.45
		end)
		self._animators[#self._animators + 1] = function(dt)
			local target = os.clock() < activeUntil and 1 or (hover and 0.42 or 0)
			if strength == target and math.abs(scroll.ScrollBarImageTransparency - lerp(0.8, 0.38, target)) < 0.001 then return end
			strength = damp(strength, target, dt, target > strength and 24 or 9)
			if math.abs(strength - target) < 0.002 then strength = target end
			scroll.ScrollBarImageTransparency = lerp(0.8, 0.38, strength)
		end
	end

	-- Reserve a gutter for the navigation scrollbar.
	local navList = create("ScrollingFrame", {
		Name = "NavList",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(10, 108),
		Size = UDim2.new(1, -16, 1, -168),
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
	}, sidebar)
	win:_styleScrollbar(navList)
	addPadding(navList, 2, 6, 2, 2)
	create("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, navList)
	win._navList = navList

	-- Sidebar footer: honest toggle-key hint (no fake connection status)
	local footCard = create("Frame", {
		Name = "ToggleHint",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 1, -46),
		Size = UDim2.new(1, -32, 0, 28),
		ZIndex = 4,
	}, sidebar)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -40, 1, 0),
		Text = "Toggle menu",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 12,
		TextColor3 = T.TextMuted,
		ZIndex = 5,
	}, footCard)

	local footKeyPill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = T.Elevated,
		ZIndex = 5,
	}, footCard)
	addCorner(footKeyPill, 6)
	win:_registerGlassSurface(footKeyPill, "Elevated")
	addStroke(footKeyPill, T.BorderDefault, 1)
	win._footKeyPill = footKeyPill

	local footKeyLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = formatKeyName(win.ToggleKey),
		Font = T.FontMono,
		TextSize = 12,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, footKeyPill)
	win._footKeyLbl = footKeyLbl
	win:_fitFootKey()

	--========================================================================--
	--  Right Top Bar (56px high — Breadcrumb, Search & Window Controls)
	--========================================================================--

	local topBar = create("Frame", {
		Name = "TopBar",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(sideW, 0),
		Size = UDim2.new(1, -sideW, 0, 56),
		ZIndex = 4,
	}, main)

	create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = T.BorderSubtle,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, topBar)

	local pageTitle = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(spacing.edge, 0),
		Size = UDim2.new(1, -340, 1, 0),
		Text = "General",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontSemiBold,
		TextSize = 16,
		TextColor3 = T.TextPrimary,
		ZIndex = 5,
	}, topBar)
	win._pageTitle = pageTitle

	-- Live Search Bar
	local searchFrame = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -spacing.edge - 72, 0.5, 0),
		Size = UDim2.fromOffset(200, 32),
		BackgroundColor3 = T.Input,
		ZIndex = 5,
	}, topBar)
	addCorner(searchFrame, 8)
	win:_registerGlassSurface(searchFrame, "Input")
	local searchStroke = addStroke(searchFrame, T.BorderDefault, 1)

	local searchIcon = buildIcon(searchFrame, "search", 14, T.TextMuted, 6)
	searchIcon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Frame.Position = UDim2.new(0, spacing.field, 0.5, 0)

	local searchInput = create("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -59, 1, 0),
		Text = "",
		PlaceholderText = "Search",
		PlaceholderColor3 = T.TextMuted,
		TextColor3 = T.TextPrimary,
		Font = T.FontRegular,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 6,
	}, searchFrame)

	win._searchInput = searchInput
	local menu = create("TextButton", {
		Name = "QuickActions", Size = UDim2.fromOffset(27, 32), Position = UDim2.new(1,-27,0,0),
		BackgroundTransparency = 1, Text = "•••", TextSize = 12, TextColor3 = T.TextSecondary,
		Font = T.FontSemiBold, ZIndex = 7,
	}, searchFrame)
	menu.Activated:Connect(function() win:_actions() end)
	win:_attachTooltip(menu, "Favorites, notifications and shortcuts")
	searchInput.Focused:Connect(function() win:_search() end)
	local searchFocus, searchFocusT = false, 0
	searchInput.Focused:Connect(function() searchFocus = true end)
	searchInput.FocusLost:Connect(function() searchFocus = false end)
	searchInput:GetPropertyChangedSignal("Text"):Connect(function()
		win._searchQuery = string.lower(searchInput.Text)
		win:_search()
	end)
	win._animators[#win._animators + 1] = function(dt)
		searchFocusT = damp(searchFocusT, searchFocus and 1 or 0, dt, T.AnimSpeed)
		searchStroke.Color = fieldBorder(T, searchInput, searchFocusT)
		searchInput.TextColor3 = searchInput.Interactable and T.TextPrimary or T.TextMuted
		searchIcon:SetColor(T.TextMuted:Lerp(T.Accent, searchFocusT))
	end

	-- Window Controls (Minimize & Close)
	local minBtn = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -spacing.edge - 36, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = T.Elevated,
		ZIndex = 5,
	}, topBar)
	addCorner(minBtn, 7)
	win:_registerGlassSurface(minBtn, "Widget")
	addStroke(minBtn, T.BorderDefault, 1)
	local minIcon = buildIcon(minBtn, "minus", 12, T.TextSecondary, 6)
	minIcon.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	minIcon.Frame.Position = UDim2.fromScale(0.5, 0.5)
	minBtn.MouseEnter:Connect(function() minBtn.BackgroundColor3 = T.Hover; minIcon:SetColor(T.TextPrimary) end)
	minBtn.MouseLeave:Connect(function() minBtn.BackgroundColor3 = T.Elevated; minIcon:SetColor(T.TextSecondary) end)
	minBtn.MouseButton1Click:Connect(function() win:Toggle(false) end)

	local closeBtn = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -spacing.edge, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = T.Elevated,
		ZIndex = 5,
	}, topBar)
	addCorner(closeBtn, 7)
	win:_registerGlassSurface(closeBtn, "Widget")
	local closeStroke = addStroke(closeBtn, T.BorderDefault, 1)
	local closeIcon = buildIcon(closeBtn, "close", 12, T.TextSecondary, 6)
	closeIcon.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Frame.Position = UDim2.fromScale(0.5, 0.5)
	closeBtn.MouseEnter:Connect(function()
		closeBtn.BackgroundColor3 = T.Danger; closeStroke.Color = T.Danger; closeIcon:SetColor(T.TextPrimary)
	end)
	closeBtn.MouseLeave:Connect(function()
		closeBtn.BackgroundColor3 = T.Elevated; closeStroke.Color = T.BorderDefault; closeIcon:SetColor(T.TextSecondary)
	end)
	closeBtn.MouseButton1Click:Connect(function() win:Destroy() end)

	if opts.MenuCursor ~= false then setupMenuCursor(win,closeBtn) end

	local dragging, startPos = false, nil
	local function dragWindow(handle)
		bindDrag(win,handle,function(p)
			-- Leave the search field, window buttons and their text selection alone.
			if dragging or (handle == topBar and p.X >= searchFrame.AbsolutePosition.X) then return false end
			dragging, startPos = true, win._basePos
		end,function(d)
			win._basePos = UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
			main.Position = win._basePos
		end,function() dragging = false end)
	end
	dragWindow(topBar)
	dragWindow(brandArea)

	-- Main Body Container
	local body = create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(sideW, 56),
		Size = UDim2.new(1, -sideW, 1, -56),
		ZIndex = 3,
	}, main)
	win._body = body

	-- Resize grip (bottom-right). The window is centre-anchored, so the centre moves by
	-- half the size change to keep the top-left corner where it was.
	function win:SetSize(w, h)
		local vp = gui.AbsoluteSize
		local sc = math.max(self.Scale, 0.01)
		local margin = opts.AutoScale ~= false and not self._requestedScale and 16 or 0
		local function limit(value, minimum, available)
			local size = math.max(minimum, math.floor(value + 0.5))
			if available <= margin then return size end
			return math.min(size, math.max(minimum, math.floor((available - margin) / sc + 0.001)))
		end
		w, h = limit(w, MIN_W, vp.X), limit(h, MIN_H, vp.Y)
		local cur = main.Size
		main.Size = UDim2.fromOffset(w, h)
		self:_fitViewport()
		local dw = w * self.Scale - cur.X.Offset * sc
		local dh = h * self.Scale - cur.Y.Offset * sc
		local bp = self._basePos
		self._basePos = UDim2.new(bp.X.Scale, bp.X.Offset + dw / 2, bp.Y.Scale, bp.Y.Offset + dh / 2)
		main.Position = self._basePos
	end
	function win:GetSize() return main.Size.X.Offset, main.Size.Y.Offset end

	if opts.Resizable ~= false then
		local grip = create("TextButton", {
			Name = "ResizeGrip",
			AutoButtonColor = false,
			Text = "",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromOffset(shellRadius, spacing.edge),
			BackgroundTransparency = 1,
			ZIndex = 40,
		}, main)
		-- Keep the hit target below the scrollbar and the marks inside the curved rim.
		local marks = {}
		for i, length in ipairs({ 10, 6 }) do
			local inset = i == 1 and 11 or 8
			local mark = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, -inset, 1, -inset),
				Size = UDim2.fromOffset(length, 1),
				Rotation = -45,
				BackgroundColor3 = T.TextMuted,
				BorderSizePixel = 0,
				ZIndex = 41,
			}, grip)
			addPill(mark)
			marks[i] = mark
		end
		local function tintGrip(color)
			for _, mark in ipairs(marks) do mark.BackgroundColor3 = color end
		end
		grip.MouseEnter:Connect(function() tintGrip(T.TextPrimary) end)
		grip.MouseLeave:Connect(function() tintGrip(T.TextMuted) end)
		local startW, startH, startScale
		bindDrag(win,grip,function()
			startScale = math.max(win.Scale,0.01)
			startW, startH = win:GetSize()
		end,function(d)
			win:SetSize(startW + d.X/startScale,startH + d.Y/startScale)
		end)
	end

	-- Use the current shell size and GUI bounds, even after a camera change.
	-- Explicit SetScale calls opt out of auto-fit.
	function win:_fitViewport()
		if self._destroyed then return end
		local vp = gui.AbsoluteSize
		local w, h = self:GetSize()
		if not self._requestedScale and opts.AutoScale ~= false and vp.X > 24 and vp.Y > 24 then
			self.Scale = math.min(1, (vp.X - 16) / math.max(w, 1), (vp.Y - 16) / math.max(h, 1))
		else
			self.Scale = self._requestedScale or 1
		end
		mainScale.Scale = self.Scale
		shadowScale.Scale = self.Scale
		shadow.Size = main.Size
		-- A manual scale may exceed the viewport. Keep the header pinned and
		-- shorten only the scrolling regions, without changing GetSize().
		local overflow = vp.Y > 0 and math.max(0, h - math.floor(vp.Y / self.Scale)) or 0
		body.Size = UDim2.new(1, -sideW, 1, -56 - overflow)
		navList.Size = UDim2.new(1, -16, 1, -168 - overflow)
		footCard.Position = UDim2.new(0, 16, 1, -46 - overflow)
		local searchWidth = math.clamp(w - sideW - 258, 96, 200)
		searchFrame.Size = UDim2.fromOffset(searchWidth, 32)
		pageTitle.Size = UDim2.new(0, math.max(0, w - sideW - searchWidth - 72 - 3 * spacing.edge), 1, 0)
	end
	win:_fitViewport()
	win._conns[#win._conns + 1] = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		win:_fitViewport()
	end)

	--========================================================================--
	--  Toast Notification Stack
	--========================================================================--

	-- Toasts are positioned manually (no UIListLayout) so the stack can glide
	local toastStack = create("Frame", {
		Name = "Notifications",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -spacing.edge, 1, -spacing.edge),
		Size = UDim2.fromOffset(300, 1),
		ZIndex = 70,
	}, gui)
	win._toastStack = toastStack
	win._toasts = {}

	--========================================================================--
	--  High-Detail Splash Loading Screen
	--========================================================================--

	local splash = create("Frame", {
		Name = "KetamineSplash",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(370, 276),
		BackgroundColor3 = T.Shell,
		ClipsDescendants = true,
		Visible = not win._loadingDone,
		ZIndex = 60,
	}, gui)
	addCorner(splash, 16)
	local splashStroke = addStroke(splash, T.BorderDefault, 1)
	local splashScale = create("UIScale", { Scale = 0.88 }, splash)

	local splashGlow = create("Frame", {
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 145),
		BackgroundColor3 = T.Accent,
		BackgroundTransparency = 0.90,
		ZIndex = 61,
	}, splash)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.65, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, splashGlow)

	local splashMol = buildKetamineLogo(splash, 176, 136, T.Accent, 1.8, "splash", 62, T.TextPrimary, T.Shell)
	splashMol.Container.AnchorPoint = Vector2.new(0.5, 0)
	splashMol.Container.Position = UDim2.new(0.5, 0, 0, 18)
	splashMol:SetReveal(0)

	local splashTitle = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 164),
		Size = UDim2.new(1, 0, 0, 22),
		Text = splashWordmark(win.Title),
		Font = T.FontSemiBold,
		TextSize = 17,
		TextColor3 = T.TextPrimary,
		ZIndex = 62,
	}, splash)

	local splashSub = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 190),
		Size = UDim2.new(1, 0, 0, 16),
		Text = (opts.Subtitle or "C₁₃H₁₆ClNO  ·  237.72 g/mol") .. "  ·  v" .. Ketamine.Version,
		Font = T.FontMono,
		TextSize = 10,
		TextColor3 = T.TextMuted,
		ZIndex = 62,
	}, splash)

	local barTrack = create("Frame", {
		Position = UDim2.fromOffset(52, 228),
		Size = UDim2.new(1, -104, 0, 4),
		BackgroundColor3 = T.Elevated,
		BorderSizePixel = 0,
		ZIndex = 62,
	}, splash)
	addPill(barTrack)

	local barFill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 63,
	}, barTrack)
	addPill(barFill)
	create("UIGradient", { Color = ColorSequence.new(T.AccentDeep, T.Accent) }, barFill)

	-- Open / Close Keybind Listener (Default: K — safely ignored while typing!)
	win._conns[#win._conns + 1] = UserInputService.InputBegan:Connect(function(input, gp)
		if win._listeningKey or win._gui:FindFirstChild("DialogBackdrop") then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then win._consumedKey = nil end
		if win.Visible and win:_shortcut(input, gp) then
			win._consumedKey = input
			return
		end
		if gp then return end
		-- A closed window should not treat the search chord as a bare K.
		if input.KeyCode == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftMeta)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightMeta) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then return end
		if UserInputService:GetFocusedTextBox() ~= nil then return end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == win.ToggleKey then
			win:Toggle()
		end
	end)

	--========================================================================--
	--  Single Unified RunService.RenderStepped Loop
	--========================================================================--

	local loadElapsed, loadTotal = 0, 1.45
	local fadeSnap = nil
	local reflectionX = 0
	local ramps, rampLevel, palette = {}, nil, nil

	local function captureFadeSnapshot()
		local snap = {}
		local function record(inst)
			if inst:IsA("GuiObject") then
				if inst.BackgroundTransparency < 0.999 then
					snap[#snap + 1] = { inst = inst, prop = "BackgroundTransparency", base = inst.BackgroundTransparency }
				end
				if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
					if inst.TextTransparency < 0.999 then
						snap[#snap + 1] = { inst = inst, prop = "TextTransparency", base = inst.TextTransparency }
					end
				end
				if inst:IsA("ScrollingFrame") then
					snap[#snap + 1] = { inst = inst, prop = "ScrollBarImageTransparency", base = inst.ScrollBarImageTransparency }
				end
				if inst:IsA("ImageLabel") or inst:IsA("ImageButton") or inst:IsA("ViewportFrame") then
					if inst.ImageTransparency < 0.999 then
						snap[#snap + 1] = { inst = inst, prop = "ImageTransparency", base = inst.ImageTransparency }
					end
				end
			elseif inst:IsA("Path2D") then
				if inst.Visible then
					snap[#snap + 1] = { inst = inst, prop = "__path", base = inst.Color3, bg = PATH_BG[inst] or T.Shell }
				end
			elseif inst:IsA("UIStroke") then
				if inst.Transparency < 0.999 then
					snap[#snap + 1] = { inst = inst, prop = "Transparency", base = inst.Transparency }
				end
			end
		end
		record(main)
		for _, d in ipairs(main:GetDescendants()) do
			-- Cursor glow manages its own fade.
			if d.Name ~= "CursorGlow" and (not d.Parent or d.Parent.Name ~= "CursorGlow") then
				record(d)
			end
		end
		return snap
	end

	local function applyFadeSnapshot(snap, alpha)
		for i = 1, #snap do
			local rec = snap[i]
			if rec.inst and rec.inst.Parent then
				if rec.prop == "__path" then
					rec.inst.Color3 = rec.bg:Lerp(rec.base, alpha)
					rec.inst.Visible = alpha > 0.02
				else
					rec.inst[rec.prop] = lerp(1, rec.base, alpha)
				end
			end
		end
	end

	win._conns[#win._conns + 1] = RunService.RenderStepped:Connect(function(dt)
		if win._destroyed or not gui or not gui.Parent then
			win:Destroy()
			return
		end
		dt = math.clamp(dt, 0.001, 0.05)

		-- 1. Startup splash animation
		if not win._loadingDone then
			loadElapsed += win:_motion() and dt or loadTotal
			local p = math.clamp(loadElapsed / loadTotal, 0, 1)
			local alpha
			if loadElapsed < 0.42 then
				alpha = easeOutCubic(loadElapsed / 0.42)
			elseif loadElapsed < 1.08 then
				alpha = 1
			else
				alpha = 1 - easeOutCubic((loadElapsed - 1.08) / 0.37)
			end
			local tr = 1 - alpha
			splash.BackgroundTransparency = tr
			splashStroke.Transparency = tr
			splashGlow.BackgroundTransparency = lerp(1, 0.90, alpha)
			splashTitle.TextTransparency = tr
			splashSub.TextTransparency = tr
			barTrack.BackgroundTransparency = tr
			barFill.BackgroundTransparency = tr
			barFill.Size = UDim2.fromScale(easeOutCubic(p), 1)
			splashScale.Scale = lerp(0.88, 1.0, easeOutCubic(math.clamp(loadElapsed / 0.48, 0, 1)))
			splashMol:SetReveal(easeOutCubic(math.clamp((loadElapsed - 0.08) / 0.8, 0, 1)))
			splashMol:SetTransparency(tr)

			if loadElapsed >= loadTotal then
				win._loadingDone = true
				win._settled = true
				splash:Destroy()
				-- Let animators settle initial active tab/toggles for 1 tick before snapshotting fade bases
				for i = #win._animators, 1, -1 do
					pcall(win._animators[i], 1)
				end
				fadeSnap = captureFadeSnapshot()
				applyFadeSnapshot(fadeSnap, 0)
				main.Visible = win.Visible
			end
			return
		end

		-- Auto-load a saved profile once the user's script has finished building widgets
		if win._autoLoad then
			local name = win._autoLoad
			win._autoLoad = nil
			task.spawn(function()
				if win._destroyed then return end
				local loaded = win:LoadConfig(name)
				if loaded and not win._destroyed then
					win:Notify({ Title = "Config loaded", Message = "Applied profile '" .. tostring(name) .. "'.", Type = "success" })
				end
			end)
		end

		-- 2. Native 2x Retina Fade + Glide Open/Close (ZERO CanvasGroup pixelation, ZERO UIScale reflow!)
		local vp = gui.AbsoluteSize
		-- Oversized manual scales must still allow either edge to be dragged into view.
		local dx = math.abs(vp.X - main.Size.X.Offset * win.Scale) / 2
		local dy = (vp.Y - main.Size.Y.Offset * win.Scale) / 2
		local base = win._basePos
		local y = dy < 0 and -dy or math.clamp(base.Y.Offset, -dy, dy)
		if math.abs(base.X.Offset) > dx or y ~= base.Y.Offset then
			win._basePos = UDim2.new(0.5, math.clamp(base.X.Offset, -dx, dx), 0.5, y)
		end
		if dragging then main.Position = win._basePos end
		if win:_motion() then
			if win.Visible then
				win._openProg = math.min(1, win._openProg + dt / 0.22)
			else
				win._openProg = math.max(0, win._openProg - dt / 0.15)
			end
		else
			win._openProg = win.Visible and 1 or 0
		end

		-- Use one continuous curve so reversing direction never jumps.
		local eased = win._openProg ^ 2 * (3 - 2 * win._openProg)
		local isTransitioning = (eased > 0.005 and eased < 0.999)

		if isTransitioning and not fadeSnap then
			if not win._settled then
				win._settled = true
				for i = #win._animators, 1, -1 do
					pcall(win._animators[i], 1, dt)
				end
			end
			fadeSnap = captureFadeSnapshot()
		end

		if eased <= 0.005 then
			main.Visible = false
			-- Restore the live controls while hidden so subsequent changes survive reopening.
			if fadeSnap then
				applyFadeSnapshot(fadeSnap, 1)
				fadeSnap = nil
			end
		elseif eased >= 0.999 then
			if fadeSnap then
				applyFadeSnapshot(fadeSnap, 1)
				fadeSnap = nil
			end
			main.Visible = true
			if not dragging then main.Position = win._basePos end
		else
			main.Visible = true
			if not dragging then
				local slideY = math.floor((1 - eased) * 16 + 0.5)
				local bp = win._basePos
				main.Position = UDim2.new(bp.X.Scale, bp.X.Offset, bp.Y.Scale, bp.Y.Offset + slideY)
			end
		end

		shadow.Visible = main.Visible
		if shadow.Visible then
			shadow.Position = main.Position + UDim2.fromOffset(0, 3 * win.Scale)
			for i, edge in ipairs(shadows) do
				edge.Transparency = 1 - 0.05 * eased / i
			end
		end

		local target = win.LiquidGlass and 1 or 0
		local g = win:_motion() and damp(win._glassT, target, dt, T.AnimSpeed) or target
		if math.abs(target - g) < 0.001 then g = target end
		if g > 0 and main.Visible then
			local x = 0
			if win:_motion() and UserInputService.MouseEnabled then
				local mouseX = UserInputService:GetMouseLocation().X - main.AbsolutePosition.X
				x = math.clamp(mouseX / math.max(main.AbsoluteSize.X, 1) - 0.5, -0.5, 0.5)
			end
			reflectionX = win:_motion() and damp(reflectionX, x, dt, 8) or 0
			reflection.Offset = Vector2.new(reflectionX * 0.44, 0)
			shellRim.Rotation = 58 + reflectionX * 36
		end
		if g ~= win._glassT or win._lastOpacity ~= win.BackdropOpacity then
			win._glassT = g
			win._lastOpacity = win.BackdropOpacity
			win._materialDirty = true
		end

		local stepDt = win:_motion() and dt or 1
		for i = #win._animators, 1, -1 do
			local ok, remove = pcall(win._animators[i], stepDt, dt)
			if not ok or remove == true then
				table.remove(win._animators, i)
			end
		end
		if isTransitioning and fadeSnap then
			applyFadeSnapshot(fadeSnap, eased)
		end

		-- Apply live materials last. A snapshot can predate a profile load or
		-- an opacity change, and must never overwrite the current backdrop.
		if win._materialDirty or isTransitioning then
			win._materialDirty = isTransitioning
			local alpha = isTransitioning and eased or 1
			highlight.BackgroundTransparency = 1 - (0.23 + 0.45 * win:_glassTransparency()) * g * alpha
			if rampLevel ~= g or palette ~= win._palette then
				palette = win._palette
				table.clear(ramps)
				rampLevel = g
			end
			for _, surface in ipairs(win._glassTargets) do
				local role = surface.role
				local transparency = 0
				if role == "Shell" then
					transparency = win:_glassTransparency()
				elseif role == "Card" then
					transparency = win:_cardTransparency()
				elseif role == "Input" or role == "Elevated" or role == "Widget" then
					transparency = win:_glassTransparency() * math.clamp(T.WidgetTransparency, 0, 1)
					if role == "Widget" then transparency *= 0.5 end
				end
				local frame = surface.frame
				frame.BackgroundTransparency = lerp(1, transparency, alpha)
				if g > 0 then
					ramps[role] = ramps[role] or glassRamp(role, g)
					surface.shade.Color = ramps[role]
				end
				surface.shade.Enabled = g > 0
				if role ~= "Widget" then
					frame.BackgroundColor3 = g > 0 and Color3.new(1, 1, 1) or T[role]
				end
				if surface.stroke then
					local intensity = role == "Shell" and 0.81 or 0.39
					surface.stroke.Color = surface.border:Lerp(T.GlassLight, g * intensity)
					surface.rim.Enabled = g > 0
				end
			end
		end

	end)

	win:_initMenus()
	if opts.Watermark then win:SetWatermark(opts.Watermark) end
	if opts.KeybindList then win:SetKeybindList(true) end
	local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	if opts.MobileButton == true or (opts.MobileButton ~= false and touchOnly) then
		win:_buildMobileButton()
	end

	if _G then _G._KetamineActiveWindow = win end
	return win
end

-- Preserve the public 0.4..1 input and limit scene contrast at the low end.
function WindowMT:_glassTransparency()
	local amount = math.clamp((1 - self.BackdropOpacity) / 0.6, 0, 1)
	return math.clamp(self.Theme.GlassTransparency, 0, 1) * amount * self._glassT
end

function WindowMT:_cardTransparency()
	return self:_glassTransparency() * math.clamp(self.Theme.CardTransparency, 0, 1)
end

local function releaseTextFocus(container)
	local focused = UserInputService:GetFocusedTextBox()
	if focused and focused:IsDescendantOf(container) then focused:ReleaseFocus() end
end

function WindowMT:Toggle(state)
	if state == nil then self.Visible = not self.Visible else self.Visible = state end
	if not self.Visible then
		releaseTextFocus(self._gui)
		if self._releaseCursor then self:_releaseCursor() end
		for _, stop in ipairs(self._stopDrags) do stop() end
		self._assigning = nil
		self:_editWidgets(false)
		self:_closeMenu()
	end
	if not self.Visible and self._activeKeyListener then self._activeKeyListener:_cancelListen() end
end

function WindowMT:SetToggleKey(keyCode)
	self.ToggleKey = keyCode
	if self._footKeyLbl then
		self._footKeyLbl.Text = formatKeyName(keyCode)
		self:_fitFootKey()
	end
end

-- Size the sidebar key pill to its text so the key always sits in the middle
function WindowMT:_fitFootKey()
	local lbl, pill = self._footKeyLbl, self._footKeyPill
	if not (lbl and pill) then return end
	local ok, size = pcall(function()
		return TextService:GetTextSize(lbl.Text, 12, measureFont(self.Theme.FontMono, true), Vector2.new(400, 24))
	end)
	pill.Size = UDim2.fromOffset(math.max(24, math.ceil(ok and size.X or #lbl.Text * 7) + 16), 24)
end

-- One bounded overlay for search results, quick actions and control menus.
function WindowMT:_initMenus()
	local T = self.Theme
	local frame = create("Frame", {Name = "QuickMenu", Visible = false, Active = true,
		BackgroundColor3 = T.Card, ZIndex = 81}, self._gui)
	addCorner(frame, 10)
	local paint = self:_floatingGlass(frame, addStroke(frame, T.BorderDefault, 1))
	local scale = create("UIScale", {}, frame)
	local list = create("ScrollingFrame", {Size = UDim2.new(1,-12,1,-12), Position = UDim2.fromOffset(6,6),
		BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 82}, frame)
	self:_styleScrollbar(list)
	self._menu = {frame=frame, list=list, scale=scale, rows={}, index=1}
	self._animators[#self._animators+1] = function()
		if frame.Visible then
			paint(1)
			frame.BackgroundTransparency *= 0.35
			self:_positionMenu()
		end
	end
	self._conns[#self._conns+1] = UserInputService.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		self._assigning = nil
		if not frame.Visible then return end
		local point = Vector2.new(i.Position.X,i.Position.Y)
		local function inside(x)
			local d = point - x.AbsolutePosition
			return d.X >= 0 and d.Y >= 0 and d.X <= x.AbsoluteSize.X and d.Y <= x.AbsoluteSize.Y
		end
		if not inside(frame) and not inside(self._searchInput) then self:_closeMenu() end
	end)
end

function WindowMT:_positionMenu()
	local m, vp, input = self._menu, self._gui.AbsoluteSize, self._searchInput.Parent
	local sc = math.max(0.05, math.min(self.Scale, (vp.X-16)/300, (vp.Y-16)/120))
	local point = (m.point or (input.AbsolutePosition + input.AbsoluteSize)) - self._gui.AbsolutePosition
	local h = math.min(m.height, 316, (vp.Y-16)/sc)
	m.scale.Scale = sc
	m.frame.Size = UDim2.fromOffset(300,h)
	local x = point.X - (m.point and 0 or 300*sc)
	m.frame.Position = UDim2.fromOffset(math.clamp(x,8,math.max(8,vp.X-300*sc-8)),
		math.clamp(point.Y+5,8,math.max(8,vp.Y-h*sc-8)))
end

function WindowMT:_closeMenu()
	local m = self._menu
	if not m then return end
	m.frame.Visible = false
	m.searching = false
	if self._searchInput:IsFocused() then self._searchInput:ReleaseFocus() end
	if self._searchInput.Text ~= "" then self._searchInput.Text = "" end
	m.rows = {}
	m.list:ClearAllChildren()
end

function WindowMT:_selectResult(index)
	local m = self._menu
	m.index = math.clamp(index,1,#m.rows)
	for i, item in ipairs(m.rows) do
		item.button.BackgroundTransparency = i == m.index and 0 or 1
	end
	local item = m.rows[m.index]
	local top = m.list.CanvasPosition.Y
	local height = m.frame.Size.Y.Offset - 12
	if item.y < top or item.y+item.h > top+height then
		m.list.CanvasPosition = Vector2.new(0,math.max(0,item.y+item.h > top+height and item.y+item.h-height or item.y))
	end
end

function WindowMT:_showMenu(rows, point, searching)
	local m, T = self._menu, self.Theme
	if not searching then self:_closeMenu() end
	if self._colorPopup and self._colorPopup.open then self._colorPopup.close() end
	m.point, m.searching, m.rows = point, searching, rows
	m.list:ClearAllChildren()
	local y = 0
	for i, item in ipairs(rows) do
		item.y, item.h = y, item[3] and 46 or 32
		local b = create("TextButton", {AutoButtonColor=false, Text="", BackgroundColor3=T.Hover,
			Size=UDim2.new(1,-4,0,item.h), Position=UDim2.fromOffset(0,y), ZIndex=83},m.list)
		item.button = b
		addCorner(b,6)
		local function line(value, top, color, size)
			create("TextLabel",{Text=value, TextColor3=color, TextSize=size, Font=T.FontMedium,
				TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd,
				BackgroundTransparency=1,Position=UDim2.fromOffset(10,top), Size=UDim2.new(1,-20,0,18),ZIndex=84},b)
		end
		line(item[1],item[3] and 4 or 7,item.color or T.TextPrimary,13)
		if item.swatch then
			local dot = create("Frame",{Size=UDim2.fromOffset(16,16),Position=UDim2.new(1,-26,0,8),BackgroundColor3=item.swatch,ZIndex=84},b)
			addCorner(dot,5)
		end
		if item[3] then line(item[3],23,T.TextMuted,11) end
		b.MouseEnter:Connect(function() self:_selectResult(i) end)
		b.Activated:Connect(function() self:_runResult(i) end)
		y += item.h
	end
	m.list.CanvasSize = UDim2.fromOffset(0,y)
	m.list.CanvasPosition = Vector2.zero
	m.height = y+12
	self:_positionMenu()
	m.frame.Visible = true
	self:_selectResult(1)
end

function WindowMT:_runResult(index)
	local item = self._menu.rows[index]
	if not item or not item[2] then return end
	self:_closeMenu()
	item[2]()
end

function WindowMT:_jump(obj)
	if obj._destroyed or obj._hidden then return end
	local sec = obj._section
	local opening = sec:IsCollapsed()
	sec._tab:Select()
	sec:SetCollapsed(false)
	local col = sec._card.Parent
	local function reveal()
		if obj._destroyed or self._destroyed or self._activeTab ~= sec._tab then return end
		local top = obj._root.AbsolutePosition.Y - col.AbsolutePosition.Y + col.CanvasPosition.Y
		local max = math.max(0,col.AbsoluteCanvasSize.Y-col.AbsoluteWindowSize.Y)
		col.CanvasPosition = Vector2.new(0,math.clamp(top-46*self.Scale,0,max))
	end
	if opening then task.delay(self:_motion() and 0.3 or 0.05,reveal) else task.defer(reveal) end
end

function WindowMT:_search(favorites)
	if not self._menu or not (favorites or self._searchInput:IsFocused() or self._searchQuery ~= "") then return end
	local rows, q = {}, favorites and "" or self._searchQuery
	for _, tab in ipairs(self._tabs) do
		for _, sec in ipairs(tab._sections) do
			for _, obj in ipairs(sec._widgets) do
				local path = tab.Name .. "  /  " .. sec.Title
				local name = obj._name or obj._searchText or sec.Title
				if obj._kind == "AddLabel" or obj._kind == "AddButton" then name = obj._searchText end
				name = name:gsub("<[^>]+>","")
				local text = string.lower(path .. " " .. name .. " " .. (obj._searchText or ""))
				local pinned = self._pinned[obj._id]
				if not obj._hidden and (not favorites or pinned) and text:find(q,1,true) then
					local action = function() self:_jump(obj) end
					table.insert(rows,{(pinned and "★  " or "") .. name,action,path})
				end
			end
		end
	end
	if #rows == 0 then
		rows[1] = favorites and {"No favorites yet",nil,"Right-click a control to pin it."} or {"No matches",nil,"Try a tab, section or setting name."}
	end
	self:_showMenu(rows,nil,not favorites)
end

function WindowMT:_shortcut(input,gp)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local k, m = input.KeyCode, self._menu
	local focus = UserInputService:GetFocusedTextBox()
	if m and m.frame.Visible then
		if k == Enum.KeyCode.Escape then self:_closeMenu(); return true end
		if k == Enum.KeyCode.Up or k == Enum.KeyCode.Down then self:_selectResult(m.index+(k==Enum.KeyCode.Up and -1 or 1)); return true end
		if k == Enum.KeyCode.Return or k == Enum.KeyCode.KeypadEnter then self:_runResult(m.index); return true end
	end
	if self._editing and k == Enum.KeyCode.Escape then self:_editWidgets(false); return true end
	if self._assigning and k == Enum.KeyCode.Escape then self._assigning = nil; return true end
	if gp or focus then return end
	if self._assigning then
		local obj = self._assigning
		self._assigning = nil
		if k ~= Enum.KeyCode.Escape and k ~= Enum.KeyCode.Unknown then
			local conflict = self:_keyConflict(obj,k)
			if conflict then
				self:Notify({Title="Already assigned", Message=formatKeyName(k) .. " is used by " .. conflict,Type="warning"})
			else
				obj._shortcutKey = k
				self._bindings[obj] = true
				if self._profileChanged then self._profileChanged() end
				self:Notify({Title=obj._name,Message="Assigned " .. formatKeyName(k)})
			end
		end
		return true
	end
	local function down(key) return UserInputService:IsKeyDown(key) end
	if down(Enum.KeyCode.LeftControl) or down(Enum.KeyCode.RightControl) or down(Enum.KeyCode.LeftMeta) or down(Enum.KeyCode.RightMeta) then
		if k == Enum.KeyCode.K then self._searchInput:CaptureFocus(); return true end
		if k == Enum.KeyCode.Z then
			if down(Enum.KeyCode.LeftShift) or down(Enum.KeyCode.RightShift) then self:Redo() else self:Undo() end
			return true
		end
	else
		for obj in pairs(self._bindings) do
			if obj._shortcutKey == k and not obj._disabled and not obj._hidden then
				obj:Set(not obj:Get())
				return true
			end
		end
	end
end

function WindowMT:SetCompact(enabled)
	if self._profileChanged and not self._importing and self._compact ~= enabled then self._profileChanged() end
	self._compact = enabled == true
	for _,tab in ipairs(self._tabs) do
		for _,sec in ipairs(tab._sections) do
			local holder = sec._holder
			holder:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0,self._compact and 5 or spacing.row)
			local pad = holder:FindFirstChildOfClass("UIPadding")
			pad.PaddingTop = UDim.new(0,self._compact and 8 or spacing.card)
			pad.PaddingBottom = pad.PaddingTop
		end
	end
end

-- Keep a preset and its accent in the same undo entry.
function WindowMT:_choosePalette(name)
	if not self._presetControl then
		local win = self
		self._presetControl = {_history=true}
		function self._presetControl:Set(pair)
			win:_applyPalette(pair[1],true)
			if win.Flags["ui.accent"] then win:SetFlag("ui.accent",pair[2]) else win:SetAccent(pair[2]) end
		end
	end
	local before = {self._palette or "",self.Theme.Accent}
	self._choosingPalette = true
	self:_applyPalette(name)
	self._choosingPalette = nil
	self:_change(self._presetControl,before,{name,self.Theme.Accent})
end

function WindowMT:_applyPalette(name, skipAccent)
	local theme = name == "" and self._baseTheme or Ketamine.Themes[name]
	if not theme then return end
	for _,key in ipairs({"Shell","Card","Sidebar","Input","Elevated","Hover","NavActive","GlassTint"}) do
		self.Theme[key] = theme[key] or Ketamine.DefaultTheme[key]
	end
	self._palette = name
	self._materialDirty = true
	local accent = theme.Accent or Color3.fromRGB(238,238,242)
	if not skipAccent then
		if self.Flags["ui.accent"] then self:SetFlag("ui.accent",accent) else self:SetAccent(accent) end
	end
	if self._profileChanged and not self._importing then self._profileChanged() end
end

function WindowMT:_themes()
	local rows = {}
	for _,name in ipairs({"Indigo","Obsidian","Arctic","Rose","Midnight","Graphite"}) do
		local theme = Ketamine.Themes[name]
		local accent = theme.Accent or Color3.fromRGB(238,238,242)
		table.insert(rows,{name,function() self:_choosePalette(name) end,swatch=accent})
	end
	self:_showMenu(rows)
end

function WindowMT:_editWidgets(enabled,reset)
	self._editing = enabled
	for _,widget in ipairs(self._editors or {}) do
		widget.stop()
		if reset then widget.reset() end
	end
	if reset and self._profileChanged then self._profileChanged() end
	if enabled then self:Notify({Title="Edit widgets",Message="Drag to move. Drag the lower right to resize. Press Escape to finish."}) end
end

function WindowMT:_editableWidget(frame)
	self._editors = self._editors or {}
	local scale = create("UIScale",{Scale=1},frame)
	local target = create("TextButton",{Name="WidgetHandle",Visible=false,AutoButtonColor=false,
		BackgroundTransparency=0.9,BackgroundColor3=self.Theme.Accent,Text="◢  ",TextColor3=self.Theme.TextPrimary,
		TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Bottom,ZIndex=76},self._gui)
	addCorner(target,9)
	local editStroke = addStroke(target,self.Theme.Accent,1)
	local original, anchor = frame.Position, frame.AnchorPoint
	self:_onAccent(function(c) target.BackgroundColor3 = c; editStroke.Color = c end)
	local moving, origin, resizing, initial, changed
	local editor = {}
	table.insert(self._editors,editor)
	function editor.reset() frame.Position, frame.AnchorPoint, scale.Scale = original, anchor, 1 end
	local function place(p)
		local size = self._gui.AbsoluteSize-frame.AbsoluteSize
		local function snap(v, limit)
			if v < 24 then return math.min(12,math.max(0,limit)) end
			if v > limit-24 then return math.max(0,limit-12) end
			return v
		end
		frame.AnchorPoint = Vector2.zero
		frame.Position = UDim2.fromOffset(snap(p.X,size.X),snap(p.Y,size.Y))
	end
	editor.name = frame.Name
	function editor.read()
		if frame.AnchorPoint ~= Vector2.zero then return false end
		return {frame.Position.X.Offset,frame.Position.Y.Offset,scale.Scale}
	end
	function editor.restore(state)
		if state == false then editor.reset(); return end
		if type(state) ~= "table" or type(state[1]) ~= "number" or type(state[2]) ~= "number" or type(state[3]) ~= "number" then return end
		scale.Scale = math.clamp(state[3],0.7,1.6)
		place(Vector2.new(state[1],state[2]))
	end
	editor.stop = bindDrag(self,target,function(p)
		if not self._editing then return false end
		moving, changed, initial = true, false, scale.Scale
		origin = frame.AbsolutePosition-self._gui.AbsolutePosition
		local edge = frame.AbsolutePosition+frame.AbsoluteSize
		resizing = edge.X-p.X < 26 and edge.Y-p.Y < 26
	end,function(d)
		if not changed and math.abs(d.X)+math.abs(d.Y)<3 then return end
		changed = true
		if resizing then
			scale.Scale = math.clamp(initial+(d.X+d.Y)/220,0.7,1.6)
			place(origin)
		else
			place(origin+Vector2.new(d.X,d.Y))
		end
	end,function()
		moving = false
		if changed and self._profileChanged then self._profileChanged() end
	end)
	table.insert(self._animators,function()
		target.Visible = self._editing == true and frame.Visible and self.Visible
		if frame.AnchorPoint == Vector2.zero and not moving then
			local p = frame.Position
			local limit = self._gui.AbsoluteSize-frame.AbsoluteSize
			if p.X.Offset>limit.X or p.Y.Offset>limit.Y then place(Vector2.new(p.X.Offset,p.Y.Offset)) end
		end
		if target.Visible then
			local p = frame.AbsolutePosition-self._gui.AbsolutePosition
			target.Position = UDim2.fromOffset(p.X,p.Y)
			target.Size = UDim2.fromOffset(frame.AbsoluteSize.X,frame.AbsoluteSize.Y)
		end
	end)
end

function WindowMT:_actions()
	local rows = {
		{"Favorites",function() self:_search(true) end,"Right-click a setting to pin it"},
		{"Notifications",function()
			local items = {}
			for _, note in ipairs(self._notices) do
				table.insert(items,{note[1],function() self:Dialog({Title=note[1],Content=note[2]}) end,note[2]})
			end
			if #items == 0 then items[1]={"No notifications yet"} end
			self:_showMenu(items)
		end},
		{"Undo",function() self:Undo() end}, {"Redo",function() self:Redo() end},
		{"Theme presets",function() self:_themes() end},
		{self._compact and "Use regular spacing" or "Use compact spacing",function() self:SetCompact(not self._compact) end},
		{self._editing and "Finish editing widgets" or "Edit widgets",function() self:_editWidgets(not self._editing) end},
		{"Reset widget positions",function() self:_editWidgets(false,true) end},
	}
	self:_showMenu(rows)
end
--========================================================================--
--  Toast Notifications
--  • Type badge (accent / success / warning / danger), auto-height message
--  • Enter: slide in from the right with a soft overshoot + fade
--  • Stack: other toasts glide to their new slots instead of jumping
--  • Exit: slide right + fade while the slot collapses smoothly
--  • Hover pauses the timer and reveals ×; click anywhere to dismiss
--  • Max 4 on screen; all timing uses real frame time
--========================================================================--

local TOAST_W, TOAST_GAP, TOAST_MAX = 300, 8, 4
local TOAST_ENTER, TOAST_EXIT = 0.42, 0.24

function WindowMT:_stepToasts(realDt)
	local list = self._toasts
	local rdt = realDt or 1 / 60
	local motion = self:_motion()
	local glide = motion and 1 - math.exp(-rdt * 14) or 1
	local yCursor = 0
	-- newest toast is last in the list and sits at the bottom of the stack
	for i = #list, 1, -1 do
		local t = list[i]
		if t.phase ~= "out" then
			if not t.hover then t.life += rdt end
			t.enter = motion and math.min(1, t.enter + rdt / TOAST_ENTER) or 1
			if t.life >= t.duration then t.phase = "out" end
		else
			t.exit = motion and math.min(1, t.exit + rdt / TOAST_EXIT) or 1
		end

		local slot = (t.h + TOAST_GAP) * (1 - easeInOutCubic(t.exit))
		local targetY = -yCursor
		yCursor += slot
		t.y = t.fresh and targetY or lerp(t.y, targetY, glide)
		t.fresh = false

		local xIn = (1 - easeOutBack(t.enter, 1.0)) * (TOAST_W + 40)
		local xOut = easeInCubic(t.exit) * 48
		t.card.Position = UDim2.new(1, xIn + xOut, 1, math.floor(t.y + 0.5))

		local alpha = math.clamp(t.enter * 1.6, 0, 1) * (1 - easeOutCubic(t.exit))
		t.hoverT = lerp(t.hoverT, t.hover and 1 or 0, 1 - math.exp(-rdt * 16))
		t.apply(alpha)

		if t.exit >= 1 then
			t.card:Destroy()
			table.remove(list, i)
		end
	end
end

function WindowMT:Notify(opts)
	opts = opts or {}
	if self.Silent and not opts.Force then return end
	if not self._toastStack then return end
	local T = self.Theme
	local duration = math.max(tonumber(opts.Duration) or 4, 0.8)
	local KINDS = {
		accent  = { T.Accent,  "i" },
		success = { T.Success, nil }, -- check icon
		warning = { T.Warning, "!" },
		danger  = { T.Danger,  "!" },
	}
	local kind = KINDS[opts.Type or "accent"] or KINDS.accent
	local col, glyph = kind[1], kind[2]
	local title = tostring(opts.Title or "Ketamine")
	local message = tostring(opts.Message or "")
	table.insert(self._notices, 1, {title, message})
	if #self._notices > 30 then table.remove(self._notices) end

	-- Measure the message so the card fits it (wraps to 2 lines, then truncates)
	local textW = TOAST_W - 50 - 38
	local msgH = 0
	if message ~= "" then
		local ok, size = pcall(function()
			return TextService:GetTextSize(message, 12, measureFont(T.FontRegular), Vector2.new(textW, 1000))
		end)
		msgH = math.clamp(ok and size.Y or 16, 16, 32)
	end
	local h = math.max(52, 12 + 17 + (msgH > 0 and (3 + msgH) or 0) + 14)

	local card = create("TextButton", {
		Name = "Toast",
		AutoButtonColor = false,
		Text = "",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, TOAST_W + 40, 1, 0),
		Size = UDim2.fromOffset(TOAST_W, h),
		BackgroundColor3 = T.Card,
		BackgroundTransparency = 1,
		ZIndex = 71,
	}, self._toastStack)
	addCorner(card, 10)
	local stroke = addStroke(card, T.BorderDefault, 1, 1)

	local badge = create("Frame", {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = col,
		BackgroundTransparency = 1,
		ZIndex = 72,
	}, card)
	addPill(badge)
	local badgeGlyph, badgeIcon
	if glyph then
		badgeGlyph = create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = glyph,
			Font = T.FontSemiBold,
			TextSize = 14,
			TextColor3 = col,
			TextTransparency = 1,
			ZIndex = 73,
		}, badge)
	else
		badgeIcon = buildIcon(badge, "check", 14, col, 73)
		badgeIcon.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
		badgeIcon.Frame.Position = UDim2.fromScale(0.5, 0.5)
		badgeIcon.Frame.ImageTransparency = 1
	end

	local titleLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(50, 12),
		Size = UDim2.fromOffset(textW, 17),
		Text = title,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontSemiBold,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		TextTransparency = 1,
		ZIndex = 72,
	}, card)

	local msgLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(50, 32),
		Size = UDim2.fromOffset(textW, msgH),
		Text = message,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontRegular,
		TextSize = 12,
		TextColor3 = T.TextSecondary,
		TextTransparency = 1,
		Visible = message ~= "",
		ZIndex = 72,
	}, card)

	local closeIcon = buildIcon(card, "close", 10, T.TextSecondary, 73)
	closeIcon.Frame.AnchorPoint = Vector2.new(1, 0)
	closeIcon.Frame.Position = UDim2.new(1, -12, 0, 13)
	closeIcon.Frame.ImageTransparency = 1

	-- Full-width countdown bar; a rounded CanvasGroup clips it to the card's corners
	local barClip = create("CanvasGroup", {
		Name = "BarClip",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 72,
	}, card)
	addCorner(barClip, 10)
	local prog = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = col,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 72,
	}, barClip)

	local toast = {
		card = card, h = h, y = 0, fresh = true,
		life = 0, duration = duration, enter = 0, exit = 0,
		phase = "in", hover = false, hoverT = 0,
	}
	local win = self
	local material = win:_floatingGlass(card, stroke)
	function toast.apply(alpha)
		local fade = function(base) return 1 - (1 - base) * alpha end
		material(alpha, toast.hoverT)
		stroke.Transparency = fade(0)
		badge.BackgroundTransparency = fade(0.86)
		if badgeGlyph then badgeGlyph.TextTransparency = fade(0) end
		if badgeIcon then badgeIcon.Frame.ImageTransparency = fade(0) end
		titleLbl.TextTransparency = fade(0)
		msgLbl.TextTransparency = fade(0)
		closeIcon.Frame.ImageTransparency = fade(1 - toast.hoverT)
		prog.BackgroundTransparency = fade(0.3)
		prog.Size = UDim2.new(math.clamp(1 - toast.life / toast.duration, 0, 1), 0, 0, 2)
	end

	card.MouseEnter:Connect(function() toast.hover = true end)
	card.MouseLeave:Connect(function() toast.hover = false end)
	card.MouseButton1Click:Connect(function() toast.phase = "out" end)

	local list = self._toasts
	list[#list + 1] = toast
	-- Keep at most TOAST_MAX live toasts: retire the oldest first
	local live = 0
	for i = #list, 1, -1 do
		if list[i].phase ~= "out" then
			live += 1
			if live > TOAST_MAX then list[i].phase = "out" end
		end
	end

	if not self._toastAnimator then
		self._toastAnimator = true
		self._animators[#self._animators + 1] = function(_, realDt)
			self:_stepToasts(realDt)
			return false
		end
	end

	return {
		Dismiss = function() toast.phase = "out" end,
	}
end

function WindowMT:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	if self._releaseCursor then self:_releaseCursor() end
	if _G and _G._KetamineActiveWindow == self then _G._KetamineActiveWindow = nil end
	table.clear(self._accentCallbacks)
	table.clear(self._glassTargets)
	self._activeKeyListener = nil
	for _, c in ipairs(self._conns) do
		pcall(function() c:Disconnect() end)
	end
	self._conns = {}
	self._stopDrags = {}
	self._animators = {}
	if self._gui then self._gui:Destroy() end
end

--============================================================================--
--  Left-Sidebar Navigation Tabs & Two-Column Card Sections
--============================================================================--

function WindowMT:AddTab(name, iconName)
	local T = self.Theme

	local rowBtn = create("TextButton", {
		Name = "Nav_" .. name,
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = T.NavActive,
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, self._navList)
	addCorner(rowBtn, 8)
	local rowStroke = addStroke(rowBtn, T.NavBorder, 1, 1)

	local icon = buildIcon(rowBtn, iconName or "sliders", 15, T.TextMuted, 6)
	icon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	icon.Frame.Position = UDim2.new(0, 20, 0.5, 0)

	local label = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(44, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Text = name,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 13,
		TextColor3 = T.TextSecondary,
		ZIndex = 6,
	}, rowBtn)

	local page = create("Frame", {
		Name = "Page_" .. name,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 3,
	}, self._body)

	-- Use the same grid at rest and during tab transitions.
	local function columnPosition(right, slide)
		local x = right and spacing.edge / 2 or spacing.edge
		return UDim2.new(right and 0.5 or 0, x - spacing.bleed, 0, spacing.edge - spacing.bleed + slide)
	end
	local columnInset = 1.5 * spacing.edge - spacing.bleed - spacing.gutter
	local function makeColumn(isRight)
		local col = create("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = columnPosition(isRight, 0),
			Size = UDim2.new(0.5, -columnInset, 1, -2 * spacing.edge + spacing.bleed),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ClipsDescendants = true,
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 3,
		}, page)
		self:_styleScrollbar(col)
		addPadding(col, spacing.bleed, spacing.gutter, 0, spacing.bleed)
		create("UIListLayout", {
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, col)
		-- Include the last 18 logical pixels in the measured layout (12 gap + 6).
		create("Frame", {
			Name = "ScrollEnd",
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(1, 6),
		}, col)
		return col
	end

	local tab = {
		Name      = name,
		_window   = self,
		_page     = page,
		_cols     = { left = makeColumn(false), right = makeColumn(true) },
		_sections = {},
		_hover    = false,
		_hoverT   = 0,
		_activeT  = 0,
		_enterT   = 1,
	}

	self._tabs[#self._tabs + 1] = tab
	tab._row = rowBtn
	self:_ensureNavIndicator()

	local function drawEntry(t)
		tab._enterT = t
		-- Only move the inset columns. The rounded shell owns the backdrop throughout.
		local slide = math.floor((1 - easeOutCubic(t)) * 4 + 0.5)
		tab._cols.left.Position = columnPosition(false, slide)
		tab._cols.right.Position = columnPosition(true, slide)
	end

	local function activate(animated)
		if self._menu and self._menu.frame.Visible then self:_closeMenu() end
		if self._activeTab == tab then return end
		if self._activeTab then releaseTextFocus(self._activeTab._page) end
		if self._activeKeyListener then self._activeKeyListener:_cancelListen() end
		self._activeTab = tab
		self._pageTitle.Text = name
		-- Initialize before showing the page to avoid flashing the resting layout.
		drawEntry(animated and self:_motion() and 0 or 1)
		for _, t in ipairs(self._tabs) do
			t._page.Visible = (t == tab)
		end
	end
	tab.Select = function() activate(true) end

	rowBtn.MouseEnter:Connect(function() tab._hover = true end)
	rowBtn.MouseLeave:Connect(function() tab._hover = false end)
	rowBtn.MouseButton1Click:Connect(function() activate(true) end)

	self._animators[#self._animators + 1] = function(dt, realDt)
		local isAct = (self._activeTab == tab)

		if isAct and tab._enterT < 1 then
			drawEntry(self:_motion() and math.min(1, tab._enterT + (realDt or 1 / 60) / 0.18) or 1)
		end
		tab._hoverT  = damp(tab._hoverT,  tab._hover and 1 or 0, dt, T.AnimSpeed)
		tab._activeT = damp(tab._activeT, isAct and 1 or 0, dt, T.AnimSpeed)

		local bgVis = math.max(tab._activeT, tab._hoverT * 0.45)
		local glassBoost = self:_glassTransparency()
		rowBtn.BackgroundTransparency = math.clamp(1 - bgVis * (1 - glassBoost), 0, 1)
		rowBtn.BackgroundColor3 = T.Hover:Lerp(T.NavActive, tab._activeT)
		rowStroke.Transparency = 1 - tab._activeT * (1 - self._glassT * 0.35)
		rowStroke.Color = T.NavBorder:Lerp(T.GlassRim, self._glassT * 0.35)


		icon:SetColor(T.TextMuted:Lerp(T.Accent, tab._activeT):Lerp(T.TextPrimary, tab._hoverT * (1 - tab._activeT) * 0.5))
		label.TextColor3 = T.TextSecondary:Lerp(T.TextPrimary, math.max(tab._activeT, tab._hoverT * 0.6))
		setFont(label, isAct and T.FontSemiBold or T.FontMedium)
	end

	if not self._activeTab then activate(false) end

	function tab:AddSection(title, side, sectionOpts)
		title = tostring(title or "Section")
		sectionOpts = type(sectionOpts) == "table" and sectionOpts or {}
		local col = (side == "right") and self._cols.right or self._cols.left
		local card = create("Frame", {
			Name = "Section_" .. title,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = T.Card,
			ZIndex = 4,
		}, col)
		addCorner(card, 12)
		local cardStroke = addStroke(card, T.BorderSubtle, 1)

		self._window:_registerGlassSurface(card, "Card", cardStroke)

		local header = create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 38),
			ZIndex = 5,
		}, card)

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(spacing.card, 0),
			Size = UDim2.new(1, -2 * spacing.card - (sectionOpts.Collapsible and 20 or 0), 1, 0),
			Text = title,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Font = T.FontSemiBold,
			TextSize = 12,
			TextColor3 = T.TextPrimary,
			ZIndex = 6,
		}, header)

		create("Frame", {
			Position = UDim2.new(0, 0, 1, -1),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = T.BorderSubtle,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, header)

		local collapsible = sectionOpts.Collapsible == true
		local bodyClip
		if collapsible then
			-- AutomaticSize counts the full holder even when its parent clips it.
			card.AutomaticSize = Enum.AutomaticSize.None
			card.Size = UDim2.new(1, 0, 0, 38)
			-- Clip wrapper whose height animates between 0 and the widgets' natural height
			bodyClip = create("Frame", {
				Name = "CollapseClip",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, 38),
				Size = UDim2.new(1, 0, 0, 0),
				ClipsDescendants = true,
				ZIndex = 5,
			}, card)
		end

		local holder = create("Frame", {
			Name = "Widgets",
			BackgroundTransparency = 1,
			Position = collapsible and UDim2.fromOffset(0, 0) or UDim2.fromOffset(0, 38),
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 5,
		}, collapsible and bodyClip or card)
		addPadding(holder, spacing.card, spacing.card, spacing.card, spacing.card)
		create("UIListLayout", {
			Padding = UDim.new(0, spacing.row),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}, holder)

		local secWin = self._window
		local collapse = { open = sectionOpts.Collapsed ~= true }
		if collapsible then
			local open = collapse.open
			local openT = open and 1 or 0
			local chev = buildIcon(header, "chevron", 12, T.TextMuted, 7)
			chev.Frame.AnchorPoint = Vector2.new(1, 0.5)
			chev.Frame.Position = UDim2.new(1, -16, 0.5, 0)
			local hit = create("TextButton", {
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Text = "",
				Size = UDim2.fromScale(1, 1),
				ZIndex = 8,
			}, header)
			hit.MouseButton1Click:Connect(function() collapse.open = not collapse.open end)
			local headerLine = header:FindFirstChildOfClass("Frame")
			secWin._animators[#secWin._animators + 1] = function(dt, realDt)
				if not card.Parent then return true end
				local rdt = realDt or 1 / 60
				open = collapse.open
				openT = secWin:_motion() and math.clamp(openT + (open and 1 or -1) * rdt / 0.26, 0, 1) or (open and 1 or 0)
				local sc = math.max(secWin.Scale, 0.01)
				local natural = holder.AbsoluteSize.Y / sc
				local height = math.floor(natural * easeInOutCubic(openT) + 0.5)
				bodyClip.Size = UDim2.new(1, 0, 0, height)
				bodyClip.Visible = height > 0
				card.Size = UDim2.new(1, 0, 0, 38 + height)
				chev.Frame.Rotation = lerp(-90, 0, easeInOutCubic(openT))
				if headerLine then headerLine.Visible = openT > 0.02 end
				return false
			end
		end

		local sec = setmetatable({
			Title    = title,
			_tab = self,
			_window  = self._window,
			_card    = card,
			_holder  = holder,
			_widgets = {},
		}, SectionMT)
		if sectionOpts.Tooltip then
			self._window:_attachInfoIcon(header:FindFirstChildOfClass("TextLabel"), sectionOpts.Tooltip)
		end
		-- Fold/unfold from code (collapsible sections only)
		function sec:SetCollapsed(state) if collapsible then collapse.open = not state end end
		function sec:IsCollapsed() return collapsible and not collapse.open end
		self._sections[#self._sections + 1] = sec
		if self._window._compact then self._window:SetCompact(true) end
		return sec
	end

	return tab
end

--============================================================================--
--  Interactive Component Modules
--============================================================================--

-- Reserve the rendered width of the right-hand value, including font changes.
local function reserveValueWidth(win, label, value)
	local function update()
		local width = math.ceil(value.AbsoluteSize.X / math.max(win.Scale, 0.01))
		label.Size = UDim2.new(1, -width - 8, label.Size.Y.Scale, label.Size.Y.Offset)
	end
	value:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()
end

-- 1. Toggle / Checkbox
function SectionMT:AddCheckbox(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local cb = opts.Callback or function() end
	local hasSub = opts.Description ~= nil and opts.Description ~= ""
	local rowH = hasSub and 34 or 22

	local row = create("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, rowH),
		AutomaticSize = hasSub and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		Text = "",
		ZIndex = 6,
	}, self._holder)

	local titleLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, hasSub and 1 or 0),
		Size = UDim2.new(1, -46, 0, hasSub and 16 or rowH),
		Text = opts.Text or "Toggle",
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, row)

	local descLbl
	if hasSub then
		descLbl = create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 19),
			Size = UDim2.new(1, -46, 0, 14),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = opts.Description,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Font = T.FontRegular,
			TextSize = 11,
			TextColor3 = T.TextMuted,
			ZIndex = 6,
		}, row)
	end

	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(34, 20),
		BackgroundColor3 = T.Elevated,
		ZIndex = 6,
	}, row)
	addPill(track)
	win:_registerGlassSurface(track, "Widget")
	local trackStroke = addStroke(track, T.BorderDefault, 1)

	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = T.TextSecondary,
		ZIndex = 7,
	}, track)
	addPill(knob)

	local obj = {
		Value       = opts.Default == true,
		_root       = row,
		_searchText = (opts.Text or "") .. " " .. (opts.Description or ""),
	}
	local anim = obj.Value and 1 or 0
	local hov, hovT = false, 0

	function obj:Get() return self.Value end
	function obj:Set(val)
		local b = val == true
		if self.Value ~= b then
			self.Value = b
			cb(b)
		end
	end

	-- Inline color swatches between the label and the switch
	function obj:AddColor(colorOpts)
		return win:_attachSwatch(obj, row, 42, colorOpts, function(reserve)
			titleLbl.Size = UDim2.new(1, -reserve, 0, titleLbl.Size.Y.Offset)
			if descLbl then descLbl.Size = UDim2.new(1, -reserve, 0, descLbl.Size.Y.Offset) end
		end)
	end

	row.MouseEnter:Connect(function() hov = true end)
	row.MouseLeave:Connect(function() hov = false end)
	row.MouseButton1Click:Connect(function() obj:Set(not obj.Value) end)

	win._animators[#win._animators + 1] = function(dt)
		anim = damp(anim, obj.Value and 1 or 0, dt, T.AnimSpeed)
		hovT = damp(hovT, hov and 1 or 0, dt, T.AnimSpeed)

		local active = row.Interactable and T.Accent or T.TextMuted
		titleLbl.TextColor3 = row.Interactable and T.TextPrimary or T.TextMuted
		track.BackgroundColor3 = T.Elevated:Lerp(T.Hover, hovT * (1 - anim)):Lerp(active, anim)
		trackStroke.Color = fieldBorder(T, row, 0):Lerp(active, anim)
		local stretch = 4 * anim * (1 - anim)
		local kw = 14 + math.floor(4 * stretch + 0.5) + (row.GuiState == Enum.GuiState.Press and 2 or 0)
		knob.Size = UDim2.fromOffset(kw, 14)
		knob.Position = UDim2.new(0, 10 + 14 * anim - kw / 2, 0.5, 0)
		knob.BackgroundColor3 = T.TextSecondary:Lerp(row.Interactable and accentInk(T) or T.Shell, anim)
	end

	win:_registerFlag(opts.Flag, obj, "bool")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

SectionMT.AddToggle = SectionMT.AddCheckbox

-- 2. Slider (Integers & Floats)
local function makeSlider(self,opts,range)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local minV, maxV = opts.Min or 0, opts.Max or 100
	local step = opts.Step or 1
	local suffix = opts.Suffix or ""
	local cb = opts.Callback or function() end

	if maxV < minV then minV, maxV = maxV, minV end
	if step <= 0 then step = 1 end
	local function decimalsOf(n)
		local f = tostring(n):match("%.(%d+)$")
		return f and #f or 0
	end
	local decimals = math.min(math.max(decimalsOf(step), decimalsOf(minV), decimalsOf(maxV)), 6)

	local function snap(v)
		if v >= maxV then return maxV end
		v = math.clamp(v, minV, maxV)
		local r = minV + math.floor((v - minV) / step + 0.5) * step
		-- Strip floating-point noise (0.30000000000000004 -> 0.3)
		r = tonumber(string.format("%." .. decimals .. "f", r)) or r
		return math.clamp(r, minV, maxV)
	end

	local wrap = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
		ZIndex = 6,
	}, self._holder)

	local sliderLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, -58, 0, 17),
		Text = opts.Text or "Slider",
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, wrap)

	local valLbl = create("TextBox", {
		Name = "SliderValue",
		ClearTextOnFocus = false,
		MultiLine = false,
		Text = "",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(36, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = T.FontMono,
		TextSize = 12,
		TextColor3 = T.TextSecondary,
		ZIndex = 7,
	}, wrap)

	create("UISizeConstraint", { MaxSize = Vector2.new(range and 120 or 80, 18) }, valLbl)
	reserveValueWidth(win, sliderLabel, valLbl)

	local hitArea = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 18),
		ZIndex = 7,
	}, wrap)

	local track = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = T.Elevated,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, hitArea)
	addPill(track)
	win:_registerGlassSurface(track, "Elevated")

	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 7,
	}, track)
	addPill(fill)
	local fillGrad = create("UIGradient", {
		Color = ColorSequence.new(T.AccentDeep, T.Accent),
	}, fill)

	-- The thumb travels between the track's ends without hanging past them:
	-- its centre moves from THUMB/2 to width - THUMB/2, and the fill ends under it.
	local THUMB = 16
	local thumb = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, THUMB / 2, 0.5, 0),
		Size = UDim2.fromOffset(THUMB, THUMB),
		BackgroundColor3 = T.Accent,
		ZIndex = 8,
	}, track)
	addPill(thumb)
	local thumbStroke = addStroke(thumb, T.Card, 2)

	win:_onAccent(function(c, deep)
		fillGrad.Color = ColorSequence.new(deep, c)
	end)

	local upper = range and thumb:Clone()
	if upper then upper.Parent = track end
	local function bounds(v)
		if type(v) ~= "table" then v = {} end
		local low, high = snap(tonumber(v[1]) or minV), snap(tonumber(v[2]) or maxV)
		return math.min(low,high), math.max(low,high)
	end
	local low, high = bounds(opts.Default)
	local obj = {
		Value       = range and low or snap(opts.Default or minV),
		_root       = wrap,
		_searchText = opts.Text or "Slider",
	}
	local dispPct = (obj.Value - minV) / math.max(maxV - minV, 1e-6)
	local pointer, dragPct, lastX, upperActive
	local span = math.max(maxV-minV,1e-6)
	local dispHigh = (high-minV)/span
	local hov = false

	local function refreshLabel()
		if not valLbl:IsFocused() then
			local fmt = "%." .. decimals .. "f"
			local text = string.format(fmt,obj.Value)
			if range then text ..= " – " .. string.format(fmt,high) end
			valLbl.Text = text .. suffix
		end
	end
	refreshLabel()

	function obj:Get()
		if range then return {self.Value,high} end
		return self.Value
	end
	function obj:Set(v)
		if range then
			if type(v) ~= "table" then return end
			local a,b = bounds(v)
			if self.Value ~= a or high ~= b then
				self.Value,high = a,b
				refreshLabel()
				cb(self:Get())
			end
			return
		end
		local s = snap(tonumber(v) or minV)
		if s ~= self.Value then
			self.Value = s
			refreshLabel()
			cb(s)
		end
	end

	valLbl.Focused:Connect(function()
		valLbl.Text = range and (obj.Value .. ", " .. high) or tostring(obj.Value)
		valLbl.CursorPosition = #valLbl.Text + 1
		valLbl.SelectionStart = 1
	end)
	valLbl.FocusLost:Connect(function(_, input)
		local n = tonumber(valLbl.Text)
		if range then
			local a,b = valLbl.Text:match("^%s*([^,]+),([^,]+)%s*$")
			n = tonumber(a) and tonumber(b) and {tonumber(a),tonumber(b)}
		end
		if n and n == n and hitArea.Interactable and not (input and input.KeyCode == Enum.KeyCode.Escape) then
			obj:Set(n)
		end
		refreshLabel()
	end)

	local function updateAt(mouseX)
		if not win.Visible or not hitArea.Interactable or mouseX == lastX then return end
		lastX = mouseX
		local half = THUMB / 2 * math.max(win.Scale, 0.01)
		local pct = math.clamp((mouseX - track.AbsolutePosition.X - half) / math.max(track.AbsoluteSize.X - half * 2, 1), 0, 1)
		-- Track the continuous pointer position separately from the stepped value.
		dragPct = maxV > minV and pct or 0
		if range then
			if upperActive == nil then upperActive = pct > ((obj.Value+high)/2-minV)/span end
			if upperActive then
				dragPct = math.max(dragPct,(obj.Value-minV)/span)
				obj:Set({obj.Value,minV+span*dragPct})
			else
				dragPct = math.min(dragPct,(high-minV)/span)
				obj:Set({minV+span*dragPct,high})
			end
		else
			obj:Set(minV + (maxV - minV) * pct)
		end
	end

	local function endDrag()
		obj._gesture = nil
		pointer, dragPct, lastX, upperActive = nil, nil, nil, nil
	end

	hitArea.MouseEnter:Connect(function() hov = true end)
	hitArea.MouseLeave:Connect(function() hov = false end)
	hitArea.InputBegan:Connect(function(i)
		if pointer or not win.Visible or not hitArea.Interactable then return end
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			pointer = i
			obj._gesture = {}
			updateAt(i.Position.X)
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if not pointer then return end
		if i == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
			updateAt(i.Position.X)
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if not pointer then return end
		if i == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == pointer.UserInputType) then
			if i.UserInputState ~= Enum.UserInputState.Cancel then updateAt(i.Position.X) end
			endDrag()
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.WindowFocusReleased:Connect(endDrag)

	local knobSize = THUMB
	win._animators[#win._animators + 1] = function(dt)
		if not hitArea.Interactable or not win.Visible then endDrag() end
		local dragging = pointer ~= nil
		local target = (obj.Value - minV) / math.max(maxV - minV, 1e-6)
		-- Follow quickly under the pointer, then ease onto the selected step.
		if dragging and not upperActive and win:_motion() then target = dragPct or target end
		dispPct = damp(dispPct, target, dt, T.AnimSpeed * (dragging and 2.25 or 1))
		local shown = math.clamp(dispPct, 0, 1)
		thumbStroke.Color = GuiService.SelectedObject == hitArea and T.TextPrimary or T.Card
		valLbl.TextEditable = hitArea.Interactable
		valLbl.TextColor3 = not hitArea.Interactable and T.TextMuted
			or (valLbl:IsFocused() and T.Accent or T.TextSecondary)
		fill.BackgroundColor3 = hitArea.Interactable and Color3.new(1, 1, 1) or T.TextMuted
		thumb.BackgroundColor3 = hitArea.Interactable and T.Accent or T.TextMuted
		local inset = (0.5 - shown) * THUMB
		fill.Size = UDim2.new(shown, inset, 1, 0)
		thumb.Position = UDim2.new(shown, inset, 0.5, 0)
		knobSize = damp(knobSize, (dragging and 18) or (hov and 17) or 16, dt, T.AnimSpeed)
		thumb.Size = UDim2.fromOffset(knobSize, knobSize)
		if upper then
			local goal = (high-minV)/span
			if upperActive and win:_motion() then goal = dragPct or goal end
			dispHigh = damp(dispHigh,goal,dt,T.AnimSpeed*(dragging and 2.25 or 1))
			upper.Position = UDim2.new(dispHigh,(0.5-dispHigh)*THUMB,0.5,0)
			upper.Size, upper.BackgroundColor3 = thumb.Size,thumb.BackgroundColor3
			fill.Position = UDim2.new(shown,inset,0,0)
			fill.Size = UDim2.new(dispHigh-shown,(shown-dispHigh)*THUMB,1,0)
		end
	end

	win:_registerFlag(opts.Flag, obj, range and "table" or "number")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

function SectionMT:AddSlider(opts) return makeSlider(self,opts,false) end
function SectionMT:AddRangeSlider(opts) return makeSlider(self,opts,true) end

-- 3. Button (primary / secondary / danger)
function SectionMT:AddButton(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local variant = opts.Variant or "secondary"
	local cb = opts.Callback or function() end

	local btn = create("TextButton", {
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = T.Elevated,
		Text = opts.Text or "Button",
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontSemiBold,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, self._holder)
	addCorner(btn, 8)
	win:_registerGlassSurface(btn, "Widget")
	local brd = addStroke(btn, T.BorderDefault, 1)

	local hov, hovT, flash = false, 0, 0
	local pressed, pressT = false, 0
	btn.MouseEnter:Connect(function() hov = true end)
	btn.MouseLeave:Connect(function() hov = false; pressed = false end)
	btn.ClipsDescendants = true
	local ripples = {}
	local function spawnRipple(lx, ly)
		if not win:_motion() or #ripples >= 4 then return end
		local sc = math.max(win.Scale, 0.01)
		local r = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(lx, ly),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = btn.TextColor3,
			BackgroundTransparency = 0.78,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, btn)
		addPill(r)
		ripples[#ripples + 1] = { f = r, t = 0, max = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) / sc * 2.2 }
	end
	btn.MouseButton1Down:Connect(function()
		pressed = true
		local sc = math.max(win.Scale, 0.01)
		local mp = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		spawnRipple((mp.X - btn.AbsolutePosition.X) / sc, (mp.Y - btn.AbsolutePosition.Y) / sc)
	end)
	btn.MouseButton1Up:Connect(function() pressed = false end)

	local obj = { _root = btn, _searchText = opts.Text or "Button" }
	function obj:SetText(txt) btn.Text = tostring(txt); self._searchText = btn.Text end
	function obj:Fire()
		flash = 1
		local sc = math.max(win.Scale, 0.01)
		spawnRipple(btn.AbsoluteSize.X / sc / 2, btn.AbsoluteSize.Y / sc / 2)
		cb()
	end

	btn.MouseButton1Click:Connect(function()
		flash = 1
		cb()
	end)

	win._animators[#win._animators + 1] = function(dt, realDt)
		local rdt = realDt or 1 / 60
		for i = #ripples, 1, -1 do
			local rp = ripples[i]
			rp.t = win:_motion() and math.min(1, rp.t + rdt / 0.5) or 1
			local d = math.floor(rp.max * easeOutCubic(rp.t) + 0.5)
			rp.f.Size = UDim2.fromOffset(d, d)
			rp.f.BackgroundTransparency = 0.78 + 0.22 * rp.t
			if rp.t >= 1 then rp.f:Destroy(); table.remove(ripples, i) end
		end
		hovT  = damp(hovT, hov and 1 or 0, dt, T.AnimSpeed)
		flash = damp(flash, 0, dt, 8)
		pressT = damp(pressT, pressed and 1 or 0, dt, 22)
		-- Press "squish": the button narrows a few pixels (holder layout centres it)
		btn.Size = UDim2.new(1, -math.floor(pressT * 8 + 0.5), 0, 30)

		if not btn.Interactable then
			btn.BackgroundColor3 = T.Input
			btn.TextColor3 = T.TextMuted
			brd.Color = T.BorderSubtle
			brd.Transparency = 0
		elseif variant == "primary" then
			local a = T.Accent
			btn.BackgroundColor3 = a:Lerp(Color3.new(1, 1, 1), hovT * 0.18 + flash * 0.35)
			btn.TextColor3 = accentInk(T)
			brd.Color = a
			brd.Transparency = 0
		elseif variant == "danger" then
			btn.BackgroundColor3 = T.DangerBg:Lerp(T.Danger, hovT * 0.10 + flash * 0.25)
			btn.TextColor3 = T.DangerText:Lerp(T.TextPrimary, flash * 0.6)
			brd.Color = T.Danger
			brd.Transparency = lerp(0.55, 0.12, math.max(hovT, flash))
		else
			btn.BackgroundColor3 = T.Elevated:Lerp(T.Hover, hovT):Lerp(T.Accent, flash * 0.25)
			btn.TextColor3 = T.TextPrimary
			brd.Color = fieldBorder(T, btn, flash)
			brd.Transparency = 0
		end
	end

	self._widgets[#self._widgets + 1] = obj
	return obj
end

-- 4. Textbox
function SectionMT:AddTextbox(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local cb = opts.Callback or function() end

	local wrap = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 52),
		ZIndex = 6,
	}, self._holder)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Text = opts.Text or "Input",
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 12,
		TextColor3 = T.TextSecondary,
		ZIndex = 6,
	}, wrap)

	local well = create("Frame", {
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = T.Input,
		ZIndex = 6,
	}, wrap)
	addCorner(well, 8)
	win:_registerGlassSurface(well, "Input")
	local brd = addStroke(well, T.BorderDefault, 1)

	-- No icon by default; pass Icon = "search" (any built-in icon) for a leading one
	local icon
	if opts.Icon then
		icon = buildIcon(well, opts.Icon, 14, T.TextMuted, 7)
		icon.Frame.AnchorPoint = Vector2.new(0, 0.5)
		icon.Frame.Position = UDim2.new(0, 10, 0.5, 0)
	end
	local textX = spacing.field + (icon and 14 + spacing.gap or 0)

	local box = create("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(textX, 0),
		Size = UDim2.new(1, -(textX + spacing.field), 1, 0),
		Text = opts.Default or "",
		PlaceholderText = opts.Placeholder or "",
		PlaceholderColor3 = T.TextMuted,
		TextColor3 = T.TextPrimary,
		Font = T.FontRegular,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true, -- long text never spills past the field
		ZIndex = 7,
	}, well)

	local obj = { Value = opts.Default or "", _root = wrap, _searchText = opts.Text or "Input" }
	local focused, focusT = false, 0

	function obj:Get() return self.Value end
	function obj:Set(str)
		local s = tostring(str or "")
		if opts.Numeric then
			s = s:gsub("[^%d%.%-]", "")
			if s ~= "" and tonumber(s) == nil then s = self.Value end
		end
		box.Text = s
		if s ~= self.Value then
			self.Value = s
			cb(s)
		end
	end

	box.Focused:Connect(function() focused = true end)
	box.FocusLost:Connect(function()
		focused = false
		obj:Set(box.Text)
	end)

	win._animators[#win._animators + 1] = function(dt)
		focusT = damp(focusT, focused and 1 or 0, dt, T.AnimSpeed)
		brd.Color = fieldBorder(T, box, focusT)
		box.TextColor3 = box.Interactable and T.TextPrimary or T.TextMuted
		if icon then icon:SetColor(T.TextMuted:Lerp(T.Accent, focusT)) end
	end

	win:_registerFlag(opts.Flag, obj, "string")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

-- 5. Dropdown (Single & Multi-Select)
function SectionMT:AddDropdown(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local cb = opts.Callback or function() end
	local options = opts.Options or { "Balanced", "Performance", "Silent" }
	local isMulti = opts.Multi == true

	local wrap = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 52),
		ClipsDescendants = false,
		ZIndex = 6,
	}, self._holder)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Text = opts.Text or "Dropdown",
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 12,
		TextColor3 = T.TextSecondary,
		ZIndex = 6,
	}, wrap)

	local trigger = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = T.Input,
		ZIndex = 6,
	}, wrap)
	addCorner(trigger, 8)
	win:_registerGlassSurface(trigger, "Input")
	local trigStroke = addStroke(trigger, T.BorderDefault, 1)

	local valLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(spacing.field, 0),
		Size = UDim2.new(1, -2 * spacing.field - 13 - spacing.gap, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontRegular,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 7,
	}, trigger)

	local chev = buildIcon(trigger, "chevron", 13, T.TextMuted, 7)
	chev.Frame.AnchorPoint = Vector2.new(1, 0.5)
	chev.Frame.Position = UDim2.new(1, -spacing.field, 0.5, 0)

	-- Dedicated 2px-bleed clip wrapper so listWrap's 1px UIStroke never clips on any side!
	local listClip = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, -2, 0, 56),
		Size = UDim2.new(1, 4, 0, 0),
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 6,
	}, wrap)

	local listWrap = create("Frame", {
		Position = UDim2.fromOffset(2, 1),
		Size = UDim2.new(1, -4, 0, 0),
		BackgroundColor3 = T.Input,
		ClipsDescendants = true,
		ZIndex = 6,
	}, listClip)
	addCorner(listWrap, 7)
	win:_registerGlassSurface(listWrap, "Input")
	addStroke(listWrap, T.BorderDefault, 1)
	addPadding(listWrap, 4, 4, 4, 4)
	create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, listWrap)

	local initVal
	if isMulti then
		initVal = {}
		if type(opts.Default) == "table" then
			for _, v in ipairs(opts.Default) do initVal[v] = true end
		end
	else
		initVal = opts.Default or options[1] or ""
	end

	local obj = { Value = initVal, Options = options, _root = wrap, _searchText = opts.Text or "Dropdown" }
	local open, openT = false, 0
	local items, staggerT, wasOpen = {}, 0, false

	-- Search box at the top of the list (on by default for long lists)
	local searchMode = opts.Searchable
	local searchBox
	local function applyFilter()
		local q = searchBox and string.lower(searchBox.Text) or ""
		for _, it in ipairs(items) do
			it.btn.Visible = (q == "") or (string.find(string.lower(tostring(it.opt)), q, 1, true) ~= nil)
		end
	end
	local function updateSearchBox()
		local searchable = searchMode == true or (searchMode ~= false and #obj.Options > 8)
		if not searchable then
			if searchBox then
				searchBox:Destroy()
				searchBox = nil
			end
			return
		end
		if searchBox then return end
		searchBox = create("TextBox", {
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = T.Elevated,
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor3 = T.TextMuted,
			TextColor3 = T.TextPrimary,
			Font = T.FontRegular,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 8,
		}, listWrap)
		addCorner(searchBox, 5)
		local border = addStroke(searchBox, T.BorderDefault, 1)
		searchBox.Focused:Connect(function() border.Color = T.Accent end)
		searchBox.FocusLost:Connect(function() border.Color = T.BorderDefault end)
		addPadding(searchBox, 0, 8, 0, 8)
		searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)
	end

	local function setOpen(state)
		open = state
		if not open and searchBox and searchBox.Text ~= "" then searchBox.Text = "" end
	end

	local function formatSummary()
		if not isMulti then return tostring(obj.Value) end
		local chosen = {}
		for _, opt in ipairs(obj.Options) do
			if obj.Value[opt] then chosen[#chosen + 1] = tostring(opt) end
		end
		return (#chosen > 0) and table.concat(chosen, ", ") or "None"
	end

	obj._close = function() setOpen(false) end
	local function isSelected(opt)
		return isMulti and (obj.Value[opt] == true) or (obj.Value == opt)
	end

	local function rebuild()
		for _, c in ipairs(listWrap:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		table.clear(items)
		valLbl.Text = formatSummary()

		for optIndex, opt in ipairs(obj.Options) do
			local sel = isSelected(opt)
			local itemBtn = create("TextButton", {
				AutoButtonColor = false,
				Text = "",
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundColor3 = sel and T.Accent or T.Hover,
				BackgroundTransparency = sel and 0.90 or 1,
				LayoutOrder = optIndex,
				ZIndex = 7,
			}, listWrap)
			addCorner(itemBtn, 5)

			local itemLbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -30, 1, 0),
				Text = tostring(opt),
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				Font = sel and T.FontSemiBold or T.FontRegular,
				TextSize = 12,
				TextColor3 = sel and T.Accent or T.TextSecondary,
				ZIndex = 8,
			}, itemBtn)

			local item = { btn = itemBtn, lbl = itemLbl, opt = opt }
			items[#items + 1] = item
			if sel then
				local ck = buildIcon(itemBtn, "check", 12, T.Accent, 8)
				item.check = ck
				ck.Frame.AnchorPoint = Vector2.new(1, 0.5)
				ck.Frame.Position = UDim2.new(1, -8, 0.5, 0)
			end

			itemBtn.MouseEnter:Connect(function()
				if not isSelected(opt) then
					itemBtn.BackgroundColor3 = T.Hover
					itemBtn.BackgroundTransparency = 0.35
					itemLbl.TextColor3 = T.TextPrimary
				end
			end)
			itemBtn.MouseLeave:Connect(function()
				if not isSelected(opt) then
					itemBtn.BackgroundTransparency = 1
					itemLbl.TextColor3 = T.TextSecondary
				end
			end)
			itemBtn.MouseButton1Click:Connect(function()
				if isMulti then
					local nextSelection = obj:Get()
					local at = table.find(nextSelection, opt)
					if at then table.remove(nextSelection, at) else table.insert(nextSelection, opt) end
					obj:Set(nextSelection)
				else
					obj:Set(opt)
					setOpen(false)
				end
			end)
		end
		applyFilter()
	end

	function obj:Get()
		if not isMulti then return self.Value end
		local out = {}
		for _, opt in ipairs(self.Options) do
			if self.Value[opt] then out[#out + 1] = opt end
		end
		return out
	end

	function obj:Set(val)
		if isMulti then
			-- Always keep the multi-select value as a set, whatever was passed in
			self.Value = {}
			if type(val) == "table" then
				for _, v in ipairs(val) do self.Value[v] = true end
			elseif val ~= nil then
				self.Value[val] = true
			end
		else
			self.Value = val
		end
		rebuild()
		cb(self:Get())
	end

	function obj:SetOptions(newOpts)
		self.Options = newOpts or {}
		updateSearchBox()
		if not isMulti and not table.find(self.Options, self.Value) then
			self.Value = self.Options[1] or ""
		end
		rebuild()
	end

	updateSearchBox()
	rebuild()
	win:_onAccent(function(c)
		for _, item in ipairs(items) do
			if item.check then
				item.btn.BackgroundColor3 = c
				item.lbl.TextColor3 = c
				item.check:SetColor(c)
			end
		end
	end)
	trigger.MouseButton1Click:Connect(function() setOpen(not open) end)
	function obj:SetOpen(state) setOpen(state == true) end
	function obj:IsOpen() return open end
	function obj:SetSearch(text)
		if searchBox then searchBox.Text = tostring(text or "") end
	end

	win._animators[#win._animators + 1] = function(dt, realDt)
		openT = damp(openT, open and 1 or 0, dt, T.AnimSpeed)
		-- Items cascade in one after another each time the list opens
		if open and not wasOpen then staggerT = 0 end
		wasOpen = open
		staggerT += (realDt or 1 / 60)
		local k = 0
		for _, it in ipairs(items) do
			if it.btn.Visible then
				local a = win:_motion() and math.clamp((staggerT - math.min(k, 5) * 0.018) / 0.12, 0, 1) or 1
				it.lbl.TextTransparency = 1 - a
				it.lbl.Position = UDim2.fromOffset(8 + math.floor((1 - easeOutCubic(a)) * 8 + 0.5), 0)
				k += 1
			end
		end
		local count = k + (searchBox and 1 or 0)
		local fullH = count * 26 + math.max(0, count - 1) * 2 + 8
		listWrap.Size = UDim2.new(1, -4, 0, fullH)
		listClip.Size = UDim2.new(1, 4, 0, (fullH + 3) * openT)
		listClip.Visible = openT > 0.02
		wrap.Size = UDim2.new(1, 0, 0, 52 + (fullH + 7) * openT)
		chev.Frame.Rotation = openT * 180
		chev:SetColor(T.TextMuted:Lerp(T.Accent, openT))
		trigStroke.Color = fieldBorder(T, trigger, openT)
		valLbl.TextColor3 = trigger.Interactable and T.TextPrimary or T.TextMuted
	end

	win:_registerFlag(opts.Flag, obj, isMulti and "table" or "string")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

-- 6. Keybind Picker
function SectionMT:AddKeybind(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local cb = opts.Callback or function() end

	local row = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 24),
		ZIndex = 6,
	}, self._holder)

	local keyLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -90, 1, 0),
		Text = opts.Text or "Keybind",
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, row)

	local chip = create("TextButton", {
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(26, 22),
		BackgroundColor3 = T.Elevated,
		Text = formatKeyName(opts.Default or Enum.KeyCode.K),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = T.FontMono,
		TextSize = 11,
		TextColor3 = T.TextPrimary,
		ZIndex = 7,
	}, row)
	addCorner(chip, 5)
	-- UIGradient also multiplies a TextButton's glyphs. Keep its text bright.
	win:_registerGlassSurface(chip, "Widget")

	-- Chip width follows the bound key's name (measured, then eased into place)
	local chipW, chipTarget = 26, 26
	local function fitChip(text)
		chip.Text = text
		local ok, size = pcall(function()
			return TextService:GetTextSize(text, 11, measureFont(T.FontMono, true), Vector2.new(400, 22))
		end)
		chipTarget = math.max(26, math.ceil(ok and size.X or #text * 7) + 16)
	end
	fitChip(chip.Text)
	chipW = chipTarget
	chip.Size = UDim2.fromOffset(chipW, 22)
	reserveValueWidth(win, keyLabel, chip)
	win._animators[#win._animators + 1] = function(dt)
		if not chip.Parent then return true end
		chipW = damp(chipW, chipTarget, dt, 18)
		chip.Size = UDim2.fromOffset(math.floor(chipW + 0.5), 22)
		return false
	end
	local chipStroke = addStroke(chip, T.BorderDefault, 1)

	local obj = { Value = opts.Default or Enum.KeyCode.K, _root = row, _searchText = opts.Text or "Keybind" }
	local listening = false

	function obj:Get() return self.Value end
	function obj:Set(kc)
		kc = resolveKeyCode(kc)
		if not kc then return end
		fitChip(formatKeyName(kc))
		if self.Value == kc then return end
		self.Value = kc
		cb(kc)
	end

	function obj:_cancelListen()
		listening = false
		chipStroke.Color = T.BorderDefault
		fitChip(formatKeyName(self.Value))
		if win._activeKeyListener == self then win._activeKeyListener = nil end
		task.defer(function()
			if not win._activeKeyListener then win._listeningKey = false end
		end)
	end

	chip.MouseButton1Click:Connect(function()
		-- Only one keybind may listen at a time
		if win._activeKeyListener and win._activeKeyListener ~= obj then
			win._activeKeyListener:_cancelListen()
		end
		win._activeKeyListener = obj
		listening = true
		win._listeningKey = true
		fitChip("...")
		chipStroke.Color = T.Accent
	end)

	win._conns[#win._conns + 1] = UserInputService.InputBegan:Connect(function(input)
		if not listening then return end
		if UserInputService:GetFocusedTextBox() ~= nil then return end
		-- Clicking elsewhere cancels listening (otherwise the toggle key stays blocked)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			task.defer(function()
				if not win._destroyed and listening and win._activeKeyListener == obj and chip.Text == "..." then
					-- the chip's own click re-arms before this runs; only cancel stray clicks
					local mp = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
					local p, s = chip.AbsolutePosition, chip.AbsoluteSize
					if not (mp.X >= p.X and mp.X <= p.X + s.X and mp.Y >= p.Y and mp.Y <= p.Y + s.Y) then
						obj:_cancelListen()
					end
				end
			end)
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			obj:_cancelListen()
			if input.KeyCode ~= Enum.KeyCode.Escape then
				local other = win:_keyConflict(obj, input.KeyCode)
				if other then
					local key = input.KeyCode
					win:Dialog({Title = "Key already assigned", Content = formatKeyName(key) .. " is used by " .. other .. ". Use it for both?",
						Buttons = {{Text = "Cancel"}, {Text = "Use both", Callback = function()
							if not obj._destroyed then obj:Set(key) end
						end}}})
				else
					obj:Set(input.KeyCode)
				end
			end
		end
	end)

	-- Optional behaviour: Mode = "Toggle" | "Hold" | "Always", Pressed(state) on change
	local mode = opts.Mode
	local pressedCb = opts.Pressed or function() end
	obj.Name = opts.Text or "Keybind"
	obj.Mode = mode
	obj.State = (mode == "Always")
	function obj:GetState() return self.State end
	function obj:SetState(state)
		state = state == true
		if mode == "Always" then state = true end
		if state ~= self.State then
			self.State = state
			pressedCb(state)
		end
	end
	if mode then
		win._keybinds[#win._keybinds + 1] = obj
		win._conns[#win._conns + 1] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if input == win._consumedKey or obj._disabled or obj._hidden or win._listeningKey or gameProcessed or UserInputService:GetFocusedTextBox() ~= nil then return end
			if input.KeyCode ~= obj.Value then return end
			if mode == "Toggle" then obj:SetState(not obj.State)
			elseif mode == "Hold" then obj:SetState(true) end
		end)
		win._conns[#win._conns + 1] = UserInputService.InputEnded:Connect(function(input)
			if mode == "Hold" and input.KeyCode == obj.Value then obj:SetState(false) end
		end)
	end

	win:_registerFlag(opts.Flag, obj, "keybind")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

-- 7. Pro Smooth HSV Color Picker
-- Include the cursor radius, its stroke and a pixel of breathing room.
local function pickerPosition(s, v, inset)
	local y = 1 - v
	return UDim2.new(s, math.round((1 - 2 * s) * inset), y, math.round((1 - 2 * y) * inset))
end

function SectionMT:AddColorWheel(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local cb = opts.Callback or function() end
	local initCol = opts.Default
	if type(initCol) == "string" then initCol = hexToColor(initCol) end
	if typeof(initCol) ~= "Color3" then initCol = T.Accent end
	local h0, s0, v0 = initCol:ToHSV()

	local HEADER_H = 26
	local squareH = 112
	local hueY = squareH + spacing.gap
	local rgbY = hueY + 18 + spacing.gap
	local presetsY = rgbY + 26 + spacing.gap
	local PANEL_H = presetsY + 22

	local wrap = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, HEADER_H),
		ClipsDescendants = false,
		ZIndex = 6,
	}, self._holder)

	local headerBtn = create("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, HEADER_H),
		Text = "",
		ZIndex = 6,
	}, wrap)

	local colorLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -96, 1, 0),
		TextWrapped = true,
		Text = opts.Text or "Primary Accent",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, headerBtn)

	local swPill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(90, 22),
		BackgroundColor3 = T.Input,
		ZIndex = 6,
	}, headerBtn)
	addCorner(swPill, 6)
	win:_registerGlassSurface(swPill, "Input")
	local swStroke = addStroke(swPill, T.BorderDefault, 1)

	local swDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 5, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = initCol,
		ZIndex = 7,
	}, swPill)
	addCorner(swDot, 3)

	local hexInput = create("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(22, 0),
		Size = UDim2.new(1, -26, 1, 0),
		Text = colorToHex(initCol),
		TextColor3 = T.TextPrimary,
		Font = T.FontMono,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 8,
	}, swPill)

	-- Dedicated 2px-bleed clip wrapper so svCanvas/RGB/Preset borders never clip!
	local panelClip = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, -2, 0, HEADER_H + 6),
		Size = UDim2.new(1, 4, 0, 0),
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 6,
	}, wrap)

	local headerHeight = HEADER_H
	local function fitHeader()
		local height = math.ceil(colorLabel.TextBounds.Y / math.max(win.Scale, 0.01))
		headerHeight = math.max(HEADER_H, height + 4)
		headerBtn.Size = UDim2.new(1, 0, 0, headerHeight)
		panelClip.Position = UDim2.new(0, -2, 0, headerHeight + 6)
	end
	colorLabel.AutomaticSize = Enum.AutomaticSize.Y
	colorLabel.Size = UDim2.new(1, -96, 0, HEADER_H)
	colorLabel:GetPropertyChangedSignal("TextBounds"):Connect(fitHeader)
	colorLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHeader)
	fitHeader()

	local panel = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 0, PANEL_H),
		ZIndex = 6,
	}, panelClip)

	-- 2D Saturation-Value Canvas (3-layer exact UIGradient with rounded inner layers)
	local svCanvas = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.new(1, 0, 0, squareH),
		BackgroundColor3 = Color3.fromHSV(h0, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 7,
	}, panel)
	addCorner(svCanvas, 8)
	addStroke(svCanvas, T.BorderDefault, 1)

	local satLayer = create("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 8,
	}, svCanvas)
	addCorner(satLayer, 8)
	create("UIGradient", { Transparency = NumberSequence.new(0, 1) }, satLayer)

	local valLayer = create("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		ZIndex = 9,
	}, svCanvas)
	addCorner(valLayer, 8)
	create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, valLayer)

	local svCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(s0, 1 - v0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = initCol,
		ZIndex = 10,
	}, svCanvas)
	addPill(svCursor)
	local svRing = addStroke(svCursor, T.TextPrimary, 2)

	-- 7-Stop Smooth Full-Spectrum Rainbow Hue Bar
	local hueHit = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, hueY),
		Size = UDim2.new(1, 0, 0, 18),
		ZIndex = 7,
	}, panel)

	local hueBar = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.new(1, -18, 0, 11),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 7,
	}, hueHit)
	addPill(hueBar)
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
		}),
	}, hueBar)

	local hueThumb = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(h0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 8,
	}, hueBar)
	addPill(hueThumb)
	addStroke(hueThumb, T.Shell, 2)

	-- Live R / G / B Cells
	local rgbRow = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, rgbY),
		Size = UDim2.new(1, 0, 0, 26),
		ZIndex = 7,
	}, panel)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, rgbRow)

	local rgbLabels = {}
	for i, ch in ipairs({ "R", "G", "B" }) do
		local cell = create("Frame", {
			Size = UDim2.new(1/3, -4, 1, 0),
			BackgroundColor3 = T.Input,
			ZIndex = 7,
		}, rgbRow)
		addCorner(cell, 6)
		win:_registerGlassSurface(cell, "Input")
		addStroke(cell, T.BorderSubtle, 1)

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(0, 12, 1, 0),
			Text = ch,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = T.FontMono,
			TextSize = 10,
			TextColor3 = T.TextMuted,
			ZIndex = 8,
		}, cell)

		rgbLabels[i] = create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(15, 0),
			Size = UDim2.new(1, -21, 1, 0),
			Text = "0",
			TextXAlignment = Enum.TextXAlignment.Right,
			Font = T.FontMono,
			TextSize = 11,
			TextColor3 = T.TextPrimary,
			ZIndex = 8,
		}, cell)
	end

	-- Quick Presets Row
	local presetRow = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, presetsY),
		Size = UDim2.new(1, 0, 0, 22),
		ZIndex = 7,
	}, panel)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 56, 1, 0),
		Text = "Presets",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontMedium,
		TextSize = 11,
		TextColor3 = T.TextMuted,
		ZIndex = 7,
	}, presetRow)

	local dotHolder = create("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(#ACCENT_PRESETS * 19 - 4, 18),
		ZIndex = 7,
	}, presetRow)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
	}, dotHolder)

	local obj = { H = h0, S = s0, V = v0, Value = initCol, _root = wrap, _searchText = opts.Text or "Color" }
	local open = (opts.Expanded == true)
	local openT = open and 1 or 0
	local dragSV, dragHue = false, false
	local presetRings = {}

	local function syncVisuals(fire)
		local col = Color3.fromHSV(obj.H, obj.S, obj.V)
		local previous = obj.Value
		obj.Value = col
		swDot.BackgroundColor3 = col
		local hexNow = colorToHex(col)
		hexInput.Text = hexNow
		svCanvas.BackgroundColor3 = Color3.fromHSV(obj.H, 1, 1)
		svCursor.BackgroundColor3 = col
		svRing.Color = accentInk(T, col)
		svCursor.Position = pickerPosition(obj.S, obj.V, 9)
		hueThumb.Position = UDim2.fromScale(obj.H, 0.5)
		rgbLabels[1].Text = tostring(math.floor(col.R * 255 + 0.5))
		rgbLabels[2].Text = tostring(math.floor(col.G * 255 + 0.5))
		rgbLabels[3].Text = tostring(math.floor(col.B * 255 + 0.5))
		for _, entry in ipairs(presetRings) do
			entry.stroke.Transparency = (entry.hex == hexNow) and 0 or 1
		end
		if fire then win:_change(obj, previous, col); cb(col, hexNow) end
	end

	for _, pCol in ipairs(ACCENT_PRESETS) do
		local pBtn = create("TextButton", {
			AutoButtonColor = false,
			Text = "",
			Size = UDim2.fromOffset(15, 15),
			BackgroundColor3 = pCol,
			ZIndex = 8,
		}, dotHolder)
		addPill(pBtn)
		local pRing = addStroke(pBtn, T.TextPrimary, 1, 1)
		presetRings[#presetRings + 1] = { stroke = pRing, hex = colorToHex(pCol) }
		pBtn.MouseButton1Click:Connect(function() obj:Set(pCol) end)
	end

	syncVisuals(false)

	function obj:Get() return self.Value end
	function obj:GetHex() return colorToHex(self.Value) end
	local function setColor(col, fire)
		if type(col) == "string" then
			col = hexToColor(col)
			if not col then return end
		end
		if typeof(col) ~= "Color3" then return end
		if col == obj.Value then return end
		local h, sat, v = col:ToHSV()
		-- Greys report hue 0; keep the current hue so the slider doesn't jump
		if sat > 0.001 and v > 0.001 then obj.H = h end
		obj.S, obj.V = sat, v
		syncVisuals(fire)
	end
	function obj:Set(col)
		setColor(col, true)
	end
	if opts.SyncAccent then
		-- Programmatic theme updates must not call SetAccent recursively.
		win:_onAccent(function(c) setColor(c, false) end)
	end

	local function updateSV(pos)
		obj.S = math.clamp((pos.X - svCanvas.AbsolutePosition.X) / math.max(svCanvas.AbsoluteSize.X, 1), 0, 1)
		obj.V = 1 - math.clamp((pos.Y - svCanvas.AbsolutePosition.Y) / math.max(svCanvas.AbsoluteSize.Y, 1), 0, 1)
		syncVisuals(true)
	end

	local function updateHue(pos)
		obj.H = math.clamp((pos.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
		syncVisuals(true)
	end

	headerBtn.MouseButton1Click:Connect(function() open = not open end)
	hexInput.FocusLost:Connect(function()
		local parsed = hexToColor(hexInput.Text)
		if parsed then obj:Set(parsed) end
		hexInput.Text = obj:GetHex()
	end)

	svCanvas.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			obj._gesture = {}; dragSV = true; updateSV(i.Position)
		end
	end)
	hueHit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			obj._gesture = {}; dragHue = true; updateHue(i.Position)
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			if dragSV then updateSV(i.Position) elseif dragHue then updateHue(i.Position) end
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			obj._gesture = nil
			dragSV, dragHue = false, false
		end
	end)

	win._animators[#win._animators + 1] = function(dt)
		openT = damp(openT, open and 1 or 0, dt, T.AnimSpeed)
		panelClip.Size = UDim2.new(1, 4, 0, (PANEL_H + 6) * openT)
		panelClip.Visible = openT > 0.02
		wrap.Size = UDim2.new(1, 0, 0, headerHeight + (PANEL_H + 10) * openT)
		swStroke.Color = fieldBorder(T, hexInput, hexInput:IsFocused() and 1 or openT * 0.5)
	end

	win:_registerFlag(opts.Flag, obj, "color")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

SectionMT.AddColorPicker = SectionMT.AddColorWheel

--============================================================================--
--  8. Live 3D LocalPlayer Avatar ESP Preview Widget (ViewportFrame + WorldModel)
--     • Clones Players.LocalPlayer's actual 3D Roblox avatar (R15 & R6 support)
--     • Interactive 360° click-and-drag orbit + gentle idle sway
--     • Exact real-time 3D-to-2D projection for Box/Corners/Fill, Skeleton,
--       Head Reticle, Health/Armor Bars, Name/Weapon/Distance, Flags, Tracer
--     • Real 3D Chams material/highlight mode + custom RegisterLayer(id, fn) API
--============================================================================--

local function project3DToViewport(cam, vpW, vpH, worldPos)
	local rel = cam.CFrame:PointToObjectSpace(worldPos)
	if rel.Z >= -0.05 then return nil end
	local halfH = math.tan(math.rad(cam.FieldOfView * 0.5)) * (-rel.Z)
	local halfW = halfH * (vpW / math.max(vpH, 1))
	local nx = (rel.X / halfW) * 0.5 + 0.5
	local ny = (-rel.Y / halfH) * 0.5 + 0.5
	return Vector2.new(nx * vpW, ny * vpH)
end

local function updateSegment2D(seg, a, b, thickness)
	if not (a and b) then
		seg.Visible = false
		return
	end
	local dx, dy = b.X - a.X, b.Y - a.Y
	local len = math.sqrt(dx * dx + dy * dy)
	seg.Position = UDim2.fromOffset((a.X + b.X) * 0.5, (a.Y + b.Y) * 0.5)
	seg.Size = UDim2.fromOffset(len + thickness, thickness)
	seg.Rotation = math.deg(math.atan2(dy, dx))
end

function SectionMT:AddESPPreview(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local previewH = opts.Height or 316
	local localPlr = Players.LocalPlayer

	local stage = create("Frame", {
		Name = "ESPPreviewStage",
		Size = UDim2.new(1, 0, 0, previewH),
		BackgroundColor3 = T.Input,
		ClipsDescendants = true,
		ZIndex = 6,
	}, self._holder)
	addCorner(stage, 8)
	addStroke(stage, T.BorderSubtle, 1)

	-- Soft studio backdrop gradient inside 3D stage (clean, zero grid noise)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(16, 16, 20), Color3.fromRGB(9, 9, 11)),
	}, stage)

	-- Subtle ground shadow ellipse under 3D avatar
	local floorGlow = create("Frame", {
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.84, 0),
		Size = UDim2.fromOffset(110, 18),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		ZIndex = 6,
	}, stage)
	addPill(floorGlow)

	-- 3D ViewportFrame + WorldModel + Studio Camera
	local viewport = create("ViewportFrame", {
		Name = "AvatarViewport3D",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = Color3.fromRGB(215, 218, 228),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-0.5, -0.8, -1.6),
		ZIndex = 7,
	}, stage)
	addCorner(viewport, 8)

	local worldModel = create("WorldModel", { Name = "PreviewWorld" }, viewport)
	local cam = create("Camera", { Name = "PreviewCamera", FieldOfView = 38 }, viewport)
	viewport.CurrentCamera = cam

	-- Top-right "Sim Damage" button
	local simBtn = create("TextButton", {
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(72, 18),
		BackgroundColor3 = T.Card,
		Text = "Sim Damage",
		Font = T.FontMono,
		TextSize = 10,
		TextColor3 = T.TextMuted,
		ZIndex = 17,
	}, stage)
	addCorner(simBtn, 4)
	addStroke(simBtn, T.BorderSubtle, 1)

	-- Full-stage 2D ESP Overlay Canvas (aligned 1:1 with ViewportFrame coordinates)
	local overlay = create("Frame", {
		Name = "ESPOverlay2D",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 9,
	}, stage)

	local customLayerFolder = create("Frame", {
		Name = "CustomESPLayers",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 14,
	}, overlay)

	-- (1) Bounding Box + Box Fill + Corner Brackets
	local boxFull = create("Frame", {
		BackgroundColor3 = T.Accent,
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, overlay)
	local boxFullStroke = addStroke(boxFull, T.Accent, 1.3, 0)

	local corners = {}
	for i = 1, 8 do
		corners[i] = create("Frame", {
			BorderSizePixel = 0,
			BackgroundColor3 = T.Accent,
			Visible = false,
			ZIndex = 11,
		}, overlay)
	end

	-- (2) Pre-allocated 3D-Projected Skeleton Segments (14 bones covers R15 & R6)
	local skelSegs = {}
	for i = 1, 14 do
		skelSegs[i] = create("Frame", {
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = T.Accent,
			Visible = false,
			ZIndex = 11,
		}, overlay)
		addPill(skelSegs[i])
	end

	-- (3) Head Reticle
	local headDot = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(9, 9),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, overlay)
	addPill(headDot)
	local headDotStroke = addStroke(headDot, T.Accent, 1.5)

	-- (4) Health Bar (Left of Box)
	local hpBg = create("Frame", {
		BackgroundColor3 = Color3.fromRGB(16, 16, 20),
		BorderSizePixel = 0,
		ZIndex = 11,
	}, overlay)
	addStroke(hpBg, Color3.fromRGB(0, 0, 0), 1)
	local hpFill = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.86),
		BackgroundColor3 = T.Success,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, hpBg)
	local hpTxt = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(22, 12),
		Text = "86",
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = T.FontMono,
		TextSize = 9,
		TextColor3 = T.TextPrimary,
		ZIndex = 13,
	}, overlay)

	-- (5) Armor / Shield Bar (Bottom of Box)
	local armBg = create("Frame", {
		BackgroundColor3 = Color3.fromRGB(16, 16, 20),
		BorderSizePixel = 0,
		ZIndex = 11,
	}, overlay)
	local armFill = create("Frame", {
		Size = UDim2.fromScale(0.68, 1),
		BackgroundColor3 = Color3.fromRGB(96, 165, 250),
		BorderSizePixel = 0,
		ZIndex = 12,
	}, armBg)

	-- (6) Top Name Tag (Defaults to executing player's DisplayName / Name)
	local nameLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(180, 15),
		Text = localPlr and (localPlr.DisplayName or localPlr.Name) or "LocalPlayer",
		Font = T.FontSemiBold,
		TextSize = 11,
		TextColor3 = T.TextPrimary,
		ZIndex = 13,
	}, overlay)

	-- (7) Bottom Weapon & Distance Tag
	local weaponLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(180, 13),
		Text = "[RAILGUN]  ·  42.8m",
		Font = T.FontMono,
		TextSize = 10,
		TextColor3 = T.TextSecondary,
		ZIndex = 13,
	}, overlay)

	-- (9) Snapline Tracer
	local tracerSeg = create("Frame", {
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = T.Accent,
		BackgroundTransparency = 0.25,
		ZIndex = 10,
	}, overlay)
	addPill(tracerSeg)

	--========================================================================--
	--  3D LocalPlayer Avatar Preview & Chams Manager
	--========================================================================--

	local avatarModel = nil
	local avatarBaseCF = CFrame.new()
	local avatarOriginParts = {} -- { { part, color, material, transparency, textureId } }
	local avatarBodyParts = {}   -- Core limbs/head used for tight ESP bounding box
	local camDist = 7.4

	local CORE_LIMB_NAMES = {
		Head = true, Torso = true, UpperTorso = true, LowerTorso = true,
		["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
		LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
		RightUpperArm = true, RightLowerArm = true, RightHand = true,
		LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
		RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
	}

	local function applyChamsState(enabled, chamsCol)
		for _, entry in ipairs(avatarOriginParts) do
			local p = entry.part
			if p and p.Parent then
				if enabled then
					p.Material = Enum.Material.ForceField
					p.Color = chamsCol
					p.Transparency = math.max(entry.transparency, 0.18)
				else
					p.Material = entry.material
					p.Color = entry.color
					p.Transparency = entry.transparency
				end
			end
		end
	end

	local function loadLocalAvatar()
		for _, c in ipairs(worldModel:GetChildren()) do c:Destroy() end
		avatarModel = nil
		avatarOriginParts = {}
		avatarBodyParts = {}

		local cloned
		-- 1. Prefer live spawned LocalPlayer.Character (exact current outfit/accessories)
		if localPlr and localPlr.Character then
			local char = localPlr.Character
			local prevArch = char.Archivable
			char.Archivable = true
			local ok, res = pcall(function() return char:Clone() end)
			char.Archivable = prevArch
			if ok and res then cloned = res end
		end

		-- 2. Fallback: CreateHumanoidModelFromUserId if character isn't loaded yet
		if not cloned and localPlr then
			local ok, res = pcall(function()
				return Players:CreateHumanoidModelFromUserId(localPlr.UserId)
			end)
			if ok and res then cloned = res end
		end

		if not cloned then return end

		-- Clean up scripts, sounds, forces, overhead billboards
		for _, d in ipairs(cloned:GetDescendants()) do
			if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ForceField")
				or d:IsA("BillboardGui") or d:IsA("SurfaceGui")
				or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
				d:Destroy()
			elseif d:IsA("Humanoid") then
				d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				d.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				if d.Name ~= "HumanoidRootPart" then
					avatarOriginParts[#avatarOriginParts + 1] = {
						part = d,
						color = d.Color,
						material = d.Material,
						transparency = d.Transparency,
					}
					if CORE_LIMB_NAMES[d.Name] then
						avatarBodyParts[#avatarBodyParts + 1] = d
					end
				end
			end
		end

		cloned.Name = "LocalAvatar3D"
		cloned.Parent = worldModel

		-- Normalize orientation so the avatar faces straight toward the camera (+Z) at world origin (0,0,0)
		local rootPart = cloned:FindFirstChild("HumanoidRootPart") or cloned:FindFirstChild("Torso") or cloned:FindFirstChild("UpperTorso")
		if rootPart and rootPart:IsA("BasePart") then
			cloned.PrimaryPart = rootPart
			-- Pivot root to origin facing +Z (toward camera at +Z)
			cloned:PivotTo(CFrame.lookAt(Vector3.new(0, 0, 0), Vector3.new(0, 0, 1)))
		end

		-- Center bounding box vertically at origin and auto-fit camera distance
		local bbCF = cloned:GetBoundingBox()
		local currentPivot = cloned:GetPivot()
		local offset = currentPivot.Position - bbCF.Position
		avatarBaseCF = CFrame.new(offset) * (currentPivot - currentPivot.Position)
		cloned:PivotTo(avatarBaseCF)

		-- Frame camera tightly around the actual core body height (~62% of viewport height)
		local bodyH = 5.2
		if #avatarBodyParts > 0 then
			local minY3, maxY3 = math.huge, -math.huge
			for _, bp in ipairs(avatarBodyParts) do
				local yTop = bp.Position.Y + bp.Size.Y * 0.5
				local yBot = bp.Position.Y - bp.Size.Y * 0.5
				if yBot < minY3 then minY3 = yBot end
				if yTop > maxY3 then maxY3 = yTop end
			end
			if maxY3 > minY3 then
				bodyH = math.clamp(maxY3 - minY3, 4.2, 7.5)
				-- Re-center vertically on the core body (ignoring tall hats)
				local midY = (minY3 + maxY3) * 0.5
				cloned:PivotTo(CFrame.new(0, -midY, 0) * cloned:GetPivot())
			end
		end
		camDist = (bodyH * 0.84) / math.tan(math.rad(cam.FieldOfView * 0.5))
		avatarModel = cloned
	end

	-- State table
	local state = {
		Enabled     = true,
		Box         = true,
		BoxStyle    = "Corners", -- "Full" | "Corners"
		BoxFill     = true,
		Chams       = false,
		Skeleton    = true,
		HealthBar   = true,
		ArmorBar    = true,
		NameTag     = true,
		Distance    = true,
		Weapon      = true,
		Tracer      = true,
		HeadDot     = true,
		Flags       = true,
		Color       = opts.Color or T.Accent,
		ChamsColor  = opts.ChamsColor or T.Accent,
		Health      = 86,
		Armor       = 68,
		TargetName  = localPlr and (localPlr.DisplayName or localPlr.Name) or "LocalPlayer",
		WeaponName  = "RAILGUN",
		DistMeters  = 42.8,
	}

	local customLayers = {}
	local projectedRig = { Bounds = { X = 60, Y = 40, W = 100, H = 180 } }
	local dispHP = state.Health

	local obj = {
		State       = state,
		Canvas      = overlay,
		Viewport    = viewport,
		CustomRoot  = customLayerFolder,
		Rig         = projectedRig,
		_root       = stage,
		_searchText = "ESP Preview 3D Avatar Box Skeleton Chams Health Tracer",
	}

	function obj:ReloadAvatar()
		loadLocalAvatar()
		self:Refresh()
	end

	function obj:RegisterLayer(id, renderFn)
		customLayers[id] = renderFn
		self:Refresh()
	end

	function obj:UnregisterLayer(id)
		customLayers[id] = nil
		local existing = customLayerFolder:FindFirstChild("Layer_" .. tostring(id))
		if existing then existing:Destroy() end
	end

	local followsAccent = {
		Color = not opts.LockColor and opts.Color == nil,
		ChamsColor = not opts.LockColor and opts.ChamsColor == nil,
	}
	local function setProperty(key, value)
		if followsAccent[key] ~= nil then
			followsAccent[key] = not opts.LockColor and value == nil
			value = value or T.Accent
		end
		state[key] = value
	end

	function obj:Set(key, value)
		setProperty(key, value)
		self:Refresh()
	end

	function obj:SetState(patch)
		for k, v in pairs(patch) do setProperty(k, v) end
		self:Refresh()
	end

	function obj:Refresh()
		local en = state.Enabled == true
		local col = state.Color or T.Accent
		local cCol = state.ChamsColor or col

		local useFull    = en and state.Box and (state.BoxStyle == "Full")
		local useCorners = en and state.Box and (state.BoxStyle ~= "Full")
		boxFull.Visible = en and (useFull or state.BoxFill)
		boxFullStroke.Transparency = useFull and 0 or 1
		boxFullStroke.Color = col
		boxFull.BackgroundColor3 = col
		boxFull.BackgroundTransparency = (en and state.BoxFill) and 0.91 or 1

		for _, c in ipairs(corners) do
			c.Visible = useCorners
			c.BackgroundColor3 = col
		end

		applyChamsState(en and state.Chams, cCol)

		for _, seg in ipairs(skelSegs) do
			seg.BackgroundColor3 = col
			if not (en and state.Skeleton) then seg.Visible = false end
		end

		headDot.Visible = en and state.HeadDot
		headDotStroke.Color = col

		hpBg.Visible = en and state.HealthBar
		hpTxt.Visible = en and state.HealthBar
		armBg.Visible = en and state.ArmorBar
		armFill.Size = UDim2.fromScale(math.clamp(state.Armor / 100, 0, 1), 1)

		nameLbl.Visible = en and state.NameTag
		nameLbl.Text = tostring(state.TargetName)

		local bottomParts = {}
		if state.Weapon then bottomParts[#bottomParts + 1] = "[" .. tostring(state.WeaponName) .. "]" end
		if state.Distance then bottomParts[#bottomParts + 1] = string.format("%.1fm", state.DistMeters) end
		weaponLbl.Visible = en and (#bottomParts > 0)
		weaponLbl.Text = table.concat(bottomParts, "  ·  ")


		tracerSeg.Visible = en and state.Tracer
		tracerSeg.BackgroundColor3 = col
	end

	-- Interactive 360° Drag-to-Orbit on the 3D Viewport
	local orbitDrag, lastOrbitX = false, 0
	local yawAngle, yawVel = 0, 0

	stage.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			orbitDrag = true
			lastOrbitX = i.Position.X
			yawVel = 0
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if orbitDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local dx = i.Position.X - lastOrbitX
			lastOrbitX = i.Position.X
			yawVel = dx * 0.015
			yawAngle += yawVel
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			orbitDrag = false
		end
	end)

	-- Sim Damage button cycles HP
	local hpCycle = { 86, 52, 22, 100 }
	local hpIdx = 1
	simBtn.MouseButton1Click:Connect(function()
		hpIdx = (hpIdx % #hpCycle) + 1
		state.Health = hpCycle[hpIdx]
	end)

	win:_onAccent(function(c)
		if followsAccent.Color then state.Color = c end
		if followsAccent.ChamsColor then state.ChamsColor = c end
		obj:Refresh()
	end)

	-- Load initial 3D avatar & auto-refresh on respawn
	task.defer(function()
		if win._destroyed or not stage.Parent then return end
		loadLocalAvatar()
		obj:Refresh()
	end)
	if localPlr then
		win._conns[#win._conns + 1] = localPlr.CharacterAdded:Connect(function()
			task.wait(0.8)
			if stage.Parent then
				loadLocalAvatar()
				obj:Refresh()
			end
		end)
	end

	-- Extract live 3D joint positions (auto-supports R15 and R6 rigs)
	local function get3DJoints(model)
		local p = {}
		local function part(n) return model:FindFirstChild(n) end
		local head = part("Head")
		local ut = part("UpperTorso")
		if ut then
			-- R15 rig
			local lt   = part("LowerTorso")
			local lua  = part("LeftUpperArm");  local lla = part("LeftLowerArm");  local lh = part("LeftHand")
			local rua  = part("RightUpperArm"); local rla = part("RightLowerArm"); local rh = part("RightHand")
			local lul  = part("LeftUpperLeg");  local lll = part("LeftLowerLeg");  local lf = part("LeftFoot")
			local rul  = part("RightUpperLeg"); local rll = part("RightLowerLeg"); local rf = part("RightFoot")
			p.Head          = head and head.Position
			p.Neck          = ut and (ut.CFrame * Vector3.new(0, ut.Size.Y * 0.45, 0))
			p.Torso         = ut and ut.Position
			p.Pelvis        = lt and lt.Position
			p.LeftShoulder  = lua and (lua.CFrame * Vector3.new(0, lua.Size.Y * 0.35, 0))
			p.LeftElbow     = lla and (lla.CFrame * Vector3.new(0, lla.Size.Y * 0.35, 0))
			p.LeftHand      = lh and lh.Position
			p.RightShoulder = rua and (rua.CFrame * Vector3.new(0, rua.Size.Y * 0.35, 0))
			p.RightElbow    = rla and (rla.CFrame * Vector3.new(0, rla.Size.Y * 0.35, 0))
			p.RightHand     = rh and rh.Position
			p.LeftHip       = lul and (lul.CFrame * Vector3.new(0, lul.Size.Y * 0.35, 0))
			p.LeftKnee      = lll and (lll.CFrame * Vector3.new(0, lll.Size.Y * 0.35, 0))
			p.LeftFoot      = lf and lf.Position
			p.RightHip      = rul and (rul.CFrame * Vector3.new(0, rul.Size.Y * 0.35, 0))
			p.RightKnee     = rll and (rll.CFrame * Vector3.new(0, rll.Size.Y * 0.35, 0))
			p.RightFoot     = rf and rf.Position
		else
			-- R6 rig
			local t  = part("Torso")
			local la = part("Left Arm");  local ra = part("Right Arm")
			local ll = part("Left Leg");  local rl = part("Right Leg")
			p.Head          = head and head.Position
			p.Neck          = t and (t.CFrame * Vector3.new(0, t.Size.Y * 0.45, 0))
			p.Torso         = t and t.Position
			p.Pelvis        = t and (t.CFrame * Vector3.new(0, -t.Size.Y * 0.45, 0))
			p.LeftShoulder  = la and (la.CFrame * Vector3.new(0, la.Size.Y * 0.35, 0))
			p.LeftElbow     = la and la.Position
			p.LeftHand      = la and (la.CFrame * Vector3.new(0, -la.Size.Y * 0.45, 0))
			p.RightShoulder = ra and (ra.CFrame * Vector3.new(0, ra.Size.Y * 0.35, 0))
			p.RightElbow    = ra and ra.Position
			p.RightHand     = ra and (ra.CFrame * Vector3.new(0, -ra.Size.Y * 0.45, 0))
			p.LeftHip       = ll and (ll.CFrame * Vector3.new(0, ll.Size.Y * 0.38, 0))
			p.LeftKnee      = ll and ll.Position
			p.LeftFoot      = ll and (ll.CFrame * Vector3.new(0, -ll.Size.Y * 0.46, 0))
			p.RightHip      = rl and (rl.CFrame * Vector3.new(0, rl.Size.Y * 0.38, 0))
			p.RightKnee     = rl and rl.Position
			p.RightFoot     = rl and (rl.CFrame * Vector3.new(0, -rl.Size.Y * 0.46, 0))
		end
		return p
	end

	local BONE_PAIRS = {
		{ "Head", "Neck" }, { "Neck", "Pelvis" },
		{ "Neck", "LeftShoulder" }, { "LeftShoulder", "LeftElbow" }, { "LeftElbow", "LeftHand" },
		{ "Neck", "RightShoulder" }, { "RightShoulder", "RightElbow" }, { "RightElbow", "RightHand" },
		{ "Pelvis", "LeftHip" }, { "LeftHip", "LeftKnee" }, { "LeftKnee", "LeftFoot" },
		{ "Pelvis", "RightHip" }, { "RightHip", "RightKnee" }, { "RightKnee", "RightFoot" },
	}

	-- Per-frame 3D orbit + real-time 3D->2D ESP projection (unified RenderStepped)
	local layerWarned = {}
	local column = stage:FindFirstAncestorWhichIsA("ScrollingFrame")
	win._animators[#win._animators + 1] = function(_, realDt)
		if not stage.Parent then return true end
		local dt = realDt or 1 / 60

		-- Skip heavy 3D projection when tab or window isn't visible
		if not win.Visible or not stage.Visible then return false end
		if column and column.Parent and not column.Parent.Visible then return false end
		-- AbsoluteSize is post-UIScale; overlay offsets get scaled again, so undo it
		local sc = math.max(win.Scale, 0.01)
		local sw, sh = stage.AbsoluteSize.X / sc, stage.AbsoluteSize.Y / sc
		if sw < 20 or sh < 20 then return false end

		-- Smooth orbit camera rotation around the 3D avatar
		if not win:_motion() then
			yawVel = 0
		elseif not orbitDrag then
			local decay = math.exp(-dt * 6)
			yawAngle += yawVel * (1 - decay) * 9 + dt * 0.22
			yawVel *= decay
		end
		local camPos = Vector3.new(math.sin(yawAngle) * camDist, 0.25, math.cos(yawAngle) * camDist)
		cam.CFrame = CFrame.lookAt(camPos, Vector3.new(0, 0.05, 0))

		-- Project 3D bounding box + skeleton joints onto the 2D overlay
		local minX, minY, maxX, maxY = sw, sh, 0, 0
		local gotBounds = false

		if avatarModel and avatarModel.Parent then
			local partsToBound = (#avatarBodyParts > 0) and avatarBodyParts or avatarModel:GetDescendants()
			for _, bp in ipairs(partsToBound) do
				if bp:IsA("BasePart") and bp.Transparency < 1 then
					local cf, sz = bp.CFrame, bp.Size * 0.5
					for sx = -1, 1, 2 do
						for sy = -1, 1, 2 do
							for szSign = -1, 1, 2 do
								local pt = project3DToViewport(cam, sw, sh, cf:PointToWorldSpace(Vector3.new(sx * sz.X, sy * sz.Y, szSign * sz.Z)))
								if pt then
									gotBounds = true
									if pt.X < minX then minX = pt.X end
									if pt.Y < minY then minY = pt.Y end
									if pt.X > maxX then maxX = pt.X end
									if pt.Y > maxY then maxY = pt.Y end
								end
							end
						end
					end
				end
			end
		end

		if not gotBounds then
			minX, minY, maxX, maxY = sw * 0.30, sh * 0.16, sw * 0.70, sh * 0.80
		else
			-- Hug the projected silhouette; only keep it inside the stage.
			-- (Clamping to reserve label space used to cut the box through the
			-- avatar in narrow columns, which made the ESP look offset.)
			local PAD = 4
			minX = math.max(minX - PAD, 2)
			minY = math.max(minY - PAD, 2)
			maxX = math.min(maxX + PAD, sw - 2)
			maxY = math.min(maxY + PAD, sh - 2)
			if maxX < minX + 8 then maxX = minX + 8 end
			if maxY < minY + 8 then maxY = minY + 8 end
		end

		local bx, by = math.floor(minX + 0.5), math.floor(minY + 0.5)
		local bw, bh = math.floor(maxX - minX + 0.5), math.floor(maxY - minY + 0.5)
		projectedRig.Bounds = { X = bx, Y = by, W = bw, H = bh }

		-- Update Full Box / Fill
		boxFull.Position = UDim2.fromOffset(bx, by)
		boxFull.Size = UDim2.fromOffset(bw, bh)

		-- Update 8 Corner Brackets
		local cLen = math.clamp(math.floor(math.min(bw, bh) * 0.20), 10, 18)
		local cSpecs = {
			{ bx, by, cLen, 1.5 },                    { bx, by, 1.5, cLen },
			{ bx + bw - cLen, by, cLen, 1.5 },        { bx + bw - 1.5, by, 1.5, cLen },
			{ bx, by + bh - 1.5, cLen, 1.5 },         { bx, by + bh - cLen, 1.5, cLen },
			{ bx + bw - cLen, by + bh - 1.5, cLen, 1.5 }, { bx + bw - 1.5, by + bh - cLen, 1.5, cLen },
		}
		for i = 1, 8 do
			local cs = cSpecs[i]
			corners[i].Position = UDim2.fromOffset(cs[1], cs[2])
			corners[i].Size = UDim2.fromOffset(cs[3], cs[4])
		end

		-- Update Health & Armor Bars
		dispHP = damp(dispHP, state.Health, dt, 10)
		local pct = math.clamp(dispHP / 100, 0, 1)
		hpBg.Position = UDim2.fromOffset(bx - 8, by)
		hpBg.Size = UDim2.fromOffset(4, bh)
		hpFill.Size = UDim2.fromScale(1, pct)
		hpFill.BackgroundColor3 = (pct > 0.5)
			and T.Warning:Lerp(T.Success, (pct - 0.5) * 2)
			or T.Danger:Lerp(T.Warning, pct * 2)
		hpTxt.Text = tostring(math.floor(dispHP + 0.5))
		hpTxt.Position = UDim2.fromOffset(bx - 33, by + (1 - pct) * (bh - 12))

		armBg.Position = UDim2.fromOffset(bx, by + bh + 4)
		armBg.Size = UDim2.fromOffset(bw, 3)

		-- Update Name, Weapon/Distance, Flags & Tracer
		local centerX = bx + bw * 0.5
		nameLbl.Position = UDim2.fromOffset(centerX, by - 4)
		weaponLbl.Position = UDim2.fromOffset(centerX, by + bh + (state.ArmorBar and 10 or 5))

		if tracerSeg.Visible then
			updateSegment2D(tracerSeg, Vector2.new(sw * 0.5, sh), Vector2.new(centerX, by + bh), 1.3)
		end

		-- Project 3D Skeleton Bones & Head Reticle
		for k in pairs(projectedRig) do
			if k ~= "Bounds" then projectedRig[k] = nil end
		end
		if not (avatarModel and avatarModel.Parent) then
			for _, seg in ipairs(skelSegs) do seg.Visible = false end
			headDot.Visible = false
		end
		if avatarModel and avatarModel.Parent then
			local j3 = get3DJoints(avatarModel)
			for k, pos3 in pairs(j3) do
				projectedRig[k] = project3DToViewport(cam, sw, sh, pos3)
			end
			if projectedRig.Head then
				headDot.Position = UDim2.fromOffset(projectedRig.Head.X, projectedRig.Head.Y)
			end
			headDot.Visible = state.Enabled and state.HeadDot and projectedRig.Head ~= nil
			local showSkel = state.Enabled and state.Skeleton
			for i, pair in ipairs(BONE_PAIRS) do
				local seg = skelSegs[i]
				if showSkel then
					local a, b = projectedRig[pair[1]], projectedRig[pair[2]]
					seg.Visible = (a ~= nil and b ~= nil)
					if seg.Visible then updateSegment2D(seg, a, b, 1.4) end
				else
					seg.Visible = false
				end
			end
		end

		-- Invoke any developer-registered custom ESP layers with live projected 2D joints + 3D model
		for id, fn in pairs(customLayers) do
			local layerName = "Layer_" .. tostring(id)
			local container = customLayerFolder:FindFirstChild(layerName)
			if not container then
				container = create("Frame", {
					Name = layerName,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 14,
				}, customLayerFolder)
			end
			local ok, err = pcall(fn, container, projectedRig, state, avatarModel)
			if not ok and not layerWarned[id] then
				layerWarned[id] = true
				warn("[Ketamine] ESP layer '" .. tostring(id) .. "' errored: " .. tostring(err))
			end
		end

		return false
	end

	obj:Refresh()
	self._widgets[#self._widgets + 1] = obj
	return obj
end

--============================================================================--
--  9. Built-In Config Setup / Manager Builder (Window:BuildConfigTab(tab))
--     Populates any Tab with a complete Save / Load / Overwrite / Delete /
--     JSON Export-Import / Clipboard Config Manager wired to Window.Flags!
--============================================================================--

function WindowMT:BuildConfigTab(tab)
	local libSec   = tab:AddSection("Profiles", "left")
	local setupSec = tab:AddSection("New profile", "right")

	local selectedName = "default"
	local listDropdown
	local status = libSec:AddLabel("Loading profiles…")
	local active, storage, dirty
	local function showStatus()
		if status._destroyed then return end
		local text = active and (active .. "  ·  " .. storage) or "No profile loaded"
		status:Set(text .. (dirty and "  ·  Unsaved" or ""))
	end
	local function markSaved(name, persisted)
		active, storage, dirty = name, persisted and "Disk" or "Session only", false
		showStatus()
	end
	self._profileChanged = function()
		if not dirty and not status._destroyed then dirty = true; showStatus() end
	end
	self._markSaved = markSaved
	local function confirm(title, name, action)
		self:Dialog({Title=title .. "?",Content="Profile “" .. name .. "”. This cannot be undone.",
			Buttons={{Text="Cancel"},{Text=title,Variant="danger",Callback=action}}})
	end
	local function save(name)
		local _, clean, persisted = self.ConfigFS:Save(name,self:ExportConfig())
		markSaved(clean,persisted)
		self:Notify({Title="Profile saved",Message=clean .. (persisted and " saved to disk." or " saved for this session only.")})
		return clean
	end

	local function refreshList(pickName)
		local names = self.ConfigFS:List()
		if #names == 0 then
			local _, clean, persisted = self.ConfigFS:Save("default", self:ExportConfig())
			markSaved(clean,persisted)
			names = self.ConfigFS:List()
		end
		selectedName = pickName or selectedName
		listDropdown:SetOptions(names)
		if table.find(names, selectedName) then
			listDropdown:Set(selectedName)
		elseif names[1] then
			selectedName = names[1]
			listDropdown:Set(selectedName)
		end
	end

	listDropdown = libSec:AddDropdown({
		Text     = "Profile", History = false,
		Options  = { "default" },
		Default  = "default",
		Callback = function(v) selectedName = v end,
	})

	libSec:AddButton({
		Text     = "Load",
		Variant  = "primary",
		Callback = function()
			local raw = self.ConfigFS:Load(selectedName)
			if not raw then
				self:Notify({ Title = "Load Failed", Message = "Profile '" .. selectedName .. "' not found.", Type = "danger" })
				return
			end
			local ok, count = self:ImportConfig(raw)
			if ok then
				markSaved(selectedName,self.ConfigFS:OnDisk(selectedName))
				self:Notify({
					Title   = "Config Loaded",
					Message = string.format("Restored '%s' (%d settings).", selectedName, count),
					Type    = "success",
				})
			else
				self:Notify({ Title = "Parse Error", Message = tostring(count), Type = "danger" })
			end
		end,
	})

	libSec:AddButton({
		Text     = "Overwrite",
		Variant  = "secondary",
		Callback = function()
			local name = selectedName
			confirm("Overwrite",name,function() save(name) end)
		end,
	})

	libSec:AddButton({
		Text     = "Delete",
		Variant  = "danger",
		Callback = function()
			local name = selectedName
			confirm("Delete",name,function()
				if not self.ConfigFS:Delete(name) then
					self:Notify({Title="Delete failed",Message=name,Type="danger"})
					return
				end
				if active == name then active=nil; dirty=true; showStatus() end
				refreshList()
				self:Notify({Title="Profile deleted",Message=name})
			end)
		end,
	})

	-- Right column: Create / Export / Import
	local nameInput = setupSec:AddTextbox({
		Text        = "Name",
		Placeholder = "My profile", History=false,
		Default     = "",
	})

	setupSec:AddButton({
		Text     = "Save as new",
		Variant  = "secondary",
		Callback = function()
			local n = nameInput:Get():match("^%s*(.-)%s*$")
			if n == "" then
				self:Notify({Title="Enter a profile name",Type="warning"})
				return
			end
			local clean = self.ConfigFS:CleanName(n)
			for _, existing in ipairs(self.ConfigFS:List()) do
				if string.lower(existing) == string.lower(clean) then
					self:Notify({Title="Name already used",Message="Use Overwrite or choose a different name.",Type="warning"})
					return
				end
			end
			refreshList(save(clean))
		end,
	})

	setupSec:AddDivider("Import / export")

	local jsonInput = setupSec:AddTextbox({
		Text        = "JSON", History=false,
		Placeholder = "{\"flags\":{...}}",
		Default     = "",
	})

	setupSec:AddButton({
		Text     = "Import",
		Variant  = "secondary",
		Callback = function()
			local ok, info = self:ImportConfig(jsonInput:Get())
			if ok then
				self._profileChanged()
				self:Notify({ Title = "JSON Imported", Message = "Applied " .. tostring(info) .. " settings.", Type = "success" })
			else
				self:Notify({ Title = "Import Error", Message = tostring(info), Type = "danger" })
			end
		end,
	})

	setupSec:AddButton({
		Text     = "Copy JSON",
		Variant  = "secondary",
		Callback = function()
			local payload = self:ExportConfig()
			jsonInput:Set(payload)
			local clip = (typeof(setclipboard) == "function" and setclipboard)
				or (typeof(toclipboard) == "function" and toclipboard)
				or (typeof(setrbxclipboard) == "function" and setrbxclipboard)
			if clip and pcall(clip, payload) then
				self:Notify({ Title = "Copied", Message = "Config JSON copied to clipboard.", Type = "accent" })
			else
				self:Notify({ Title = "Exported", Message = "JSON populated in Import field.", Type = "accent" })
			end
		end,
	})

	-- Seed initial default profile once all widgets exist
	task.defer(function()
		if not self._destroyed then refreshList("default"); showStatus() end
	end)
end

--============================================================================--
--  v3.3 Window API: flags, configs, tooltips, dialogs, watermark, mobile
--============================================================================--

function WindowMT:GetFlag(name)
	local entry = self.Flags[name]
	if not entry then return nil end
	return entry.widget:Get()
end

function WindowMT:SetFlag(name, value)
	local entry = self.Flags[name]
	if entry and entry.widget.Set then
		entry.widget:Set(value)
		return true
	end
	return false
end

function WindowMT:SaveConfig(name)
	local ok, clean, persisted = self.ConfigFS:Save(name or "default", self:ExportConfig())
	if ok and self._markSaved then self._markSaved(clean,persisted) end
	return ok, clean
end

function WindowMT:LoadConfig(name)
	local data = self.ConfigFS:Load(name or "default")
	if not data then return false, "Profile not found" end
	local ok, result = self:ImportConfig(data)
	if ok and self._markSaved then self._markSaved(self.ConfigFS:CleanName(name or "default"), self.ConfigFS:OnDisk(name or "default")) end
	return ok,result
end

function WindowMT:ListConfigs()
	return self.ConfigFS:List()
end

-- Swap every text object using one font family to another, keeping weight/style
function WindowMT:_swapFontFamily(oldFamily, newFamily)
	if not (self._gui and oldFamily and newFamily) or oldFamily == newFamily then return end
	for _, d in ipairs(self._gui:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
			local ok, ff = pcall(function() return d.FontFace end)
			if ok and ff and ff.Family == oldFamily then
				d.FontFace = Font.new(newFamily, ff.Weight, ff.Style)
			end
		end
	end
end

local function familyOf(f)
	if typeof(f) == "Font" then return f.Family end
	return resolveFontFamily(f)
end

function WindowMT:SetFont(spec)
	local family = resolveFontFamily(spec)
	if not family then return false end
	local T = self.Theme
	local old = familyOf(T.FontRegular)
	T.FontRegular  = Font.new(family, Enum.FontWeight.Regular)
	T.FontMedium   = Font.new(family, Enum.FontWeight.Medium)
	T.FontSemiBold = Font.new(family, Enum.FontWeight.Bold)
	self:_swapFontFamily(old, family)
	return true
end

function WindowMT:SetMonoFont(spec)
	local family = resolveFontFamily(spec)
	if not family then return false end
	local T = self.Theme
	local old = familyOf(T.FontMono)
	T.FontMono = Font.new(family, Enum.FontWeight.Regular)
	self:_swapFontFamily(old, family)
	return true
end

function WindowMT:SelectTab(nameOrIndex)
	for i, tab in ipairs(self._tabs) do
		if tab.Name == nameOrIndex or i == nameOrIndex then
			tab.Select()
			return true
		end
	end
	return false
end

-- One accent pill that glides to the active tab (stretching while it moves)
function WindowMT:_ensureNavIndicator()
	if self._navIndicator or not self._sidebar then return end
	local T = self.Theme
	local pill = create("Frame", {
		Name = "NavIndicator",
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(3, 18),
		BackgroundColor3 = T.Accent,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 7,
	}, self._sidebar)
	addPill(pill)
	self:_onAccent(function(c) pill.BackgroundColor3 = c end)
	self._navIndicator = pill
	local y, ready = 0, false
	self._animators[#self._animators + 1] = function(_, realDt)
		if not pill.Parent then return true end
		local tab = self._activeTab
		local row = tab and tab._row
		if not (row and row.Parent) then pill.Visible = false; return false end
		local sc = math.max(self.Scale, 0.01)
		local base = self._sidebar.AbsolutePosition
		local target = (row.AbsolutePosition.Y - base.Y + row.AbsoluteSize.Y * 0.5) / sc
		local x = (row.AbsolutePosition.X - base.X) / sc + 8
		local rdt = realDt or 1 / 60
		if not ready then y = target; ready = true end
		local prev = y
		y = self:_motion() and lerp(y, target, 1 - math.exp(-rdt * 16)) or target
		local speed = self:_motion() and math.abs(y - prev) / math.max(rdt, 1e-3) or 0
		local nav = self._navList
		local center = base.Y + y * sc
		pill.Visible = center >= nav.AbsolutePosition.Y + 9 * sc
			and center <= nav.AbsolutePosition.Y + nav.AbsoluteSize.Y - 9 * sc
		pill.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
		pill.Size = UDim2.fromOffset(3, 18 + math.floor(math.clamp(speed * 0.02, 0, 14) + 0.5))
		return false
	end
end

-- On-screen list of keybinds that have a Mode, lighting up while active
function WindowMT:SetKeybindList(enabled)
	if enabled == false then
		if self._keybindList then
			self._keybindList.enabled = false
			self._keybindList.frame.Visible = false
		end
		return
	end
	if self._keybindList then
		self._keybindList.enabled = true
		return
	end
	local T = self.Theme
	local frame = create("Frame", {
		Name = "KeybindList",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(200, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = T.Card,
		Visible = false, -- shown by the animator once there is something to list
		ZIndex = 64,
	}, self._gui)
	addCorner(frame, 10)
	local stroke = addStroke(frame, T.BorderDefault, 1)
	local material = self:_floatingGlass(frame, stroke)
	addPadding(frame, 12, 12, 12, 12)
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, frame)

	local header = create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 0, ZIndex = 65 }, frame)
	local icon = buildIcon(header, "keyboard", 14, T.Accent, 66)
	icon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	icon.Frame.Position = UDim2.fromScale(0, 0.5)
	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Text = "Keybinds",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontSemiBold,
		TextSize = 12,
		TextColor3 = T.TextPrimary,
		ZIndex = 66,
	}, header)
	self:_onAccent(function(c) icon:SetColor(c) end)

	local list = { frame = frame, rows = {}, enabled = true }
	self._keybindList = list
	self:_editableWidget(frame)
	local function addRow(kb, order)
		local row = create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = order, ZIndex = 65 }, frame)
		local name = create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -70, 1, 0),
			Text = tostring(kb.Name),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Font = T.FontMedium,
			TextSize = 12,
			TextColor3 = T.TextMuted,
			ZIndex = 66,
		}, row)
		local key = create("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, 70, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
			Font = T.FontMono,
			TextSize = 11,
			TextColor3 = T.TextMuted,
			ZIndex = 66,
		}, row)
		list.rows[kb] = { row = row, name = name, key = key, t = kb.State and 1 or 0 }
	end

	self._animators[#self._animators + 1] = function(_, realDt)
		if not frame.Parent then return true end
		local rdt = realDt or 1 / 60
		for i, kb in ipairs(self._keybinds) do
			if not list.rows[kb] then addRow(kb, i) end
		end
		-- Nothing to list means no panel at all
		frame.Visible = list.enabled and #self._keybinds > 0
		for kb, r in pairs(list.rows) do
			if kb._destroyed then r.row:Destroy(); list.rows[kb] = nil; continue end
			r.t = lerp(r.t, kb.State and 1 or 0, 1 - math.exp(-rdt * 14))
			r.key.Text = string.format("[%s] %s", formatKeyName(kb.Value), string.lower(tostring(kb.Mode)))
			r.name.TextColor3 = T.TextMuted:Lerp(T.TextPrimary, r.t)
			r.key.TextColor3 = T.TextMuted:Lerp(T.Accent, r.t)
		end
		material(1)
		return false
	end
end

-- Tooltips: one shared label per window, shown after a short hover delay
-- Popups live above the shell. Dismiss them when their owner scrolls away.
local function anchorVisible(anchor, gui)
	if not anchor or not anchor.Parent then return false end
	local p, size = anchor.AbsolutePosition, anchor.AbsoluteSize
	local left, top = p.X, p.Y
	local right, bottom = left + size.X, top + size.Y
	local node = anchor
	while node do
		if node ~= gui and (not node:IsA("GuiObject") or not node.Visible) then return false end
		if node == gui or node.ClipsDescendants then
			local origin, bounds = node.AbsolutePosition, node.AbsoluteSize
			left, top = math.max(left, origin.X), math.max(top, origin.Y)
			right, bottom = math.min(right, origin.X + bounds.X), math.min(bottom, origin.Y + bounds.Y)
			if left >= right or top >= bottom then return false end
		end
		if node == gui then return true end
		node = node.Parent
	end
	return false
end

function WindowMT:_ensureTooltip()
	if self._tip then return self._tip end
	local T = self.Theme
	local frame = create("Frame", {
		Name = "Tooltip",
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = T.Elevated,
		BackgroundTransparency = 1,
		ZIndex = 95,
		Visible = false,
	}, self._gui)
	addCorner(frame, 6)
	addPadding(frame, spacing.gap, spacing.field, spacing.gap, spacing.field)
	local stroke = addStroke(frame, T.BorderDefault, 1, 1)
	create("UISizeConstraint", { MaxSize = Vector2.new(240, 200) }, frame)
	local tipScale = create("UIScale", { Scale = 1 }, frame)
	local material = self:_floatingGlass(frame, stroke)
	local label = create("TextLabel", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		Text = "",
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontRegular,
		TextSize = 12,
		TextColor3 = T.TextPrimary,
		TextTransparency = 1,
		ZIndex = 96,
	}, frame)
	create("UISizeConstraint", { MaxSize = Vector2.new(240 - 2 * spacing.field, 200 - 2 * spacing.gap) }, label)

	local tip = { frame = frame, label = label, stroke = stroke, owner = nil, hoverTime = 0, shownT = 0 }
	self._tip = tip
	self._animators[#self._animators + 1] = function(_, realDt)
		local rdt = realDt or 1 / 60
		if self.Visible and anchorVisible(tip.owner, self._gui) then
			tip.hoverTime += rdt
		else
			tip.owner = nil
			tip.hoverTime = 0
		end
		local want = (tip.owner ~= nil and tip.hoverTime > 0.45) and 1 or 0
		tip.shownT = self:_motion() and math.clamp(tip.shownT + (want == 1 and rdt / 0.12 or -rdt / 0.1), 0, 1) or want
		frame.Visible = tip.shownT > 0.01
		if frame.Visible then
			local vp = self._gui.AbsoluteSize
			tipScale.Scale = math.clamp(math.min((vp.X - 16) / 240, (vp.Y - 16) / 200), 0.05, 1)
			local mp = UserInputService:GetMouseLocation() - GuiService:GetGuiInset() - self._gui.AbsolutePosition
			local x = math.clamp(mp.X + 14, 8, math.max(8, vp.X - frame.AbsoluteSize.X - 8))
			local y = mp.Y + 20 + math.floor((1 - easeOutCubic(tip.shownT)) * 4)
			if y + frame.AbsoluteSize.Y > vp.Y - 8 then y = mp.Y - frame.AbsoluteSize.Y - 12 end
			frame.Position = UDim2.fromOffset(x, math.clamp(y, 8, math.max(8, vp.Y - frame.AbsoluteSize.Y - 8)))
			local a = easeOutCubic(tip.shownT)
			material(a)
			stroke.Transparency = 1 - a
			label.TextTransparency = 1 - a
		end
		return false
	end
	return tip
end

-- Small info-circle icon right after a label's text; hovering it shows the tooltip
function WindowMT:_attachInfoIcon(label, text)
	if not label or not text or text == "" then return end
	local T = self.Theme
	local icon = buildIcon(label, "info-circle", 13, T.TextMuted, (label.ZIndex or 6) + 1)
	icon.Frame.Name = "InfoIcon"
	icon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	local function place()
		local ok, size = pcall(function()
			return TextService:GetTextSize(label.Text, label.TextSize, measureFont(T.FontMedium), Vector2.new(1000, 200))
		end)
		local w = ok and size.X or #tostring(label.Text) * 7
		local available = label.AbsoluteSize.X / math.max(self.Scale, 0.01)
		icon.Frame.Visible = w + 20 <= available and (type(text) ~= "function" or text() ~= "")
		icon.Frame.Position = UDim2.new(0, math.ceil(w) + 6, 0.5, 0)
	end
	place()
	label:GetPropertyChangedSignal("Text"):Connect(place)
	label:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	label:GetPropertyChangedSignal("FontFace"):Connect(place)
	self:_attachTooltip(label, text)
	icon.Frame.MouseEnter:Connect(function() icon:SetColor(T.TextSecondary) end)
	icon.Frame.MouseLeave:Connect(function() icon:SetColor(T.TextMuted) end)
	self:_attachTooltip(icon.Frame, text)
	icon.refresh = place
	return icon
end

function WindowMT:_attachTooltip(guiObject, text)
	if not guiObject or not text or text == "" then return end
	local tip = self:_ensureTooltip()
	guiObject.MouseEnter:Connect(function()
		local value = type(text) == "function" and text() or text
		if type(value) == "function" or value == "" then return end
		tip.owner = guiObject
		tip.hoverTime = 0
		tip.label.Text = tostring(value)
	end)
	guiObject.MouseLeave:Connect(function()
		if tip.owner == guiObject then tip.owner = nil end
	end)
end

-- Modal dialog: dimmed backdrop, card scales in with a soft overshoot
function WindowMT:Dialog(opts)
	opts = opts or {}
	self:_closeMenu()
	local T = self.Theme
	local W = 360
	local title = tostring(opts.Title or "Are you sure?")
	local content = tostring(opts.Content or opts.Message or "")
	local buttons = opts.Buttons or { { Text = "OK", Variant = "primary" } }
	local dismissible = opts.Dismissible ~= false

	local contentH = 0
	if content ~= "" then
		local ok, size = pcall(function()
			return TextService:GetTextSize(content, 13, measureFont(T.FontRegular), Vector2.new(W - 40, 1000))
		end)
		contentH = math.ceil(ok and size.Y or 18) + 2
	end
	local H = 20 + 20 + (contentH > 0 and (8 + contentH) or 0) + 20 + 30 + 20

	local backdrop = create("TextButton", {
		Name = "DialogBackdrop",
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 85,
	}, self._gui)

	local card = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H),
		BackgroundColor3 = T.Card,
		BackgroundTransparency = 1,
		ZIndex = 86,
	}, backdrop)
	addCorner(card, 12)
	local stroke = addStroke(card, T.BorderDefault, 1, 1)
	local scale = create("UIScale", { Scale = 0.94 }, card)
	local material = self:_floatingGlass(card, stroke)

	local fades = {} -- { inst, prop, base }
	local function fade(inst, prop, base) fades[#fades + 1] = { inst, prop, base } end

	local hair = create("Frame", {
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -40, 0, 2),
		BackgroundColor3 = T.Accent,
		BackgroundTransparency = 1,
		ZIndex = 87,
	}, card)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, hair)
	fade(hair, "BackgroundTransparency", 0)

	local titleLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 20),
		Size = UDim2.new(1, -40, 0, 20),
		Text = title,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontSemiBold,
		TextSize = 15,
		TextColor3 = T.TextPrimary,
		TextTransparency = 1,
		ZIndex = 87,
	}, card)
	fade(titleLbl, "TextTransparency", 0)

	if contentH > 0 then
		local body = create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(20, 48),
			Size = UDim2.new(1, -40, 0, contentH),
			Text = content,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Font = T.FontRegular,
			TextSize = 13,
			TextColor3 = T.TextSecondary,
			TextTransparency = 1,
			ZIndex = 87,
		}, card)
		fade(body, "TextTransparency", 0)
	end

	local state = { t = 0, closing = false, result = nil }
	local dlg = {}
	local win = self

	-- Buttons, laid out right-to-left
	local x = W - 20
	for i = #buttons, 1, -1 do
		local spec = buttons[i]
		local text = tostring(spec.Text or "OK")
		local okW, tw = pcall(function() return TextService:GetTextSize(text, 13, measureFont(T.FontSemiBold), Vector2.new(400, 40)).X end)
		local bw = math.max(84, math.ceil((okW and tw or #text * 7)) + 28)
		x -= bw
		local variant = spec.Variant or (i == #buttons and "primary" or "secondary")
		local a = T.Accent
		local lum = 0.2126 * a.R + 0.7152 * a.G + 0.0722 * a.B
		local bg = (variant == "primary" and a) or (variant == "danger" and T.Danger) or T.Elevated
		local fg = (variant == "primary" and ((lum > 0.5) and T.Shell or T.TextPrimary)) or T.TextPrimary
		local b = create("TextButton", {
			AutoButtonColor = false,
			Position = UDim2.fromOffset(x, H - 20 - 30),
			Size = UDim2.fromOffset(bw, 30),
			BackgroundColor3 = bg,
			BackgroundTransparency = 1,
			Text = text,
			Font = T.FontSemiBold,
			TextSize = 13,
			TextColor3 = fg,
			TextTransparency = 1,
			ZIndex = 88,
		}, card)
		addCorner(b, 8)
		local bs = addStroke(b, variant == "secondary" and T.BorderDefault or bg, 1, 1)
		fade(b, "BackgroundTransparency", 0)
		fade(b, "TextTransparency", 0)
		fade(bs, "Transparency", 0)
		b.MouseEnter:Connect(function() b.BackgroundColor3 = bg:Lerp(Color3.new(1, 1, 1), 0.12) end)
		b.MouseLeave:Connect(function() b.BackgroundColor3 = bg end)
		b.MouseButton1Click:Connect(function()
			if state.closing then return end
			state.result = text
			if spec.Callback then task.spawn(spec.Callback) end
			dlg.Close()
		end)
		x -= 8
	end

	function dlg.Close()
		state.closing = true
	end
	backdrop.MouseButton1Click:Connect(function()
		if dismissible and not state.closing then dlg.Close() end
	end)

	self._animators[#self._animators + 1] = function(_, realDt)
		if not backdrop.Parent then return true end
		local rdt = realDt or 1 / 60
		if not win:_motion() then
			state.t = state.closing and 0 or 1
		elseif state.closing then
			state.t = math.max(0, state.t - rdt / 0.16)
		else
			state.t = math.min(1, state.t + rdt / 0.26)
		end
		local a = state.closing and easeOutCubic(state.t) or math.clamp(state.t * 1.4, 0, 1)
		backdrop.BackgroundTransparency = lerp(1, 0.45, a)
		material(a)
		stroke.Transparency = 1 - a
		local vp = win._gui.AbsoluteSize
		local fit = math.clamp(math.min((vp.X - 16) / W, (vp.Y - 16) / H), 0.05, 1)
		scale.Scale = fit * (state.closing and lerp(0.96, 1, easeOutCubic(state.t)) or lerp(0.94, 1, easeOutBack(state.t, 1.4)))
		for _, f in ipairs(fades) do f[1][f[2]] = 1 - (1 - f[3]) * a end
		if state.closing and state.t <= 0 then
			backdrop:Destroy()
			if opts.OnClose then task.spawn(opts.OnClose, state.result) end
			return true
		end
		return false
	end

	return dlg
end

-- Watermark: title · fps · clock, top-right of the screen
function WindowMT:SetWatermark(textOrEnabled)
	if textOrEnabled == false then
		if self._watermark then
			self._watermark.enabled = false
			self._watermark.frame.Visible = false
		end
		return
	end
	local T = self.Theme
	local label = (type(textOrEnabled) == "string") and textOrEnabled or self.Title
	if not self._watermark then
		local frame = create("Frame", {
			Name = "Watermark",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 16),
			Size = UDim2.fromOffset(0, 36),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = T.Card,
			Visible = self._loadingDone == true, -- appears once the splash has finished
			ZIndex = 65,
		}, self._gui)
		addCorner(frame, 8)
		addPadding(frame, 0, 12, 0, 12)
		local stroke = addStroke(frame, T.BorderDefault, 1)
		local material = self:_floatingGlass(frame, stroke)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame)
		-- The formula needs ~36px of width to stay legible, so it sits directly on the
		-- pill (no tinted tile squeezing it down)
		local tile = create("Frame", {
			Size = UDim2.fromOffset(38, 30),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			ZIndex = 66,
		}, frame)
		local mark = compactLogo(tile, T.Accent, 67, T.Card)
		local text = create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(0, 36),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = label,
			Font = T.FontMono,
			TextSize = 12,
			TextColor3 = T.TextPrimary,
			LayoutOrder = 2,
			ZIndex = 66,
		}, frame)
		local wm = { frame = frame, text = text, label = label, fps = 60, acc = 0, enabled = true }
		self._watermark = wm
		self:_editableWidget(frame)
		self:_onAccent(function(c) mark:SetColor(c) end)
		self._animators[#self._animators + 1] = function(_, realDt)
			if not frame.Parent then return true end
			frame.Visible = wm.enabled
			local rdt = realDt or 1 / 60
			wm.fps = lerp(wm.fps, 1 / math.max(rdt, 1e-3), 0.08)
			wm.acc += rdt
			if wm.acc >= 0.5 then
				wm.acc = 0
				text.Text = string.format("%s  ·  %d fps  ·  %s", wm.label, math.floor(wm.fps + 0.5), os.date("%H:%M"))
			end
			material(1)
			return false
		end
	end
	self._watermark.label = label
	self._watermark.enabled = true
	self._watermark.frame.Visible = self._loadingDone == true
end

-- Floating open/close button for touch devices (tap to toggle, drag to move)
function WindowMT:_buildMobileButton()
	if self._mobileBtn then return end
	local T = self.Theme
	local btn = create("TextButton", {
		Name = "KetamineMobileToggle",
		AutoButtonColor = false,
		Text = "",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(52, 52),
		BackgroundColor3 = T.Card,
		ZIndex = 90,
	}, self._gui)
	addCorner(btn, 14)
	local stroke = addStroke(btn, T.Accent, 1, 0.55)
	local mark = buildKetamineLogo(btn, 40, 31, T.Accent, 1.3, "header", 91, nil, T.Card)
	mark.Container.AnchorPoint = Vector2.new(0.5, 0.5)
	mark.Container.Position = UDim2.fromScale(0.5, 0.5)
	self:_onAccent(function(c) stroke.Color = c; mark:SetColor(c) end)
	self._mobileBtn = btn

	local dragStart, startPos, moved = nil, nil, false
	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragStart, startPos, moved = input.Position, btn.Position, false
		end
	end)
	self._conns[#self._conns + 1] = UserInputService.InputChanged:Connect(function(input)
		if dragStart and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = input.Position - dragStart
			if math.abs(d.X) + math.abs(d.Y) > 6 then moved = true end
			if moved then
				btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end
	end)
	self._conns[#self._conns + 1] = UserInputService.InputEnded:Connect(function(input)
		if dragStart and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
			if not moved then self:Toggle() end
			dragStart = nil
		end
	end)
end

--============================================================================--
--  Inline color swatches + shared pop-up color picker
--  Toggle:AddColor(opts) / Label:AddColor(opts) put a small swatch on the row;
--  clicking it opens a compact picker that folds back into the swatch.
--============================================================================--

local POPUP_W, POPUP_H = 216, 216

local function insideGui(obj, point)
	local p, s = obj.AbsolutePosition, obj.AbsoluteSize
	return point.X >= p.X and point.X <= p.X + s.X and point.Y >= p.Y and point.Y <= p.Y + s.Y
end

local function positionPopup(card, anchor, gui)
	local vp = gui.AbsoluteSize
	local fit = math.clamp(math.min((vp.X - 16) / POPUP_W, (vp.Y - 16) / POPUP_H), 0.05, 1)
	local w, h = POPUP_W * fit, POPUP_H * fit
	local p = anchor.AbsolutePosition - gui.AbsolutePosition
	local size = anchor.AbsoluteSize
	local x, y = p.X + size.X - w, p.Y + size.Y + 6
	if y + h > vp.Y - 8 then
		if p.Y - h - 6 >= 8 then
			y = p.Y - h - 6
		else
			-- On short screens, prefer either side to covering the swatch.
			y = p.Y + (size.Y - h) / 2
			if p.X - w - 6 >= 8 then
				x = p.X - w - 6
			elseif p.X + size.X + 6 + w <= vp.X - 8 then
				x = p.X + size.X + 6
			end
		end
	end
	card.Position = UDim2.fromOffset(
		math.clamp(x, 8, math.max(8, vp.X - w - 8)),
		math.clamp(y, 8, math.max(8, vp.Y - h - 8))
	)
	return fit
end

function WindowMT:_ensureColorPopup()
	if self._colorPopup then return self._colorPopup end
	local T = self.Theme
	local pop = { open = false, t = 0, target = nil, anchor = nil, h = 0, s = 0, v = 1, fades = {} }
	local function fade(inst, prop, base) pop.fades[#pop.fades + 1] = { inst, prop, base } end

	local card = create("Frame", {
		Name = "ColorPopup",
		Size = UDim2.fromOffset(POPUP_W, POPUP_H),
		BackgroundColor3 = T.Card,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 92,
	}, self._gui)
	addCorner(card, 10)
	local stroke = addStroke(card, T.BorderDefault, 1, 1)
	local scale = create("UIScale", { Scale = 0.95 }, card)
	local material = self:_floatingGlass(card, stroke)
	fade(stroke, "Transparency", 0)

	-- Saturation / value square
	local canvas = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(POPUP_W - 20, 118),
		BackgroundColor3 = Color3.fromHSV(0, 1, 1),
		BackgroundTransparency = 1,
		ZIndex = 93,
	}, card)
	addCorner(canvas, 6)
	fade(canvas, "BackgroundTransparency", 0)
	local whiteWash = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 94,
	}, canvas)
	addCorner(whiteWash, 6)
	create("UIGradient", { Transparency = NumberSequence.new(0, 1) }, whiteWash)
	fade(whiteWash, "BackgroundTransparency", 0)
	local blackWash = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 95,
	}, canvas)
	addCorner(blackWash, 6)
	create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, blackWash)
	fade(blackWash, "BackgroundTransparency", 0)
	local cursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 96,
	}, canvas)
	addPill(cursor)
	local cursorStroke = addStroke(cursor, Color3.new(1, 1, 1), 2, 1)
	fade(cursorStroke, "Transparency", 0)

	-- Hue bar
	local hueBar = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		Position = UDim2.fromOffset(10, 138),
		Size = UDim2.fromOffset(POPUP_W - 20, 10),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		ZIndex = 93,
	}, card)
	addPill(hueBar)
	local stops = {}
	for i = 0, 6 do stops[#stops + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1)) end
	create("UIGradient", { Color = ColorSequence.new(stops) }, hueBar)
	fade(hueBar, "BackgroundTransparency", 0)
	local hueThumb = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		ZIndex = 94,
	}, hueBar)
	addPill(hueThumb)
	local thumbStroke = addStroke(hueThumb, T.Shell, 2, 1)
	fade(hueThumb, "BackgroundTransparency", 0)
	fade(thumbStroke, "Transparency", 0)

	-- Hex input + preview
	local hexBox = create("TextBox", {
		Position = UDim2.fromOffset(10, 158),
		Size = UDim2.fromOffset(POPUP_W - 20 - 32, 24),
		BackgroundColor3 = T.Input,
		BackgroundTransparency = 1,
		Text = "#FFFFFF",
		ClearTextOnFocus = false,
		Font = T.FontMono,
		TextSize = 12,
		TextColor3 = T.TextPrimary,
		TextTransparency = 1,
		ZIndex = 93,
	}, card)
	addCorner(hexBox, 6)
	local hexStroke = addStroke(hexBox, T.BorderDefault, 1, 1)
	fade(hexBox, "BackgroundTransparency", 0)
	fade(hexBox, "TextTransparency", 0)
	fade(hexStroke, "Transparency", 0)
	local preview = create("Frame", {
		Position = UDim2.fromOffset(POPUP_W - 10 - 24, 158),
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		ZIndex = 93,
	}, card)
	addCorner(preview, 6)
	local previewStroke = addStroke(preview, T.BorderDefault, 1, 1)
	fade(preview, "BackgroundTransparency", 0)
	fade(previewStroke, "Transparency", 0)

	-- Preset row: click one to pick it and close
	local presetColors = {
		Color3.fromRGB(255, 255, 255), Color3.fromRGB(94, 234, 212), Color3.fromRGB(96, 165, 250), Color3.fromRGB(167, 139, 250),
		Color3.fromRGB(244, 114, 182), Color3.fromRGB(251, 113, 133), Color3.fromRGB(251, 191, 36), Color3.fromRGB(163, 230, 53),
	}
	local presetW = math.floor((POPUP_W - 20 - 7 * 6) / 8)
	for i, col in ipairs(presetColors) do
		local p = create("TextButton", {
			AutoButtonColor = false,
			Text = "",
			Position = UDim2.fromOffset(10 + (i - 1) * (presetW + 6), 190),
			Size = UDim2.fromOffset(presetW, 16),
			BackgroundColor3 = col,
			BackgroundTransparency = 1,
			ZIndex = 93,
		}, card)
		addCorner(p, 4)
		fade(p, "BackgroundTransparency", 0)
		p.MouseButton1Click:Connect(function()
			if not pop.open then return end
			pop.setColor(col)
			pop.close()
		end)
	end

	local function refresh(push)
		local col = Color3.fromHSV(pop.h, pop.s, pop.v)
		canvas.BackgroundColor3 = Color3.fromHSV(pop.h, 1, 1)
		cursor.Position = pickerPosition(pop.s, pop.v, 8)
		cursorStroke.Color = accentInk(T, col)
		hueThumb.Position = UDim2.fromScale(math.clamp(pop.h, 0.03, 0.97), 0.5)
		preview.BackgroundColor3 = col
		if not hexBox:IsFocused() then hexBox.Text = colorToHex(col) end
		if push and pop.target then pop.target:Set(col) end
	end
	function pop.setColor(col)
		local h, s, v = col:ToHSV()
		if s > 0.001 and v > 0.001 then pop.h = h end
		pop.s, pop.v = s, v
		refresh(true)
	end

	local dragSV, dragHue = false, false
	local function updateSV(pos)
		pop.s = math.clamp((pos.X - canvas.AbsolutePosition.X) / math.max(canvas.AbsoluteSize.X, 1), 0, 1)
		pop.v = 1 - math.clamp((pos.Y - canvas.AbsolutePosition.Y) / math.max(canvas.AbsoluteSize.Y, 1), 0, 1)
		refresh(true)
	end
	local function updateHue(pos)
		pop.h = math.clamp((pos.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 0.999)
		refresh(true)
	end
	local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
	canvas.InputBegan:Connect(function(i) if isPress(i) and pop.open then pop.target._gesture = {}; dragSV = true; updateSV(i.Position) end end)
	hueBar.InputBegan:Connect(function(i) if isPress(i) and pop.open then pop.target._gesture = {}; dragHue = true; updateHue(i.Position) end end)
	self._conns[#self._conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			if dragSV then updateSV(i.Position) elseif dragHue then updateHue(i.Position) end
		end
	end)
	self._conns[#self._conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if isPress(i) then
			if pop.target then pop.target._gesture = nil end
			dragSV, dragHue = false, false
		end
	end)
	hexBox.FocusLost:Connect(function(enter)
		local c = hexToColor(hexBox.Text)
		if c then pop.setColor(c) else refresh(false) end
		if enter and c then pop.close() end
	end)

	-- Close on a click outside the picker (and its swatch) or on Escape
	self._conns[#self._conns + 1] = UserInputService.InputBegan:Connect(function(i)
		if not pop.open then return end
		if i.KeyCode == Enum.KeyCode.Escape then pop.close(); return end
		if isPress(i) then
			local mp = Vector2.new(i.Position.X, i.Position.Y)
			if not insideGui(card, mp) and not (pop.anchor and insideGui(pop.anchor, mp)) then
				pop.close()
			end
		end
	end)

	function pop.close()
		pop.open = false
		if pop.target then pop.target._gesture = nil end
		dragSV, dragHue = false, false
		if hexBox:IsFocused() then hexBox:ReleaseFocus() end
	end

	local win = self
	self._animators[#self._animators + 1] = function(_, realDt)
		if not card.Parent then return true end
		if pop.open and (not win.Visible or not anchorVisible(pop.anchor, win._gui)) then pop.close() end
		local rdt = realDt or 1 / 60
		pop.t = win:_motion() and math.clamp(pop.t + (pop.open and rdt / 0.18 or -rdt / 0.12), 0, 1) or (pop.open and 1 or 0)
		card.Visible = pop.t > 0.01
		if card.Visible then
			local a = pop.open and math.clamp(pop.t * 1.5, 0, 1) or easeOutCubic(pop.t)
			if pop.open then pop.fit = positionPopup(card, pop.anchor, win._gui) end
			scale.Scale = (pop.fit or 1) * lerp(0.95, 1, easeOutCubic(pop.t))
			for _, f in ipairs(pop.fades) do f[1][f[2]] = 1 - (1 - f[3]) * a end
			material(a)
		end
		return false
	end

	pop.card, pop.refresh = card, refresh
	self._colorPopup = pop
	return pop
end

function WindowMT:_openColorPopup(anchor, target)
	local pop = self:_ensureColorPopup()
	local same = pop.open and pop.target == target
	pop.target, pop.anchor = target, anchor
	if same then pop.close(); return end

	local h, s, v = target.Value:ToHSV()
	pop.h, pop.s, pop.v = h, s, v
	pop.refresh(false)
	pop.open = true
end

-- Attach one swatch to a widget row; widgets call this from :AddColor
function WindowMT:_attachSwatch(owner, row, rightInset, opts, onReserve)
	opts = opts or {}
	local T = self.Theme
	if not owner._swatchHolder then
		local holder = create("Frame", {
			Name = "Swatches",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -rightInset, 0.5, 0),
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 8,
		}, row)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, holder)
		owner._swatchHolder = holder
		owner._swatchCount = 0
	end
	owner._swatchCount += 1
	local n = owner._swatchCount
	if onReserve then onReserve(rightInset + n * 26 + 6) end

	local initial = opts.Default
	if type(initial) == "string" then initial = hexToColor(initial) end
	if typeof(initial) ~= "Color3" then initial = T.Accent end

	local sw = create("TextButton", {
		Name = "Swatch" .. n,
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = initial,
		LayoutOrder = n,
		ZIndex = 9,
	}, owner._swatchHolder)
	addCorner(sw, 5)
	local st = addStroke(sw, T.BorderDefault, 1)

	local cb = opts.Callback or function() end
	local swatch = { Value = initial, _root = sw, _searchText = opts.Text or "Swatch" }
	function swatch:Get() return self.Value end
	function swatch:GetHex() return colorToHex(self.Value) end
	function swatch:Set(c)
		if type(c) == "string" then c = hexToColor(c) end
		if typeof(c) ~= "Color3" or c == self.Value then return end
		self.Value = c
		sw.BackgroundColor3 = c
		cb(c, colorToHex(c))
	end

	sw.MouseEnter:Connect(function() st.Color = T.TextSecondary end)
	sw.MouseLeave:Connect(function() st.Color = T.BorderDefault end)
	sw.MouseButton1Click:Connect(function() self:_openColorPopup(sw, swatch) end)
	local win = self
	function swatch:Open()
		local pop = win:_ensureColorPopup()
		if not (pop.open and pop.target == swatch) then win:_openColorPopup(sw, swatch) end
	end
	function swatch:Close()
		local pop = win._colorPopup
		if pop and pop.open and pop.target == swatch then pop.close() end
	end
	self:_registerFlag(opts.Flag, swatch, "color")
	owner._children = owner._children or {}
	table.insert(owner._children, swatch)
	self:_control(swatch, opts, owner._section, "Swatch", {})
	local destroy = swatch.Destroy
	function swatch:Destroy()
		if self._destroyed then return end
		local index = table.find(owner._children,self)
		if index then table.remove(owner._children,index) end
		owner._swatchCount = #owner._children
		if onReserve and not owner._destroyed then onReserve(rightInset + owner._swatchCount * 26 + 6) end
		destroy(self)
	end
	return swatch
end

--============================================================================--
--  v3.3 Widgets: Label, Paragraph, Divider, Progress Bar, Segmented
--============================================================================--

function SectionMT:AddLabel(opts)
	if type(opts) ~= "table" then opts = { Text = opts } end
	local T = self._window.Theme
	local row = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 6,
	}, self._holder)
	local lbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(opts.Text or ""),
		TextWrapped = true,
		RichText = opts.RichText == true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontRegular,
		TextSize = 13,
		TextColor3 = opts.Color or T.TextSecondary,
		ZIndex = 6,
	}, row)
	local obj = { Value = lbl.Text, _root = row, _searchText = lbl.Text }
	local win = self._window
	function obj:AddColor(colorOpts)
		return win:_attachSwatch(obj, row, 0, colorOpts, function(reserve)
			-- make room for the swatches, match a toggle row's height, and read as a setting name
			lbl.Size = UDim2.new(1, -reserve, 0, 20)
			lbl.TextYAlignment = Enum.TextYAlignment.Center
			if not opts.Color then lbl.TextColor3 = T.TextPrimary end
			setFont(lbl, T.FontMedium)
		end)
	end
	function obj:Get() return self.Value end
	function obj:Set(text)
		self.Value = tostring(text or "")
		lbl.Text = self.Value
		self._searchText = self.Value
	end
	self._widgets[#self._widgets + 1] = obj
	return obj
end

function SectionMT:AddParagraph(opts)
	opts = opts or {}
	local T = self._window.Theme
	local wrap = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 6,
	}, self._holder)
	create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, wrap)
	local titleLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 17),
		Text = tostring(opts.Title or ""),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontSemiBold,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		LayoutOrder = 1,
		ZIndex = 6,
	}, wrap)
	local bodyLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(opts.Content or ""),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = T.FontRegular,
		TextSize = 12,
		TextColor3 = T.TextSecondary,
		LayoutOrder = 2,
		ZIndex = 6,
	}, wrap)
	local obj = { _root = wrap, _searchText = titleLbl.Text .. " " .. bodyLbl.Text }
	function obj:Set(title, content)
		if title ~= nil then titleLbl.Text = tostring(title) end
		if content ~= nil then bodyLbl.Text = tostring(content) end
		self._searchText = titleLbl.Text .. " " .. bodyLbl.Text
	end
	function obj:Get() return titleLbl.Text, bodyLbl.Text end
	self._widgets[#self._widgets + 1] = obj
	return obj
end

function SectionMT:AddDivider(text)
	local T = self._window.Theme
	local row = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, text and 16 or 6),
		ZIndex = 6,
	}, self._holder)
	if text and text ~= "" then
		local caption = tostring(text)
		local ok, size = pcall(function() return TextService:GetTextSize(caption, 11, measureFont(T.FontSemiBold), Vector2.new(400, 20)) end)
		local tw = ok and size.X or #caption * 6
		local gap = math.ceil(tw / 2) + 10
		create("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(tw + 4, 16),
			Text = caption,
			Font = T.FontSemiBold,
			TextSize = 11,
			TextColor3 = T.TextMuted,
			ZIndex = 6,
		}, row)
		for _, side in ipairs({ 0, 1 }) do
			create("Frame", {
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(side, 0.5),
				Position = UDim2.new(side, 0, 0.5, 0),
				Size = UDim2.new(0.5, -gap, 0, 1),
				BackgroundColor3 = T.BorderSubtle,
				ZIndex = 6,
			}, row)
		end
	else
		create("Frame", {
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = T.BorderSubtle,
			ZIndex = 6,
		}, row)
	end
	local obj = { _root = row, _searchText = tostring(text or "") }
	self._widgets[#self._widgets + 1] = obj
	return obj
end

function SectionMT:AddProgressBar(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local minV, maxV = tonumber(opts.Min) or 0, tonumber(opts.Max) or 100
	if maxV <= minV then maxV = minV + 1 end
	local suffix = opts.Suffix or "%"

	local wrap = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 34),
		ZIndex = 6,
	}, self._holder)
	local textLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -70, 0, 17),
		Text = tostring(opts.Text or "Progress"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontMedium,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, wrap)
	local valLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(0, 17),
		AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = T.FontMono,
		TextSize = 12,
		TextColor3 = T.TextSecondary,
		ZIndex = 6,
	}, wrap)
	reserveValueWidth(win, textLbl, valLbl)
	local track = create("Frame", {
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = T.Elevated,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 6,
	}, wrap)
	addPill(track)
	win:_registerGlassSurface(track, "Elevated")
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = opts.Color or T.Accent,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, track)
	addPill(fill)
	-- Moving sheen across the fill
	local sheen = create("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0),
			NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(0.55, 0), NumberSequenceKeypoint.new(1, 0),
		}),
	}, fill)
	if not opts.Color then win:_onAccent(function(c) fill.BackgroundColor3 = c end) end

	local obj = { Value = math.clamp(tonumber(opts.Default) or minV, minV, maxV), _root = wrap, _searchText = textLbl.Text }
	local shown = (obj.Value - minV) / (maxV - minV)
	local shineT = 0
	local function refresh()
		local pct = (obj.Value - minV) / (maxV - minV)
		if suffix == "%" and minV == 0 and maxV == 100 then
			valLbl.Text = string.format("%d%%", math.floor(obj.Value + 0.5))
		elseif suffix == "%" then
			valLbl.Text = string.format("%d%%", math.floor(pct * 100 + 0.5))
		else
			valLbl.Text = string.format("%s%s", tostring(math.floor(obj.Value * 100 + 0.5) / 100), suffix)
		end
	end
	refresh()
	function obj:Get() return self.Value end
	function obj:Set(v)
		self.Value = math.clamp(tonumber(v) or minV, minV, maxV)
		refresh()
	end
	function obj:SetText(t) textLbl.Text = tostring(t); self._searchText = textLbl.Text end

	win._animators[#win._animators + 1] = function(dt, realDt)
		if not wrap.Parent then return true end
		local target = (obj.Value - minV) / (maxV - minV)
		shown = damp(shown, target, dt, 10)
		fill.Size = UDim2.fromScale(math.clamp(shown, 0, 1), 1)
		sheen.Enabled = win:_motion()
		shineT = (shineT + (realDt or 1 / 60) * 0.6) % 1.6
		sheen.Offset = Vector2.new(shineT - 0.8, 0)
		return false
	end
	self._widgets[#self._widgets + 1] = obj
	return obj
end

function SectionMT:AddSegmented(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local options = opts.Options or { "One", "Two" }
	local cb = opts.Callback or function() end
	local hasLabel = opts.Text ~= nil and opts.Text ~= ""

	local wrap = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, hasLabel and 52 or 32),
		ZIndex = 6,
	}, self._holder)
	if hasLabel then
		create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 16),
			Text = tostring(opts.Text),
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = T.FontMedium,
			TextSize = 12,
			TextColor3 = T.TextSecondary,
			ZIndex = 6,
		}, wrap)
	end
	local track = create("Frame", {
		Position = UDim2.fromOffset(0, hasLabel and 20 or 0),
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = T.Input,
		ZIndex = 6,
	}, wrap)
	addCorner(track, 8)
	win:_registerGlassSurface(track, "Input")
	addStroke(track, T.BorderDefault, 1)
	local indicator = create("Frame", {
		Position = UDim2.new(0, 3, 0, 3),
		Size = UDim2.new(1 / #options, -6, 1, -6),
		BackgroundColor3 = T.Elevated,
		ZIndex = 7,
	}, track)
	addCorner(indicator, 6)
	win:_registerGlassSurface(indicator, "Elevated")
	local indStroke = addStroke(indicator, T.Accent, 1, 0.55)
	win:_onAccent(function(c) indStroke.Color = c end)

	local obj = { Value = nil, Options = options, _root = wrap, _searchText = tostring(opts.Text or "") .. " " .. table.concat(options, " ") }
	local idx = math.max(1, table.find(options, opts.Default) or 1)
	obj.Value = options[idx]
	local shownIdx = idx
	local labels = {}
	for i, name in ipairs(options) do
		local b = create("TextButton", {
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Position = UDim2.new((i - 1) / #options, 0, 0, 0),
			Size = UDim2.new(1 / #options, 0, 1, 0),
			Text = tostring(name),
			Font = T.FontMedium,
			TextSize = 12,
			TextColor3 = T.TextSecondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 8,
		}, track)
		labels[i] = b
		b.MouseButton1Click:Connect(function() obj:Set(name) end)
	end

	function obj:Get() return self.Value end
	function obj:Set(v)
		local i = table.find(options, v)
		if not i then return end
		idx = i
		if self.Value ~= v then
			self.Value = v
			cb(v)
		end
	end

	win._animators[#win._animators + 1] = function(dt)
		if not wrap.Parent then return true end
		shownIdx = damp(shownIdx, idx, dt, 16)
		indicator.Position = UDim2.new((shownIdx - 1) / #options, 3, 0, 3)
		for i, b in ipairs(labels) do
			local k = math.clamp(1 - math.abs(shownIdx - i), 0, 1)
			b.TextColor3 = T.TextSecondary:Lerp(T.TextPrimary, k)
			setFont(b, (i == idx) and T.FontSemiBold or T.FontMedium)
		end
		return false
	end

	win:_registerFlag(opts.Flag, obj, "string")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

-- Find the TextLabel that shows a widget's name (so the info icon can sit after it)
local function findNameLabel(root, text)
	if not text or text == "" then return nil end
	if root:IsA("TextLabel") and root.Text == text then return root end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text == text then return d end
	end
	return nil
end

local function removeValue(list, value)
	local i = table.find(list,value)
	if i then table.remove(list,i) end
end

local function remember(list, color)
	removeValue(list,color)
	table.insert(list,1,color)
	if #list > 12 then table.remove(list) end
end

function WindowMT:_refreshDependencies()
	if self._importing then return end
	for obj, predicate in pairs(self._dependencies) do
		local ok, enabled = pcall(predicate,self)
		if ok then obj:SetDisabled(not enabled) else warn(enabled) end
	end
end

function WindowMT:_change(obj,before,after)
	if before == after or obj._destroyed then return end
	if type(before) == "table" and type(after) == "table" and #before == #after then
		local equal = true
		for i,v in ipairs(before) do if after[i] ~= v then equal = false; break end end
		if equal then return end
	end
	self:_refreshDependencies()
	if self._importing then return end
	if self._profileChanged and obj._flag then self._profileChanged() end
	if self._replaying or self._choosingPalette or not obj._history then return end
	table.clear(self._redo)
	local last = self._undo[#self._undo]
	if last and last.obj == obj and obj._gesture and last.gesture == obj._gesture then
		last.after = after
	else
		if obj.GetHex then remember(self._recent,before) end
		table.insert(self._undo,{obj=obj,before=before,after=after,gesture=obj._gesture})
		if #self._undo > 60 then table.remove(self._undo,1) end
	end
end

function WindowMT:_replay(from,to,field)
	local entry = table.remove(from)
	if not entry then return false end
	self._replaying = true
	local ok, err = pcall(entry.obj.Set,entry.obj,entry[field])
	self._replaying = nil
	entry.gesture = nil
	table.insert(ok and to or from,entry)
	if not ok then warn(err) end
	return ok
end
function WindowMT:Undo() return self:_replay(self._undo,self._redo,"before") end
function WindowMT:Redo() return self:_replay(self._redo,self._undo,"after") end

function WindowMT:_keyConflict(obj,key)
	if key == self.ToggleKey and obj._flag ~= "ui.toggle_key" then return "Toggle menu" end
	for other in pairs(self._bindings) do
		if other ~= obj and (other._shortcutKey or other.Value) == key then return other._name end
	end
end

function WindowMT:_context(obj,point)
	local rows = {}
	local function action(title,callback,color)
		table.insert(rows,{title,callback,color=color})
	end
	if obj._kind ~= "Swatch" then
		action(self._pinned[obj._id] and "Unpin from favorites" or "Pin to favorites",function()
			self._pinned[obj._id] = not self._pinned[obj._id] or nil
			if self._profileChanged then self._profileChanged() end
		end)
	end
	if obj._editable and not obj._disabled then
		action("Reset to default",function() obj:Reset() end)
		if obj.GetHex then
			action("Copy " .. obj:GetHex(),function()
				local clip = setclipboard or toclipboard or setrbxclipboard
				if not clip or not pcall(clip,obj:GetHex()) then self:Notify({Title="Color",Message=obj:GetHex()}) end
			end)
			action("Save swatch",function()
				remember(self._savedColors,obj:Get())
				if self._profileChanged then self._profileChanged() end
			end)
			local function colors(name,list)
				for _, c in ipairs(list) do
					local hex = colorToHex(c)
					table.insert(rows,{name .. "   " .. hex,function() obj:Set(c) end,swatch=c})
				end
			end
			colors("Saved",self._savedColors)
			colors("Recent",self._recent)
		elseif type(obj:Get()) == "boolean" then
			action("Assign shortcut",function()
				self._assigning = obj
				self:Notify({Title=obj._name,Message="Press a key to assign it or Escape to cancel."})
			end)
			if obj._shortcutKey then
				action("Remove " .. formatKeyName(obj._shortcutKey),function()
					obj._shortcutKey = nil
					self._bindings[obj] = nil
					if self._profileChanged then self._profileChanged() end
				end)
			end
		end
	end
	if #rows > 0 then self:_showMenu(rows,point) end
end

-- Bind methods once, including for controls created without a config flag.
function WindowMT:_control(obj,opts,sec,kind,owned)
	local win, root = self,obj._root
	obj._section, obj._kind, obj._history = sec,kind,opts.History ~= false
	obj._name = tostring(opts.Text or opts.Title or obj._searchText or sec.Title)
	obj._id = obj._flag or (sec._tab.Name .. "/" .. sec.Title .. "/" .. obj._name)
	obj._editable = obj.Set and obj.Get and kind ~= "AddLabel" and kind ~= "AddProgressBar" and kind ~= "AddParagraph"
	if kind == "AddKeybind" then win._bindings[obj] = true end
	if obj._editable then
		obj._default = obj:Get()
		if kind ~= "AddColorWheel" and kind ~= "AddColorPicker" then
			local set = obj.Set
			function obj:Set(...)
				if self._destroyed then return end
				local before = self:Get()
				set(self,...)
				win:_change(self,before,self:Get())
			end
		end
	end
	function obj:Reset()
		if self._editable then self:Set(self._default) end
	end
	function obj:SetVisible(visible)
		self._hidden = not visible
		if self._hidden then releaseTextFocus(root) end
		root.Visible = not self._hidden
		if self._hidden and self._cancelListen then self:_cancelListen() end
		if self._hidden and self._close then self._close() end
		if self._hidden and self.Close then self:Close() end
	end
	function obj:SetDisabled(disabled)
		disabled = disabled == true
		if self._disabled == disabled then return end
		self._disabled = disabled
		if disabled then releaseTextFocus(root) end
		root.Interactable = not disabled
		for _, v in ipairs(root:GetDescendants()) do
			if v:IsA("GuiButton") or v:IsA("TextBox") then v.Interactable = not disabled end
		end
		local label = self._title
		if label then label.TextTransparency = disabled and 0.48 or 0 end
		if disabled then
			if self._cancelListen then self:_cancelListen() end
			if self.SetState and kind == "AddKeybind" then self:SetState(false) end
			if self._close then self._close() end
			if self.Close then self:Close() end
			for _, child in ipairs(self._children or {}) do child:Close() end
		end
	end
	function obj:SetTooltip(text)
		self._hint = text
		if not self._hintBound and text and text ~= "" then
			self._hintBound = true
			local hint = function() return self._hint or "" end
			if self._title then self._icon = win:_attachInfoIcon(self._title,hint)
			else win:_attachTooltip(root,hint) end
		end
		if self._icon then self._icon.refresh() end
	end
	function obj:Destroy()
		if self._destroyed then return end
		self._destroyed = true
		if self._cancelListen then self:_cancelListen() end
		if self.Close then self:Close() end
		if self._children then
			for i=#self._children,1,-1 do self._children[i]:Destroy() end
		end
		if win._assigning == self then win._assigning = nil end
		win:_closeMenu()
		win._bindings[self],win._dependencies[self],win._pinned[self._id] = nil,nil,nil
		local entry = win.Flags[self._flag]
		if entry and entry.widget == self then win.Flags[self._flag] = nil end
		for _, list in ipairs({win._undo,win._redo}) do
			for i=#list,1,-1 do if list[i].obj == self then table.remove(list,i) end end
		end
		for key, values in pairs(owned) do
			for _, value in ipairs(values) do
				if key == "_conns" then value:Disconnect() end
				removeValue(win[key],value)
			end
		end
		removeValue(win._keybinds,self)
		removeValue(sec._widgets,self)
		root:Destroy()
	end
	obj._title = findNameLabel(root,opts.Text or opts.Title)
	obj:SetTooltip(opts.Tooltip)
	if opts.Disabled then obj:SetDisabled(true) end
	if opts.Visible == false then obj:SetVisible(false) end
	if type(opts.EnabledWhen) == "function" then
		self._dependencies[obj] = opts.EnabledWhen
		self:_refreshDependencies()
	end
	-- Active children (picker canvases, slider tracks, inputs) can consume the
	-- press before the row receives it. Keep swatches on their own menu.
	local function context(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton2 or obj._disabled or obj._destroyed then return end
		local point = Vector2.new(i.Position.X,i.Position.Y)
		for _, child in ipairs(obj._children or {}) do
			local d = point-child._root.AbsolutePosition
			if d.X>=0 and d.Y>=0 and d.X<=child._root.AbsoluteSize.X and d.Y<=child._root.AbsoluteSize.Y then return end
		end
		if self._contextPress == i then return end
		self._contextPress = i
		task.defer(function() if self._contextPress == i then self._contextPress = nil end end)
		self:_context(obj,point)
	end
	root.InputBegan:Connect(context)
	for _, control in ipairs(root:GetDescendants()) do
		if control:IsA("GuiButton") or control:IsA("TextBox") then control.InputBegan:Connect(context) end
	end
end

-- Constructors register window-wide callbacks. Keep just this control's
-- registrations so destroying one control doesn't disturb its siblings.
for name, fn in pairs(SectionMT) do
	if type(fn) == "function" and name:sub(1,3) == "Add" then
		SectionMT[name] = function(self,opts,...)
			local win, owned = self._window, {}
			for _, key in ipairs({"_animators","_conns","_glassTargets","_accentCallbacks"}) do owned[key] = #win[key] end
			local obj = fn(self,opts,...)
			for key, start in pairs(owned) do
				local values = {}
				for i=start+1,#win[key] do table.insert(values,win[key][i]) end
				owned[key] = values
			end
			if obj and obj._root then win:_control(obj,type(opts)=="table" and opts or {},self,name,owned) end
			return obj
		end
	end
end

return Ketamine
