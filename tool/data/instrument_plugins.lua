--[=[
  instrument_plugins.lua

  One default tag for each known instrument plugin, by vendor, in the
  format of data/tag_plugins.lua:

    v("Vendor", [[
      tag: Plugin Name; Other Plugin
    ]])

  Tags come from data/instrument_tags.lua. Names are written without the
  vendor; case, spaces, punctuation and version numbers are ignored. The
  tags were written from general knowledge of the products, not checked
  against vendor lists: corrections are welcome. v(vendor, list, true) is
  for very common names: they only match with the right vendor.

  Plugin and vendor names belong to their respective owners.
]=]

local vendors = {}

local function v(vendor, list, strict)
  vendors[#vendors + 1] = { vendor = vendor, list = list, strict = strict == true }
end

v("2getheraudio", [[
  synth: Synister
]])

v("AAS", [[
  physical modeling: Chromaphone; Tassman; String Studio VS
  analog synth: Ultra Analog VA
  electric piano: Lounge Lizard EP
  acoustic guitar: Strum GS; Strum Acoustic; Strum Electric
  sample player: AAS Player
]])

v("Air Music Technology", [[
  hybrid synth: Hybrid
  analog synth: Vacuum Pro
  additive synth: Loom
  piano: Mini Grand
  electric piano: Velvet
  organ: DB-33
  drum machine: Boom
  sampler: Structure
  rompler: Xpand!2
]])

v("Applied Acoustics Systems", [[
  physical modeling: Chromaphone; Tassman; String Studio
  analog synth: Ultra Analog
  electric piano: Lounge Lizard
  acoustic guitar: Strum
]])

v("Arturia", [[
  analog synth: Mini V; Mini V3; Mini V4; Modular V; CS-80 V; ARP 2600 V; Jup-8 V; Prophet V; Prophet-5 V; Matrix-12 V; SEM V; Buchla Easel V; Synthi V; OP-Xa V; Jun-6 V; Korg MS-20 V; MiniBrute V; MiniFreak V
  acid bass: Acid V
  fm synth: DX7 V; Synclavier V
  vector synth: Prophet-VS V
  digital synth: CZ V; SQ80 V
  hybrid synth: Pigments
  sampler: Pure LoFi
  string machine: Solina V
  sampler: Emulator II V; CMI V
  electric piano: Stage-73 V; Wurli V
  piano: Piano V
  organ: B-3 V; Farfisa V; Vox Continental V
  clavinet: Clavinet V
  tape keyboard: Mellotron V
  drum machine: Spark
  rompler: Analog Lab; Analog Lab V; Analog Lab Pro
  strings: Augmented Strings
  brass: Augmented Brass
  woodwinds: Augmented Woodwinds
  piano: Augmented Grand Piano
  choir: Augmented Voices
]])

v("Ample Sound", [[
  acoustic guitar: AGM; AGT; AGML; Ample Guitar M; Ample Guitar T; Ample Guitar L; Ample Guitar M Lite
  electric guitar: AGF; AGG; AGP; AGSC; AME; Ample Guitar F; Ample Guitar G; Ample Guitar LP; Ample Metal Eclipse
  bass guitar: ABP; ABJ; ABY; ABU; ABR; Ample Bass P; Ample Bass J; Ample Bass Y; Ample Bass P Lite; Ample Bass Upright
  world instruments: Ample China Pipa; Ample China Erhu; Ample Ethno Ukulele; Ample Ethno Banjo
]])

v("Audio Damage", [[
  granular synth: Quanta
  hybrid synth: Continua
  additive synth: Phosphor
  drum machine: Axon; Tattoo
]])

v("Audiothing", [[
  percussion: Hand Clapper
]], true)

v("Baby Audio", [[
  analog synth: BA-1
  physical modeling: Atoms
  drum synth: Tekno
]], true)

v("Best Service", [[
  sample player: Engine; Engine 2
  sampler: Yellow Tools Independence
]])

v("Big Tick", [[
  analog synth: Rainbow
  string machine: Cheeze Machine
]], true)

v("Bitheadz", [[
  sampler: Unity DS-1
]], true)

v("Camel Audio", [[
  hybrid synth: Alchemy; Alchemy Player
  additive synth: Cameleon 5000
]])

v("Cherry Audio", [[
  modular synth: Voltage Modular; Voltage Modular Nucleus; Voltage Modular Ignite
  semi-modular synth: CA2600; PS-20; Atomika
  analog synth: DCO-106; Memorymode; Mercury-4; Mercury-6; Eight Voice; Polymode; Miniverse; Lowdown; Surrealistic MG-1 Plus; Surrealistic MG-1; Elka-X; GX-80; Octave Cat; Crumar Spirit; P-10; Synthesizer Expander Module; Pro Soloist; Yellowjacket; Chroma
  vintage synth: Quadra; Novachord + Solovox
  hybrid synth: Dreamsynth DS-1
  electric piano: Wurlybird 140B
  organ: Blue3
  additive synth: Sines; Harmonia
]], true)

v("Chipsounds", [[
  chiptune: Chipsounds
]])

v("D16 Group", [[
  drum machine: Drumazon; Drumazon 2; Nepheton; Nepheton 2; Nithonat; Nithonat 2
  acid bass: Phoscyon; Phoscyon 2
  analog synth: LuSH-101; LuSH-2
  drum sampler: PunchBox
]])

v("Dawesome", [[
  granular synth: Novum
  spectral synth: Myth
  hybrid synth: Abyss; Kult; Zyklop
]], true)

v("Digital Suburban", [[
  fm synth: Dexed
]])

v("discoDSP", [[
  analog synth: Discovery; Discovery Pro; OB-Xd; Corona
  additive synth: Vertigo
  sampler: Bliss
]], true)

v("EastWest", [[
  sample player: Play; Opus
]], true)

v("Excite Audio", [[
  bass synth: Bloom Bass Impulse
  choir: Bloom Vocal Aether; Bloom Vocal Edit
  drum sampler: Bloom Drum Breaks
]])

v("FabFilter", [[
  analog synth: Twin; Twin 2; Twin 3; One
]], true)

v("Full Bucket Music", [[
  modular synth: ModulAir
  analog synth: Mono/Fury; FB-3100; FB-3200; FB-3300; Fury-68; Deputy Mark II; Tricent mk III; The Oxygene; Bucket ONE; Kern
  drum machine: Bucket Pops
  organ: Stage Organ
]], true)

v("FXpansion", [[
  drum sampler: Geist; Geist2; Guru
  acoustic drums: BFD; BFD2; BFD3; BFD Player; BFD Eco
  analog synth: Strobe; Strobe2; Cypher; Cypher2; Amber
  drum synth: Tremor
]])

v("Garritan", [[
  sample player: ARIA Player
  piano: CFX; Abbey Road Studios CFX Concert Grand
  orchestra: Personal Orchestra
]])

v("GForce", [[
  analog synth: Oddity; Minimonsta; impOSCar; Oberheim OB-E; Oberheim SEM; Oberheim TVS Pro; Oberheim OB-X; Axxess
  bass synth: Bass Station
  fm synth: Halogen FM
  drum machine: Oberheim DMX
  string machine: Virtual String Machine; VSM
  tape keyboard: M-Tron; M-Tron Pro; M-Tron MkII; M-Tron Pro IV
]])

v("IK Multimedia", [[
  rompler: SampleTank; Syntronik; Sonik Synth
  bass guitar: MODO BASS
  acoustic drums: MODO DRUM
  piano: Pianoverse
  organ: Hammond B-3X
  orchestra: Miroslav Philharmonik
]])

v("Image-Line", [[
  additive synth: Harmor; Harmless; Morphine; Ogun
  fm synth: Sytrus; Toxic Biohazard
  analog synth: Sawer; PoiZone
  physical modeling: Sakura
  drum synth: Drumaxx; Drumpad
  sampler: DirectWave
  slicer: Slicex
  rompler: FLEX
  groovebox: Groove Machine
]])

v("Imaginando", [[
  analog synth: DRC
  granular synth: FRMS
  drum machine: BAM
]], true)

v("Initial Audio", [[
  rompler: Heat Up; Heat Up 3; Sektor; Dynasty
  bass synth: 808 Studio; 808 Studio 2
]])

v("Izotope", [[
  drum machine: BreakTweaker
  spectral synth: Iris
]])

v("Kiloheartz", [[
  modular synth: Phase Plant
  wavetable synth: kHs ONE
]])

v("Klevgrand", [[
  electric piano: Tines
  percussion: Skaka
  drum synth: Slammer
  mallets: Speldosa
]], true)

v("KORG", [[
  analog synth: MS-20; Polysix; MonoPoly; Mono/Poly; miniKORG 700S; miniKORG; ARP ODYSSEY; ARP_ODYSSEY; ARP 2600; PS-3300; KORG PS-3300; microKORG; Legacy Cell
  physical modeling: Prophecy
  vector synth: WAVESTATION
  rompler: M1; M1 Le; TRITON; TRITON Extreme
  piano: SGX-2
  electric piano: EP-1
  organ: VOX Super Continental
  drum machine: ELECTRIBE-R
]], true)

v("Kv331 Audio", [[
  wavetable synth: SynthMaster; SynthMaster 2; SynthMaster 3; SynthMaster One; SynthMaster Player
]])

v("Lennar Digital", [[
  analog synth: Sylenth1
]])

v("LinPlug", [[
  analog synth: Albino; CronoX; Alpha
  additive synth: Spectral
  fm synth: Octopus
  organ: Organ
  drum synth: RM V; RMV; Daalder
  woodwinds: Saxlab
]])

v("Loomer", [[
  semi-modular synth: Aspect
  string machine: String
]], true)

v("Madrona Labs", [[
  semi-modular synth: Aalto
  physical modeling: Kaivo
  additive synth: Sumu
]])

v("Matt Tytel", [[
  wavetable synth: Vital; Vitalium
  analog synth: Helm
]], true)

v("MOTU", [[
  sampler: MachFive; MachFive 3
  analog synth: MX4
  drum machine: BPM
  sample player: Ethno Instrument; Symphonic Instrument; Electric Keys
]], true)

v("MeldaProduction", [[
  hybrid synth: MPowerSynth; MSoundFactory; MSoundFactoryPlayer; MSoundFactoryLE
  drum machine: MDrummer; MDrummerSmall; MDrummerLarge
]])

v("Modartt", [[
  piano: Pianoteq; Pianoteq 7; Pianoteq 8; Pianoteq STAGE; Pianoteq PRO
  organ: Organteq; Organteq 2
]])

v("Moog", [[
  bass synth: Mariana
  analog synth: Model D; Minimoog Model D
]], true)

v("Native Instruments", [[
  sampler: Kontakt; Kontakt Player
  drum sampler: Battery
  groovebox: Maschine
  wavetable synth: Massive; Massive X; Massive X Player
  fm synth: FM7; FM8
  semi-modular synth: Absynth
  modular synth: Reaktor; Reaktor Player
  analog synth: Pro-52; Pro-53; Monark; Super 8
  bass synth: TRK-01
  organ: B4; B4 II
  electric piano: Elektrik Piano
  piano: Akoustik Piano
  drum synth: Polyplex
  sample player: Komplete Kontrol; Bandstand; Kore Player
]])

v("Novation", [[
  analog synth: V-Station
  bass synth: Bass Station; BassStation
]], true)

v("Orchestral Tools", [[
  orchestra: SINE Player; SINE
]], true)

v("Output", [[
  loop player: Arcade
]], true)

v("Plogue", [[
  sample player: sforzando
  singing voice: Alter/Ego
  chiptune: chipsounds; chipsynth MD; chipsynth SFC; chipsynth C64; chipsynth PortaFM
  fm synth: chipsynth OPS7
  modular synth: Bidule
]])

v("Plugin Alliance", [[
  analog synth: bx_oberhausen; Knifonium
  hybrid synth: LION; Unfiltered Audio LION
]])

v("PreSonus", [[
  drum sampler: Impact
  sampler: Sample One
  analog synth: Mai Tai; Mojito
]], true)

v("Propellerhead", [[
  workstation: Reason Rack Plugin; Reason Rack
]])

v("Reason Studios", [[
  workstation: Reason Rack Plugin; Reason Rack
]])

v("Reveal Sound", [[
  analog synth: Spire
]], true)

v("Rob Papen", [[
  analog synth: Predator; Go2; BIT
  hybrid synth: Blue; Blue II; Blue-III
  bass synth: SubBoomBass
  drum synth: Punch
  kick designer: Punch-BD; RAW Kick
  electric guitar: RG
  digital synth: Raw; Quad
  vector synth: Vecto
]], true)

v("Roland", [[
  analog synth: JUPITER-8; JUNO-106; JUNO-60; SH-101; SH-2; PROMARS; SYSTEM-100; SYSTEM-1; SYSTEM-8; JUPITER-4; JX-3P; JX-8P
  digital synth: D-50; JD-800
  rompler: JV-1080; XV-5080; SOUND Canvas VA; ZENOLOGY; ZENOLOGY Pro; SRX ORCHESTRA; SRX DANCE TRAX; SRX STUDIO; SRX WORLD; SRX KEYBOARDS; SRX ELECTRIC PIANO; SRX PIANO I; SRX PIANO II; SRX STRINGS; SRX BRASS
  drum machine: TR-808; TR-909; TR-606; TR-707; TR-727
  acid bass: TB-303
]], true)

v("Sonic Academy", [[
  kick designer: KICK; KICK 2; KICK 3
  analog synth: ANA; ANA 2
]], true)

v("Sonic Charge", [[
  drum synth: MicroTonic
  hybrid synth: Synplant
]])

v("Spectrasonics", [[
  hybrid synth: Omnisphere; Omnisphere 2; Omnisphere 3
  electric piano: Keyscape
  bass guitar: Trilian; Trilogy
  loop player: Stylus RMX; Stylus
  pad machine: Atmosphere
]])

v("Spitfire Audio", [[
  sample player: LABS
  orchestra: BBC Symphony Orchestra; BBCSO
]])

v("Steinberg", [[
  sampler: HALion
  sample player: HALion Sonic; HALion Sonic SE
  analog synth: Retrologue; Prologue; Monologue
  hybrid synth: Mystic; Spector
  granular synth: Padshop; Padshop Pro
  drum machine: Groove Agent; Groove Agent SE; Groove Agent ONE; LM-7
  loop player: LoopMash
  orchestra: HALion Symphonic Orchestra; Iconica Sketch
  bass guitar: Virtual Bassist
  piano: The Grand
  string machine: Embracer
]], true)

v("Sugar Bytes", [[
  granular synth: Graindad
  drum machine: DrumComputer
  bass synth: Cyclop
  hybrid synth: Factory; Aparillo; Obscurium; Unique
]], true)

v("Surge Synth Team", [[
  hybrid synth: Surge; Surge XT
  sampler: Shortcircuit; Shortcircuit XT
  fm synth: Six Sines
]])

v("Synapse Audio", [[
  analog synth: Dune; Dune CM; The Legend; The Legend HZ; Obsession
]], true)

v("Synthogy", [[
  piano: Ivory; Ivory II; Ivory 3
]], true)

v("Dreamtonics", [[
  singing voice: Synthesizer V Studio; Synthesizer V Studio Pro; Synthesizer V Studio Basic; Synthesizer V Studio 2; Synthesizer V Studio 2 Pro; Synthesizer V Studio 2 Core; Synthesizer V Studio 2 Core ARA
]])

v("Yamaha", [[
  singing voice: VOCALOID; VOCALOID5; VOCALOID6
]])

v("TAL", [[
  analog synth: TAL-U-NO-LX; TAL-U-NO-LX-V2; TAL-U-No-62; TAL-NoiseMaker; TAL-J-8; TAL-Pha; TAL-BassLine-101; TAL-Elek7ro; TAL-Elek7ro-II
  acid bass: TAL-BassLine
  sampler: TAL-Sampler
  drum sampler: TAL-Drum
  analog synth: TAL-Mod
]])

v("Togu Audio Line", [[
  analog synth: TAL-U-NO-LX; TAL-U-NO-LX-V2; TAL-NoiseMaker; TAL-J-8; TAL-Pha; TAL-BassLine-101
  acid bass: TAL-BassLine
  sampler: TAL-Sampler
  drum sampler: TAL-Drum
]])

v("tone2", [[
  hybrid synth: Electra; Electra2; ElectraX; Icarus; Icarus2; Icarus3; Gladiator; Gladiator2; Gladiator3
  analog synth: Saurus; Saurus2; Saurus3; FireBird; FireBird2
  granular synth: Rayblaster; RayBlaster2
  fm synth: Nemesis
]], true)

v("Toontrack", [[
  acoustic drums: EZdrummer; EZdrummer 2; EZdrummer 3; Superior Drummer; Superior Drummer 2; Superior Drummer 3
  piano: EZkeys; EZkeys 2
  bass guitar: EZbass
]])

v("TX16Wx", [[
  sampler: TX16Wx; TX16Wx Software Sampler
]])

v("CWITEC", [[
  sampler: TX16Wx; TX16Wx Software Sampler
]])

v("u-he", [[
  analog synth: Diva; Repro; Repro-1; Repro-5; Podolsky; TyrellN6; Tyrell N6; TyrellN6(x64)
  hybrid synth: Zebra; Zebra2; ZebraHZ; Zebra3; Hive
  wavetable synth: Zebralette
  modular synth: Bazille; Bazille CM; ACE
  physical modeling: Triple Cheese
]], true)

v("UJAM", [[
  electric guitar: Virtual Guitarist IRON; Virtual Guitarist SPARKLE; Virtual Guitarist CARBON; VG-CINEDREAM
  acoustic guitar: Virtual Guitarist AMBER; Virtual Guitarist SILK
  bass guitar: Virtual Bassist ROYAL; Virtual Bassist ROWDY; Virtual Bassist MELLOW; Virtual Bassist DANDY
  acoustic drums: Virtual Drummer PHAT; Virtual Drummer SOLID; Virtual Drummer HEAVY; Virtual Drummer DEEP; Virtual Drummer LEGEND; Virtual Drummer HOT; Virtual Drummer BRUTE
  drum machine: Beatmaker DOPE; Beatmaker HUSTLE; Beatmaker EDEN; Beatmaker GLORY; Beatmaker VICE; Beatmaker COZY; Beatmaker NEMESIS; Beatmaker KANDY
  synth: Usynth
  synth: Usynth CORE; Usynth DRIVE; Usynth PIXEL; Usynth GLAM; Usynth EUPHORIA; Usynth PHONK
  strings: Symphonic Elements STRIIIINGS
  brass: Symphonic Elements BRAAASS
  percussion: Symphonic Elements DRUUUMS
  piano: Virtual Pianist VIBE; Virtual Pianist VOGUE; Virtual Pianist SCORE; Virtual Pianist BLAZE
  groovebox: Groovemate ONE
]])

v("Universal Audio", [[
  analog synth: PolyMAX; Anthem; Moog Minimoog
  hybrid synth: Opal
  electric piano: Electra 88 Vintage Keyboard Studio; Electra 88
  piano: Ravel; Ravel Grand Piano
  organ: Waterfall B3 Organ; Waterfall B3
]], true)

v("UVI", [[
  sample player: UVI Workstation; UVIWorkstation; UVIWorkstationVST
  sampler: Falcon; Falcon 2; Falcon 3
]], true)

v("Vengeance Sound", [[
  rompler: Avenger; VPS Avenger; Avenger 2; VPS Avenger 2
]])

v("Vember Audio", [[
  hybrid synth: Surge
  sampler: Shortcircuit
]])

v("VirSyn", [[
  additive synth: Cube; Poseidon
  modular synth: TERA
  singing voice: Cantor
]], true)

v("Vienna", [[
  orchestra: Vienna Ensemble; Vienna Instruments; Vienna Instruments Pro; Vienna Synchron Player; Synchron Player
  piano: Synchron Pianos
]])

v("Waldorf", [[
  wavetable synth: Nave; PPG Wave 2.V; PPG Wave 3.V; Microwave
  analog synth: Largo
  drum synth: Attack
  string machine: Streichfett
]], true)

v("Waves", [[
  bass guitar: Bass Slapper
  analog synth: Element
  fm synth: Flow Motion
  piano: Grand Rhapsody; Grand Rhapsody Piano
  electric piano: Electric 88; Electric 88 Piano; Electric 200; Electric 200 Piano; Electric Grand 80; Electric Grand 80 Piano
  clavinet: Clavinet
  wavetable synth: Codex
  sampler: CR8 Creative Sampler; CR8 Sampler
]], true)

v("Wusik", [[
  wavetable synth: Wusikstation
]], true)

v("XLN Audio", [[
  acoustic drums: Addictive Drums; Addictive Drums 2
  piano: Addictive Keys
  drum sampler: XO; Life
]], true)

v("Xfer", [[
  wavetable synth: Serum
  drum machine: Nerve
]], true)

v("Xils-lab", [[
  analog synth: PolyKB; PolyKB II; PolyKB III; Oxium; miniSyn'X; Syn'X; Syn'X 2; XILS 3; XILS 4; KaoX; The Eighty
  string machine: PolyM Strings
]], true)

v("reFX", [[
  rompler: Nexus; Nexus 2; Nexus 3; Nexus 4; Nexus 5
  analog synth: Vanguard; Vanguard 2
  chiptune: QuadraSID; PlastiCZ
  physical modeling: Slayer; Slayer 2
  digital synth: Claw
]], true)

v("Ichiro Toda", [[
  analog synth: Synth1
]])

v("Daichi", [[
  analog synth: Synth1
]])

v("Martin Lueders", [[
  analog synth: PG-8X
]])

v("Odo Synths", [[
  digital synth: Double Six; Unknown 64
]], true)

v("DSK", [[
  sample player: DSK Saxophones; DSK Brass; DSK Strings; DSK Overture; DSK Asian DreamZ
]])

v("Decent Samples", [[
  sample player: Decent Sampler; DecentSampler
]])

v("Steven Slate", [[
  acoustic drums: Steven Slate Drums; SSD5; Steven Slate Drums 5.5
]])

v("Manda Audio", [[
  acoustic drums: MT Power Drum Kit; MT Power Drum Kit 2; MT-PowerDrumKit
]])

v("Drumgizmo", [[
  acoustic drums: DrumGizmo
]])

v("Decomposer", [[
  drum sampler: Sitala
]])

v("Apisonic Labs", [[
  drum sampler: Speedrum; Speedrum Lite; Speedrum 2
]])

v("Serato", [[
  sampler: Serato Sample; Sample
]], true)

v("VCV", [[
  modular synth: VCV Rack; Rack; VCV Rack 2; VCV Rack 2 Pro
]], true)

v("Softube", [[
  modular synth: Modular; Softube Modular
  analog synth: Model 72; Model 72 Synthesizer System; Model 77; Model 80; Model 82; Model 84; Statement Lead
  drum synth: Heartbeat
  bass synth: Monoment Bass
]], true)

return vendors
