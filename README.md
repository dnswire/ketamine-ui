<div align="center">

**[Questions or feedback? Message me on Discord ↗](https://discord.com/users/742331658358882384)**

# Ketamine UI

**A two-column settings library for Roblox Luau**

`v3.9.1` &nbsp; · &nbsp; `Single file` &nbsp; · &nbsp; `MIT`

[Quick start](#quick-start) · [Shortcuts](#shortcuts) · [Widgets](#widgets) · [Themes](#themes-and-appearance) · [Profiles](#saving-settings-flags-and-configs) · [API](#api-reference) · [Troubleshooting](#troubleshooting)

</div>

---

Build a settings window with searchable tabs, collapsible cards and saved profiles. Start with the dark indigo theme or turn on Liquid Glass. Each column scrolls independently, so a preview can stay in view beside a long list of controls.

| Start here | What you get |
| --- | --- |
| [**source.lua**](./source.lua) | The complete library in one file |
| [**example.lua**](./example.lua) | Six tabs covering General, Visuals, Movement, Appearance, Extras and Configs |
| [**showcase.lua**](./showcase.lua) | A self-running tour for recording. Set `PACE` to adjust timing and `LOOP` to repeat. |

> [!NOTE]
> The quick start below changes only the interface. The full example also changes the local character’s movement settings and reapplies them after respawn.

## Quick start

### 1. Choose how to load the library

**Roblox Studio** · Create a ModuleScript named `Ketamine` in `ReplicatedStorage` and paste in the contents of [source.lua](./source.lua). In a LocalScript under `StarterPlayerScripts`, start with this line.

```lua
local Ketamine = require(game:GetService("ReplicatedStorage"):WaitForChild("Ketamine"))
```

**Direct GitHub import** · If your client environment provides both `game:HttpGet` and `loadstring`, use this alternative. The example and showcase use this approach.

```lua
local url = "https://raw.githubusercontent.com/dnswire/ketamine-ui/main/source.lua"
local Ketamine = loadstring(game:HttpGet(url))()
```

The URL follows `main`. To keep a reviewed version fixed, replace `main` in the URL with its full commit SHA.

### 2. Build your first window

Append this block to the same client script. It creates a working glass toggle, an editable opacity slider and a second tab for profiles.

```lua
local Window = Ketamine:CreateWindow({
    Title = "My interface",
    LiquidGlass = true,
    Watermark = true,
})
Window:SetBackdropOpacity(0.50)

local Main = Window:AddTab("Appearance", "palette")
local Section = Main:AddSection("Material", "left")
local Actions = Main:AddSection("Preview", "right")

Section:AddToggle({
    Text = "Liquid Glass",
    Flag = "ui.glass",
    Default = true,
    Callback = function(on)
        Window:SetLiquidGlass(on)
    end,
})

Section:AddSlider({
    Text = "Backdrop opacity",
    Flag = "ui.opacity",
    Min = 50, Max = 100, Step = 2, Default = 50, Suffix = "%",
    EnabledWhen = function(w) return w.LiquidGlass end,
    Callback = function(percent)
        Window:SetBackdropOpacity(percent / 100)
    end,
})

Actions:AddButton({
    Text = "Show notification",
    Variant = "primary",
    Callback = function()
        Window:Notify({ Title = "Preview", Message = "The interface is ready." })
    end,
})

Window:BuildConfigTab(Window:AddTab("Configs", "folder"))
```

### 3. Try it

Click **50%**, type `80` and press <kbd>Enter</kbd>. Turn **Liquid Glass** off and back on. The slider dims in solid mode and keeps the value you entered. Choose **Show notification** to see the same material on a floating card.

## Shortcuts

| Action | Windows | macOS |
| --- | --- | --- |
| Hide or show the window | <kbd>K</kbd> | <kbd>K</kbd> |
| Search from an open window | <kbd>Ctrl</kbd> + <kbd>K</kbd> | <kbd>⌘</kbd> + <kbd>K</kbd> |
| Move through results | <kbd>↑</kbd> / <kbd>↓</kbd> | <kbd>↑</kbd> / <kbd>↓</kbd> |
| Jump to the selected control | <kbd>Enter</kbd> | <kbd>Return</kbd> |
| Undo a value change | <kbd>Ctrl</kbd> + <kbd>Z</kbd> | <kbd>⌘</kbd> + <kbd>Z</kbd> |
| Redo a value change | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>Z</kbd> | <kbd>⌘</kbd> + <kbd>Shift</kbd> + <kbd>Z</kbd> |
| Dismiss the menu or finish widget editing | <kbd>Esc</kbd> | <kbd>Esc</kbd> |

Search matches tab names, section titles and settings. Selecting a result opens its tab, expands a folded section and scrolls to the control. While typing, the text field handles normal editing shortcuts.

### Quick actions

Open **•••** beside Search to find these tools.

| Tool | How to use it |
| --- | --- |
| **Favorites** | Right-click a control and choose **Pin to favorites**. Use the same menu to unpin it or reset an editable value. |
| **Notifications** | Reopen one of the last 30 messages to read the full text. |
| **Undo / Redo** | Revisit up to 60 value edits. A continuous drag counts as one edit. Importing a profile clears history. |
| **Theme presets** | Switch palettes without rebuilding the window. |
| **Compact spacing** | Fit more controls in a card while keeping text the same size. |
| **Edit widgets** | Drag the watermark or keybind list to move it. Drag the lower-right corner to resize. Move near an edge to snap. |
| **Reset widget positions** | Restore both floating widgets to their original size and position. |

Right-click a toggle to assign a shortcut while the menu is open. A conflict warning identifies an existing binding. Right-click a color picker or swatch to copy its hex value, save a color or reuse a recent one. Each list holds up to 12 colors.

> [!TIP]
> The minus button hides the window. The close button destroys it. Use <kbd>K</kbd> to reopen a hidden window, or run the setup again after closing it.

## How it fits together

`Window` → `Tab` → `Section` → `Control`

The snippets below use the names from the quick start. Keep the object returned by a constructor when you need to update it later. Use a unique `Flag` for values that belong in profiles.

## Creating the window

Pass options to `Ketamine:CreateWindow({ ... })`. Creating another window in the same shared environment closes the previous one.

<details>
<summary><strong>Window options and defaults</strong></summary>

| Option | Default | What it does |
| :--- | :--- | :--- |
| `Title` | `"Ketamine"` | Name shown in the sidebar and watermark |
| `Subtitle` | `""` | Optional text below the sidebar title |
| `Width`, `Height` | `780`, `540` | Window size in pixels |
| `ToggleKey` | `Enum.KeyCode.K` | Key that hides and shows the window (ignored while typing in a text box) |
| `Theme` | `"Obsidian"` | A [built-in theme](#built-in-themes) or a table of overrides |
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
| `MobileButton` | automatic | Floating open/close button, enabled by default for touch-only devices |
| `AutoLoad` | none | Name of a saved config to apply on start |
| `ConfigFolder` | `"KetamineConfigs"` | Folder for saved configs |
| `SkipLoading` | `false` | Skip the splash screen |
| `KeybindList` | `false` | On-screen list of keybinds that have a `Mode` |
| `Resizable` | `true` | Drag the bottom-right corner to resize (minimum 640×420) |

</details>

---

## Tabs and sections

```lua
local Advanced = Main:AddSection("Advanced", "right", {
    Collapsible = true,
    Collapsed = true,
    Tooltip = "Additional display settings",
})

Advanced:SetCollapsed(false)
Window:SelectTab("Appearance")  -- also accepts a 1-based index
```

Cards stack in creation order within each column. Use `"left"` and `"right"` to choose the column. Check a collapsible section with `Advanced:IsCollapsed()`.

**Tab icons** include `sliders`, `eye`, `zap`, `palette`, `folder`, `search`, `terminal`, `settings`, `code`, `keyboard`, `typography` and `sparkles`. You can also pass a Roblox asset URI.

### Shared control methods

| Method | Effect |
| --- | --- |
| `control:SetVisible(false)` | Hide the row and remove it from search results. |
| `control:SetDisabled(true)` | Keep the value visible and block interaction. |
| `control:SetTooltip("Hint")` | Change the hover hint. An empty string clears it. |
| `control:Reset()` | Restore an editable control’s initial value. |
| `control:Destroy()` | Remove the control, its flag, event connections and attached swatches. |

Use `EnabledWhen = function(w) return w:GetFlag("ui.glass") == true end` for a dependent control. Register the controlling flag first. Set `History = false` to exclude a field from undo. Restoring a value calls its callback again, so any external side effects need their own handling.

---

## Widgets

Use the [constructor reference](#section) to look up a method or open a recipe below. Each recipe adds controls to `Section` from the quick start.

<details>
<summary><strong>Toggles, sliders and ranges</strong> · dependent values and numeric entry</summary>

### Toggle

```lua
local Glow = Section:AddToggle({
    Text = "Cursor glow",
    Flag = "glow.enabled",
    Default = true,
    Callback = function(on) Window:SetCursorGlow(on) end,
})
```

`AddCheckbox` is an alias. Use `Glow:Get()` to read the boolean or `Glow:Set(false)` to switch it off.

### Slider

```lua
Section:AddSlider({
    Text = "Glow diameter",
    Flag = "glow.size",
    Min = 80, Max = 420, Step = 10, Default = 220, Suffix = " px",
    EnabledWhen = function() return Glow:Get() end,
    Callback = function(px) Window:SetCursorGlowSize(px) end,
})
```

Drag the thumb or click the readout and type a number without its suffix. Press Enter or click away to apply. The value snaps to `Step` and stays within the limits. Invalid text restores the previous value.

### Range slider

```lua
local Range = Section:AddRangeSlider({
    Text = "Sample range", Flag = "sample.range",
    Min = 0, Max = 100, Step = 1, Default = {25, 75},
    Callback = function(pair) print(pair[1], pair[2]) end,
})
Range:Set({30, 90})
```

Drag either handle or enter `30, 90`. The callback and `Range:Get()` return an ordered pair in a table.

</details>

<details>
<summary><strong>Buttons, text fields and choices</strong> · single and multiple selection</summary>

### Text input

```lua
local Name = Section:AddTextbox({
    Text = "Display name", Placeholder = "Enter a name",
    Flag = "display.name", Default = "Guest",
})
```

The value is a string, even with `Numeric = true`. A changed field commits when it loses focus.

### Button

```lua
Section:AddButton({
    Text = "Greet", Variant = "primary",
    Callback = function() Window:Notify({ Title = "Hello, " .. Name:Get() }) end,
})
```

Use `primary`, `secondary` or `danger`. The default is `secondary`.

### Dropdown

```lua
local Channels = Section:AddDropdown({
    Text = "Channels", Options = {"News", "Tips", "Updates"},
    Multi = true, Default = {"Tips"}, Flag = "display.channels",
    Callback = function(list) print(table.concat(list, ", ")) end,
})
```

A single choice returns a string. Multiple selection returns a list. Search appears above eight options. Set `Searchable` explicitly to override that threshold.

### Segmented control

```lua
Section:AddSegmented({
    Text = "Spacing", Options = {"Regular", "Compact"}, Default = "Regular",
    Callback = function(mode) Window:SetCompact(mode == "Compact") end,
})
```

</details>

<details>
<summary><strong>Keybinds</strong> · rebinding, hold and toggle behavior</summary>

### Keybind

```lua
Section:AddKeybind({
    Text = "Show details", Flag = "keys.details",
    Default = Enum.KeyCode.F, Mode = "Hold",
    Callback = function(key) print("Bound to", key.Name) end,
    Pressed = function(active) print("Active", active) end,
})
Window:SetKeybindList(true)
```

`Callback` receives a new binding when the user reassigns it. `Pressed` receives the active state. Click the key chip to rebind or press Escape to cancel.

### Keybind modes

| Mode | Behavior |
| --- | --- |
| `Toggle` | Each press flips the state. |
| `Hold` | Active until release. |
| `Always` | Stays active. |
| Omitted | Stores a binding without handling presses. Use this with `Window:SetToggleKey(key)` to rebind the menu. |

The floating keybind list shows controls with a mode. Hide it with `Window:SetKeybindList(false)`.

</details>

<details>
<summary><strong>Color pickers and inline swatches</strong> · accent sync and independent colors</summary>

### Color picker

```lua
local Accent = Section:AddColorWheel({
    Text = "Primary accent", Flag = "ui.accent",
    Default = Window.Theme.Accent, Expanded = true, SyncAccent = true,
    Callback = function(color) Window:SetAccent(color) end,
})
```

`AddColorPicker` is an alias. `SyncAccent` updates the hex value, RGB readout and selected preset when the accent changes elsewhere. It avoids calling the picker callback a second time.

### Color swatches

```lua
local Badge = Section:AddLabel("Badge")
local Fill = Badge:AddColor({ Default = "#5EEAD4", Flag = "badge.fill" })
Badge:AddColor({ Default = "#FFFFFF", Flag = "badge.outline" })
print(Fill:GetHex())
```

Attach one or more swatches to a toggle or label. Each accepts a hex string or `Color3`. Use `:Open()` and `:Close()` to control the popup.

</details>

<details>
<summary><strong>Labels, paragraphs, dividers and progress bars</strong></summary>

### Label and paragraph

```lua
local Status = Section:AddLabel("Preparing assets")
Section:AddParagraph({ Title = "Progress", Content = "Long descriptions wrap automatically." })
Status:Set("Ready")
```

### Divider

```lua
Section:AddDivider("Advanced")  -- omit the caption for a plain line
```

### Progress bar

```lua
local Progress = Section:AddProgressBar({
    Text = "Loading assets", Min = 0, Max = 100, Default = 0, Suffix = "%",
})
Progress:Set(65)
```

</details>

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

Up to four notifications stack at the bottom right. Hover to pause, click to dismiss or use the returned handle.

```lua
local Pinned = Window:Notify({ Title = "Working...", Duration = 3600 })
-- later
if Pinned then Pinned.Dismiss() end
```

Set `Window.Silent = true` to mute all notifications. Pass `Force = true` to show one anyway.

### Dialogs

Use a dialog for a decision that needs confirmation.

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

Add `Tooltip = "..."` to any widget or to `AddSection`'s options. An info icon appears right after the label, and the hint fades in when the user hovers it. Widgets without a label, like buttons, show the hint when hovering the widget itself. Keep hints short.

---

## Themes and appearance

### Built-in themes

Open **••• → Theme presets** to switch while the window is open.

| Preset | Quick menu accent | Appearance |
| --- | --- | --- |
| Indigo | `#9197FF` | Cool indigo on dark neutral surfaces |
| Obsidian | `#EEEEF2` | Platinum controls on the same dark base |
| Arctic | `#85DCFF` | Ice blue with a cool glass tint |
| Rose | `#FF8FB1` | Pink with a warmer glass tint |
| Midnight | `#60A5FA` | Blue on navy surfaces |
| Graphite | `#FBBF24` | Amber on charcoal surfaces |

At construction, the default Obsidian base uses indigo. For the platinum look at startup, pass `Accent = Color3.fromRGB(238, 238, 242)`. Use `Theme = "Midnight"` to select a named theme.

### Custom themes

Pass only the colors you want to override.

```lua
Ketamine:CreateWindow({
	Theme = {
		Shell  = Color3.fromRGB(12, 10, 16),
		Card   = Color3.fromRGB(22, 18, 30),
		Accent = Color3.fromRGB(244, 114, 182),
	},
})
```

You can also register a custom theme by name.

```lua
Ketamine.Themes.Orchid = { Accent = Color3.fromRGB(244, 114, 182) }
Ketamine:CreateWindow({ Theme = "Orchid" })
```

<details>
<summary><strong>Theme keys</strong></summary>

| Group | Keys |
| --- | --- |
| Surfaces | `Shell`, `Sidebar`, `Card`, `Input`, `Elevated`, `Hover`, `NavActive` |
| Borders | `BorderSubtle`, `BorderDefault`, `NavBorder` |
| Material | `GlassTint`, `GlassLight`, `GlassRim`, `GlassTransparency`, `CardTransparency`, `WidgetTransparency`, `Shadow` |
| Color | `Accent`, `AccentDeep`, `Success`, `Warning`, `Danger`, `DangerText`, `DangerBg`, `DangerBorder` |
| Text | `TextPrimary`, `TextSecondary`, `TextMuted` |
| Fonts | `FontRegular`, `FontMedium`, `FontSemiBold`, `FontMono` |
| Animation | `AnimSpeed` |

</details>

### Fonts

Labels use Builder Sans by default. Numbers, keybinds and the watermark use Roboto Mono. Pass `Font` and `MonoFont` when creating a window or switch them live.

```lua
Window:SetFont("Ubuntu")
Window:SetMonoFont("Inconsolata")
```

Both setters accept a preset name, `Enum.Font`, a `Font` object or a Roblox font asset ID. Register a [Creator Store font](https://create.roblox.com/store/fonts) by assigning its numeric asset ID to `Ketamine.Fonts["My Font"]`. Unrecognized names return `false`.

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

The setter takes a fraction between `0.4` and `1`. The example stores percentages from 50 to 100 and divides by 100 before calling it. Solid mode preserves the setting for next time.

| Example readout | Setter argument | Default shell opacity |
| --- | --- | --- |
| 50% | `0.50` | ~79% |
| 76% | `0.76` | 90% |
| 100% | `1.00` | 100% |

The dark base keeps labels legible over busy scenes. The underlying formula is `shell transparency = 0.25 × (1 − setting) / 0.60`. Cards use 32% of that transparency over the shell. The sidebar stays opaque.

Reduced motion disables decorative movement, including cursor glow and automatic preview rotation, while preserving the animation preference.

---

## Saving settings (flags and configs)

Give each saved control a unique `Flag`. Keep that identifier stable when you rename the label so existing profiles still work.

The [quick start](#quick-start) already adds the **Configs** tab. In your own window, add it once after creating the controls.

```lua
Window:BuildConfigTab(Window:AddTab("Configs", "folder"))
```

Choose **Save as new**, enter a name and check the profile status for unsaved edits and storage location. Spaces become underscores, so `Review Test` and `Review_Test` share a filename. The manager asks before overwriting or deleting a profile. Calling `SaveConfig` directly can overwrite an existing file without prompting.

### Save and restore from code

Try this with the opacity slider from the quick start.

```lua
Window:SetFlag("ui.opacity", 80)
local saved, name = Window:SaveConfig("evening")
if saved then
    Window:SetFlag("ui.opacity", 50)
    local loaded, result = Window:LoadConfig(name)
    if loaded then
        print(Window:GetFlag("ui.opacity"))  -- 80
    else
        warn(result)
    end
end
```

Use `Window:ListConfigs()` to list profiles. To restore one on startup, add `AutoLoad = "evening"` to the original `CreateWindow` options.

> [!IMPORTANT]
> A successful save can be session-only. Disk storage uses `<ConfigFolder>/<name>.json` and needs `writefile`, `readfile`, `isfile` and `listfiles`. Deleting a file requires `delfile`. In-memory profiles disappear when the window is destroyed or rebuilt.

For your own storage, save the JSON returned by `Window:ExportConfig()` and restore it with `Window:ImportConfig(json)`. Profiles can include favorites, saved colors, shortcuts, palette, compact spacing and widget positions. Older flags-only profiles still work. Importing clears undo and redo history.

## 3D ESP preview

`AddESPPreview` shows your own avatar in 3D with ESP drawn over it, so users can see what each setting does before turning it on.

```lua
local Preview = Section:AddESPPreview({ Height = 316 })

Section:AddToggle({ Text = "Box", Default = true, Callback = function(v) Preview:Set("Box", v) end })
Section:AddDropdown({ Text = "Box Style", Options = { "Corners", "Full" }, Default = "Corners",
	Callback = function(v) Preview:Set("BoxStyle", v) end })
```

Drag the preview to rotate the avatar. Use `Preview:Set(name, value)` for one setting or `Preview:SetState({ Box = false, Tracer = true })` for several.

| Setting group | Keys |
| --- | --- |
| Visibility | `Enabled`, `Box`, `BoxFill`, `Chams`, `Skeleton`, `HealthBar`, `ArmorBar`, `NameTag`, `Distance`, `Weapon`, `Tracer`, `HeadDot` |
| Appearance | `BoxStyle` (Corners or Full), `Color`, `ChamsColor` |
| Sample data | `Health`, `Armor`, `TargetName`, `WeaponName`, `DistMeters` |

Set `Preview:Set("ChamsColor", Color3.fromRGB(70, 225, 235))` to keep highlights cyan when the interface accent changes. Set the value back to `nil` to follow the accent again unless you created the preview with `LockColor = true`. The same rule applies to `Color` independently.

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

### Fit the window

Leave `AutoScale` enabled for small screens. The header stays in place while the two columns scroll independently. Use `Window:SetCompact(true)` to reduce spacing. Calling `Window:SetScale(0.9)` disables auto-fit, so a wide window may extend offscreen. Drag the header to reach either side.

On touch-only devices, tap the floating logo to toggle the menu or drag it to move it. Set `MobileButton` to `true` or `false` to override automatic detection.

### First-person cursor

With `MenuCursor = true`, the open menu uses a modal button to free the Roblox pointer. A ring marks the click position if the game hides the icon. Hiding or destroying the menu or losing focus restores the previous lock if the menu still controls it. The camera stays unchanged.

If your game manages its own pointer or continuously locks it again, set `MenuCursor = false` and use the game’s menu controls.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Studio rejects the remote import | Use the [ModuleScript setup](#quick-start) in a client LocalScript. |
| An older version appears | Check `print(Ketamine.Version)`. Update the ModuleScript or check which commit your URL requests. |
| The window is missing | Call `CreateWindow` and add a tab. If you clicked close, run the setup again. |
| The menu key does nothing | Click outside text fields and check the key shown at the bottom of the sidebar. |
| Opacity has no visible effect | Enable Liquid Glass and pass a fraction such as `0.5` to the setter. Passing `50` clamps to fully opaque. |
| A profile disappeared | Check whether the Configs tab reported session-only storage. Export JSON before rebuilding the window. |
| The keybind list is empty | Enable `KeybindList` and give the binding a [mode](#keybind-modes). |

## API reference

### Library

| Member | Description |
| :--- | :--- |
| `Ketamine:CreateWindow(options)` | Creates and returns the window ([options](#creating-the-window)) |
| `Ketamine.Themes` | Table of named themes |
| `Ketamine.Fonts` | Named font presets and custom fonts |
| `Ketamine.Version` | Version string, e.g. `"3.9.1"` |

### Window

| Method | Description |
| :--- | :--- |
| `AddTab(name, icon)` | Adds a sidebar tab |
| `SelectTab(nameOrIndex)` | Switches to a tab |
| `Toggle(state?)` | Shows or hides the window |
| `SetCompact(bool)` | Switch between regular and compact spacing |
| `Undo()` / `Redo()` | Step through value edits |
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
| `AddDropdown` | `Text`, `Options`, `Default`, `Multi`, `Searchable`, `Flag`, `Callback` | `Get`, `Set`, `SetOptions`, `SetOpen`, `IsOpen`, `SetSearch` |
| `AddSegmented` | `Text`, `Options`, `Default`, `Flag`, `Callback` | `Get`, `Set` |
| `AddKeybind` | `Text`, `Default`, `Mode`, `Pressed`, `Flag`, `Callback` | `Get`, `Set`, `GetState`, `SetState` |
| `AddColorWheel` / `AddColorPicker` | `Text`, `Default`, `Expanded`, `SyncAccent`, `Flag`, `Callback` | `Get`, `GetHex`, `Set` |
| `AddLabel` | `Text`, `Color`, `RichText` | `Get`, `Set`, `AddColor` |
| `AddParagraph` | `Title`, `Content` | `Get`, `Set(title, content)` |
| `AddDivider` | caption text | — |
| `AddProgressBar` | `Text`, `Min`, `Max`, `Default`, `Suffix`, `Color` | `Get`, `Set`, `SetText` |
| `AddESPPreview` | `Height`, `Color`, `ChamsColor`, `LockColor` | `Set`, `SetState`, `Refresh`, `RegisterLayer`, `UnregisterLayer`, `ReloadAvatar` |

See [shared control methods](#shared-control-methods) for visibility, disabled states and tooltips.

`AddColor({ Default, Flag, Callback, Tooltip })` on a toggle or label adds a [color swatch](#color-swatches) and returns it (`Get`, `GetHex`, `Set`, `Open`, `Close`).

---

## Changelog

### v3.9.1

- Both examples use the public [source.lua](./source.lua) directly.
- Search, favorites, undo and redo make long settings pages easier to navigate.
- Sliders accept typed values. Floating widgets can be moved and resized.
- Liquid Glass extends to notifications and widgets. Preview colors can stay independent of the accent.

<details>
<summary>Earlier releases · v3.1.0 to v3.9.0</summary>

| Version | Highlights |
| --- | --- |
| 3.9.0 | Keybind modes, searchable dropdowns, resizable windows and animated controls |
| 3.8.0 | Showcase tour and programmatic control of sections, dropdowns and swatches |
| 3.7.0 | Path2D logo with a fallback for older clients |
| 3.6.0 | [Tabler icons](https://molto.pages.dev/icons/#tabler), tooltip icons and tighter control sizing |
| 3.5.0 | Inline color swatches on toggles and labels |
| 3.4.0 | Live font changes and Creator Store fonts |
| 3.3.0 | Collapsible sections, dialogs, mobile controls, themes and profiles |
| 3.2.0 | Chemical mark, splash animation and notifications |
| 3.1.0 | Layout, slider precision, config filenames and preview scaling fixes |

</details>

## License

Released under the [MIT License](./LICENSE). Include the copyright and license notices when distributing copies or substantial portions of the library.
