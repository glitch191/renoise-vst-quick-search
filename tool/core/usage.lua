--[[
  usage.lua

  Pure Lua (no Renoise API calls): the user data of the tool: usage
  counters (kept for later use; they do not change the order of the list)
  and on/off settings.

    {
      version = 2,
      settings = { include_native = true, remember_filter = false,
                   tags = false, tag_panel = true },
      last_filter = "all",
      usage = { [record key] = { count = 3, last = "2026-12-15 21:04:11" } },
    }
]]

local M = {}

-- Version 2: native effects are included by default.
M.DATA_VERSION = 2

-- On/off settings and their default value.
M.DEFAULTS = { include_native = true, remember_filter = false, tags = false, tag_panel = true }

function M.new()
  local settings = {}
  for key, value in pairs(M.DEFAULTS) do
    settings[key] = value
  end
  return { version = M.DATA_VERSION, settings = settings, last_filter = "all", usage = {} }
end

-- A clean copy of decoded data, or nil and a message. Never raises.
function M.sanitize(data)
  if type(data) ~= "table" then
    return nil, "the data is not an object"
  end
  if type(data.version) ~= "number" or data.version > M.DATA_VERSION then
    return nil, "the data version is missing or newer than this tool"
  end
  local clean = M.new()
  -- Version 1 wrote every option, off by default, whether or not the user
  -- had touched it: its settings give way to the new defaults.
  if data.version >= 2 and type(data.settings) == "table" then
    for key in pairs(M.DEFAULTS) do
      if type(data.settings[key]) == "boolean" then
        clean.settings[key] = data.settings[key]
      end
    end
  end
  if type(data.last_filter) == "string" then
    clean.last_filter = data.last_filter
  end
  if type(data.usage) == "table" then
    for key, entry in pairs(data.usage) do
      if type(key) == "string" and type(entry) == "table"
        and type(entry.count) == "number" and entry.count >= 1 then
        clean.usage[key] = {
          count = math.floor(entry.count),
          last = type(entry.last) == "string" and entry.last or "",
        }
      end
    end
  end
  return clean
end

-- Count one insertion. stamp is a sortable "YYYY-MM-DD HH:MM:SS" string.
function M.record(data, key, stamp)
  local entry = data.usage[key]
  if not entry then
    entry = { count = 0, last = "" }
    data.usage[key] = entry
  end
  entry.count = entry.count + 1
  entry.last = stamp
end

return M
