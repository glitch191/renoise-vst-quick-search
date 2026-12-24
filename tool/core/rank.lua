--[[
  rank.lua

  Pure Lua (no Renoise API calls): builds the searchable records from the
  effect and instrument plugin lists, and ranks them for a query.
]]

local names = require("core.names")
local grouping = require("core.grouping")
local typo = require("core.typo")
local tags = require("core.tags")

local M = {}

M.EFFECT = "Effect"
M.INSTRUMENT = "Instrument"
-- Only a filter for M.rank: the kind of a native effect is M.EFFECT.
M.NATIVE = "Native"
M.NATIVE_VENDOR = "Renoise"

-- A native Renoise effect: "Audio/Effects/Native/<name>".
local function is_native(path)
  return type(path) == "string" and path:find("/Native/", 1, true) ~= nil
end

-- Split a query into folded words.
function M.tokens(query)
  local tokens = {}
  for word in names.fold(query):gmatch("%S+") do
    tokens[#tokens + 1] = word
  end
  return tokens
end

--[[
  Records from the raw plugin info lists of Renoise (effects from
  renoise.Track.available_device_infos, instruments from
  renoise.InstrumentPluginProperties.available_plugin_infos). Only VST and
  VST3 plugins are kept; their VST and VST3 builds are merged. With
  options.include_native, native Renoise effects are added too, with
  "Renoise" as their vendor and "Native" as their format.

  usage: { [key] = { count, last } } (see core/usage.lua), may be nil.
  Each record: { key, name, vendor, kind, path, paths, format,
  is_favorite, use_count, last_used, haystack, starts, plugin_id }.
  core/tagging.lua adds the tags.
]]
function M.build(effect_infos, instrument_infos, usage, preferred_format, options)
  usage = usage or {}
  options = options or {}
  local records = {}
  local function add(infos, kind)
    local plugins = grouping.build(infos or {}, preferred_format)
    if options.include_native and kind == M.EFFECT then
      for _, info in ipairs(infos or {}) do
        if is_native(info.path) then
          local name = names.trim(info.name)
          plugins[#plugins + 1] = {
            id = names.plugin_id(M.NATIVE_VENDOR, name),
            key = "native|" .. names.fold(name),
            name = name,
            vendor = M.NATIVE_VENDOR,
            path = info.path,
            paths = { Native = info.path },
            format = "Native",
            is_favorite = info.is_favorite == true,
          }
        end
      end
    end
    for _, plugin in ipairs(plugins) do
      local starts = typo.starts(names.fold(plugin.name))
      for _, start in ipairs(typo.starts(names.fold(plugin.vendor))) do
        starts[#starts + 1] = start
      end
      -- One key per kind: an effect and an instrument may share a name.
      local key = kind .. "|" .. plugin.key
      local used = usage[key]
      records[#records + 1] = {
        key = key,
        plugin_id = plugin.id,
        name = plugin.name,
        vendor = plugin.vendor,
        kind = kind,
        path = plugin.path,
        paths = plugin.paths,
        format = plugin.format,
        is_favorite = plugin.is_favorite,
        use_count = used and used.count or 0,
        last_used = used and used.last or "",
        haystack = names.fold(plugin.name .. " " .. plugin.vendor .. " " .. kind),
        starts = starts,
      }
    end
  end
  add(effect_infos, M.EFFECT)
  add(instrument_infos, M.INSTRUMENT)
  return records
end

-- Split a folded name into text and number parts: "eq 10" -> "eq ", 10.
local function natural_parts(text)
  local parts = {}
  for chunk, digits in text:gmatch("(%D*)(%d*)") do
    if chunk ~= "" then
      parts[#parts + 1] = chunk
    end
    if digits ~= "" then
      parts[#parts + 1] = tonumber(digits)
    end
  end
  return parts
end

--[[
  Alphanumeric order of two records: by name ignoring case and accents,
  with numbers compared by value ("EQ 2" before "EQ 10"), then by vendor,
  then effects before instruments.
]]
function M.less(a, b)
  local pa, pb = natural_parts(names.fold(a.name)), natural_parts(names.fold(b.name))
  for i = 1, math.min(#pa, #pb) do
    local x, y = pa[i], pb[i]
    if x ~= y then
      if type(x) == type(y) then
        return x < y
      end
      -- A number sorts before text.
      return type(x) == "number"
    end
  end
  if #pa ~= #pb then
    return #pa < #pb
  end
  if a.name ~= b.name then
    return a.name < b.name
  end
  local va, vb = names.fold(a.vendor or ""), names.fold(b.vendor or "")
  if va ~= vb then
    return va < vb
  end
  return (a.kind or "") < (b.kind or "")
end

-- Score of one query word against a folded plugin name, or nil.
--   100  the name starts with the word        ("tdr" in "tdr kotelnikov")
--    80  a word of the name starts with it    ("kot" in "tdr kotelnikov")
--    60  the name contains it                 ("telni")
--    40  initials of the name start with it   ("tk" for "tdr kotelnikov")
--    1-30 its letters appear in order         ("tdrk", "blkhl"), tighter is better
local function name_score(name, word)
  if name:sub(1, #word) == word then
    return 100
  end
  if name:find("[%s%-_%(]" .. word:gsub("%p", "%%%0")) then
    return 80
  end
  if name:find(word, 1, true) then
    return 60
  end
  local letters = {}
  for part in name:gmatch("[^%s%-_%(%)]+") do
    letters[#letters + 1] = part:sub(1, 1)
  end
  local initials = table.concat(letters)
  if #word >= 2 and initials:sub(1, #word) == word then
    return 40
  end
  local position, first, last = 1, nil, nil
  for i = 1, #word do
    local found = name:find(word:sub(i, i), position, true)
    if not found then
      return nil
    end
    first = first or found
    last = found
    position = found + 1
  end
  local span = last - first + 1
  return math.max(1, 30 - (span - #word))
end

-- True when a record belongs to a filter: nil (all), a kind or M.NATIVE.
local function in_filter(record, kind)
  if kind == M.NATIVE then
    return record.format == "Native"
  end
  return not kind or record.kind == kind
end

-- From this score of name_score up, a word is really in the name; below,
-- its letters are only scattered in it.
local CLEAR = 40

-- Costs of a word in a search with typing mistakes, next to 0 for a clear
-- match and 1 or 2 for the number of mistakes. Letters in order from the
-- start of a word ("blkhl") are a likely abbreviation; scattered letters
-- are mostly there by accident.
local ABBREVIATION_COST = 0.5
local SCATTERED_COST = 3

local function starts_a_word(name, letter)
  return name:sub(1, 1) == letter or name:find("[%s%-_%(]" .. letter:gsub("%p", "%%%0")) ~= nil
end

-- Whether a word is in the vendor, the kind or, in a search with tags, the
-- tags of a record.
local function mentioned(record, token, with_tags)
  return record.haystack:find(token, 1, true) ~= nil
    or (with_tags and record.tag_text:find(token, 1, true) ~= nil)
end

-- How a record matches the query words without any mistake: "clear" when
-- every word is really there, "loose" when some are only letters in order,
-- nil when a word is missing.
local function match(record, name, tokens, with_tags)
  local result = "clear"
  for _, token in ipairs(tokens) do
    local score = name_score(name, token)
    if not (score and score >= CLEAR) and not mentioned(record, token, with_tags) then
      if not score then
        return nil
      end
      result = "loose"
    end
  end
  return result
end

-- Total cost of the query words for a record, typing mistakes allowed (see
-- core/typo.lua), or nil when a word has too many mistakes. The second
-- result tells whether a mistake was needed.
local function typo_cost(record, name, tokens, with_tags)
  local total, mistaken = 0, false
  for _, token in ipairs(tokens) do
    local score = name_score(name, token)
    local cost
    if (score and score >= CLEAR) or mentioned(record, token, with_tags) then
      cost = 0
    else
      if score then
        cost = starts_a_word(name, token:sub(1, 1)) and ABBREVIATION_COST or SCATTERED_COST
      end
      local distance = typo.distance(token, record.starts)
      if with_tags then
        local in_tags = typo.distance(token, record.tag_starts)
        if in_tags and in_tags < (distance or math.huge) then
          distance = in_tags
        end
      end
      if distance and distance < (cost or math.huge) then
        cost = distance
        mistaken = true
      end
    end
    if not cost then
      return nil
    end
    total = total + cost
  end
  return total, mistaken
end

--[[
  Records matching a query, in alphanumeric order of their name, at most
  limit of them (all when limit is nil).

  kind: nil for all plugins, M.EFFECT (native effects too), M.INSTRUMENT, or
  M.NATIVE for the native effects alone.
  Every word of the query must match the name (see name_score) or appear in
  the vendor or kind. When no record really contains every word, records
  whose name or vendor is a few typing mistakes away are added.

  The order is always alphanumeric (see M.less), so the list stays
  predictable. When typing mistakes were needed, the second result is the
  position of the closest record in the list; otherwise it is nil.

  known: tags in use (see tags.known), for a search with tags; nil searches
  without them. A word or group of words that is a tag must then be a tag of
  the record, or start a word of its name. The third result is the parts of
  the query (see tags.parse), nil without tags.
]]
function M.rank(records, query, limit, kind, known)
  local tokens, required, parts = M.tokens(query or ""), {}, nil
  if known then
    tokens = {}
    parts = tags.parse(query, known)
    for _, part in ipairs(parts) do
      if part.tag then
        required[#required + 1] = part.tag
      else
        tokens[#tokens + 1] = part.word
      end
    end
  end
  local with_tags = known ~= nil

  local function has_required(record)
    for _, tag in ipairs(required) do
      if not tags.matches(record, tag) then
        return false
      end
    end
    return true
  end
  local candidates, matched, clear = {}, {}, #tokens == 0

  for _, record in ipairs(records) do
    if in_filter(record, kind) and has_required(record) then
      local name = names.fold(record.name)
      local how = match(record, name, tokens, with_tags)
      clear = clear or how == "clear"
      candidates[#candidates + 1] = { record = record, name = name }
      if how then
        matched[#matched + 1] = record
      end
    end
  end

  local costs, mistaken = {}, false
  if not clear then
    matched = {}
    for _, candidate in ipairs(candidates) do
      local cost, needed = typo_cost(candidate.record, candidate.name, tokens, with_tags)
      if cost then
        matched[#matched + 1] = candidate.record
        costs[candidate.record] = cost
        mistaken = mistaken or needed
      end
    end
  end

  table.sort(matched, M.less)

  local result, closest = {}, nil
  for i = 1, math.min(limit or #matched, #matched) do
    result[i] = matched[i]
    if mistaken and (not closest or costs[matched[i]] < costs[matched[closest]]) then
      closest = i
    end
  end
  return result, closest, parts
end

return M
