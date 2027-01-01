# 02 - Findings: Ka0s Character Ledger, 2026-12-31

One lens over what changed (`01_INVENTORY.md`), nothing else.

## Coverage

None. The five commits draw no element of the addon's own and fix no value.

## Layout

None. No row, section or tab moved.

## Words

| Id | Where | Finding | Rule |
|---|---|---|---|
| N-1 | the nine text boxes, "Press Enter to apply." (settings/Broker.lua:71, settings/Bars.lua:148) | True, and it leaves out the Save button the box now shows. **Leave**: the button says *Save* itself and the box shows its own state, and the owner ruled on the save box before this review. Not a question. | options-ui-§32 |

## Checked and clean

- The nine rows keep one label, one tooltip and one default sentence each.
- With the library absent the box is a plain one that saves on Enter, so the sentence stays true there.
- Closing the LDB tooltip on a disable reaches no setting: *Enable* already says it turns the addon off.
