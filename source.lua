--============================================================================--
--  KETAMINE UI FRAMEWORK v3.8.0 — Roblox Luau
--  Monochrome Obsidian + Liquid Glass Edition
--
--  Features:
--    • Obsidian palette with signature Clinical Mint accent (live customizable)
--    • Toggleable Apple-style Liquid Glass mode (translucent frosted surfaces,
--      diagonal refraction sheen, luminous top-edge rim highlights & blur)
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
	Version = "3.8.0",
	Author  = "Ketamine UI",
}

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

	-- Signature Clinical Mint Accent
	Accent        = Color3.fromRGB(94, 234, 212),  -- #5EEAD4
	AccentDeep    = Color3.fromRGB(56, 178, 160),  -- #38B2A0
	Success       = Color3.fromRGB(74, 222, 128),  -- #4ADE80
	Warning       = Color3.fromRGB(251, 191, 36),  -- #FBBF24
	Danger        = Color3.fromRGB(244, 63, 94),   -- #F43F5E
	DangerText    = Color3.fromRGB(251, 113, 133), -- #FB7185
	DangerBg      = Color3.fromRGB(36, 20, 26),    -- #24141A
	DangerBorder  = Color3.fromRGB(74, 35, 48),    -- #4A2330

	-- Crisp High-DPI Modern Typography (BuilderSans + RobotoMono)
	TextPrimary   = Color3.fromRGB(244, 244, 247), -- #F4F4F7
	TextSecondary = Color3.fromRGB(176, 176, 188), -- #B0B0BC
	TextMuted     = Color3.fromRGB(134, 134, 148), -- #868694 (>= 4.5:1 on Card)

	FontRegular   = Enum.Font.BuilderSans,
	FontMedium    = Enum.Font.BuilderSansMedium,
	FontSemiBold  = Enum.Font.BuilderSansBold,
	FontMono      = Enum.Font.RobotoMono,

	AnimSpeed     = 14,
}

