--[[
  native_effects.lua

  Default tags of the native Renoise effects, in the format of
  data/tag_plugins.lua, and the tags that only they use.
]]

return {
  tags = {
    { "meta device", "Meta Device" },
    { "send", "Meta Device" },
  },
  plugins = {
    { vendor = "Renoise", strict = true, list = [[
      parametric eq: EQ 5; EQ 10
      console eq: Mixer EQ
      filter: Analog Filter; Digital Filter; Filter; Filter 2; Filter 3
      creative filter: Comb Filter; Comb Filter 2; Scream Filter; Scream Filter 2
      bus compressor: Bus Compressor
      clean compressor: Compressor
      limiter: Maximizer
      gate: Gate; Gate 2
      distortion: Distortion; Distortion 2
      cabinet sim: Cabinet Simulator
      exciter: Exciter
      bitcrusher: LofiMat; LofiMat 2
      chorus: Chorus; Chorus 2
      flanger: Flanger; Flanger 2
      phaser: Phaser; Phaser 2
      ring modulator: RingMod; RingMod 2
      digital delay: Delay
      multi-tap delay: Multitap
      algorithmic reverb: Reverb; mpReverb; mpReverb 2
      convolution reverb: Convolver
      stereo widener: Stereo Expander
      gain: Gainer; DC Offset
      stutter: Repeater
      multi-fx: Doofer
      routing tool: Line Input; ReWire Input
      send: Send; Multiband Send
      meta device: Hydra; Instr. Automation; Instr. MIDI Control; Instr. Macros; Key Tracker; LFO; Meta Mixer; Signal Follower; Velocity Tracker; XY Pad; Formula]] },
  },
}
