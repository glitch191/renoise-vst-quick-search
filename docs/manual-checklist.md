# Manual checklist (in Renoise)

The automated tests cannot drive Renoise. After `scripts/install-dev.ps1` and
"Tools > Reload All Tools", check the following. If something fails, open the
scripting terminal (start Renoise with the `--scripting-dev` argument, then
"Tools > Scripting Terminal & Editor") and copy the error message.

1. Loading: no error appears when Renoise starts or when the tools are reloaded.
2. Key binding: in Renoise's preferences, Keys, search "VST Quick Search" and
   assign a key in the Global section.
3. Focus: press the key from the pattern editor, from the DSP chain, from the
   instrument list, and while a plugin window is open. The window opens and
   typing goes to the search at once.
4. Search: type "blkhl"-style letters, initials, a vendor name and a word with
   an accent. The list follows; the selected row is highlighted and the
   columns stay aligned.
5. Tab cycles All plugins, Effects only, Instruments only; the status line
   says which.
6. Effect: Enter inserts it after the selected device (or at the end of the
   chain) and closes the window. Ctrl + Z removes it.
7. Instrument in an empty slot: Enter loads it without a question and closes
   the window.
8. Instrument in a slot with samples or a plugin: a question appears.
   Cancel keeps the slot as it was; Replace clears the slot and loads the
   plugin. Check what Ctrl + Z undoes.
9. Esc closes the window; Ctrl and Alt shortcuts still reach Renoise.
10. With an empty search, the plugins used last come first, also after a
    restart of Renoise.
11. Scaling: in Renoise's preferences, GUI, try 125 % and 150 %. The window
    stays readable, without clipped or overlapping text.
