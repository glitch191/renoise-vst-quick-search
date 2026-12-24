--[[
  tag_types.lua

  The broader search tags that the category of a main tag gives to its
  plugins: a "fet compressor" is also found with "compressor", an "analog
  synth" with "synth".

  Categories of effects come from data/tag_list.lua, categories of
  instruments from data/instrument_tags.lua.
]]

return {
  -- Effects
  ["Compressor"] = { "compressor" },
  ["Limiter"] = { "limiter" },
  ["Gate and Expander"] = { "gate" },
  ["Transient Shaper"] = { "transient shaper" },
  ["De-esser"] = { "de-esser" },
  ["Saturation and Distortion"] = { "saturation", "distortion" },
  ["EQ"] = { "eq" },
  ["Stereo and Imaging"] = { "stereo" },
  ["Filter"] = { "filter" },
  ["Lo-fi, Tape and Vintage"] = { "lo-fi" },
  ["Channel Strip and Console"] = { "channel strip" },
  ["Mastering"] = { "mastering" },
  ["Chorus"] = { "chorus" },
  ["Flanger"] = { "flanger" },
  ["Phaser"] = { "phaser" },
  ["Tremolo and Vibrato"] = { "tremolo", "vibrato" },
  ["Ensemble"] = { "ensemble" },
  ["Modulation"] = { "modulation" },
  ["Delay and Echo"] = { "delay" },
  ["Reverb and Space"] = { "reverb" },
  ["Pitch, Granular and Glitch"] = { "sound design" },
  ["Creative Multi-FX"] = { "multi-fx" },
  ["Metering and Analysis"] = { "metering" },
  ["Utility"] = { "utility" },
  ["Meta Device"] = { "utility" },

  -- Instruments
  ["Synth"] = { "synth" },
  ["Sampler"] = { "sampler" },
  ["Workstation"] = { "multi-instrument" },
  ["Drums"] = { "drums" },
  ["Keys"] = { "keys" },
  ["Guitar"] = { "guitar" },
  ["Bass"] = { "bass" },
  ["Orchestral"] = { "orchestral" },
  ["Voice"] = { "vocal" },
  ["World"] = { "world" },
  ["Cinematic"] = { "cinematic" },
}
