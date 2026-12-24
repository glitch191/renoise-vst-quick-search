--[[
  VST Quick Search

  Press a key, type a few letters of a VST or VST3 plugin name, choose with
  the arrow keys and press Enter. An effect is inserted at the end of the
  selected track's DSP chain; an instrument is loaded in the selected
  instrument slot, or in a new slot with Shift+Enter.

  This file wires the pure logic (core/), the user data (storage.lua),
  the Renoise API (devices.lua) and the window (quick.lua) together.
]]

local rank = require("core.rank")
local usage = require("core.usage")
local tags = require("core.tags")
local tagging = require("core.tagging")
local tag_data = require("core.tag_data")
local describe = require("core.describe")
local storage = require("storage")
local tag_file = require("tag_file")
local devices = require("devices")
local quick = require("quick")

local TOOL_NAME = "VST Quick Search"
local TOOL_ID = "com.glitch191.VstQuickSearch"
local MAIN_MENU = "Main Menu:Tools:" .. TOOL_NAME

local tool = renoise.tool()

-- Shared state and actions, used by this file and by the window.
local app = {
  name = TOOL_NAME,
  records = {},
  data = usage.new(),
  listeners = {},
  -- Tags in use (see tags.known); nil when the tags are turned off.
  known_tags = nil,
  -- The user's tags (see core/tag_data.lua).
  tag_data = tag_data.new(),
}

-- The default tags (see tagging.load), loaded the first time they are used.
local tag_library = nil

local effect_infos, instrument_infos = {}, {}

local function status(message)
  renoise.app():show_status(TOOL_NAME .. ": " .. message)
end

-- Give their tags and descriptions to the records, when one of them is used.
local function refresh_tags()
  local settings = app.data.settings
  app.known_tags = nil
  if settings.tags or settings.descriptions then
    tag_library = tag_library or tagging.load()
    tagging.apply(app.records, app.tag_data, tag_library, app.data.descriptions)
  end
  if settings.tags then
    app.known_tags = tags.known(app.records)
  end
end

-- Read the tags file again. When it cannot be used, the tags already read
-- are kept and the file is left alone.
local function load_tags()
  local data, err = tag_file.load()
  if data then
    app.tag_data = data
  else
    status("could not read the tags in " .. tag_file.path .. " (" .. tostring(err) .. ").")
  end
end

local function refresh()
  app.records = rank.build(effect_infos, instrument_infos, app.data.usage, nil,
    { include_native = app.data.settings.include_native })
  refresh_tags()
  for _, listener in ipairs(app.listeners) do
    listener()
  end
end

-- Read the plugin lists again. Renoise gives no notification for a plugin
-- rescan, so this runs on every new song and from "Rescan Plugins".
function app.rescan(silent)
  local effects = devices.fetch_effect_infos()
  local instruments = devices.fetch_instrument_infos()
  if not effects and not instruments then
    -- No song yet (early in startup): app_new_document will scan.
    return
  end
  effect_infos = effects or {}
  instrument_infos = instruments or {}
  refresh()
  if not silent then
    local count = { [rank.EFFECT] = 0, [rank.INSTRUMENT] = 0 }
    for _, record in ipairs(app.records) do
      count[record.kind] = count[record.kind] + 1
    end
    status(("%d effects and %d instruments found."):format(count[rank.EFFECT], count[rank.INSTRUMENT]))
  end
end

local function confirm_replace(record)
  local answer = renoise.app():show_prompt(TOOL_NAME,
    ("The selected instrument slot is not empty.\n\nReplace its content with '%s'?"):format(record.name),
    { "Replace", "Cancel" })
  return answer == "Replace"
end

-- True when the selected instrument slot holds samples or a plugin.
function app.instrument_slot_in_use()
  return devices.instrument_slot_in_use()
end

-- Where a plugin of this kind would go, for the window.
function app.target_text(kind)
  return devices.target_text(kind)
end

-- Write the user data: options, column widths, descriptions,
-- last filter and usage counters.
function app.save()
  local saved, err = storage.save(app.data)
  if not saved then
    status("could not save the settings and usage counters (" .. tostring(err) .. ").")
  end
