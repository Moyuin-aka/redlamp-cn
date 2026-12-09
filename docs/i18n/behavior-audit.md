# Localization behavior audit

This is a read-only source audit dated 7 November 2026. It records dependencies that must be preserved when introducing Simplified Chinese. No builds, runtime checks, rendering changes, or storage migrations were performed for this audit. Locations refer to the source before localization edits and may move during integration.

## Menu dispatch and keyboard shortcuts

| Location | Dependency | Safe remediation |
| --- | --- | --- |
| `packages/RedlampUI/Sources/Shortcuts/MenuBarKeys.swift:60–67,125` | Choosing an action searches for its title, including a planned-phase suffix and four-space shortcut suffix. Deferred menu enablement resolves an action by exact title equality. | Localize the shared `ShortcutAction.title` producer and menu construction consistently. Do not translate only the SwiftUI menu label. Prefer stable action identifiers for a later dispatch refactor; preserve suffix formatting until all consumers change together. |
| `packages/RedlampUI/Sources/Shortcuts/ModuleMenuKeys.swift:20–23` | Refresh after changing modules finds menus by action titles. | Use the same localized action titles on both sides; preserve action IDs and keymaps. |
| `apps/RedlampMac/Sources/AppCommands.swift:442–490` | Action labels, optional overrides, phase suffixes, and displayed single-key shortcuts are assembled here. | Centralize localized display title construction; keep key equivalents, modifier masks, and action dispatch unchanged. Avoid translating key characters such as B, R, or numbers. |
| `apps/RedlampMac/Sources/RedlampApp.swift:79,84,338–352` | Film Looks opens by a menu-title search. Its callers already use `ShortcutAction.filmLooks.title`. | Keep this producer shared with the menu item. Snapshot callers in `DebugSnapshot.swift:374` and `DebugSnapshot+Sheets.swift:23–27` also require localized lookup or stable IDs. |
| `packages/RedlampUI/Sources/Shortcuts/MenuBarCollisions.swift:96–108` | Shortcut diagnostics compare supplied title keys to actual menu titles. | Build the diagnostic title mapping from the same localized producer. A diagnostic mismatch must not be fixed by changing bindings. |
| `packages/RedlampUI/Sources/Sidebar/AppKit/SidebarListView.swift:348–350` | Harness panel reveal resolves a section by its display title. | Pass a `SidebarSection` or use the section's localized title consistently in callers. |

`apps/RedlampMac/Sources/KeyboardShortcuts.swift:57–109` already steps aside when an `NSTextView` is first responder. Letter shortcuts derive from keyboard event characters, while navigation/function keys derive from keycodes. `MenuBarKeys.swift:87–100` matches native equivalents by characters and modifier flags. Chinese UI translation should not alter either mechanism or the user's stored shortcuts. Test with a Chinese input source because translated labels alone cannot establish keyboard-layout behavior.

## Command palette and adjustment search

`PaletteCatalog.swift` under `packages/RedlampUI/Sources/CommandPalette/` ranks `[item.title, item.context] + item.keywords` at lines 47–56. Action items take `action.title`, `action.category.rawValue`, and `ShortcutAction.paletteKeywords` at lines 178–184. Slider items use `AdjustmentSearch.searchTerms` at lines 159–162. Localizing display titles therefore changes search terms. Preserve English aliases and append Chinese aliases so both established English searches and Chinese searches work. Keep action, parameter, and page identities unchanged.

`packages/RedlampUI/Sources/Model/SearchMatcher.swift:5–6,23–32` splits only on spaces and allows interior substring matches only when the query has at least three characters. A two-character Chinese query can match an exact title or its prefix, but cannot match the interior of a longer Chinese title. The smallest localization-only remedy is to supply explicit Chinese search aliases for meaningful words, without changing scoring. A separate, tested enhancement could permit short Han substrings while retaining existing Latin matching and ranking; do not silently change general search behavior during string extraction.

`PaletteCatalog.swift:189–218` splits typed slider assignments on whitespace and parses the trailing value. Preserve the grammar: `曝光 0.7` can use a localized slider title with a space. Supporting `曝光0.7` would be a separate parser change. Keep numbers and value parsers unchanged.

`PaletteCatalog.swift:351–413` carries library query fields and query terms separately from display titles. Translate explanatory labels, contexts, and summaries, but retain field syntax such as `label:`, `name:`, and `orientation:` and their canonical values. Do not translate user-authored keyword paths, folder names, collection names, recipe names, filter presets, or filenames.

## Chinese input-method composition

`packages/RedlampUI/Sources/CommandPalette/PaletteQueryField.swift:92–128` intercepts arrows, Return, Escape, deletion, and Tab in `control(_:textView:doCommandBy:)`. It does not check `textView.hasMarkedText()`. The field's `performKeyEquivalent` at lines 144–150 also captures Command-Return. No `hasMarkedText` or `markedRange` checks were found in the Swift source during this audit.

This is a composition risk identified by inspection, not a reproduced failure. The narrow defensive fix is to return control to AppKit while the field editor has marked text, including the Command-Return path, and avoid resetting the field editor's selection or text during active composition. Verify that Pinyin candidate arrows, Return to commit, and Escape to cancel do not navigate, execute, or close the palette. Then verify that those keys retain their palette behavior after composition ends. The existing `ForeignInputScenarios.swift` concerns events originating outside the app process, not Chinese IME composition; it is not evidence of IME coverage.

