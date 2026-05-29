local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

-- How many real app icons to show per space (apps beyond this are dropped).
local MAX_ICONS = 8
local home = os.getenv("HOME")
-- Shell helper: app name -> cached PNG path of its real icon.
local icon_helper = home .. "/.config/sketchybar/helpers/app_icon/get_icon.sh"
-- Shell helper: prints "<space>\t<app>\t<app>..." per space with windows.
local spaces_helper = home .. "/.config/sketchybar/helpers/app_icon/spaces_apps.sh"

-- Custom events fired by yabai window signals. "window_change" already exists in
-- ~/.yabairc; "windows_on_spaces" is our own (registered at runtime too).
sbar.add("event", "windows_on_spaces")
sbar.add("event", "window_change")

local spaces = {}
local space_icons = {} -- space_icons[space_index] = { slot item, ... }
local space_names = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "1", "2", "3", "4", "5", "6", "7"}
for i = 1, #space_names, 1 do
  local space = sbar.add("space", "space." .. i, {
    space = i,
    icon = {
      font = { family = settings.font.space },
      string = space_names[i],
      padding_left = 6,
      padding_right = 6,
      color = colors.grey,
      highlight_color = colors.grey,
    },
    label = {
      drawing = false,
    },
    padding_right = 1,
    padding_left = 1,
    popup = { background = { border_width = 5, border_color = colors.transparent } }
  })

  spaces[i] = space

  -- Single item bracket for space items to achieve double border on highlight
  local space_bracket = sbar.add("bracket", { space.name }, {
    background = {
      color = colors.transparent,
      border_color = colors.bg2,
      height = 28,
      border_width = 2
    }
  })

  -- Real app-icon slots for this space. Created hidden; filled on demand.
  -- Explicit width so the background image has a frame to draw in.
  space_icons[i] = {}
  for j = 1, MAX_ICONS do
    local slot = sbar.add("item", "space.icon." .. i .. "." .. j, {
      drawing = false,
      width = 22,
      padding_left = 1,
      padding_right = 1,
      icon = { drawing = false },
      label = { drawing = false },
      background = {
        drawing = true,
        color = colors.transparent,
        border_width = 0,
        image = {
          scale = 0.14,
          corner_radius = 4,
          border_width = 0,
          drawing = true,
        },
      },
    })
    space_icons[i][j] = slot
  end

  -- Padding space
  sbar.add("space", "space.padding." .. i, {
    space = i,
    script = "",
    width = settings.group_paddings,
  })

  local space_popup = sbar.add("item", {
    position = "popup." .. space.name,
    padding_left= 5,
    padding_right= 0,
    background = {
      drawing = true,
      image = {
        corner_radius = 9,
        scale = 0.2
      }
    }
  })

  space:subscribe("space_change", function(env)
    local selected = env.SELECTED == "true"
    space:set({
      icon = { highlight = selected, },
      label = { highlight = selected },
      background = { border_color = selected and colors.transparent or colors.bg2 }
    })
  end)

  space:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "other" then
      space_popup:set({ background = { image = "space." .. env.SID } })
      space:set({ popup = { drawing = "toggle" } })
    else
      local op = (env.BUTTON == "right") and "--destroy" or "--focus"
      sbar.exec("yabai -m space " .. op .. " " .. env.SID)
    end
  end)

  space:subscribe("mouse.exited", function(_)
    space:set({ popup = { drawing = false } })
  end)
end

-- Fill one space's slots with the real icons of the given app list (array).
local function set_space_icons(space_index, apps)
  local slots = space_icons[space_index]
  if not slots then return end

  local shown = 0
  for _, app in ipairs(apps) do
    if shown >= MAX_ICONS then break end
    shown = shown + 1
    local slot = slots[shown]
    local safe_app = app:gsub("'", "'\\''") -- escape single quotes for the shell
    sbar.exec("'" .. icon_helper .. "' '" .. safe_app .. "'", function(result)
      local path = (result or ""):gsub("%s+$", "")
      if path ~= "" then
        slot:set({ drawing = true, background = { image = path } })
      else
        slot:set({ drawing = false })
      end
    end)
  end

  for k = shown + 1, MAX_ICONS do
    slots[k]:set({ drawing = false })
  end
end

-- Query yabai for all windows and refresh every space's icons.
local function refresh_all()
  sbar.exec("'" .. spaces_helper .. "'", function(result)
    local seen = {}
    for line in (result or ""):gmatch("[^\n]+") do
      local fields = {}
      for f in line:gmatch("[^\t]+") do fields[#fields + 1] = f end
      local sp = tonumber(fields[1])
      if sp and space_icons[sp] then
        seen[sp] = true
        local apps = {}
        for k = 2, #fields do apps[#apps + 1] = fields[k] end
        set_space_icons(sp, apps)
      end
    end
    -- Clear spaces that currently have no windows.
    for sp, slots in pairs(space_icons) do
      if not seen[sp] then
        for _, slot in ipairs(slots) do slot:set({ drawing = false }) end
      end
    end
  end)
end

-- A driver item to receive refresh triggers.
local window_observer = sbar.add("item", { drawing = false, updates = true })

-- Custom event fired by yabai signals (see yabairc / runtime registration).
window_observer:subscribe("windows_on_spaces", function(_) refresh_all() end)
window_observer:subscribe("window_change", function(_) refresh_all() end)
-- Built-in fallbacks so it updates even without yabai signals.
window_observer:subscribe("front_app_switched", function(_) refresh_all() end)
window_observer:subscribe("space_change", function(_) refresh_all() end)
window_observer:subscribe("space_windows_change", function(_) refresh_all() end)

-- Initial population on load.
refresh_all()
