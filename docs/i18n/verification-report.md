# Localization verification evidence

The fixed baseline is `b91611e149beef23fc1953ffaf83ba2aab4823af`. Do not replace it with future HEAD: the modified parsers/search code may then be committed. The coordinator also confirmed initial `b1104556` has the same pre-change Naming/Search source. Exact compiled source/input SHA-256 hashes are recorded in `verification-evidence.json`.

## Actual checks

- Naming parser: 168 captured literal inputs plus token-limit/Chinese-payload cases, each in normal/as-you-type mode, produce 340 results. Current and pinned baseline canonical template descriptions, messages and character ranges match. Current assertions preserve Chinese payloads, suggestion behavior and equality/hash compatibility.
- SearchMatcher: 2,076 English query/term scores from canonical action titles match the baseline. Chinese two-character interior, exact/prefix, single-Han and mixed-script assertions pass.
- Query parser: 292 captured literal inputs in both modes produce 584 results. Current and baseline AST descriptions, messages and character ranges match. Chinese field payload/range and canonical equality/hash assertions pass. This compile used `-swift-version 6 -warnings-as-errors`.
- Sensor descriptor parser: three valid and twelve unknown/malformed cases pass, including singular/plural failures, unknown/Bayer descriptors, malformed counts and overflow.
- Python: validator duplicate/typed-placeholder/positional-reorder/escaped-percent cases, e2e module compilation/help, synthetic passing-report locale isolation, and Foundation's actual `-AppleLanguages '(zh-Hans)'` argument-domain parsing pass.

These are isolated CLT checks, not package/UI test runs. Naming compiles the exact three changed Naming source files with the complete unchanged QueryCalendar enum extracted from LibraryQuery+Description.swift. Query compiles exact Query.swift/Parser/Description, full IndexRecords.swift and PhotoOrientation.swift. Its dependency modules use real SupportedFormats/FocusStack/JSONValue files and complete unchanged PhotoFlag, ColorLabel, LabelColor, PhotoLocation, PhotoStack and XMPField declarations. No behavior was stubbed. Search's standalone baseline adds only `import Foundation` to the unchanged pinned source. Source preparations and captured harness inputs remain under `build/i18n`.

## Reproduce captured checks

Run from the repository root with the retained, hash-indexed inputs:

```sh
swiftc packages/RedlampLibrary/Sources/Naming/{NamingTemplate,NamingTemplateParser,NamingDateFormat}.swift build/i18n/naming-probe/Calendar.swift build/i18n/naming-probe/main.swift -D CURRENT -o build/i18n/naming-probe/current
swiftc build/i18n/naming-probe/baseline/{NamingTemplate,NamingTemplateParser,NamingDateFormat}.swift build/i18n/naming-probe/Calendar.swift build/i18n/naming-probe/main.swift -o build/i18n/naming-probe/baseline-run
build/i18n/naming-probe/current > build/i18n/naming-probe/current.json
build/i18n/naming-probe/baseline-run > build/i18n/naming-probe/baseline-run.json
cmp build/i18n/naming-probe/current.json build/i18n/naming-probe/baseline-run.json

swiftc packages/RedlampUI/Sources/Model/SearchMatcher.swift build/i18n/search-probe/main.swift -D CURRENT -o build/i18n/search-probe/current
swiftc build/i18n/search-probe/SearchMatcher.swift build/i18n/search-probe/main.swift -o build/i18n/search-probe/baseline-run
build/i18n/search-probe/current > build/i18n/search-probe/current.json
build/i18n/search-probe/baseline-run > build/i18n/search-probe/baseline-run.json
cmp build/i18n/search-probe/current.json build/i18n/search-probe/baseline-run.json

python3 build/i18n/query-probe/reproduce.py
swiftc packages/RedlampUI/Sources/Filmstrip/SensorDescriptionPresentation.swift build/i18n/sensor-probe/main.swift -o build/i18n/sensor-probe/run
build/i18n/sensor-probe/run
```

`query-probe/prepare.py` regenerates source excerpts and a new corpus from the tests, using the pinned commit for baseline Query files. For the exact captured 584-case check, reuse the retained main.swift matching its indexed hash. The original baseline copies come from the pinned commit, not future HEAD.

## Not run

Build-Mac-first targeted/full test attempts failed DNS resolution and then local workspace generation failed on missing mise. CLT also lacks the Testing module. SwiftFormat, Tuist/Xcode builds, String Catalog compilation, real framework-bundle resolution, complete English regression, dedicated zh-Hans smoke, visual layout and real Pinyin candidate-window behavior remain unverified. The marked-text tests use AppKit text-input APIs and do not establish a real input-method GUI run. No performance recordings or pixel/reference updates were made.
