--[[
    Ketamine UI Framework v3.9.0 — Full Feature Example
    Loads the library through the key loader (github.com/dnswire/ketamine-ui).
--]]

-- The loader opens a key window: paste your access key and the Ketamine splash
-- plays into the UI. To skip the window, set your key first:
--   getgenv().KETAMINE_KEY = "KTM-..."
-- The "?v=" query always fetches a fresh loader.
local LOADER_URL = "https://raw.githubusercontent.com/dnswire/ketamine-ui/main/loader.lua"
local Ketamine = loadstring(game:HttpGet(LOADER_URL .. "?v=" .. tostring(os.time())))()

-- This example uses v3.9 APIs (keybind modes, color swatches, fonts, dialogs...). Fail loudly
-- with a clear message instead of a cryptic error if an older library loads.
local REQUIRED_VERSION = "3.9.0"
local function versionNumber(v)
	local a, b, c = tostring(v):match("(%d+)%.(%d+)%.(%d+)")
	return (tonumber(a) or 0) * 1e6 + (tonumber(b) or 0) * 1e3 + (tonumber(c) or 0)
end
if versionNumber(Ketamine.Version) < versionNumber(REQUIRED_VERSION) then
	error(string.format(
		"[Ketamine] example.lua needs v%s or newer, but v%s was loaded. Check SOURCE_URL (an old pinned commit?) and re-run.",
		REQUIRED_VERSION, tostring(Ketamine.Version)
	), 0)
end
print("[Ketamine] loaded v" .. Ketamine.Version)

--============================================================================--
--  1. Initialize Window
--============================================================================--

local Window = Ketamine:CreateWindow({
	Title               = "Ketamine",
	Width               = 780,
	Height              = 540,
	ToggleKey           = Enum.KeyCode.K, -- Press K to smoothly open/close
	LiquidGlass         = false,          -- Toggleable live in Appearance tab
	CursorGlow          = true,           -- Customizable spotlight following mouse
	CursorGlowSize      = 220,
	CursorGlowIntensity = 1.0,
	CursorGlowSpeed     = 11,
	CursorGlowColor     = Color3.fromRGB(94, 234, 212), -- matches the Custom Glow Color wheel default
	ConfigFolder        = "KetamineConfigs",
	SkipLoading         = false,          -- Set true to skip the molecule splash
	Theme               = "Obsidian",     -- "Obsidian" | "Midnight" | "Graphite" | { ...overrides }
	-- Accent           = Color3.fromRGB(167, 139, 250), -- optional accent override
	Watermark           = true,           -- Top-right title · fps · clock pill
	KeybindList         = true,           -- On-screen list of keybinds that have a Mode
	AutoScale           = true,           -- Shrink to fit small screens
	-- Font             = "Builder Sans", -- Interface font: preset name, Enum.Font, Font object or asset ID
	-- MonoFont         = "Roboto Mono",  -- Code font used for values, keys and the watermark
	-- MobileButton     = true,           -- Floating toggle (auto on touch-only devices)
	-- AutoLoad         = "default",      -- Load a saved profile on start
})

--============================================================================--
--  2. Left-Sidebar Navigation Tabs (Built-in Lucide icons or custom rbxassetid)
--============================================================================--

local GeneralTab    = Window:AddTab("General", "sliders")
local VisualsTab    = Window:AddTab("Visuals", "eye")
local MovementTab   = Window:AddTab("Movement", "zap")
local AppearanceTab = Window:AddTab("Appearance", "palette")
local ExtrasTab     = Window:AddTab("Extras", "terminal")
local ConfigsTab    = Window:AddTab("Configs", "folder")

--============================================================================--
--  3. General Tab — Core Controls & Configuration
--============================================================================--

local CoreControls = GeneralTab:AddSection("Core Controls", "left")