-- Built-in base themes: pass Theme = "Midnight" (or a table of overrides) to CreateWindow
Ketamine.Themes = {
	Obsidian = {},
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

-- Preset palette (Clinical Mint is default #1)
local ACCENT_PRESETS = {
	Color3.fromRGB(94, 234, 212),  -- Clinical Mint (Default)
	Color3.fromRGB(238, 238, 242), -- Monochrome Platinum
	Color3.fromRGB(96, 165, 250),  -- Ice Blue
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

local function easeOutQuint(t)
	t = math.clamp(t, 0, 1)
	return 1 - (1 - t) ^ 5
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

local function addPadding(parent, t, r, b, l)
	return create("UIPadding", {
		PaddingTop    = UDim.new(0, t or 0),
		PaddingRight  = UDim.new(0, r or t or 0),
		PaddingBottom = UDim.new(0, b or t or 0),
		PaddingLeft   = UDim.new(0, l or r or t or 0),
	}, parent)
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
			local ok = pcall(writefile, path, dataStr)
			if ok then return true, clean end
		end
		memStore[clean] = dataStr
		return true, clean
	end

	function fs:Load(name)
		local path, clean = pathFor(name)
		if hasFS then
			local ok, exists = pcall(isfile, path)
			if ok and exists then
				local rok, content = pcall(readfile, path)
				if rok and type(content) == "string" then return content end
			end
		end
		return memStore[clean]
	end

	function fs:Delete(name)
		local path, clean = pathFor(name)
		if hasFS and typeof(delfile) == "function" then
			pcall(function()
				if isfile(path) then delfile(path) end
			end)
		end
		memStore[clean] = nil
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
--  uniform stroke, round caps, aromatic ring as an inner circle, C=O as a
--  true double bond. "splash" detail labels O / NH / Cl; "header" detail
--  marks them as solid atom dots (readable at 36px).
--  Geometry is generated from regular hexagons with unit bond length.
--============================================================================--

local KETAMINE_MOLECULE = {
	Aspect = 1.2899,
	-- {x1, y1, x2, y2, kind} in 0..1 box space; kind: "ring" | "single" | "double"
	Bonds = {
		{ 0.7718, 0.3267, 0.9343, 0.4477, "ring" },
		{ 0.9343, 0.4477, 0.9343, 0.6898, "ring" },
		{ 0.9343, 0.6898, 0.7718, 0.8108, "ring" },
		{ 0.7718, 0.8108, 0.6094, 0.6898, "ring" },
		{ 0.6094, 0.6898, 0.6094, 0.4477, "ring" },
		{ 0.6094, 0.4477, 0.7718, 0.3267, "ring" },
		{ 0.4281, 0.5104, 0.3796, 0.7442, "ring" },
		{ 0.3796, 0.7442, 0.1983, 0.8068, "ring" },
		{ 0.1983, 0.8068, 0.0657, 0.6357, "ring" },
		{ 0.0657, 0.6357, 0.1142, 0.4019, "ring" },
		{ 0.1142, 0.4019, 0.2955, 0.3392, "ring" },
		{ 0.2955, 0.3392, 0.4281, 0.5104, "ring" },
		{ 0.6094, 0.4477, 0.4281, 0.5104, "single" },
		{ 0.7718, 0.3267, 0.7718, 0.0847, "double" },
		{ 0.6094, 0.4477, 0.5608, 0.214, "single" },
		{ 0.5608, 0.214, 0.3796, 0.1513, "single" },
		{ 0.3796, 0.7442, 0.5122, 0.9153, "single" },
	},
	Aromatic = { 0.2469, 0.573 }, -- phenyl ring centre
	-- Kekulé structure: phenyl bonds (indices into Bonds) that carry an inner double-bond line
	Kekule = { 8, 10, 12 },
	Atoms = {
		{ 0.7718, 0.0847, "O" },
		{ 0.5608, 0.214, "NH" },
		{ 0.5122, 0.9153, "Cl" },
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

	local strokes, dots, labels = {}, {}, {} -- strokes are in draw order (used by SetReveal)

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
			-- inner line of an aromatic double bond: both ends pulled toward the ring centre
			local k = 0.26
			extras[#extras + 1] = { x1 + (ringCx - x1) * k, y1 + (ringCy - y1) * k, x2 + (ringCx - x2) * k, y2 + (ringCy - y2) * k }
		end
		if showLabels and nearAtom(x2, y2) then x2, y2 = trimEnd(x1, y1, x2, y2) end
		if showLabels and nearAtom(x1, y1) then x1, y1 = trimEnd(x2, y2, x1, y1) end
		if b[5] == "double" then
			local L = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
			local off = bondLen * 0.11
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
		for i, q in ipairs(points) do cps[i] = Path2DControlPoint.new(UDim2.fromOffset(q[1], q[2])) end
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

	-- Heteroatom labels only on the large splash mark; small marks are pure skeletal lines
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
		for _, d in ipairs(dots) do d.BackgroundTransparency = trTail end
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
			for _, d in ipairs(dots) do d.BackgroundColor3 = c end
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
	local winW = opts.Width or 780
	local winH = opts.Height or 540
	local sideW = 204

	local win = setmetatable({
		Title           = opts.Title or "Ketamine",
		Subtitle        = opts.Subtitle or ("C₁₃H₁₆ClNO · v" .. Ketamine.Version),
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
		_searchQuery    = "",
		_openAlpha      = 0,
		_glassT         = opts.LiquidGlass and 1 or 0,
		_loadingDone    = opts.SkipLoading == true,
		_destroyed      = false,
		_listeningKey   = false,
		_autoLoad       = opts.AutoLoad,
		_userScale      = false,
	}, WindowMT)

	function win:_onAccent(fn)
		self._accentCallbacks[#self._accentCallbacks + 1] = fn
		fn(self.Theme.Accent, self.Theme.AccentDeep)
	end

	function win:_registerGlassSurface(frame, optsGlass)
		-- Adds diagonal specular sheen overlay + luminous top-edge rim stroke support
		local sheen = create("Frame", {
			Name = "LiquidSheen",
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			ZIndex = optsGlass.sheenZ or 2,
		}, frame)
		if optsGlass.radius then addCorner(sheen, optsGlass.radius) end
		create("UIGradient", {
			Rotation = 135,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.00, 0.72),
				NumberSequenceKeypoint.new(0.28, 0.94),
				NumberSequenceKeypoint.new(0.55, 0.99),
				NumberSequenceKeypoint.new(0.82, 0.92),
				NumberSequenceKeypoint.new(1.00, 0.82),
			}),
		}, sheen)

		local rimGrad
		if optsGlass.stroke then
			rimGrad = create("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0.0, 0.0),
					NumberSequenceKeypoint.new(0.35, 0.55),
					NumberSequenceKeypoint.new(1.0, 0.75),
				}),
				Enabled = self.LiquidGlass,
			}, optsGlass.stroke)
		end

		self._glassTargets[#self._glassTargets + 1] = {
			frame       = frame,
			sheen       = sheen,
			stroke      = optsGlass.stroke,
			rimGrad     = rimGrad,
			solidTr     = optsGlass.solidTr or 0,
			glassTr     = optsGlass.glassTr or 0.28,
			sheenTr     = optsGlass.sheenTr or 0.86,
			solidBorder = optsGlass.solidBorder or T.BorderDefault,
			glassBorder = Color3.fromRGB(255, 255, 255),
		}
	end

	function win:SetLiquidGlass(enabled)
		self.LiquidGlass = (enabled == true)
	end

	function win:SetAccent(col)
		self.Theme.Accent = col
		self.Theme.AccentDeep = darkenColor(col, 0.78)
		for _, fn in ipairs(self._accentCallbacks) do
			pcall(fn, self.Theme.Accent, self.Theme.AccentDeep)
		end
	end

	function win:SetScale(s)
		self._userScale = true
		self.Scale = math.clamp(tonumber(s) or 1, 0.5, 1.30)
	end

	function win:SetBackdropOpacity(alpha)
		self.BackdropOpacity = math.clamp(tonumber(alpha) or 1, 0.40, 1.0)
	end

	function win:_registerFlag(flagName, widget, kind)
		if not flagName or flagName == "" then return end
		self.Flags[flagName] = { widget = widget, kind = kind }
	end

	function win:ExportConfig()
		local data = { _version = Ketamine.Version, flags = {} }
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
		for flag, raw in pairs(parsed.flags) do
			local entry = self.Flags[flag]
			if entry and entry.widget and entry.widget.Set then
				if type(raw) == "table" and raw.__type == "Color3" and raw.hex then
					local c = hexToColor(raw.hex)
					if c then entry.widget:Set(c); applied += 1 end
				elseif type(raw) == "table" and raw.__type == "KeyCode" and raw.name then
					local kc = resolveKeyCode(raw.name)
					if kc then entry.widget:Set(kc); applied += 1 end
				else
					if pcall(function() entry.widget:Set(raw) end) then applied += 1 end
				end
			end
		end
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
	addCorner(main, 14)
	local mainStroke = addStroke(main, T.BorderDefault, 1)
	local mainScale = create("UIScale", { Scale = 1.0 }, main)
	win._main = main

	win:_registerGlassSurface(main, {
		radius = 14,
		stroke = mainStroke,
		solidTr = 0,
		glassTr = 0.24,
		sheenTr = 0.84,
		sheenZ = 1,
		solidBorder = T.BorderDefault,
	})

	-- Soft full-width top ambient wash (inset 1px so outer rounded stroke stays razor clean)
	local ambientWash = create("Frame", {
		Name = "AmbientWash",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, 86),
		BackgroundColor3 = T.Accent,
		BackgroundTransparency = 0.95,
		ZIndex = 1,
	}, main)
	addCorner(ambientWash, 13)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.65, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, ambientWash)
	win:_onAccent(function(c) ambientWash.BackgroundColor3 = c end)

	-- Signature accent hairline along the top edge (fades out toward the rounded corners)
	local hairline = create("Frame", {
		Name = "AccentHairline",
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = T.Accent,
		ZIndex = 20,
	}, main)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 1),
			NumberSequenceKeypoint.new(0.50, 0.1),
			NumberSequenceKeypoint.new(1.00, 1),
		}),
	}, hairline)
	win:_onAccent(function(c) hairline.BackgroundColor3 = c end)

	--========================================================================--
	--  Customizable Smooth Mouse-Tracking Ambient Cursor Glow
	--  22 ultra-fine feathered rings -> continuous Gaussian spotlight
	--========================================================================--

	win.CursorGlow = {
		Enabled    = (opts.CursorGlow ~= false),
		SyncAccent = true,
		Color      = opts.CursorGlowColor or T.Accent,
		Size       = opts.CursorGlowSize or 220,
		Intensity  = opts.CursorGlowIntensity or 1.0,
		Speed      = opts.CursorGlowSpeed or 11,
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
		glowRings[i] = { frame = r, t = t, baseAlpha = lerp(0.0055, 0.0115, t * t) }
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
	end
	function win:SetCursorGlowSyncAccent(sync)
		self.CursorGlow.SyncAccent = (sync == true)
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
		if not main.Visible or not win.CursorGlow.Enabled then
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
		local inside = (lx >= -32 and lx <= wLocal + 32 and ly >= -32 and ly <= hLocal + 32)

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
	addCorner(sidebar, 13)
	-- Square off right edge of sidebar cleanly so left corners match main's rounded shell
	local sidebarRightJoin = create("Frame", {
		BorderSizePixel = 0,
		Position = UDim2.new(1, -13, 0, 0),
		Size = UDim2.new(0, 13, 1, 0),
		BackgroundColor3 = T.Sidebar,
		ZIndex = 2,
	}, sidebar)
	win._sidebar = sidebar

	win:_registerGlassSurface(sidebar, {
		radius = 13,
		solidTr = 0,
		glassTr = 0.34,
		sheenTr = 0.90,
		sheenZ = 2,
	})
	win._animators[#win._animators + 1] = function()
		sidebarRightJoin.BackgroundTransparency = sidebar.BackgroundTransparency
		return false
	end

	-- Clean vertical separator on right of sidebar
	create("Frame", {
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = T.BorderSubtle,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, sidebar)

	-- Compact brand header: 40px molecule mark + wordmark + version line
	local brandArea = create("Frame", {
		Name = "BrandHeader",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 76),
		ZIndex = 4,
	}, sidebar)

	-- Accent-tinted logo tile with the skeletal formula
	local emblemCard = create("Frame", {
		Name = "LogoTile",
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = T.Accent,
		BackgroundTransparency = 0.92,
		ZIndex = 4,
	}, brandArea)
	addCorner(emblemCard, 11)
	local emblemStroke = addStroke(emblemCard, T.Accent, 1, 0.68)

	local headerMol = buildKetamineLogo(emblemCard, 40, 31, T.Accent, 1.4, "header", 6, nil, T.Sidebar:Lerp(T.Accent, 0.08))
	headerMol.Container.AnchorPoint = Vector2.new(0.5, 0.5)
	headerMol.Container.Position = UDim2.fromScale(0.5, 0.5)
	win:_onAccent(function(c)
		emblemCard.BackgroundColor3 = c
		emblemStroke.Color = c
		headerMol:SetColor(c)
	end)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(72, 19),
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
		Text = "C₁₃H₁₆ClNO",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontMono,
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

	-- Left-Side Vertical Tab List (hidden scrollbar, 2px padding so tab strokes never clip!)
	local navList = create("ScrollingFrame", {
		Name = "NavList",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(10, 108),
		Size = UDim2.new(1, -20, 1, -168),
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
	}, sidebar)
	addPadding(navList, 2, 2, 2, 2)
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
	--  Right Top Bar (54px high — Breadcrumb, Search & Window Controls)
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
		Position = UDim2.fromOffset(20, 0),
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
		Position = UDim2.new(1, -96, 0.5, 0),
		Size = UDim2.fromOffset(200, 32),
		BackgroundColor3 = T.Input,
		ZIndex = 5,
	}, topBar)
	addCorner(searchFrame, 8)
	local searchStroke = addStroke(searchFrame, T.BorderDefault, 1)

	local searchIcon = buildIcon(searchFrame, "search", 14, T.TextMuted, 6)
	searchIcon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Frame.Position = UDim2.new(0, 11, 0.5, 0)

	local searchInput = create("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(33, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Text = "",
		PlaceholderText = "Search settings",
		PlaceholderColor3 = T.TextMuted,
		TextColor3 = T.TextPrimary,
		Font = T.FontRegular,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 6,
	}, searchFrame)

	local searchFocus, searchFocusT = false, 0
	searchInput.Focused:Connect(function() searchFocus = true end)
	searchInput.FocusLost:Connect(function() searchFocus = false end)
	searchInput:GetPropertyChangedSignal("Text"):Connect(function()
		win._searchQuery = string.lower(searchInput.Text)
		win:_applySearchFilter()
	end)
	win._animators[#win._animators + 1] = function(dt)
		searchFocusT = lerp(searchFocusT, searchFocus and 1 or 0, dt * T.AnimSpeed)
		searchStroke.Color = T.BorderDefault:Lerp(T.Accent, searchFocusT * 0.7)
		searchIcon:SetColor(T.TextMuted:Lerp(T.Accent, searchFocusT))
	end

	-- Window Controls (Minimize & Close)
	local minBtn = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -56, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = T.Elevated,
		ZIndex = 5,
	}, topBar)
	addCorner(minBtn, 7)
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
		Position = UDim2.new(1, -20, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = T.Elevated,
		ZIndex = 5,
	}, topBar)
	addCorner(closeBtn, 7)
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

	-- Smooth Window Dragging (updates _basePos cleanly so open/close glide never fights dragging)
	local dragging, dragStart, startPos = false, nil, nil
	local function bindDrag(handle)
		win._conns[#win._conns + 1] = handle.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = i.Position
				startPos = win._basePos
			end
		end)
	end
	bindDrag(topBar)
	bindDrag(brandArea)

	win._conns[#win._conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragStart
			win._basePos = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			main.Position = win._basePos
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	-- Main Body Container
	local body = create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(sideW, 56),
		Size = UDim2.new(1, -sideW, 1, -56),
		ZIndex = 3,
	}, main)
	win._body = body

	-- Auto-fit small screens (phones, tablets, tiny windows) unless the user picked a scale
	if opts.AutoScale ~= false then
		local function fitToViewport()
			if win._userScale or win._destroyed then return end
			local cam = workspace.CurrentCamera
			if not cam then return end
			local vp = cam.ViewportSize
			if vp.X < 10 or vp.Y < 10 then return end
			local fit = math.min(1, (vp.X - 24) / winW, (vp.Y - 24) / winH)
			win.Scale = math.clamp(fit, 0.5, 1)
		end
		fitToViewport()
		if workspace.CurrentCamera then
			win._conns[#win._conns + 1] = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToViewport)
		end
	end

	-- Faint skeletal-formula watermark bleeding off the bottom-right corner
	local watermark = buildKetamineLogo(body, 300, 232, T.Accent, 1.4, "header", 1, nil, T.Shell)
	watermark.Container.Name = "Watermark"
	watermark.Container.AnchorPoint = Vector2.new(1, 1)
	watermark.Container.Position = UDim2.new(1, 40, 1, 30)
	watermark:SetTransparency(0.95)
	win:_onAccent(function(c) watermark:SetColor(c) end)

	--========================================================================--
	--  Toast Notification Stack
	--========================================================================--

	-- Toasts are positioned manually (no UIListLayout) so the stack can glide
	local toastStack = create("Frame", {
		Name = "Notifications",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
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
		Text = "K E T A M I N E",
		Font = T.FontSemiBold,
		TextSize = 17,
		TextColor3 = T.TextPrimary,
		ZIndex = 62,
	}, splash)

	local splashSub = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 190),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "C₁₃H₁₆ClNO  ·  237.72 g/mol  ·  v" .. Ketamine.Version,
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
		if win._listeningKey or gp then return end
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
			-- Exclude CursorGlow rings (they have their own fade-in)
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
			loadElapsed += dt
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
				if win:LoadConfig(name) then
					win:Notify({ Title = "Config loaded", Message = "Applied profile '" .. tostring(name) .. "'.", Type = "success" })
				end
			end)
		end

		-- 2. Native 2x Retina Fade + Glide Open/Close (ZERO CanvasGroup pixelation, ZERO UIScale reflow!)
		local prevProg = win._openProg
		if win.SmoothMotion then
			if win.Visible then
				win._openProg = math.min(1, win._openProg + dt / 0.22)
			else
				win._openProg = math.max(0, win._openProg - dt / 0.15)
			end
		else
			win._openProg = win.Visible and 1 or 0
		end

		local eased = win.Visible and easeOutQuint(win._openProg) or easeInCubic(win._openProg)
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
			if not fadeSnap and prevProg > 0.005 then
				fadeSnap = captureFadeSnapshot()
			end
			if fadeSnap then applyFadeSnapshot(fadeSnap, 0) end
			main.Visible = false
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

		-- Keep UIScale strictly locked to user scale (never oscillates on open/close)
		if math.abs(mainScale.Scale - win.Scale) > 0.001 then
			mainScale.Scale = win.Scale
		end

		-- 3. Smooth Liquid Glass refraction & surface interpolation (paused mid open/close fade)
		local speed = win.SmoothMotion and T.AnimSpeed or 100
		local targetGlass = win.LiquidGlass and 1 or 0
		win._glassT = lerp(win._glassT, targetGlass, dt * speed)
		local g = win._glassT
		local extraFade = 1 - win.BackdropOpacity
		if not isTransitioning then
			for _, gt in ipairs(win._glassTargets) do
				if gt.frame and gt.frame.Parent then
					local baseTr = lerp(gt.solidTr, gt.glassTr, g)
					gt.frame.BackgroundTransparency = math.clamp(baseTr + extraFade * (1 - baseTr), 0, 0.92)
					gt.sheen.BackgroundTransparency = lerp(1, gt.sheenTr, g)
					if gt.stroke then
						gt.stroke.Color = gt.solidBorder:Lerp(gt.glassBorder, g * 0.62)
						gt.stroke.Transparency = lerp(0, 0.42, g)
					end
					if gt.rimGrad then
						gt.rimGrad.Enabled = (g > 0.05)
					end
				end
			end
		end

		-- 4. Step all widget, ESP preview & toast animators
		local stepDt = win.SmoothMotion and dt or 1
		for i = #win._animators, 1, -1 do
			local ok, remove = pcall(win._animators[i], stepDt, dt)
			if not ok or remove == true then
				table.remove(win._animators, i)
			end
		end

		-- Apply native Retina transparency fade on top after animators during transition
		if isTransitioning and fadeSnap then
			applyFadeSnapshot(fadeSnap, eased)
		end
	end)

	if opts.Watermark then win:SetWatermark(opts.Watermark) end
	local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	if opts.MobileButton == true or (opts.MobileButton ~= false and touchOnly) then
		win:_buildMobileButton()
	end

	if _G then _G._KetamineActiveWindow = win end
	return win
