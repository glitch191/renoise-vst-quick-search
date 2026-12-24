--[[
  tagging.lua

  Pure Lua (no Renoise API calls): gives its tags and its description to
  each record of core/rank.lua. The tags have two sources:

    - the default tags of the tag library, or a guess from the name;
    - the tags chosen by the user (see core/tag_data.lua), which win.

  A tagged record has these more fields (see core/tags.lua):
    tag_key      where its tags are stored: "Effect|vendor|name". The
                 channel layouts and versions of a plugin share their tags.
    default_tag  main tag before any change by the user, or ""
    tag          main tag, or ""
    types        main tag, then the broader tags of its category
    custom_tags  the user's own tags
    tag_text     all of them folded, for the search
    tag_starts   the same for typing mistakes (see core/typo.lua)
    description  what it does: the text written by the user, else the default
    default_description  its own description, else the one of its main tag,
                 else the one of its category, or ""
]]

local names = require("core.names")
local library = require("core.library")
local guess = require("core.guess")
local describe = require("core.describe")
local tag_data = require("core.tag_data")
local typo = require("core.typo")

local M = {}

local EFFECT, INSTRUMENT = "Effect", "Instrument"

local function append(list, more)
  local result = {}
  for _, source in ipairs({ list, more }) do
    for _, item in ipairs(source) do
      result[#result + 1] = item
    end
  end
  return result
end

--[[
  Builds the tag library from the files of data/. Returns
    { types, type_descriptions, [kind] = { index, keywords, names, descriptions } }
  and the list of problems found (see library.build and describe.build).
]]
function M.load()
  local native = require("data.native_effects")
  local effects, problems = library.build(
    append(require("data.tag_list"), native.tags),
    append(require("data.tag_plugins"), native.plugins))
  local instruments, more = library.build(
    require("data.instrument_tags"), require("data.instrument_plugins"))
  local effect_texts, texts_problems = describe.build(
    append(require("data.descriptions"), native.descriptions))
  local instrument_texts, texts_more = describe.build(require("data.instrument_descriptions"))
  problems = append(append(problems, more), append(texts_problems, texts_more))
  local function sorted(list)
    local copy = append(list, {})
    table.sort(copy, names.less)
    return copy
  end
  return {
    types = require("data.tag_types"),
    type_descriptions = require("data.type_descriptions"),
    [EFFECT] = {
      index = effects, keywords = require("data.keywords"), names = sorted(effects.names),
      descriptions = effect_texts,
    },
    [INSTRUMENT] = {
      index = instruments, keywords = require("data.instrument_keywords"), names = sorted(instruments.names),
      descriptions = instrument_texts,
    },
  }, problems
end

-- Default main tag of a plugin and its category, or "" and nil.
local function default_tag(lib, types, record)
  local known = library.find(lib.index, record.name, record.vendor)
  if known then
    return known.tag, lib.index.tags[known.tag].category
  end
  local guessed = guess.from_name(record.name, lib.keywords)
  if guessed then
    local broad = (types[guessed.category] or {})[1]
    return guessed.tag or broad or "", guessed.category
  end
  return "", nil
end

-- Give their tags to all records (see above). data: see core/tag_data.lua.
-- descriptions: the ones written by the user, tag_key -> text (optional).
function M.apply(records, data, lib, descriptions)
  -- Channel layouts of a plugin share the same default tag.
  local defaults = {}
  for _, record in ipairs(records) do
    record.tag_key = tag_data.key(record.kind, record.plugin_id)
    local default = defaults[record.tag_key]
    if not default then
      local tag, category = default_tag(lib[record.kind], lib.types, record)
      default = { tag = tag, category = category,
        description = describe.find(lib[record.kind].descriptions, record.name, record.vendor) }
      defaults[record.tag_key] = default
    end
    local own = data.plugins[record.tag_key] or {}

    record.default_tag = default.tag
    record.tag = own.tag or default.tag

    -- A tag chosen by the user has the category it has in the library.
    local entry = lib[record.kind].index.tags[record.tag]
    local category = entry and entry.category or (record.tag == default.tag and default.category) or nil
    record.default_description = default.description or (entry and entry.description)
      or lib.type_descriptions[category] or ""
    record.description = descriptions and descriptions[record.tag_key] or record.default_description
    record.types = {}
    if record.tag ~= "" then
      record.types[1] = record.tag
    end
    for _, tag in ipairs(category and lib.types[category] or {}) do
      if tag ~= record.tag then
        record.types[#record.types + 1] = tag
      end
    end

    record.custom_tags = own.custom_tags or {}

    record.tag_text = names.fold(table.concat(append(record.types, record.custom_tags), " "))
    record.tag_starts = typo.starts(record.tag_text)
  end
end

return M
