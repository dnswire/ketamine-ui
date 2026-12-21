# Ketamine UI

A self-contained UI library for **Roblox Luau**. One `loadstring` gives you a polished, animated window with a sidebar, two-column settings pages, a full set of widgets, notifications, dialogs, themes, saved configs and a live 3D ESP preview.

```text
┌────────────┬──────────────────────────────────────────┐
│  Logo      │  Page title                  Search  – × │
│            ├────────────────────┬─────────────────────┤
│  Tab 1     │  Section           │  Section            │
│  Tab 2     │   toggle  slider   │   dropdown  input   │
│  Tab 3     │   button  ...      │   keybind   ...     │
│            │                    │                     │
│  Toggle  K │                    │                     │
└────────────┴────────────────────┴─────────────────────┘
```

---

## Contents

1. [Quick start](#quick-start)
2. [How it fits together](#how-it-fits-together)
3. [Creating the window](#creating-the-window)
4. [Tabs and sections](#tabs-and-sections)
5. [Widgets](#widgets)
6. [Notifications, dialogs and tooltips](#notifications-dialogs-and-tooltips)
7. [Themes and appearance](#themes-and-appearance)
   * [Fonts](#fonts)
8. [Saving settings (flags and configs)](#saving-settings-flags-and-configs)
9. [3D ESP preview](#3d-esp-preview)
10. [Mobile and small screens](#mobile-and-small-screens)
11. [Access keys](#access-keys)
12. [Troubleshooting](#troubleshooting)
13. [API reference](#api-reference)
14. [Changelog](#changelog)

---

## Quick start

Ketamine UI loads through a key loader: you need an access key from the owner. Run this, paste your key into the key window, and press **Continue**. Once the key is accepted, the Ketamine loading animation plays into your UI:

```lua
local Ketamine = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/dnswire/ketamine-ui/main/loader.lua"
))()

local Window = Ketamine:CreateWindow({ Title = "My Script" })

local Main = Window:AddTab("Main", "sliders")
local Section = Main:AddSection("Player", "left")

Section:AddToggle({
	Text     = "Infinite Jump",
	Default  = false,
	Callback = function(on)
		print("Infinite jump:", on)
	end,
})

Section:AddSlider({
	Text     = "WalkSpeed",
	Min      = 16,
	Max      = 100,
	Default  = 16,
	Callback = function(value)
		local humanoid = game.Players.LocalPlayer.Character
			and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid.WalkSpeed = value end
	end,
})

Window:Notify({ Title = "Loaded", Message = "Press K to hide or show the menu.", Type = "success" })
```

You'll see a short splash, then the window. Press **K** to hide and show it. Drag it by the top bar or the logo.

For a script that uses every feature, see [`example.lua`](./example.lua). To record a preview video, run [`showcase.lua`](./showcase.lua): it builds a demo window and plays an ~95-second tour of the animations by itself (set `PACE` to slow it down, `LOOP` to repeat).

---

## How it fits together

The library is built from four layers:

| Layer | What it is | Created with |
| :--- | :--- | :--- |
| **Window** | The whole UI, with its sidebar and top bar | `Ketamine:CreateWindow(options)` |
| **Tab** | A page, listed in the sidebar | `Window:AddTab(name, icon)` |
| **Section** | A card on a page, in the left or right column | `Tab:AddSection(title, "left" or "right")` |
| **Widget** | A control inside a section (toggle, slider, ...) | `Section:AddToggle({...})` and friends |

Every widget is created from a table of options and returns an object you can keep:

```lua
local Speed = Section:AddSlider({ Text = "Speed", Min = 1, Max = 10, Default = 5 })

print(Speed:Get())  -- 5
Speed:Set(8)        -- moves the slider and runs its Callback
```

Three options work on almost every widget:

* **`Callback`** runs when the user changes the value. It receives the new value.
* **`Flag = "some.unique.name"`** registers the widget for [saving and loading](#saving-settings-flags-and-configs).
* **`Tooltip = "text"`** adds a small info icon after the widget's label; hovering the icon shows the hint. Use it only where a setting needs explaining.

---

## Creating the window

```lua
local Window = Ketamine:CreateWindow({
	Title        = "Ketamine",
	ToggleKey    = Enum.KeyCode.K,
	Theme        = "Obsidian",
	Watermark    = true,
	ConfigFolder = "MyScriptConfigs",
})
```

Every option is optional:

| Option | Default | What it does |
| :--- | :--- | :--- |
| `Title` | `"Ketamine"` | Name shown in the sidebar and watermark |
| `Width`, `Height` | `780`, `540` | Window size in pixels |
| `ToggleKey` | `Enum.KeyCode.K` | Key that hides and shows the window (ignored while typing in a text box) |
| `Theme` | `"Obsidian"` | `"Obsidian"`, `"Midnight"`, `"Graphite"`, or a table of colors (see [Themes](#themes-and-appearance)) |
| `Accent` | indigo `#9197FF` in the default theme | A `Color3` to override only the accent color |
| `Font` | `"Builder Sans"` | Interface font (see [Fonts](#fonts)) |
| `MonoFont` | `"Roboto Mono"` | Code font for numbers, keybinds and the watermark |
| `LiquidGlass` | `false` | Cool-tinted surfaces with a subtle rim |
| `CursorGlow` | `true` | Soft light that follows the mouse over the window |
| `CursorGlowColor` | accent | Glow color when not synced to the accent |
| `CursorGlowSize` | `220` | Glow diameter in pixels (`80`–`420`) |
| `CursorGlowIntensity` | `1` | Glow brightness (`0.1`–`2.5`) |
| `CursorGlowSpeed` | `11` | How tightly the glow follows the mouse (`2`–`30`) |
| `Watermark` | off | `true` or a text string: a top-right pill with title, FPS and time |
| `AutoScale` | `true` | Shrinks the window to fit small screens |
| `MenuCursor` | `true` | Release a locked mouse while the menu is visible. Draw a small high-contrast pointer when the native icon is hidden. |
| `MobileButton` | automatic | Floating open/close button; on by default for touch-only devices |
| `AutoLoad` | none | Name of a saved config to apply on start |
| `ConfigFolder` | `"KetamineConfigs"` | Folder for saved configs |
| `SkipLoading` | `false` | Skip the splash screen |
| `KeybindList` | `false` | On-screen list of keybinds that have a `Mode` |
| `Resizable` | `true` | Drag the bottom-right corner to resize (minimum 640×420) |

Running a script again automatically closes the previous window, so you never end up with two.

---

## Tabs and sections

```lua
local Combat  = Window:AddTab("Combat", "zap")
local Visuals = Window:AddTab("Visuals", "eye")

local Aim   = Combat:AddSection("Aim", "left")
local Extra = Combat:AddSection("Extra", "right", {
	Collapsible = true,   -- click the header to fold it
	Collapsed   = false,  -- start open or closed
	Tooltip     = "Rarely used settings",
})
```

* **Tab icons:** built-in [Tabler](https://molto.pages.dev/icons/#tabler) icons: `adjustments-horizontal` (or `sliders`), `eye`, `bolt` (or `zap`), `palette`, `folder`, `search`, `terminal-2` (or `terminal`), `settings`, `code`, `keyboard`, `typography`, `sparkles`. You can also pass any `"rbxassetid://..."` image.
* **Columns:** sections stack top to bottom in their column. Use `"left"` and `"right"` to balance the page.
* **Switching tabs from code:** `Window:SelectTab("Visuals")` or `Window:SelectTab(2)`.
* **Folding from code:** `Section:SetCollapsed(true)` / `Section:IsCollapsed()` (collapsible sections only).
* Click Search or press **Ctrl/⌘ K** while the menu is open. Search matches tab names, sections and controls. Use the arrow keys and Enter to jump to a result, or Escape to dismiss the list.
* Open **•••** for Favorites, the last 30 notifications, Undo, Redo, live theme presets, compact spacing and widget editing.
* Right-click a control to pin it. Editable values support reset. Toggle shortcuts work while the window is open. The color menu offers hex copying, 12 saved colors and 12 recent colors.
* In Edit widgets mode, drag the watermark or keybind list to reposition it. Drag the lower right to resize. Move near a screen edge to snap. Press Escape or choose Finish editing widgets when done.
* Ctrl/⌘ Z and Ctrl/⌘ Shift Z undo and redo value changes while no text field is focused. The history holds 60 edits per window and clears on import. Restoring a value runs its normal callback. History cannot reverse external effects of callbacks.

### Shared control methods

Use `:SetVisible(bool)`, `:SetDisabled(bool)`, `:SetTooltip(text)` and `:Destroy()` on controls. `:Reset()` restores the initial value on editable controls. Pass `History = false` to exclude a field from undo. Use `EnabledWhen = function(window) return window:GetFlag("feature.enabled") == true end` for dependent settings. Disabled inputs retain their values. Assign unique flags for stable Favorites across label changes.

`Window:SetCompact(true)` reduces row gaps and card insets. `Window:Undo()` and `Window:Redo()` return false if no edit is available.

---

## Widgets

### Toggle

An on/off switch. `AddCheckbox` is the same thing.

```lua
local Enabled = Section:AddToggle({
	Text        = "Enable ESP",
	Description = "Optional second line of text",
	Default     = true,
	Flag        = "esp.enabled",
	Callback    = function(on) end,
})
```

Returns `:Get()` → `boolean` and `:Set(boolean)`.

### Slider

```lua
local Fov = Section:AddSlider({
	Text     = "Field of View",
	Min      = 30,
	Max      = 120,
	Default  = 90,
	Step     = 1,      -- use 0.1, 0.25, ... for decimals
	Suffix   = "°",    -- shown after the number
	Flag     = "aim.fov",
	Callback = function(value) end,
})
```

Click the number to type a value without its suffix. Press Enter or click away to commit. Values clamp to the slider limits and snap to `Step`. Invalid input restores the previous value. The thumb and fill move together. Returns `:Get()` → `number` and `:Set(number)`.

#### Range slider

```lua
local range = Section:AddRangeSlider({
    Text = "Sample range", Min = 0, Max = 100, Step = 1,
    Default = {25, 75}, Flag = "sample.range",
})
range:Set({30, 90})
```

Drag the nearest handle or click the readout and type two numbers separated by a comma. `:Get()` and the callback receive an ordered pair in a table. Both numbers clamp and snap independently.

### Button

```lua
local Btn = Section:AddButton({
	Text     = "Teleport",
	Variant  = "primary",  -- "primary" (filled), "secondary" (default) or "danger"
	Callback = function() end,
})
```

Returns `:SetText(text)` and `:Fire()`, which runs the callback from code.

### Text input

```lua
local Name = Section:AddTextbox({
	Text        = "Target name",
	Placeholder = "Type a username...",
	Default     = "",
	Numeric     = false,   -- true only accepts numbers
	Flag        = "target.name",
	Callback    = function(text) end,  -- runs when the box loses focus with a new value
})
```

Returns `:Get()` → `string` and `:Set(string)`.

### Dropdown

```lua
local Mode = Section:AddDropdown({
	Text     = "Mode",
	Options  = { "Legit", "Rage", "Off" },
	Default  = "Legit",
	Flag     = "aim.mode",
	Callback = function(choice) end,
})

local Targets = Section:AddDropdown({
	Text     = "Targets",
	Options  = { "Players", "NPCs", "Visible Only" },
	Multi    = true,                          -- pick several
	Default  = { "Players", "Visible Only" },
	Callback = function(list) print(table.concat(list, ", ")) end,
})
```

Lists with more than 8 options get a search box automatically (force it with `Searchable = true` or turn it off with `Searchable = false`); `:SetSearch(text)` fills it from code.

Single dropdowns return a string; multi dropdowns return a list. Use `:SetOptions(newList)` to change the choices later, and `:SetOpen(true / false)` to open or close the list from code.

### Segmented control

A row of choices with a sliding highlight. It works like a single dropdown, but every option is visible at once.

```lua
local Speed = Section:AddSegmented({
	Text     = "Speed",
	Options  = { "Slow", "Normal", "Fast" },
	Default  = "Normal",
	Flag     = "move.preset",
	Callback = function(choice) end,
})
```

### Keybind

Lets the user pick a key. Click the key box, then press a key. `Esc` or clicking elsewhere cancels.

```lua
local FlyKey = Section:AddKeybind({
	Text     = "Fly key",
	Default  = Enum.KeyCode.F,
	Flag     = "keys.fly",
	Callback = function(keyCode) print("Rebound to", keyCode.Name) end,
})
```

The callback runs when the **binding changes**, not when the key is pressed. To act on the key, read the current binding:

```lua
game:GetService("UserInputService").InputBegan:Connect(function(input, typing)
	if not typing and input.KeyCode == FlyKey:Get() then
		-- toggle flying
	end
end)
```

To let users rebind the menu key itself, call `Window:SetToggleKey(keyCode)` from the callback.

#### Keybind modes

Give a keybind a `Mode` and it does something when pressed, with no extra input code:

```lua
local Fly = Section:AddKeybind({
	Text    = "Fly",
	Default = Enum.KeyCode.F,
	Mode    = "Toggle",                -- "Toggle", "Hold" or "Always"
	Pressed = function(on) print("Fly:", on) end,
})

print(Fly:GetState())   -- true while active
Fly:SetState(false)     -- change it from code
```

* **Toggle:** each press flips it on or off.
* **Hold:** on while the key is held.
* **Always:** always on.

Keys are ignored while typing in a text box. Turn on `KeybindList = true` in `CreateWindow` (or call `Window:SetKeybindList(true)`) for an on-screen list of these binds that lights up the active ones.

### Color picker

```lua
local EspColor = Section:AddColorWheel({   -- AddColorPicker is the same
	Text     = "ESP color",
	Default  = Color3.fromRGB(94, 234, 212),  -- or a hex string like "#5EEAD4"
	Expanded = false,                          -- start folded
	Flag     = "esp.color",
	Callback = function(color, hex) end,
})
```

Returns `:Get()` → `Color3`, `:GetHex()` → `"#RRGGBB"` and `:Set(color or hex)`.

For the theme picker, use `SyncAccent = true` with a callback that calls `Window:SetAccent(color)`. Changes from the window update that picker's hex, RGB readout and preset selection without firing its callback again. Other pickers stay independent.

### Color swatches

Add a small color square to a toggle or label row with `:AddColor`. Clicking the square opens a compact color picker. Picking a preset, pressing Enter in the hex box, or clicking anywhere else folds it back into the square.

```lua
local Fov = Section:AddToggle({ Text = "FOV Circle", Flag = "aim.fov_circle" })

local FovColor = Fov:AddColor({
	Default  = Color3.fromRGB(255, 255, 255),  -- or "#FFFFFF"
	Flag     = "aim.fov_color",
	Callback = function(color, hex) print("FOV color:", hex) end,
})

-- Several colors on one row, e.g. fill and outline
local Ammo = Section:AddLabel("Ammo")
Ammo:AddColor({ Default = "#FBBF24" })
Ammo:AddColor({ Default = "#F43F5E" })
```

Each swatch returns `:Get()` → `Color3`, `:GetHex()`, `:Set(color or hex)`, and `:Open()` / `:Close()` to show or hide its picker from code. With a `Flag`, it's saved in configs like any other setting. The picker has a saturation/brightness square, a hue bar, a hex box and eight quick presets.

### Label and paragraph

```lua
local Status = Section:AddLabel("Status: idle")
Status:Set("Status: running")

Section:AddLabel({ Text = "<b>Bold</b> and <font color=\"#5EEAD4\">color</font>", RichText = true })

Section:AddParagraph({
	Title   = "How it works",
	Content = "Longer text wraps onto as many lines as it needs.",
})
```

### Divider

```lua
Section:AddDivider()              -- a plain line
Section:AddDivider("Advanced")    -- a line with a caption
```

### Progress bar

```lua
local Loading = Section:AddProgressBar({
	Text    = "Loading assets",
	Min     = 0,
	Max     = 100,
	Default = 0,
	Suffix  = "%",       -- or " MB", " items", ...
	-- Color = Color3.fromRGB(251, 191, 36),
})

Loading:Set(65)  -- the fill eases to the new value
```

---

## Notifications, dialogs and tooltips

### Notifications

```lua
Window:Notify({
	Title    = "Saved",
	Message  = "Your settings were written to disk.",
	Type     = "success",  -- "accent" (default), "success", "warning" or "danger"
	Duration = 4,          -- seconds
})
```

Notifications slide in at the bottom-right and stack up to four at a time. Hovering pauses the timer, and clicking dismisses. `Notify` returns a handle, so you can close one yourself:

```lua
local Pinned = Window:Notify({ Title = "Working...", Duration = 3600 })
-- later
Pinned.Dismiss()
```

Set `Window.Silent = true` to mute all notifications. Pass `Force = true` to show one anyway.

### Dialogs

A pop-up that dims the screen and waits for a choice:

```lua
Window:Dialog({
	Title   = "Unload?",
	Content = "This closes the menu.",
	Buttons = {
		{ Text = "Cancel" },
		{ Text = "Unload", Variant = "danger", Callback = function() Window:Destroy() end },
	},
	Dismissible = true,  -- clicking the dark backdrop closes it
	OnClose = function(pressed) print("Closed with", pressed) end,
})
```

Button variants are `"primary"`, `"secondary"` and `"danger"`. By default the last button is primary.

### Tooltips

Add `Tooltip = "..."` to any widget or to `AddSection`'s options. An info icon appears right after the label, and the hint fades in when the user hovers it. Widgets without a label, like buttons, show the hint when hovering the widget itself. Keep tooltips for settings that need explaining; most don't.

---

## Themes and appearance

### Built-in themes

```lua
Ketamine:CreateWindow({ Theme = "Midnight" })   -- "Obsidian" (default), "Midnight", "Graphite"
Ketamine:CreateWindow({ Accent = Color3.fromRGB(167, 139, 250) })  -- only change the accent
```

### Custom themes

Pass a table with only the colors you want to change:

```lua
Ketamine:CreateWindow({
	Theme = {
		Shell  = Color3.fromRGB(12, 10, 16),
		Card   = Color3.fromRGB(22, 18, 30),
		Accent = Color3.fromRGB(244, 114, 182),
	},
})
```

You can also register it once and refer to it by name:

```lua
Ketamine.Themes.Rose = { Accent = Color3.fromRGB(244, 114, 182) }
Ketamine:CreateWindow({ Theme = "Rose" })
```

**Theme keys:**
* **Surfaces:** `Shell`, `Sidebar`, `Card`, `Input`, `Elevated`, `Hover`, `NavActive`
* **Borders:** `BorderSubtle`, `BorderDefault`, `NavBorder`
* **Accent and status:** `Accent`, `AccentDeep`, `Success`, `Warning`, `Danger`, `DangerText`, `DangerBg`, `DangerBorder`
* **Text:** `TextPrimary`, `TextSecondary`, `TextMuted`
* **Fonts:** `FontRegular`, `FontMedium`, `FontSemiBold`, `FontMono`
* **Animation:** `AnimSpeed`

The quick menu switches surface colors and accent presets live. Indigo, Obsidian, Arctic, Rose, Midnight and Graphite are available. The Obsidian quick preset uses a platinum accent. Creating a window without an explicit accent keeps the indigo default. Custom theme tables still apply at construction.

### Fonts

Ketamine uses two fonts: an **interface font** for labels and buttons, and a **code font** (monospace) for numbers, keybinds and the watermark. Set them when creating the window, or change them live:

```lua
local Window = Ketamine:CreateWindow({
	Font     = "Ubuntu",       -- interface font
	MonoFont = "Inconsolata",  -- code font
})

Window:SetFont("Gotham")           -- every label switches immediately
Window:SetMonoFont("Roboto Mono")
```

**Built-in presets** (always available):
* **Interface:** `Builder Sans` (default), `Gotham`, `Source Sans`, `Roboto`, `Ubuntu`, `Nunito`, `Arimo`, `Titillium Web`, `Josefin Sans`, `Jura`, `Michroma`
* **Code:** `Roboto Mono` (default), `Inconsolata`

You can also pass any `Enum.Font` (`Enum.Font.Code`), a `Font` object (`Font.new(...)`), or a font asset ID.

#### Coding fonts like JetBrains Mono or Fira Code

Roblox can only draw fonts that Roblox hosts: its built-in fonts, plus fonts in the [Creator Store font library](https://create.roblox.com/store/fonts). It can't load a `.ttf` file from the internet. If a font you want is in the Creator Store:

1. Open its page on create.roblox.com. The long number in the address bar is its asset ID.
2. Use that number directly, or register a friendly name once:

```lua
Ketamine.Fonts["JetBrains Mono"] = 1234567890  -- replace with the real asset ID

local Window = Ketamine:CreateWindow({ MonoFont = "JetBrains Mono" })
-- or later: Window:SetMonoFont("JetBrains Mono")
```

`SetFont` and `SetMonoFont` return `false` and leave the font unchanged if they don't recognize the name. If an asset ID doesn't point to a font, Roblox shows its fallback font instead.

### Changing the look while running

| Call | Effect |
| :--- | :--- |
| `Window:SetAccent(color3)` | Recolors every accent element live |
| `Window:SetLiquidGlass(bool)` | Switch between tinted glass and opaque obsidian |
| `Window:SetScale(number)` | Set an explicit scale from `0.5` to `1.3` and turn off auto-fit |
| `Window:SetBackdropOpacity(number)` | Glass opacity setting, clamped to `0.4`–`1` |
| `Window.SmoothMotion = bool` | Turn animations off for instant changes |
| `Window:SetCursorGlow(bool)` | Cursor glow on or off |
| `Window:SetCursorGlowSyncAccent(bool)` | Glow follows the accent color, or uses its own |
| `Window:SetCursorGlowColor(color3)` | Glow color |
| `Window:SetCursorGlowSize(px)` | Glow size |
| `Window:SetCursorGlowIntensity(number)` | Glow brightness |
| `Window:SetCursorGlowSpeed(number)` | Glow follow speed |
| `Window:SetWatermark(text or true/false)` | Show, rename or hide the watermark |
| `Window:SetFont(font)` | Interface font, live |
| `Window:SetMonoFont(font)` | Code font, live |

#### Liquid Glass

Notifications, the watermark, keybind list, dialogs, tooltips and the floating color picker share the glass setting. They fade independently of the main menu. Scrollbars brighten while scrolling and dim at rest.

The ScreenGui simulates dark glass with a cool gradient, a soft shadow and a thin directional rim. The rim and top highlight respond to pointer movement when motion is enabled. There is no scene sampling, optical refraction or global blur.

The opacity control adjusts a dark base. With the default theme, shell transparency is `0.25 × (1 − setting) / 0.60` for settings clamped to 0.40–1.00. At 50%, 76% and 100% the shell is about 79%, 90% and 100% opaque respectively. The header shares the shell and the sidebar stays opaque. At 50%, cards are about 93% opaque over the shell, so about 1.4% of the scene reaches their backgrounds. Fields, switches, buttons and tracks use the same setting with lighter shading and smaller changes in transparency. Solid mode keeps the saved setting for the next time glass is enabled.

The example still stores `ui.opacity` as a percentage from 50 to 100 and divides it by 100 when calling the setter. Existing profiles need no conversion. Reduced motion disables decorative movement, including cursor glow and automatic preview rotation, while retaining the user's animation preference.

---

## Saving settings (flags and configs)

Give a widget a `Flag` and its value becomes part of the saved config:

```lua
Section:AddToggle({ Text = "ESP", Flag = "esp.enabled" })
Section:AddSlider({ Text = "FOV", Min = 30, Max = 120, Flag = "aim.fov" })
```

### Read and change flags from code

```lua
print(Window:GetFlag("aim.fov"))  -- current value
Window:SetFlag("aim.fov", 100)     -- moves the slider and runs its callback
```

### Save and load

```lua
Window:SaveConfig("legit")        -- writes every flagged value
Window:LoadConfig("legit")        -- applies them again
print(Window:ListConfigs())       -- { "default", "legit", ... }

Ketamine:CreateWindow({ AutoLoad = "legit" })  -- load on start
```

### Built-in Configs tab

The profile status tracks the last loaded or saved profile, session-only or disk storage and unsaved edits. Save as new checks normalized filenames. Overwrite and Delete ask for confirmation. Direct API calls retain their previous behavior.

Exports include optional `favorites`, `colors`, `shortcuts`, `palette`, `compact` and `widgets` fields alongside `flags`. Older flags-only profiles remain readable. Recent colors, notifications and undo history are session-only.

One line adds a full manager with save, load, overwrite, delete, JSON import/export and copy to clipboard:

```lua
Window:BuildConfigTab(Window:AddTab("Configs", "folder"))
```

**Where configs are stored:** in your executor's workspace, as `<ConfigFolder>/<name>.json`. If your executor has no file functions (`writefile`, `readfile`, `isfile`, `listfiles`), configs are kept in memory and are lost when you leave the game.

For your own storage, `Window:ExportConfig()` returns a JSON string and `Window:ImportConfig(json)` applies one.

---

## 3D ESP preview

`AddESPPreview` shows your own avatar in 3D with ESP drawn over it, so users can see what each setting does before turning it on.

```lua
local Preview = Section:AddESPPreview({ Height = 316 })

Section:AddToggle({ Text = "Box", Default = true, Callback = function(v) Preview:Set("Box", v) end })
Section:AddDropdown({ Text = "Box Style", Options = { "Corners", "Full" }, Default = "Corners",
	Callback = function(v) Preview:Set("BoxStyle", v) end })
```

**Settings you can change with `Preview:Set(name, value)`:**
* **On/off switches:** `Enabled`, `Box`, `BoxFill`, `Chams`, `Skeleton`, `HealthBar`, `ArmorBar`, `NameTag`, `Distance`, `Weapon`, `Tracer`, `HeadDot`
* **Other values:** `BoxStyle` (`"Corners"` / `"Full"`), `Color`, `ChamsColor`, `Health`, `Armor`, `TargetName`, `WeaponName`, `DistMeters`

Change several at once with `Preview:SetState({ Box = false, Tracer = true })`. Drag the preview to rotate the avatar.

### Drawing your own ESP on the preview

```lua
Preview:RegisterLayer("MyCrosshair", function(layer, rig, state, avatarModel)
	-- layer: a Frame covering the preview; put your drawings in it
	-- rig: 2D screen points for the avatar's joints, plus rig.Bounds = { X, Y, W, H }
	--   Head, Neck, Torso, Pelvis, LeftShoulder, LeftElbow, LeftHand,
	--   RightShoulder, RightElbow, RightHand, LeftHip, LeftKnee, LeftFoot,
	--   RightHip, RightKnee, RightFoot
	-- state: the current preview settings (state.Enabled, state.Color, ...)
	if not rig.Head then return end   -- joints are missing until the avatar loads
	-- position a Frame at rig.Head.X, rig.Head.Y ...
end)
```

Your function runs every frame. If it errors, the library warns once in the console and keeps running. Call `Preview:Refresh()` after changing something your layer reads, `Preview:UnregisterLayer(id)` to remove it, and `Preview:ReloadAvatar()` to re-copy your character.

---

## Mobile and small screens

* **Auto-scale** fits the window to the available space until you call `SetScale` or pass `AutoScale = false`. At an explicit scale, a wide window can extend offscreen. Drag the header horizontally to reach either side. On short screens the header stays at the top and the columns scroll independently.
* **First-person menus** use a modal button and the real Roblox pointer. If the game hides the pointer, a non-interactive ring marks the click position. Hiding or destroying the menu or losing window focus releases the modal button and restores the prior mouse lock if the menu still controls it. The library leaves the camera and native icon visibility alone. Games that continuously recapture the mouse or handle clicks independently may need integration with their own menu system. Set `MenuCursor = false` if the host already manages the pointer.
* **Toggle button:** on touch-only devices, a floating logo button appears at the left edge. Tap it to open or close the menu, or drag it anywhere. Force it on or off with `MobileButton = true` or `MobileButton = false`.

---

## Access keys

The library isn't loaded straight from GitHub. `loader.lua` sends your key to the Ketamine auth server, which returns the library only for a valid key:

* **Key window:** with no key set, the loader opens a small window. Paste your key and press **Continue** (or Enter). Wrong, expired or revoked keys show the reason right there.
* **Remember this key** (on by default) saves it as `ketamine_key.txt` in your executor's folder, so next time the window checks it automatically.
* **Skip the window:** set `getgenv().KETAMINE_KEY = "KTM-..."` before loading. The window only opens if that key is rejected.
* **Only the key is sent.** Nothing about you or your game is collected.
* **Your executor needs a `request` function** (`request`, `http_request` or `syn.request`). `HttpGet` alone can't send the key.

| Message | Meaning |
| :--- | :--- |
| `That key isn't valid.` | The key is wrong |
| `That key has expired.` / `has been revoked.` | Ask the owner for a new key |
| `Too many attempts.` | Too many wrong keys from your connection; wait a minute |
| `Couldn't reach the server.` | No connection to the server; try again later |

**Discord-locked keys.** If your key is linked to a Discord account, the key window switches to **Verify with Discord** and copies the verification link to your clipboard. Open it, sign in with the Discord account the key is linked to, and the UI loads. A token saved as `ketamine_trust.txt` in your executor's folder skips the check for 24 hours. If someone else has your key, they can't get past this step.

## Troubleshooting

**The old UI still appears after an update.**
GitHub and some executors cache downloads for a few minutes. Add a throwaway query to the loader URL so every run gets a fresh copy:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/dnswire/ketamine-ui/main/loader.lua?v=" .. os.time()))()
```

Check what loaded with `print(Ketamine.Version)`. `example.lua` already does both and stops with a clear message if the library is too old.

**`invalid argument #1 to 'pairs' (table expected, got string)` in `CreateWindow`.**
You passed `Theme = "Name"` to a library older than v3.3. Load through the current loader as shown above.

**Nothing appears and there's no error.**
Make sure your script calls `Ketamine:CreateWindow(...)`, not only `loadstring`. Then wrap the setup to see any error:

```lua
local ok, err = xpcall(function()
	local Window = Ketamine:CreateWindow({ Title = "Test" })
	Window:AddTab("Main", "sliders"):AddSection("Test", "left"):AddToggle({ Text = "It works" })
end, debug.traceback)
print(ok and "window created" or err)
```

**The menu key does nothing.**
Keys are ignored while a text box has focus. Click away from any text box, then press the key. Check the key shown at the bottom of the sidebar.

---

## API reference

### Library

| Member | Description |
| :--- | :--- |
| `Ketamine:CreateWindow(options)` | Creates and returns the window ([options](#creating-the-window)) |
| `Ketamine.Themes` | Table of named themes |
| `Ketamine.Fonts` | Font presets; add your own by name |
| `Ketamine.Version` | Version string, e.g. `"3.9.1"` |

### Window

| Method | Description |
| :--- | :--- |
| `AddTab(name, icon)` | Adds a sidebar tab |
| `SelectTab(nameOrIndex)` | Switches to a tab |
| `Toggle(state?)` | Shows or hides the window |
| `SetToggleKey(keyCode)` | Changes the show/hide key |
| `Notify(options)` | Shows a notification, returns `{ Dismiss }` |
| `SetSize(width, height)` / `GetSize()` | Resize the window from code |
| `SetKeybindList(true or false)` | Show or hide the keybind list |
| `Dialog(options)` | Shows a dialog, returns `{ Close }` |
| `SetWatermark(text or true/false)` | Show, rename or hide the watermark pill |
| `SetFont(font)` / `SetMonoFont(font)` | Change the interface or code font live |
| `GetFlag(name)` / `SetFlag(name, value)` | Read or change a flagged widget |
| `SaveConfig(name)` / `LoadConfig(name)` / `ListConfigs()` | Config profiles |
| `ExportConfig()` / `ImportConfig(json)` | Configs as JSON |
| `BuildConfigTab(tab)` | Fills a tab with the config manager |
| `SetAccent`, `SetLiquidGlass`, `SetScale`, `SetBackdropOpacity`, `SetCursorGlow*` | See [Themes and appearance](#themes-and-appearance) |
| `Destroy()` | Removes the UI and disconnects everything |
| `Silent`, `SmoothMotion`, `Theme`, `Flags`, `Scale` | Fields you can read (or set, for `Silent` and `SmoothMotion`) |

### Tab

| Method | Description |
| :--- | :--- |
| `AddSection(title, "left" or "right", { Collapsible, Collapsed, Tooltip })` | Adds a section card (`SetCollapsed`, `IsCollapsed`) |
| `Select()` | Switches to this tab |

### Section

| Method | Key options | Returns |
| :--- | :--- | :--- |
| `AddToggle` / `AddCheckbox` | `Text`, `Description`, `Default`, `Flag`, `Callback` | `Get`, `Set`, `AddColor` |
| `AddSlider` | `Text`, `Min`, `Max`, `Default`, `Step`, `Suffix`, `Flag`, `Callback` | `Get`, `Set` |
| `AddRangeSlider` | `Text`, `Min`, `Max`, `Default = {low, high}`, `Step`, `Suffix`, `Flag`, `Callback` | `Get`, `Set` |
| `AddButton` | `Text`, `Variant`, `Callback` | `SetText`, `Fire` |
| `AddTextbox` | `Text`, `Placeholder`, `Default`, `Numeric`, `Flag`, `Callback` | `Get`, `Set` |
| `AddDropdown` | `Text`, `Options`, `Default`, `Multi`, `Searchable`, `Flag`, `Callback` | `Get`, `Set`, `SetOptions`, `SetOpen`, `SetSearch` |
| `AddSegmented` | `Text`, `Options`, `Default`, `Flag`, `Callback` | `Get`, `Set` |
| `AddKeybind` | `Text`, `Default`, `Mode`, `Pressed`, `Flag`, `Callback` | `Get`, `Set`, `GetState`, `SetState` |
| `AddColorWheel` / `AddColorPicker` | `Text`, `Default`, `Expanded`, `SyncAccent`, `Flag`, `Callback` | `Get`, `GetHex`, `Set` |
| `AddLabel` | `Text`, `Color`, `RichText` | `Get`, `Set`, `AddColor` |
| `AddParagraph` | `Title`, `Content` | `Get`, `Set(title, content)` |
| `AddDivider` | caption text | — |
| `AddProgressBar` | `Text`, `Min`, `Max`, `Default`, `Suffix`, `Color` | `Get`, `Set`, `SetText` |
| `AddESPPreview` | `Height`, `Color`, `ChamsColor`, `LockColor` | `Set`, `SetState`, `Refresh`, `RegisterLayer`, `UnregisterLayer`, `ReloadAvatar` |

All widgets also accept `Tooltip`.

`AddColor({ Default, Flag, Callback, Tooltip })` on a toggle or label adds a [color swatch](#color-swatches) and returns it (`Get`, `GetHex`, `Set`, `Open`, `Close`).

---

## Changelog

**v3.9.1**
* **Key loader:** `loader.lua` loads the library through an auth server that only serves valid access keys.
* **Attribution:** hidden built-in credit (`Ketamine.Credit`).

**v3.9.0**
* **Animations:** button click ripple, toggle knob stretch, an accent pill that glides between sidebar tabs, a slider value bubble, dropdown items that cascade in.
* **Keybind modes:** `Mode = "Toggle" | "Hold" | "Always"` with `Pressed(state)`, plus an on-screen keybind list (`KeybindList = true`).
* **Searchable dropdowns** (automatic above 8 options) and a **resizable window** (`SetSize`, corner grip).

**v3.8.0**
* **Showcase:** `showcase.lua` plays a self-running tour for recording preview videos.
* **Control from code:** `Section:SetCollapsed`, `Dropdown:SetOpen`, color swatch `:Open()` / `:Close()`.

**v3.7.0**
* **Logo:** drawn with anti-aliased `Path2D` lines (rings as closed shapes), so it stays clean at small sizes; the watermark shows the full ketamine formula again. Executors without `Path2D` fall back to the previous line drawing.
* **ESP preview:** removed the status flags (VISIBLE / ARMOR / MOVING) and the "3D · DRAG" badge.

**v3.6.0**
* **Icons:** all icons are now [Tabler](https://molto.pages.dev/icons/#tabler) icons; new names `settings`, `code`, `keyboard`, `typography`, `sparkles`.
* **Tooltips:** shown from an info icon after the label instead of the whole row.
* **Sizing:** buttons 30px tall, toggles 34×20 with matching 20px color swatches, key boxes centered, full-width notification countdown, logo lines at whole-pixel widths.

**v3.5.0**
* **Color swatches:** `Toggle:AddColor` / `Label:AddColor` put clickable color squares on a row. They open a compact picker (saturation/brightness, hue, hex, presets) that folds back on pick or outside click. Several per row, saved with `Flag`.

**v3.4.0**
* **Fonts:** `Font` and `MonoFont` options, live `SetFont` / `SetMonoFont`, built-in presets (including Roboto Mono and Inconsolata), and Creator Store fonts by asset ID through `Ketamine.Fonts`.

**v3.3.0**
* **New widgets:** Label, Paragraph, Divider, Progress Bar, Segmented control; collapsible sections; tooltips on everything.
* **Window features:** dialogs, watermark, mobile toggle button, auto-scale for small screens.
* **Customization:** themes (`Obsidian`, `Midnight`, `Graphite`, custom), `Accent` option, flag and config API, `AutoLoad`, `SelectTab`.
* **Motion:** tab page transitions, button press feedback, dialog scale-in, section collapse.
* **Visuals:** the logo is the exact ketamine skeletal formula; keybind boxes size to the key name.
* **Fixes:** cursor glow centering; ESP box no longer cut off in narrow columns.

**v3.2.0**
* Skeletal-formula logo with a draw-in on the splash, Clinical Mint accent, rebuilt notifications.

**v3.1.0**
* Readability and layout pass, plus many bug fixes (config filenames, slider precision, keybind listening, multi-dropdowns, ESP at non-default UI scale).

---

## License

[MIT](./LICENSE). You're free to use and modify Ketamine UI. If you build on it or ship a rebranded version, keep the copyright notice and the library's built-in credit (`Ketamine.Credit`).
