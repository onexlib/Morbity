# MorbityLibrary docs (v2.4.0)

- [Quick start](#quick-start)
- [Window](#window)
- [Tabs and layout](#tabs-and-layout)
- [Elements](#elements)
- [HUD and keybinds](#hud-and-keybinds)
- [Configs](#configs)
- [Styles and themes](#styles-and-themes)
- [Key window](#key-window)
- [Known limitations](#known-limitations)

## Quick start

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/onexlib/Morbity/main/library/latest.lua"))()

local function build(style)
    local Window = Library:CreateWindow({
        Style = style,              -- "Default" or "Compact"
        ResetOnSpawn = false,       -- default is true: the menu is removed on respawn
        OnStyleChange = build,      -- enables live style switching
    })

    local Tab = Window:AddTab({ Name = "Main" })
    local Section = Tab:AddSection({ Name = "General" })

    Section:AddToggle({
        Name = "Enabled",
        Flag = "enabled",
        Default = false,
        Callback = function(state)
            print("enabled:", state)
        end,
    })

    Section:AddSlider({
        Name = "Amount",
        Flag = "amount",
        Min = 0, Max = 100, Default = 50,
        Callback = function(value)
            print("amount:", value)
        end,
    })

    Window:RestoreStyleState()      -- call after all elements are created
    return Window
end

build("Default")
```

`Right Shift` opens and closes the menu by default.

Callbacks do not fire for `Default` values. Errors inside callbacks are caught and printed with `warn`.

## Window

`Library:CreateWindow(options)` returns a window. All options are optional.

| Option | Meaning |
|---|---|
| `Style` | `"Default"` or `"Compact"`. A style picked in the menu overrides it |
| `Config` | Table: `ID`, `Folder`, `Name`, `Version`, `Developer`, `MenuKey`, `IconAssetID`, `IconColor`, `BgAssetID`, `BgColor`, `ToggleTooltip`. Compact also reads `SettingsIcon`, `AccentColor` |
| `Name`, `Parent`, `ResetOnSpawn` | ScreenGui name, parent and respawn behavior |
| `Position`, `Size`, `MinWidth`, `MinHeight` | Window geometry |
| `Scale`, `Transparency`, `CornerRadius`, `Theme` | Initial look. Saved user settings win |
| `ToggleKey` | Menu key. A saved key wins |
| `IconAssetID` (or `Icon`), `BgAssetID`, `BgColor`, `ImageTransparency` | Titlebar icon and background image |
| `Username`, `Subscription`, `Anonymous` | Player card |
| `Search` | `false` hides the search bar |
| `Settings` | `false` removes the built-in Settings tab |
| `SettingsTab` | `{ Name, Icon }` for that tab |
| `AutoSaveWindowSize` | `false` stops remembering the window size |
| `DefaultCategory` | Compact only. Default is `"Modules"` |
| `OnUnload` | Function called on unload |
| `OnStyleChange` | `function(style)` that rebuilds the menu |

Images accept an asset ID, `rbxassetid://`, an image URL or base64. URL and base64 images need executor file functions and `getcustomasset`.

### Methods

| Method | Description |
|---|---|
| `Toggle()`, `SetVisible(bool)` | Show or hide the menu |
| `SetToggleKey(Enum.KeyCode)` | Change the menu key |
| `SelectTab(tab, instant)` | Open a tab |
| `Notify(options or text, duration)` | Toast inside the menu. Options: `Title`, `Text`, `Duration`, `Kind` (`info`, `ok`, `warn`, `error`) |
| `SetTheme(name or table)`, `GetThemes()` | Themes |
| `SetScale(0.5..1.5)`, `SetTransparency(0..1)`, `SetCornerRadius(5 or 10)` | Look |
| `SetBackground(source, color)` | Background image |
| `SetUser(name, subscription)`, `SetAnonymous(bool)` | Player card |
| `ShowContextMenu(items, position)`, `HideContextMenu()` | Items: `{ Name, Callback, Color }` |
| `ShowTooltip(text)`, `HideTooltip()` | Tooltip at the cursor |
| `SetSearchQuery(text)` | Filter the current tab |
| `AddCleanup(item)` | Function, connection, instance, thread or object with `Destroy`/`Disconnect`, released on unload |
| `Unload()` | Run `OnUnload` and cleanup, then destroy the UI |
| `Destroy()` | Destroy the UI without cleanup |

## Tabs and layout

```lua
local Tab = Window:AddTab({ Name = "Visuals", Icon = 123456, LayoutOrder = 2 })
local Left, Right = Tab:AddTwoColumns()
```

Everything in [Elements](#elements) works on tabs, columns and sections.

| Method | Description |
|---|---|
| `AddSection({ Name, Icon })` | Titled block. Returns a container with `SetName`, `Destroy` |
| `AddCollapsingSection({ Name, Icon, Collapsed, Callback })` | Also `AddGroup`, `Collapsing`. Methods: `Collapsed(bool)`, `IsCollapsed()`, `ToggleCollapsed()` |
| `AddSubSection(name or options)` | Indented collapsing section |
| `AddTwoColumns()` | Returns left and right containers |
| `AddHeader({ Name, Icon })` | Standalone heading |
| `AddSeparator()` | Horizontal line |
| `SameLine()` | Puts the next element on the previous element's row |

```lua
Section:AddButton({ Name = "Save" })
Section:SameLine()
Section:AddButton({ Name = "Load" })
```

### Categories (Compact)

```lua
local Combat = Window:AddCategory("Combat")          -- top tab
local Group = Combat:AddSidebarSection({ Name = "Aim" })
local Tab = Group:AddTab({ Name = "General" })       -- sidebar entry
Window:SetSidebarWidth(220)                          -- below 110 shows icons only
```

In Default style the same calls create normal tabs.

## Elements

Common options: `Name`, `Flag`, `Tooltip`, `Disabled`. Interactive elements have `Disabled(bool)`, `IsDisabled()`, `Tooltip(text)` and `Destroy()`.

`Set(value, true)` changes a value without firing the callback.

### Label

```lua
local Label = Section:AddLabel({ Text = "Status: idle", Muted = true })
Label:SetText("Status: ready")
```

Options: `Text`, `Size`, `Color`, `Muted`, `Wrap`, `RichText`. `AddParagraph` is the same element.

### Button

```lua
local Button = Section:AddButton({ Name = "Run", Callback = function() end })
Button:SetText("Run again")
```

### Toggle and checkbox

```lua
local Toggle = Section:AddToggle({ Name = "Feature", Flag = "feature", Default = false, Callback = function(state) end })
Toggle:Set(true)
print(Toggle:Get())
```

`AddCheckbox` takes the same options. `Tooltip = false` removes the keybind hint. `Module = false` hides it from the HUD list.

Extras:

```lua
Toggle:Keybind({ Default = Enum.KeyCode.F, Mode = "Toggle" })   -- or "Hold"

local Options = Toggle:Dropdown({ Open = false })               -- right click the row
Options:AddSlider({ Name = "Speed", Min = 1, Max = 10 })

Toggle:ColorPicker({ Name = "Color", Flag = "feature_color", Default = "#B1CE57", Callback = function(color) end })
```

Call `ColorPicker` right after creating the toggle so the picker opens under it.

### Switch

```lua
Section:AddSwitch({ Name = "Mode", OnText = "ON", OffText = "OFF", Default = false, Callback = function(state) end })
```

Supports `Set`, `Get`, `Keybind`.

### Slider

```lua
local Slider = Section:AddSlider({
    Name = "Range", Min = 0, Max = 500, Increment = 5, Default = 100, Suffix = " st",
    Callback = function(value) end,
})

Slider:Toggle({ Name = "Limit range", Default = false, Callback = function(state) end })
print(Slider:GetToggle())
Slider:SetToggle(true)
```

`Max` must be greater than `Min`.

### Textbox

```lua
Section:AddTextbox({
    Name = "Target", Placeholder = "name", Default = "",
    Callback = function(text, enterPressed) end,
})
```

Options: `ClearOnFocus`, `Width`, `MinWidth`, `MaxWidth`. The callback fires when focus is lost. Supports `Set`, `Get`, `Toggle`, `GetToggle`, `SetToggle`.

### Keybind

```lua
local Bind = Section:AddKeybind({
    Name = "Action", Default = Enum.KeyCode.E, Mode = "Press",
    Callback = function(key) end,
    Changed = function(newKey) end,
})
```

| Mode | `Callback` arguments |
|---|---|
| `Press` | `key` |
| `Hold`, `Toggle` | `active, key` |

Options: `Mouse = true` allows mouse buttons, `ModeChanged`. Methods: `Set`, `Get`, `SetMode`, `GetMode`, `IsActive`, `Hold(callback)`, `Toggle(callback)`. While rebinding, `Esc` cancels and `Backspace` clears.

### Dropdown

```lua
local Drop = Section:AddDropdown({
    Name = "Part", Options = { "Head", "Torso" }, Default = "Head", Search = true,
    Callback = function(selected) end,
})
Drop:SetOptions({ "Head", "Torso", "Root" })
```

Methods: `Get`, `Set`, `SetOptions`, `Open(bool)`.

### Multi dropdown

```lua
Section:AddMultiDropdown({
    Name = "Filters", Options = { "Team", "Friends" }, Default = { "Team" },
    Callback = function(list) end,
})
```

### Table

```lua
Section:AddTable({
    Name = "Items",
    Columns = { "Item", "Price" },
    NameWidth = 0.6,
    Rows = {
        { Name = "Sword", Values = { 100 } },
        { Name = "Shield", Values = { 80 } },
    },
    Callback = function(row, name) end,
})
```

Use `SetRows(rows)` to replace the data. `Get()` returns the selected row.

### Color picker

```lua
local Picker = Section:AddColorPicker({ Name = "Color", Flag = "color", Default = Color3.new(1, 0, 0), Callback = function(color) end })
Picker:Set("#00FF00")
```

`Default` and `Set` accept a `Color3` or a hex string. Set a `Flag` if the color must be saved in configs.

### Preview

```lua
local Preview = Tab:AddPreview({ Name = "ESP Preview", Auto = true })
Preview:Set("Box", true)
Preview:Set("BoxType", "Corner")
```

Shows a model in a viewport (your character unless `Model` is given). Drag to rotate. In Compact it sits in a right side panel.

Keys for `Set` and `SetESP`: `Box`, `BoxType`, `Name`, `Distance`, `Health`, `Tracer`, `Highlight`, `Color`, `HighlightColor`. `Auto = true` follows toggles named `Box`, `Name`, `Distance`, `Health`, `Tracer` or `Highlight`/`Chams`.

## HUD and keybinds

The library adds a watermark (name, FPS, ping, memory) and a draggable Modules list with toggles, switches and keybinds.

```lua
Window:SetHud("watermark", false)
Window:SetHud("modules", true)
print(Window:GetHud("modules"))

local binds = Window:GetBinds()     -- { [flag] = { Key = "KeyCode:F", Mode = "Toggle" } }
Window:SetBinds(binds)
```

`Ctrl` + click on a toggle starts keybind capture. An element named `Enable` or `Enabled` is listed under its section title.

## Configs

```lua
local ok, message = Window:SaveConfig("legit")
Window:LoadConfig("legit")
Window:DeleteConfig("legit")
print(table.concat(Window:ListConfigs(), ", "))
```

- Files are stored in `Morbity/<Folder>/<PlaceName>-<PlaceId>/`. UI settings are in `Morbity/library.cfg`.
- Values are also readable from `Window.Flags["flag"]`.
- Elements without a `Flag` get one from `Tab/Section/Name`. Renaming them breaks old configs, so set `Flag` for anything important.
- Requires `writefile`, `readfile`, `isfile`, `isfolder`, `makefolder`. Listing needs `listfiles`, deleting needs `delfile`.

## Styles and themes

`Window:SetInterfaceStyle("Compact")` saves the choice, unloads the window and calls `OnStyleChange`. Without `OnStyleChange` the style applies on the next run. `RestoreStyleState()` brings values back after the rebuild.

Built-in themes: `Default`, `Cyan`, `Midnight`, `Mono`, `Purple`. To add one, register it before creating the window:

```lua
local theme = table.clone(Library.Themes.Default)
theme.Accent = Color3.fromRGB(255, 120, 60)
Library.Themes.Orange = theme
```

## Key window

```lua
local KeyWindow
KeyWindow = Library:CreateKeyWindow({
    Title = "Key System",
    OnCheck = function(key)
        KeyWindow:SetBusy(true)
        local valid = checkKey(key)          -- your own check
        KeyWindow:SetBusy(false)
        KeyWindow:SetStatus(valid and "accepted" or "invalid", valid and "ok" or "error")
        if valid then KeyWindow:Destroy() end
    end,
    OnFree = function() end,
})
```

Saved key: pass `SavedKeyPath`, `ValidateSavedKey(key)` returning `valid, metadata`, and `OnSuccess(key, metadata)`. When the saved key is valid the returned object has `AlreadyAuthorized = true`. The library reads the file but does not write it.

## Known limitations

- Mouse button keybinds are not restored from configs.
- The state of inline slider and textbox toggles is not saved in configs.
- With an invalid saved key, `ValidateSavedKey` is called twice.
