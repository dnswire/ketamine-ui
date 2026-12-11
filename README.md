# Ketamine UI

A lightweight, self-contained **Roblox Luau** UI framework featuring a monochrome obsidian aesthetic, optional **Liquid Glass** translucency, a procedural **IUPAC Ketamine (`C₁₃H₁₆ClNO`)** chemical structure logo, a live **3D `LocalPlayer` Avatar ESP Preview**, a customizable **Cursor Glow**, and a built-in **JSON/Disk Config Manager**.

## Features

* **Single-Loop Architecture** — All animations, transitions, cursor glow tracking, and 3D ESP projections run inside one unified `RunService.RenderStepped` loop with clean automatic teardown.
* **Native High-DPI Rendering** — Zero `CanvasGroup` downscaling blur and zero `UIScale` open/close text reflow; uses Roblox's modern `BuilderSans` and `RobotoMono` typefaces with integer sizing.
* **Monochrome Obsidian + Liquid Glass** — Neutral monochrome palette by default with live accent recoloring and a toggleable Liquid Glass mode (frosted translucent surfaces, `135°` specular sheen, and luminous rim gradients).
* **High-Detail Molecular Branding** — Procedural 2D skeletal structure of `2-(2-chlorophenyl)-2-(methylamino)cyclohexan-1-one` with benzene aromatic resonance, chiral wedge bond, chiral center orbital ring, and startup splash screen.
* **Left-Side Navigation & Hidden Scrollbars** — Crisp Lucide vector icons, live top-bar widget search filter, smooth dragging, and invisible scrollbars with full wheel/touch scrolling.
* **Live 3D Avatar ESP Preview** — Clones `Players.LocalPlayer`'s actual 3D character into a lit `ViewportFrame` (`WorldModel`) with 360° drag-to-orbit, real-time 3D-to-2D projected R15/R6 Skeleton, Corner/Full Box, Box Fill, 3D ForceField Chams, Health/Armor bars, Name/Weapon/Distance, Flags, Tracer, and an extensible `Preview:RegisterLayer(id, fn)` API.
* **Customizable Cursor Glow** — 22-ring Gaussian-feathered spotlight centered with `GuiService:GetGuiInset()`, configurable color, accent-sync, radius, intensity, and follow smoothness.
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
| `Ketamine:CreateWindow(opts)` | Creates the window (`Title`, `Width`, `Height`, `ToggleKey`, `LiquidGlass`, `CursorGlow`, `CursorGlowSize`, `CursorGlowIntensity`, `CursorGlowSpeed`, `CursorGlowColor`, `ConfigFolder`, `SkipLoading`, `Theme`) |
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
| `Window:SetScale(scale)` | Scales the UI (`0.75`–`1.30`) |
| `Window:SetBackdropOpacity(alpha)` | Adjusts shell/card opacity (`0.40`–`1.00`) |
| `Window:Notify(opts)` | Displays a bottom-right toast (`Title`, `Message`, `Duration`, `Type = "accent" \| "success" \| "danger"`) |
| `Window.Silent = bool` | Suppresses all toasts while `true` (pass `Force = true` to `Notify` to override) |
| `Window:BuildConfigTab(tab)` | Populates a tab with the full Save/Load/Delete/JSON Config Manager |
| `Window:ExportConfig()` / `ImportConfig(json)` | Exports or imports all flagged widgets as JSON |
| `Window:Destroy()` | Disconnects all hooks and removes the UI cleanly |

### Sections & Widgets
Create sections with `Tab:AddSection(title, "left" | "right")`. Every interactive widget supports `Flag = "unique.key"` for automatic config persistence and returns an object with `:Get()` and `:Set(value)`.

* `Section:AddCheckbox(opts)` / `Section:AddToggle(opts)` — `{ Text, Description, Default, Flag, Callback }`
* `Section:AddSlider(opts)` — `{ Text, Min, Max, Default, Step, Suffix, Flag, Callback }`
* `Section:AddButton(opts)` — `{ Text, Variant = "primary" | "secondary" | "danger", Callback }` (`:SetText(str)`, `:Fire()`)
* `Section:AddTextbox(opts)` — `{ Text, Placeholder, Default, Numeric, Flag, Callback }`
* `Section:AddDropdown(opts)` — `{ Text, Options, Default, Multi, Flag, Callback }` (`:SetOptions(tbl)`)
* `Section:AddKeybind(opts)` — `{ Text, Default, Flag, Callback }`
* `Section:AddColorWheel(opts)` / `Section:AddColorPicker(opts)` — `{ Text, Default, Expanded, Flag, Callback }` (`:GetHex()`)
* `Section:AddESPPreview(opts)` — `{ Height, Color, ChamsColor, LockColor }`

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
end)
```

## License

[MIT](./LICENSE)
