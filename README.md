# VST Quick Search

A Renoise tool to find and add any VST or VST3 plugin from the keyboard.
Press a key, type a few letters of the plugin name, choose with the arrow
keys and press Enter:

- an **effect** is inserted at the end of the selected track's DSP chain;
- an **instrument** is loaded in the selected instrument slot, or in a new
  slot with Shift+Enter.

<!-- Screenshot pending: docs/screenshots/quick-search.png -->

## Features

- One small window, opened by a key binding, for effects and instruments.
- Search as you type. A word matches when the plugin name starts with it,
  contains it, matches its initials ("bh" for Black Hall) or contains its
  letters in order ("blkhl"). Words also match the vendor and the kind
  ("instrument"). Several words must all match.
- Typing mistakes are forgiven: "kotelnikvo" finds Kotelnikov. When no plugin
  really matches, the list shows the names a few mistakes away and selects
  the closest one (see [Typing mistakes](#typing-mistakes)).
- Plugins are listed in alphanumeric order (numbers by value: "EQ 2" before
  "EQ 10"). Every match is listed; the list scrolls with the arrow keys,
  Page Up and Page Down, the mouse wheel or the scroll bar.
- Ctrl+Enter inserts and keeps the window open with an empty search, to add
  several effects in a row: "comp", Ctrl+Enter, "eq", Ctrl+Enter, "verb",
  Enter. Each effect goes after the previous one, and the window lists what
  was added. It works for instruments too: the first one goes to the
  selected slot if it is empty, the next ones each to a new slot, without
  any question.
- Tab switches between all plugins, effects only, instruments only and native
  Renoise effects only.
- A line under the search says where the selected plugin will go: "Goes to
  the end of Track 01's DSP chain", "Goes to instrument 03 (empty)" or
  "Replaces instrument 03 Piano. Shift+Enter or Ctrl+Enter: new slot".
- Loading an instrument in a slot that already holds samples or a plugin
  asks for confirmation first; Shift+Enter loads it in a new slot instead,
  without a question.
- Enter also opens the plugin's window (when it has one), for effects and
  instruments. Ctrl+Enter does not, so the search keeps the keyboard.
- The native Renoise effects (Delay, Bus Compressor, EQ 10...) are included
  in the search; a check box leaves them out.
- A short description of each plugin, in its own column. The columns
  can be hidden, and resized with the mouse (see [Columns](#columns)).
- Optional [tags](#tags), off by default: type "wavetable" or "spring reverb"
  to find plugins by what they are, and add your own tags with colors.
- VST and VST3 builds of the same plugin are listed once (VST3 preferred).
- Ctrl + Z undoes an insertion.

## Requirements

- Renoise 3.5 (scripting API 6.2). Tested on Windows only. The tool contains
  no platform-specific code, but has not been tried on macOS or Linux.
- VST or VST3 plugins, scanned by Renoise.

## Download

1. Open the [Releases](../../releases) page of this repository.
2. Download `renoise-vst-quick-search-<version>.xrnx` from the latest release.
3. Optional: check the file against the `.sha256` file published next to it.
   In PowerShell:

   ```powershell
   Get-FileHash .\renoise-vst-quick-search-v0.1.0.xrnx -Algorithm SHA256
   ```

   The printed hash must match the one in the `.sha256` file (letter case
   does not matter).

## Installation

Drag the `.xrnx` file onto the Renoise window, or double-click it.

## Key binding

In Renoise's preferences, **Keys** tab, search for "VST Quick Search" and
assign a key. The binding exists in three sections:

| Section | Works when |
| ------- | ---------- |
| Global | anywhere in Renoise |
| DSPs Chain | the DSP chain has the keyboard focus |
| Instrument Box | the instrument list has the keyboard focus |

The window can also be opened from **Tools > VST Quick Search > Open...**.

## Usage

| Key | Effect |
| --- | ------ |
| Letters, digits, spaces | Search |
| Up, Down | Choose a plugin |
| Page Up, Page Down | Move by a page |
| Enter | Insert the effect or load the instrument, open its window, then close |
| Shift+Enter | Load an instrument in a new slot, right after the selected one, and open its window (for an effect, same as Enter) |
| Ctrl+Enter | Insert and keep the window open with an empty search, for the next plugin, without opening the plugin's window. An instrument goes to the selected slot if it is empty, otherwise to a new slot |
| Ctrl+Shift+Enter | Load an instrument in a new slot and keep the window open |
| Tab | Switch between all plugins, effects only (native ones too), instruments only, native effects only |
| Backspace | Delete the last letter |
| Delete | Clear the search |
| Esc | Close the window |

A click on a plugin name inserts it too. Shortcuts with Ctrl or Alt go on to
Renoise.

### Typing mistakes

When no plugin really contains what you typed, each word is compared with the
words of the plugin and vendor names using the edit distance (Levenshtein
distance with swapped letters, also called optimal string alignment). A
missing, extra or wrong letter, or two swapped neighbor letters, counts as
one mistake:

| Length of the word | Mistakes allowed |
| ------------------ | ---------------- |
| 1 or 2 letters | 0 |
| 3 to 5 letters | 1 |
| 6 letters or more | 2 |
| Number ("1176") | 0 |

The comparison works while you type, and ignores missing spaces
("blackhoel" finds Black Hole). The status line then says "No exact match",
the list stays in alphanumeric order and the closest name is selected. As
soon as a plugin really matches, similar names are left out.

### Options

Check boxes under the list, kept between sessions:

| Option | Default | Effect |
| ------ | ------- | ------ |
| Native Renoise effects | On | Lists the native Renoise effects too, with "Renoise" as their vendor. When off, Tab skips the native effects. |
| Reopen with the last filter | Off | Opens the window with the filter last chosen with Tab, even after a restart of Renoise. When off, the window always opens with all plugins. |
| Tags | Off | Adds tags to the search and shows the tag panel (see [Tags](#tags)). When off, the window and the search work without them. |
| Columns: Kind, Vendor, Description | On | Shows or hides each of these columns (see [Columns](#columns)). A hidden vendor or kind is still searched. |

### Columns

- **Show or hide**: use the **Columns** check boxes under the list. The name is
  always shown.
- **Width**: drag the right edge of a column, marked with a line in the
  header. Double-click the edge to go back to the default width. The widths
  are kept between sessions.
- **Description**: what the plugin does, in a few words. When it does not fit,
  move the mouse over it to read it whole.
- **Your own descriptions**: double-click a description, type yours and press
  Enter. Esc leaves it as it was. An empty text brings the default one back.
  All channel layouts of a plugin (mono, stereo) share it.

Many known plugins and all native effects have a description of their own. Others
show the description of their main tag, or of the category guessed from their
name; when nothing is known, the column says "No description". Descriptions are
indicative and are not used by the search. To correct a
default one, edit `tool/data/descriptions.lua` or `tool/data/instrument_descriptions.lua`.

### Tags

Check **Tags** under the list to turn them on. Then:

- A word, or a group of words, that is a tag becomes a pill under the
  search: "fet compressor", "dusty delay" (a vendor and a tag),
  "freeware synth". Every pill and every other word must match. Click a pill
  to remove it. A plugin whose name contains the tag is listed too.
  "favorites" lists your Renoise favorites.
- The panel on the right shows the tags of the plugin selected in the list
  (choose it with the arrow keys: a click on a name inserts the plugin).
  **Hide panel** folds it, and the tags stay in the search.

| In the panel | Use |
| ------------ | --- |
| Main tag | What the plugin is. Known plugins have one by default; choose another one to replace it |
| My tags | Your own tags, up to 9 per plugin, as colored pills. Click one to remove it |
| New tag | Click in the field, type a tag and press Enter. Separate several tags with commas |
| Existing | Add a tag from a list: the ones you already use first, then the default ones |
| Color | Choose one of your tags of this plugin, then its color for every plugin |

About 3400 effects and 690 instruments have a default main tag, and so do the
native Renoise effects. For other plugins, the main tag is guessed from the
name when possible. The default tags of instruments were written from general
knowledge of the products and can contain mistakes: corrections are welcome in
`tool/data/instrument_plugins.lua`.

Your tags, main tags and tag colors are read again each time the window opens.

### Rescanning

**Rescan Plugins** (in **Tools > VST Quick Search**) reads the plugin lists
again. Renoise does not tell tools when it rescans its plugins, so use it
after a plugin rescan in Renoise's preferences. The lists are also read
again when a song is loaded.

## Your data

The tool stores its options, column widths, your descriptions, the last filter and usage counters (how many times and
when each plugin was inserted; they do not change the order of the list),
in:

| System  | Location |
| ------- | -------- |
| Windows | `%APPDATA%\Renoise\com.glitch191.VstQuickSearch\userdata.json` |
| macOS   | `~/Library/Preferences/Renoise/com.glitch191.VstQuickSearch/userdata.json` (not tested) |
| Linux   | `~/.config/Renoise/com.glitch191.VstQuickSearch/userdata.json` (not tested) |

Your tags, main tags and tag colors have their own file, `tags.json`, in the
`com.glitch191.PluginTags` folder next to that one. It is created with your
first tag.

Both files are outside the tool folder, so updating the tool or Renoise keeps
them. If `userdata.json` is damaged, the tool sets it aside as
`userdata.corrupt-<date>.json` and starts again. If `tags.json` is damaged, it
is left as it is, a message appears in the status bar, and no tag can be saved
until the file is repaired or removed.

## Development

### Project structure

```text
tool/                    The tool itself; its content is the .xrnx file
  manifest.xml           Tool id, version and API version
  main.lua               Key bindings, menu entries, scanning, insertion
  quick.lua              Quick Search window
  devices.lua            Plugin lists, effect insertion, instrument loading
  storage.lua            Options and usage counters file
  tag_file.lua           Tags file
  core/                  Pure Lua logic, no Renoise API (tested)
    rank.lua             Records and search
    typo.lua             Tolerance to typing mistakes (edit distance)
    usage.lua            Options and usage counters
    tags.lua             The user's own tags, colors and tag search
    tagging.lua          Gives their tags to the plugins
    tag_data.lua         The user's tags as stored in the tags file
    library.lua          Default tag of a plugin
    describe.lua         Short description of a plugin
    guess.lua            Guesses the tag of an unknown plugin from its name
    grouping.lua         Merges VST and VST3 builds
    names.lua            Name normalization, vendor and format detection
    textfit.lua          Shortens texts to the width of their view
    json.lua             JSON encoder and decoder
  data/                  Data to edit by hand
    tag_list.lua         Default tags of effects
    tag_plugins.lua      Default tag of each known effect, by vendor
    instrument_tags.lua  Default tags of instruments
    instrument_plugins.lua  Default tag of each known instrument, by vendor
    native_effects.lua   Tags and descriptions of the native Renoise effects
    descriptions.lua     Short descriptions of known effects
    instrument_descriptions.lua  Short descriptions of known instruments
    type_descriptions.lua  Descriptions by category, when nothing else is known
    tag_types.lua        Broader tags ("compressor" for a "fet compressor")
    keywords.lua, instrument_keywords.lua  Rules to guess a tag from a name
    tag_colors.lua       Colors offered for the user's own tags
tests/
  run.lua                Unit tests of the pure logic
  smoke.lua              Runs main.lua and quick.lua against a fake Renoise API
scripts/
  build-xrnx.ps1         Builds dist/<folder>-<tag>.xrnx and its checksum
  install-dev.ps1        Copies tool/ into Renoise's tools folder
docs/
  manual-checklist.md    Checks to do by hand in Renoise
.github/workflows/
  release.yml            Builds and attaches the .xrnx to each release
```

### Running the tests

The tests need a standalone Lua 5.1 compatible interpreter, such as
[LuaJIT](https://luajit.org/) or Lua 5.1. From the repository root:

```bash
luajit tests/run.lua
```

```bash
luajit tests/smoke.lua
```

Most plugin names used by the tests are made up. The smoke test imitates the
Renoise API: it catches Lua errors but does not prove that the tool works in
Renoise. The checks to do by hand are in
[docs/manual-checklist.md](docs/manual-checklist.md).

### Trying a change in Renoise

```powershell
./scripts/install-dev.ps1
```

Then use **Tools > Reload All Tools** in Renoise. The script writes only the
folder of this tool in Renoise's tools folder (the most recent Renoise
version by default; add `-RenoiseVersion V3.5.5` to choose one).

### Building the .xrnx

```powershell
./scripts/build-xrnx.ps1 -Tag v0.1.0
```

This writes `dist/<folder>-v0.1.0.xrnx` and its `.sha256` file, where
`<folder>` is the name of the repository folder. The version from the tag is
written into the packaged `manifest.xml` only.

### Releases

Publishing a release on GitHub runs `.github/workflows/release.yml` on
Windows: it runs the tests, builds the `.xrnx` with the release tag as its
version, and attaches the `.xrnx` and its `.sha256` file to the release. The
workflow can also be started by hand from the Actions tab.

## License

[MIT](LICENSE), copyright 2026 glitch191.

Plugin and vendor names belong to their respective owners.
