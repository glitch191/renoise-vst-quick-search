--[[
  quick.lua

  The Quick Search window, opened by a key binding. Type a few letters of
  a plugin name, choose with Up and Down, press Enter to insert the plugin
  and close the window, or Esc to close it. Tab switches between all
  plugins, effects only, instruments only and, when they are included,
  native Renoise effects only. Shift+Enter loads an
  instrument in a new slot instead of the selected one. A line under the
  search says where the selected plugin would go. Enter and Shift+Enter
  also open the plugin's window, when it has one. Ctrl+Enter inserts and
  keeps the window open with an empty search, to add several plugins in a
  row; the status line lists what was added. With Ctrl+Enter, an
  instrument goes to the selected slot only when it is empty, otherwise to
  a new slot after it, so several instruments land in different slots
  without any question.

  Renoise text fields report their text only when editing ends, so the
  typed text is caught by the window's key handler and shown in a text
  view. Plugins are listed in alphanumeric order; every match is listed,
  and the list scrolls with the arrow keys, the mouse wheel or the
  scroll bar.

  Renoise views grow to fit their text and never shrink back: every text is
  shortened to the width of its view, and the selected row is shown with
  the theme's selected button color, never with a wider bold font.
]]

local rank = require("core.rank")
local textfit = require("core.textfit")

local M = {}

