# Simplified Chinese UI inventory

This inventory covers the macOS application, including strings supplied by non-UI packages. It records localization scope and compatibility constraints, not a claim that every listed surface has been translated or visually verified. Paths below are relative to the repository root. `RedlampCanvas` and `RedlampDesign` are separate packages; there is no `packages/RedlampCanvas/Design` directory.

## UI coverage map

Every directory under `packages/RedlampUI/Sources` is included below. Within each area, include SwiftUI literals, dynamically assembled `String` values, AppKit titles and text fields, tooltips, accessibility labels and values, alerts, file-panel prompts, progress, empty states, failure messages, and undo names.

| Area under `packages/RedlampUI/Sources` | User-facing scope and important producers |
| --- | --- |
| `Editor` | Window titles, canvas empty states, before/after overlays, crop and masking hints, calibration target popover, copy-settings sheet, save failures, original download status and provenance notices. |
| `Inspector` and `Inspector/AppKit` | All adjustment panels and section headers; basic, color mixer/grading, tone curve, detail, lens, geometry, effects, calibration and border controls; crop, heal, brush, masks, people/landscape pickers, point color, camera/lens profile menus, histogram and reference readouts. Audit both AppKit and SwiftUI implementations. |
| `Sidebar` and `Sidebar/AppKit` | Sources, folders, Apple Photos, trash, navigator, history, source counts and row menus. History titles arrive from the model and document packages. |
| `Filmstrip` | Thumbnail accessibility, selection and count labels, photo context menu and drag feedback. |
| `Modules` | Library/Develop module names, loupe/compare state, navigation, undo notice, empty-module views and module shortcuts. |
| `Library` root | Folder listing, library state, sidecar placement and Lightroom conversion sheet. |
| `Library/Collections` | Built-in sources, collection/smart-collection creation and editing, rule names/operators, counts, summaries, source menus and large lists. |
| `Library/Filter` | Search field, attributes and facets, completion/proposal menus, filter chips, empty results, query descriptions. Preserve query grammar while adding Chinese discovery terms. |
| `Library/Grid`, `Library/Groups` | Toolbar, order/group choices, headers, badges, thumbnail metadata, rating/flag menus, keyword painter and selection/stack actions. |
| `Library/Panels` | Photo metadata, keyword list/keywording, editable fields, panel sections and tagging operations. Metadata values supplied by photographers remain unchanged. |
| `Library/Judging`, `Library/SoftFrames` | Focus/clipping overlays, raw histogram labels, judging controls, sharpness/soft-frame progress and findings. |
| `Library/Labels`, `Library/Versions`, `Library/Stacks` | Custom color labels, culling problems, version name prompts/defaults, stack detection/actions and ordering. Custom names are data. |
| `Library/Compare` | Compare/survey controls and overlays, selected/candidate labels, photo frame accessibility. |
| `Library/Health` | Health categories, findings, proposals, missing/unreadable file handling, recovery and undo. |
| `Library/Trash` | Trash confirmation, deletion/restore actions, version handling, failure summaries and undo. |
| `Library/Rename` | Rename/move sheets, template fields and examples, destination panels, conflict warnings and progress. Keep filename template tokens unchanged. |
| `Library/MoveEdits` | Sidecar relocation choices, progress, result/error summaries and undo. |
| `Library/Import` | Source/card selection, destination, naming and metadata presets, thumbnail badges, progress, duplicate handling and result summaries. |
| `Library/ApplePhotos` | Authorization/onboarding, library picker, import/copy windows, album/source rows, iCloud originals download and kept-in-Photos state. |
| `Library/Migration` | Lightroom setup, catalog selection, review, progress, result and sample comparison. Keep catalog paths and imported names unchanged. |
| `Library/Renders` | Mostly rendering/cache plumbing; inspect surfaced render failure descriptions, but leave digest/cache keys unchanged. |
| `Export` | Export sheet and sections, destination, formats, sizes, quality, metadata, naming template, presets, batch progress and failures. |
| `FocusStack` | Workspace, alignment/merge stages, frame selection, retouch controls and error summaries. |
| `Recipes` | Base-look browser/folders, film catalog, favorites, firmware simulations, recipe import and result notices. Separate built-in display labels from imported recipe metadata and IDs. |
| `Model` | `ParameterNames`, `EditorTypes`, `AdjustmentSearch`, every `EditorModel+…` action that emits history/undo/status/error strings, default version/mask names, synchronization and save failures. View-only extraction misses these. |
| `CommandPalette` | Catalog names, categories, hints, query placeholder, empty states, shortcut descriptions, adjustment/library/preview actions and slider context. Search both Chinese and existing English terms. |
| `Shortcuts` | Action titles/categories, keymap preset names, collision messages, key recorder help, shortcuts sheet and quit confirmation. Keep action IDs, stored key mappings and keycap glyphs. |
| `Settings` | General/library/import/privacy/model/firmware settings, shortcut editor and naming presets; explanatory and download/licensing status text. |
| `DesignSystem` | Choice menus, notices, sliders/value fields, theme settings, progress pace/stages/throughput and common controls. Accessibility identifiers are not translation targets. |
| `Welcome` | First-run onboarding, film pages, window title, actions and errors. |
| `WhatsNew` | Window and navigation chrome, empty/failure state, release dates; remote title, summary, body, image alternative text and action title require a separate content policy. |
| `Feedback` and `Feedback/Incidents` | Report form, area picker/catalog, attachment/privacy descriptions, submission status/fallbacks, report history, incident banner and recovery. Keep transport keys and diagnostics stable. |
| `CameraBench` | Camera test window, stage/result descriptions and user-visible diagnostic summaries. Raw machine reports remain stable. |
| `Acknowledgements` | Window, section labels and introductory text; retain original dependency names, copyright, license bodies and trademark notices. |