local MasterToggle = CoreControls:AddCheckbox({
	Flag        = "core.enabled",
	Text        = "Enable Module",
	Description = "Master runtime execution hook",
	Default     = true,
	Callback    = function(state)
		print("[Ketamine] Enable Module:", state)
	end,
})

local SilentToggle = CoreControls:AddCheckbox({
	Flag        = "core.silent",
	Text        = "Silent Execution",
	Description = "Suppress toast notifications",
	Default     = false,
	Callback    = function(state) Window.Silent = state end, -- Notify() checks Window.Silent
})

local FovCircle = CoreControls:AddToggle({
	Flag     = "core.fov_circle",
	Text     = "FOV Circle",
	Default  = true,
	Callback = function(on) print("[Ketamine] FOV circle:", on) end,
})
FovCircle:AddColor({
	Flag     = "core.fov_circle_color",
	Default  = Color3.fromRGB(255, 255, 255),
	Callback = function(color, hex) print("[Ketamine] FOV circle color:", hex) end,
})

local SmoothSlider = CoreControls:AddSlider({
	Flag     = "core.smoothness",
	Text     = "Smoothness",
	Min      = 0.25,
	Max      = 5.0,
	Default  = 2.50,
	Step     = 0.25,
	Suffix   = "x",
	Callback = function(value)
		print("[Ketamine] Smoothness:", value)
	end,
})

local FovSlider = CoreControls:AddSlider({
	Flag     = "core.fov",
	Text     = "Field of View",
	Min      = 30,
	Max      = 120,
	Default  = 90,
	Step     = 1,
	Suffix   = "°",
	Callback = function(value)
		print("[Ketamine] FOV:", value)
	end,
})

CoreControls:AddButton({
	Text     = "Apply",
	Variant  = "primary",
	Callback = function()
		Window:Notify({
			Title   = "Applied",
			Message = string.format("Smoothness %.2fx · FOV %d°", SmoothSlider:Get(), FovSlider:Get()),
			Type    = "accent",
		})
	end,
})

CoreControls:AddButton({
	Text     = "Reset Defaults",
	Variant  = "secondary",
	Callback = function()
		MasterToggle:Set(true)
		SilentToggle:Set(false)
		SmoothSlider:Set(2.5)
		FovSlider:Set(90)
		Window:Notify({
			Title   = "Defaults Restored",
			Message = "Core parameters reset to defaults.",
			Type    = "success",
		})
	end,
})

local ConfigSection = GeneralTab:AddSection("Configuration", "right")

ConfigSection:AddTextbox({
	Flag        = "core.profile",
	Text        = "Profile Name",
	Placeholder = "Enter profile...",
	Default     = "monochrome_default",
	Callback    = function(text)
		print("[Ketamine] Profile:", text)
	end,
})

ConfigSection:AddDropdown({
	Flag     = "core.mode",
	Text     = "Execution Mode",
	Options  = { "Balanced", "Performance", "Silent" },
	Default  = "Balanced",
	Callback = function(selected)
		print("[Ketamine] Mode:", selected)
	end,
})

ConfigSection:AddDropdown({
	Flag     = "core.targets",
	Text     = "Target Filters",
	Options  = { "Players", "NPCs", "Visible Only", "Team Check" },
	Default  = { "Players", "Visible Only" },
	Multi    = true,
	Callback = function(list)
		print("[Ketamine] Filters:", table.concat(list, ", "))
	end,
})

ConfigSection:AddKeybind({
	Flag     = "ui.toggle_key",
	Text     = "Toggle Keybind",
	Default  = Enum.KeyCode.K,
	Callback = function(key)
		Window:SetToggleKey(key)
		Window:Notify({
			Title   = "Keybind Updated",
			Message = "Menu toggle bound to " .. key.Name,
		})
	end,
})

-- Notifications demo: every toast type, plus a pinned toast you dismiss from code
local NotifySection = GeneralTab:AddSection("Notifications", "right")

