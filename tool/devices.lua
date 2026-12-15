--[[
  devices.lua

  The places where the tool talks to the song: listing the effect and
  instrument plugins Renoise offers, inserting an effect in the DSP chain
  of the selected track, and loading an instrument plugin in the selected
  instrument slot. Every function catches errors and never raises.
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

--[[
  Insert an effect right after the selected device of the selected track,
  or at the end of its DSP chain when no device is selected. Never before
  the mixer device at position 1. The new device becomes the selected one.
  Returns true, or false and a message.
]]
function M.insert_effect(record)
  local ok, result, message = pcall(function()
    local song = renoise.song()
    local track = song.selected_track
    local path = available_path(record, track.available_devices)
    if not path then
      return false, unavailable(record)
    end

    local device_count = #track.devices
    local selected = song.selected_track_device_index or 0
    local index
    if selected >= 1 and selected <= device_count then
      index = selected + 1
    else
      index = device_count + 1
    end
    if index < 2 then
      index = 2
    end

    song:describe_undo("Insert " .. record.name)
    track:insert_device_at(path, index)
    -- Selecting can fail when the DSP chain is not the visible one.
    pcall(function()
      song.selected_track_device_index = index
    end)
    return true
  end)
  if not ok then
    return false, ("Could not insert '%s': %s"):format(record.name, tostring(result))
  end
  return result, message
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
  Load an instrument plugin in the selected instrument slot. When the slot
  is in use, confirm(record) is called first and must return true; the slot
  is then cleared before loading. Returns true, false and a message, or
  false and nil when the user cancelled.
]]
function M.load_instrument(record, confirm)
  local ok, result, message = pcall(function()
    local song = renoise.song()
    local instrument = song.selected_instrument
    local properties = instrument.plugin_properties
    local path = available_path(record, properties.available_plugins)
    if not path then
      return false, unavailable(record)
    end

    if M.instrument_slot_in_use() then
      if not (confirm and confirm(record)) then
        return false, nil
      end
      song:describe_undo("Load " .. record.name)
      instrument:clear()
    else
      song:describe_undo("Load " .. record.name)
    end

    -- Read the properties again: clear() may have replaced them.
    if not song.selected_instrument.plugin_properties:load_plugin(path) then
      return false, ("Renoise could not load '%s'. The plugin may have been removed or failed to start."):format(record.name)
    end
    return true
  end)
  if not ok then
    return false, ("Could not load '%s': %s"):format(record.name, tostring(result))
  end
  return result, message
end

return M