## Application shell and shared controls

- `apps/RedlampMac/Sources/AppCommands.swift`, `KeyboardShortcuts.swift`, and `RedlampApp.swift` supply menu-bar commands, application windows, dialogs and scene titles. Standard AppKit menu items must use the same terminology as the custom command palette and shortcuts sheet.
- `apps/RedlampMac/Sources/Updates.swift` and `apps/RedlampMac/AppStore/Updates.swift` cover the two distribution variants. Translate app-owned update text; verify Sparkle's own Chinese resources are bundled for the direct-download variant.
- `apps/RedlampMac/Project.swift` contains `NSPhotoLibraryUsageDescription`. A localized `InfoPlist.strings` entry is required for the system permission prompt; UI string catalogs do not cover it. Retain Redlamp's bundle names, IDs, URL schemes, update-feed address and file-type identifiers.
- `apps/RedlampMac/Sources/CameraBenchWindow.swift` is a separate window entry point. `Debug*.swift`, decoder-service messages and performance snapshots are diagnostic infrastructure; translate only text actually presented to app users, not report field names or logs.
- `packages/RedlampCanvas/Sources` contains canvas rendering/input code, ratio readouts and the stable `canvas` accessibility identifier. Current string matches are predominantly symbols, diagnostics and identifiers. Human-facing overlays are in `RedlampUI/Editor`; retain mathematical zoom ratios.
- `packages/RedlampDesign/Sources/Controls` supplies AppKit text drawing, section labels, value fields and accessibility. `Themes/ThemeCatalog.swift` separates theme IDs from display names: localize descriptive labels, retain IDs and recognized proper names. Do not replace shader names, font names, SF Symbols or color encodings.

## Non-UI string producers

| Package | Scope to trace into UI |
| --- | --- |
| `RedlampEngineAPI` | `ParameterSpec`, `ParameterID`, `PanelSwitches`, `WhiteBalance`, `Masks`, `MaskEffects`, `MaskPresets`, `SettingsSelection`, `BaseLook`, `Models`, `FocusStack`, `Rendering`, `EditProvenance`, `CameraBenchReport`. Parameter/choice names, model purposes and memory/availability notes, mask part labels, progress and error descriptions appear in UI. Preserve serialized enum values, parameter IDs and model/recipe IDs. |
| `RedlampEngine` | `RedlampEngine`, `SessionBuilder`, mask/retouch actions and `FocusStack/*` error/progress messages that reach banners and sheets. GPU/kernel names, logs and report schemas stay unchanged. |
| `RedlampDocument` | `History`, sidecar errors, `Export/ExportFields`, `ExportDestination`, `ExportBorder` and other export choices/errors; version/default names and persisted history need display-only localization. |
| `RedlampServices` | `DecodeService`, `RawDecoder`, camera/DCP/DNG/LCP profile libraries, decoding/profile failures and format descriptions exposed in UI. Camera/lens/profile vendor names and files are data. |
| `RedlampRecipes` | `BuiltInRecipes`, `BorderRecipes`, `StarterPack`, `StarterPackLooks`, `Film/FilmLookCatalog`, `Film/FilmStock`, `Film/MoodLooks`, recipe/library/import validation, look-table imports, app-look capture descriptions and camera-bench results. Localize built-in name/summary/group presentation by stable identity. |
| `RedlampLibrary` | `Files/FileOperationError`, health findings, Apple Photos authorization/download errors, import stages/results, grouping/stack names, collections, query descriptions, metadata/XMP field titles, naming fields/options/presets and Lightroom migration messages. `Bench`, fixtures, SQL, journals, reports and parser grammar require discrimination between UI prose and machine data. |

Additional dependencies can supply visible errors or model names. Trace `error.localizedDescription`, `String(describing:)`, `CustomStringConvertible.description`, and passed-through status strings at every UI boundary instead of assuming these six packages exhaust all possible errors.

