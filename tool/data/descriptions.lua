--[=[
  descriptions.lua

  Short description of known effects, by vendor:

    d("Vendor", [[
      Plugin Name; Other Name = What it does, 120 characters at most.
    ]])

  Names are compared as in data/tag_plugins.lua: without the vendor,
  ignoring case, spaces, punctuation and version numbers. An effect that is
  not here gets the description of its main tag (see data/tag_list.lua).

  Descriptions are indicative; corrections are welcome. Plugin and vendor
  names belong to their respective owners.
]=]

local vendors = {}

local function d(vendor, list)
  vendors[#vendors + 1] = { vendor = vendor, list = list }
end

d("2CAudio", [[
  Breeze; Breeze 2 = Clean algorithmic reverb.
]])

d("Analog Obsession", [[
  FETish = Free 1176-style compressor.
  LALA = Free LA-2A style optical compressor.
  BUSTERse = Free SSL-style bus compressor.
  Rare = Free Pultec-style EQ.
  Kolin = Free vari-mu compressor.
  BritChannel = Free Neve-style channel strip.
]])

d("Antares", [[
  Auto-Tune Pro; Auto-Tune Artist; Auto-Tune Access; Auto-Tune EFX+ = Pitch correction, from natural to hard-tuned effect.
  Harmony Engine = Vocal harmony generator.
]])

d("APU Software", [[
  APU Loudness Meter = Loudness meter (LUFS, true peak, range). Check levels against streaming targets.
]])

d("Arturia", [[
  Comp FET-76; Comp VCA-65; Comp TUBE-STA; Comp DIODE-609 = Vintage compressor emulation (1176, dbx, tube or diode style).
  Pre 1973; Pre TridA; Pre V76 = Vintage console preamp emulation with EQ.
  EQ SITRAL-295 = Vintage German broadcast EQ emulation.
  Delay TAPE-201 = Space Echo style tape delay with spring reverb.
  Delay MEMORY-BRIGADE = Analog bucket-brigade delay emulation.
  Delay ETERNITY = Character delay with tape, BBD and digital modes.
  Rev PLATE-140; Rev SPRING-636 = Vintage plate or spring reverb emulation.
  Rev INTENSITY; Rev LX-24 = Modern or vintage digital reverb.
  Chorus JUN-6; Chorus DIMENSION-D = Juno or Dimension D style chorus.
  Flanger BL-20 = Vintage flanger emulation.
  Phaser BI-TRON = Vintage dual phaser emulation.
  Filter MINI; Filter M12; Filter SEM = Analog synth filter as an effect, with modulation.
  Dist COLDFIRE; Dist OPAMP-21; Dist TUBE-CULTURE = Distortion from tube, op-amp or transistor circuits.
  Efx FRAGMENTS = Granular effect for textures and rhythmic fragments.
  Efx MOTIONS = Rhythmic motion effect with modulation and sequencing.
  Bus FORCE; Bus PEAK = Bus or mastering processor with compression and limiting.
  Tape MELLO-FI = Lo-fi tape effect with wow, flutter and noise.
]])

d("Audio Damage", [[
  Rough Rider = Free aggressive compressor.
  Dubstation = Dub-style delay with filter and drive.
  Eos = Algorithmic reverb with lush modulation.
  Replicant = Beat-synced repeat and glitch effect.
]])

d("Audiority", [[
  Tube Modulator = Tube modulation unit (tremolo, vibrato and related modes) with vintage amp character.
]])

d("AudioThing", [[
  Outer Space = Tape echo emulation in the Space Echo style.
  Fog Convolver = Convolution reverb and creative impulse engine.
]])

d("BABY Audio", [[
  TAIP = Tape saturation emulation. Adds warmth, glue and soft compression.
  Comeback Kid = Character delay with built-in ducking, saturation and wide repeats.
  Crystalline = Modern, clean algorithmic reverb with tempo-synced decay. Polished, controlled tails.
  Spaced Out = Wet effects generator mixing delay grid and reverb. Dreamy, washed-out space.
  Super VHS = Six one-knob lo-fi effects inspired by 80s tape and VHS sound.
  Smooth Operator = Spectral balancer. Smooths harsh or resonant frequencies with one curve.
  Parallel Aggressor = Parallel compression and saturation in one plugin. More punch without losing dynamics.
  IHNY-2 = New York style parallel compressor with tone controls.
  Magic Switch = One-switch 80s chorus. Instant wide, lush sound.
  Magic Dice = Free random delay and reverb generator.
  Transit = Transition builder with many effects driven by one macro.
]])

d("Black Rooster Audio", [[
  VLA-2A; VLA-3A = Optical leveling amplifier emulation.
  Magnetite = Tape saturation and harmonics.
]])

d("Blue Cat Audio", [[
  Blue Cat's Triple EQ = Simple 3-band semi-parametric EQ (low shelf, peak, high shelf) for quick tone shaping.
  Blue Cat's Free Amp = Free guitar amp simulator with a few amp models. Also useful to dirty up synths.
  Blue Cat's Chorus = Clean single-voice chorus. Adds thickness and gentle movement.
  Blue Cat's Flanger = Clean flanger with feedback and stereo options. Jet sweeps and metallic movement.
  Blue Cat's Phaser = Vintage-style phaser with up to 32 stages. Swirling movement for keys, guitars and pads.
  Blue Cat's FreqAnalyst = Real-time spectrum analyzer. See where the energy of a track sits.
  Blue Cat's Gain = Plain gain control, with linked instances and a mid/side version. Level matching.
  Blue Cat's Freeceiver = Free Blue Cat Audio utility. Purpose to confirm.
  Blue Cat's Late Replies = Multi-tap delay with effect slots in the feedback path.
  Blue Cat's Patchwork = Plugin host. Builds chains and parallel routings of other plugins.
  Blue Cat's Destructor = Distortion and amp simulation with dynamic response.
  Blue Cat's Dynamics = Compressor, expander, gate and limiter in one.
  Blue Cat's Liny EQ = Linear phase EQ.
  Blue Cat's Oscilloscope Multi = Oscilloscope that compares several tracks.
  Blue Cat's Protector = Brickwall limiter.
]])

d("Brainworx", [[
  bx_digital V3; bx_digital V2 = Mid/side mastering EQ with dynamic bands.
  bx_masterdesk = One-screen mastering chain.
  bx_console SSL 4000 E; bx_console SSL 4000 G; bx_console N; bx_console Focusrite SC = Console channel strip emulation with EQ, dynamics and channel noise.
  bx_opto = Optical compressor.
  bx_limiter True Peak = True peak limiter with XL saturation.
  bx_cleansweep; bx_cleansweep Pro = High-pass and low-pass filters.
  bx_stereomaker = Mono to stereo maker.
  bx_control V2 = Mid/side monitoring and stereo utility.
  bx_solo = Free stereo width and balance tool.
  bx_saturator V2 = Mid/side saturation.
  bx_subsynth = Subharmonic synthesizer for bass and kicks.
  bx_townhouse Buss Compressor = SSL-style bus compressor.
  bx_refinement = Removes harshness from high frequencies.
  bx_crispytuner = Real-time pitch correction.
]])

d("Cableguys", [[
  Snapback = Drum enhancer that layers samples around each hit to add snap, body or a pre-hit tail.
  FilterShaper XL = Two multimode filters driven by drawable LFOs and envelopes. Rhythmic filter movement.
  HalfTime = Plays audio at half speed in sync. Instant dark, slowed-down atmosphere.
  ShaperBox = Rhythmic shapers for volume, filter, time, drive, pan and width, driven by drawn LFOs.
  PanCake = Free auto-panner with drawable LFO shapes.
  VolumeShaper = Drawable volume shaping. Sidechain-style ducking and gating.
]])

d("Camel Audio", [[
  CamelCrusher = Free distortion and compressor.
]])

d("Celemony", [[
  Melodyne = Note-based pitch and timing editing (works best through ARA).
]])

d("Chowdhury DSP", [[
  CHOW Tape Model; ChowTapeModel = Free physical tape model: saturation, wow, flutter and loss.
  ChowCentaur = Free Klon Centaur overdrive emulation.
  ChowMatrix = Free tree of delay lines with modulation.
]])

d("Cradle", [[
  The God Particle = One-screen mastering chain with saturation, compression and limiting.
]])

d("D16 Group", [[
  Decimort = Vintage sampler bit crusher with anti-aliasing filter.
  Devastor = Multiband distortion with filters.
  Redoptor = Tube-style distortion.
  Toraverb = Algorithmic reverb.
  Sigmund = Multi-line delay with filters and modulation.
  Frontier = Free limiter.
  Syntorus = Chorus and flanger with vintage character.
  Antresol = Analog-style flanger.
  Fazortan = Analog-style phaser.
  Tekturon = Multi-tap delay with per-tap filters, 16 steps.
]])

d("Dada Life", [[
  Sausage Fattener = Two-knob compression and distortion. Thick, loud sounds.
]])

d("de-essr", [[
  de-essr = De-esser. Reduces harsh S and T sounds on vocals.
]])

d("Denis Tihanov", [[
  OrilRiver = Free algorithmic reverb.
]])

d("Denise", [[
  Perfect Room = Simple, clean reverb with ducking.
  Bad Tape = Lo-fi tape degradation.
]])

d("Dreamtonics", [[
  Synthesizer V Studio 2 Core ARA Plugin = ARA companion of the Synthesizer V vocal synth, placed on audio clips. Needs an ARA host.
]])

d("Eventide", [[
  UltraTap = Multi-tap delay with up to 64 taps. Rhythmic echoes, swells and reverb-like clouds.
  Blackhole = Huge, otherworldly reverb. Endless ambient tails and unreal spaces rather than rooms.
  ShimmerVerb; MangledVerb = Effect reverb with pitch shifting or distortion in the tail. Ambient and aggressive spaces.
  H3000 Factory = Harmonizer multi-effect: pitch shifting, delays and modulation. Classic wide detune.
  SP2016 Reverb; 2016 Stereo Room = Eventide SP2016 vintage digital reverb.
  Physion = Splits a sound into transient and tonal parts to process each separately.
  Octavox; Quadravox = Diatonic pitch shifter with several voices for harmonies.
  MicroPitch = Micro pitch shift and delay for widening, from H3000 heritage.
  H910 Harmonizer; H949 Harmonizer = Vintage Eventide harmonizer: pitch shift, doubling and delay.
  Instant Phaser = Eventide Instant Phaser emulation. Deep vintage phasing.
  Instant Flanger = Eventide Instant Flanger emulation. Classic tape-style flanging.
  Omnipressor = Vintage dynamics processor from expansion to negative compression.
  Tverb = Room reverb modeled on the Hansa studio hall.
  Crystals = Reverse pitch-shifted delays and reverb. Shimmering textures.
  Rotary Mod = Rotary speaker and tremolo modulation.
  SplitEQ = EQ that processes transients and tonal parts separately.
  Fission = Structural effects: splits transients from tones for separate processing.
  CrushStation = Distortion with compressor, octave and sag controls.
  TriceraChorus = Tri-chorus effect. Wide, lush chorus.
  Undulator = Tremolo with feedback and rhythmic patterns.
  EQ65; EQ45 = Vintage Eventide filter set or parametric EQ.
  Temperance = Reverb with musical tuning control of the tail.
]])

d("Excite Audio", [[
  LL Comp Module = Compressor module of Lifeline Console, usable on its own.
  LL Pre Module = Preamp module of Lifeline Console, usable on its own.
  LL Mod Module = Modulation module of Lifeline Console, usable on its own.
  LL Wear Module = Wear and degradation module of Lifeline Console, usable on its own.
  Lifeline Console = Console-style chain of preamp, EQ, compressor, modulation and wear modules for character.
  LL EQ Module = EQ module of Lifeline Console, usable on its own.
  Motion Fractal = Rhythmic motion multi-effect that animates a sound with sequenced processing.
]])

d("FabFilter", [[
  Pro-Q = Precise parametric EQ with dynamic bands and spectrum display. The surgical all-rounder.
  Pro-C = Clean, flexible compressor with several styles and clear metering. Works on anything.
  Pro-MB = Multiband compressor and expander. Controls one frequency range without touching the rest.
  Pro-L = Transparent true peak limiter with loudness metering. Final stage of a master.
  Pro-G = Gate and expander. Removes bleed and noise between hits or phrases.
  Pro-DS = Transparent de-esser. Reduces sibilance on vocals or harsh highs on a mix.
  Saturn = Multiband saturation and distortion with modulation. From tape warmth to wild textures.
  Timeless = Stereo tape delay with filters and deep modulation. From clean echoes to wild textures.
  Pro-R = Natural algorithmic reverb with decay EQ. Transparent rooms and halls.
  Volcano = Up to four character filters with deep modulation.
  Simplon = Simple dual multimode filter. Quick high-pass, low-pass or band filtering.
  Micro = Minimal single filter with drive. Light filtering without CPU cost.
]])

d("Glitchmachines", [[
  Fracture = Free glitch buffer effect.
  Hysteresis = Free glitch delay.
]])

d("Goodhertz", [[
  Vulf Compressor = Pumping, lo-fi drum compressor.
  Tupe = Tape and tube saturation.
  Lossy = Low-bitrate codec artifacts as an effect.
  Wow Control = Wow, flutter and pitch wobble.
  Faraday Limiter = Vintage-style limiter with heavy character.
  Midside = Mid/side balance and width.
  Canopener Studio = Headphone crossfeed. Makes headphones sound closer to speakers.
  Trem Control = Tremolo and auto-pan.
  Megaverb = Big, lush reverb.
]])

d("granulr", [[
  granulr = Granular effect. Breaks the input into grains for textures and stutters.
]])

d("IK Multimedia", [[
  AmpliTube; AmpliTube 5 = Guitar and bass amps, cabinets and pedals.
]])

d("Image-Line", [[
  Gross Beat = Time and volume manipulation: stutters, halftime, scratches.
]])

d("iZotope", [[
  Ozone = Complete mastering suite: EQ, dynamics, imager, exciter and maximizer.
  Ozone 9 Equalizer; Ozone 10 Equalizer; Ozone 11 Equalizer; Ozone 12 Equalizer = Ozone mastering EQ module, analog or digital, with mid/side.
  Ozone 9 Dynamic EQ; Ozone 10 Dynamic EQ; Ozone 11 Dynamic EQ; Ozone 12 Dynamic EQ = Ozone dynamic EQ module. Cuts or boosts only when a band crosses a threshold.
  Ozone 9 Dynamics; Ozone 10 Dynamics; Ozone 11 Dynamics; Ozone 12 Dynamics = Ozone multiband compressor and limiter module.
  Ozone 9 Maximizer; Ozone 10 Maximizer; Ozone 11 Maximizer; Ozone 12 Maximizer = Ozone maximizer. Final loudness limiter of a master.
  Ozone 9 Imager; Ozone 10 Imager; Ozone 11 Imager; Ozone 12 Imager = Ozone multiband stereo imager and stereoizer.
  Ozone Imager; Ozone Imager 2 = Free stereo width tool with vectorscope.
  Ozone 9 Exciter; Ozone 10 Exciter; Ozone 11 Exciter; Ozone 12 Exciter = Ozone multiband harmonic exciter: tube, tape and transistor modes.
  Ozone 9 Vintage Limiter; Ozone 10 Vintage Limiter; Ozone 11 Vintage Limiter; Ozone 12 Vintage Limiter = Ozone vintage-style limiter. Warmer, softer peak control.
  Ozone 9 Vintage Compressor; Ozone 10 Vintage Compressor; Ozone 11 Vintage Compressor; Ozone 12 Vintage Compressor = Ozone vintage-style compressor for gentle mastering glue.
  Ozone 9 Vintage EQ; Ozone 10 Vintage EQ; Ozone 11 Vintage EQ; Ozone 12 Vintage EQ = Ozone Pultec-style EQ module.
  Ozone 9 Vintage Tape; Ozone 10 Vintage Tape; Ozone 11 Vintage Tape; Ozone 12 Vintage Tape = Ozone tape machine emulation: saturation and gentle compression.
  Ozone 9 Low End Focus; Ozone 10 Low End Focus; Ozone 11 Low End Focus; Ozone 12 Low End Focus = Ozone tool that tightens or softens the low end.
  Ozone 9 Spectral Shaper; Ozone 10 Spectral Shaper; Ozone 11 Spectral Shaper; Ozone 12 Spectral Shaper = Ozone module that smooths harsh peaks in the spectrum.
  Ozone 9 Stabilizer; Ozone 10 Stabilizer; Ozone 11 Stabilizer; Ozone 12 Stabilizer = Ozone adaptive tonal balance processor.
  Ozone 9 Clarity; Ozone 10 Clarity; Ozone 11 Clarity; Ozone 12 Clarity = Ozone module that brings out detail and openness.
  Ozone 9 Impact; Ozone 10 Impact; Ozone 11 Impact; Ozone 12 Impact = Ozone multiband micro-dynamics module for punch.
  Neutron; Neutron Elements = Mixing channel strip with EQ, compressor, exciter, transient shaper and assistant.
  Neutron 3 Equalizer; Neutron 4 Equalizer; Neutron 5 Equalizer = Neutron mixing EQ module with dynamic bands.
  Neutron 3 Compressor; Neutron 4 Compressor; Neutron 5 Compressor = Neutron mixing compressor module.
  Neutron 3 Transient Shaper; Neutron 4 Transient Shaper; Neutron 5 Transient Shaper = Neutron multiband transient shaper module.
  Neutron 3 Exciter; Neutron 4 Exciter; Neutron 5 Exciter = Neutron multiband saturation module.
  Neutron 3 Gate; Neutron 4 Gate; Neutron 5 Gate = Neutron gate and expander module.
  Neutron 3 Sculptor; Neutron 4 Sculptor; Neutron 5 Sculptor = Neutron adaptive tonal matching module.
  Neutron 3 Unmask; Neutron 4 Unmask; Neutron 5 Unmask = Neutron module that reduces masking between two tracks.
  Neutron 3 Density; Neutron 4 Density; Neutron 5 Density = Neutron density and upward compression module.
  Nectar; Nectar Elements = Vocal channel strip: pitch, EQ, compression, de-ess, saturation and effects.
  RX 9 De-click; RX 10 De-click; RX 11 De-click; RX 12 De-click = Removes clicks and crackle from recordings.
  RX 9 Spectral De-noise; RX 10 Spectral De-noise; RX 11 Spectral De-noise; RX 12 Spectral De-noise = Broadband noise reduction from a learned noise profile.
  RX 9 Voice De-noise; RX 10 Voice De-noise; RX 11 Voice De-noise; RX 12 Voice De-noise = Adaptive noise reduction tuned for dialogue and vocals.
  RX 9 De-hum; RX 10 De-hum; RX 11 De-hum; RX 12 De-hum = Removes electrical hum and its harmonics.
  RX 9 Mouth De-click; RX 10 Mouth De-click; RX 11 Mouth De-click; RX 12 Mouth De-click = Removes mouth clicks and lip noise from vocals.
  RX 9 De-ess; RX 10 De-ess; RX 11 De-ess; RX 12 De-ess = RX de-esser for vocals.
  RX 9 Dialogue Isolate; RX 10 Dialogue Isolate; RX 11 Dialogue Isolate; RX 12 Dialogue Isolate = Separates speech from background noise.
  Trash = Multiband distortion with filters and convolution. From warmth to destruction.
  Vinyl = Free vinyl simulation: crackle, wear, rumble and warp.
  Insight = Metering suite: loudness, spectrum, stereo and spectrogram.
  Tonal Balance Control = Compares the tonal balance of a mix with target curves.
  Neoverb = Reverb with an assistant that suggests settings for the source.
  VocalSynth = Vocal effects: vocoder, talkbox, harmonies and robotic voices.
  Stutter Edit = Tempo-synced stutter and glitch gestures.
  Nimbus = Large algorithmic reverb from Exponential Audio. Lush, detailed tails.
  PhoenixVerb = Clean algorithmic reverb from Exponential Audio for natural spaces.
]])

d("JMG Sound", [[
  Nanopulse = Transient shaper for drums: boosts, softens or replaces the attack to add punch and cut.
]])

d("Kilohearts", [[
  Snap Heap = Modular host for Kilohearts snap-in effects with modulation.
  Multipass = Multiband host for Kilohearts snap-in effects.
  Disperser = Phase dispersion. Smears transients into zaps and laser sounds.
  Faturator = Thick saturation and distortion with a fat character.
  Phase Distortion = Distortion based on phase modulation by the signal itself.
  kHs Chorus = Kilohearts essentials chorus. Simple and light.
  kHs Flanger = Kilohearts essentials flanger. Simple and light.
  kHs Phaser = Kilohearts essentials phaser. Simple and light.
  kHs Delay = Kilohearts essentials delay. Simple and light.
  kHs Reverb = Kilohearts essentials reverb. Simple and light.
  kHs Compressor = Kilohearts essentials compressor. Simple and light.
  kHs Limiter = Kilohearts essentials limiter. Simple and light.
  kHs Gate = Kilohearts essentials gate. Simple and light.
  kHs Filter; kHs Formant Filter; kHs Comb Filter; kHs Ladder Filter = Kilohearts essentials filter. Simple and light.
  kHs Bitcrush; kHs Distortion = Kilohearts essentials distortion or bit crusher. Simple and light.
  kHs Haas; kHs Stereo = Kilohearts essentials stereo widening. Simple and light.
  kHs Trance Gate; kHs Ring Mod; kHs Frequency Shifter = Kilohearts essentials rhythmic or spectral modulation effect.
  kHs Transient Shaper = Kilohearts essentials transient shaper.
]])

d("Klanghelm", [[
  MJUC = Variable-mu tube compressor. Smooth, warm leveling for buses, vocals and bass.
  DC1A = Two-knob character compressor. Quick, musical compression with little setup.
  IVGI = Subtle console-style saturation. Adds density to tracks and buses.
  SDRR = Saturation with several analog-inspired modes.
  VUMT = VU meter for gain staging.
  MJUC jr. = Free vari-mu compressor with two knobs.
  DC8C = Flexible character compressor with many modes.
]])

d("Klevgrand", [[
  Brusfri = Simple noise reduction.
  DAW Cassette = Cassette tape emulation.
]])

d("KORG", [[
  Filter Ark = Multi-filter effect combining several filter models with modulation.
  MS-20FX = The MS-20 filters and patch panel as an effect. Screaming, resonant filtering.
  ARP 2600 FX = The ARP 2600 signal path as an effect: filter, envelope follower, ring mod and reverb.
  MDE-X = KORG multi-effect with a set of classic workstation effect types.
  KAOSS PAD = Touch pad multi-effect: filters, delays, loopers and more, played in real time.
]])

d("Kush Audio", [[
  Clariphonic = Parallel high-frequency EQ for clarity and air.
]])

d("Line 6", [[
  Helix Native = Guitar amps and effects from the Helix processor.
]])

d("LiquidSonics", [[
  Seventh Heaven = Bricasti M7 reverb emulation.
  Cinematic Rooms = Large algorithmic reverb for halls and rooms.
  Lustrous Plates = Plate reverb collection.
]])

d("Lunacy Audio", [[
  BEAM Volt = Distortion module of BEAM, usable on its own.
  BEAM Taps = Multi-tap delay module of BEAM, usable on its own.
  BEAM Time = Delay module of BEAM, usable on its own.
  BEAM Space = Reverb module of BEAM, usable on its own.
  BEAM Haze = Diffuse ambience module of BEAM, usable on its own.
  BEAM Filter = Filter module of BEAM, usable on its own.
  BEAM Grains = Granular module of BEAM, usable on its own.
  BEAM = Modular multi-effect built from delay, reverb, filter, granular and distortion modules.
  BEAM Bismuth = Module of BEAM, usable on its own. Purpose to confirm.
]])

d("Mastering the Mix", [[
  RESO = Finds and tames harsh resonances with dynamic cuts. Use on a harsh or boomy track or bus.
  LEVELS = Mix checks: loudness, peaks, stereo and dynamic range.
  EXPOSE = Checks a finished master for problems.
  REFERENCE = Compares a mix with reference tracks.
  BASSROOM; MIXROOM = EQ with target suggestions for low end or mids and highs.
  LIMITLESS = Multiband limiter with loudness targets.
  ANIMATE = Four modules to add loudness, width and excitement.
]])

d("MeldaProduction", [[
  MVibratoMB = Multiband vibrato. Pitch wobble per frequency band, from subtle drift to seasick.
  MCompressor = Clean compressor with visual curve editing.
  MEqualizer; MAutoEqualizer = Six-band parametric EQ, or automatic EQ matching.
  MLimiter = Free brickwall limiter.
  MAnalyzer; MMultiAnalyzer; MLoudnessAnalyzer; MOscilloscope = Spectrum, loudness or waveform analysis.
  MAutopan = Auto-panner with LFO shapes.
  MFlanger = Free flanger.
  MPhaser = Free phaser.
  MTremolo = Free tremolo.
  MFreqShifter; MRingModulator = Frequency shifter or ring modulator.
  MStereoExpander; MStereoProcessor = Stereo widening and balance tools.
  MWaveShaper = Waveshaping distortion with a drawable curve.
  MTuner = Tuner and pitch display.
  MBitFun = Bit crusher and sample rate reducer.
  MSpectralDynamics = Spectral dynamics processor. Compresses or gates each frequency separately.
  MDrumStrip = Drum processing strip: transients, compression, saturation and more.
  MTurboComp = Extreme multi-algorithm compressor.
]])

d("Michael Willis", [[
  Dragonfly Hall Reverb; Dragonfly Room Reverb; Dragonfly Plate Reverb; Dragonfly Early Reflections = Free algorithmic reverb.
]])

d("Minimal Audio", [[
  Rift = Feedback distortion with filters and modulation.
  Cluster Delay = Multi-tap delay clusters with modulation.
  Fuse Compressor = Compressor with saturation and multiband options.
  Flex Chorus = Flexible chorus with many voices.
  Ripple Phaser = Phaser with modulation and spread.
]])

d("Moog", [[
  MF-109S Saturator = Moog input drive and saturation stage with envelope control. Warm thickening to heavy drive.
]])

d("Native Instruments", [[
  Solid Bus Comp = SSL-style bus compressor. Glue for drum buses and full mixes.
  Supercharger GT = Tube compressor with saturation and character switches. Fast way to add weight.
  Driver = Filter and distortion combo with modulation. Aggressive synth and drum treatment.
  Replika = Simple delay with modern, vintage digital and diffusion modes.
  Raum = Creative reverb with three modes, from tight rooms to frozen ambient washes.
  Solid EQ; Solid Dynamics = SSL-style console EQ or dynamics from the Solid Mix series.
  VC 2A; VC 76; VC 160 = Vintage compressor emulation (LA-2A, 1176 or dbx 160 style).
  Vari Comp = Vari-mu tube compressor. Smooth bus and mastering glue.
  Passive EQ = Passive tube mastering EQ. Wide, smooth curves.
  Enhanced EQ = Pultec-style EQ with extra bands.
  Transient Master = Simple attack and sustain shaper for drums.
  Supercharger = One-knob tube compressor. Fast way to add weight and punch.
  Phasis = Phaser with spread, spin and modulation for modern sweeps.
  Flair = Harmonic flanger that tunes its peaks to a pitch or chord.
  Choral = Chorus from subtle widening to ensemble and flanging.
  Bite = Bit crusher and sample rate reducer.
  Dirt = Two-stage distortion with blend and modulation.
  Freak = Experimental modulation, ring mod and noise effects.
  RC 24; RC 48 = Vintage digital reverb emulation of 80s hardware.
  Replika XT = Advanced delay with five modes, filters and modulation.
  Guitar Rig; Guitar Rig 6 FX; Guitar Rig 7 FX = Amps, cabinets and a large rack of effects. Not only for guitars.
  Molekular = Modular effects with morphing and modulation.
]])

d("Newfangled Audio", [[
  Elevate = Mastering limiter with 26 bands and adaptive EQ.
  Saturate = Spectral clipper and saturator. Loudness with controlled distortion.
  EQuivocate = Graphic EQ with auditory filter bands and EQ matching.
  Punctuate = Multiband transient shaper.
  Recirculate = Delay with a feedback EQ for shifting, evolving echoes.
  Invigorate = Multiband compressor and limiter with intelligent band splitting.
]])

d("Nicky Romero", [[
  Kickstart = Sidechain-style ducking with fixed curves.
]])

d("oeksound", [[
  soothe2 = Dynamic resonance suppressor. Removes harshness and sibilance without static cuts.
  spiff = Adaptive transient processor. Boosts or softens attacks.
  bloom = Adaptive tone shaper. Balances a sound with one control.
]])

d("Output", [[
  Thermal = Multi-stage distortion with modulation and effects. Creative, animated drive.
  Portal = Granular effect that chops and rearranges audio in real time. Turns any source into texture.
  Movement = Rhythm processor that adds sidechained, sequenced motion to any sound.
]])

d("Plugin Alliance", [[
  Shadow Hills Mastering Compressor = Optical and VCA mastering compressor with transformer color.
  Lindell 7X-500 = 1176-style FET compressor.
  Lindell 80 Series = Neve-style console channel.
  Maag EQ4 = EQ with the Air Band for open highs.
  SPL Transient Designer Plus = Classic transient designer: attack and sustain.
  SPL Vitalizer MK2-T = Psychoacoustic enhancer for clarity and width.
  SPL Free Ranger = Passive four-band EQ.
  elysia alpha compressor; elysia mpressor = elysia compressor, from mastering to creative pumping.
  elysia nvelope = Transient shaper with frequency control.
  elysia museq = Musical mastering EQ.
  elysia karacter = Saturation from subtle to heavy, with mid/side.
  ADPTR MetricAB = Reference track comparison and metering.
  ADPTR Streamliner = Bus compressor with tone shaping.
  Black Box Analog Design HG-2 = Tube saturation for buses and masters.
  Millennia NSEQ-2 = Tube or solid-state mastering EQ.
  Purple Audio MC77 = 1176-style compressor.
]])

d("Polyverse", [[
  Manipulator = Vocal manipulation: pitch, formant and harmonic effects.
  Gatekeeper = Drawable volume gate and envelope effect.
  Comet = Lush algorithmic reverb.
  Wider = Free mono-compatible stereo widener.
  Supermodal = Dual morphing filter with modulation.
]])

d("Pulsar Audio", [[
  Pulsar Mu = Vari-mu tube compressor for buses and masters.
  Pulsar 1178 = Stereo FET compressor.
  Pulsar Echorec = Magnetic drum echo emulation.
  Pulsar Smasher = Aggressive drum smasher compressor.
]])

d("Relab", [[
  LX480 = Lexicon 480L reverb emulation.
]])

d("Rob Papen", [[
  RP-Verb 2 = Algorithmic reverb with modulation and reverse.
]])

d("Roland", [[
  JUNO-60 CHORUS = The Juno-60 chorus circuit. Instant wide, lush vintage synth chorus.
]])

d("Slate Digital", [[
  Virtual Mix Rack = Modular channel strip with EQ, compressor and saturation modules.
  Virtual Tape Machines; VTM = Tape machine emulation for tracks and mix bus.
  Virtual Buss Compressors; VBC = Three classic bus compressor emulations.
  Virtual Console Collection; VCC Channel; VCC Mixbuss = Console emulation applied per channel and on the mix bus.
  FG-X = Mastering processor: transient-preserving compressor and limiter.
  Fresh Air = Free high-frequency exciter. Adds air and presence.
  Infinity EQ = Clean parametric EQ with dynamic and mid/side bands.
  AirEQ; Eiosis AirEQ = Musical EQ with an Air band. Fast tonal adjustments.
  e2deesser; Eiosis e2deesser = Precise de-esser that separates sibilance from the rest.
  MetaTune = Pitch correction and hard-tune effect.
]])

d("Softube", [[
  Saturation Knob = One-knob saturation with three response modes. Quick warmth or grit.
  Tube-Tech CL 1B = Optical tube compressor. Smooth vocal and bass leveling.
  Tube-Tech PE 1C; Tube-Tech ME 1B = Passive tube EQ in the Pultec tradition.
  Summit Audio TLA-100A = Tube leveling amplifier. Gentle, warm compression.
  FET Compressor = 1176-style FET compressor with modern extras.
  Weiss DS1-MK3 = Mastering compressor, limiter and de-esser.
  Weiss MM-1 = Weiss mastering maximizer.
  Drawmer S73; Drawmer 1973 = Drawmer multiband compressor for mastering.
  TSAR-1 Reverb; TSAR-1R Reverb = Natural true stereo algorithmic reverb.
  Harmonics = Analog-style saturation with several harmonic flavors.
  Trident A-Range = Trident A-Range console EQ emulation.
  Chandler Limited Zener Limiter = Abbey Road Zener limiter and compressor emulation.
  Chandler Limited Curve Bender = Mastering EQ from the Abbey Road TG tradition.
  Bus Processor = Bus compressor and expander with high-pass sidechain.
  Fix Flanger and Doubler; Fix Phaser = Studio flanger, doubler or phaser effects.
]])

d("sonible", [[
  smart:EQ; smart:EQ 3; smart:EQ 4 = EQ that learns the source and suggests a balanced curve.
  smart:comp; smart:comp 2 = Compressor that suggests settings from the source.
  smart:limit = Limiter with loudness targets and guidance.
  smart:reverb = Reverb that adapts its tail to the source.
  smart:gate = Gate that separates the instrument from bleed.
  smart:deess = Adaptive de-esser.
  pure:comp = One-knob compressor with settings suggested from the source.
  pure:limit = One-knob limiter with loudness guidance.
  pure:verb = One-knob reverb that adapts to the source.
  proximity:EQ+ = Moves a source closer or further away.
]])

d("Sonnox", [[
  Oxford Inflator = Increases perceived loudness and density without limiting.
  Oxford Limiter = Mastering limiter with enhance control.
  Oxford EQ = Console-style EQ with several curve types.
  Oxford Dynamics = Compressor, limiter, expander and gate.
  Oxford SuprEsser = Dynamic EQ de-esser.
  Oxford Reverb = Algorithmic reverb with early reflection control.
  Oxford TransMod; Oxford Envolution = Transient and envelope shaper.
]])

d("Soundtoys", [[
  Decapitator = Analog saturation with five styles, from subtle warmth to heavy destruction.
  Radiator = Tube mixer and EQ emulation. Thick, colored drive for dull tracks.
  Devil-Loc = Extreme crush compressor and distortion. Explosive room drums.
  PhaseMistress = Analog phaser with many styles and rhythmic modulation.
  Tremolator = Rhythmic tremolo and auto-gate with programmable shapes.
  MicroShift = Classic micro pitch shift widener. Instant width for vocals, guitars and synths.
  EchoBoy = Delay with many analog and tape echo styles. The do-everything character delay.
  Little Plate = Plate reverb with a single decay control. Fast classic vocal and snare reverb.
  FilterFreak = Analog-style resonant filter with rhythmic modulation.
  PanMan = Rhythmic auto-panner with many pan shapes.
  Crystallizer = Granular reverse echo with pitch shifting. Shimmering, backwards textures.
  Little AlterBoy = Monophonic voice pitch and formant shifter with drive.
  PrimalTap; Little PrimalTap = Early digital delay emulation. Gritty, lo-fi echoes and freezes.
  Sie-Q = Simple three-band vintage EQ with drive.
  Effect Rack = Chain of Soundtoys effects in one rack.
  SuperPlate = Five classic plate reverbs.
  Little Radiator = One-knob tube preamp saturation.
  Little MicroShift = Simplified micro pitch shift widener.
  Little Deverb = Reduces room sound in a recording.
  AlterBoy = Pitch and formant shifter with drive and robot modes.
]])

d("SSL", [[
  Native Bus Compressor = SSL-style VCA bus compressor. Glues drums or the whole mix with a few dB of reduction.
  Native Channel Strip = SSL console channel: filters, 4-band EQ, compressor and gate. One-stop track processing.
]])

d("Sugar Bytes", [[
  Effectrix; Effectrix 2 = Step sequenced multi-effect for glitches and rhythmic edits.
  Turnado; Turnado 2 = Eight effects morphed with dials for performance.
  WOW2 = Multi-filter with modulation and vowel filters.
  Looperator = Step sequenced slicer and effects.
]])

d("Synchro Arts", [[
  VocAlign Ultra = Aligns the timing and pitch of one vocal to another.
]])

d("TAL Software", [[
  TAL-Chorus-LX = Free Juno-60 style chorus.
  TAL-Reverb-4 = Free plate-like reverb with modulation.
  TAL-Dac; TAL-Bitcrusher = Free bit crusher and sample rate reducer.
  TAL-Vocoder = Free vintage vocoder.
  TAL-Dub-X = Free dub delay.
  TAL-Filter-2 = Free filter with drawable modulation.
]])

d("Tokyo Dawn Labs", [[
  TDR Nova = Parallel dynamic EQ. Tames a frequency only when it gets too loud.
  TDR VOS SlickEQ = Musical 3-band mixing EQ with selectable curves and optional output saturation.
  TDR Kotelnikov = Transparent wideband compressor for buses and mastering. Controls dynamics without color.
  TDR Limiter 6 GE = Modular mastering limiter with compressor, clipper and true peak stages.
  TDR Molotok = Free characterful compressor. Fast, aggressive drum and bus compression.
  TDR Feedback Compressor II = Feedback compressor with vintage-style response.
  TDR Prism = Free spectrum analyzer.
  TDR Kotelnikov GE; TDR Nova GE; TDR VOS SlickEQ GE = Gentleman's Edition of TDR's compressor, dynamic EQ or mixing EQ.
  TDR Arbiter = Bus compressor with clear, transparent glue.
]])

d("Tone Projects", [[
  Kelvin = Saturation with harmonic control.
  Basslane Pro = Makes low frequencies mono.
]])

d("Toneboosters", [[
  TB Equalizer; TB Equalizer 4 = Precise parametric EQ with dynamic bands.
  TB Barricade = Transparent mastering limiter.
  TB Ferox; TB Reelbus = Tape saturation emulation.
  TB Sibilance = Transparent de-esser.
  TB Isone = Headphone monitoring with speaker simulation.
  TB EBULoudness = EBU R128 loudness meter.
  TB BusCompressor = Bus compressor.
]])

d("u-he", [[
  Satin = Detailed tape machine emulation: saturation, delay and flanging.
  Presswerk = Flexible compressor with saturation and parallel options.
  Twangström; Twangstrom = Spring reverb with modeled tanks and drive.
  Colour Copy = Analog bucket-brigade delay emulation with modulation.
  Uhbik-A = Ambience reverb from the Uhbik suite.
  Uhbik-D = Multi-tap delay from the Uhbik suite.
  Uhbik-F = Flanger from the Uhbik suite.
  Uhbik-G = Granular pitch shifter from the Uhbik suite.
  Uhbik-P = Phaser from the Uhbik suite.
  Uhbik-Q = Parametric EQ from the Uhbik suite.
  Uhbik-S = Frequency shifter from the Uhbik suite.
  Uhbik-T = Tremolo and panner from the Uhbik suite.
  Runciter = Free filter with drive and modulation.
]])

d("UJAM", [[
  FIN-NEO = Finisher NEO: dozens of ready-made multi-effect chains on one big knob. Fast inspiration.
]])

d("Unfiltered Audio", [[
  BYOME = Modular effects builder.
  SpecOps = Spectral effects: freeze, blur, smear and more.
  Fault = Pitch and frequency shifter with delay and modulation.
  Silo = Granular spatial effect.
  Sandman Pro = Delay with sleep, freeze and pitch modes.
  Dent = Distortion and sample rate effects with modulation.
  Lo-Fi-AF = Lo-fi processor: tape, vinyl, bit reduction and codecs.
  Triad = Three-band effects host with modulation.
]])

d("Universal Audio", [[
  UADx Pultec HLF-3C EQ = Passive high and low cut filters from the Pultec family. Gentle trimming of lows and highs.
  UADx Pultec MEQ-5 EQ = Passive tube midrange EQ. Broad musical boosts and dips for vocals, guitars and keys.
  UADx 1176 Rev A Compressor; UADx 1176LN Rev E Compressor; UADx 1176AE Compressor = Fast FET compressor (1176). Aggressive, bright control for vocals, drums and bass.
  UADx Empirical Labs Distressor = Versatile character compressor, from subtle leveling to crushed drums, with added harmonics.
  UADx Empirical Labs FATSO Jr; UADx Empirical Labs FATSO Sr = Tape-style saturation, transformer warmth and compression. Fattens drums and buses.
  UADx 610-B Preamp and EQ = Tube preamp with simple EQ. Adds vintage warmth and gentle drive to any source.
  UADx Galaxy Tape Echo = Space Echo style tape delay with spring reverb. Dub echoes and vintage ambience.
  UADx Cooper Time Cube Delay = Very short mechanical delay. Thickens and doubles sources without obvious echoes.
  UADx Hemisphere Mic Collection = Microphone modeling for recordings made with a compatible modeling microphone.
]])

d("UVI", [[
  Tape Chorus = Tape-based chorus with wow and flutter. Wide, slightly unstable vintage thickening.
  Tape Flanger = Tape machine flanging. Smooth through-zero style sweeps with tape character.
  Tape Delay = Tape echo with wow, flutter and saturation. Warm, degrading repeats.
  Tape Color = Tape machine coloration: saturation, wow, flutter and hiss. Warms and softens a source.
]])

d("Valhalla DSP", [[
  ValhallaSpaceModulator = Flanging and doubling effects in many flavors, from subtle to deep space.
  ValhallaDelay = Delay with tape, BBD, digital and pitch modes plus diffusion.
  ValhallaFreqEcho = Frequency shifter with analog echo. Dubby, spiraling, detuned repeats.
  ValhallaVintageVerb = Vintage digital reverb algorithms. Lush halls, plates and rooms with 70s and 80s color.
  ValhallaRoom = Clean algorithmic room reverb. Natural rooms and halls that sit in a mix.
  ValhallaPlate = Plate reverb. Dense, bright tails for vocals and snares.
  ValhallaSupermassive = Massive delay and reverb hybrid. Swelling, endless ambient spaces.
  ValhallaShimmer = Pitch-shifted feedback reverb. Huge, shimmering ambient tails.
  ValhallaUberMod = Multi-tap delay and modulation for chorus, ensemble and wild textures.
]])

d("Variety of Sound", [[
  ThrillseekerXTC; ThrillseekerLA = Free enhancer or compressor with analog character.
  FerricTDS = Free tape dynamics simulator.
  NastyVCS = Free channel strip with EQ and compressor.
]])

d("vladg", [[
  Molot = Free character compressor.
  Limiter No6 = Free mastering limiter with compressor and clipper stages.
]])

d("Voxengo", [[
  SPAN = Flexible real-time spectrum analyzer with level and correlation metering.
  Elephant = Mastering limiter with several modes.
  Marvel GEQ; Overtone GEQ = Linear phase graphic EQ, or graphic EQ with harmonics.
  MSED = Free mid/side encoder and decoder.
  Correlometer = Free multiband stereo correlation meter.
  Tube Amp = Free tube saturation.
  OldSkoolVerb = Free simple algorithmic reverb.
  Soniformer = Spectral dynamics processor with 32 bands.
]])

d("W.A.Production", [[
  PsychoPan = Auto-panner with psychoacoustic placement. Moves a sound around the stereo field.
]])

d("Waves", [[
  CLA-2A = Optical tube leveler (LA-2A style). Slow, smooth control for vocals and bass.
  CLA-76 = FET compressor (1176 style). Fast, aggressive control for drums and vocals.
  SSLComp = SSL G-Master bus compressor. Classic mix bus glue.
  L2 = Classic brickwall peak limiter and maximizer. Quick loudness on a master or bus.
  Aphex Vintage Exciter = Aural exciter. Adds upper harmonics for presence and air on dull vocals or mixes.
  H-Delay = Hybrid delay with analog character, filters and modulation.
  Abbey Road TG Mastering; Abbey Road TG Mastering Live = EMI TG12410 mastering console chain: EQ, compressor and limiter, filters and stereo spread.
  Abbey Road TG Meter Bridge = Metering companion of TG Mastering: vintage-style level and phase meters.
  C1 comp = Basic compressor, gate and expander with sidechain EQ. A plain workhorse.
  C4 = 4-band multiband compressor. Controls lows, mids and highs separately.
  C6 = 6-band multiband compressor with floating bands. Tames resonances dynamically.
  RComp = Renaissance Compressor. Smooth, musical all-round compression.
  RVox = Renaissance Vox. One-fader vocal compressor, gate and limiter.
  RBass = Renaissance Bass. Adds low harmonics so bass is heard on small speakers.
  REQ = Renaissance Equalizer. Smooth parametric EQ with vintage-style curves.
  RVerb = Renaissance Reverb. Classic algorithmic rooms, halls and plates.
  RChannel = Renaissance Channel: EQ, compressor, gate and limiter in one strip.
  RDeEsser = Renaissance DeEsser. Reduces sibilance on vocals.
  DeEsser = Simple split-band de-esser for vocals.
  Sibilance = Transparent de-esser that targets sibilant sounds only.
  L1; L1 limiter; L1+ Ultramaximizer = Classic peak limiter and maximizer. Loudness for buses and masters.
  L3 Multimaximizer; L3-16; L3-LL Multimaximizer = Multiband peak limiter. Loud masters with less pumping than a wideband limiter.
  WLM Plus; WLM Plus Loudness Meter; WLM Loudness Meter = Loudness meter (LUFS, true peak, range) for broadcast and streaming targets.
  PAZ Analyzer = Spectrum, stereo position and peak meters in one analyzer.
  SSLEQ; SSL E-Channel = SSL 4000 E console EQ and filters. Punchy, forward tone shaping.
  SSLChannel; SSL G-Channel = SSL 4000 G channel: EQ, filters, compressor and gate.
  API 2500 = API bus compressor with tone and knee options. Punchy drum and mix bus glue.
  API 550A; API 550B; API 560 = API console EQ. Bold, musical boosts for drums, guitars and vocals.
  PuigTec EQP1A; PuigTec MEQ5 = Pultec-style passive tube EQ. Broad, smooth boosts for warmth and air.
  PuigChild 660; PuigChild 670 = Fairchild-style vari-mu tube compressor. Gentle, thick leveling.
  CLA-3A = LA-3A style optical compressor. Smooth control for vocals, bass and guitars.
  CLA Vocals; CLA Drums; CLA Bass; CLA Guitars; CLA Effects = Signature one-fader chains by Chris Lord-Alge for a specific source.
  CLA MixHub = Console-style channel strip modeled on a large-format desk.
  CLA Epic = Combined delays and reverbs with modulation, in the style of CLA's effects.
  H-Comp = Hybrid compressor with analog character and tempo-synced release.
  H-Reverb = Hybrid FIR reverb with detailed control and modulation.
  H-EQ = Hybrid EQ with several analog band types and an analyzer.
  Vitamin; Vitamin Sonic Enhancer = Multiband enhancer for punch, presence and stereo width.
  Doubler2; Doubler4 = Double tracking simulation with detuned, delayed voices.
  MetaFlanger = Vintage-style tape flanger with chorus options.
  MondoMod = Combined AM, FM and auto-pan modulation. Rotary and wobble effects.
  Enigma = Phaser, flanger and filter loop with feedback. Odd, animated textures.
  SuperTap = Multi-tap delay with up to six taps and modulation.
  TrueVerb = Room reverb with separate early reflections and tail.
  IR1; IR-1; IR-L = Convolution reverb with real spaces and hardware impulses.
  Abbey Road Chambers; Abbey Road Reverb Plates = Abbey Road echo chambers and EMT plates. Vintage studio reverbs.
  J37; J37 Tape = Abbey Road J37 tape machine. Tape saturation, wow and flutter.
  Kramer Master Tape; Kramer Tape = Vintage tape machine with saturation, flutter and slapback delay.
  Kramer PIE Compressor; Kramer PIE = Vintage broadcast compressor. Smooth, colored leveling.
  Kramer HLS Channel; Kramer HLS = Neve-style channel preamp and EQ. Warm, thick tone.
  Scheps Omni Channel; Scheps Omni Channel 2 = Modular channel strip: preamp, EQ, compressor, de-esser and gate.
  Scheps 73 = Neve 1073 style EQ and preamp. Warm, musical tone.
  Vocal Rider; Bass Rider = Automatic gain rider. Keeps vocals or bass at a steady level without compression.
  Smack Attack = Transient shaper with drawable attack and sustain shapes.
  Trans-X = Multiband transient processor for drums.
  Torque = Drum tuner. Changes the pitch of drum hits without changing their timing.
  Waves Tune; Waves Tune Real-Time = Vocal pitch correction, graphic or real-time.
  Kaleidoscopes = Resonant filters, modulation and delays for psychedelic textures.
  Clarity Vx; Clarity Vx Pro = Neural noise reduction for voice. Removes background noise from vocals.
  NS1; NS1 Noise Suppressor = One-fader noise suppressor for dialogue and vocals.
  X-Noise; Z-Noise = Broadband noise reduction from a learned noise profile.
  S1 Imager; S1 Shuffler; S1 MS Matrix = Stereo width and balance control, with mid/side tools.
  PS22 Spreader; PS22 StereoMaker = Creates a stereo image from mono sources.
  Center = Separates and rebalances center and sides of a stereo mix.
  Brauer Motion = Dual auto-panner with circular and rhythmic motion paths.
  dbx 160 = dbx 160 VCA compressor. Hard, punchy control for drums and bass.
  MV2 = Low and high level compression on two faders. Raises quiet details.
  Greg Wells MixCentric; Greg Wells ToneCentric; Greg Wells VoiceCentric = One-knob signature processors by Greg Wells for mix bus, tone or vocals.
  Magma Springs = Spring reverb collection with vintage tanks.
  Manny Marroquin Reverb; Manny Marroquin Delay = Signature reverb or delay with built-in filters, distortion and doubler.
  Manny Marroquin Distortion = Signature distortion with several flavors and filters.
  Manny Marroquin EQ = Signature six-band EQ with vintage-style bands.
  F6; F6-RTA = Six-band dynamic EQ with real-time analyzer.
  Q10 = Ten-band paragraphic EQ. Precise cuts and boosts.
  LinEQ = Linear phase EQ for mastering and transparent correction.
  MaxxBass = Psychoacoustic bass enhancer. Adds harmonics so low bass carries on small speakers.
  Lofi Space = Lo-fi reverb and delay with degradation and modulation.
  Abbey Road Saturator = Saturation modeled on Abbey Road's EMI TG12321 and other gear.
  Abbey Road Vinyl = Vinyl cutting and playback simulation with noise and crackle.
  Abbey Road RS124 = Abbey Road's modified Altec compressor. Smooth vintage leveling.
  EMI TG12345 = EMI TG12345 console channel from Abbey Road.
  Renaissance Axx = Simple compressor tuned for guitars.
]])

d("Wavesfactory", [[
  Trackspacer; Trackspacer 2.5 = Sidechain EQ. Carves space for one track in another.
  Spectre = Enhancer EQ that adds harmonics per band.
  Cassette = Cassette tape emulation.
]])

d("Xfer Records", [[
  OTT = Aggressive multiband upward and downward compression. Bright, dense, in-your-face sound.
  LFOTool = Drawable LFO for volume, filter and pan. Sidechain-style ducking without a compressor.
  DimensionExpander = Free Dimension D style chorus. Instant stereo width.
]])

d("XLN Audio", [[
  RC-20 Retro Color = Six modules: noise, wobble, distortion, bit reduction, reverb and tape dropouts. Instant age.
  DS-10 Drum Shaper = Drum shaper: transient, tone and compression on a few knobs.
]])

d("Youlean", [[
  Youlean Loudness Meter = Loudness meter with history graph (LUFS, true peak, dynamic range).
]])

return vendors
