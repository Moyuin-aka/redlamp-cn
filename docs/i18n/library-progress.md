# Library, shell and parser handoff

Engineering is prepared for integration, with the remaining migration presentation tail explicitly incomplete. No push or agent commit was made. All catalogs belong to the parent after handoff; new keys are supplied as deltas only.

## Implemented presentation paths

Shell menus/windows, shortcut explanations/quit confirmation, palette headings/hints/results, English search aliases, typed parameter labels, built-in recipe/look/filter-preset display names and stable menu title routing use the framework bundle. Original action/category/raw preset identities remain canonical. Film Looks now shares ShortcutAction's title producer. Original edit labels use typed no-version guards, preserving a user's version named Original.

Library changes cover filter controls, facets/completion/offer labels, helper-built context menus, toolbar progress, source summaries, import controls, Apple Photos review/progress/results/refusal/removal text, export forms/conflicts/status/errors, and presentation-only history/undo titles. Built-in names use identity/name guards. User filenames, folder/album/collection/keyword/preset/version/snapshot names bypass lookups. FilterPreset.name and its name-derived id remain unchanged; localizedName is display only.

PanelStep, HealthStep, PutBackStep and FileRun carry separate ephemeral presentation metadata. Canonical titles/errors still feed activity and journals. Collections, stacks and keyword painting forward display titles through PanelStep.make. HealthWords remains canonical; LocalizedHealthWords serves UI callers. The activity-call audit records 104 unchanged call expressions; see activity-canonical-audit.json. This syntactic check is supplemented by keeping shared helper inputs canonical (notably Locate refusal text).

NamingTemplateError and LibraryQueryError append structured template/raw-argument metadata, preserve canonical message/range, and explicitly preserve equality/hash semantics. Their parsers capture interpolation payloads while constructing the existing message, without parsing user text or translating query/template syntax. NamingDateFormat failures forward the same metadata. UI consumers in rename/import/export/filter/smart collections use localizedMessage. Unknown/custom/provider messages retain their canonical detail.

Palette and filter fields defer arrows/Tab/Return/Escape to AppKit during marked text. Model refresh/selection/tokenizer updates avoid replacing active marked text. Two-character Han interior matches are allowed at substring score 1; exact/prefix scores and Latin matching remain unchanged.

Filmstrip sensor presentation interprets only the anchored engine-owned focus-stack descriptor grammar, validates singular/plural/positive ASCII counts, preserves sensor names, and leaves unknown/malformed strings unchanged. ImageInfo Codable metadata and engine sources are unchanged.

## Source/resource ownership and integration

The shared resource bundle is packages/RedlampUI/Resources. Existing Project.swift integration collects Resources/**; no additional Project edit was needed. New source files require Tuist generation once mise is available.

The latest source additions are in late-source-delta.json (table/key/English/source/comment), plus shell-additions.json, palette-additions.json, library-delta.json and export-additions.json. Semantic compare.select means the reference/selected photo (选定照片), not a pick flag. Palette Color is treatment-only (彩色); Library Landscape is orientation-only (横向). Raw query fields/operators/value examples, physical shortcut combinations and typed-value example spacing must remain valid.

The full per-file inventory and retained raw literals are in shell-library-source-audit.json. It enumerates 243 files and distinguishes canonical records/paired presenters, diagnostics, grammar/schema, aliases, standard names and review candidates. It does not claim catalog completeness proves all dynamic UI paths complete. The read-only generator and candidate list are under build/i18n.

Transferred source ownership: MetadataPanelView, KeywordingPanelView, KeywordingViews, PhotoPanelView and RawHistogramView belong to the inspector worker; HealthMark, EditorModel+Groups, GroupHeaderCell and LibraryGridView+Input belong to the tail worker. Their delta files require parent integration. Migration/LightroomSetupScreen.swift, LightroomImportModel.swift presentation properties, LightroomImportProgressView.swift and LightroomImportReviewView.swift were subsequently transferred to the tail worker.

## Remaining actionable source coverage

Migration/LightroomSetupScreen.swift around lines 354–523 still has Lines.found/state/place/detail and preset/profile import summaries in English. Migration/LightroomImportModel.swift around lines 400–438 has bar-note presentation text; ImportProgressView's Done/Now/Next headings, ImportReviewView's remaining-reasons note and ImportView's Log/Report Text toggle also require the migration presentation tail. These are UI producers, not the retained timestamped tracking log, and are now assigned to the tail worker. The Log/Report Text toggle in LightroomImportView was localized before final handoff.

The audit's other review candidates include technical filesystem/metadata keys, fixed POSIX date/group names, diagnostic frame descriptions, provider detail and canonical records. Each must be classified, rather than counted as either missing UI or localized solely because an English key exists. The parent has the exact file/line list for final review.

## Verification

Standalone evidence is indexed with source/input SHA-256 hashes and fixed baseline commit in verification-evidence.json. Naming: 340 canonical parser cases match baseline; SearchMatcher: 2,076 Latin scores match baseline and Han assertions pass; Query: 584 cases match baseline, compiled in Swift 6 with warnings as errors; sensor grammar: 3 valid and 12 malformed/unknown cases pass. Raw payload/range/equality/hash assertions pass for structured parser errors. See verification-report.md for exact inputs/commands and limitations.

Python compilation, e2e CLI help, language-argument parsing and passing-report locale isolation checks pass. Catalog validator synthetic duplicate/placeholder/reorder cases pass. Swift syntax parsing passes for edited source/test files. Full app type checking and UI behavior are not established by those checks.

Build-Mac-first targeted and full RedlampLibrary/RedlampUITests attempts failed DNS resolution, then local workspace generation failed because mise is unavailable. Final full-suite attempt directories are build/build-mac/20261107-044455-test-b91611e and 20261107-044456-test-b91611e. No Xcode tests ran. SwiftFormat/Tuist attempts cannot run without mise. Xcode/catalog compilation, actual framework bundle resolution, English regression suite, zh-Hans smoke, visual layout and real Pinyin candidate-window interaction remain NOT RUN.

Regression commands after environment repair:

```sh
mise exec -- tuist generate --no-open
scripts/build-mac.py test --scheme RedlampLibrary
scripts/build-mac.py test --scheme RedlampUITests
mise run e2e -- --language en --focus
mise run e2e -- --language zh-Hans --scenario localization.zh-hans --focus
```

The e2e launcher now defaults to an English process language and records/isolation-checks locale. The dedicated Chinese scenario checks compiled resources and localized menu routing, uses the actual NSTextView committed-text input path for Chinese and retained English/context queries, and submits through Return. It does not claim to reproduce a real Pinyin candidate UI. Metal validation defaults are unchanged.

The task brief identifies the configured model as Sol; no runtime model-configuration API was exposed for independent confirmation. No README roadmap or Lightroom capability comparison change is warranted by this localization-only work.