## Persisted history and display text

`packages/RedlampDocument/Sources/History.swift:71,95–100,144,182,216` stores each history step's title as a string, includes it in `name`, writes it into a session record, and reads it back. `packages/RedlampUI/Sources/Model/EditorModel+History.swift:82–90` records the supplied title and also emits the combined name to activity logging. Translating every history producer would make newly persisted records language-dependent and would leave existing English records untranslated.

Keep stored `HistoryStep.title`, `before`, `after`, and action encoding unchanged. Add a presentation-only formatter for known built-in history titles, using `HistoryAction.adjustment(ParameterID)` where available and exact known canonical titles otherwise. Do not indiscriminately translate user-created text embedded in titles or values; ambiguous legacy text must fall back unchanged. Apply this formatter consistently to:

- `packages/RedlampUI/Sources/Sidebar/SidebarView.swift:160,183`, the visible label and tooltip.
- `packages/RedlampUI/Sources/Sidebar/AppKit/SidebarCellView.swift:676–692,728`, tooltips, accessibility descriptions, and the label.
- `packages/RedlampUI/Sources/CommandPalette/PaletteCatalog.swift:334`, history result titles.

The generic `.edit` and `.mask` actions do not identify every original title template, so complete language switching for arbitrary historical titles cannot be guaranteed without richer metadata. Do not invent metadata or change the history format as part of a string-only localization. Keep custom snapshot/version names unchanged, including English names previously chosen or generated.

## Raw values and display values

| Location | Preserve | Localize separately |
| --- | --- | --- |
| `packages/RedlampUI/Sources/Shortcuts/ShortcutAction.swift:103–113,121,188,251` | Action raw values and identity. Also preserve category raw values even though they currently contain English words. | Action titles and a new category display-title property. |
| `packages/RedlampUI/Sources/Shortcuts/Keymap.swift:230–251` | Codable preset IDs, action raw-value dictionary keys, stored key combinations. | Preset and action display names only. |
| `packages/RedlampUI/Sources/CommandPalette/PaletteRecents.swift:55–70` | `action:`, `slider:`, `page:` prefixes and all encoded raw values. | Resolved item titles. |
| `packages/RedlampEngineAPI/Sources/ParameterID.swift:5–28` | Parameter identifiers such as `basic.exposure` and `wb.temperature`. | Labels in a presentation layer, retaining canonical labels wherever recording or API behavior requires them. |
| `packages/RedlampDocument/Sources/History.swift:50–60` | Encoded action strings and parameter/mask raw values. | History presentation only. |
| `packages/RedlampUI/Sources/CommandPalette/PaletteCatalog.swift:90,142,147,181` | Existing category identifiers. | Replace display uses of `category.rawValue` with a localized title accessor. |

The same principle applies to other `String`/`Codable` enums: a raw value that happens to read like English is not automatically display text. Do not bulk-replace literals in enum declarations, serialization, query parsers, resource names, logging IDs, or accessibility identifiers.

## Automated tests and regression scenarios

Existing automation frequently treats English display text as a locator. Representative concrete dependencies are:

| Location | Current assumption | Minimal correction |
| --- | --- | --- |
| `packages/RedlampAutomation/Sources/Input.swift:723,773,909,946,1214–1215,1248,1283–1284` | Menu paths, window titles, popups, section titles, and suffixes are matched as strings. | Prefer stable accessibility/action IDs. For existing title-based helpers, resolve known canonical UI labels through the presentation localization layer; do not translate dynamic user strings. |
| `packages/RedlampAutomation/Sources/Scenarios/LibraryScenarios.swift:132,1214–1236` | Settings is located by an English prefix; Film Looks windows/items by English titles. | Use stable window identity or the corresponding localized title. |
| `packages/RedlampAutomation/Sources/Scenarios/ShortcutScenarios.swift:364` | Recent section title equals `Recent`. | Assert section identity or localized title; keep action-kind assertions. |
| `packages/RedlampAutomation/Sources/Scenarios/PanelScenarios.swift:543` | A popup chooses `Append` by title. | Select by represented enum value or localized display title. |
| `packages/RedlampUI/Tests/CommandPaletteTests.swift:38,256–258` | Palette title and hints are English. | Keep explicit English tests under English locale and add Chinese expectations separately. |
| `packages/RedlampUI/Tests/FilmstripTests.swift:390–412` and `LibraryGridTests.swift:370–396` | Menu selection and assertions use English titles including four-space shortcut decorations. | Use semantic identities, or shared localized label construction for interaction tests. |
| `packages/RedlampUI/Tests/SettingsSyncTests.swift:295–296`, `EditorVersionTests.swift:74`, and automation `DevelopScenarios.swift:213,261–267` | Stored history titles are English. | Preserve these storage assertions. Add separate assertions for Chinese presentation rather than changing persisted values. |

Recommended integration checks are menu dispatch before menus have been opened; module-dependent Command-N and shared Command-Delete; palette Chinese and retained English searches; Pinyin composition followed by submission; reopening an existing English history in Chinese; and byte-for-byte stability of stored shortcut, recent-item, and recipe identifiers. Run the affected UI suite and smoke regression through the repository's build-Mac-first scripts. Runtime validation remains for the integrating agent.

This audit changes no roadmap implementation status or Lightroom-comparison capability row. No source files, API contracts, storage formats, or image algorithms were changed.
