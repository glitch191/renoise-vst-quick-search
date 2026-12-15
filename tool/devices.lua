--[[
  devices.lua

  The places where the tool talks to the song: listing the effect and
  instrument plugins Renoise offers, describing where a plugin would go,
  inserting an effect at the end of the selected track's DSP chain, and
  loading an instrument plugin in the selected instrument slot or in a new
  one. Every function catches errors and never raises.
]]

local M = {}

-- Raw available_device_infos of the selected track, or nil and a message.
function M.fetch_effect_infos()
  local ok, result = pcall(function()
    return renoise.song().selected_track.available_device_infos
  end)
  if not ok then
    return nil, tostring(result)
  end
  return result or {}
end

-- Raw available_plugin_infos of the selected instrument, or nil and a message.
function M.fetch_instrument_infos()
  local ok, result = pcall(function()
    return renoise.song().selected_instrument.plugin_properties.available_plugin_infos
  end)
  if not ok then
    return nil, tostring(result)
  end
  return result or {}
end

local function contains(list, value)
  for _, item in ipairs(list or {}) do
    if item == value then
      return true
    end
  end
  return false
end

-- The record's preferred build if it is available, else its other build.
local function available_path(record, available)
  if contains(available, record.path) then
    return record.path
  end
  for _, other in pairs(record.paths or {}) do
    if contains(available, other) then
      return other
    end
  end
  return nil
end

local function unavailable(record)
  return ("'%s' is no longer available. Use Rescan Plugins to refresh the list."):format(record.name)
end

-- Open the editor window of a device or plugin device, when it has one.
local function open_editor(device)
  pcall(function()
    if device and device.external_editor_available then
      device.external_editor_visible = true
    end
  end)
end

-- True when the selected instrument slot holds samples or a plugin.
function M.instrument_slot_in_use()
  local ok, used = pcall(function()
    local instrument = renoise.song().selected_instrument
    return #instrument.samples > 0 or instrument.plugin_properties.plugin_loaded
  end)
  return ok and used == true
end

--[[
  One line saying where a plugin of this kind would go, for the window.
    "Goes to the end of Track 01's DSP chain."
    "Goes to instrument 03 (empty)."
    "Replaces instrument 03 Piano. Shift+Enter or Ctrl+Enter: new slot."
]]
function M.target_text(kind)
  local ok, text = pcall(function()
    local song = renoise.song()
    if kind == "Instrument" then
      local index = song.selected_instrument_index
      local name = song.selected_instrument.name
      local label = ("instrument %02X"):format(index - 1)
      if M.instrument_slot_in_use() then
        if name ~= "" then
          label = label .. " " .. name
        end
        return ("Replaces %s. Shift+Enter or Ctrl+Enter: new slot."):format(label)
      end
      return ("Goes to %s (empty)."):format(label)
    end
    return ("Goes to the end of %s's DSP chain."):format(song.selected_track.name)
  end)
  return ok and text or ""
end

--[[
  Insert an effect at the end of the selected track's DSP chain and select
  it. options.open_editor opens its editor window when it has one.
  Returns true, or false and a message.
]]
function M.insert_effect(record, options)
  options = options or {}
  local ok, result, message = pcall(function()
    local song = renoise.song()
    local track = song.selected_track
    local path = available_path(record, track.available_devices)
    if not path then
      return false, unavailable(record)
    end

    -- The mixer device is always at position 1, so the end is never before it.
    local index = math.max(2, #track.devices + 1)
    song:describe_undo("Insert " .. record.name)
    local device = track:insert_device_at(path, index)
    -- Selecting can fail when the DSP chain is not the visible one.
    pcall(function()
      song.selected_track_device_index = index
    end)
    if options.open_editor then
      open_editor(device)
    end
    return true
  end)
  if not ok then
    return false, ("Could not insert '%s': %s"):format(record.name, tostring(result))
  end
  return result, message
end

--[[
  Load an instrument plugin.
    options.new_slot     insert a new instrument right after the selected
                         one, select it and load the plugin there
    options.open_editor  open the plugin's editor window when it has one
  Otherwise the plugin goes to the selected slot. When that slot is in use,
  confirm(record) is called first and must return true; the slot is then
  cleared before loading. Returns true, false and a message, or false and
  nil when the user cancelled.
]]
function M.load_instrument(record, confirm, options)
  options = options or {}
  local ok, result, message = pcall(function()
    local song = renoise.song()
    local path = available_path(record, song.selected_instrument.plugin_properties.available_plugins)
    if not path then
      return false, unavailable(record)
    end

    if options.new_slot then
      song:describe_undo("Load " .. record.name)
      local index = song.selected_instrument_index + 1
      song:insert_instrument_at(index)
      song.selected_instrument_index = index
    elseif M.instrument_slot_in_use() then
      if not (confirm and confirm(record)) then
        return false, nil
      end
      song:describe_undo("Load " .. record.name)
      song.selected_instrument:clear()
    else
      song:describe_undo("Load " .. record.name)
    end

    -- Read the properties again: the slot may have changed above.
    local properties = song.selected_instrument.plugin_properties
    if not properties:load_plugin(path) then
      return false, ("Renoise could not load '%s'. The plugin may have been removed or failed to start."):format(record.name)
    end
    if options.open_editor then
      open_editor(properties.plugin_device)
    end
    return true
  end)
  if not ok then
    return false, ("Could not load '%s': %s"):format(record.name, tostring(result))
  end
  return result, message
end

return M
