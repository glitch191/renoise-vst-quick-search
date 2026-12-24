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

  The header above the list names the columns. Dragging the right edge of a
  column changes its width, a double click on the edge gives it its default
  width back. The widths are saved. Every column but the name can be hidden. A
  double click on a description edits it in a text field shown in its place.

  Tags are optional and off at first. Their check box adds them to the
  search (words that are tags become pills under the search) and shows a
  panel on the right, with the tags of the selected plugin. The panel can
  be hidden while the tags stay in the search.
]]

local rank = require("core.rank")
local textfit = require("core.textfit")
local names = require("core.names")
local tags = require("core.tags")
local usage = require("core.usage")

local M = {}

-- Sizes in Renoise view units (scaled by Renoise's own GUI scaling).
local ROWS = 10
-- Width of the texts around the list.
local W_TOTAL = 470
-- Columns of the list, in order. Their widths are in the user data. The ones
-- with a setting can be hidden, with a check box under the options.
local COLUMNS = {
  { id = "name", label = "Name" },
  { id = "kind", label = "Kind", setting = "kinds", width = 40,
    tooltip = "Show whether a plugin is an effect or an instrument" },
  { id = "vendor", label = "Vendor", setting = "vendors", width = 50,
    tooltip = "Show who makes each plugin" },
  { id = "description", label = "Description", setting = "descriptions", width = 70,
    tooltip = "Show what each plugin does, in a few words" },
}
-- The mark at the right edge of a column in the header, the distance at
-- which the mouse catches it, and the smallest change of width drawn.
local W_EDGE = 8
local EDGE_REACH = 6
local DRAG_STEP = 3
local W_LABEL = 60
local BUTTON_PADDING = 22
local TEXT_PADDING = 4
local SCROLLBAR_WIDTH = 16
local WHEEL_STEP = 3
local W_PILL = 98
local QUERY_PILLS = 4
local PILL_ROWS, PILL_COLUMNS = 3, 3
local W_PANEL_LABEL = 60
local W_PANEL = PILL_COLUMNS * W_PILL + 4
local W_FIELD = W_PANEL - W_PANEL_LABEL
local W_ADD = 40
local REMOVE_MARK = "  x"
local NO_TAG = "No main tag"
local CHOOSE_TAG = "Choose a tag..."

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
  { setting = "include_native", label = "Native Renoise effects", width = 126,
    tooltip = "List the native Renoise effects too" },
  { setting = "remember_filter", label = "Reopen with the last filter", width = 146,
    tooltip = "Open the window with the last filter chosen with Tab" },
  { setting = "tags", label = "Tags", width = 30,
    tooltip = "Search by tag too, and show the tags of the selected plugin" },
}

local app
local dialog
local views, rows = {}, {}
local state = { query = "", filter = 1, results = {}, selected = 1, offset = 0, added = {},
  parts = {}, color_tag = nil }
local updating = false
-- The column being resized: { id, x, width }, or nil.
local drag = nil
-- The description being edited: { record, row, text, focused }, or nil.
local edit = nil
local commit_edit, redraw
-- Choices shown in the popups of the tag panel.
local main_tag_items, own_tag_items = {}, {}

local function index_of(list, value, default)
  for i, item in ipairs(list) do
    if item == value then
      return i
    end
  end
  return default
end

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
    return filter .. ". Type a few letters of a plugin name"
      .. (app.known_tags and " or a tag." or ".")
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

--------------------------------------------------------------------------------
-- Tags

-- Show a tag in a pill button that removes it. The user's own tags have a
-- color, default tags keep the color of the Renoise theme.
local function set_pill(pill, tag, custom, tooltip)
  pill.visible = tag ~= nil
  if tag then
    local room = W_PILL - BUTTON_PADDING - textfit.width(REMOVE_MARK)
    pill.text = textfit.fit(tag, room) .. REMOVE_MARK
    pill.tooltip = tag .. ". " .. tooltip
    pill.color = custom and tags.color(tag, app.tag_data.tag_colors) or "button_back"
  end
end

