local log_path, sober_pid
local offset, in_forest = 0, false

local function current_game_log(pid)
  for _, window in ipairs(hl.get_windows()) do
    if window.class == "org.vinegarhq.Sober" and window.pid ~= pid then
      return nil
    end
  end

  local command =
    'ps -o etimes= -p %d; ls -1t -- "$HOME/.var/app/org.vinegarhq.Sober/data/sober/appData/logs/"*_Player_*_last.log 2>/dev/null'
  local output = io.popen(command:format(pid))
  if not output then
    return nil
  end
  local elapsed = tonumber(output:read("l"))
  local path = output:read("l")
  output:close()
  local log_start = path and path:match("_(%d%d%d%d%d%d%d%dT%d%d%d%d%d%dZ)_Player_")
  -- shortcut: match the log's launch timestamp; revisit if Sober moves or renames player logs.
  if elapsed and log_start and log_start >= os.date("!%Y%m%dT%H%M%SZ", os.time() - elapsed - 2) then
    return path
  end
end

local function forest_focused()
  local window = hl.get_active_window()
  if not window or window.class ~= "org.vinegarhq.Sober" then
    return false
  end
  if window.pid ~= sober_pid or not log_path then
    sober_pid = window.pid
    log_path = current_game_log(sober_pid)
    offset, in_forest = 0, false
  end
  if not log_path then
    return false
  end

  -- shortcut: identify this Sober session from its log; revisit if Roblox changes these events.
  local log = io.open(log_path, "r")
  if not log then
    log_path = nil
    return false
  end
  if log:seek("end") < offset then
    offset, in_forest = 0, false
  end
  log:seek("set", offset)
  for line in log:lines("*L") do
    if line:sub(-1) ~= "\n" then
      break
    end
    if line:find("[FLog::GameJoinLoadTime] Report game_join_loadtime:", 1, true) then
      in_forest = line:match("universeid:%s*(%d+)") == "7326934954"
    elseif line:find("[FLog::SingleSurfaceApp] leaveUGCGameInternal", 1, true) then
      in_forest = false
    end
    offset = offset + #line
  end
  log:close()
  return in_forest
end

local function send_in_forest(key)
  return function()
    if forest_focused() then
      return hl.dispatch(hl.dsp.send_shortcut({ mods = "", key = key }))
    end
    return { pass_event = true }
  end
end

hl.bind("g", send_in_forest("m"), { auto_consuming = true, description = "99 Nights: G opens map" })
hl.bind("code:64", send_in_forest("space"), {
  ignore_mods = true,
  non_consuming = true,
  description = "99 Nights: Left Alt jumps",
})
