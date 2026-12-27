-- Yellow with a count while windows are in Umbriel's scratchpad, so they are not
-- forgotten. Nothing is polled: Umbriel sends the window list when it changes.
-- Click to show or hide them. Right-click to send the focused window there or back.

local EMPTY_COLOR = "on_surface"
local USED_COLOR = "#fabd2f" -- the same yellow as the VPN in ben/ips
local IDLE_MS = 3600000 -- update() has nothing to do

local shown = nil

local function show(titles)
  -- Titles change often, in terminals above all, so skip lines that change nothing here
  local key = table.concat(titles, "\n")
  if key == shown then
    return
  end
  shown = key
  local count = #titles
  local color = count > 0 and USED_COLOR or EMPTY_COLOR
  barWidget.setColor(color)
  barWidget.setGlyphColor(color)
  barWidget.setText(count > 0 and tostring(count) or "")
  if count == 0 then
    barWidget.setTooltip("Scratchpad: empty")
  else
    local rows = {}
    for i, title in ipairs(titles) do
      rows[i] = { tostring(i), title }
    end
    barWidget.setTooltip(rows)
  end
end

local function onWindows(line)
  local event = noctalia.json.decode(line)
  if type(event) ~= "table" or type(event.data) ~= "table" then
    return
  end
  local titles = {}
  for _, window in ipairs(event.data) do
    if type(window.scratchpad) == "string" and window.scratchpad ~= "" then
      local title = window.title
      if type(title) ~= "string" or title == "" then
        title = window.app_id or "window"
      end
      table.insert(titles, title)
    end
  end
  show(titles)
end

function update() end

function onClick()
  noctalia.runAsync("umbriel msg scratchpad-toggle")
end

function onRightClick()
  noctalia.runAsync("umbriel msg window-toggle-scratchpad")
end

barWidget.setGlyph("stack-2")
show({})
noctalia.setUpdateInterval(IDLE_MS)
noctalia.runStream("exec umbriel subscribe windows", onWindows)