NotifySection:AddButton({
	Text     = "Preview All Types",
	Variant  = "secondary",
	Callback = function()
		local samples = {
			{ Type = "accent",  Title = "Heads up",       Message = "Accent toasts are for neutral info." },
			{ Type = "success", Title = "Config saved",   Message = "Profile written to KetamineConfigs." },
			{ Type = "warning", Title = "Low FPS",        Message = "ESP preview pauses while the window is hidden." },
			{ Type = "danger",  Title = "Import failed",  Message = "Invalid config JSON. Check the clipboard and try again." },
		}
		for i, toast in ipairs(samples) do
			task.delay((i - 1) * 0.35, function() Window:Notify(toast) end)
		end
	end,
})

local PinnedToast
NotifySection:AddCheckbox({
	Text        = "Pinned Toast",
	Description = "Stays until unchecked (uses the Dismiss handle)",
	Default     = false,
	Callback    = function(on)
		if on then
			PinnedToast = Window:Notify({
				Title    = "Pinned",
				Message  = "Uncheck the box or click this toast to close it.",
				Duration = 3600,
				Type     = "accent",
			})
		elseif PinnedToast then
			PinnedToast.Dismiss()
			PinnedToast = nil
		end
	end,
})

--============================================================================--
--  4. Visuals Tab — Live 3D LocalPlayer Avatar ESP Preview + Custom ESP Hook
--============================================================================--

local EspOpts    = VisualsTab:AddSection("ESP Elements", "left")
local EspPrevSec = VisualsTab:AddSection("Live ESP Preview", "right")

local previewCyan = Color3.fromRGB(94, 234, 212)
local Preview = EspPrevSec:AddESPPreview({
	Height = 316,
	Color = previewCyan,
	ChamsColor = previewCyan,
})

EspOpts:AddCheckbox({
	Flag     = "esp.enabled",
	Text     = "Enable ESP",
	Default  = true,
	Callback = function(v) Preview:Set("Enabled", v) end,
})
-- :AddColor puts a color swatch on the row; click it to open the picker
EspOpts:AddCheckbox({
	Flag     = "esp.box",
	Text     = "Bounding Box",
	Default  = true,
	Callback = function(v) Preview:Set("Box", v) end,
}):AddColor({
	Flag     = "esp.box_color",
	Default  = previewCyan,
	Tooltip  = "Box, skeleton and tracer color",
	Callback = function(c) Preview:Set("Color", c) end,
})
EspOpts:AddDropdown({
	Flag     = "esp.box_style",
	Text     = "Box Style",
	Options  = { "Corners", "Full" },
	Default  = "Corners",
	Callback = function(v) Preview:Set("BoxStyle", v) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.box_fill",
	Text     = "Box Fill Tint",
	Default  = true,
	Callback = function(v) Preview:Set("BoxFill", v) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.chams",
	Text     = "Chams Highlight",
	Default  = false,
	Callback = function(v) Preview:Set("Chams", v) end,
}):AddColor({
	Flag     = "esp.chams_color",
	Default  = previewCyan,
	Callback = function(c) Preview:Set("ChamsColor", c) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.skeleton",
	Text     = "Skeleton Bones",
	Default  = true,
	Callback = function(v) Preview:Set("Skeleton", v) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.health",
	Text     = "Health Bar",
	Default  = true,
	Callback = function(v) Preview:Set("HealthBar", v) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.armor",
	Text     = "Armor Bar",
	Default  = true,
	Callback = function(v) Preview:Set("ArmorBar", v) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.name",
	Text     = "Name Tag",
	Default  = true,
	Callback = function(v) Preview:Set("NameTag", v) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.weapon",
	Text     = "Weapon & Distance",
	Default  = true,
	Callback = function(v) Preview:SetState({ Weapon = v, Distance = v }) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.tracer",
	Text     = "Snapline Tracer",
	Default  = true,
	Callback = function(v) Preview:Set("Tracer", v) end,
})
EspOpts:AddCheckbox({
	Flag     = "esp.headdot",
	Text     = "Head Reticle",
	Default  = true,
	Callback = function(v) Preview:Set("HeadDot", v) end,
})