end

function WindowMT:Toggle(state)
	if state == nil then self.Visible = not self.Visible else self.Visible = state end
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

function WindowMT:_applySearchFilter()
	local q = self._searchQuery or ""
	for _, tab in ipairs(self._tabs) do
		for _, sec in ipairs(tab._sections) do
			local anyVisible = false
			for _, w in ipairs(sec._widgets) do
				local match = (q == "") or (string.find(string.lower(w._searchText or ""), q, 1, true) ~= nil)
				if w._root then w._root.Visible = match end
				if match then anyVisible = true end
			end
			if sec._card then
				sec._card.Visible = (q == "") or anyVisible
			end
		end
	end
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
	local glide = 1 - math.exp(-rdt * 14)
	local yCursor = 0
	-- newest toast is last in the list and sits at the bottom of the stack
	for i = #list, 1, -1 do
		local t = list[i]
		if t.phase ~= "out" then
			if not t.hover then t.life += rdt end
			t.enter = math.min(1, t.enter + rdt / TOAST_ENTER)
			if t.life >= t.duration then t.phase = "out" end
		else
			t.exit = math.min(1, t.exit + rdt / TOAST_EXIT)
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
	function toast.apply(alpha)
		local fade = function(base) return 1 - (1 - base) * alpha end
		card.BackgroundTransparency = fade(win.LiquidGlass and 0.18 or 0)
		stroke.Transparency = fade(0)
		stroke.Color = T.BorderDefault:Lerp(T.NavBorder, toast.hoverT)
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
	self._destroyed = true
	for _, c in ipairs(self._conns) do
		pcall(function() c:Disconnect() end)
	end
	self._conns = {}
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

	-- Glowing active vertical accent pill
	local activePill = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(3, 14),
		BackgroundColor3 = T.Accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, rowBtn)
	addPill(activePill)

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

	-- Symmetric 2-column grid (invisible scrollbar, smooth wheel/touch scrolling preserved!)
	local function makeColumn(isRight)
		local col = create("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = isRight and UDim2.new(0.5, 6, 0, 16) or UDim2.new(0, 16, 0, 16),
			Size = UDim2.new(0.5, -22, 1, -32),
			ScrollBarThickness = 0,
			ScrollBarImageTransparency = 1,
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 3,
		}, page)
		addPadding(col, 2, 2, 8, 2)
		create("UIListLayout", {
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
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

	-- Brief veil that lifts as a page enters (fake group fade without CanvasGroup blur)
	local pageVeil = create("Frame", {
		Name = "PageVeil",
		BackgroundColor3 = T.Shell,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 60,
	}, page)

	self._tabs[#self._tabs + 1] = tab

	local function activate(animated)
		if self._activeTab == tab then return end
		self._activeTab = tab
		self._pageTitle.Text = name
		for _, t in ipairs(self._tabs) do
			t._page.Visible = (t == tab)
		end
		tab._enterT = (animated and self.SmoothMotion) and 0 or 1
	end
	tab.Select = function() activate(true) end

	rowBtn.MouseEnter:Connect(function() tab._hover = true end)
	rowBtn.MouseLeave:Connect(function() tab._hover = false end)
	rowBtn.MouseButton1Click:Connect(function() activate(true) end)

	local leftCol, rightCol = tab._cols.left, tab._cols.right
	self._animators[#self._animators + 1] = function(dt, realDt)
		local isAct = (self._activeTab == tab)

		-- Page enter: columns rise into place (right column trails slightly) while the veil lifts
		if tab._enterT < 1 then
			tab._enterT = math.min(1, tab._enterT + (realDt or 1 / 60) / 0.32)
			local e = tab._enterT
			local eL = easeOutCubic(math.clamp(e / 0.8, 0, 1))
			local eR = easeOutCubic(math.clamp((e - 0.18) / 0.82, 0, 1))
			leftCol.Position  = UDim2.new(0, 16, 0, 16 + math.floor((1 - eL) * 14 + 0.5))
			rightCol.Position = UDim2.new(0.5, 6, 0, 16 + math.floor((1 - eR) * 14 + 0.5))
			local veilStart = lerp(0.15, 0.6, self._glassT)
			pageVeil.BackgroundColor3 = T.Shell
			pageVeil.BackgroundTransparency = lerp(veilStart, 1, easeOutCubic(e))
			if e >= 1 then
				leftCol.Position = UDim2.new(0, 16, 0, 16)
				rightCol.Position = UDim2.new(0.5, 6, 0, 16)
				pageVeil.BackgroundTransparency = 1
			end
		end
		tab._hoverT  = lerp(tab._hoverT,  tab._hover and 1 or 0, dt * T.AnimSpeed)
		tab._activeT = lerp(tab._activeT, isAct and 1 or 0,      dt * T.AnimSpeed)

		local bgVis = math.max(tab._activeT, tab._hoverT * 0.45)
		local glassBoost = self._glassT * 0.25
		rowBtn.BackgroundTransparency = math.clamp(1 - bgVis * (1 - glassBoost), 0, 1)
		rowBtn.BackgroundColor3 = T.Hover:Lerp(T.NavActive, tab._activeT)
		rowStroke.Transparency = 1 - tab._activeT * (1 - self._glassT * 0.35)
		rowStroke.Color = T.NavBorder:Lerp(Color3.new(1, 1, 1), self._glassT * 0.45)

		activePill.BackgroundColor3 = T.Accent
		activePill.BackgroundTransparency = 1 - tab._activeT
		activePill.Size = UDim2.fromOffset(3, math.max(2, 16 * tab._activeT))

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
		addCorner(card, 10)
		local cardStroke = addStroke(card, T.BorderSubtle, 1)

		self._window:_registerGlassSurface(card, {
			radius = 10,
			stroke = cardStroke,
			solidTr = 0,
			glassTr = 0.42,
			sheenTr = 0.88,
			sheenZ = 4,
			solidBorder = T.BorderSubtle,
		})

		local header = create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 38),
			ZIndex = 5,
		}, card)

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 0),
			Size = UDim2.new(1, -32, 1, 0),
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
		addPadding(holder, 14, 16, 16, 16)
		create("UIListLayout", {
			Padding = UDim.new(0, 12),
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
				openT = secWin.SmoothMotion and math.clamp(openT + (open and 1 or -1) * rdt / 0.26, 0, 1) or (open and 1 or 0)
				local sc = math.max(secWin.Scale, 0.01)
				local natural = holder.AbsoluteSize.Y / sc
				bodyClip.Size = UDim2.new(1, 0, 0, math.floor(natural * easeInOutCubic(openT) + 0.5))
				chev.Frame.Rotation = lerp(-90, 0, easeInOutCubic(openT))
				if headerLine then headerLine.Visible = openT > 0.02 end
				return false
			end
		end

		local sec = setmetatable({
			Title    = title,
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
		return sec
	end

	return tab
end

--============================================================================--
--  Interactive Component Modules
--============================================================================--

-- 1. Toggle / Checkbox
function SectionMT:AddCheckbox(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local cb = opts.Callback or function() end
	local hasSub = opts.Description ~= nil and opts.Description ~= ""
	local rowH = hasSub and 36 or 22

	local row = create("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, rowH),
		Text = "",
		ZIndex = 6,
	}, self._holder)

	local titleLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, hasSub and 1 or 0),
		Size = UDim2.new(1, -46, 0, hasSub and 16 or rowH),
		Text = opts.Text or "Toggle",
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
			Text = opts.Description,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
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
		anim = lerp(anim, obj.Value and 1 or 0, dt * T.AnimSpeed)
		hovT = lerp(hovT, hov and 1 or 0, dt * T.AnimSpeed)

		track.BackgroundColor3 = T.Elevated:Lerp(T.Hover, hovT * (1 - anim)):Lerp(T.Accent, anim)
		trackStroke.Color = T.BorderDefault:Lerp(T.Accent, anim)
		knob.Position = UDim2.new(0, lerp(3, 17, anim), 0.5, 0)
		knob.BackgroundColor3 = T.TextSecondary:Lerp(T.Shell, anim)
	end

	win:_registerFlag(opts.Flag, obj, "bool")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

SectionMT.AddToggle = SectionMT.AddCheckbox

-- 2. Slider (Integers & Floats)
function SectionMT:AddSlider(opts)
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
	local decimals = math.min(math.max(decimalsOf(step), decimalsOf(minV)), 6)

	local function snap(v)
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

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, -68, 0, 17),
		Text = opts.Text or "Slider",
		TextXAlignment = Enum.TextXAlignment.Left,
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
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = T.FontMono,
		TextSize = 12,
		TextColor3 = T.TextSecondary,
		ZIndex = 7,
	}, wrap)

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

	local thumb = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = T.Accent,
		ZIndex = 8,
	}, fill)
	addPill(thumb)
	addStroke(thumb, T.Card, 3)

	win:_onAccent(function(c, deep)
		fillGrad.Color = ColorSequence.new(deep, c)
		thumb.BackgroundColor3 = c
	end)

	local obj = {
		Value       = snap(opts.Default or minV),
		_root       = wrap,
		_searchText = opts.Text or "Slider",
	}
	local dispPct = (obj.Value - minV) / math.max(maxV - minV, 1e-6)
	local dragging, hov = false, false

	local function refreshLabel()
		valLbl.Text = string.format("%." .. decimals .. "f%s", obj.Value, suffix)
	end
	refreshLabel()

	function obj:Get() return self.Value end
	function obj:Set(v)
		local s = snap(tonumber(v) or minV)
		if s ~= self.Value then
			self.Value = s
			refreshLabel()
			cb(s)
		end
	end

	local function updateAt(mouseX)
		local pct = math.clamp((mouseX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		obj:Set(minV + (maxV - minV) * pct)
	end

	hitArea.MouseEnter:Connect(function() hov = true end)
	hitArea.MouseLeave:Connect(function() hov = false end)
	hitArea.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateAt(i.Position.X)
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			updateAt(i.Position.X)
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	local knobSize = 16
	win._animators[#win._animators + 1] = function(dt)
		local target = (obj.Value - minV) / math.max(maxV - minV, 1e-6)
		dispPct = lerp(dispPct, target, dt * T.AnimSpeed)
		fill.Size = UDim2.fromScale(math.clamp(dispPct, 0, 1), 1)
		knobSize = lerp(knobSize, (dragging and 18) or (hov and 17) or 16, dt * T.AnimSpeed)
		thumb.Size = UDim2.fromOffset(knobSize, knobSize)
	end

	win:_registerFlag(opts.Flag, obj, "number")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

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
		Font = T.FontSemiBold,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 6,
	}, self._holder)
	addCorner(btn, 8)
	local brd = addStroke(btn, T.BorderDefault, 1)

	local hov, hovT, flash = false, 0, 0
	local pressed, pressT = false, 0
	btn.MouseEnter:Connect(function() hov = true end)
	btn.MouseLeave:Connect(function() hov = false; pressed = false end)
	btn.MouseButton1Down:Connect(function() pressed = true end)
	btn.MouseButton1Up:Connect(function() pressed = false end)

	local obj = { _root = btn, _searchText = opts.Text or "Button" }
	function obj:SetText(txt) btn.Text = tostring(txt); self._searchText = btn.Text end
	function obj:Fire() flash = 1; cb() end

	btn.MouseButton1Click:Connect(function() obj:Fire() end)

	win._animators[#win._animators + 1] = function(dt)
		hovT  = lerp(hovT, hov and 1 or 0, dt * T.AnimSpeed)
		flash = lerp(flash, 0, dt * 8)
		pressT = lerp(pressT, pressed and 1 or 0, dt * 22)
		-- Press "squish": the button narrows a few pixels (holder layout centres it)
		btn.Size = UDim2.new(1, -math.floor(pressT * 8 + 0.5), 0, 30)

		if variant == "primary" then
			local a = T.Accent
			local lum = 0.2126 * a.R + 0.7152 * a.G + 0.0722 * a.B
			btn.BackgroundColor3 = a:Lerp(Color3.new(1, 1, 1), hovT * 0.18 + flash * 0.35)
			btn.TextColor3 = (lum > 0.5) and T.Shell or T.TextPrimary
			brd.Color = a
			brd.Transparency = 0
		elseif variant == "danger" then
			btn.BackgroundColor3 = T.Shell:Lerp(T.Danger, 0.12 + hovT * 0.10 + flash * 0.25)
			btn.TextColor3 = T.DangerText:Lerp(T.TextPrimary, flash * 0.6)
			brd.Color = T.Danger
			brd.Transparency = lerp(0.55, 0.12, math.max(hovT, flash))
		else
			btn.BackgroundColor3 = T.Elevated:Lerp(T.Hover, hovT):Lerp(T.Accent, flash * 0.25)
			btn.TextColor3 = T.TextPrimary
			brd.Color = T.BorderDefault:Lerp(T.Accent, math.max(hovT * 0.4, flash))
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
	local brd = addStroke(well, T.BorderDefault, 1)

	local icon = buildIcon(well, "terminal", 13, T.TextMuted, 7)
	icon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	icon.Frame.Position = UDim2.new(0, 10, 0.5, 0)

	local box = create("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(29, 0),
		Size = UDim2.new(1, -37, 1, 0),
		Text = opts.Default or "",
		PlaceholderText = opts.Placeholder or "Type here...",
		PlaceholderColor3 = T.TextMuted,
		TextColor3 = T.TextPrimary,
		Font = T.FontMono,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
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
		focusT = lerp(focusT, focused and 1 or 0, dt * T.AnimSpeed)
		brd.Color = T.BorderDefault:Lerp(T.Accent, focusT * 0.75)
		icon:SetColor(T.TextMuted:Lerp(T.Accent, focusT))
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
	local trigStroke = addStroke(trigger, T.BorderDefault, 1)

	local valLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -34, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = T.FontRegular,
		TextSize = 13,
		TextColor3 = T.TextPrimary,
		ZIndex = 7,
	}, trigger)

	local chev = buildIcon(trigger, "chevron", 13, T.TextMuted, 7)
	chev.Frame.AnchorPoint = Vector2.new(1, 0.5)
	chev.Frame.Position = UDim2.new(1, -10, 0.5, 0)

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

	local function formatSummary()
		if not isMulti then return tostring(obj.Value) end
		local chosen = {}
		for _, opt in ipairs(obj.Options) do
			if obj.Value[opt] then chosen[#chosen + 1] = tostring(opt) end
		end
		return (#chosen > 0) and table.concat(chosen, ", ") or "None"
	end

	local function isSelected(opt)
		return isMulti and (obj.Value[opt] == true) or (obj.Value == opt)
	end

	local function rebuild()
		for _, c in ipairs(listWrap:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		valLbl.Text = formatSummary()

		for _, opt in ipairs(obj.Options) do
			local sel = isSelected(opt)
			local itemBtn = create("TextButton", {
				AutoButtonColor = false,
				Text = "",
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundColor3 = sel and T.Accent or T.Hover,
				BackgroundTransparency = sel and 0.90 or 1,
				ZIndex = 7,
			}, listWrap)
			addCorner(itemBtn, 5)

			local itemLbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -30, 1, 0),
				Text = tostring(opt),
				TextXAlignment = Enum.TextXAlignment.Left,
				Font = sel and T.FontSemiBold or T.FontRegular,
				TextSize = 12,
				TextColor3 = sel and T.Accent or T.TextSecondary,
				ZIndex = 8,
			}, itemBtn)

			if sel then
				local ck = buildIcon(itemBtn, "check", 12, T.Accent, 8)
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
					obj.Value[opt] = not obj.Value[opt]
					rebuild()
					cb(obj:Get())
				else
					obj:Set(opt)
					open = false
				end
			end)
		end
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
		if not isMulti and not table.find(self.Options, self.Value) then
			self.Value = self.Options[1] or ""
		end
		rebuild()
	end

	rebuild()
	win:_onAccent(function() rebuild() end)
	trigger.MouseButton1Click:Connect(function() open = not open end)
	function obj:SetOpen(state) open = state == true end
	function obj:IsOpen() return open end

	win._animators[#win._animators + 1] = function(dt)
		openT = lerp(openT, open and 1 or 0, dt * T.AnimSpeed)
		local count = #obj.Options
		local fullH = (count * 26) + math.max(0, count - 1) * 2 + 8
		listWrap.Size = UDim2.new(1, -4, 0, fullH)
		listClip.Size = UDim2.new(1, 4, 0, (fullH + 3) * openT)
		listClip.Visible = openT > 0.02
		wrap.Size = UDim2.new(1, 0, 0, 52 + (fullH + 7) * openT)
		chev.Frame.Rotation = openT * 180
		chev:SetColor(T.TextMuted:Lerp(T.Accent, openT))
		trigStroke.Color = T.BorderDefault:Lerp(T.Accent, openT * 0.7)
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

	create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -90, 1, 0),
		Text = opts.Text or "Keybind",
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
	win._animators[#win._animators + 1] = function(dt)
		if not chip.Parent then return true end
		chipW = lerp(chipW, chipTarget, dt * 18)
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
				if listening and win._activeKeyListener == obj and chip.Text == "..." then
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
			if win._activeKeyListener == obj then win._activeKeyListener = nil end
			listening = false
			task.defer(function() win._listeningKey = false end)
			chipStroke.Color = T.BorderDefault
			if input.KeyCode ~= Enum.KeyCode.Escape then
				obj:Set(input.KeyCode)
			else
				fitChip(formatKeyName(obj.Value))
			end
		end
	end)

	win:_registerFlag(opts.Flag, obj, "keybind")
	self._widgets[#self._widgets + 1] = obj
	return obj
end

-- 7. Pro Smooth HSV Color Picker
function SectionMT:AddColorWheel(opts)
	opts = opts or {}
	local win, T = self._window, self._window.Theme
	local cb = opts.Callback or function() end
	local initCol = opts.Default
	if type(initCol) == "string" then initCol = hexToColor(initCol) end
	if typeof(initCol) ~= "Color3" then initCol = T.Accent end
	local h0, s0, v0 = initCol:ToHSV()

	local HEADER_H = 26
	local PANEL_H  = 218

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

	create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -104, 1, 0),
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
		Size = UDim2.new(1, 0, 0, 122),
		BackgroundColor3 = Color3.fromHSV(h0, 1, 1),
		ClipsDescendants = true,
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
	addStroke(svCursor, Color3.new(1, 1, 1), 2)

	-- 7-Stop Smooth Full-Spectrum Rainbow Hue Bar
	local hueHit = create("TextButton", {
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 130),
		Size = UDim2.new(1, 0, 0, 18),
		ZIndex = 7,
	}, panel)

	local hueBar = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.new(1, -12, 0, 11),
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
		Position = UDim2.fromOffset(0, 156),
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
		addStroke(cell, T.BorderSubtle, 1)

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 0),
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
			Position = UDim2.fromOffset(20, 0),
			Size = UDim2.new(1, -28, 1, 0),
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
		Position = UDim2.fromOffset(0, 190),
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
		Size = UDim2.fromOffset(132, 18),
		ZIndex = 7,
	}, presetRow)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 7),
	}, dotHolder)

	local obj = { H = h0, S = s0, V = v0, Value = initCol, _root = wrap, _searchText = opts.Text or "Color" }
	local open = (opts.Expanded == true)
	local openT = open and 1 or 0
	local dragSV, dragHue = false, false
	local presetRings = {}

	local function syncVisuals(fire)
		local col = Color3.fromHSV(obj.H, obj.S, obj.V)
		obj.Value = col
		swDot.BackgroundColor3 = col
		hexInput.Text = colorToHex(col)
		svCanvas.BackgroundColor3 = Color3.fromHSV(obj.H, 1, 1)
		svCursor.BackgroundColor3 = col
		svCursor.Position = UDim2.fromScale(math.clamp(obj.S, 0.035, 0.965), math.clamp(1 - obj.V, 0.055, 0.945))
		hueThumb.Position = UDim2.fromScale(obj.H, 0.5)
		rgbLabels[1].Text = tostring(math.floor(col.R * 255 + 0.5))
		rgbLabels[2].Text = tostring(math.floor(col.G * 255 + 0.5))
		rgbLabels[3].Text = tostring(math.floor(col.B * 255 + 0.5))
		local hexNow = colorToHex(col)
		for _, entry in ipairs(presetRings) do
			entry.stroke.Transparency = (entry.hex == hexNow) and 0 or 1
		end
		if fire then cb(col, hexNow) end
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
		local pRing = addStroke(pBtn, Color3.new(1, 1, 1), 2, 1)
		presetRings[#presetRings + 1] = { stroke = pRing, hex = colorToHex(pCol) }
		pBtn.MouseButton1Click:Connect(function() obj:Set(pCol) end)
	end

	syncVisuals(false)

	function obj:Get() return self.Value end
	function obj:GetHex() return colorToHex(self.Value) end
	function obj:Set(col)
		if type(col) == "string" then
			col = hexToColor(col)
			if not col then return end
		end
		if typeof(col) ~= "Color3" then return end
		if col == self.Value then return end
		local h, sat, v = col:ToHSV()
		-- Greys report hue 0; keep the current hue so the slider doesn't jump
		if sat > 0.001 and v > 0.001 then self.H = h end
		self.S, self.V = sat, v
		syncVisuals(true)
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
		if parsed then obj:Set(parsed) else hexInput.Text = colorToHex(obj.Value) end
	end)

	svCanvas.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragSV = true; updateSV(i.Position)
		end
	end)
	hueHit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragHue = true; updateHue(i.Position)
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			if dragSV then updateSV(i.Position) elseif dragHue then updateHue(i.Position) end
		end
	end)
	win._conns[#win._conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragSV, dragHue = false, false
		end
	end)

	win._animators[#win._animators + 1] = function(dt)
		openT = lerp(openT, open and 1 or 0, dt * T.AnimSpeed)
		panelClip.Size = UDim2.new(1, 4, 0, (PANEL_H + 6) * openT)
		panelClip.Visible = openT > 0.02
		wrap.Size = UDim2.new(1, 0, 0, HEADER_H + (PANEL_H + 10) * openT)
		swStroke.Color = T.BorderDefault:Lerp(T.Accent, openT * 0.75)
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
	--  3D LocalPlayer Avatar Loader & Chams Manager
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
		local bbCF, bbSize = cloned:GetBoundingBox()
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

	function obj:Set(key, value)
		state[key] = value
		self:Refresh()
	end

	function obj:SetState(patch)
		for k, v in pairs(patch) do state[k] = v end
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

	local firstAccent = true
	win:_onAccent(function(c)
		local skip = firstAccent and opts.Color ~= nil
		firstAccent = false
		if not opts.LockColor and not skip then
			state.Color = c
			state.ChamsColor = c
			obj:Refresh()
		end
	end)

	-- Load initial 3D avatar & auto-refresh on respawn
	task.defer(function()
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
	local pulseT = 0
	local layerWarned = {}
	win._animators[#win._animators + 1] = function(_, realDt)
		if not stage.Parent then return true end
		local dt = realDt or 1 / 60
		pulseT += dt

		-- Skip heavy 3D projection when tab or window isn't visible
		if not win.Visible or not stage.Visible then return false end
		-- AbsoluteSize is post-UIScale; overlay offsets get scaled again, so undo it
		local sc = math.max(win.Scale, 0.01)
		local sw, sh = stage.AbsoluteSize.X / sc, stage.AbsoluteSize.Y / sc
		if sw < 20 or sh < 20 then return false end

		-- Smooth orbit camera rotation around the 3D avatar
		if not orbitDrag then
			yawVel *= math.max(0, 1 - dt * 6)
			yawAngle += yawVel + dt * 0.22 -- Gentle showcase turntable spin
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
		dispHP = lerp(dispHP, state.Health, dt * 10)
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
		end
		if avatarModel and avatarModel.Parent then
			local j3 = get3DJoints(avatarModel)
			for k, pos3 in pairs(j3) do
				projectedRig[k] = project3DToViewport(cam, sw, sh, pos3)
			end
			if projectedRig.Head then
				headDot.Position = UDim2.fromOffset(projectedRig.Head.X, projectedRig.Head.Y)
			end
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
	local T = self.Theme
	local libSec   = tab:AddSection("Saved Profiles", "left")
	local setupSec = tab:AddSection("Create & Transfer", "right")

	local selectedName = "default"
	local listDropdown

	local function refreshList(pickName)
		local names = self.ConfigFS:List()
		if #names == 0 then
			self.ConfigFS:Save("default", self:ExportConfig())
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
		Text     = "Active Profile",
		Options  = { "default" },
		Default  = "default",
		Callback = function(v) selectedName = v end,
	})

	libSec:AddButton({
		Text     = "Load Selected Config",
		Variant  = "primary",
		Callback = function()
			local raw = self.ConfigFS:Load(selectedName)
			if not raw then
				self:Notify({ Title = "Load Failed", Message = "Profile '" .. selectedName .. "' not found.", Type = "danger" })
				return
			end
			local ok, count = self:ImportConfig(raw)
			if ok then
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
		Text     = "Overwrite Selected",
		Variant  = "secondary",
		Callback = function()
			local _, clean = self.ConfigFS:Save(selectedName, self:ExportConfig())
			self:Notify({ Title = "Config Updated", Message = "Saved current state to '" .. clean .. "'.", Type = "accent" })
		end,
	})

	libSec:AddButton({
		Text     = "Delete Selected",
		Variant  = "danger",
		Callback = function()
			self.ConfigFS:Delete(selectedName)
			self:Notify({ Title = "Config Deleted", Message = "Removed '" .. selectedName .. "'.", Type = "danger" })
			refreshList()
		end,
	})

	-- Right column: Create / Export / Import
	local nameInput = setupSec:AddTextbox({
		Text        = "New Profile Name",
		Placeholder = "legit_main",
		Default     = "monochrome_v3",
	})

	setupSec:AddButton({
		Text     = "Save As New Config",
		Variant  = "primary",
		Callback = function()
			local n = nameInput:Get()
			if n == "" then n = "profile" end
			local _, clean = self.ConfigFS:Save(n, self:ExportConfig())
			refreshList(clean)
			self:Notify({
				Title   = "Profile Created",
				Message = "Saved '" .. clean .. "' (" .. (self.ConfigFS.IsPersistent and "disk" or "session") .. ").",
				Type    = "success",
			})
		end,
	})

	local jsonInput = setupSec:AddTextbox({
		Text        = "Import JSON Payload",
		Placeholder = "{\"flags\":{...}}",
		Default     = "",
	})

	setupSec:AddButton({
		Text     = "Import From JSON",
		Variant  = "secondary",
		Callback = function()
			local ok, info = self:ImportConfig(jsonInput:Get())
			if ok then
				self:Notify({ Title = "JSON Imported", Message = "Applied " .. tostring(info) .. " settings.", Type = "success" })
			else
				self:Notify({ Title = "Import Error", Message = tostring(info), Type = "danger" })
			end
		end,
	})

	setupSec:AddButton({
		Text     = "Copy JSON to Clipboard",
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
	task.defer(function() refreshList("default") end)
end

--============================================================================--
--  v3.3 Window API: flags, configs, tooltips, dialogs, watermark, mobile
--============================================================================--

function WindowMT:GetFlag(name)
	local entry = self.Flags[name]
	return entry and entry.widget:Get() or nil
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
	return self.ConfigFS:Save(name or "default", self:ExportConfig())
end

function WindowMT:LoadConfig(name)
	local data = self.ConfigFS:Load(name or "default")
	if not data then return false, "Profile not found" end
	return self:ImportConfig(data)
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

-- Tooltips: one shared label per window, shown after a short hover delay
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
	addPadding(frame, 6, 9, 6, 9)
	local stroke = addStroke(frame, T.BorderDefault, 1, 1)
	create("UISizeConstraint", { MaxSize = Vector2.new(240, 200) }, frame)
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
	create("UISizeConstraint", { MaxSize = Vector2.new(222, 200) }, label)

	local tip = { frame = frame, label = label, stroke = stroke, owner = nil, hoverTime = 0, shownT = 0 }
	self._tip = tip
	self._animators[#self._animators + 1] = function(_, realDt)
		local rdt = realDt or 1 / 60
		if tip.owner and tip.owner.Parent and tip.owner.Visible then
			tip.hoverTime += rdt
		else
			tip.owner = nil
			tip.hoverTime = 0
		end
		local want = (tip.owner ~= nil and tip.hoverTime > 0.45) and 1 or 0
		tip.shownT = math.clamp(tip.shownT + (want == 1 and rdt / 0.12 or -rdt / 0.1), 0, 1)
		frame.Visible = tip.shownT > 0.01
		if frame.Visible then
			-- ScreenGui ignores the inset, so GetMouseLocation matches Position offsets directly
			local mp = UserInputService:GetMouseLocation()
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
			local x = math.min(mp.X + 14, vp.X - frame.AbsoluteSize.X - 8)
			local y = mp.Y + 20 + math.floor((1 - easeOutCubic(tip.shownT)) * 4)
			if y + frame.AbsoluteSize.Y > vp.Y - 8 then y = mp.Y - frame.AbsoluteSize.Y - 12 end
			frame.Position = UDim2.fromOffset(x, y)
			local a = easeOutCubic(tip.shownT)
			frame.BackgroundTransparency = 1 - a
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
		icon.Frame.Position = UDim2.new(0, math.ceil(w) + 6, 0.5, 0)
	end
	place()
	label:GetPropertyChangedSignal("Text"):Connect(place)
	icon.Frame.MouseEnter:Connect(function() icon:SetColor(T.TextSecondary) end)
	icon.Frame.MouseLeave:Connect(function() icon:SetColor(T.TextMuted) end)
	self:_attachTooltip(icon.Frame, text)
	return icon
end

function WindowMT:_attachTooltip(guiObject, text)
	if not guiObject or not text or text == "" then return end
	local tip = self:_ensureTooltip()
	guiObject.MouseEnter:Connect(function()
		tip.owner = guiObject
		tip.hoverTime = 0
		tip.label.Text = tostring(text)
	end)
	guiObject.MouseLeave:Connect(function()
		if tip.owner == guiObject then tip.owner = nil end
	end)
end

-- Modal dialog: dimmed backdrop, card scales in with a soft overshoot
function WindowMT:Dialog(opts)
	opts = opts or {}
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
		if state.closing then
			state.t = math.max(0, state.t - rdt / 0.16)
		else
			state.t = math.min(1, state.t + rdt / 0.26)
		end
		local a = state.closing and easeOutCubic(state.t) or math.clamp(state.t * 1.4, 0, 1)
		backdrop.BackgroundTransparency = lerp(1, 0.45, a)
		card.BackgroundTransparency = lerp(1, win.LiquidGlass and 0.12 or 0, a)
		stroke.Transparency = 1 - a
		scale.Scale = state.closing and lerp(0.96, 1, easeOutCubic(state.t)) or lerp(0.94, 1, easeOutBack(state.t, 1.4))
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
		if self._watermark then self._watermark.frame.Visible = false end
		return
	end
	local T = self.Theme
	local label = (type(textOrEnabled) == "string") and textOrEnabled or self.Title
	if not self._watermark then
		local frame = create("Frame", {
			Name = "Watermark",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 16),
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = T.Card,
			ZIndex = 65,
		}, self._gui)
		addCorner(frame, 8)
		addPadding(frame, 0, 12, 0, 8)
		local stroke = addStroke(frame, T.BorderDefault, 1)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame)
		local tile = create("Frame", {
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = T.Accent,
			BackgroundTransparency = 0.88,
			LayoutOrder = 1,
			ZIndex = 66,
		}, frame)
		addCorner(tile, 6)
		local mark = buildKetamineLogo(tile, 22, 17, T.Accent, 1.25, "header", 67, nil, T.Card:Lerp(T.Accent, 0.12))
		mark.Container.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Container.Position = UDim2.fromScale(0.5, 0.5)
		local text = create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = label,
			Font = T.FontMono,
			TextSize = 12,
			TextColor3 = T.TextPrimary,
			LayoutOrder = 2,
			ZIndex = 66,
		}, frame)
		local wm = { frame = frame, text = text, label = label, fps = 60, acc = 0 }
		self._watermark = wm
		self:_onAccent(function(c) tile.BackgroundColor3 = c; mark:SetColor(c) end)
		self._animators[#self._animators + 1] = function(_, realDt)
			if not frame.Parent then return true end
			local rdt = realDt or 1 / 60
			wm.fps = lerp(wm.fps, 1 / math.max(rdt, 1e-3), 0.08)
			wm.acc += rdt
			if wm.acc >= 0.5 then
				wm.acc = 0
				text.Text = string.format("%s  ·  %d fps  ·  %s", wm.label, math.floor(wm.fps + 0.5), os.date("%H:%M"))
			end
			frame.BackgroundTransparency = self.LiquidGlass and 0.18 or 0
			stroke.Color = T.BorderDefault
			return false
		end
	end
	self._watermark.label = label
	self._watermark.frame.Visible = true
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
	fade(card, "BackgroundTransparency", 0)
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
		cursor.Position = UDim2.fromScale(pop.s, 1 - pop.v)
		hueThumb.Position = UDim2.fromScale(pop.h, 0.5)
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
	canvas.InputBegan:Connect(function(i) if isPress(i) and pop.open then dragSV = true; updateSV(i.Position) end end)
	hueBar.InputBegan:Connect(function(i) if isPress(i) and pop.open then dragHue = true; updateHue(i.Position) end end)
	self._conns[#self._conns + 1] = UserInputService.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			if dragSV then updateSV(i.Position) elseif dragHue then updateHue(i.Position) end
		end
	end)
	self._conns[#self._conns + 1] = UserInputService.InputEnded:Connect(function(i)
		if isPress(i) then dragSV, dragHue = false, false end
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
			local mp = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
			if not insideGui(card, mp) and not (pop.anchor and insideGui(pop.anchor, mp)) then
				pop.close()
			end
		end
	end)

	function pop.close()
		pop.open = false
		dragSV, dragHue = false, false
		if hexBox:IsFocused() then hexBox:ReleaseFocus() end
	end

	local win = self
	self._animators[#self._animators + 1] = function(_, realDt)
		if not card.Parent then return true end
		if pop.open and not win.Visible then pop.close() end
		local rdt = realDt or 1 / 60
		pop.t = math.clamp(pop.t + (pop.open and rdt / 0.18 or -rdt / 0.12), 0, 1)
		card.Visible = pop.t > 0.01
		if card.Visible then
			local a = pop.open and math.clamp(pop.t * 1.5, 0, 1) or easeOutCubic(pop.t)
			scale.Scale = pop.open and lerp(0.95, 1, easeOutBack(pop.t, 1.3)) or lerp(0.97, 1, pop.t)
			for _, f in ipairs(pop.fades) do f[1][f[2]] = 1 - (1 - f[3]) * a end
			card.BackgroundTransparency = 1 - (1 - (win.LiquidGlass and 0.1 or 0)) * a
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

	-- Place below the swatch, right-aligned; flip above if it would leave the screen.
	-- AbsolutePosition excludes the top-bar inset; this ScreenGui ignores it, so add it back.
	local inset = GuiService:GetGuiInset()
	local ap, as = anchor.AbsolutePosition, anchor.AbsoluteSize
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
	local x = math.clamp(ap.X + as.X - POPUP_W, 8, math.max(8, vp.X - POPUP_W - 8))
	local below = ap.Y + inset.Y + as.Y + 6
	local y = below
	if below + POPUP_H > vp.Y - 8 then y = ap.Y + inset.Y - POPUP_H - 6 end
	if y < 8 then y = 8 end
	pop.card.Position = UDim2.fromOffset(x, y)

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
	local swatch = { Value = initial }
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
	if opts.Tooltip then self:_attachTooltip(sw, opts.Tooltip) end
	self:_registerFlag(opts.Flag, swatch, "color")
	return swatch
end

--============================================================================--
--  v3.3 Widgets: Label, Paragraph, Divider, Progress Bar, Segmented
--============================================================================--

function SectionMT:AddLabel(opts)
	if type(opts) ~= "table" then opts = { Text = opts } end
	local T = self._window.Theme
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
	}, self._holder)
	local obj = { Value = lbl.Text, _root = lbl, _searchText = lbl.Text }
	local labelPad
	function obj:AddColor(colorOpts)
		return self._win:_attachSwatch(obj, lbl, 0, colorOpts, function(reserve)
			labelPad = labelPad or create("UIPadding", {}, lbl)
			labelPad.PaddingRight = UDim.new(0, reserve)
		end)
	end
	obj._win = self._window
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
		Size = UDim2.fromOffset(70, 17),
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = T.FontMono,
		TextSize = 12,
		TextColor3 = T.TextSecondary,
		ZIndex = 6,
	}, wrap)
	local track = create("Frame", {
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = T.Elevated,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 6,
	}, wrap)
	addPill(track)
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
		shown = lerp(shown, target, dt * 10)
		fill.Size = UDim2.fromScale(math.clamp(shown, 0, 1), 1)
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
	addStroke(track, T.BorderDefault, 1)
	local indicator = create("Frame", {
		Position = UDim2.new(0, 3, 0, 3),
		Size = UDim2.new(1 / #options, -6, 1, -6),
		BackgroundColor3 = T.Elevated,
		ZIndex = 7,
	}, track)
	addCorner(indicator, 6)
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
		shownIdx = lerp(shownIdx, idx, dt * 16)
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

-- Every Add* widget accepts Tooltip = "...": an info icon after its label, or
-- (for label-less widgets like buttons) a hover tooltip on the widget itself
for name, fn in pairs(SectionMT) do
	if type(fn) == "function" and string.sub(name, 1, 3) == "Add" then
		SectionMT[name] = function(self, opts, ...)
			local obj = fn(self, opts, ...)
			if type(opts) == "table" and opts.Tooltip and type(obj) == "table" and obj._root then
				local label = findNameLabel(obj._root, opts.Text or opts.Title)
				if label then
					self._window:_attachInfoIcon(label, opts.Tooltip)
				else
					self._window:_attachTooltip(obj._root, opts.Tooltip)
				end
			end
			return obj
		end
	end
end


return Ketamine