-- The tags found in the search. All of them count, even when there are more
-- than the pills can show.
local function update_query_pills()
  local shown = 0
  state.pill_parts = {}
  for index, part in ipairs(state.parts) do
    if part.tag and shown < QUERY_PILLS then
      shown = shown + 1
      state.pill_parts[shown] = index
      set_pill(views.query_pills[shown], part.tag, part.custom, "Click to remove it from the search.")
    end
  end
  for i = shown + 1, QUERY_PILLS do
    set_pill(views.query_pills[i], nil)
  end
end

-- The tags to choose from for a record: the user's own ones first, then the
-- default ones, without those it already has.
local function tags_to_add(record)
  local seen, items = {}, { CHOOSE_TAG }
  for _, list in ipairs({ record.custom_tags, { record.tag } }) do
    for _, tag in ipairs(list) do
      seen[names.fold(tag)] = true
    end
  end
  for _, list in ipairs({ tags.custom_list(app.records), app.default_tags(record.kind) }) do
    for _, tag in ipairs(list) do
      local key = names.fold(tag)
      if not seen[key] then
        seen[key] = true
        items[#items + 1] = tag
      end
    end
  end
  return items
end

local function main_tags(record)
  local items = { NO_TAG }
  for _, tag in ipairs(app.default_tags(record.kind)) do
    items[#items + 1] = tag
  end
  for _, tag in ipairs({ record.default_tag, record.tag }) do
    if tag ~= "" and not index_of(items, tag) then
      items[#items + 1] = tag
    end
  end
  return items
end

local function update_panel()
  local enabled = app.known_tags ~= nil
  local shown = enabled and app.data.settings.tag_panel
  views.panel.visible = shown
  views.panel_button.visible = enabled
  views.panel_button.text = shown and "Hide panel" or "Show panel"
  if not shown then
    return
  end

  local record = state.results[state.selected]
  local custom = record and record.custom_tags or {}
  updating = true
  set_fitted(views.p_name, record and record.name or "No plugin selected", W_PANEL - TEXT_PADDING, nil, "bold")

  main_tag_items = record and main_tags(record) or { NO_TAG }
  views.p_main_tag.items = main_tag_items
  views.p_main_tag.value = record and index_of(main_tag_items, record.tag, 1) or 1
  views.p_main_tag.active = record ~= nil

  for i, pill in ipairs(views.p_pills) do
    set_pill(pill, custom[i], true, "Click to remove it from this plugin.")
  end

  local has_room = record ~= nil and #custom < tags.MAX_TAGS
  views.p_new_tag.value = ""
  views.p_new_tag.active = has_room
  views.p_add_tag.active = has_room
  own_tag_items = record and tags_to_add(record) or { CHOOSE_TAG }
  views.p_choose_tag.items = own_tag_items
  views.p_choose_tag.value = 1
  views.p_choose_tag.active = has_room and #own_tag_items > 1

  if not index_of(custom, state.color_tag) then
    state.color_tag = custom[1]
  end
  views.p_color_tag.items = #custom > 0 and custom or { "No tag" }
  views.p_color_tag.value = index_of(custom, state.color_tag, 1)
  views.p_color_tag.active = #custom > 0
  views.p_color.active = #custom > 0
  local chosen = state.color_tag and app.tag_data.tag_colors[names.fold(state.color_tag)]
  views.p_color.value = index_of(tags.COLOR_NAMES, chosen, 0) + 1
  updating = false
end

-- Add one tag, or several separated by commas, to the selected plugin.
local function add_tags(text)
  local record = state.results[state.selected]
  local new = tags.clean(text)
  if updating or not record or #new == 0 then
    return
  end
  -- The color choice below the tags follows the tag just added.
  state.color_tag = new[#new]
  app.add_tags(record, new)
end

local function remove_tag(index)
  local record = state.results[state.selected]
  if record and record.custom_tags[index] then
    app.remove_tag(record, record.custom_tags[index])
  end
end

-- Tooltip of a row: the whole name, and the tags when they are used.
local function row_tooltip(record)
  local text = record.name .. (record.is_favorite and " (Renoise favorite)" or "")
  if app.known_tags then
    local all = {}
    for _, list in ipairs({ { record.tag }, record.custom_tags }) do
      for _, tag in ipairs(list) do
        if tag ~= "" then
          all[#all + 1] = tag
        end
      end
    end
    if #all > 0 then
      text = text .. ". Tags: " .. table.concat(all, ", ")
    end
  end
  return text
end

--------------------------------------------------------------------------------
-- Columns

local function column_shown(column)
  return column.setting == nil or app.data.settings[column.setting] == true
end

local function draw_rows()
  local widths = app.data.column_widths
  for i = 1, ROWS do
    local row = rows[i]
    local record = state.results[state.offset + i]
    row.name.active = record ~= nil
    row.name.color = (record and (state.offset + i) == state.selected) and "selected_button_back" or "button_back"
    if record then
      set_fitted(row.name, record.name, widths.name - BUTTON_PADDING, row_tooltip(record))
      set_fitted(row.kind, record.kind, widths.kind - TEXT_PADDING)
      set_fitted(row.vendor, record.vendor, widths.vendor - TEXT_PADDING)
      local description = record.description or ""
      row.description.style = description == "" and "disabled" or "normal"
      set_fitted(row.description, description == "" and "No description" or description,
        widths.description - TEXT_PADDING)
    else
      for _, column in ipairs(COLUMNS) do
        row[column.id].text = ""
        row[column.id].tooltip = ""
      end
    end
  end
end

-- Give their widths to the header and the rows.
local function apply_columns()
  for _, column in ipairs(COLUMNS) do
    local width, shown = app.data.column_widths[column.id], column_shown(column)
    -- A view is never narrower than its text: empty it first.
    local label = views.header[column.id]
    label.text = ""
    label.width = width - W_EDGE
    set_fitted(label, column.label, width - W_EDGE - TEXT_PADDING, label.tooltip)
    views.header_cells[column.id].visible = shown
    for i = 1, ROWS do
      local cell = rows[i][column.id]
      cell.text = ""
      cell.width = width
      cell.visible = shown
    end
  end
end

-- The column whose right edge is at a horizontal position in the header.
local function column_at(x)
  local edge = 0
  for _, column in ipairs(COLUMNS) do
    if column_shown(column) then
      edge = edge + app.data.column_widths[column.id]
      if math.abs(x - (edge - W_EDGE / 2)) <= EDGE_REACH then
        return column
      end
      edge = edge + renoise.ViewBuilder.DEFAULT_CONTROL_SPACING
    end
  end
  return nil
end

--------------------------------------------------------------------------------
-- Editing a description

local check_edit

-- Leave the text field and save its text when it was changed.
local function finish_edit(text)
  if not edit then
    return
  end
  local done = edit
  edit = nil
  local idle = renoise.tool().app_idle_observable
  if idle:has_notifier(check_edit) then
    idle:remove_notifier(check_edit)
  end
  rows[done.row].editor.visible = false
  rows[done.row].description.visible = column_shown(COLUMNS[4])
  if text ~= done.text then
    app.set_description(done.record, text)
  end
end

-- Save what is being typed, before anything else changes the list. Leaving
-- the edit mode calls the notifier of the field when its text was changed.
commit_edit = function()
  if edit then
    local editor = rows[edit.row].editor
    editor.edit_mode = false
    finish_edit(editor.value)
  end
end

-- Runs on idle, only while a description is edited: gives the focus to the
-- field once the double click is over, then notices the end of the editing,
-- which has no notification when the text was not changed (Esc).
check_edit = function()
  if not edit then
    return
  end
  local editor = rows[edit.row].editor
  if not edit.focused then
    edit.focused = true
    editor.edit_mode = true
  elseif not editor.edit_mode or not (dialog and dialog.visible) then
    finish_edit(editor.value)
  end
end

local function start_edit(index)
  commit_edit()
  local record = state.results[state.offset + index]
  if not record then
    return
  end
  state.selected = state.offset + index
  redraw()
  local row = rows[index]
  edit = { record = record, row = index, text = record.description, focused = false }
  updating = true
  row.editor.value = record.description
  updating = false
  row.editor.width = app.data.column_widths.description
  row.description.visible = false
  row.editor.visible = true
  renoise.tool().app_idle_observable:add_notifier(check_edit)
end

-- The row whose description is at a position in the list, or nil.
local function description_row_at(position)
  if not column_shown(COLUMNS[4]) then
    return nil
  end
  local VB, widths = renoise.ViewBuilder, app.data.column_widths
  local left = 0
  for _, column in ipairs(COLUMNS) do
    if column.id ~= "description" and column_shown(column) then
      left = left + widths[column.id] + VB.DEFAULT_CONTROL_SPACING
    end
  end
  local index = math.floor(position.y / (VB.DEFAULT_CONTROL_HEIGHT + 1)) + 1
  if position.x >= left and position.x <= left + widths.description and index >= 1 and index <= ROWS then
    return index
  end
  return nil
end

--------------------------------------------------------------------------------
-- Resizing the columns

local function set_column_width(id, width)
  width = usage.column_width(width)
  if width ~= app.data.column_widths[id] then
    app.data.column_widths[id] = width
    apply_columns()
    draw_rows()
  end
end

-- Mouse events of the header. Positions are relative to the header, whose
-- left edge does not move while a column is resized.
local function on_header_mouse(event)
  if event.type == "down" and event.button == "left" then
    commit_edit()
    local column = column_at(event.position.x)
    if column then
      drag = { id = column.id, x = event.position.x, width = app.data.column_widths[column.id] }
      return nil
    end
  elseif event.type == "drag" and drag then
    local width = drag.width + event.position.x - drag.x
    if math.abs(width - app.data.column_widths[drag.id]) >= DRAG_STEP then
      set_column_width(drag.id, width)
    end
    return nil
  elseif event.type == "up" and drag then
    drag = nil
    app.save()
    return nil
  elseif event.type == "double" then
    drag = nil
    local column = column_at(event.position.x)
    if column then
      set_column_width(column.id, usage.COLUMN_WIDTHS[column.id])
      app.save()
      return nil
    end
  end
  return event
end

redraw = function()
  clamp()
  update_scrollbar()
  set_fitted(views.query, state.query .. "_", W_TOTAL - W_LABEL - TEXT_PADDING, "", "big")
  set_fitted(views.status, status_text(), W_TOTAL - TEXT_PADDING)
  local current = state.results[state.selected]
  set_fitted(views.target, current and app.target_text(current.kind) or "", W_TOTAL - TEXT_PADDING)

  draw_rows()
  update_query_pills()
  update_panel()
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
  commit_edit()
  if not filter_available(state.filter) then
    state.filter = 1
  end
  local closest, parts
  state.results, closest, parts = rank.rank(app.records, state.query, nil, FILTERS[state.filter].kind,
    app.known_tags)
  state.parts = parts or {}
  -- After a typing mistake, the closest name is selected in the list.
  state.similar = closest ~= nil
  state.selected = closest or 1
  if not keep_key then
    state.offset = 0
  else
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
  commit_edit()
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
  commit_edit()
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

-- The collapsible panel on the right: tags of the selected plugin.
local function build_panel(vb)
  local VB = renoise.ViewBuilder
  local function field(label, ...)
    return vb:row { vb:text { text = label, width = W_PANEL_LABEL }, ... }
  end

  views.p_name = vb:text { text = "", font = "bold", width = W_PANEL }
  views.p_main_tag = vb:popup {
    width = W_FIELD, items = { NO_TAG },
    tooltip = "What the plugin is. Known plugins have one by default: choose another one to replace it.",
    notifier = function(index)
      local record = state.results[state.selected]
      if not updating and record then
        app.set_main_tag(record, index > 1 and main_tag_items[index] or "")
      end
    end,
  }
  views.p_pills = {}
  local pill_grid = vb:column { spacing = 1 }
  for _ = 1, PILL_ROWS do
    -- The empty space keeps the height of a row without any tag, so that
    -- the fields below do not move from one plugin to the next.
    local pill_row = vb:row {
      spacing = VB.DEFAULT_CONTROL_SPACING,
      vb:space { width = 1, height = VB.DEFAULT_CONTROL_HEIGHT },
    }
    for _ = 1, PILL_COLUMNS do
      local i = #views.p_pills + 1
      views.p_pills[i] = vb:button {
        text = "", width = W_PILL, visible = false,
        notifier = function() remove_tag(i) end,
      }
      pill_row:add_child(views.p_pills[i])
    end
    pill_grid:add_child(pill_row)
  end
  views.p_new_tag = vb:textfield {
    width = W_FIELD - W_ADD,
    tooltip = "Click here, type a new tag, for example freeware, then press Enter",
    notifier = add_tags,
  }
  views.p_add_tag = vb:button {
    text = "Add", width = W_ADD,
    tooltip = "Add this tag to the plugin",
    -- Leaving the field already adds its text; this covers the other case.
    notifier = function() add_tags(views.p_new_tag.value) end,
  }
  views.p_choose_tag = vb:popup {
    width = W_FIELD, items = { CHOOSE_TAG },
    tooltip = "Add a tag from the list: the ones you already use come first",
    notifier = function(index)
      if not updating and index > 1 then
        add_tags(own_tag_items[index])
      end
    end,
  }
  views.p_color_tag = vb:popup {
    width = W_FIELD / 2, items = { "No tag" },
    tooltip = "Tag to choose a color for",
    notifier = function(index)
      local record = state.results[state.selected]
      if not updating and record then
        state.color_tag = record.custom_tags[index]
        update_panel()
      end
    end,
  }
  local color_items = { "Automatic" }
  for _, color in ipairs(tags.COLOR_NAMES) do
    color_items[#color_items + 1] = color
  end
  views.p_color = vb:popup {
    width = W_FIELD / 2, items = color_items,
    tooltip = "Color of this tag, for every plugin",
    notifier = function(index)
      if not updating and state.color_tag then
        app.set_tag_color(state.color_tag, tags.COLOR_NAMES[index - 1])
      end
    end,
  }

  -- The panel is as high as the list next to it: a space fills what the
  -- six lines and the pills leave.
  local line, gap = VB.DEFAULT_CONTROL_HEIGHT, VB.DEFAULT_CONTROL_SPACING
  local used = 6 * line + PILL_ROWS * line + (PILL_ROWS - 1) + 7 * gap
  local filler = math.max(1, (ROWS + 1) * (line + 1) - used)

  return vb:column {
    background = "group",
    margin = VB.DEFAULT_CONTROL_MARGIN,
    spacing = gap,
    visible = false,
    views.p_name,
    field("Main tag", views.p_main_tag),
    vb:text { text = "My tags", width = W_PANEL },
    pill_grid,
    field("New tag", views.p_new_tag, views.p_add_tag),
    field("Existing", views.p_choose_tag),
    field("Color", views.p_color_tag, views.p_color),
    vb:space { width = 1, height = filler },
  }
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
    -- As high as the header and the rows, with their spacing.
    height = (ROWS + 1) * (VB.DEFAULT_CONTROL_HEIGHT + 1),
    min = 0, max = ROWS, pagestep = ROWS, step = 1, value = 0,
    notifier = function(value)
      if not updating then
        scroll_to(value)
      end
    end,
  }

  views.header, views.header_cells = {}, {}
  local header = vb:row {
    spacing = VB.DEFAULT_CONTROL_SPACING,
    mouse_events = { "down", "drag", "up", "double" },
    mouse_handler = on_header_mouse,
  }
  for _, column in ipairs(COLUMNS) do
    local width = app.data.column_widths[column.id]
    views.header[column.id] = vb:text { text = "", style = "disabled", width = width - W_EDGE }
    if column.id == "description" then
      views.header[column.id].tooltip = "Double-click a description to edit it. An empty text brings the default one back."
    end
    views.header_cells[column.id] = vb:row {
      views.header[column.id],
      vb:text {
        text = "|", style = "disabled", width = W_EDGE, cursor = "resize_horizontal",
        tooltip = "Drag to change the width of the column. Double-click for the default width.",
      },
    }
    header:add_child(views.header_cells[column.id])
  end

  -- The list scrolls with the mouse wheel; clicks still reach the buttons.
  local list = vb:column {
    spacing = 1,
    mouse_events = { "wheel", "double" },
    mouse_handler = function(event)
      if event.type == "wheel" then
        if event.direction == "up" then
          scroll_to(state.offset - WHEEL_STEP)
        elseif event.direction == "down" then
          scroll_to(state.offset + WHEEL_STEP)
        end
        return nil
      elseif event.type == "double" then
        local index = description_row_at(event.position)
        if index and state.results[state.offset + index] then
          start_edit(index)
          return nil
        end
      end
      return event
    end,
  }
  for i = 1, ROWS do
    local row = {}
    row.name = vb:button {
      text = "", width = app.data.column_widths.name, align = "left",
      notifier = function()
        insert(state.results[state.offset + i])
      end,
    }
    for _, id in ipairs({ "kind", "vendor", "description" }) do
      row[id] = vb:text { text = "", width = app.data.column_widths[id] }
    end
    row.editor = vb:textfield {
      width = app.data.column_widths.description, visible = false,
      notifier = function(value)
        if not updating then
          finish_edit(value)
        end
      end,
    }
    rows[i] = row
    list:add_child(vb:row { spacing = VB.DEFAULT_CONTROL_SPACING,
      row.name, row.kind, row.vendor, row.description, row.editor })
  end

  views.query_pills = {}
  -- Always there, even without tags: the window keeps the same height when
  -- the tags are turned on or off.
  views.query_pill_row = vb:row {
    spacing = VB.DEFAULT_CONTROL_SPACING,
    vb:space { width = W_LABEL - VB.DEFAULT_CONTROL_SPACING, height = VB.DEFAULT_CONTROL_HEIGHT },
  }
  for i = 1, QUERY_PILLS do
    views.query_pills[i] = vb:button {
      text = "", width = W_PILL, visible = false,
      notifier = function()
        local rest = tags.without(state.parts, state.pill_parts[i])
        -- The final space lets the next typed letter start a new word.
        state.query = rest == "" and "" or rest .. " "
        update_results()
      end,
    }
    views.query_pill_row:add_child(views.query_pills[i])
  end

  views.panel = build_panel(vb)
  views.panel_button = vb:button {
    text = "Hide panel", width = 80, visible = false,
    tooltip = "Show or hide the tags of the selected plugin",
    notifier = function()
      app.data.settings.tag_panel = not app.data.settings.tag_panel
      app.save()
      update_panel()
    end,
  }

  local function add_check_box(row, option)
    row:add_child(vb:checkbox {
      value = app.data.settings[option.setting],
      tooltip = option.tooltip,
      notifier = function(value)
        app.set_option(option.setting, value)
      end,
    })
    row:add_child(vb:text { text = option.label, width = option.width, tooltip = option.tooltip })
  end
  local options = vb:row { spacing = VB.DEFAULT_CONTROL_SPACING }
  for _, option in ipairs(OPTIONS) do
    add_check_box(options, option)
  end
  local columns = vb:row {
    spacing = VB.DEFAULT_CONTROL_SPACING,
    vb:text { text = "Columns", width = W_LABEL },
  }
  for _, column in ipairs(COLUMNS) do
    if column.setting then
      add_check_box(columns, column)
    end
  end

  options:add_child(views.panel_button)

  return vb:column {
    margin = VB.DEFAULT_DIALOG_MARGIN,
    spacing = VB.DEFAULT_CONTROL_SPACING,
    vb:row { vb:text { text = "Search", width = W_LABEL }, views.query },
    views.query_pill_row,
    views.status,
    views.target,
    vb:row {
      spacing = VB.DEFAULT_DIALOG_SPACING,
      vb:row {
        background = "group",
        margin = VB.DEFAULT_CONTROL_MARGIN,
        spacing = VB.DEFAULT_CONTROL_SPACING,
        vb:column { spacing = 1, header, list },
        views.scrollbar,
      },
      views.panel,
    },
    options,
    columns,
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
    commit_edit()
    apply_columns()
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
  drag, edit = nil, nil
  local content = build_content()
  apply_columns()
  update_results()
  dialog = renoise.app():show_custom_dialog(app.name, content, key_handler)
end

return M