## Dynamic and persisted text policy

1. Translate whole sentences with placeholders. Preserve placeholder types, format specifiers, Markdown links, line breaks and number/unit formatting. Replace English singular/plural constructions with natural Chinese count phrases, including zero states.
2. SwiftUI `Text` with a literal and `Text` with a runtime `String` do not have identical localization behavior. AppKit controls, drawing APIs, interpolated strings, menu items and accessibility setters need explicit localization at a consistent presentation boundary.
3. `RedlampDocument/Sources/History.swift` serializes history `title`, `before` and `after`. Do not rewrite old history records or blindly translate arbitrary user strings. Use action/parameter identity where available and preserve unknown historical text.
4. Recipe names, collection names, mask names, keywords, metadata, filenames, export naming programs, imported profiles and photographer-authored labels are user content. Translate built-in defaults/display labels without globally replacing equal user strings. A user-created item named “Original” is not automatically a built-in item.
5. `Recipes/BaseLookFolders.swift` uses folder names for display/search and hidden folder selection. Preserve existing preference identity and translate presentation separately. Apply the same rule to preset, theme and shortcut identity.
6. Preserve canonical English search/query tokens and add Chinese aliases where supported. `Model/AdjustmentSearch.swift`, `CommandPalette/PaletteCatalog.swift`, library filter completion and recipe search all need Chinese matches; translating only visible text is insufficient.
7. Preserve JSON/Codable keys, enum raw values, SQL columns, filesystem paths, UTI names, MIME types, extensions, URLs, environment/defaults keys, automation identifiers and report schema fields. Do not translate technical acronyms such as RAW, JPEG, ISO, HDR or RGB when they remain standard product terminology.
8. System-generated localized errors follow macOS/provider language and can include paths or technical details. Translate the app's explanatory wrapper; do not pretend every external error can be localized by a fixed catalog.

## Resources and external content

- `packages/RedlampRecipes/Resources/BaseLooks/BaseLooks.json` and source-defined bundled recipes contain names, summaries and grouping metadata. Keep resource IDs, rendering payloads and version/hash inputs stable. Prefer a display translation keyed by built-in ID; changing a resource requires verifying signatures/hashes and recipe stability.
- `apps/RedlampMac/Resources/Acknowledgements/*.txt` contains licenses, patent statements and copyright notices. Retain these verbatim; translate surrounding navigation and explanations. Apply the same caution to `TrademarkNotices.swift`.
- `apps/RedlampMac/Resources/Welcome.mp4` is audiovisual onboarding. Inspect for embedded English separately; translating `WelcomeView` cannot change video captions. App icons/assets ordinarily need no localization.
- `WhatsNewRelay` fetches `https://redlamp.app/api/whats-new` with no locale negotiation in the inspected implementation. `WhatsNewItem` carries server-authored title, summary, Markdown body, image alt text and button title. Complete Chinese release content needs a localized feed/content contract or a maintained local translation layer. Preserve IDs, versions, dates and action keys; remote screenshots may also contain English. `web/` is outside this wave's edit scope.
- Sparkle update windows, release notes, App Store metadata and external support pages are separate surfaces. Verify available Chinese vendor UI and clearly record untranslated server content; do not change update trust or routing to achieve localization.

## Reproducible audit and acceptance

The initial source inventory contains 433 Swift files in `RedlampUI/Sources`, 20 in `apps/RedlampMac/Sources`, 7 in `RedlampCanvas/Sources`, 30 in `RedlampDesign/Sources`, 40 in `RedlampEngineAPI/Sources`, 68 in `RedlampEngine/Sources`, 36 in `RedlampDocument/Sources`, 33 in `RedlampServices/Sources`, 82 in `RedlampRecipes/Sources`, and 323 in `RedlampLibrary/Sources`. These are file counts, not translatable-string counts, and will change as localization files are added.

Regenerate candidate lists with `rg --files <root>` and search Swift files for `Text`, `Label`, `Button`, `Toggle`, `Picker`, `Section`, `help`, `accessibilityLabel`, `setAccessibility`, `NSMenuItem`, `NSAlert`, `messageText`, `informativeText`, `toolTip`, `stringValue`, `title`, `displayName`, `errorDescription`, `localizedDescription` and `description`. Include assignment-returned strings and non-Swift resources; a regex candidate count is not proof of completeness.

Acceptance should cover both distribution variants, fresh launch and existing documents, all menus and settings tabs, parameter/recipe/library searches in Chinese, error and empty states, accessibility labels, file permissions, import/export/rename/trash, historical undo, and remote-content fallback. Verify unchanged persistent IDs and recipe rendering, missing translation coverage, CJK clipping in AppKit row widths and compact controls, and Chinese IME composition in search and editable text fields. Use the repository's build-Mac-first test workflow and UI smoke scenarios; this inventory task itself performs no build or runtime verification.
