--[[
  instrument_keywords.lua

  Rules used to guess the main tag of an instrument that is not in
  data/instrument_plugins.lua, from its name only. The first matching
  pattern wins, so the most specific ones come first. Same format as
  data/keywords.lua; categories come from data/tag_types.lua.
]]

return {
  finer = {
    ["Drums"] = {
      { "kick", "kick designer" }, { "percuss", "percussion" }, { "drum ?kit", "acoustic drums" },
      { "drum ?mach", "drum machine" },
    },
    ["Keys"] = {
      { "e%-?piano", "electric piano" }, { "electric piano", "electric piano" }, { "rhodes", "electric piano" },
      { "wurli", "electric piano" }, { "piano", "piano" }, { "clav", "clavinet" }, { "harpsi", "harpsichord" },
      { "mellotron", "tape keyboard" }, { "organ", "organ" }, { "hammond", "organ" },
      { "marimba", "mallets" }, { "vibraph", "mallets" }, { "celest", "mallets" }, { "kalimba", "mallets" },
    },
    ["Guitar"] = { { "acoustic", "acoustic guitar" }, { "electric", "electric guitar" } },
    ["Bass"] = { { "bass ?guitar", "bass guitar" } },
    ["Orchestral"] = {
      { "string", "strings" }, { "violin", "strings" }, { "cello", "strings" }, { "brass", "brass" },
      { "trumpet", "brass" }, { "sax", "woodwinds" }, { "flute", "woodwinds" }, { "orchest", "orchestra" },
    },
    ["Voice"] = { { "choir", "choir" } },
    ["Synth"] = {
      { "%f[%w]fm%f[%W]", "fm synth" }, { "wavetable", "wavetable synth" }, { "303", "acid bass" },
      { "bass", "bass synth" }, { "8%-?bit", "chiptune" }, { "%f[%w]chip", "chiptune" },
      { "%f[%w]pads?%f[%W]", "pad machine" }, { "modular", "modular synth" },
    },
  },
  rules = {
    { category = "Drums", patterns = { "drum", "%f[%w]kick", "percuss", "%f[%w][89]09%f[%W]", "%f[%w]808%f[%W]" } },
    { category = "Sampler", patterns = { "sampler" } },
    { category = "Keys", patterns = {
      "piano", "rhodes", "wurli", "%f[%w]organ%f[%W]", "hammond", "clavinet", "harpsi", "mellotron",
      "marimba", "vibraph", "celest", "kalimba",
    } },
    { category = "Guitar", patterns = { "guitar" } },
    { category = "Orchestral", patterns = {
      "strings%f[%W]", "violin", "cello", "brass", "trumpet", "%f[%w]sax", "flute", "orchest",
    } },
    { category = "Voice", patterns = { "choir" } },
    { category = "Synth", patterns = {
      "synth", "%f[%w]303%f[%W]", "wavetable", "8%-?bit", "%f[%w]chip", "%f[%w]pads?%f[%W]", "%f[%w]fm%f[%W]",
    } },
    { category = "Bass", patterns = { "%f[%w]bass%f[%W]" } },
  },
}
