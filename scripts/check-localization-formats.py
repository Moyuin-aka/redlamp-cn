#!/usr/bin/env python3
"""Exercise translated format strings with Foundation; this does not build the app or compile catalogs."""

import importlib.util
import json
from pathlib import Path
import subprocess
import sys


def main():
    root = Path(__file__).resolve().parents[1]
    spec = importlib.util.spec_from_file_location("checks", root / "scripts/check-localization.py")
    checks = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(checks)
    rows = []
    for path in sorted(root.glob("packages/*/Resources/*.xcstrings")):
        for key, entry in json.loads(path.read_text())["strings"].items():
            languages = entry.get("localizations", {})
            source = languages.get("en", {}).get("stringUnit", {}).get("value", key)
            signature = checks.placeholders(source)
            if not signature:
                continue
            slots = {}
            for (index, kind), count in signature.items():
                if kind not in {"@", "lld", "f", "lf"}:
                    raise ValueError(f"{path}:{key}: unsupported probe type {kind}")
                if index in slots and slots[index][0] != kind:
                    raise ValueError(f"{path}:{key}: conflicting types for argument {index}")
                slots[index] = (kind, count)
            if set(slots) != set(range(1, max(slots) + 1)):
                raise ValueError(f"{path}:{key}: non-contiguous arguments")
            for language in ("en", "zh-Hans"):
                value = languages.get(language, {}).get("stringUnit", {}).get("value")
                if value is None:
                    raise ValueError(f"{path}:{key}: missing {language}")
                if checks.placeholders(value) != signature or checks.has_unescaped_percent(value):
                    raise ValueError(f"{path}:{key}: invalid {language} format")
                rows.append({
                    "table": path.stem, "key": key, "language": language, "format": value,
                    "types": [slots[i][0] for i in sorted(slots)],
                    "counts": [slots[i][1] for i in sorted(slots)],
                })
    folder = root / "build/i18n/format-probe"
    folder.mkdir(parents=True, exist_ok=True)
    inputs = folder / "formats.json"
    inputs.write_text(json.dumps(rows, ensure_ascii=False) + "\n")
    probe = folder / "main.swift"
    probe.write_text(r'''
import Foundation

struct Entry: Decodable {
    let table: String
    let key: String
    let language: String
    let format: String
    let types: [String]
    let counts: [Int]
}

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let entries = try JSONDecoder().decode([Entry].self, from: Data(contentsOf: url))
var failures: [[String: String]] = []
for entry in entries {
    var arguments: [CVarArg] = []
    for (index, kind) in entry.types.enumerated() {
        switch kind {
        case "@": arguments.append("__L10N_ARG_\(index + 1)__")
        case "lld": arguments.append(Int64(10001 + index))
        case "f", "lf": arguments.append(Double(10001 + index) + 0.125)
        default: fatalError("Unsupported probe type")
        }
    }
    let locale = Locale(identifier: entry.language == "en" ? "en_US" : "zh_Hans_CN")
    let rendered = String(format: entry.format, locale: locale, arguments: arguments)
    for (index, kind) in entry.types.enumerated() where kind == "@" {
        let marker = "__L10N_ARG_\(index + 1)__"
        let found = rendered.components(separatedBy: marker).count - 1
        if found != entry.counts[index] {
            failures.append([
                "table": entry.table, "key": entry.key, "language": entry.language,
                "error": "Argument \(index + 1) rendered \(found) times, expected \(entry.counts[index])",
            ])
        }
    }
}
let output: [String: Any] = ["formatExecutions": entries.count, "failures": failures]
let encoded = try JSONSerialization.data(withJSONObject: output, options: [.sortedKeys])
print(String(decoding: encoded, as: UTF8.self))
exit(failures.isEmpty ? 0 : 1)
'''.lstrip())
    result = subprocess.run(["swift", str(probe), str(inputs)], capture_output=True, text=True)
    (folder / "result.json").write_text(result.stdout)
    if result.stderr:
        print(result.stderr, file=sys.stderr)
    print(result.stdout.strip())
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
