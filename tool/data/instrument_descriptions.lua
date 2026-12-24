--[=[
  instrument_descriptions.lua

  Short description of known instruments, in the format of
  data/descriptions.lua. An instrument that is not here gets the description
  of its main tag (see data/instrument_tags.lua).

  Written from general knowledge of the products: corrections are welcome.
  Plugin and vendor names belong to their respective owners.
]=]

local vendors = {}

local function d(vendor, list)
  vendors[#vendors + 1] = { vendor = vendor, list = list }
end

d("Arturia", [[
  Pigments = Synth that combines wavetable, analog, sample and harmonic engines with visual modulation.
  Mini V = Model of the Minimoog. Fat basses and leads.
  CS-80 V = Model of the Yamaha CS-80. Expressive, lush pads and brass.
  Jup-8 V = Model of the Roland Jupiter-8. Wide polyphonic pads and stabs.
  DX7 V = Model of the Yamaha DX7. Bright FM keys, bells and basses.
  Analog Lab; Analog Lab V; Analog Lab Pro = Preset browser for the sounds of the Arturia keyboards and synths.
]])

d("AAS", [[
  Chromaphone = Physical modeling of struck resonators. Mallets, bells, drums and plucked tones.
  Lounge Lizard EP = Physical model of electric pianos such as the Rhodes and the Wurlitzer.
  Ultra Analog VA = Virtual analog synth for classic basses, leads and pads.
]])

d("D16 Group", [[
  Drumazon = Emulation of the Roland TR-909 drum machine, with its sequencer.
  Nepheton = Emulation of the Roland TR-808 drum machine, with its sequencer.
  Phoscyon = Emulation of the Roland TB-303 bass line, with distortion.
  LuSH-101 = Multi-layer synth based on the Roland SH-101.
]])

d("Digital Suburban", [[
  Dexed = Free FM synth modeled on the Yamaha DX7. Loads and edits its sound banks.
]])

d("Dreamtonics", [[
  Synthesizer V Studio; Synthesizer V Studio Pro; Synthesizer V Studio 2 Pro; Synthesizer V Studio 2 Core; Synthesizer V Studio 2 Core ARA = Singing voice synthesizer. Sings lyrics written on a piano roll.
]])

d("FabFilter", [[
  Twin = Analog style synth with several oscillators, quality filters and drag and drop modulation.
  One = Simple single oscillator synth with a characterful filter.
]])

d("GForce", [[
  Halogen FM = FM synth designed to be simple to program.
  Oddity = Emulation of the ARP Odyssey. Sharp leads, basses and effects.
  M-Tron; M-Tron Pro; M-Tron Pro IV = Mellotron style tape keyboard. Vintage strings, choirs and flutes.
]])

d("Ichiro Toda", [[
  Synth1 = Free virtual analog synth inspired by the Clavia Nord Lead 2. Light and versatile.
]])

d("Image-Line", [[
  Harmor = Additive synth with resynthesis of samples and images.
  Sytrus = FM and subtractive synth with a modulation matrix.
]])

d("KORG", [[
  M1; M1 Le = Software version of the Korg M1 workstation. Famous house piano, organ and layered pads.
  TRITON; TRITON Extreme = Software version of the Korg Triton workstation. Late 1990s and 2000s pop sounds.
  WAVESTATION = Vector and wave sequencing synth. Evolving, rhythmic pads.
  MS-20 = Emulation of the Korg MS-20, with its patch panel and aggressive filters.
  Polysix = Emulation of the Korg Polysix. Warm pads with built-in chorus and ensemble.
  MonoPoly; Mono/Poly = Emulation of the Korg Mono/Poly. Four oscillators for thick basses and leads.
  miniKORG 700S; miniKORG = Emulation of the Korg miniKORG 700S, an early 1970s monophonic synth.
  ARP ODYSSEY; ARP_ODYSSEY = Emulation of the ARP Odyssey. Sharp leads, basses and sound effects.
  ARP 2600 = Emulation of the semi-modular ARP 2600. Basses, leads and experimental sounds.
  Prophecy = Software version of the Korg Prophecy. Expressive solo synth with several synthesis models.
  PS-3300; KORG PS-3300 = Emulation of the Korg PS-3300, a fully polyphonic synth with three layers and resonators.
  microKORG = Software version of the Korg microKORG. Compact virtual analog synth with many presets.
  Legacy Cell = Combines the MS-20 and the Polysix with effects, for layered and split sounds.
  EP-1 = Electric piano instrument, with stage and reed piano models.
  SGX-2 = Acoustic piano instrument taken from the Korg Kronos.
  VOX Super Continental = Emulation of the Vox Super Continental combo organ of the 1960s.
]])

d("Lennar Digital", [[
  Sylenth1 = Virtual analog synth with a clean, warm sound. Dance leads, plucks and basses.
]])

d("Matt Tytel", [[
  Vital = Wavetable synth with visual modulation and spectral warping of the oscillators.
  Helm = Free subtractive synth with visible modulation.
]])

d("Modartt", [[
  Pianoteq; Pianoteq STAGE; Pianoteq PRO = Physically modeled pianos and other keyboards, without samples. Small and playable.
  Organteq = Physically modeled pipe organ.
]])

d("Native Instruments", [[
  Absynth = Semi-modular synth for evolving pads, textures and experimental sounds.
  Kontakt; Kontakt Player = Sampler that hosts a very large choice of instrument libraries.
  Battery = Drum sampler with cells, built for kits and one-shots.
  Massive; Massive X = Wavetable synth known for heavy basses and leads.
  FM8 = FM synth with a clear matrix. Bells, keys, basses and metallic tones.
  Reaktor; Reaktor Player = Modular environment that runs and builds synths, samplers and effects.
  Monark = Emulation of the Minimoog. Deep basses and leads.
  Maschine = Groove production environment: sampler, sequencer and plugin host.
  Komplete Kontrol = Browser and host for instruments and their presets.
]])

d("Plogue", [[
  sforzando = Free player for SFZ sample instruments.
  chipsounds = Sounds of vintage game consoles and home computers.
]])

d("reFX", [[
  Nexus = Preset based player of layered sounds, for dance and pop production.
]])

d("Reveal Sound", [[
  Spire = Polyphonic synth with morphing oscillators. Bright leads, plucks and pads.
]])

d("Sonic Charge", [[
  MicroTonic = Drum synth and pattern sequencer for electronic percussion.
  Synplant = Synth where sounds grow from seeds instead of being programmed.
]])

d("Spectrasonics", [[
  Omnisphere = Large synth with a deep library. Pads, textures and hybrid sounds.
  Keyscape = Library of rare and classic keyboards.
  Trilian = Acoustic, electric and synth basses.
  Stylus RMX = Groove and drum loop player with real time variation.
]])

d("Surge Synth Team", [[
  Surge; Surge XT = Free hybrid synth with many oscillator types, filters and effects.
]])

d("Synapse Audio", [[
  Dune = Polyphonic synth with stacked voices. Wide pads, leads and basses.
  The Legend = Emulation of the Minimoog. Deep basses and leads.
]])

d("TAL", [[
  TAL-U-NO-LX = Emulation of the Roland Juno-60, with its chorus. Warm pads and basses.
  TAL-J-8 = Emulation of the Roland Jupiter-8.
  TAL-BassLine-101 = Emulation of the Roland SH-101. Basses, leads and sequences.
  TAL-NoiseMaker = Free virtual analog synth with built-in effects.
  TAL-Sampler = Sampler with models of vintage converters.
]])

d("Toontrack", [[
  EZdrummer = Acoustic drum kits with a library of MIDI grooves. Quick to use.
  Superior Drummer = Detailed acoustic drum production, with full control of microphones and mixing.
]])

d("u-he", [[
  Diva = Analog modeled synth that mixes modules of several classics. Rich, detailed sound.
  Repro; Repro-1; Repro-5 = Detailed emulations of the Sequential Pro-One and Prophet-5.
  Hive = Fast, light synth for modern leads, basses and pads.
  Zebra; Zebra2; ZebraHZ; Zebra3 = Modular style synth with flexible oscillators. Popular for film sounds.
  Zebralette = Single oscillator taken from Zebra. Free and simple.
  TyrellN6; Tyrell N6; TyrellN6(x64) = Free compact virtual analog synth inspired by the Roland Juno-60.
  Podolsky = Free simple virtual analog synth with an arpeggiator and sequencer.
  Bazille = Modular synth based on phase distortion, FM and fractal resonance.
]])

d("UJAM", [[
  USYNTH = Easy synth driven by a few macro controls and ready-made sounds.
  VG-CINEDREAM = Virtual guitarist for dreamy, atmospheric and cinematic guitar parts.
]])

d("XLN Audio", [[
  Addictive Drums = Acoustic drum kits with mixing, effects and MIDI grooves.
  Addictive Keys = Sampled pianos and electric pianos with several microphones.
  XO = Drum sampler that sorts your samples by similarity on a map, with a sequencer.
]])

d("Xfer", [[
  Serum = Wavetable synth with visual editing. Modern basses, leads and effects.
  Nerve = Drum machine with sample playback, slicing and step sequencing.
]])

return vendors
