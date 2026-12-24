--[[
  instrument_tags.lua

  The default tags of instruments: what an instrument is, more precisely
  than its category. data/instrument_plugins.lua gives one of them to each
  known instrument.

  Each line is { tag, category }:
    tag       lower case, 24 characters at most
    category  a category of data/tag_types.lua
]]

return {
  -- Synthesizers
  { "analog synth", "Synth" },
  { "vintage synth", "Synth" },
  { "fm synth", "Synth" },
  { "wavetable synth", "Synth" },
  { "additive synth", "Synth" },
  { "granular synth", "Synth" },
  { "physical modeling", "Synth" },
  { "vector synth", "Synth" },
  { "digital synth", "Synth" },
  { "hybrid synth", "Synth" },
  { "modular synth", "Synth" },
  { "semi-modular synth", "Synth" },
  { "string machine", "Synth" },
  { "bass synth", "Synth" },
  { "acid bass", "Synth" },
  { "chiptune", "Synth" },
  { "pad machine", "Synth" },
  { "spectral synth", "Synth" },
  { "synth", "Synth" },

  -- Samplers and libraries
  { "sampler", "Sampler" },
  { "sample player", "Sampler" },
  { "loop player", "Sampler" },
  { "slicer", "Sampler" },
  { "vintage keyboard samples", "Sampler" },
  { "workstation", "Workstation" },
  { "rompler", "Workstation" },

  -- Drums
  { "drum machine", "Drums" },
  { "acoustic drums", "Drums" },
  { "drum synth", "Drums" },
  { "drum sampler", "Drums" },
  { "kick designer", "Drums" },
  { "percussion", "Drums" },
  { "groovebox", "Drums" },

  -- Keys
  { "piano", "Keys" },
  { "electric piano", "Keys" },
  { "organ", "Keys" },
  { "clavinet", "Keys" },
  { "harpsichord", "Keys" },
  { "tape keyboard", "Keys" },
  { "mallets", "Keys" },
  { "stage keyboard", "Keys" },

  -- Played instruments
  { "electric guitar", "Guitar" },
  { "acoustic guitar", "Guitar" },
  { "bass guitar", "Bass" },
  { "strings", "Orchestral" },
  { "brass", "Orchestral" },
  { "woodwinds", "Orchestral" },
  { "orchestra", "Orchestral" },
  { "choir", "Voice" },
  { "singing voice", "Voice" },
  { "world instruments", "World" },
  { "cinematic textures", "Cinematic" },
}
