local M = {}

local CONFIG_PATH = os.getenv("HOME")
  .. "/Library/Application Support/obs-studio/plugin_config/obs-websocket/config.json"
local RETRY_SECONDS = 5

-- obs-websocket v5 protocol values.
local OP_HELLO, OP_IDENTIFY, OP_IDENTIFIED, OP_EVENT, OP_REQUEST, OP_RESPONSE = 0, 1, 2, 5, 6, 7
local SUBSCRIBE_OUTPUTS = 64

local socket, retryTimer, onChange
local streaming = false

local function setStreaming(active)
  active = active and true or false
  if active ~= streaming then
    streaming = active
    onChange(streaming)
  end
end

local function sha256base64(data)
  return hs.base64.encode(hs.hash.new("SHA256"):append(data):finish():value(true))
end

-- The password is read from OBS's own config so it stays out of the repo.
local function readConfig()
  local f = io.open(CONFIG_PATH, "r")
  if not f then return nil end
  local cfg = hs.json.decode(f:read("*a"))
  f:close()
  return cfg
end

local function send(op, d)
  if socket then socket:send(hs.json.encode({ op = op, d = d })) end
end

local function handle(msg, password)
  local m = hs.json.decode(msg)
  if not m then return end
  local d = m.d or {}

  if m.op == OP_HELLO then
    local identify = { rpcVersion = 1, eventSubscriptions = SUBSCRIBE_OUTPUTS }
    if d.authentication then
      local secret = sha256base64((password or "") .. d.authentication.salt)
      identify.authentication = sha256base64(secret .. d.authentication.challenge)
    end
    send(OP_IDENTIFY, identify)
  elseif m.op == OP_IDENTIFIED then
    send(OP_REQUEST, { requestType = "GetStreamStatus", requestId = "stream-status" })
  elseif m.op == OP_RESPONSE and d.requestType == "GetStreamStatus" then
    setStreaming(d.responseData and d.responseData.outputActive)
  elseif m.op == OP_EVENT and d.eventType == "StreamStateChanged" then
    setStreaming(d.eventData.outputActive)
  end
end

local function connect()
  if socket then return end
  local cfg = readConfig()
  if not cfg or not cfg.server_enabled then return end

  local password = cfg.auth_required and cfg.server_password or nil
  local url = "ws://127.0.0.1:" .. (cfg.server_port or 4455)
  socket = hs.websocket.new(url, function(event, message)
    if event == "received" then
      handle(message, password)
    elseif event == "closed" or event == "fail" then
      socket = nil
      setStreaming(false)
    end
  end)
end

function M.start(callback)
  onChange = callback
  connect()
  retryTimer = hs.timer.doEvery(RETRY_SECONDS, connect)
end

function M.isStreaming()
  return streaming
end

return M
