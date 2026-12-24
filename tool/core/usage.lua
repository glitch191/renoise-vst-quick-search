--[[
  usage.lua

  Pure Lua (no Renoise API calls): the user data of the tool: usage
  counters (kept for later use; they do not change the order of the list)
  and on/off settings.

    {
      version = 2,
      settings = { include_native = true, remember_filter = false,
                   tags = false, tag_panel = true,
                   kinds = true, vendors = true, descriptions = true },
      column_widths = { name = 240, kind = 80, vendor = 150, description = 300 },
      descriptions = { [tag key, see core/tagging.lua] = "My own text" },
      last_filter = "all",
      usage = { [record key] = { count = 3, last = "2026-12-15 21:04:11" } },
    }
]]

local describe = require("core.describe")

local M = {}

-- Version 2: native effects are included by default.
M.DATA_VERSION = 2

-- On/off settings and their default value.
M.DEFAULTS = { include_native = true, remember_filter = false, tags = false, tag_panel = true,
  -- Columns of the list that can be hidden.
  kinds = true, vendors = true, descriptions = true }

-- Widths of the columns of the list, and their limits.
M.COLUMN_WIDTHS = { name = 240, kind = 80, vendor = 150, description = 300 }
M.MIN_COLUMN_WIDTH, M.MAX_COLUMN_WIDTH = 40, 800

-- A width within the limits, as an integer.
function M.column_width(width)
  return math.floor(math.max(M.MIN_COLUMN_WIDTH, math.min(M.MAX_COLUMN_WIDTH, width)))
end

function M.new()
  local settings = {}
  for key, value in pairs(M.DEFAULTS) do
    settings[key] = value
  end
  local widths = {}
  for column, width in pairs(M.COLUMN_WIDTHS) do
    widths[column] = width
  end
  return { version = M.DATA_VERSION, settings = settings, column_widths = widths,
    descriptions = {}, last_filter = "all", usage = {} }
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
  if type(data.column_widths) == "table" then
    for column in pairs(M.COLUMN_WIDTHS) do
      local width = data.column_widths[column]
      if type(width) == "number" and width == width then
        clean.column_widths[column] = M.column_width(width)
      end
    end
  end
  if type(data.descriptions) == "table" then
    for key, text in pairs(data.descriptions) do
      if type(key) == "string" and type(text) == "string" and describe.clean(text) ~= "" then
        clean.descriptions[key] = describe.clean(text)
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
