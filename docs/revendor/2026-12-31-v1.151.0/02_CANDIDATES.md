# Candidates: LibKa0s v1.150.0 -> v1.151.0

Read from the library's `CHANGELOG.md` block v1.151.0 and the two new API documents, `Options/version-44...` and
`Widgets/version-35...2.2.1.1.1`.

## Delivered by the copy alone

- Both *Custom text* rows, the bar text on the Bars page's tabs and each feed's text on Broker > Feed, are save boxes: a
  Save button, an orange edge while the text is not stored, "Saved" after.
- A refresh or a redraw no longer wipes text being typed. Enter on unchanged text writes nothing. A name dropped on the
  box is typed text, not a save.
- A page's Defaults and Reset all settings forget the unsaved text of the rows they reset.

## Owed by the consumer, done in the re-vendor commit

The owner approved the save box for this release, so nothing here was asked.

- `O.DropSaveDrafts()` in the profile changed, copied and reset handler (`core/CharacterLedger.lua`, `reloadProfile`).
- `SaveBox`, `SaveBoxState` and `DropSaveDrafts` in the Options stub (`settings/OptionsSetup.lua`).
- A smoke row for the text rows, SM-SAVE-1, its Result blank.

## Candidates

None to ask. The range adds two surfaces a host could call:

| Surface | Why there is nothing to adopt |
|---|---|
| `W.SaveBox` | It is for a one-line box a host draws in its own window. `git grep EditBox -- core modules settings` finds none here |
| `O.SaveBox`, `row.draftKey` | They are for a text box a page draws itself, and for a text row with no path. Every text row here is a schema row with a path |
