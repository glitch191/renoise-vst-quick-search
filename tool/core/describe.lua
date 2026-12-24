--[[
  describe.lua

  Pure Lua (no Renoise API calls): finds the short description of a plugin
  in data/descriptions.lua and data/instrument_descriptions.lua, and cleans
  the ones written by the user.
]]

local names = require("core.names")
local library = require("core.library")

local M = {}

M.MAX_LENGTH = 120
-- Limit of a description written by the user.
M.MAX_OWN_LENGTH = 200

--[[
  Builds the lookup table: key (see library.key) -> list of
  { vendor, description }. Also returns the list of problems found and the
  number of names.
]]
function M.build(vendors)
  local index, problems, count = {}, {}, 0
  for _, block in ipairs(vendors) do
    for line in block.list:gmatch("[^\r\n]+") do
      local list, description = line:match("^%s*(.-) = (.+)$")
      if not list then
        if line:find("%S") then
          problems[#problems + 1] = ("%s: no description in '%s'"):format(block.vendor, line)
        end
      else
        if #description > M.MAX_LENGTH then
          problems[#problems + 1] = ("%s: description too long: %s"):format(block.vendor, list)
        end
        for name in list:gmatch("[^;]+") do
          local key = library.key(names.trim(name))
          index[key] = index[key] or {}
          table.insert(index[key], { vendor = block.vendor, description = description })
          count = count + 1
        end
      end
    end
  end
  return index, problems, count
end

-- One clean line from a text typed by the user; "" when nothing is left.
function M.clean(text)
  local clean = names.trim(tostring(text or ""):gsub("%c", " "):gsub("%s+", " "))
  -- Cut without splitting a UTF-8 character.
  if #clean > M.MAX_OWN_LENGTH then
    clean = names.trim((clean:sub(1, M.MAX_OWN_LENGTH + 1):gsub("[%z\1-\127\194-\244][\128-\191]*$", "")))
  end
  return clean
end

-- Description of a plugin, or nil. As for the tags, a plugin of another
-- vendor only matches when its name is long enough.
function M.find(index, name, vendor)
  local key = library.key(name)
  local found = index[key]
  for _, entry in ipairs(found or {}) do
    if library.same_vendor(entry.vendor, vendor) then
      return entry.description
    end
  end
  if found and (#key >= library.MIN_NAME_ONLY or vendor == "Unknown" or vendor == "") then
    return found[1].description
  end
  return nil
end

return M
