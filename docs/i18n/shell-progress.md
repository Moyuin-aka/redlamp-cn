# Shell and palette progress

I18N-SHELL engineering is prepared for integration. No commit or push was made. Preexisting shortcut, IME, localization helper, project and settings work was preserved.

## Changed files

- `apps/RedlampMac/Sources/AppCommands.swift`, `RedlampApp.swift`, and the welcome-menu UI lookup in `DebugSnapshot.swift` use the shared UI bundle and Shell catalog.
- `packages/RedlampUI/Sources/CommandPalette/PaletteCatalog.swift`, `PaletteItem.swift`, `PaletteHints.swift`, `PaletteRowActions.swift`, `CommandPaletteView.swift`, `CommandPaletteModel+Library.swift`, and `ShortcutAction+Palette.swift` localize headings, hints, results, row actions and accessibility labels. Actions and pages retain canonical English aliases. Selected common actions add explicit short localized aliases without changing SearchMatcher ranking. Parameter labels use the inspector agent's `localizedDisplayName`; history uses its presentation-only `localizedName`.
- `packages/RedlampUI/Sources/Shortcuts/ShortcutsSheet.swift` now resolves explicit strings in the correct bundle. Existing ShortcutAction localization preserves original raw values and canonical `englishTitle`.
- The existing `Localization/RedlampLocalization.swift` adds a lookup restricted to built-in enum labels for menu and palette presentation. Canonical producer properties and persisted values remain unchanged.
- `Resources/Shell.xcstrings`, `Resources/Palette.xcstrings` and `docs/i18n/shell-extraction.json` supply English sources for translation integration.
- `scripts/check-localization.py` validates catalog JSON duplicate keys, en/zh-Hans presence, nonempty translated units and typed/indexed placeholder parity. `--source-report` produces heuristic direct UI literal candidates with file/line references. `docs/i18n/unresolved-ui-literals.json` is a snapshot, not proof of whole-source completeness.

## Behavior audit

The preexisting IME patch protects marked text against selection/string resets, command selectors, and Command-Return. It is retained. Actual Pinyin interaction remains untested. `EditorModel+Shortcuts.swift` records `englishTitle`, preserving activity data. Palette recents identifiers, history recording/events, keymaps, dispatch, shortcut decorations, query-field names, query grammar, filename/user strings and processing code are unchanged. Menu-title producers and consumers continue sharing ShortcutAction.title. Unknown and user-authored historical titles remain the inspector formatter's fallback responsibility.

The shared catalog location is `packages/RedlampUI/Resources`; the already-edited framework Project.swift collects `Resources/**`. The app already collects its resources and declares en/zh-Hans. No additional Project.swift change was needed for this batch. Tuist generation is still required before a real build.

## Checks and remaining work

- `swiftc -frontend -parse` passed for all shell, palette, shortcuts and localization Swift sources, including the UI debug lookup. This is syntax validation, not type checking or building.
- Validator synthetic cases passed for duplicate keys, typed placeholder mismatch, positional reordering, and escaped percent signs. Existing Shortcuts catalog passed with 196 entries. Shell/Palette translations were integrated from `shell-translations.json`; all 174 entries passed with zero errors.
- Source report found 329 candidates when generated; concurrent work can make its line numbers stale. Dynamic labels/manual lookups are outside its heuristic scope.
- `scripts/build-mac.py status` failed DNS resolution for build-mac. `mise exec -- swiftformat ...` and `mise exec -- tuist generate --no-open` could not run because mise is unavailable. Xcode/runtime localization, full RedlampUITests, menu routing and smoke e2e remain unverified.
- Retained English searches and short translated aliases need locale-specific tests after the catalogs compile. Locale changes for static palette item arrays assume an app restart, as Apple language selection normally does.
- Original/version labels and settings-window diagnostics outside the explicit Shell lookups still need integration review. Other modules' built-in-name producers, library waiting text and static recipe/look displays are not fully covered by this batch.

The brief identifies the configured model as Sol; no runtime model configuration API was exposed to independently verify that claim. No README roadmap status or Lightroom comparison capability row changes are warranted by this localization-only batch.

Scope later expanded to Library/Export/Filmstrip/Modules, structured Naming/Query errors, Han matching, filter IME guards and e2e locale isolation. The final cross-scope handoff and actual verification limits are in `library-progress.md` and `verification-report.md`; late deltas are parent-owned integration inputs, not catalog pass claims.
