# I18N-MIGRATION-TAIL

Completed the four owned files: LightroomSetupScreen.swift, LightroomImportModel.swift, LightroomImportProgressView.swift, and LightroomImportReviewView.swift. The translation delta is migration-tail-delta.json.

Setup Lines now localizes catalog discovery, source/place/detail text, preset and profile summaries, unreadable-folder explanations, completion summaries, and profile usage text. Recipe import results reuse localizedHeadline/localizedPlacement. ImportModel.status is localized only at its presentation accessor; the count/number helpers, activity records, screen tracking notes, serialized names and IDs stay canonical. Progress column labels and the review Details tail are localized. Catalog paths, recipe lists, look folders, profile folder storage names, user-authored names, and accessibility IDs remain unchanged.

Checks: swiftc -frontend -parse passed for all four files. Required mise SwiftFormat was attempted but NOT RUN because mise is unavailable. Xcode/build-Mac and UI runtime checks remain unavailable and require integration validation. No packages, catalogs, commits, or pushes were made.

Remaining exact boundaries: dynamic model.problem, Contents.unreadable(String), and externally supplied status.text remain as supplied. These can contain canonical provider/error prose and need a typed presentation error at their producers for full translation; this batch does not parse or rewrite arbitrary error strings. The report toggle is not present in LightroomImportReviewView.swift; its existing review accessibility identifier remains canonical. No roadmap/comparison capability row or rendering/performance behavior changed.


Final error closure: added LightroomCatalogError+Presentation.swift with typed presentation for noSuchFile, openInLightroom, notACatalog and unreadable. Setup projects known typed catalog errors at the catch. ImportModel retains canonical problem and logs while carrying a separate displayProblem through tracking Facts exclusively for screen display; the library-closed message and stopped-import wrapper are translated. Underlying SQLite and unknown error details remain verbatim. The earlier remaining-boundary note is superseded for these named cases. Canonical tracking.note and activity expressions remain unchanged.

Syntax parsing passed for the helper and three updated consumers. Required Tuist generation and SwiftFormat were attempted but NOT RUN because mise is missing. Integrator must regenerate the project for the added Swift file and run formatting/build/runtime checks on the build Mac.
