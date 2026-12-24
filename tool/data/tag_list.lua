--[[
  tag_list.lua

  The default tags of effects: what an effect is, more precisely than its
  category. data/tag_plugins.lua gives one of them to each known effect.

  Each line is { tag, category }:
    tag       lower case, 24 characters at most
    category  a category of data/tag_types.lua
]]

return {
  -- EQ
  { "parametric eq", "EQ" },
  { "dynamic eq", "EQ" },
  { "graphic eq", "EQ" },
  { "linear phase eq", "EQ" },
  { "passive eq", "EQ" },
  { "console eq", "EQ" },
  { "vintage eq", "EQ" },
  { "mastering eq", "EQ" },
  { "tilt eq", "EQ" },
  { "matching eq", "EQ" },
  { "resonance suppressor", "EQ" },
  { "air eq", "EQ" },
  { "low end tool", "EQ" },

  -- Dynamics
  { "fet compressor", "Compressor" },
  { "opto compressor", "Compressor" },
  { "vca compressor", "Compressor" },
  { "vari-mu compressor", "Compressor" },
  { "diode compressor", "Compressor" },
  { "bus compressor", "Compressor" },
  { "multiband compressor", "Compressor" },
  { "parallel compressor", "Compressor" },
  { "spectral compressor", "Compressor" },
  { "clean compressor", "Compressor" },
  { "character compressor", "Compressor" },
  { "vintage compressor", "Compressor" },
  { "leveler", "Compressor" },
  { "ducker", "Utility" },
  { "limiter", "Limiter" },
  { "multiband limiter", "Limiter" },
  { "clipper", "Limiter" },
  { "gate", "Gate and Expander" },
  { "expander", "Gate and Expander" },
  { "transient shaper", "Transient Shaper" },
  { "de-esser", "De-esser" },

  -- Saturation and distortion
  { "tube saturation", "Saturation and Distortion" },
  { "tape saturation", "Saturation and Distortion" },
  { "console saturation", "Saturation and Distortion" },
  { "saturation", "Saturation and Distortion" },
  { "preamp", "Saturation and Distortion" },
  { "distortion", "Saturation and Distortion" },
  { "overdrive", "Saturation and Distortion" },
  { "fuzz", "Saturation and Distortion" },
  { "multiband distortion", "Saturation and Distortion" },
  { "waveshaper", "Saturation and Distortion" },
  { "exciter", "Saturation and Distortion" },
  { "bass enhancer", "Saturation and Distortion" },
  { "amp sim", "Creative Multi-FX" },
  { "cabinet sim", "Creative Multi-FX" },
  { "guitar pedal", "Saturation and Distortion" },

  -- Lo-fi
  { "bitcrusher", "Lo-fi, Tape and Vintage" },
  { "tape machine", "Lo-fi, Tape and Vintage" },
  { "cassette", "Lo-fi, Tape and Vintage" },
  { "vinyl", "Lo-fi, Tape and Vintage" },
  { "lo-fi", "Lo-fi, Tape and Vintage" },
  { "vintage sampler", "Lo-fi, Tape and Vintage" },
  { "wow and flutter", "Lo-fi, Tape and Vintage" },
  { "speaker simulation", "Lo-fi, Tape and Vintage" },
  { "noise generator", "Lo-fi, Tape and Vintage" },

  -- Stereo
  { "stereo widener", "Stereo and Imaging" },
  { "auto-pan", "Stereo and Imaging" },
  { "panner", "Stereo and Imaging" },
  { "mid/side tool", "Stereo and Imaging" },
  { "stereo tool", "Stereo and Imaging" },
  { "spatial audio", "Stereo and Imaging" },

  -- Filter
  { "filter", "Filter" },
  { "synth filter", "Filter" },
  { "envelope filter", "Filter" },
  { "creative filter", "Filter" },
  { "phase rotator", "Filter" },

  -- Mix bus and mastering
  { "channel strip", "Channel Strip and Console" },
  { "console emulation", "Channel Strip and Console" },
  { "vocal chain", "Channel Strip and Console" },
  { "drum processor", "Channel Strip and Console" },
  { "bass processor", "Channel Strip and Console" },
  { "guitar processor", "Channel Strip and Console" },
  { "mix bus processor", "Mastering" },
  { "mastering suite", "Mastering" },

  -- Modulation
  { "chorus", "Chorus" },
  { "ensemble", "Ensemble" },
  { "doubler", "Ensemble" },
  { "flanger", "Flanger" },
  { "phaser", "Phaser" },
  { "tremolo", "Tremolo and Vibrato" },
  { "vibrato", "Tremolo and Vibrato" },
  { "rotary speaker", "Modulation" },
  { "ring modulator", "Modulation" },
  { "frequency shifter", "Modulation" },
  { "volume shaper", "Modulation" },
  { "modulation", "Modulation" },

  -- Delay
  { "tape delay", "Delay and Echo" },
  { "analog delay", "Delay and Echo" },
  { "digital delay", "Delay and Echo" },
  { "multi-tap delay", "Delay and Echo" },
  { "granular delay", "Delay and Echo" },
  { "dub delay", "Delay and Echo" },
  { "creative delay", "Delay and Echo" },
  { "delay", "Delay and Echo" },

  -- Reverb
  { "algorithmic reverb", "Reverb and Space" },
  { "convolution reverb", "Reverb and Space" },
  { "plate reverb", "Reverb and Space" },
  { "spring reverb", "Reverb and Space" },
  { "hall reverb", "Reverb and Space" },
  { "room reverb", "Reverb and Space" },
  { "chamber reverb", "Reverb and Space" },
  { "shimmer reverb", "Reverb and Space" },
  { "ambient reverb", "Reverb and Space" },
  { "vintage digital reverb", "Reverb and Space" },
  { "creative reverb", "Reverb and Space" },
  { "de-reverb", "Utility" },

  -- Pitch, texture, glitch
  { "pitch correction", "Pitch, Granular and Glitch" },
  { "pitch shifter", "Pitch, Granular and Glitch" },
  { "harmonizer", "Pitch, Granular and Glitch" },
  { "voice changer", "Pitch, Granular and Glitch" },
  { "vocoder", "Creative Multi-FX" },
  { "granular", "Pitch, Granular and Glitch" },
  { "glitch", "Pitch, Granular and Glitch" },
  { "stutter", "Pitch, Granular and Glitch" },
  { "half-time", "Pitch, Granular and Glitch" },
  { "tape stop", "Pitch, Granular and Glitch" },
  { "spectral effect", "Creative Multi-FX" },
  { "resonator", "Creative Multi-FX" },
  { "sequenced multi-fx", "Creative Multi-FX" },
  { "modular effects", "Creative Multi-FX" },
  { "multi-fx", "Creative Multi-FX" },
  { "transition effect", "Creative Multi-FX" },

  -- Repair
  { "noise reduction", "Utility" },
  { "de-clicker", "Utility" },
  { "audio repair", "Utility" },
  { "voice isolation", "Utility" },
  { "de-breath", "Utility" },

  -- Metering and utility
  { "spectrum analyzer", "Metering and Analysis" },
  { "loudness meter", "Metering and Analysis" },
  { "vu meter", "Metering and Analysis" },
  { "oscilloscope", "Metering and Analysis" },
  { "stereo meter", "Metering and Analysis" },
  { "metering suite", "Metering and Analysis" },
  { "reference tool", "Metering and Analysis" },
  { "mix checker", "Metering and Analysis" },
  { "tuner", "Metering and Analysis" },
  { "gain", "Utility" },
  { "phase alignment", "Utility" },
  { "vocal alignment", "Utility" },
  { "room correction", "Utility" },
  { "headphone monitoring", "Utility" },
  { "monitor control", "Utility" },
  { "plugin host", "Utility" },
  { "routing tool", "Utility" },
  { "dither", "Utility" },
  { "mic modeling", "Utility" },
  { "test tool", "Utility" },
}
