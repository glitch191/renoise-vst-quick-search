--[[
  native_effects.lua

  Default tags and descriptions of the native Renoise effects, in the format
  of data/tag_plugins.lua and data/descriptions.lua, and the tags that only
  they use.
]]

return {
  tags = {
    { "meta device", "Meta Device", "Controls the parameters of other devices." },
    { "send", "Meta Device", "Sends the signal to a send track." },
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
  descriptions = {
    { vendor = "Renoise", list = [[
      EQ 5 = Five band parametric EQ.
      EQ 10 = Ten band parametric EQ.
      Mixer EQ = Three band EQ in the style of a DJ or mixing desk.
      Analog Filter = Resonant filter with analog style models and drive.
      Digital Filter = Clean digital filter with many shapes and slopes.
      Filter; Filter 2; Filter 3 = Resonant filter of earlier Renoise versions.
      Comb Filter; Comb Filter 2 = Comb filter. Metallic, resonant and tuned tones.
      Scream Filter; Scream Filter 2 = Resonant filter with built-in distortion.
      Bus Compressor = Smooth compressor for groups and the master. Glues a mix together.
      Compressor = Compressor for single tracks. Controls peaks and adds punch.
      Maximizer = Peak limiter that makes the signal louder.
      Gate; Gate 2 = Silences the signal below a threshold. Removes noise and tightens drums.
      Distortion; Distortion 2 = Distortion with several shapes, from warm to harsh.
      Cabinet Simulator = Distortion through a guitar or bass speaker cabinet.
      Exciter = Adds harmonics and presence, by frequency band.
      LofiMat; LofiMat 2 = Lowers bit depth and sample rate, for gritty digital sounds.
      Chorus; Chorus 2 = Thickens and widens the sound with modulated copies.
      Flanger; Flanger 2 = Sweeping comb filter effect.
      Phaser; Phaser 2 = Sweeping notches for a swirling movement.
      RingMod; RingMod 2 = Ring modulator. Metallic and bell-like tones.
      Delay = Stereo delay synced to lines or free.
      Multitap = Delay with several taps, each with its own settings.
      Reverb = Simple algorithmic reverb.
      mpReverb; mpReverb 2 = Algorithmic reverb with more settings than Reverb.
      Convolver = Convolution reverb. Loads impulse responses of rooms and gear.
      Stereo Expander = Changes the stereo width, from mono to very wide.
      Gainer = Changes volume and panning, and can invert the phase.
      DC Offset = Adds or removes a DC offset.
      Repeater = Repeats short slices in time with the song, for stutters.
      Doofer = Holds a chain of effects behind a few macro controls.
      Line Input = Brings the signal of an audio input into the track.
      ReWire Input = Brings the signal of a ReWire application into the track.
      Send = Sends the signal to a send track.
      Multiband Send = Splits the signal in three bands, each to its own send track.
      Hydra = One input that controls several parameters.
      Instr. Automation = Automates the parameters of an instrument plugin.
      Instr. MIDI Control = Sends MIDI controllers to an instrument.
      Instr. Macros = Automates the macro controls of an instrument.
      Key Tracker = Controls a parameter with the played notes.
      LFO = Moves a parameter with a repeating shape.
      Meta Mixer = Combines several control signals into one.
      Signal Follower = Controls a parameter with the level of the signal.
      Velocity Tracker = Controls a parameter with the velocity of the notes.
      XY Pad = Controls two parameters with one pad.
      Formula = Controls parameters with a formula written in Lua.
    ]] },
  },
}
