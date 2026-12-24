--[[
  Tests for the pure logic modules. Run from the repository root with a
  standalone Lua 5.1 compatible interpreter:

    luajit tests/run.lua

  Plugin names used here are made up, except a few that check the tag library.
]]

package.path = "tool/?.lua;" .. package.path

local names = require("core.names")
local grouping = require("core.grouping")
local json = require("core.json")
local rank = require("core.rank")
local usage = require("core.usage")
local typo = require("core.typo")
local textfit = require("core.textfit")
local storage = require("storage")

local passed, failed = 0, 0

local function check(condition, label)
  if condition then
    passed = passed + 1
  else
    failed = failed + 1
    print("FAIL: " .. label)
  end
end

local function equal(actual, expected, label)
  check(actual == expected,
    ("%s (expected %s, got %s)"):format(label, tostring(expected), tostring(actual)))
end

local function info(path, name, favorite)
  return {
    path = path, name = name, short_name = name, favorite_name = name,
    is_favorite = favorite == true, is_bridged = false,
  }
end

--------------------------------------------------------------------------------
-- names and grouping

equal(names.normalize("Blue Hall 4 (Stereo)"), "blue hall", "normalize channel and version")
equal(names.normalize("Model 2500"), "model 2500", "normalize keeps a model number")
equal(names.fold("Écho"), "echo", "fold accents")
equal(names.format_of("Audio/Effects/VST3/ABCD"), "VST3", "format VST3")
equal(names.format_of("Audio/Generators/VST/Synth"), "VST", "format VST for an instrument")
equal(names.format_of("Audio/Effects/Native/Delay"), nil, "native device has no format")

