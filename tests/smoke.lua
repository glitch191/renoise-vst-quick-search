--[[
  Smoke test of main.lua and quick.lua against a minimal fake of the
  Renoise API. It cannot prove that the tool works in Renoise, but it runs
  every code path once and catches Lua errors: startup, scan, key bindings,
  typing, the kind filter, inserting an effect, loading an instrument in
  an empty or a used slot, and closing the window.

    luajit tests/smoke.lua

  The plugin lists are made up for the test.
]]

package.path = "tool/?.lua;" .. package.path

local separator = package.config:sub(1, 1)
local temp = (os.getenv("TEMP") or os.getenv("TMPDIR") or ".") .. separator
local failures = 0

local function check(condition, label)
  if not condition then
    failures = failures + 1
    print("FAIL: " .. label)
  end
end

--------------------------------------------------------------------------------
-- Fake Renoise API

local function observable()
  local notifiers = {}
  return {
    add_notifier = function(_, fn) notifiers[#notifiers + 1] = fn end,
    has_notifier = function(_, fn)
      for _, other in ipairs(notifiers) do
        if other == fn then
          return true
        end
      end
      return false
    end,
    remove_notifier = function(_, fn)
      for i, other in ipairs(notifiers) do
        if other == fn then
          table.remove(notifiers, i)
          return
        end
      end
      error("notifier not found")
    end,
    count = function() return #notifiers end,
    fire = function()
      for _, fn in ipairs({ unpack(notifiers) }) do
        fn()
      end
    end,
  }
end

local function info(path, name)
  return { path = path, name = name, short_name = name, favorite_name = name,
    is_favorite = false, is_bridged = false }
end

local effect_infos = {
  info("Audio/Effects/Native/Delay", "Delay"),
  info("Audio/Effects/VST3/E1", "Dark Labs: Black Hall"),
  info("Audio/Effects/VST3/E2", "Tape Co: Tape Echo"),
}
local instrument_infos = {
  info("Audio/Generators/VST3/I1", "Synth Corp: Big Pad Synth"),
  info("Audio/Generators/VST3/I2", "Synth Corp: Tape Piano"),
}

local function paths(list)
  local out = {}
  for i, item in ipairs(list) do
    out[i] = item.path
  end
  return out
end

local last_device = nil
local track = { name = "Track 01", devices = { "mixer" }, available_device_infos = effect_infos, available_devices = paths(effect_infos) }
function track:insert_device_at(path, index)
  assert(index >= 2 and index <= #self.devices + 1, "invalid device index " .. tostring(index))
  table.insert(self.devices, index, path)
  last_device = { path = path, external_editor_available = true, external_editor_visible = false }
  return last_device
end

local function new_instrument()
  local inst = { name = "", samples = {}, cleared = 0 }
  inst.plugin_properties = {
    available_plugin_infos = instrument_infos,
    available_plugins = paths(instrument_infos),
    plugin_loaded = false,
    loaded_path = nil,
    plugin_device = nil,
  }
  function inst.plugin_properties:load_plugin(path)
    self.loaded_path = path
    self.plugin_loaded = true
    self.plugin_device = { external_editor_available = true, external_editor_visible = false }
    return true
  end
  function inst:clear()
    self.cleared = self.cleared + 1
    self.samples = {}
    self.plugin_properties.plugin_loaded = false
    self.plugin_properties.loaded_path = nil
  end
  return inst
end
local instrument = new_instrument()

local undo_descriptions = {}
-- selected_instrument follows selected_instrument_index, as in Renoise.
local song = setmetatable({
  selected_track = track, selected_track_device_index = 0,
  instruments = { instrument }, selected_instrument_index = 1,
}, {
  __index = function(t, k)
    if k == "selected_instrument" then
      return rawget(t, "instruments")[rawget(t, "selected_instrument_index")]
    end
  end,
})
function song:describe_undo(text) undo_descriptions[#undo_descriptions + 1] = text end
function song:insert_instrument_at(index)
  table.insert(self.instruments, index, new_instrument())
end

-- Folders as in Renoise, so that the data files are found as usual.
local config = temp .. "vst-quick-search-smoke" .. separator
local data_dir = config .. "com.glitch191.VstQuickSearch" .. separator
local tags_dir = config .. "com.glitch191.PluginTags" .. separator
local menu_entries, keybindings, statuses, prompts = {}, {}, {}, {}
local prompt_answer = "Replace"
local tool = {
  bundle_path = config .. table.concat({ "V3.5.5", "Scripts", "Tools", "com.glitch191.VstQuickSearch.xrnx", "" }, separator),
  app_new_document_observable = observable(),
  tool_finished_loading_observable = observable(),
  app_idle_observable = observable(),
}
function tool:add_menu_entry(entry)
  assert(not menu_entries[entry.name], "duplicate menu entry " .. entry.name)
  menu_entries[entry.name] = entry.invoke
end
function tool:add_keybinding(binding)
  assert(not keybindings[binding.name], "duplicate key binding " .. binding.name)
  keybindings[binding.name] = binding.invoke
end

-- Like in Renoise, a ViewBuilder instance only offers view constructors;
-- the DEFAULT_* constants live on the renoise.ViewBuilder class.
local VIEW_KINDS = {
  column = true, row = true, space = true, text = true, button = true, popup = true,
  checkbox = true, textfield = true, multiline_textfield = true, scrollbar = true,
}
local view_meta = {}
view_meta.__index = view_meta
function view_meta:add_child(child) self.children[#self.children + 1] = child end
local vb_meta = {
  __index = function(_, key)
    if not VIEW_KINDS[key] then
      error(("unknown property or function '%s' for an object of type 'ViewBuilder'"):format(key), 2)
    end
    return function(_, properties)
      local view = setmetatable({ kind = key, children = {} }, view_meta)
      for name, value in pairs(properties or {}) do
        if type(name) == "number" then
          view.children[#view.children + 1] = value
        else
          view[name] = value
        end
      end
      return view
    end
  end,
}

local dialog = nil
renoise = {
  API_VERSION = 6.2,
  tool = function() return tool end,
  song = function() return song end,
  ViewBuilder = setmetatable({
    DEFAULT_CONTROL_MARGIN = 4, DEFAULT_CONTROL_SPACING = 2, DEFAULT_CONTROL_HEIGHT = 18,
    DEFAULT_DIALOG_MARGIN = 8, DEFAULT_DIALOG_SPACING = 8, DEFAULT_DIALOG_BUTTON_HEIGHT = 22,
  }, { __call = function() return setmetatable({}, vb_meta) end }),
  app = function()
    return {
      show_status = function(_, message) statuses[#statuses + 1] = message end,
      show_warning = function(_, message) statuses[#statuses + 1] = message end,
      show_prompt = function(_, title, message, buttons)
        prompts[#prompts + 1] = message
        return prompt_answer
      end,
      show_custom_dialog = function(_, title, content, key_handler)
        dialog = { visible = true, title = title, content = content, key_handler = key_handler }
        function dialog:show() end
        function dialog:close() self.visible = false end
        return dialog
      end,
    }
  end,
}

--------------------------------------------------------------------------------
-- Run

for _, dir in ipairs({ tool.bundle_path, data_dir, tags_dir }) do
  os.execute((separator == "\\" and 'mkdir "%s" 2>nul' or 'mkdir -p "%s"'):format(dir))
end
os.remove(tags_dir .. "tags.json")
os.remove(data_dir .. "userdata.json")

dofile("tool/main.lua")
tool.tool_finished_loading_observable.fire()

check(menu_entries["Main Menu:Tools:VST Quick Search:Open..."], "menu entry")
check(menu_entries["Main Menu:Tools:VST Quick Search:Rescan Plugins"], "rescan menu entry")
for _, scope in ipairs({ "Global", "DSPs Chain", "Instrument Box" }) do
  check(keybindings[scope .. ":Tools:VST Quick Search"], scope .. " key binding")
end

menu_entries["Main Menu:Tools:VST Quick Search:Rescan Plugins"]()
check(statuses[#statuses]:find("3 effects and 2 instruments", 1, true), "rescan counts both kinds")

local find_views
local function target_line(d)
  for _, view in ipairs(find_views(d.content, "text")) do
    if type(view.text) == "string" and (view.text:find("^Goes to") or view.text:find("^Replaces")) then
      return view.text
    end
  end
  return ""
end

find_views = function(view, kind, found)
  found = found or {}
  if type(view) == "table" then
    if view.kind == kind then
      found[#found + 1] = view
    end
    for _, child in ipairs(view.children or {}) do
      find_views(child, kind, found)
    end
  end
  return found
end

local function open()
  keybindings["Global:Tools:VST Quick Search"](false)
  return dialog
end

local function key(d, name, character, flags)
  return d.key_handler(d, { name = name, character = character, modifier_flags = flags or {} })
end

local function type_text(d, text)
  for char in text:gmatch(".") do
    key(d, char, char)
  end
end

local function rows(d)
  local out = {}
  local buttons = find_views(d.content, "button")
  local texts = find_views(d.content, "text")
  for _, button in ipairs(buttons) do
    -- Only the buttons of the list are aligned to the left.
    if button.text ~= "" and button.align == "left" then
      out[#out + 1] = { name = button.text, selected = button.color == "selected_button_back" }
    end
  end
  return out, texts
end

local function status_line(d)
  for _, view in ipairs(find_views(d.content, "text")) do
    if view.style == "disabled" and type(view.text) == "string"
      and (view.text:find("^All plugins") or view.text:find("^Effects only") or view.text:find("^Instruments only")
        or view.text:find("^Native effects only")) then
      return view.text
    end
  end
  return ""
end

-- Repeated key presses do not open a second window.
keybindings["Global:Tools:VST Quick Search"](true)
check(dialog == nil, "a repeated key press is ignored")

local d = open()
check(d and d.visible and d.title == "VST Quick Search", "the window opens")
check(#rows(d) == 5, "all four plugins and the native effect listed with an empty search")
check(status_line(d):find("^All plugins"), "status shows the filter")

-- No text may be wider than its view: Renoise would grow the view.
do
  local textfit = require("core.textfit")
  local too_wide = 0
  for _, kind in ipairs({ "button", "text" }) do
    for _, view in ipairs(find_views(d.content, kind)) do
      if type(view.width) == "number" and type(view.text) == "string"
        and textfit.width(view.text, view.font) > view.width then
        too_wide = too_wide + 1
        print("  too wide: " .. view.text)
      end
    end
  end
  check(too_wide == 0, "every text fits its view")
end

type_text(d, "tape")
local shown = rows(d)
check(#shown == 2, "two plugins match 'tape'")
check(shown[1].selected, "the first result is selected")
key(d, "tab")
check(#rows(d) == 1 and rows(d)[1].name == "Tape Echo", "Tab: effects only")
check(status_line(d):find("^Effects only"), "status shows the effects filter")
key(d, "tab")
check(#rows(d) == 1 and rows(d)[1].name == "Tape Piano", "Tab again: instruments only")
key(d, "tab")
check(#rows(d) == 0 and status_line(d):find("^Native effects only"), "Tab again: native effects only")
key(d, "tab")
check(#rows(d) == 2, "Tab again: all plugins")
check(key(d, "a", "a", { control = true }) ~= nil, "a shortcut with Ctrl goes back to Renoise")

-- Typing mistakes: similar names in alphanumeric order, closest one selected.
key(d, "del")
type_text(d, "tapepi")
check(#rows(d) == 2 and rows(d)[1].name == "Tape Echo", "similar names stay in alphanumeric order")
check(rows(d)[2].selected and rows(d)[2].name == "Tape Piano", "the closest name is selected")
check(status_line(d):find("No exact match, 2 similar names", 1, true), "status says the names are similar")
key(d, "del")
type_text(d, "tape")
check(not status_line(d):find("similar", 1, true), "exact spelling: no similar names")

-- Insert an effect: Black Hall, after typing and using Backspace.
for _ = 1, 4 do
  key(d, "back")
end
type_text(d, "blkhl")
check(rows(d)[1].name == "Black Hall", "fuzzy match")
key(d, "return")
check(track.devices[2] == "Audio/Effects/VST3/E1", "effect inserted at the end of the chain")
check(song.selected_track_device_index == 2, "inserted effect selected")
check(not d.visible, "the window closes after inserting")
check(undo_descriptions[#undo_descriptions] == "Insert Black Hall", "undo description")

-- Load an instrument in an empty slot: no question asked.
d = open()
check(#rows(d) >= 1 and rows(d)[1].name == "Big Pad Synth", "plugins in alphanumeric order")
type_text(d, "big pad")
key(d, "return")
check(instrument.plugin_properties.loaded_path == "Audio/Generators/VST3/I1", "instrument loaded")
check(#prompts == 0, "no confirmation for an empty slot")
check(instrument.cleared == 0, "an empty slot is not cleared")
check(not d.visible, "the window closes after loading")

-- Load another instrument in the now used slot: cancel, then replace.
d = open()
key(d, "tab")
key(d, "tab")
type_text(d, "piano")
prompt_answer = "Cancel"
key(d, "return")
check(#prompts == 1, "confirmation asked for a used slot")
check(instrument.plugin_properties.loaded_path == "Audio/Generators/VST3/I1", "cancel keeps the instrument")
check(d.visible, "the window stays open after a cancel")
prompt_answer = "Replace"
key(d, "return")
check(instrument.cleared == 1, "the slot is cleared before replacing")
check(instrument.plugin_properties.loaded_path == "Audio/Generators/VST3/I2", "instrument replaced")
check(not d.visible, "the window closes after replacing")

-- A plugin that is no longer available gives a status message.
d = open()
type_text(d, "tape echo")
local saved = track.available_devices
track.available_devices = {}
key(d, "return")
check(statuses[#statuses]:find("no longer available", 1, true), "unavailable plugin message")
check(d.visible, "the window stays open when inserting fails")
track.available_devices = saved
key(d, "esc")
check(not d.visible, "Esc closes the window")

-- Effects always go to the end of the chain, even with a device selected.
d = open()
song.selected_track_device_index = 1
type_text(d, "tape echo")
check(target_line(d) == "Goes to the end of Track 01's DSP chain.", "target line for an effect")
key(d, "return")
check(track.devices[#track.devices] == "Audio/Effects/VST3/E2", "effect inserted at the end with a device selected")
check(song.selected_track_device_index == #track.devices, "the new effect is selected")

-- Shift+Enter loads an instrument in a new slot, without a question.
d = open()
key(d, "tab")
key(d, "tab")
check(target_line(d):find("^Replaces instrument 00", 1) ~= nil, "target line for a used slot")
local prompts_before = #prompts
type_text(d, "big pad")
key(d, "return", nil, { shift = true })
check(#prompts == prompts_before, "no question for a new slot")
check(#song.instruments == 2 and song.selected_instrument_index == 2, "a new slot is inserted and selected")
check(song.instruments[2].plugin_properties.loaded_path == "Audio/Generators/VST3/I1", "instrument loaded in the new slot")
check(song.instruments[1].plugin_properties.loaded_path == "Audio/Generators/VST3/I2", "the previous slot is untouched")

-- Enter and Shift+Enter open the plugin's window; Ctrl+Enter does not.
-- Click a check box of the window (1: native effects, 2: remember the
-- filter), opening the window for it when needed.
local function click_option(index)
  local opened = not dialog.visible and open() or nil
  local box = find_views(dialog.content, "checkbox")[index]
  box.value = not box.value
  box.notifier(box.value)
  if opened then
    opened:close()
  end
end
for name in pairs(menu_entries) do
  check(not name:find(":Options:", 1, true), "no option in the Tools menu")
end
d = open()
type_text(d, "black hall")
key(d, "return")
check(last_device.external_editor_visible == true, "Enter opens the effect's window")
song.selected_instrument_index = 1
d = open()
key(d, "tab")
key(d, "tab")
type_text(d, "piano")
key(d, "return", nil, { shift = true })
check(song.selected_instrument.plugin_properties.plugin_device.external_editor_visible == true,
  "Shift+Enter opens the instrument's window")
d = open()
type_text(d, "black hall")
key(d, "return", nil, { control = true })
check(last_device.external_editor_visible == false, "Ctrl+Enter does not open the window")
key(d, "esc")

d = open()
for _ = 1, 3 do
  key(d, "tab")
end
check(#rows(d) == 1 and rows(d)[1].name == "Delay", "Tab: native effects alone")
click_option(1)
check(status_line(d):find("^All plugins"), "option turned off: back to all plugins")
type_text(d, "delay")
check(#rows(d) == 0, "native effects hidden without the option")
key(d, "del")
for _ = 1, 3 do
  key(d, "tab")
end
check(status_line(d):find("^All plugins"), "Tab skips the native filter without the option")
key(d, "esc")
click_option(1)
d = open()
type_text(d, "delay")
check(#rows(d) == 1 and rows(d)[1].name == "Delay", "native effect listed by default")
key(d, "return")
check(track.devices[#track.devices] == "Audio/Effects/Native/Delay", "native effect inserted")

-- The last filter is remembered only with its option.
do
  local function saved_text()
    local file = io.open(data_dir .. "userdata.json", "rb")
    local text = file and file:read("*a") or ""
    if file then
      file:close()
    end
    return text
  end
  d = open()
  key(d, "tab")
  key(d, "esc")
  d = open()
  check(status_line(d):find("^All plugins"), "without the option: all plugins")
  key(d, "tab")
  key(d, "tab")
  click_option(2)
  key(d, "esc")
  d = open()
  check(status_line(d):find("^Instruments only"), "with the option: filter in use when it was turned on")
  check(#rows(d) == 2, "the remembered filter is applied")
  key(d, "tab")
  check(saved_text():find('"last_filter": "native"', 1, true), "filter saved as soon as it changes")
  d:close()
  click_option(1)
  d = open()
  check(status_line(d):find("^All plugins"), "remembered filter not available: all plugins")
  key(d, "esc")
  click_option(1)
  d = open()
  check(status_line(d):find("^Native effects only"), "filter available again")
  key(d, "tab")
  key(d, "esc")
  click_option(2)
end

-- Ctrl+Enter adds several effects in a row, in order, and stays open.
do
  click_option(1)
  d = open()
  local start = #track.devices
  type_text(d, "tape echo")
  key(d, "return", nil, { control = true })
  check(d.visible, "Ctrl+Enter keeps the window open")
  check(#rows(d) >= 1, "the search is empty again, plugins listed")
  local status_after = ""
  for _, view in ipairs(find_views(d.content, "text")) do
    if type(view.text) == "string" and view.text:find("^Added:") then
      status_after = view.text
    end
  end
  check(status_after:find("Added: Tape Echo", 1, true) ~= nil, "status lists the added plugin")
  type_text(d, "black hall")
  key(d, "return", nil, { control = true })
  type_text(d, "tape echo")
  key(d, "return")
  check(not d.visible, "Enter inserts the last one and closes")
  check(#track.devices == start + 3, "three effects added")
  check(track.devices[start + 1] == "Audio/Effects/VST3/E2"
    and track.devices[start + 2] == "Audio/Effects/VST3/E1"
    and track.devices[start + 3] == "Audio/Effects/VST3/E2", "effects added in the order typed")
  d = open()
  local reopened = ""
  for _, view in ipairs(find_views(d.content, "text")) do
    if type(view.text) == "string" and view.text:find("^Added:") then
      reopened = view.text
    end
  end
  check(reopened == "", "the list of added plugins starts empty at each opening")
  key(d, "esc")
  click_option(1)
end

-- Ctrl+Enter on instruments: the first goes to the selected slot when it
-- is empty, the next ones to new slots, without any question.
do
  table.insert(song.instruments, new_instrument())
  song.selected_instrument_index = #song.instruments
  local first_slot = song.selected_instrument_index
  local count = #song.instruments
  local prompts_before = #prompts
  d = open()
  key(d, "tab")
  key(d, "tab")
  type_text(d, "big pad")
  key(d, "return", nil, { control = true })
  check(d.visible, "Ctrl+Enter on an instrument keeps the window open")
  check(#song.instruments == count, "an empty selected slot is used first")
  check(song.instruments[first_slot].plugin_properties.loaded_path == "Audio/Generators/VST3/I1",
    "first instrument in the selected empty slot")
  type_text(d, "piano")
  key(d, "return", nil, { control = true })
  type_text(d, "big pad")
  key(d, "return", nil, { control = true })
  check(#prompts == prompts_before, "no question for the next instruments")
  check(#song.instruments == count + 2, "two new slots for the next instruments")
  check(song.instruments[first_slot + 1].plugin_properties.loaded_path == "Audio/Generators/VST3/I2",
    "second instrument in the next slot")
  check(song.instruments[first_slot + 2].plugin_properties.loaded_path == "Audio/Generators/VST3/I1",
    "third instrument in the slot after")
  check(song.selected_instrument_index == first_slot + 2, "the last loaded slot is selected")
  check(d.visible, "the window is still open")
  key(d, "esc")
end

-- A long list: every plugin is reachable, by keys, wheel and scroll bar.
do
  for n = 1, 30 do
    local entry = info(("Audio/Effects/VST3/F%d"):format(n), ("Filler Co: Filler %d"):format(n))
    effect_infos[#effect_infos + 1] = entry
    track.available_devices[#track.available_devices + 1] = entry.path
  end
  menu_entries["Main Menu:Tools:VST Quick Search:Rescan Plugins"]()
  d = open()
  type_text(d, "filler")
  local shown = rows(d)
  check(#shown == 10, "ten rows visible")
  check(shown[1].name == "Filler 1" and shown[2].name == "Filler 2" and shown[10].name == "Filler 10",
    "numbers in natural order")
  local list
  for _, view in ipairs(find_views(d.content, "column")) do
    if view.mouse_handler then
      list = view
    end
  end
  check(list ~= nil, "the list handles the mouse wheel")
  list.mouse_handler({ type = "wheel", direction = "down" })
  check(rows(d)[1].name == "Filler 4", "the wheel scrolls three rows")
  local bar = find_views(d.content, "scrollbar")[1]
  check(bar and bar.max == 30 and bar.value == 3 and bar.active, "the scroll bar follows")
  bar.notifier(20)
  check(rows(d)[10].name == "Filler 30", "the scroll bar reaches the last plugin")
  local selected_name
  for _, row in ipairs(rows(d)) do
    if row.selected then
      selected_name = row.name
    end
  end
  check(selected_name == "Filler 21", "the selection stays visible after scrolling")
  for _ = 1, 3 do
    key(d, "next")
  end
  check(rows(d)[10].selected and rows(d)[10].name == "Filler 30", "Page Down reaches the end")
  key(d, "esc")
end

-- Columns: descriptions, and widths changed with the mouse.
do
  local function saved()
    local file = io.open(data_dir .. "userdata.json", "rb")
    local data = require("core.json").decode(file:read("*a"))
    file:close()
    return data
  end
  local function header()
    for _, view in ipairs(find_views(dialog.content, "row")) do
      if view.mouse_handler then
        return view
      end
    end
  end
  local function mouse(kind, x)
    return header().mouse_handler({ type = kind, button = "left", position = { x = x, y = 5 } })
  end
  -- The cells of the first row: name, kind, vendor, description.
  local function cells()
    for _, view in ipairs(find_views(dialog.content, "row")) do
      if view.children[1] and view.children[1].align == "left" then
        return view.children
      end
    end
  end
  local textfit = require("core.textfit")
  local function aligned(label)
    local row = cells()
    for i, cell in ipairs(header().children) do
      check(cell.children[1].width + cell.children[2].width == row[i].width, label .. ": header aligned " .. i)
      check(textfit.width(row[i].text) <= row[i].width, label .. ": text fits " .. i)
      check(cell.visible == row[i].visible, label .. ": header and cell visible together " .. i)
    end
  end

  d = open()
  type_text(d, "tape echo")
  aligned("default widths")
  check(cells()[4].visible and cells()[4].text:find("delay") ~= nil, "description shown")
  check(cells()[4].text == cells()[4].tooltip or cells()[4].text:sub(-3) == "..." or cells()[4].tooltip == "",
    "short description without a tooltip")

  check(mouse("down", 100) ~= nil, "a click away from the edges is not handled")
  check(mouse("drag", 150) ~= nil and cells()[1].width == 240, "no drag without an edge")
  -- Edges: name 240, kind 322, vendor 474, description 776.
  mouse("down", 772)
  mouse("drag", 700)
  mouse("drag", 552)
  check(cells()[4].width == 80, "description column narrowed")
  check(cells()[4].text:sub(-3) == "..." and #cells()[4].tooltip > #cells()[4].text, "whole description in the tooltip")
  aligned("narrow description")
  mouse("up", 552)
  check(mouse("drag", 700) ~= nil and cells()[4].width == 80, "the drag ends with the button")
  check(saved().column_widths.description == 80, "width saved")
  mouse("down", 238)
  mouse("drag", -500)
  mouse("up", -500)
  check(cells()[1].width == 40, "a column keeps a minimum width")
  aligned("narrow name")
  key(d, "esc")

  d = open()
  type_text(d, "tape echo")
  check(cells()[1].width == 40 and cells()[4].width == 80, "widths kept at the next opening")
  aligned("reopened")
  mouse("down", 38)
  mouse("up", 38)
  mouse("double", 38)
  check(cells()[1].width == 240 and saved().column_widths.name == 240, "double click: default width")

  click_option(6)
  check(cells()[4].visible == false and saved().settings.descriptions == false, "description column hidden")
  aligned("hidden description")
  check(mouse("down", 552) ~= nil, "the edge of a hidden column is not caught")
  key(d, "esc")
  d = open()
  check(cells()[4].visible == false, "hidden column remembered")
  click_option(6)
  check(cells()[4].visible == true and cells()[4].width == 80, "shown again with its width")
  local x = 240 + 2 + 80 + 2 + 150 + 2 + 80 - 4
  mouse("double", x)
  check(cells()[4].width == 300, "description back to its default width")

  -- Kind and vendor hidden: name, then description.
  click_option(4)
  click_option(5)
  check(not cells()[2].visible and not cells()[3].visible and cells()[1].visible, "kind and vendor hidden")
  aligned("kind and vendor hidden")
  check(saved().settings.kinds == false and saved().settings.vendors == false, "hidden columns saved")
  key(d, "esc")
  d = open()
  type_text(d, "dark labs")
  check(#rows(d) == 1, "a hidden vendor is still searched")
  check(not cells()[2].visible and not cells()[3].visible, "hidden columns remembered")
  mouse("down", 240 + 2 + 300 - 4)
  mouse("drag", 240 + 2 + 200 - 4)
  mouse("up", 240 + 2 + 200 - 4)
  check(cells()[4].width == 200, "edges follow the shown columns")
  mouse("double", 240 + 2 + 200 - 4)
  local list
  for _, view in ipairs(find_views(d.content, "column")) do
    list = view.mouse_handler and view or list
  end
  check(list.mouse_handler({ type = "double", button = "left", position = { x = 250, y = 5 } }) == nil
    and cells()[5].visible, "description edited next to the name")
  key(d, "up")
  click_option(4)
  click_option(5)
  check(cells()[2].visible and cells()[3].visible, "columns shown again")
  key(d, "esc")
end

-- Editing a description with a double click.
do
  local idle = tool.app_idle_observable
  local function list()
    for _, view in ipairs(find_views(dialog.content, "column")) do
      if view.mouse_handler then
        return view
      end
    end
  end
  local function double(x, y)
    return list().mouse_handler({ type = "double", button = "left", position = { x = x, y = y } })
  end
  local function row(index)
    return list().children[index].children
  end
  -- Type a text in the field and press Enter, as Renoise does.
  local function enter(field, text)
    field.edit_mode = false
    if text ~= field.value then
      field.value = text
      field.notifier(text)
    end
  end

  d = open()
  type_text(d, "tape")
  local original = row(1)[4].text
  check(double(100, 5) ~= nil and idle.count() == 0, "a double click on another column is not handled")
  check(double(500, 150) ~= nil and idle.count() == 0, "nor on an empty row")
  check(double(500, 25) == nil, "double click on the second description")
  check(row(2)[5].visible and not row(2)[4].visible, "text field in place of the description")
  check(rows(d)[2].selected, "the edited plugin is selected")
  idle.fire()
  check(row(2)[5].edit_mode == true, "the field has the focus")
  enter(row(2)[5], "My own words")
  check(row(2)[4].visible and not row(2)[5].visible and row(2)[4].text == "My own words", "new description shown")
  check(row(1)[4].text == original, "other plugins unchanged")
  check(idle.count() == 0, "nothing runs when the editing is over")
  check(d.visible and rows(d)[2].selected, "the window stays open, the plugin selected")

  double(500, 25)
  idle.fire()
  row(2)[5].edit_mode = false
  idle.fire()
  check(row(2)[4].visible and row(2)[4].text == "My own words" and idle.count() == 0, "left without a change")
  key(d, "esc")

  d = open()
  type_text(d, "tape")
  check(row(2)[4].text == "My own words", "description kept at the next opening")
  double(500, 25)
  idle.fire()
  enter(row(2)[5], "")
  check(row(2)[4].text ~= "My own words" and row(2)[4].text ~= "", "empty text: default description")
  double(500, 5)
  key(d, "down")
  check(idle.count() == 0 and not row(1)[5].visible, "another action ends the editing")
  key(d, "esc")
end

-- Tags: nothing visible until their option is on.
do
  local function button(text)
    for _, view in ipairs(find_views(dialog.content, "button")) do
      if view.visible ~= false and type(view.text) == "string" and view.text:find(text, 1, true) then
        return view
      end
    end
  end
  local function panel()
    for _, view in ipairs(find_views(dialog.content, "column")) do
      if view.background == "group" and view.visible ~= nil then
        return view
      end
    end
  end
  local function field(kind, index)
    return find_views(panel(), kind)[index]
  end
  local function write_tags(text)
    local file = io.open(tags_dir .. "tags.json", "wb")
    file:write(text)
    file:close()
  end

  d = open()
  check(panel().visible == false and button("Hide panel") == nil, "no panel without the option")
  type_text(d, "reverb")
  check(#rows(d) == 0, "tags not searched without the option")
  key(d, "del")

  local tags_text = '{"version": 1, "tag_colors": {"night": "Blue"}, "plugins": '
    .. '{"Effect|dark labs|black hall": {"custom_tags": ["night"]}}}'
  write_tags(tags_text)
  click_option(3)
  check(panel().visible == true and button("Hide panel") ~= nil, "the option shows the panel")
  -- The panel is next to the list, with the same height.
  local function height(view)
    if view.visible == false then
      return 0
    end
    if view.kind ~= "column" and view.kind ~= "row" then
      return view.height or renoise.ViewBuilder.DEFAULT_CONTROL_HEIGHT
    end
    local total = 0
    for i, child in ipairs(view.children) do
      if view.kind == "row" then
        total = math.max(total, height(child))
      else
        total = total + height(child) + ((i > 1 and child.visible ~= false) and view.spacing or 0)
      end
    end
    return total + 2 * (view.margin or 0)
  end
  local beside
  for _, view in ipairs(find_views(d.content, "row")) do
    if view.children[2] == panel() then
      beside = view.children[1]
    end
  end
  local with_tags = height(d.content)
  click_option(3)
  check(height(d.content) == with_tags, "same window height without the tags")
  click_option(3)
  button("Hide panel").notifier()
  check(height(d.content) == with_tags, "same window height without the panel")
  button("Show panel").notifier()
  check(beside and #find_views(beside, "scrollbar") == 1, "the panel is next to the list")
  check(beside and math.abs(height(beside) - height(panel())) <= 1, "the panel is as high as the list")

  type_text(d, "reverb")
  check(#rows(d) == 1 and rows(d)[1].name == "Black Hall", "search by tag")
  check(button("reverb  x") ~= nil, "tag of the search shown as a pill")
  check(button("night  x") and button("night  x").color[3] == 180, "tag and color of the tags file")

  local textfit = require("core.textfit")
  for _, kind in ipairs({ "button", "text" }) do
    for _, view in ipairs(find_views(d.content, kind)) do
      check(not view.width or textfit.width(view.text, view.font) <= view.width, "fits with tags: " .. view.text)
    end
  end

  field("textfield", 1).notifier("Freeware")
  check(button("freeware  x") ~= nil, "new tag added")
  check(rows(d)[1].selected and rows(d)[1].name == "Black Hall", "the plugin stays selected")
  button("reverb  x").notifier()
  check(#rows(d) == 10, "clicking the pill removes it from the search")
  type_text(d, "freeware")
  check(#rows(d) == 1, "search by own tag")

  field("popup", 3).notifier(2)
  field("popup", 4).notifier(5)
  check(button("freeware  x").color[1] == 78, "color changed")

  local main_tag = field("popup", 1)
  check(main_tag.items[main_tag.value] == "hall reverb", "default main tag shown")
  for i, item in ipairs(main_tag.items) do
    if item == "plate reverb" then
      main_tag.notifier(i)
      break
    end
  end
  check(main_tag.items[main_tag.value] == "plate reverb", "main tag replaced")

  button("night  x").notifier()
  check(button("night  x") == nil, "tag removed")
  local file = io.open(tags_dir .. "tags.json", "rb")
  local text = file:read("*a")
  file:close()
  check(text:find("freeware", 1, true) and text:find("plate reverb", 1, true)
    and not text:find('"night"\n', 1, true), "changes saved in the tags file")

  button("Hide panel").notifier()
  check(panel().visible == false and #rows(d) == 1, "panel hidden, tags still searched")
  key(d, "esc")
  d = open()
  check(panel().visible == false and button("Show panel") ~= nil, "the hidden panel is remembered")
  button("Show panel").notifier()
  check(panel().visible == true, "panel shown again")
  type_text(d, "no such plugin")
  check(#rows(d) == 0 and field("textfield", 1).active == false, "empty panel without a result")
  key(d, "esc")

  -- The tags file is read again at each opening.
  write_tags((tags_text:gsub("night", "live set")))
  d = open()
  type_text(d, "live set")
  check(#rows(d) == 1, "tags read again")
  os.remove(tags_dir .. "tags.json")
  click_option(3)
  check(panel().visible == false and button("Show panel") == nil, "option turned off: no panel")
  key(d, "esc")
end

-- Usage counters were saved.
do
  local file = io.open(data_dir .. "userdata.json", "rb")
  local text = file and file:read("*a") or ""
  if file then
    file:close()
  end
  check(text:find("Instrument|", 1, true) and text:find("Effect|", 1, true), "usage counters saved for both kinds")
  check(text:find('"include_native": true', 1, true), "options saved")
end

os.remove(data_dir .. "userdata.json")
print(failures == 0 and "smoke test passed" or (failures .. " smoke checks failed"))
os.exit(failures == 0 and 0 or 1)
