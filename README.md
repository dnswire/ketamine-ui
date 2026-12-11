# Ketamine UI

A lightweight, self-contained **Roblox Luau** UI framework featuring an obsidian aesthetic with a Clinical Mint accent, optional **Liquid Glass** translucency, a skeletal-formula **Ketamine (`C₁₃H₁₆ClNO`)** logo, animated **toast notifications**, modal **dialogs**, **tooltips**, multiple **themes**, a live **3D `LocalPlayer` Avatar ESP Preview**, a customizable **Cursor Glow**, and a built-in **JSON/Disk Config Manager**.

## Features

* **Single-Loop Architecture** — All animations, transitions, cursor glow tracking, and 3D ESP projections run inside one unified `RunService.RenderStepped` loop with clean automatic teardown.
* **Native High-DPI Rendering** — Zero `CanvasGroup` downscaling blur and zero `UIScale` open/close text reflow; uses Roblox's modern `BuilderSans` and `RobotoMono` typefaces with integer sizing.
* **Obsidian + Liquid Glass** — Dark obsidian surfaces with a signature Clinical Mint accent (`#5EEAD4`), live accent recoloring (Monochrome Platinum and other presets included), and a toggleable Liquid Glass mode (frosted translucent surfaces, `135°` specular sheen, and luminous rim gradients).
* **Skeletal-Formula Branding** — Monoline skeletal formula of `2-(2-chlorophenyl)-2-(methylamino)cyclohexan-1-one`, generated from regular-hexagon geometry: cyclohexanone C=O, NH–CH₃, and a 2-chlorophenyl ring drawn with an aromatic inner circle. The splash labels O / NH / Cl and draws the molecule in bond by bond; small marks use atom dots.
* **Left-Side Navigation & Hidden Scrollbars** — Crisp Lucide vector icons, live top-bar widget search filter, smooth dragging, and invisible scrollbars with full wheel/touch scrolling.
* **Live 3D Avatar ESP Preview** — Clones `Players.LocalPlayer`'s actual 3D character into a lit `ViewportFrame` (`WorldModel`) with 360° drag-to-orbit, real-time 3D-to-2D projected R15/R6 Skeleton, Corner/Full Box, Box Fill, 3D ForceField Chams, Health/Armor bars, Name/Weapon/Distance, Flags, Tracer, and an extensible `Preview:RegisterLayer(id, fn)` API.
* **Customizable Cursor Glow** — 22-ring Gaussian-feathered spotlight that sits behind content, with configurable color, accent-sync, radius, intensity, and follow smoothness.
* **Universal & Customizable** — Built-in themes (`Obsidian`, `Midnight`, `Graphite`) or your own theme table, accent override, auto-scaling on small screens, a floating toggle button on touch-only devices, a title/FPS watermark, and a public flag/config API.
* **Motion** — Tab pages rise and fade in (columns staggered), buttons compress on press, dialogs scale in, sections collapse smoothly.
* **Toast Notifications** — Type badges (`accent`, `success`, `warning`, `danger`), auto-height messages, slide-in with a soft overshoot, smooth stack reflow, hover-to-pause, click-to-dismiss, and a 4-toast cap.
* **Built-In Config Manager** — Flag-based serialization supporting Save, Load, Overwrite, Delete (executor filesystem with automatic in-memory fallback), JSON Export/Import, and clipboard copy.

## Repository Structure

```text
ketamine-ui/
├── source.lua    # Standalone Ketamine UI library (load via loadstring or require)
├── example.lua   # Complete example demonstrating every widget, 3D ESP hook & configs
├── README.md     # Documentation & API reference
└── LICENSE       # MIT License
```

## Quick Start

```lua
local Ketamine = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/dnswire/ketamine-ui/main/source.lua"
))()

local Window = Ketamine:CreateWindow({
	Title       = "Ketamine",
	Width       = 780,
	Height      = 540,
	ToggleKey   = Enum.KeyCode.K,
	LiquidGlass = false,
	CursorGlow  = true,
})

local MainTab = Window:AddTab("General", "sliders")
local Section = MainTab:AddSection("Controls", "left")

local Enabled = Section:AddCheckbox({
	Flag        = "main.enabled",
	Text        = "Enable Feature",
	Description = "Toggle runtime loop",
	Default     = true,
	Callback    = function(state)
		print("Enabled:", state)
	end,
})

local Speed = Section:AddSlider({
	Flag     = "main.speed",
	Text     = "Speed",
	Min      = 1,
	Max      = 10,
	Default  = 2.5,
	Step     = 0.25,
	Suffix   = "x",
	Callback = function(val)
		print("Speed:", val)
	end,
})

Section:AddButton({
	Text     = "Reset",
	Variant  = "primary",
	Callback = function()
		Enabled:Set(false)
		Speed:Set(1)
		Window:Notify({ Title = "Reset", Message = "Settings restored.", Type = "success" })
	end,
})
```

