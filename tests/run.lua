--[[
  Tests for the pure logic modules. Run from the repository root with a
  standalone Lua 5.1 compatible interpreter:

    luajit tests/run.lua

  All plugin names used here are made up for the tests.
]]

package.path = "tool/?.lua;" .. package.path

local names = require("core.names")
local grouping = require("core.grouping")
local json = require("core.json")
local rank = require("core.rank")
local usage = require("core.usage")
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
  equal(rank.rank(with, "renoise", 10)[1].name, "Delay", "native effects match the vendor Renoise")
end

--------------------------------------------------------------------------------
-- usage data and storage

do
  check(usage.sanitize({ version = 99 }) == nil, "newer data version is rejected")
  check(usage.sanitize("text") == nil, "non-object data is rejected")
  check(usage.new().settings.include_native == false, "options are off by default")
  check(usage.sanitize({ version = 1, settings = { include_native = true } }).settings.include_native == true,
    "an option set to true is kept")
  check(usage.sanitize({ version = 1, settings = { include_native = "yes" } }).settings.include_native == false,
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
end

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