end

-- Change an on/off option (see core/usage.lua) from the window.
function app.set_option(setting, value)
  app.data.settings[setting] = value
  if setting == "tags" and value then
    load_tags()
  end
  app.save()
  refresh()
end

-- Replace the description of a plugin, for all its channel layouts. An empty
-- text, or the default one, goes back to the default.
function app.set_description(record, text)
  text = describe.clean(text)
  if text == "" or text == record.default_description then
    text = nil
  end
  app.data.descriptions[record.tag_key] = text
  app.save()
  refresh()
end

-- Changes to the tags, from the panel of the window (see core/tag_data.lua).
local function change_tags(change)
  local data, err = tag_file.update(change)
  if data then
    app.tag_data = data
  else
    status("could not save the tags in " .. tag_file.path .. " (" .. tostring(err) .. ").")
  end
  refresh_tags()
  for _, listener in ipairs(app.listeners) do
    listener()
  end
end

function app.add_tags(record, new)
  change_tags(function(data) tag_data.add_tags(data, record.tag_key, new) end)
end

function app.remove_tag(record, tag)
  change_tags(function(data) tag_data.remove_tag(data, record.tag_key, tag) end)
end

-- tag: "" for no main tag. Choosing the default again drops the replacement.
function app.set_main_tag(record, tag)
  if tag == record.default_tag then
    tag = nil
  end
  change_tags(function(data) tag_data.set_main_tag(data, record.tag_key, tag) end)
end

function app.set_tag_color(tag, color)
  change_tags(function(data) tag_data.set_color(data, tag, color) end)
end

-- Default tags offered for a kind of plugin.
function app.default_tags(kind)
  return tag_library and tag_library[kind].names or {}
end

-- Insert an effect or load an instrument. Returns true on success.
-- options.new_slot loads an instrument in a new slot (ignored for effects).
-- options.open_editor opens the plugin's window afterwards, when it has one.
function app.insert(record, options)
  options = options or {}
  local open_editor = options.open_editor == true
  local ok, message
  if record.kind == rank.INSTRUMENT then
    ok, message = devices.load_instrument(record, confirm_replace,
      { new_slot = options.new_slot, open_editor = open_editor })
  else
    ok, message = devices.insert_effect(record, { open_editor = open_editor })
  end
  if not ok then
    if message then
      status(message)
    end
    return false
  end
  usage.record(app.data, record.key, os.date("%Y-%m-%d %H:%M:%S"))
  app.save()
  refresh()
  status((record.kind == rank.INSTRUMENT and "loaded " or "inserted ") .. record.name .. ".")
  return true
end

function app.open()
  if #app.records == 0 then
    app.rescan(true)
  end
  -- The tags file may have changed since the last time.
  if app.data.settings.tags then
    load_tags()
    refresh()
  end
  quick.show()
end

--------------------------------------------------------------------------------
-- Startup

storage.init(tool.bundle_path, TOOL_ID)
tag_file.init(tool.bundle_path, storage.dir)
do
  local data, warning = storage.load()
  app.data = data
  if warning then
    renoise.app():show_warning(TOOL_NAME .. "\n\n" .. warning)
  end
end

quick.init(app)

tool:add_menu_entry { name = MAIN_MENU .. ":Open...", invoke = function() app.open() end }
tool:add_menu_entry { name = MAIN_MENU .. ":Rescan Plugins", invoke = function() app.rescan() end }

-- Assignable in Renoise's preferences, Keys tab. Scoped bindings only fire
-- while that part of Renoise has the keyboard focus.
local function open_once(repeated)
  if not repeated then
    app.open()
  end
end
for _, scope in ipairs({ "Global", "DSPs Chain", "Instrument Box" }) do
  tool:add_keybinding { name = scope .. ":Tools:" .. TOOL_NAME, invoke = open_once }
end

local function on_song_available()
  app.rescan(true)
end

tool.tool_finished_loading_observable:add_notifier(on_song_available)
tool.app_new_document_observable:add_notifier(on_song_available)