See [`example.lua`](./example.lua) for a full script covering all tabs, widgets, 3D ESP Preview, Liquid Glass, Cursor Glow customization, and Configs.

## API Reference

### Window
| Method | Description |
| :--- | :--- |
| `Ketamine:CreateWindow(opts)` | Creates the window (`Title`, `Width`, `Height`, `ToggleKey`, `Theme` = name or table, `Accent`, `LiquidGlass`, `CursorGlow`, `CursorGlowSize`, `CursorGlowIntensity`, `CursorGlowSpeed`, `CursorGlowColor`, `Watermark`, `AutoScale` = true, `MobileButton`, `AutoLoad`, `ConfigFolder`, `SkipLoading`) |
| `Ketamine.Themes` | Built-in theme tables (`Obsidian`, `Midnight`, `Graphite`); add your own and pass its name |
| `Window:AddTab(name, icon)` | Adds a left-sidebar tab. Built-in icons: `sliders`, `eye`, `zap`, `palette`, `folder`, `search`, `terminal`, `chevron`, `check`, `minus`, `close`, or any custom `rbxassetid://...` |
| `Window:Toggle(state?)` | Smoothly opens/closes the UI (bound to `K` by default, ignored while typing in textboxes) |
| `Window:SetToggleKey(keyCode)` | Updates the open/close keybind and sidebar badge |
| `Window:SetAccent(color3)` | Recolors the entire UI live |
| `Window:SetLiquidGlass(bool)` | Toggles Liquid Glass frosted refraction & rim highlights |
| `Window:SetCursorGlow(bool)` | Enables or disables the mouse-tracking spotlight |
| `Window:SetCursorGlowSyncAccent(bool)` | Syncs glow color to UI accent or uses custom color |
| `Window:SetCursorGlowColor(color3)` | Sets custom glow color |
| `Window:SetCursorGlowSize(px)` | Sets glow diameter (`80`–`420`) |
| `Window:SetCursorGlowIntensity(mult)` | Sets glow brightness multiplier (`0.1`–`2.5`) |
| `Window:SetCursorGlowSpeed(speed)` | Sets exponential follow stiffness (`2`–`30`) |
| `Window:SetScale(scale)` | Scales the UI (`0.5`–`1.30`); disables auto-scale |
| `Window:SetBackdropOpacity(alpha)` | Adjusts shell/card opacity (`0.40`–`1.00`) |
| `Window:Notify(opts)` | Shows a bottom-right toast (`Title`, `Message`, `Duration` = 4, `Type = "accent" \| "success" \| "warning" \| "danger"`, `Force`). Returns `{ Dismiss = function }`. Hover pauses the timer; click dismisses |
| `Window.Silent = bool` | Suppresses all toasts while `true` (pass `Force = true` to `Notify` to override) |
| `Window:Dialog(opts)` | Modal dialog (`Title`, `Content`, `Buttons = { { Text, Variant, Callback } }`, `Dismissible` = true, `OnClose(result)`). Returns `{ Close = function }` |
| `Window:SetWatermark(text \| true \| false)` | Shows/hides the top-right title · fps · clock pill |
| `Window:SelectTab(nameOrIndex)` | Switches tabs with the page transition |
| `Window:GetFlag(name)` / `SetFlag(name, value)` | Read or set any flagged widget |
| `Window:SaveConfig(name)` / `LoadConfig(name)` / `ListConfigs()` | Config profiles without the Configs tab |
| `Window:BuildConfigTab(tab)` | Populates a tab with the full Save/Load/Delete/JSON Config Manager |
| `Window:ExportConfig()` / `ImportConfig(json)` | Exports or imports all flagged widgets as JSON |
| `Window:Destroy()` | Disconnects all hooks and removes the UI cleanly |