-- Example: Integrating ANY custom ESP type onto the 3D Preview via RegisterLayer
local ShowCustomCross = EspOpts:AddCheckbox({
	Flag        = "esp.custom_cross",
	Text        = "Custom Head Crosshair",
	Description = "Demo custom Preview:RegisterLayer hook",
	Default     = false,
	Callback    = function() Preview:Refresh() end,
})

Preview:RegisterLayer("CustomHeadCrosshair", function(layer, rig, state)
	local hLine = layer:FindFirstChild("H") or Instance.new("Frame", layer)
	hLine.Name = "H"
	hLine.BorderSizePixel = 0
	hLine.AnchorPoint = Vector2.new(0.5, 0.5)

	local vLine = layer:FindFirstChild("V") or Instance.new("Frame", layer)
	vLine.Name = "V"
	vLine.BorderSizePixel = 0
	vLine.AnchorPoint = Vector2.new(0.5, 0.5)

	local vis = state.Enabled and ShowCustomCross:Get() and (rig.Head ~= nil)
	hLine.Visible = vis
	vLine.Visible = vis
	if vis then
		hLine.Position = UDim2.fromOffset(rig.Head.X, rig.Head.Y)
		hLine.Size = UDim2.fromOffset(18, 1)
		hLine.BackgroundColor3 = state.Color

		vLine.Position = UDim2.fromOffset(rig.Head.X, rig.Head.Y)
		vLine.Size = UDim2.fromOffset(1, 18)
		vLine.BackgroundColor3 = state.Color
	end
end)

--============================================================================--
--  5. Movement Tab
--============================================================================--

local MoveSec = MovementTab:AddSection("Locomotion", "left", { Collapsible = true })
local LocalPlayer = game:GetService("Players").LocalPlayer

local function getHumanoid(char)
	char = char or LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local SpeedSlider, JumpSlider

local function applyMovement(hum)
	if not hum then return end
	hum.WalkSpeed = SpeedSlider:Get()
	hum.UseJumpPower = true
	hum.JumpPower = JumpSlider:Get()
end

SpeedSlider = MoveSec:AddSlider({
	Flag     = "move.speed",
	Text     = "WalkSpeed",
	Tooltip  = "Re-applied automatically after you respawn",
	Min      = 16,
	Max      = 100,
	Default  = 16,
	Step     = 1,
	Callback = function(v)
		local hum = getHumanoid()
		if hum then hum.WalkSpeed = v end
	end,
})

JumpSlider = MoveSec:AddSlider({
	Flag     = "move.jump",
	Text     = "JumpPower",
	Min      = 50,
	Max      = 150,
	Default  = 50,
	Step     = 5,
	Callback = function(v)
		local hum = getHumanoid()
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = v
		end
	end,
})

-- Keybinds with a Mode do something when pressed and appear in the keybind list
MoveSec:AddKeybind({
	Flag    = "move.fly_key",
	Text    = "Fly",
	Default = Enum.KeyCode.F,
	Mode    = "Toggle",  -- press once for on, again for off
	Pressed = function(on) print("[Ketamine] Fly:", on) end,
})
MoveSec:AddKeybind({
	Flag    = "move.sprint_key",
	Text    = "Sprint",
	Default = Enum.KeyCode.LeftShift,
	Mode    = "Hold",    -- on while held
	Pressed = function(held) print("[Ketamine] Sprint:", held) end,
})

-- Slider values are lost when the character respawns; re-apply them
local RespawnConn = LocalPlayer.CharacterAdded:Connect(function(char)
	applyMovement(char:WaitForChild("Humanoid", 10))
end)

