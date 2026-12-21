--[[
    Ketamine UI — Showcase Tour
    Builds a demo window and plays a scripted tour by itself, so you can record
    a preview video (OBS, or Roblox's built-in recorder) with no clicking.

    Tips for recording:
      • Start recording, then execute this script. The tour lasts about 95 seconds.
      • Move your mouse over the window now and then to show the cursor glow.
      • Set PACE above 1 to slow everything down, below 1 to speed it up.
      • Set LOOP = true to replay the tour until you close the window.
--]]

local PACE = 1.0
local LOOP = false

local SOURCE_URL = "https://raw.githubusercontent.com/dnswire/ketamine-ui/main/source.lua"
local Ketamine = loadstring(game:HttpGet(SOURCE_URL .. "?v=" .. tostring(os.time())))()

local REQUIRED_VERSION = "3.9.1"
local function versionNumber(v)
	local a, b, c = tostring(v):match("(%d+)%.(%d+)%.(%d+)")
	return (tonumber(a) or 0) * 1e6 + (tonumber(b) or 0) * 1e3 + (tonumber(c) or 0)
end
if versionNumber(Ketamine.Version) < versionNumber(REQUIRED_VERSION) then
	error(string.format("[Showcase] Expected Ketamine v%s or newer, received v%s. Check the cached source.",
		REQUIRED_VERSION, tostring(Ketamine.Version)), 0)
end
print("[Showcase] Loaded Ketamine v" .. Ketamine.Version)

--============================================================================--
--  Helpers
--============================================================================--

local function wait(seconds) task.wait(seconds * PACE) end
local function scene(name) print("[Showcase] " .. name) end

-- Ease a number from a to b over `duration`, calling fn(value) about 30 times a second
local function animate(a, b, duration, fn)
	local steps = math.max(1, math.floor(duration * PACE * 30))
	for i = 1, steps do
		local t = i / steps
		local e = 1 - (1 - t) ^ 3
		fn(a + (b - a) * e)
		task.wait(1 / 30)
	end
end

local function blendColor(from, to, duration, fn)
	animate(0, 1, duration, function(t) fn(from:Lerp(to, t)) end)
end

--============================================================================--
--  Build the demo UI
--============================================================================--

local Window = Ketamine:CreateWindow({
	Title       = "Ketamine",
	Watermark   = true,
	KeybindList = true,
	ToggleKey   = Enum.KeyCode.K,
})

local General    = Window:AddTab("General", "sliders")
local Visuals    = Window:AddTab("Visuals", "eye")
local Extras     = Window:AddTab("Extras", "sparkles")
local Appearance = Window:AddTab("Appearance", "palette")
local Configs    = Window:AddTab("Configs", "folder")

-- General
local Aim = General:AddSection("Aimbot", "left")
local Enabled = Aim:AddToggle({ Text = "Enable aimbot", Description = "Lock on to the closest target", Default = true })
local FovCircle = Aim:AddToggle({ Text = "FOV circle", Default = true })
local FovColor = FovCircle:AddColor({ Default = Color3.fromRGB(255, 255, 255) })
local Smooth = Aim:AddSlider({ Text = "Smoothness", Min = 0.25, Max = 5, Step = 0.25, Default = 2.5, Suffix = "x" })
local Fov = Aim:AddSlider({ Text = "Field of view", Min = 30, Max = 120, Default = 90, Suffix = "°" })
local Mode = Aim:AddSegmented({ Text = "Mode", Options = { "Legit", "Rage", "Off" }, Default = "Legit" })
local ApplyBtn = Aim:AddButton({
	Text     = "Apply",
	Variant  = "primary",
	Callback = function()
		Window:Notify({ Title = "Applied", Message = string.format("Smoothness %.2fx · FOV %d°", Smooth:Get(), Fov:Get()), Type = "success" })
	end,
})

local Targeting = General:AddSection("Targeting", "right")
local Part = Targeting:AddDropdown({ Text = "Target part", Options = { "Head", "Torso", "Closest" }, Default = "Head" })
local Filters = Targeting:AddDropdown({ Text = "Filters", Options = { "Players", "NPCs", "Visible only", "Team check" }, Default = { "Players" }, Multi = true })
local AimKey = Targeting:AddKeybind({ Text = "Aim key", Default = Enum.KeyCode.E, Mode = "Hold" })
local FlyKey = Targeting:AddKeybind({ Text = "Fly", Default = Enum.KeyCode.F, Mode = "Toggle" })
local Weapon = Targeting:AddDropdown({
	Text    = "Weapon",
	Options = { "Pistol", "Revolver", "SMG", "Rifle", "Carbine", "Shotgun", "Sniper", "Railgun", "Crossbow", "Knife", "Katana", "Grenade" },
	Default = "Railgun",
})
Targeting:AddTextbox({ Text = "Profile", Placeholder = "Profile name...", Default = "legit_v2" })

local Notes = General:AddSection("Notes", "right", { Collapsible = true })
Notes:AddParagraph({ Title = "Collapsible sections", Content = "Click a section's header to fold it away." })

-- Visuals
local MINT = Color3.fromRGB(94, 234, 212)
local EspOpts = Visuals:AddSection("ESP Elements", "left")
local PreviewSec = Visuals:AddSection("Live ESP Preview", "right")
local Preview = PreviewSec:AddESPPreview({
	Height = 316,
	Color = MINT,
	ChamsColor = MINT,
})
local BoxToggle = EspOpts:AddToggle({ Text = "Bounding box", Default = true, Callback = function(v) Preview:Set("Box", v) end })
local BoxColor = BoxToggle:AddColor({ Default = MINT, Callback = function(c) Preview:Set("Color", c) end })
local BoxStyle = EspOpts:AddDropdown({ Text = "Box style", Options = { "Corners", "Full" }, Default = "Corners", Callback = function(v) Preview:Set("BoxStyle", v) end })
local Chams = EspOpts:AddToggle({ Text = "Chams", Default = false, Callback = function(v) Preview:Set("Chams", v) end })
Chams:AddColor({ Default = MINT, Callback = function(c) Preview:Set("ChamsColor", c) end })
EspOpts:AddToggle({ Text = "Skeleton", Default = true, Callback = function(v) Preview:Set("Skeleton", v) end })
EspOpts:AddToggle({ Text = "Health bar", Default = true, Callback = function(v) Preview:Set("HealthBar", v) end })
local Tracer = EspOpts:AddToggle({ Text = "Tracer", Default = true, Callback = function(v) Preview:Set("Tracer", v) end })

-- Extras
local Info = Extras:AddSection("Widgets", "left")
local Status = Info:AddLabel("Status: idle")
local Crosshair = Info:AddLabel("Crosshair")
local XhairFill = Crosshair:AddColor({ Default = Color3.fromRGB(255, 255, 255) })
Crosshair:AddColor({ Default = "#F472B6" })
Info:AddDivider("Progress")
local Download = Info:AddProgressBar({ Text = "Downloading assets", Default = 0 })
local Memory = Info:AddProgressBar({ Text = "Memory", Min = 0, Max = 4096, Default = 1800, Suffix = " MB", Color = Color3.fromRGB(251, 191, 36) })

local More = Extras:AddSection("More", "right")
More:AddParagraph({ Title = "Ketamine UI v" .. Ketamine.Version, Content = "Try Ctrl or Cmd + K to search, right-click a setting to pin it, or click a slider value to type." })
local Speed = More:AddSegmented({ Text = "Speed", Options = { "Slow", "Normal", "Fast" }, Default = "Normal" })

-- Appearance
local Look = Appearance:AddSection("Glass & Interface", "left")
local Glass = Look:AddToggle({
	Text = "Liquid Glass", Default = Window.LiquidGlass, History = false,
	Callback = function(on) Window:SetLiquidGlass(on) end,
})
local Opacity = Look:AddSlider({
	Text = "Backdrop Opacity", Min = 50, Max = 100, Step = 2, Suffix = "%",
	Default = 100, History = false,
	EnabledWhen = function(w) return w.LiquidGlass end,
	Callback = function(percent) Window:SetBackdropOpacity(percent / 100) end,
})
local FontPick = Look:AddDropdown({
	Text = "Interface font",
	Options = { "Builder Sans", "Gotham", "Ubuntu", "Nunito" },
	Default = "Builder Sans",
	Callback = function(name) Window:SetFont(name) end,
})
Appearance:AddSection("Accent & Palette", "right"):AddColorWheel({ Text = "Primary Accent", SyncAccent = true, Default = Window.Theme.Accent, Callback = function(c) Window:SetAccent(c) end })

Window:BuildConfigTab(Configs)

--============================================================================--
--  The tour
--============================================================================--

local ACCENTS = {
	Color3.fromRGB(96, 165, 250),
	Color3.fromRGB(167, 139, 250),
	Color3.fromRGB(244, 114, 182),
	Color3.fromRGB(251, 191, 36),
	MINT,
	Window.Theme.Accent, -- Return to the starting palette on every loop.
}

local function tour()
	scene("Splash")
	wait(2.8)

	scene("Welcome toast")
	Window:Notify({ Title = "Ketamine UI", Message = "A quick tour of the library.", Type = "accent" })
	wait(1.8)

	scene("Toggles")
	Enabled:Set(false); wait(0.7)
	Enabled:Set(true); wait(0.7)

	scene("Sliders")
	animate(90, 45, 1.0, function(v) Fov:Set(math.floor(v + 0.5)) end)
	animate(45, 120, 1.2, function(v) Fov:Set(math.floor(v + 0.5)) end)
	animate(120, 90, 0.8, function(v) Fov:Set(math.floor(v + 0.5)) end)
	animate(2.5, 4.5, 0.8, function(v) Smooth:Set(v) end)
	animate(4.5, 1.75, 0.8, function(v) Smooth:Set(v) end)
	wait(0.4)

	scene("Segmented control")
	Mode:Set("Rage"); wait(0.7)
	Mode:Set("Off"); wait(0.7)
	Mode:Set("Legit"); wait(0.6)

	scene("Dropdowns")
	Part:SetOpen(true); wait(1.0)
	Part:Set("Torso"); wait(0.5)
	Part:SetOpen(false); wait(0.5)
	Filters:SetOpen(true); wait(0.6)
	Filters:Set({ "Players", "Visible only" }); wait(0.6)
	Filters:Set({ "Players", "Visible only", "Team check" }); wait(0.8)
	Filters:SetOpen(false); wait(0.5)

	scene("Searchable dropdown")
	Weapon:SetOpen(true); wait(0.9)
	Weapon:SetSearch("ri"); wait(1.0)
	Weapon:Set("Rifle"); wait(0.4)
	Weapon:SetOpen(false); wait(0.5)

	scene("Keybind list")
	FlyKey:SetState(true); wait(0.8)
	AimKey:SetState(true); wait(0.9)
	AimKey:SetState(false); wait(0.5)
	FlyKey:SetState(false); wait(0.6)

	scene("Color swatch")
	FovColor:Open(); wait(1.2)
	FovColor:Set(Color3.fromRGB(244, 114, 182)); wait(0.6)
	FovColor:Close(); wait(0.6)

	scene("Collapsible section")
	Notes:SetCollapsed(true); wait(0.9)
	Notes:SetCollapsed(false); wait(0.9)

	scene("Apply button")
	ApplyBtn:Fire(); wait(1.6)

	scene("ESP preview")
	Window:SelectTab("Visuals"); wait(2.0)
	BoxStyle:Set("Full"); wait(1.0)
	Chams:Set(true); wait(1.2)
	for _, c in ipairs({ Color3.fromRGB(96, 165, 250), Color3.fromRGB(251, 191, 36), MINT }) do
		blendColor(BoxColor:Get(), c, 0.6, function(col) BoxColor:Set(col) end)
		wait(0.3)
	end
	animate(86, 18, 1.2, function(v) Preview:Set("Health", math.floor(v)) end)
	wait(0.4)
	animate(18, 86, 1.0, function(v) Preview:Set("Health", math.floor(v)) end)
	Tracer:Set(false); wait(0.6)
	Tracer:Set(true); Chams:Set(false); BoxStyle:Set("Corners"); wait(1.0)

	scene("Extras")
	Window:SelectTab("Extras"); wait(1.2)
	Status:Set("Status: downloading...")
	animate(0, 100, 2.2, function(v) Download:Set(v) end)
	Status:Set("Status: done")
	Window:Notify({ Title = "Download complete", Message = "All assets received.", Type = "success" })
	animate(1800, 3300, 1.0, function(v) Memory:Set(v) end)
	Speed:Set("Fast"); wait(0.6)
	Speed:Set("Slow"); wait(0.6)
	Speed:Set("Normal"); wait(0.5)
	XhairFill:Set(Color3.fromRGB(251, 191, 36)); wait(0.8)

	scene("Notification stack")
	Window:Notify({ Title = "Heads up", Message = "Accent toasts are for neutral info.", Type = "accent" }); wait(0.35)
	Window:Notify({ Title = "Config saved", Message = "Profile written to disk.", Type = "success" }); wait(0.35)
	Window:Notify({ Title = "Low FPS", Message = "ESP preview paused while hidden.", Type = "warning" }); wait(0.35)
	Window:Notify({ Title = "Import failed", Message = "Invalid config JSON.", Type = "danger" })
	wait(2.4)

	scene("Dialog")
	local dlg = Window:Dialog({
		Title   = "Unload Ketamine?",
		Content = "This closes the interface and restores your settings.",
		Buttons = { { Text = "Cancel" }, { Text = "Unload", Variant = "danger" } },
	})
	wait(2.6)
	dlg.Close()
	wait(0.8)

	scene("Accent colors")
	Window:SelectTab("Appearance"); wait(1.0)
	local current = Window.Theme.Accent
	for _, c in ipairs(ACCENTS) do
		local from = current
		animate(0, 1, 0.7, function(t) Window:SetAccent(from:Lerp(c, t)) end)
		current = c
		wait(0.35)
	end

	scene("Liquid Glass")
	Glass:Set(true)
	animate(100, 50, 1.2, function(v) Opacity:Set(v) end)
	Window:Notify({ Title = "Liquid Glass", Message = "50% backdrop opacity", Type = "accent", Duration = 2 })
	wait(2.2)
	animate(50, 100, 1.2, function(v) Opacity:Set(v) end)
	wait(0.6)
	Glass:Set(false); wait(0.8)

	scene("Compact spacing")
	Window:SetCompact(true); wait(1.2)
	Window:SetCompact(false); wait(0.6)

	scene("Fonts")
	for _, f in ipairs({ "Gotham", "Ubuntu", "Nunito", "Builder Sans" }) do
		FontPick:Set(f); wait(0.9)
	end

	scene("Resize")
	animate(0, 1, 0.9, function(t) Window:SetSize(780 + 140 * t, 540 + 70 * t) end)
	wait(0.8)
	animate(1, 0, 0.9, function(t) Window:SetSize(780 + 140 * t, 540 + 70 * t) end)
	wait(0.6)

	scene("Open / close")
	Window:SelectTab("General"); wait(0.8)
	Window:Toggle(false); wait(1.0)
	Window:Toggle(true); wait(1.2)

	scene("Done")
	Window:Notify({ Title = "That's Ketamine UI", Message = "github.com/dnswire/ketamine-ui", Type = "accent", Duration = 5 })
	wait(3)
end

task.spawn(function()
	repeat
		local ok, err = pcall(tour)
		if not ok then
			warn("[Showcase] tour stopped: " .. tostring(err))
			break
		end
	until not LOOP or not Window._gui or not Window._gui.Parent
	print("[Showcase] finished")
end)
