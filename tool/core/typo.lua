--[[
  typo.lua

  Pure Lua (no Renoise API calls): tolerance to typing mistakes, based on
  the edit distance. One edit is a missing, extra or wrong letter, or two
  neighbor letters swapped. With swaps counted as one edit this is the
  "optimal string alignment" distance, a variant of the Levenshtein
  distance.
]]

local M = {}

-- Edits allowed for a search word. Short words allow none, or almost
-- anything would match. Neither do numbers: "1176" and "1178" are two
-- different plugins, not a typing mistake.
function M.allowed(word)
  if #word <= 2 or word:find("^%d+$") then
    return 0
  elseif #word <= 5 then
    return 1
  end
  return 2
end

--[[
  Smallest edit distance between word and any beginning of text, or nil
  when it is above limit. Comparing with a beginning lets a word match
  while it is still being typed: "kotlen" is one edit from "kotel", the
  beginning of "kotelnikov".
]]
function M.prefix_distance(word, text, limit)
  local m = #word
  -- A beginning longer than m + limit is always too far.
  local n = math.min(#text, m + limit)
  if n < m - limit then
    return nil
  end
  local before, previous, current = {}, {}, {}
  for j = 0, n do
    previous[j] = j
  end
  for i = 1, m do
    local a = word:byte(i)
    current[0] = i
    local row_best = i
    for j = 1, n do
      local b = text:byte(j)
      local best = math.min(
        previous[j] + 1,
        current[j - 1] + 1,
        previous[j - 1] + (a == b and 0 or 1))
      if i > 1 and j > 1 and a == text:byte(j - 1) and word:byte(i - 1) == b then
        best = math.min(best, before[j - 2] + 1)
      end
      current[j] = best
      row_best = math.min(row_best, best)
    end
    if row_best > limit then
      return nil
    end
    before, previous, current = previous, current, before
  end
  local best = previous[0]
  for j = 1, n do
    best = math.min(best, previous[j])
  end
  return best <= limit and best or nil
end

--[[
  The places of a folded text where a search word may start: the text from
  the start of each of its words, without separators. "black hole" gives
  "blackhole" and "hole", so "blackhoel" matches it too.
]]
function M.starts(text)
  local starts = {}
  for position in text:gmatch("()[^%s%-_%(%)]+") do
    starts[#starts + 1] = text:sub(position):gsub("[%s%-_%(%)]+", "")
  end
  return starts
end

-- Smallest distance between a search word and a list of starts, or nil when
-- the word has more mistakes than allowed.
function M.distance(word, starts)
  local limit = M.allowed(word)
  local best
  for _, text in ipairs(starts) do
    local distance = M.prefix_distance(word, text, best and best - 1 or limit)
    if distance then
      best = distance
      if best == 0 then
        break
      end
    end
  end
  return best
end

return M