--============================================================================--
--  6. Appearance Tab — Theme Palette, Customizable Cursor Glow & Liquid Glass
--============================================================================--

local PaletteSec = AppearanceTab:AddSection("Accent & Palette", "left")
PaletteSec:AddColorWheel({
	Flag     = "ui.accent",
	Text     = "Primary Accent",
	SyncAccent = true,
	Default  = Window.Theme.Accent,
	Expanded = true,
	Callback = function(col) Window:SetAccent(col) end,
})

local FontSec = AppearanceTab:AddSection("Fonts", "right", { Collapsible = true })
FontSec:AddDropdown({
	Flag     = "ui.font",
	Text     = "Interface font",
	Options  = { "Builder Sans", "Gotham", "Source Sans", "Roboto", "Ubuntu", "Nunito", "Arimo", "Titillium Web", "Josefin Sans", "Jura", "Michroma" },
	Default  = "Builder Sans",
	Callback = function(name) Window:SetFont(name) end,
})
FontSec:AddDropdown({
	Flag     = "ui.mono_font",
	Text     = "Code font",
	Options  = { "Roboto Mono", "Inconsolata" },
	Default  = "Roboto Mono",
	Tooltip  = "Used for numbers, keybinds and the watermark",
	Callback = function(name) Window:SetMonoFont(name) end,
})
FontSec:AddTextbox({
	Text        = "Creator Store font ID",
	Placeholder = "e.g. JetBrains Mono's asset ID",
	Numeric     = true,
	Tooltip     = "Paste a font's asset ID from create.roblox.com/store/fonts",
	Callback    = function(id)
		if id == "" then return end
		local ok = Window:SetMonoFont(tonumber(id))
		Window:Notify({
			Title   = ok and "Code font applied" or "Font not applied",
			Message = ok and ("Using font asset " .. id .. ".") or "That doesn't look like a font asset ID.",
			Type    = ok and "success" or "danger",
		})
	end,
})

local GlowSec = AppearanceTab:AddSection("Cursor Glow", "left")
GlowSec:AddCheckbox({
	Flag        = "glow.enabled",
	Text        = "Enable Cursor Glow",
	Description = "Soft radial spotlight tracking mouse",
	Default     = true,
	Callback    = function(v) Window:SetCursorGlow(v) end,
})
GlowSec:AddCheckbox({
	Flag        = "glow.sync_accent",
	EnabledWhen = function(w) return w.CursorGlow.Enabled end,
	Text        = "Match UI Accent",
	Description = "Use primary accent color for glow",
	Default     = true,
	Callback    = function(v) Window:SetCursorGlowSyncAccent(v) end,
})
GlowSec:AddColorWheel({
	Flag     = "glow.color",
	EnabledWhen = function(w) return w.CursorGlow.Enabled and not w.CursorGlow.SyncAccent end,
	Text     = "Custom Glow Color",
	Default  = Color3.fromRGB(94, 234, 212),
	Expanded = false,
	Callback = function(col) Window:SetCursorGlowColor(col) end,
})
GlowSec:AddSlider({
	EnabledWhen = function(w) return w.CursorGlow.Enabled end,
	Flag     = "glow.size",
	Text     = "Glow Radius",
	Min      = 120,
	Max      = 360,
	Default  = 220,
	Step     = 10,
	Suffix   = "px",
	Callback = function(v) Window:SetCursorGlowSize(v) end,
})
GlowSec:AddSlider({
	EnabledWhen = function(w) return w.CursorGlow.Enabled end,
	Flag     = "glow.intensity",
	Text     = "Glow Intensity",
	Min      = 20,
	Max      = 220,
	Default  = 100,
	Step     = 10,
	Suffix   = "%",
	Callback = function(v) Window:SetCursorGlowIntensity(v / 100) end,
})
GlowSec:AddSlider({
	EnabledWhen = function(w) return w.CursorGlow.Enabled end,
	Flag     = "glow.speed",
	Text     = "Follow Smoothness",
	Min      = 4,
	Max      = 24,
	Default  = 11,
	Step     = 1,
	Callback = function(v) Window:SetCursorGlowSpeed(v) end,
})

