--[[
  rank.lua

  Pure Lua (no Renoise API calls): builds the searchable records from the
  effect and instrument plugin lists, and ranks them for a query.
]]

local names = require("core.names")
local grouping = require("core.grouping")

local M = {}

M.EFFECT = "Effect"
M.INSTRUMENT = "Instrument"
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
  is_favorite, use_count, last_used, haystack }.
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
      -- One key per kind: an effect and an instrument may share a name.
      local key = kind .. "|" .. plugin.key
      local used = usage[key]
      records[#records + 1] = {
        key = key,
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

--[[
  Records matching a query, in alphanumeric order of their name, at most
  limit of them (all when limit is nil).

  kind: nil for all plugins, or M.EFFECT or M.INSTRUMENT.
  Every word of the query must match the name (see name_score) or appear in
  the vendor or kind. The scores only decide what matches; the order is
  always alphanumeric (see M.less), so the list stays predictable.
]]
function M.rank(records, query, limit, kind)
  local tokens = M.tokens(query or "")
  local scored = {}

  for _, record in ipairs(records) do
    if not kind or record.kind == kind then
      local score = 0
      if #tokens > 0 then
        local name = names.fold(record.name)
        for _, token in ipairs(tokens) do
          local best = name_score(name, token)
          if not best and record.haystack:find(token, 1, true) then
            best = 10
          end
          if not best then
            score = nil
            break
          end
          score = score + best
        end
      end
      if score then
        scored[#scored + 1] = { record = record, score = score }
      end
    end
  end

  table.sort(scored, function(a, b)
    return M.less(a.record, b.record)
  end)

  local result = {}
  for i = 1, math.min(limit or #scored, #scored) do
    result[i] = scored[i].record
  end
  return result
end

return M
