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
   columns stay aligned. Type a name with a mistake (two swapped letters):
   the status line says "No exact match" and the closest name is selected.
5. Tab cycles All plugins, Effects only, Instruments only, Native effects
   only; the status line says which. With "Reopen with the last filter"
   checked, the window opens again with the same filter, also after a
   restart of Renoise; without it, with all plugins.
6. Effect: with a device selected in the middle of the chain, Enter still
   inserts it at the end of the chain and closes the window. The line under
   the search says so. Ctrl + Z removes it.
7. Instrument in an empty slot: Enter loads it without a question and closes
   the window.
8. Instrument in a slot with samples or a plugin: a question appears.
   Cancel keeps the slot as it was; Replace clears the slot and loads the
   plugin. Check what Ctrl + Z undoes.
9. Shift+Enter on an instrument: a new instrument slot appears right after
   the selected one, the plugin loads there, without a question.
10. Enter opens the plugin's window after inserting an effect and after
    loading an instrument (Shift+Enter too); Ctrl+Enter does not. Native
    effects (Delay, EQ 10...) are listed; unchecking "Native Renoise effects"
    removes them at once, and Tab skips their filter. After a click on a
    check box, typing still goes to the search.
11. Ctrl+Enter: type "comp", Ctrl+Enter, then another effect, Ctrl+Enter, then
    a third one, Enter. The three effects are at the end of the chain in that
    order; the window listed them while it stayed open. Check that Renoise
    lets Ctrl+Enter reach the window.
12. Ctrl+Enter with instruments: select an empty slot, add three instruments
    with Ctrl+Enter. The first goes to the empty slot, the next ones to new
    slots after it, with no question; the window stays open.
13. Esc closes the window; Ctrl and Alt shortcuts still reach Renoise.
14. With an empty search, every plugin is listed in alphanumeric order.
    The mouse wheel over the list and the scroll bar reach the last plugin;
    the selected row stays visible.
15. Scaling: in Renoise's preferences, GUI, try 125 % and 150 %. The window
    stays readable, without clipped or overlapping text.
16. Tags, off: the window looks and searches as before, without a panel.
17. Tags, on: checking "Tags" widens the window with the panel; "Hide panel"
    and unchecking "Tags" make it narrow again, without an empty space. The height does not change.
18. Tag search: type a tag, for example "compressor", then a second word. The
    tag shows as a pill; clicking the pill removes it, and typing still goes
    to the search.
19. Panel: choose a plugin with the arrow keys, click in "New tag", type a
    tag and press Enter. The pill appears, no plugin is inserted, and the
    letters typed did not go to the search. Then type again: letters go to
    the search. Change the main tag and a color.
20. Tags are kept: close and open the window, then restart Renoise. The tags,
    the main tag and the color are still there.
21. Descriptions: the column shows a short text; the mouse over a shortened one
    shows it whole. Unchecking "Kind", "Vendor" or "Description" hides the
    column and makes the window narrower, without an empty space.
22. Column widths: over the line at the right edge of a column header, the mouse
    cursor changes. Dragging makes the column wider and narrower, the rows
    follow and stay aligned, also when the mouse leaves the header while
    dragging. Double-click the line: default width. Close and open the window,
    then restart Renoise: the widths and the hidden columns are kept.
23. Own descriptions: double-click a description. A text field takes its place
    with the keyboard focus. Type and press Enter: the text is shown, no plugin
    is inserted, and typing goes to the search again. Esc changes nothing; an
    empty text brings the default back. The wheel still scrolls the list.