do
  local plugins, skipped = grouping.build({
    info("Audio/Effects/Native/Delay", "Delay"),
    info("Audio/Effects/VST/Wobbler", "Acme Audio: Wobbler", true),
    info("Audio/Effects/VST3/1111", "Acme Audio: Wobbler"),
  })
  equal(#plugins, 1, "VST and VST3 builds are merged")
  equal(#skipped, 1, "native device skipped")
  equal(plugins[1].format, "VST3", "VST3 preferred")
  check(plugins[1].is_favorite, "favorite kept")
end

--------------------------------------------------------------------------------
-- records and ranking

local effects = {
  info("Audio/Effects/VST3/E1", "Acme Audio: Wobbler", true),
  info("Audio/Effects/VST3/E2", "Tape Co: Tape Echo"),
  info("Audio/Effects/VST3/E3", "Tape Co: Tape Warmer"),
  info("Audio/Effects/VST3/E4", "Dark Labs: Black Hall"),
  info("Audio/Effects/VST3/E5", "Kote Audio: Kote Leveler"),
  info("Audio/Effects/VST3/E6", "Kote Audio: Leveler Kote"),
  info("Audio/Effects/Native/Delay", "Delay"),
}
local instruments = {
  info("Audio/Generators/VST3/I1", "Synth Corp: Big Pad Synth"),
  info("Audio/Generators/VST/I2", "Synth Corp: Tape Piano"),
  info("Audio/Generators/VST3/I3", "Acme Audio: Wobbler"),
}

local data = usage.new()
local records = rank.build(effects, instruments, data.usage)
equal(#records, 9, "effects and instruments, native devices skipped")

local function find(name, kind)
  for _, record in ipairs(records) do
    if record.name == name and record.kind == kind then
      return record
    end
  end
end

do
  local effect = find("Wobbler", rank.EFFECT)
  local instrument = find("Wobbler", rank.INSTRUMENT)
  check(effect and instrument, "the same name can be an effect and an instrument")
  check(effect.key ~= instrument.key, "an effect and an instrument have their own key")
  equal(find("Tape Piano", rank.INSTRUMENT).format, "VST", "instrument VST build kept")
end

local function names_of(list)
  local out = {}
  for i, record in ipairs(list) do
    out[i] = record.name .. "/" .. record.kind
  end
  return table.concat(out, ", ")
end

local function first(query, kind)
  local result = rank.rank(records, query, 10, kind)[1]
  return result and (result.name .. "/" .. result.kind)
end

equal(first("kote"), "Kote Leveler/Effect", "alphanumeric order among matches")
equal(rank.rank(records, "kote", 10)[2].name, "Leveler Kote", "a word start matches too")
equal(#rank.rank(records, "lev kote", 10), 2, "several words must all match")
equal(first("blkhl"), "Black Hall/Effect", "letters in order")
do
  local found = false
  for _, record in ipairs(rank.rank(records, "bh", 10)) do
    found = found or record.name == "Black Hall"
  end
  check(found, "initials match")
end
equal(first("BIG PAD"), "Big Pad Synth/Instrument", "any case")
equal(first("synth corp"), "Big Pad Synth/Instrument", "vendor words match")
equal(first("instrument tape"), "Tape Piano/Instrument", "kind words match")
equal(#rank.rank(records, "tape", 10), 3, "all kinds")
equal(#rank.rank(records, "tape", 10, rank.EFFECT), 2, "effects only")
equal(#rank.rank(records, "tape", 10, rank.INSTRUMENT), 1, "instruments only")
equal(first("wobbler"), "Wobbler/Effect", "same name: effect before instrument")
equal(#rank.rank(records, "zzz", 10), 0, "no match")
equal(#rank.rank(records, "", 4), 4, "limit")

do
  usage.record(data, find("Tape Piano", rank.INSTRUMENT).key, "2026-12-01 10:00:00")
  usage.record(data, find("Tape Echo", rank.EFFECT).key, "2026-12-02 10:00:00")
  usage.record(data, find("Tape Warmer", rank.EFFECT).key, "2026-11-01 10:00:00")
  usage.record(data, find("Tape Warmer", rank.EFFECT).key, "2026-11-02 10:00:00")
  records = rank.build(effects, instruments, data.usage)
  equal(first(""), "Big Pad Synth/Instrument", "empty query: alphanumeric order, use ignored")
  equal(rank.rank(records, "", 10)[2].name, "Black Hall", "empty query: next name")
  equal(rank.rank(records, "", 10, rank.INSTRUMENT)[1].name, "Big Pad Synth", "empty query with a kind filter")
  equal(first("tape", rank.EFFECT), "Tape Echo/Effect", "use count does not change the order")
  equal(#rank.rank(records, ""), #records, "no limit: every plugin listed")
  equal(find("Tape Warmer", rank.EFFECT).use_count, 2, "use count")
end

--------------------------------------------------------------------------------
-- typing mistakes

do
  equal(typo.allowed("eq"), 0, "2 letters: no mistake")
  equal(typo.allowed("tap"), 1, "3 letters: one mistake")
  equal(typo.allowed("black"), 1, "5 letters: one mistake")
  equal(typo.allowed("wobble"), 2, "6 letters: two mistakes")
  equal(typo.allowed("1176"), 0, "a number: no mistake")

  equal(typo.prefix_distance("tape", "tape", 2), 0, "same text")
  equal(typo.prefix_distance("tpe", "tape", 1), 1, "missing letter")
  equal(typo.prefix_distance("taape", "tape", 1), 1, "extra letter")
  equal(typo.prefix_distance("tale", "tape", 1), 1, "wrong letter")
  equal(typo.prefix_distance("taep", "tape", 1), 1, "swapped letters count once")
  equal(typo.prefix_distance("levle", "leveler", 1), 1, "beginning of a longer text")
  equal(typo.prefix_distance("xyz", "tape", 2), nil, "too far")
  equal(typo.prefix_distance("wobbler", "wob", 2), nil, "text too short")

  -- Every pair of short words, against a plain recursive definition.
  local function reference(a, b)
    if a == "" or b == "" then
      return #a + #b
    end
    local best = math.min(
      reference(a:sub(1, -2), b) + 1,
      reference(a, b:sub(1, -2)) + 1,
      reference(a:sub(1, -2), b:sub(1, -2)) + (a:sub(-1) == b:sub(-1) and 0 or 1))
    if #a > 1 and #b > 1 and a:sub(-1) == b:sub(-2, -2) and a:sub(-2, -2) == b:sub(-1) then
      best = math.min(best, reference(a:sub(1, -3), b:sub(1, -3)) + 1)
    end
    return best
  end
  local words, from = { "" }, 1
  for _ = 1, 4 do
    local to = #words
    for i = from, to do
      words[#words + 1] = words[i] .. "a"
      words[#words + 1] = words[i] .. "b"
    end
    from = to + 1
  end
  local wrong = 0
  for _, a in ipairs(words) do
    for _, b in ipairs(words) do
      local expected = math.huge
      for i = 0, #b do
        expected = math.min(expected, reference(a, b:sub(1, i)))
      end
      for limit = 0, 2 do
        local wanted = expected <= limit and expected or nil
        if typo.prefix_distance(a, b, limit) ~= wanted then
          wrong = wrong + 1
        end
      end
    end
  end
  equal(wrong, 0, "same distances as the plain definition")

  equal(first("wobbelr"), "Wobbler/Effect", "swapped letters")
  equal(first("wibler"), "Wobbler/Effect", "two mistakes in a long word")
  equal(first("blackhlal"), "Black Hall/Effect", "words typed without a space")
  equal(first("tape wramer"), "Tape Warmer/Effect", "a mistake in one word only")
  equal(first("snyth corp"), "Big Pad Synth/Instrument", "a mistake in the vendor")
  equal(#rank.rank(records, "wobbelr", nil, rank.INSTRUMENT), 1, "mistakes with a kind filter")

  local _, closest = rank.rank(records, "tape")
  equal(closest, nil, "no tolerance when a name really matches")

  local close = rank.build({
    info("Audio/Effects/VST3/C1", "A: Marble"),
    info("Audio/Effects/VST3/C2", "A: Warble"),
    info("Audio/Effects/VST3/C3", "A: Warmer"),
    info("Audio/Effects/VST3/C4", "A: Comp 1176"),
  }, {}, {})
  local list, position = rank.rank(close, "warbel")
  equal(names_of(list), "Marble/Effect, Warble/Effect, Warmer/Effect", "similar names in alphanumeric order")
  equal(position, 2, "the closest name is pointed out")
  equal(#rank.rank(close, "warble"), 1, "exact spelling: similar names left out")
  equal(#rank.rank(close, "1178"), 0, "another model number does not match")
end

--------------------------------------------------------------------------------
-- alphanumeric order

do
  local function r(name, vendor, kind) return { name = name, vendor = vendor or "", kind = kind or rank.EFFECT } end
  check(rank.less(r("EQ 2"), r("EQ 10")), "numbers compared by value")
  check(not rank.less(r("EQ 10"), r("EQ 2")), "numbers compared by value, reverse")
  check(rank.less(r("abc"), r("ABD")), "case ignored")
  check(rank.less(r("Écho"), r("Filter")), "accents ignored")
  check(rank.less(r("1176"), r("API")), "a number sorts before a letter")
  check(rank.less(r("Comp", "Acme"), r("Comp", "Zed")), "same name: by vendor")
  check(rank.less(r("Comp", "A", rank.EFFECT), r("Comp", "A", rank.INSTRUMENT)), "same name and vendor: effect first")
end

--------------------------------------------------------------------------------
-- native Renoise effects

do
  local without = rank.build(effects, instruments, {})
  local with = rank.build(effects, instruments, {}, nil, { include_native = true })
  equal(#with, #without + 1, "one native effect added with the option")
  local delay
  for _, record in ipairs(with) do
    if record.name == "Delay" then
      delay = record
    end
  end
  check(delay ~= nil, "native effect listed")
  if delay then
    equal(delay.kind, rank.EFFECT, "native effect kind")
    equal(delay.vendor, "Renoise", "native effect vendor")
    equal(delay.format, "Native", "native effect format")
    equal(delay.path, "Audio/Effects/Native/Delay", "native effect path")
  end
  equal(names_of(rank.rank(with, "", nil, rank.NATIVE)), "Delay/Effect", "native effects only")
  equal(#rank.rank(without, "", nil, rank.NATIVE), 0, "no native effect without the option")
  equal(#rank.rank(with, "delay", nil, rank.EFFECT), 1, "native effects are effects too")
  equal(rank.rank(with, "renoise", 10)[1].name, "Delay", "native effects match the vendor Renoise")
end

--------------------------------------------------------------------------------
-- usage data and storage

do
  check(usage.sanitize({ version = 99 }) == nil, "newer data version is rejected")
  check(usage.sanitize("text") == nil, "non-object data is rejected")
  check(usage.new().settings.include_native == true, "native effects included by default")
  check(usage.sanitize({ version = 2, settings = { include_native = false } }).settings.include_native == false,
    "an option turned off is kept")
  local old = usage.sanitize({ version = 1, settings = { include_native = false }, usage = { a = { count = 3 } } })
  check(old.settings.include_native == true, "version 1 data gets the new default")
  equal(old.usage.a.count, 3, "version 1 counters kept")
  check(usage.new().settings.remember_filter == false, "last filter not remembered by default")
  equal(usage.new().last_filter, "all", "all plugins at first")
  equal(usage.sanitize({ version = 2, last_filter = "effects" }).last_filter, "effects", "last filter kept")
  equal(usage.sanitize({ version = 2, last_filter = 3 }).last_filter, "all", "wrong last filter dropped")
  equal(old.version, 2, "version 1 data is upgraded")
  for _, setting in ipairs({ "kinds", "vendors", "descriptions" }) do
    check(usage.new().settings[setting] == true, setting .. " shown by default")
    check(usage.sanitize({ version = 2, settings = { [setting] = false } }).settings[setting] == false,
      setting .. " stay hidden")
  end
  local widths = usage.sanitize({ version = 2,
    column_widths = { name = 300.7, kind = 5, vendor = "x", description = 9999, other = 3 } }).column_widths
  equal(widths.name, 300, "column width kept, as an integer")
  equal(widths.kind, usage.MIN_COLUMN_WIDTH, "column not too narrow")
  equal(widths.vendor, 150, "wrong width replaced by the default")
  equal(widths.description, usage.MAX_COLUMN_WIDTH, "column not too wide")
  equal(widths.other, nil, "unknown column dropped")
  usage.new().column_widths.name = 1
  equal(usage.new().column_widths.name, 240, "default widths not shared")
  check(usage.sanitize({ version = 2, settings = { include_native = "yes" } }).settings.include_native == true,
    "a non boolean option is dropped")
  check(usage.sanitize({ version = 1, settings = { open_editor = true } }).settings.open_editor == nil,
    "the old editor option is dropped")
  local odd = usage.sanitize({ version = 1, usage = { a = { count = "many" }, b = { count = 2 }, [1] = {} } })
  equal(odd.usage.a, nil, "wrong count dropped")
  equal(odd.usage.b.count, 2, "valid entry kept")
  equal(odd.usage.b.last, "", "missing date becomes empty")

  equal(storage.data_dir_from_bundle(
    "C:\\Users\\someone\\AppData\\Roaming\\Renoise\\V3.5.5\\Scripts\\Tools\\com.example.Tool.xrnx\\",
    "com.example.Tool"),
    "C:\\Users\\someone\\AppData\\Roaming\\Renoise\\com.example.Tool\\", "data folder on Windows")
  equal(storage.data_dir_from_bundle("/somewhere/else/tool.xrnx/", "x"), nil, "unusual bundle location")

  local separator = package.config:sub(1, 1)
  storage.dir = (os.getenv("TEMP") or os.getenv("TMPDIR") or ".") .. separator
  storage.path = storage.dir .. "vst-quick-search-test-userdata.json"
  os.remove(storage.path)

  check(storage.save(data), "save")
  local loaded, warning = storage.load()
  equal(warning, nil, "load without warning")
  equal(json.encode(loaded), json.encode(usage.sanitize(data)), "save and load round trip")

  local file = io.open(storage.path, "wb")
  file:write("{ broken")
  file:close()
  local fresh, corrupt_warning = storage.load()
  check(corrupt_warning ~= nil, "a corrupt file gives a warning")
  equal(next(fresh.usage), nil, "a corrupt file gives fresh data")
  local backup = corrupt_warning and corrupt_warning:match("set aside as (.-%.json)")
  check(backup ~= nil, "the corrupt file is set aside")
  if backup then
    os.remove(backup)
  end
  os.remove(storage.path)
end

--------------------------------------------------------------------------------
-- textfit

do
  equal(textfit.fit("Wobbler", 200), "Wobbler", "short text kept")
  local fitted, shortened = textfit.fit("A Very Long Plugin Name For A Narrow Column", 100)
  check(shortened and fitted:sub(-3) == "...", "long text shortened")
  check(textfit.width(fitted) <= 100, "shortened text fits")
  check(textfit.width("abc", "big") > textfit.width("abc"), "big font is wider")
end

--------------------------------------------------------------------------------
-- tags: data files

local tags = require("core.tags")
local tagging = require("core.tagging")
local guess = require("core.guess")
local library, library_problems = tagging.load()

do
  equal(table.concat(library_problems, "; "), "", "the tag library has no contradiction")
  local categories = library.types
  for _, kind in ipairs({ "Effect", "Instrument" }) do
    local lib = library[kind]
    for tag, entry in pairs(lib.index.tags) do
      check(categories[entry.category] ~= nil, "category of " .. tag)
      equal(tags.clean(tag)[1], tag, "tag written as a clean tag: " .. tag)
    end
    for _, rule in ipairs(lib.keywords.rules) do
      check(categories[rule.category] ~= nil, "category of a rule: " .. rule.category)
    end
    for category, list in pairs(lib.keywords.finer) do
      check(categories[category] ~= nil, "finer category: " .. category)
      for _, pair in ipairs(list) do
        check(lib.index.tags[pair[2]] ~= nil, "guessed tag exists: " .. pair[2])
      end
    end
  end
  for _, kind in ipairs({ "Effect", "Instrument" }) do
    for tag, entry in pairs(library[kind].index.tags) do
      check(type(entry.description) == "string" and #entry.description <= 120, "description of the tag " .. tag)
    end
    for _, rule in ipairs(library[kind].keywords.rules) do
      check(library.type_descriptions[rule.category] ~= nil, "description of the category " .. rule.category)
    end
  end
  equal(guess.from_name("Dusty Tape Echo", library.Effect.keywords).tag, "tape delay", "effect guessed")
  equal(guess.from_name("Old Upright Piano", library.Instrument.keywords).tag, "piano", "instrument guessed")
  equal(guess.from_name("Zorblax", library.Instrument.keywords), nil, "nothing guessed")
end

--------------------------------------------------------------------------------
-- tags: records and search

do
  local function build(data)
    local records = rank.build({
      info("Audio/Effects/Native/mpReverb 2", "mpReverb 2"),
      info("Audio/Effects/VST3/1", "FabFilter: Pro-Q 3"),
      info("Audio/Effects/VST3/2", "Dusty Labs: Tape Echo (Mono)"),
      info("Audio/Effects/VST3/3", "Dusty Labs: Tape Echo (Stereo)"),
      info("Audio/Effects/VST3/4", "Dusty Labs: Megalimiter Zed"),
      info("Audio/Effects/VST3/5", "Dusty Labs: Zorblax", true),
    }, {
      info("Audio/Generators/VST3/6", "Xfer Records: Serum 2"),
      info("Audio/Generators/VST3/7", "Dusty Labs: Upright Piano"),
    }, {}, nil, { include_native = true })
    tagging.apply(records, data, library)
    local by_name = {}
    for _, record in ipairs(records) do
      by_name[record.name] = record
    end
    return records, by_name
  end
  local function found(records, query)
    local list, closest, parts = rank.rank(records, query, nil, nil, tags.known(records))
    local out = {}
    for i, record in ipairs(list) do
      out[i] = record.name
    end
    return table.concat(out, "|"), closest, parts
  end

  local tag_data = require("core.tag_data")
  local data = tag_data.new()
  check(usage.new().settings.tags == false, "tags are off by default")
  local records, by_name = build(data)
  equal(by_name["mpReverb 2"].tag, "algorithmic reverb", "native effect tagged")
  equal(by_name["Pro-Q 3"].types[2], "eq", "broader tag of the category")
  equal(by_name["Serum 2"].tag, "wavetable synth", "instrument tagged")
  equal(by_name["Upright Piano"].tag, "piano", "unknown instrument tagged from its name")
  equal(by_name["Zorblax"].tag, "", "no tag for an unknown name")

  equal(by_name["Pro-Q 3"].description,
    "Precise parametric EQ with dynamic bands and spectrum display. The surgical all-rounder.", "own description")
  equal(by_name["mpReverb 2"].description, "Algorithmic reverb with more settings than Reverb.", "native effect described")
  equal(by_name["Upright Piano"].description, "Acoustic piano.", "description of the main tag")
  check(#by_name["Megalimiter Zed"].description > 0, "description of the category")
  equal(by_name["Zorblax"].description, "", "no description for an unknown name")
  check(rank.rank(records, "surgical")[1] == nil, "descriptions are not searched")

  local echo_key = by_name["Tape Echo (Mono)"].tag_key
  tagging.apply(records, data, library, { [echo_key] = "My echo" })
  equal(by_name["Tape Echo (Stereo)"].description, "My echo", "own text on all layouts")
  check(by_name["Tape Echo (Stereo)"].default_description:find("ape") ~= nil, "default description still known")
  tagging.apply(records, data, library, {})
  check(by_name["Tape Echo (Mono)"].description ~= "My echo", "back to the default description")
  local describe = require("core.describe")
  equal(describe.clean("  two\n lines "), "two lines", "description on one line")
  local long = describe.clean(("\195\169"):rep(150))
  check(#long <= 200 and #long % 2 == 0, "long text cut between two letters")
  equal(usage.sanitize({ version = 2, descriptions = { a = " ok ", b = 3, c = " " } }).descriptions.a, "ok",
    "own description kept")
  equal(usage.sanitize({ version = 2, descriptions = { b = 3, c = " " } }).descriptions.c, nil,
    "empty description dropped")

  equal(found(records, "synth"), "Serum 2", "search by a broad tag")
  equal(found(records, "wavetable"), "Serum 2", "part of a tag")
  equal(found(records, "synht"), "Serum 2", "typing mistake in a tag")
  equal(found(records, "dusty delay"), "Tape Echo (Mono)|Tape Echo (Stereo)", "vendor and tag")
  equal(found(records, "favorites"), "Zorblax", "favorites")
  equal(found(records, "limiter"), "Megalimiter Zed", "a name that contains a tag is not hidden")
  check(rank.rank(records, "wavetable")[1] == nil, "tags are not searched when they are off")
  equal(found(records, ""), "Megalimiter Zed|mpReverb 2|Pro-Q 3|Serum 2|Tape Echo (Mono)|Tape Echo (Stereo)|Upright Piano|Zorblax",
    "everything in alphanumeric order")

  -- The user's own tags, shared by the channel layouts of a plugin.
  tag_data.add_tags(data, by_name["Tape Echo (Mono)"].tag_key, { "Live Set", "freeware" })
  records, by_name = build(data)
  equal(table.concat(by_name["Tape Echo (Stereo)"].custom_tags, ","), "live set,freeware", "own tags on all layouts")
  local text, _, parts = found(records, "live set delay")
  equal(text, "Tape Echo (Mono)|Tape Echo (Stereo)", "own tag of two words and default tag")
  equal(#parts, 2, "two pills")
  check(parts[1].custom and not parts[2].custom, "own tag told from a default one")
  equal(tags.without(parts, 1), "delay", "pill removed from the search")

  -- Main tag: replaced, removed, back to the default.
  tag_data.set_main_tag(data, by_name["Zorblax"].tag_key, "plate reverb")
  records, by_name = build(data)
  equal(found(records, "reverb"), "mpReverb 2|Zorblax", "main tag chosen by the user, with its broader tag")
  tag_data.set_main_tag(data, by_name["Zorblax"].tag_key, nil)
  equal(data.plugins[by_name["Zorblax"].tag_key], nil, "default main tag: nothing stored")
  tag_data.set_main_tag(data, by_name["Serum 2"].tag_key, "")
  records, by_name = build(data)
  equal(by_name["Serum 2"].tag, "", "main tag removed")

  -- Stored data: format, colors, cleaning.
  local key = by_name["Tape Echo (Mono)"].tag_key
  equal(key, "Effect|dusty labs|tape echo", "key of a plugin in the tags file")
  tag_data.set_color(data, "Freeware", "Blue")
  data = tag_data.sanitize(json.decode(json.encode(data)))
  equal(data.tag_colors.freeware, "Blue", "color kept after saving and loading")
  equal(data.plugins[by_name["Serum 2"].tag_key].tag, "", "removed main tag kept after saving and loading")
  tag_data.remove_tag(data, key, "LIVE SET")
  equal(table.concat(data.plugins[key].custom_tags, ","), "freeware", "tag removed")
  tag_data.remove_tag(data, key, "freeware")
  equal(data.plugins[key], nil, "entry without any tag dropped")
  tag_data.set_color(data, "freeware", nil)
  equal(next(data.tag_colors), nil, "color back to automatic")
  equal(tag_data.sanitize("text"), nil, "not an object")
  equal(tag_data.sanitize({ version = 2 }), nil, "newer version refused")
  local odd = tag_data.sanitize({ version = 1, tag_colors = { a = "Beige" },
    plugins = { a = 3, b = { custom_tags = "x", tag = 4 }, c = { custom_tags = { 1, "ok" } } } })
  equal(odd.plugins.b, nil, "wrong tags dropped")
  equal(odd.plugins.c.custom_tags[1], "ok", "valid tag kept")
  equal(odd.tag_colors.a, nil, "unknown color dropped")

  -- The tags file: changes made elsewhere are never lost.
  local tag_file = require("tag_file")
  local separator = package.config:sub(1, 1)
  local dir = (os.getenv("TEMP") or os.getenv("TMPDIR") or ".") .. separator
  tag_file.init("", dir)
  equal(tag_file.path, dir .. "tags.json", "fallback folder")
  tag_file.path = dir .. "vst-quick-search-test-tags.json"
  os.remove(tag_file.path)
  equal(next(tag_file.load().plugins), nil, "missing file: no tags")
  local function write(text)
    local file = io.open(tag_file.path, "wb")
    file:write(text)
    file:close()
  end
  local function read()
    local file = io.open(tag_file.path, "rb")
    local text = file:read("*a")
    file:close()
    return text
  end
  write('{"version": 1, "plugins": {"Effect|a|b": {"custom_tags": ["elsewhere"]}}, "tag_colors": {}}')
  local updated = tag_file.update(function(d) tag_data.add_tags(d, "Effect|a|b", "here") end)
  equal(table.concat(updated.plugins["Effect|a|b"].custom_tags, ","), "elsewhere,here", "change made on the latest file")
  equal(json.encode(tag_file.load()), json.encode(updated), "change written")
  for _, text in ipairs({ "{ broken", '{"version": 99}' }) do
    write(text)
    equal(tag_file.update(function() end), nil, "unusable file refused")
    equal(read(), text, "unusable file left as it is")
  end
  os.remove(tag_file.path)
end

--------------------------------------------------------------------------------
-- performance: ranking 1000 records

do
  local many = {}
  for i = 1, 1000 do
    many[i] = info("Audio/Effects/VST3/" .. i, ("Vendor %d: Plugin Number %d"):format(i % 20, i))
  end
  local big = rank.build(many, {}, {})
  local started = os.clock()
  for _ = 1, 10 do
    rank.rank(big, "plgn 42", 60)
  end
  local per_run_ms = (os.clock() - started) * 1000 / 10
  check(per_run_ms < 50, ("ranking 1000 records takes %.2f ms"):format(per_run_ms))

  started = os.clock()
  for _ = 1, 10 do
    rank.rank(big, "plguni nubmer")
  end
  per_run_ms = (os.clock() - started) * 1000 / 10
  check(per_run_ms < 50, ("1000 records with typing mistakes takes %.2f ms"):format(per_run_ms))
  print(("1000 records with typing mistakes: %.2f ms"):format(per_run_ms))

  started = os.clock()
  tagging.apply(big, require("core.tag_data").new(), library)
  local known = tags.known(big)
  print(("Tags given to 1000 records: %.2f ms"):format((os.clock() - started) * 1000))
  started = os.clock()
  for _ = 1, 10 do
    rank.rank(big, "plguni compresor", nil, nil, known)
  end
  per_run_ms = (os.clock() - started) * 1000 / 10
  print(("The same with tags: %.2f ms"):format(per_run_ms))
  check(per_run_ms < 50, ("1000 records with tags takes %.2f ms"):format(per_run_ms))
end

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