-- Sizes in Renoise view units (scaled by Renoise's own GUI scaling).
local ROWS = 10
local W_NAME, W_KIND, W_VENDOR = 240, 80, 150
local W_TOTAL = W_NAME + W_KIND + W_VENDOR
local W_LABEL = 60
local BUTTON_PADDING = 22
local TEXT_PADDING = 4
local SCROLLBAR_WIDTH = 16
local WHEEL_STEP = 3

-- Tab cycles through these filters. The last one is skipped when native
-- effects are not included. The ids are saved in the user data.
local FILTERS = {
  { id = "all", label = "All plugins", kind = nil },
  { id = "effects", label = "Effects only", kind = rank.EFFECT },
  { id = "instruments", label = "Instruments only", kind = rank.INSTRUMENT },
  { id = "native", label = "Native effects only", kind = rank.NATIVE },
}

-- Options shown as check boxes under the list.
local OPTIONS = {
  { setting = "include_native", label = "Native Renoise effects", width = 150,
    tooltip = "List the native Renoise effects too" },
  { setting = "remember_filter", label = "Reopen with the last filter", width = 200,
    tooltip = "Open the window with the last filter chosen with Tab" },
}

local app
local dialog
local views, rows = {}, {}
local state = { query = "", filter = 1, results = {}, selected = 1, offset = 0, added = {} }
local updating = false

local function set_fitted(view, text, width, tooltip, font)
  local shown, shortened = textfit.fit(text, width, font)
  view.text = shown
  if tooltip ~= nil then
    view.tooltip = tooltip
  else
    view.tooltip = shortened and text or ""
  end
end

local function clamp()
  local count = #state.results
  state.selected = math.max(1, math.min(state.selected, count))
  if state.selected <= state.offset then
    state.offset = state.selected - 1
  elseif state.selected > state.offset + ROWS then
    state.offset = state.selected - ROWS
  end
  state.offset = math.max(0, math.min(state.offset, math.max(0, count - ROWS)))
end

local function status_text()
  local filter = FILTERS[state.filter].label
  local count = #state.results
  if #app.records == 0 then
    return "No VST plugin found. Load a song, then use Rescan Plugins."
  elseif count == 0 then
    return filter .. ". No plugin matches: Backspace to edit, Tab to change the filter."
  elseif state.query == "" then
    if #state.added > 0 then
      return "Added: " .. table.concat(state.added, ", ") .. ". Type the next one, or Esc."
    end
    return filter .. ". Type a few letters of a plugin name."
  end
  if state.similar then
    return ("%s. No exact match, %d similar %s."):format(filter, count, count == 1 and "name" or "names")
  end
  return ("%s. %d %s."):format(filter, count, count == 1 and "match" or "matches")
end

local function update_scrollbar()
  local bar = views.scrollbar
  if not bar then
    return
  end
  updating = true
  bar.value = 0
  bar.max = math.max(#state.results, ROWS)
  bar.pagestep = ROWS
  bar.value = state.offset
  bar.active = #state.results > ROWS
  updating = false
end

local function redraw()
  clamp()
  update_scrollbar()
  set_fitted(views.query, state.query .. "_", W_TOTAL - W_LABEL - TEXT_PADDING, "", "big")
  set_fitted(views.status, status_text(), W_TOTAL - TEXT_PADDING)
  local current = state.results[state.selected]
  set_fitted(views.target, current and app.target_text(current.kind) or "", W_TOTAL - TEXT_PADDING)

  for i = 1, ROWS do
    local row = rows[i]
    local record = state.results[state.offset + i]
    if record then
      local selected = (state.offset + i) == state.selected
      row.name.active = true
      row.name.color = selected and "selected_button_back" or "button_back"
      set_fitted(row.name, record.name, W_NAME - BUTTON_PADDING,
        record.name .. (record.is_favorite and " (Renoise favorite)" or ""))
      set_fitted(row.kind, record.kind, W_KIND - TEXT_PADDING)
      set_fitted(row.vendor, record.vendor, W_VENDOR - TEXT_PADDING)
    else
      row.name.active = false
      row.name.color = "button_back"
      row.name.text = ""
      row.name.tooltip = ""
      row.kind.text = ""
      row.vendor.text = ""
      row.vendor.tooltip = ""
    end
  end
end

local function filter_available(index)
  return FILTERS[index].kind ~= rank.NATIVE or app.data.settings.include_native
end

local function next_filter()
  repeat
    state.filter = (state.filter % #FILTERS) + 1
  until filter_available(state.filter)
  -- Saved right away: Renoise does not tell when the window is closed with
  -- the mouse.
  app.data.last_filter = FILTERS[state.filter].id
  if app.data.settings.remember_filter then
    app.save()
  end
end

-- The filter to open the window with: the last one used when the option is
-- on, all plugins otherwise.
local function initial_filter()
  if app.data.settings.remember_filter then
    for i, filter in ipairs(FILTERS) do
      if filter.id == app.data.last_filter then
        return i
      end
    end
  end
  return 1
end

local function update_results(keep_key)
  if not filter_available(state.filter) then
    state.filter = 1
  end
  local closest
  state.results, closest = rank.rank(app.records, state.query, nil, FILTERS[state.filter].kind)
  -- After a typing mistake, the closest name is selected in the list.
  state.similar = closest ~= nil
  state.selected = closest or 1
  state.offset = 0
  if keep_key then
    for i, record in ipairs(state.results) do
      if record.key == keep_key then
        state.selected = i
      end
    end
  end
  redraw()
end

-- Insert a plugin. keep_open (Ctrl+Enter) keeps the window open with an
-- empty search, ready for the next plugin.
local function insert(record, options, keep_open)
  if not (record and app.insert(record, options)) then
    return
  end
  if keep_open then
    state.added[#state.added + 1] = record.name
    state.query = ""
    update_results()
  elseif dialog and dialog.visible then
    dialog:close()
  end
end

-- Scroll the list by delta rows (mouse wheel, scroll bar). The selection
-- moves along only when it would leave the visible rows.
local function scroll_to(offset)
  local count = #state.results
  state.offset = math.max(0, math.min(offset, math.max(0, count - ROWS)))
  if state.selected <= state.offset then
    state.selected = state.offset + 1
  elseif state.selected > state.offset + ROWS then
    state.selected = state.offset + ROWS
  end
  redraw()
end

local function drop_last_char(text)
  return (text:gsub("[%z\1-\127\194-\244][\128-\191]*$", ""))
end

local function key_handler(dlg, key)
  local flags = key.modifier_flags or {}
  local plain = not (flags.control or flags.alt or flags.meta)

  if key.name == "esc" then
    dlg:close()
  elseif key.name == "return" and not (flags.alt or flags.meta) then
    local keep_open = flags.control == true
    local record = state.results[state.selected]
    local new_slot = flags.shift == true
    if keep_open and record and record.kind == rank.INSTRUMENT and app.instrument_slot_in_use() then
      new_slot = true
    end
    -- Enter opens the plugin's window. Ctrl+Enter does not: the window
    -- would take the keyboard focus from the search while adding a series.
    insert(record, { new_slot = new_slot, open_editor = not keep_open }, keep_open)
  elseif key.name == "up" then
    state.selected = state.selected - 1
    redraw()
  elseif key.name == "down" then
    state.selected = state.selected + 1
    redraw()
  elseif key.name == "prior" then
    state.selected = state.selected - ROWS
    redraw()
  elseif key.name == "next" then
    state.selected = state.selected + ROWS
    redraw()
  elseif key.name == "tab" and plain then
    next_filter()
    update_results()
  elseif key.name == "back" and plain then
    state.query = drop_last_char(state.query)
    update_results()
  elseif key.name == "del" and plain then
    state.query = ""
    update_results()
  elseif plain and key.character and key.character ~= "" and not key.character:find("%c") then
    state.query = state.query .. key.character
    update_results()
  else
    -- Anything else goes back to Renoise (global shortcuts keep working).
    return key
  end
  return nil
end

local function build_content()
  local VB = renoise.ViewBuilder
  local vb = renoise.ViewBuilder()
  views, rows = {}, {}

  views.query = vb:text { text = "_", font = "big", width = W_TOTAL - W_LABEL }
  views.status = vb:text { text = "", style = "disabled", width = W_TOTAL }
  views.target = vb:text { text = "", width = W_TOTAL }
  views.scrollbar = vb:scrollbar {
    width = SCROLLBAR_WIDTH,
    height = ROWS * (VB.DEFAULT_CONTROL_HEIGHT + 1),
    min = 0, max = ROWS, pagestep = ROWS, step = 1, value = 0,
    notifier = function(value)
      if not updating then
        scroll_to(value)
      end
    end,
  }

  -- The list scrolls with the mouse wheel; clicks still reach the buttons.
  local list = vb:column {
    spacing = 1,
    mouse_events = { "wheel" },
    mouse_handler = function(event)
      if event.type == "wheel" then
        if event.direction == "up" then
          scroll_to(state.offset - WHEEL_STEP)
        elseif event.direction == "down" then
          scroll_to(state.offset + WHEEL_STEP)
        end
        return nil
      end
      return event
    end,
  }
  for i = 1, ROWS do
    local row = {}
    row.name = vb:button {
      text = "", width = W_NAME, align = "left",
      notifier = function()
        insert(state.results[state.offset + i])
      end,
    }
    row.kind = vb:text { text = "", width = W_KIND }
    row.vendor = vb:text { text = "", width = W_VENDOR }
    rows[i] = row
    list:add_child(vb:row { spacing = VB.DEFAULT_CONTROL_SPACING, row.name, row.kind, row.vendor })
  end

  local options = vb:row { spacing = VB.DEFAULT_CONTROL_SPACING }
  for _, option in ipairs(OPTIONS) do
    options:add_child(vb:checkbox {
      value = app.data.settings[option.setting],
      tooltip = option.tooltip,
      notifier = function(value)
        app.set_option(option.setting, value)
      end,
    })
    options:add_child(vb:text { text = option.label, width = option.width, tooltip = option.tooltip })
  end

  return vb:column {
    margin = VB.DEFAULT_DIALOG_MARGIN,
    spacing = VB.DEFAULT_CONTROL_SPACING,
    vb:row { vb:text { text = "Search", width = W_LABEL }, views.query },
    views.status,
    views.target,
    vb:row {
      background = "group",
      margin = VB.DEFAULT_CONTROL_MARGIN,
      spacing = VB.DEFAULT_CONTROL_SPACING,
      list,
      views.scrollbar,
    },
    options,
    vb:text {
      text = "Enter: insert. Ctrl+Enter: insert, stay open. Shift+Enter: new slot. Tab: filter.",
      style = "disabled",
      width = W_TOTAL,
    },
  }
end

local function is_open()
  return dialog ~= nil and dialog.visible
end

-- Called by the tool whenever the records change.
local function on_records_changed()
  if is_open() then
    local current = state.results[state.selected]
    update_results(current and current.key)
  end
end

function M.init(application)
  app = application
  table.insert(app.listeners, on_records_changed)
end

-- Open the window, or bring it to the front.
function M.show()
  if is_open() then
    dialog:show()
    return
  end
  -- Every opening starts with an empty search, and with all plugins unless
  -- the last filter is remembered.
  state.query = ""
  state.filter = initial_filter()
  state.added = {}
  local content = build_content()
  update_results()
  dialog = renoise.app():show_custom_dialog(app.name, content, key_handler)
end

return M
