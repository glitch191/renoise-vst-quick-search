--[[
  type_descriptions.lua

  Description of each category of data/tag_types.lua, for a plugin whose
  name only tells its category (see core/guess.lua).
]]

return {
  -- Effects
  ["Compressor"] = "Compressor. Evens out the level and adds punch.",
  ["Limiter"] = "Limiter. Stops peaks and raises the loudness.",
  ["Gate and Expander"] = "Gate or expander. Lowers the signal below a threshold.",
  ["Transient Shaper"] = "Transient shaper. More or less attack and sustain.",
  ["De-esser"] = "De-esser. Reduces harsh S and T sounds on vocals.",
  ["Saturation and Distortion"] = "Saturation or distortion. Adds harmonics, warmth or grit.",
  ["EQ"] = "EQ. Boosts or cuts parts of the spectrum.",
  ["Stereo and Imaging"] = "Stereo tool. Changes width or position.",
  ["Filter"] = "Filter. Removes or emphasizes part of the spectrum.",
  ["Lo-fi, Tape and Vintage"] = "Lo-fi or vintage color.",
  ["Channel Strip and Console"] = "Channel strip or console sound.",
  ["Mastering"] = "Mastering tool, for a full mix.",
  ["Chorus"] = "Chorus. Thickens and widens the sound.",
  ["Flanger"] = "Flanger. Sweeping comb filter effect.",
  ["Phaser"] = "Phaser. Sweeping notches for a swirling movement.",
  ["Tremolo and Vibrato"] = "Tremolo or vibrato. Moves the volume or the pitch.",
  ["Ensemble"] = "Ensemble. Makes one voice sound like several.",
  ["Modulation"] = "Modulation effect.",
  ["Delay and Echo"] = "Delay. Repeats the sound as echoes.",
  ["Reverb and Space"] = "Reverb. Places the sound in a space.",
  ["Pitch, Granular and Glitch"] = "Pitch, granular or glitch effect, for sound design.",
  ["Creative Multi-FX"] = "Several effects in one plugin.",
  ["Metering and Analysis"] = "Meter or analyzer. Does not change the sound.",
  ["Utility"] = "Utility for everyday mixing tasks.",

  -- Instruments
  ["Synth"] = "Synthesizer.",
  ["Sampler"] = "Sampler or sample player.",
  ["Workstation"] = "Many kinds of instruments in one plugin.",
  ["Drums"] = "Drums or percussion.",
  ["Keys"] = "Keyboard instrument.",
  ["Guitar"] = "Guitar.",
  ["Bass"] = "Bass.",
  ["Orchestral"] = "Orchestral instruments.",
  ["Voice"] = "Voices.",
}
