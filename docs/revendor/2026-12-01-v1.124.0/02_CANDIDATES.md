# Candidates: LibKa0s v1.120.0 -> v1.124.0

The run's discovery replaced the skill's Step 5 for this re-vendor. One scan of this addon and one skeptic pass that
refuted, corrected and added to it, recorded in Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json` (entry `"addon": "CharacterLedger"`). Library line
numbers are at the v1.124.0 tag; host line numbers were re-verified against this branch after the re-vendor
(`RV124-CL`) and may have moved since discovery. 01_DELTA.md 3g found no contract blocker.

## Candidates (both passes)

### shownwhen-all: the AND form of `shownWhen` (OptionsSwitch minor 2, LibKa0s#125)

- **Rating:** adopt (both passes). Effort S. User-visible: the inert *Custom text* box goes from Bars > LDB tooltip
  under the Classic style.
- **Evidence:** `settings/Bars.lua` `shownWhen` helper kept a row's own switch ("ruling L1, LibKa0s shownWhen has no
  AND"); `settings/OptionsSetup.lua` `NS.TemplateRows` gives the box `{ path = presetPath, equals = CUSTOM_PRESET }`;
  `textRows` ends `return shownWhen(rows, a.textShown)`; `hiddenUnder` lists only `r.shownWhen == when`;
  `tests/test_surface_options.lua` L1 case asserted the single clause and said to rewrite it "when
  tusharsaxena/LibKa0s#125 lands"; the `docs/ARCHITECTURE.md` Documented deviations row options-ui-§16/§22 (re-check
  trigger "LibKa0s#125 lands"). Library: `docs/api/Options/version-39.5.46.3.7.2.9.18.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1-docs.md:53-90`
  (SW2 `all` form; "The case it was raised for: Ka0s Character Ledger's LDB-tooltip *Custom text* box"; "a host that
  worked around the missing AND (a documented deviation ...) can retire it"; minor 1 reads an `all` node as no switch).
- **Change:** a row with its own switch takes `{ all = { own, when } }`; feature-detect
  `LibStub("LibKa0s-Options-1.0").MODULES.OptionsSwitch >= 2`, else keep the single clause. Rewrite the L1 case;
  retire the deviation row and the mention in `docs/settings-panel.md`.
- **Risk:** low. Only the Classic style's inert box changes.

### tooltipblock-fonts-width: TooltipBlock's line fonts, width and clear hooks (LK-124B)

- **Rating:** adopt (both passes). Effort M. User-visible: none intended; fixes two defects on the shared GameTooltip.
- **Evidence:** `modules/Chrome.lua` `C.TooltipFontSize` / `C.RestoreTooltipFonts` called `fs:SetFont` on the shared
  `<name>TextLeftN` / `TextRightN` strings and "restored" them with a second explicit `SetFont`, which leaves an
  explicit font in place of the font object; `modules/RowTooltip.lua` `hideBar` restored fonts and
  `SetMinimumWidth(0)` behind a `widened` flag, and `ensureHooks` hand-hooked GameTooltip `OnHide` /
  `OnTooltipCleared`; `modules/BrokerTooltip.lua` `B.FillTooltip` called `tip:SetMinimumWidth(B.MinWidth())` with no
  reset anywhere, so the Classic style's width leaked to the next GameTooltip owner. Library:
  `docs/api/TooltipBlock/version-1-docs.md` rule 5 ("`LineFont` never calls `SetFont` on them (... CharacterLedger's raw
  `SetFont` stuck until reload)"), the painters (`LineFont`, `RestoreFonts`, `MinWidth`, `ResetWidth`, `Hang`), `Mark`
  with `onClear`, and the clear; `TooltipBlock.lua:711-790` (`ownObject` / `LineFont`, `SetFontObject` only);
  `docs/api/CONSUMERS.md` v1.123.0 names Character Ledger for the font, hang and width helpers.
- **Change:** one block (`NewBlock{ name = addonName, owner = addonName }`); the font size through `block:LineFont` with
  roles per surface (the skeptic's correction: the row and LDB tooltips have their own Font size, and a role's font
  object is shared by every tooltip); `block:RestoreFonts`; `block:MinWidth` for both widths, reset by the clear; `Mark`
  plus `onClear` in place of `ensureHooks`. Feature-detect `LibStub("LibKa0s-TooltipBlock-1.0", true)`.
- **Risk:** medium. `LineFont` leaves alone a string whose font is not its object's (a third-party tooltip skin's
  explicit `SetFont`), so Font size stops applying under such an addon. LibKa0s `Skin.Text` uses `SetFontObject` with a
  matching `holdFace`, so the skinned own tooltip is fine. Needs an in-game smoke.

### header-mark-badge: WidgetsHeader minor 3 badge, crop and shown state (LibKa0s#114)

- **Rating:** owner (both passes). Effort M.
- **Evidence:** `modules/Detached.lua` `D.BandMarks` builds only the settings mark through `W.HeaderButtons`, the band
  marks stay `NS.Chrome.HeaderMark`; `modules/Groups.lua` (dock all, collapse all); `modules/Chrome.lua`
  `C.BADGE_SIZE` 16, `C.BADGE_INK` 10, `C.SetBadge`; the standalone-windows *Title-bar controls* deviation row
  (re-check trigger LibKa0s#114). Library: `docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md`;
  `WidgetsHeader.lua:91-97` ("Character Ledger's measured 16 and 10").
- **Change:** the two bands' marks become `HeaderButtons` extras with `SetBadge`, crop, `SetShownState` and `onLayout`.
- **Risk:** medium. Re-lays two title strips; the main window's block headers keep the host mark.

## Dropped by discovery (not candidates)

- **tooltip-placeor** (Tooltip minor 2 `PlaceOr` / `FollowGrowth` / `HideFor` / `ShowLines`): `C.PlaceBeside` /
  `PlaceAttached` must stay for the library-absent fallback that `tests/test_surface_parity.lua` drives; no growth-follow
  need. Negligible value.
- **snapnearest** (WidgetsDragPlace `SnapNearest` / `SnapRect`): it returns no `col`, which `GroupsSnap.Nearest` needs
  for top and bottom merges; the merge drags are window drags, not DragHandle anchors.
- Not applicable: `Core.PixelSize`, TooltipBlock `HookType` / `ItemID` / `CurrencyID` / `Separator` / `AppendRows` (no
  content added to item or currency tooltips), `O.IconChooser` / `IB.Lease`, the DragHandle place spec, Feed, the
  fourth PageBanner act, ForeverDB (removed by owner ruling, `tests/test_no_foreverdb.lua`), Verdict, `Sim:Cover`, the
  library's seed tools, the dash icon, the kit's `keybindThroughTab` mock. No span change meets the re-check trigger of
  any other Documented deviation.
