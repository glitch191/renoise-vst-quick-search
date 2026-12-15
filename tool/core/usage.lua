--[[
  usage.lua

  Pure Lua (no Renoise API calls): the user data of the tool, which only
  holds usage counters (to list recent plugins first and to break ties).

    {
      version = 1,
      usage = { [record key] = { count = 3, last = "2026-12-15 21:04:11" } },
    }
]]

local M = {}

M.DATA_VERSION = 1

function M.new()
  return { version = M.DATA_VERSION, usage = {} }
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