local GlassSec = AppearanceTab:AddSection("Glass & Interface", "right")
GlassSec:AddCheckbox({
	Flag        = "ui.watermark",
	Text        = "Watermark",
	Description = "Top-right title · fps · clock pill",
	Default     = true,
	Callback    = function(on) Window:SetWatermark(on and "Ketamine" or false) end,
})
GlassSec:AddCheckbox({
	Flag        = "ui.liquid_glass",
	Text        = "Liquid Glass",
	Description = "Cool tint and a soft inner rim",
	Default     = false,
	Callback    = function(state)
		Window:SetLiquidGlass(state)
		Window:Notify({
			Title   = "Material Updated",
			Message = state and "Liquid Glass mode enabled." or "Solid obsidian surfaces enabled.",
		})
	end,
})
GlassSec:AddCheckbox({
	Flag        = "ui.smooth",
	Text        = "Smooth Interpolation",
	Description = "Animate controls and transitions",
	Default     = true,
	Callback    = function(state) Window.SmoothMotion = state end,
})
GlassSec:AddSlider({
	Flag     = "ui.scale",
	Text     = "UI Scale",
	Min      = 0.80,
	Max      = 1.20,
	Default  = 1.00,
	Step     = 0.05,
	Suffix   = "x",
	Callback = function(s) Window:SetScale(s) end,
})
GlassSec:AddSlider({
	Flag     = "ui.opacity",
	EnabledWhen = function(w) return w.LiquidGlass end,
	Text     = "Backdrop Opacity",
	Tooltip  = "Glass strength uses a dark base for readability. At 100% the backdrop is opaque. Solid mode stays opaque.",
	Min      = 50,
	Max      = 100,
	Default  = 100,
	Step     = 2,
	Suffix   = "%",
	Callback = function(p) Window:SetBackdropOpacity(p / 100) end,
})
GlassSec:AddButton({
	Text     = "Unload Interface",
	Variant  = "danger",
	Callback = function()
		Window:Dialog({
			Title   = "Unload Ketamine?",
			Content = "This closes the interface and restores your WalkSpeed and JumpPower.",
			Buttons = {
				{ Text = "Cancel" },
				{
					Text     = "Unload",
					Variant  = "danger",
					Callback = function()
						RespawnConn:Disconnect()
						local hum = getHumanoid()
						if hum then
							hum.WalkSpeed = 16
							hum.JumpPower = 50
						end
						Window:Destroy()
					end,
				},
			},
		})
	end,
})

--============================================================================--
--  7. Extras Tab — v3.3 widgets, dialogs, tooltips & flag API
--============================================================================--

local InfoSec = ExtrasTab:AddSection("Information", "left", { Collapsible = true })
InfoSec:AddParagraph({
	Title   = "Ketamine UI v" .. Ketamine.Version,
	Content = "Settings with an info icon have a tooltip; hover the icon to read it. Sections can be collapsible.",
})
local StatusLabel = InfoSec:AddLabel("Status: idle")
InfoSec:AddLabel({ Text = "Labels support <b>RichText</b> and <font color=\"#5EEAD4\">colour</font>.", RichText = true })
-- Several swatches on one row, like "ammo" in many configs
local Crosshair = InfoSec:AddLabel("Crosshair")
Crosshair:AddColor({ Flag = "extras.xhair_fill", Default = Color3.fromRGB(255, 255, 255) })
Crosshair:AddColor({ Flag = "extras.xhair_outline", Default = "#F472B6" })

if InfoSec.AddRangeSlider then
	InfoSec:AddRangeSlider({
		Text = "Sample range", Flag = "extras.range",
		Min = 0, Max = 100, Default = {25,75}, Suffix = "%",
		Tooltip = "Drag either handle or type two numbers separated by a comma.",
	})
