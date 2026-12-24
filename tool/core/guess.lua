--[[
  guess.lua

  Pure Lua (no Renoise API calls): guesses the category and the main tag of
  a plugin from its name, with the rules of data/keywords.lua (effects) or
  data/instrument_keywords.lua (instruments). Used only for plugins that
  are not in the tag library.
]]

local names = require("core.names")

local M = {}

--[[
  Returns { category = <name>, tag = <main tag or nil> } for the first rule
  that matches the plugin name, or nil.
]]
function M.from_name(plugin_name, keywords)
  -- Spaces around the name let patterns use frontiers at both ends.
  local text = " " .. names.normalize(plugin_name) .. " "
  for _, rule in ipairs(keywords.rules) do
    for _, pattern in ipairs(rule.patterns) do
      if text:find(pattern) then
        for _, finer in ipairs(keywords.finer[rule.category] or {}) do
          if text:find(finer[1]) then
            return { category = rule.category, tag = finer[2] }
          end
        end
        return { category = rule.category }
      end
    end
  end
  return nil
end

return M
