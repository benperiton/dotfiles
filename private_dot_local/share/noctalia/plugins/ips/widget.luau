-- Shows "internal / external". With a VPN up, internal is the VPN's address.
-- Nothing is polled: the kernel reports address and route changes, and the
-- external address is looked up only when the network or VPN really changed.
-- Click to look it up again.

local SETTLE_MS = 2000 -- wait for a burst of changes to finish
local RETRY_MS = 10000
local MAX_TRIES = 6
local IDLE_MS = 3600000 -- update() does nothing unless a check is due

-- The same as the rest of the bar, or yellow with a VPN up
local NORMAL_COLOR = "on_surface"
local VPN_COLOR = "#fabd2f"

-- Line 1: internal address. The rest: the route and connections, to spot
-- changes. Docker's bridges come and go without changing the connection.
local LOCAL_CMD = [[
active=$(nmcli -t -f UUID,TYPE,DEVICE connection show --active | awk -F: '$2!="bridge" && $2!="loopback" && $2!="veth"' | sort)
vpn=$(printf '%s\n' "$active" | awk -F: '$2=="vpn" || $2=="wireguard" {print $3; exit}')
addr=
[ -n "$vpn" ] && addr=$(ip -4 -o addr show dev "$vpn" 2>/dev/null | awk '{split($4,a,"/"); print a[1]; exit}')
route=$(ip -4 route get 1.1.1.1 2>/dev/null | head -n1)
[ -n "$addr" ] || addr=$(printf '%s\n' "$route" | sed -n 's/.* src \([0-9.]*\).*/\1/p')
printf '%s\n%s\n%s\n' "$addr" "$route" "$active"
]]

local internal = nil
local external = nil
local signature = nil
local onVpn = false
local due = false
local tries = 0
local lookup = 0 -- number of the newest lookup, so late replies are dropped

local function show()
  local inside = internal or "offline"
  local color = onVpn and VPN_COLOR or NORMAL_COLOR
  barWidget.setColor(color)
  barWidget.setGlyphColor(color)
  barWidget.setText(inside .. " / " .. (external or "..."))
  barWidget.setTooltip({
    { "Internal IP", inside },
    { "External IP", external or "unknown" },
  })
end

local function checkIn(ms)
  due = true
  noctalia.setUpdateInterval(ms)
end

local function lookUpExternal()
  lookup += 1
  local this = lookup
  tries += 1
  noctalia.runAsync("curl -4 -fsS --max-time 4 https://ifconfig.me/ip", function(result)
    if this ~= lookup then
      return
    end
    -- Only accept an address: a Wi-Fi login page would return HTML.
    local ip = result.exitCode == 0 and string.match(result.stdout, "^%s*(%d+%.%d+%.%d+%.%d+)%s*$")
    external = ip or nil
    show()
    if external == nil and tries < MAX_TRIES then
      checkIn(RETRY_MS)
    end
  end)
end

local function check()
  noctalia.runAsync(LOCAL_CMD, function(result)
    if result.stdout ~= signature then
      signature = result.stdout
      external = nil
      tries = 0
    end
    onVpn = string.find(result.stdout, ":vpn:", 1, true) ~= nil
      or string.find(result.stdout, ":wireguard:", 1, true) ~= nil
    internal = string.match(result.stdout, "^([%d%.]+)\n")
    show()
    if internal == nil then
      lookup += 1
    elseif external == nil and tries < MAX_TRIES then
      lookUpExternal()
    end
  end)
end

function update()
  if due then
    due = false
    noctalia.setUpdateInterval(IDLE_MS)
    check()
  end
end

function onClick()
  signature = nil
  check()
end

barWidget.setGlyph("world")
show()
noctalia.setUpdateInterval(IDLE_MS)
noctalia.runStream("exec ip -4 monitor address route", function()
  checkIn(SETTLE_MS)
end)
check()
