--[[
  instrument_tags.lua

  The default tags of instruments: what an instrument is, more precisely
  than its category. data/instrument_plugins.lua gives one of them to each
  known instrument.

  Each line is { tag, category, description }, as in data/tag_list.lua; the
  descriptions are for data/instrument_descriptions.lua.
]]

return {
  -- Synthesizers
  { "analog synth", "Synth", "Analog style synth. Oscillators through a filter, for basses, leads and pads." },
  { "vintage synth", "Synth", "Emulation of a vintage synth, with its character and limits." },
  { "fm synth", "Synth", "FM synth. Bells, electric pianos, metallic tones and sharp basses." },
  { "wavetable synth", "Synth", "Wavetable synth. Moving, modern basses, leads and pads." },
  { "additive synth", "Synth", "Additive synth. Builds sounds from many single harmonics." },
  { "granular synth", "Synth", "Granular synth. Turns samples into clouds, textures and pads." },
  { "physical modeling", "Synth", "Physical modeling instrument. Computes strings, tubes or struck objects instead of playing samples." },
  { "vector synth", "Synth", "Vector synth. Blends several sounds along a path, for evolving pads." },
  { "digital synth", "Synth", "Digital synth in the style of the 1980s and 1990s. Clean, glassy or gritty tones." },
  { "hybrid synth", "Synth", "Synth that combines several types of synthesis." },
  { "modular synth", "Synth", "Modular synth. Patch your own instrument from separate modules." },
  { "semi-modular synth", "Synth", "Semi-modular synth. Plays at once, and can be patched further." },
  { "string machine", "Synth", "String machine. Vintage ensemble strings and pads." },
  { "bass synth", "Synth", "Synth made for basses." },
  { "acid bass", "Synth", "Bass line synth in the TB-303 tradition. Squelchy acid sequences." },
  { "chiptune", "Synth", "Chip sounds of old game consoles and computers." },
  { "pad machine", "Synth", "Instrument made for pads and atmospheres." },
  { "spectral synth", "Synth", "Spectral synth. Reshapes the frequency content of sounds and samples." },
  { "synth", "Synth", "Synthesizer." },

  -- Samplers and libraries
  { "sampler", "Sampler", "Sampler. Plays and shapes your own samples across the keyboard." },
  { "sample player", "Sampler", "Player for ready-made sample libraries." },
  { "loop player", "Sampler", "Plays and varies loops in time with the song." },
  { "slicer", "Sampler", "Cuts loops into slices to play and rearrange them." },
  { "vintage keyboard samples", "Sampler", "Samples of vintage keyboards." },
  { "workstation", "Workstation", "Workstation. Many kinds of instruments in one plugin." },
  { "rompler", "Workstation", "Sample based sound module with many presets, ready to use." },

  -- Drums
  { "drum machine", "Drums", "Drum machine. Electronic kits with a pattern sequencer." },
  { "acoustic drums", "Drums", "Sampled or modeled acoustic drum kits." },
  { "drum synth", "Drums", "Drum synth. Creates kicks, snares and percussion from scratch." },
  { "drum sampler", "Drums", "Drum sampler. Builds kits from your own samples." },
  { "kick designer", "Drums", "Designs kick drums: pitch, click, body and tail." },
  { "percussion", "Drums", "Percussion instrument." },
  { "groovebox", "Drums", "Groovebox. Sounds, patterns and song ideas in one place." },

  -- Keys
  { "piano", "Keys", "Acoustic piano." },
  { "electric piano", "Keys", "Electric piano, in the style of the Rhodes or the Wurlitzer." },
  { "organ", "Keys", "Organ." },
  { "clavinet", "Keys", "Clavinet. Percussive, funky keyboard parts." },
  { "harpsichord", "Keys", "Harpsichord." },
  { "tape keyboard", "Keys", "Tape keyboard in the style of the Mellotron. Vintage strings, choirs and flutes." },
  { "mallets", "Keys", "Mallet instrument: marimba, vibraphone, bells and the like." },
  { "stage keyboard", "Keys", "Stage keyboard sounds: pianos, organs and electric pianos." },

  -- Played instruments
  { "electric guitar", "Guitar", "Electric guitar." },
  { "acoustic guitar", "Guitar", "Acoustic guitar." },
  { "bass guitar", "Bass", "Bass guitar." },
  { "strings", "Orchestral", "String section or solo strings." },
  { "brass", "Orchestral", "Brass instruments." },
  { "woodwinds", "Orchestral", "Woodwind instruments." },
  { "orchestra", "Orchestral", "Orchestral instruments." },
  { "choir", "Voice", "Choir voices." },
  { "singing voice", "Voice", "Singing voice synthesizer. Sings the lyrics you write." },
  { "world instruments", "World", "Traditional instruments from around the world." },
  { "cinematic textures", "Cinematic", "Cinematic textures and atmospheres." },
}