end
InfoSec:AddDivider("Progress")

local Download = InfoSec:AddProgressBar({ Text = "Simulated download", Default = 0 })
InfoSec:AddProgressBar({ Text = "Memory budget", Min = 0, Max = 4096, Default = 2500, Suffix = " MB", Color = Color3.fromRGB(251, 191, 36) })
InfoSec:AddButton({
	Text     = "Run Download",
	Variant  = "primary",
	Callback = function()
		StatusLabel:Set("Status: downloading...")
		task.spawn(function()
			for p = 0, 100, 4 do
				Download:Set(p)
				task.wait(0.05)
			end
			StatusLabel:Set("Status: done")
			Window:Notify({ Title = "Download complete", Message = "100% of the simulated file received.", Type = "success" })
		end)
	end,
})

local ModeSec = ExtrasTab:AddSection("Modes & Flags", "right")
local AimMode = ModeSec:AddSegmented({
	Flag     = "extras.mode",
	Text     = "Aim Mode",
	Options  = { "Legit", "Rage", "Off" },
	Default  = "Legit",
	Callback = function(v) print("[Ketamine] Aim mode:", v) end,
})
ModeSec:AddDivider()
ModeSec:AddButton({
	Text     = "Read Flags",
	Variant  = "secondary",
	Callback = function()
		Window:Notify({
			Title   = "Flags",
			Message = string.format("Mode = %s · ESP = %s", tostring(Window:GetFlag("extras.mode")), tostring(Window:GetFlag("esp.enabled"))),
		})
	end,
})
ModeSec:AddButton({
	Text     = "Set Mode via Flag",
	Variant  = "secondary",
	Callback = function() Window:SetFlag("extras.mode", "Rage") end,
})
ModeSec:AddButton({
	Text     = "Confirm Dialog",
	Variant  = "secondary",
	Callback = function()
		Window:Dialog({
			Title   = "Reset aim mode?",
			Content = "Sets the segmented control back to Legit.",
			Buttons = {
				{ Text = "Cancel" },
				{ Text = "Reset", Variant = "primary", Callback = function() AimMode:Set("Legit") end },
			},
		})
	end,
})

local WindowSec = ExtrasTab:AddSection("Window & Profiles", "left", { Collapsible = true, Collapsed = true })
local ProfileLabel = WindowSec:AddLabel("Saved profiles: (press Refresh)")
local function refreshProfiles()
	local names = Window:ListConfigs()
	ProfileLabel:Set("Saved profiles: " .. (#names > 0 and table.concat(names, ", ") or "none"))
end
WindowSec:AddButton({
	Text     = "Quick Save",
	Variant  = "primary",
	Callback = function()
		local ok, name = Window:SaveConfig("quick")
		Window:Notify({ Title = ok and "Saved" or "Save failed", Message = "Profile '" .. tostring(name) .. "'.", Type = ok and "success" or "danger" })
		refreshProfiles()
	end,
})
WindowSec:AddButton({
	Text     = "Quick Load",
	Variant  = "secondary",
	Callback = function()
		local ok, info = Window:LoadConfig("quick")
		Window:Notify({ Title = ok and "Loaded" or "Load failed", Message = ok and ("Applied " .. tostring(info) .. " settings.") or tostring(info), Type = ok and "success" or "danger" })
	end,
})
WindowSec:AddButton({ Text = "Refresh Profile List", Variant = "secondary", Callback = refreshProfiles })
WindowSec:AddDivider("Navigation")
WindowSec:AddButton({
	Text     = "Jump to Visuals",
	Variant  = "secondary",
	Callback = function() Window:SelectTab("Visuals") end,
})

--============================================================================--
--  8. Configs Tab — Built-In Profile & JSON Manager
--============================================================================--

Window:BuildConfigTab(ConfigsTab)
