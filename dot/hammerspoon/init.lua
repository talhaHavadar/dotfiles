require("hs.ipc")
local obs = require("obs")

hs.window.animationDuration = 0

local MODS = { "ctrl", "alt", "cmd" }
local MARKER_WIDTH = 4
local IDLE_COLOR = { white = 0.6, alpha = 0.5 }
local LIVE_COLOR = { red = 1, green = 0.15, blue = 0.15, alpha = 1 }

local function streamScreen()
  for _, s in ipairs(hs.screen.allScreens()) do
    if (s:name() or ""):upper():find("ULTRAWIDE") then return s end
  end
  return hs.screen.primaryScreen()
end

-- Must match the crop on the screen capture in the OBS "Code MacOS" scene,
-- which streams the left 16:9 slice of the display.
local function streamWidth(screen)
  local full = screen:fullFrame()
  return math.min(full.w, math.floor(full.h * 16 / 9))
end

local marker
local markerVisible = true

local function markerColor()
  return obs.isStreaming() and LIVE_COLOR or IDLE_COLOR
end

-- The marker sits in the cropped-off strip so OBS never captures it.
local function drawMarker()
  if marker then marker:delete(); marker = nil end
  local screen = streamScreen()
  local full = screen:fullFrame()
  local w = streamWidth(screen)
  if w >= full.w then return end

  marker = hs.canvas.new({ x = full.x + w, y = full.y, w = MARKER_WIDTH, h = full.h })
  marker:appendElements({ type = "rectangle", action = "fill", fillColor = markerColor() })
  marker:level(hs.canvas.windowLevels.screenSaver)
  marker:behaviorAsLabels({ "canJoinAllSpaces", "stationary", "fullScreenAuxiliary" })
  if markerVisible then marker:show() end
end

local function moveTo(region)
  local win = hs.window.focusedWindow()
  if not win then return end
  local screen = streamScreen()
  local usable = screen:frame()
  local full = screen:fullFrame()
  local split = full.x + streamWidth(screen)
  local half = (split - usable.x) / 2

  local frames = {
    stream = { x = usable.x, y = usable.y, w = split - usable.x, h = usable.h },
    left = { x = usable.x, y = usable.y, w = half, h = usable.h },
    right = { x = usable.x + half, y = usable.y, w = half, h = usable.h },
    private = { x = split + MARKER_WIDTH, y = usable.y, w = usable.x + usable.w - split - MARKER_WIDTH, h = usable.h },
  }
  win:setFrame(frames[region])
end

hs.hotkey.bind(MODS, "S", function() moveTo("stream") end)
hs.hotkey.bind(MODS, "Left", function() moveTo("left") end)
hs.hotkey.bind(MODS, "Right", function() moveTo("right") end)
hs.hotkey.bind(MODS, "P", function() moveTo("private") end)
hs.hotkey.bind(MODS, "B", function()
  markerVisible = not markerVisible
  if marker then
    if markerVisible then marker:show() else marker:hide() end
  end
end)

screenWatcher = hs.screen.watcher.new(drawMarker):start()
drawMarker()

obs.start(function()
  if marker then marker[1].fillColor = markerColor() end
end)
