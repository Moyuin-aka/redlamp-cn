#!/usr/bin/env python3
"""Check non-interpolated explicit localization keys using Swift's literal parser.

This complements catalog validation. Dynamic keys, implicit SwiftUI localization,
and user-visible strings that have not been localized still require source audit.
"""

import json
from pathlib import Path
import re
import subprocess
import sys


def main():
    root = Path(__file__).resolve().parents[1]
    pattern = re.compile(
        r'String\(\s*localized:\s*(""".*?"""|"(?:\\.|[^"\\])*")'
        r'(?:\s*,\s*defaultValue:\s*(?:""".*?"""|"(?:\\.|[^"\\])*"))?'
        r'\s*,\s*table:\s*"([^"\n]+)"', re.DOTALL
    )
    rows = []
    code = ["import Foundation", "var values: [String] = []"]
    for tree in (root / "apps", root / "packages"):
        for path in sorted(tree.glob("*/Sources/**/*.swift")):
            source = path.read_text()
            for match in pattern.finditer(source):
                literal, table = match.groups()
                if "\\(" in literal:
                    continue
                line = source.count("\n", 0, match.start()) + 1
                rows.append((str(path.relative_to(root)), line, table))
                code.append(f"values.append({literal})")
    code.append("print(String(data: try JSONEncoder().encode(values), encoding: .utf8)!)")
    folder = root / "build" / "i18n"
    folder.mkdir(parents=True, exist_ok=True)
    probe = folder / "literal-keys.swift"
    probe.write_text("\n".join(code) + "\n")
    result = subprocess.run(["swift", str(probe)], text=True, capture_output=True)
    if result.returncode:
        print(result.stderr, file=sys.stderr)
        return result.returncode
    values = json.loads(result.stdout)
    catalogs = {}
    for path in root.glob("packages/*/Resources/*.xcstrings"):
        catalogs.setdefault(path.stem, set()).update(json.loads(path.read_text())["strings"])
    failures = []
    for (path, line, table), value in zip(rows, values, strict=True):
        if value not in catalogs.get(table, set()):
            failures.append({"path": path, "line": line, "table": table, "key": value})
    (folder / "missing-literal-keys.json").write_text(
        json.dumps(failures, ensure_ascii=False, indent=2) + "\n"
    )
    for failure in failures:
        print(f"{failure['path']}:{failure['line']}: {failure['table']}: {failure['key']!r}")
    print(f"Native Swift literal check: {len(rows)} calls, {len(failures)} missing keys. "
          "Interpolations and overall source coverage are not checked.")
    return bool(failures)


if __name__ == "__main__":
    sys.exit(main())