### Sections & Widgets
Create sections with `Tab:AddSection(title, "left" | "right", { Collapsible, Collapsed, Tooltip })`. Every interactive widget supports `Flag = "unique.key"` for automatic config persistence, `Tooltip = "text"`, and returns an object with `:Get()` and `:Set(value)`.

* `Section:AddCheckbox(opts)` / `Section:AddToggle(opts)` — `{ Text, Description, Default, Flag, Callback }`
* `Section:AddSlider(opts)` — `{ Text, Min, Max, Default, Step, Suffix, Flag, Callback }`
* `Section:AddButton(opts)` — `{ Text, Variant = "primary" | "secondary" | "danger", Callback }` (`:SetText(str)`, `:Fire()`)
* `Section:AddTextbox(opts)` — `{ Text, Placeholder, Default, Numeric, Flag, Callback }`
* `Section:AddDropdown(opts)` — `{ Text, Options, Default, Multi, Flag, Callback }` (`:SetOptions(tbl)`)
* `Section:AddKeybind(opts)` — `{ Text, Default, Flag, Callback }` (`Callback(keyCode)` fires when the bind changes; click the chip, press a key, `Esc` or click away to cancel)
* `Section:AddColorWheel(opts)` / `Section:AddColorPicker(opts)` — `{ Text, Default, Expanded, Flag, Callback }` (`:GetHex()`)
* `Section:AddLabel(text | { Text, Color, RichText })` (`:Set(text)`)
* `Section:AddParagraph({ Title, Content })` (`:Set(title, content)`)
* `Section:AddDivider(caption?)`
* `Section:AddProgressBar({ Text, Min, Max, Default, Suffix, Color })` (`:Set(value)`, `:SetText(text)`)
* `Section:AddSegmented({ Text, Options, Default, Flag, Callback })`
* `Section:AddESPPreview(opts)` — `{ Height, Color, ChamsColor, LockColor }` (`:Set(key, value)`, `:SetState(tbl)`, `:Refresh()`, `:RegisterLayer(id, fn)`, `:UnregisterLayer(id)`, `:ReloadAvatar()`)

### Integrating Custom ESP Layers into the 3D Preview

Use `Preview:RegisterLayer(id, fn)` to draw any custom 2D or 3D ESP element directly onto the live rotating 3D `LocalPlayer` avatar:

```lua
Preview:RegisterLayer("MyCustomESP", function(layerFrame, rig, state, avatarModel)
	-- `rig` contains live 3D->2D projected Vector2 positions:
	-- rig.Head, rig.Neck, rig.Torso, rig.Pelvis,
	-- rig.LeftShoulder, rig.LeftElbow, rig.LeftHand,
	-- rig.RightShoulder, rig.RightElbow, rig.RightHand,
	-- rig.LeftHip, rig.LeftKnee, rig.LeftFoot,
	-- rig.RightHip, rig.RightKnee, rig.RightFoot,
	-- rig.Bounds = { X, Y, W, H }
	-- Joints are nil until the avatar has loaded (or if the rig lacks that part),
	-- so check before use. A layer that errors is warned about once and skipped.
	if not rig.Head then return end
end)
```

## Changelog

**v3.3.0**
* New widgets: Label, Paragraph, Divider, Progress Bar, Segmented control; collapsible sections; tooltips on any widget
* Dialogs, watermark, mobile toggle button, auto-scale for small screens
* Themes (`Obsidian`, `Midnight`, `Graphite`, custom), `Accent` option, flag/config API, `AutoLoad`, `SelectTab`
* Motion: tab page transitions, button press, dialog scale-in, section collapse
* Fixes: cursor glow centring (top-bar inset), ESP box no longer cut off in narrow columns

**v3.2.0**
* Skeletal-formula logo, Clinical Mint default accent, top accent hairline, molecule watermark
* Rebuilt toast notifications (type badges, motion, hover/dismiss, `warning` type, `Dismiss()` handle)
* UI pass: higher-contrast text (nothing below 11px), compact sidebar header, solid primary buttons and toggles, aligned sliders, neutral window controls
* Fixes: config filename pattern, cursor glow and color wheel inset offsets, real-time animation with Smooth Interpolation off, ESP preview at UI scale ≠ 1, slider float noise, keybind listening, multi-dropdown `Set`, `Window.Silent`

## License

[MIT](./LICENSE)
