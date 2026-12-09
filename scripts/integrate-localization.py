#!/usr/bin/env python3
"""Merge reviewed translation batches into an existing catalog by exact source key."""

import argparse
import importlib.util
import json
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("catalog", type=Path)
    parser.add_argument("batches", nargs="+", type=Path)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    spec = importlib.util.spec_from_file_location(
        "catalog_checks", Path(__file__).with_name("check-localization.py")
    )
    checks = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(checks)
    catalog = json.loads(args.catalog.read_text(), object_pairs_hook=checks.unique_object)
    translations = {}
    for batch in args.batches:
        data = json.loads(batch.read_text(), object_pairs_hook=checks.unique_object)
        if isinstance(data, dict):
            data = [
                {"key": key, "translation": value}
                for key, value in data.get(args.catalog.stem, {}).items()
            ]
        for row in data:
            if row.get("table", args.catalog.stem) != args.catalog.stem:
                continue
            if row.get("doNotTranslate") or row.get("needsRewrite"):
                continue
            key, value = row["key"], row.get("translation")
            if key not in catalog["strings"]:
                continue
            if not isinstance(value, str) or not value.strip():
                raise ValueError(f"{batch}: empty translation for {key!r}")
            source = catalog["strings"][key].get("localizations", {}).get("en", {}).get("stringUnit", {}).get("value", key)
            if checks.placeholders(source) != checks.placeholders(value):
                raise ValueError(f"{batch}: placeholder mismatch for {key!r}")
            if checks.placeholders(source) and checks.has_unescaped_percent(value):
                raise ValueError(f"{batch}: unescaped literal percent for {key!r}")
            if key in translations and translations[key] != value:
                raise ValueError(f"Conflicting translations for {key!r}")
            translations[key] = value
    for key, value in translations.items():
        catalog["strings"][key].setdefault("localizations", {})["zh-Hans"] = {
            "stringUnit": {"state": "translated", "value": value}
        }
    missing = [
        key for key, entry in catalog["strings"].items()
        if "zh-Hans" not in entry.get("localizations", {})
    ]
    if not args.dry_run:
        temporary = args.catalog.with_name("." + args.catalog.name + ".tmp")
        temporary.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n")
        temporary.replace(args.catalog)
    print(f"{args.catalog}: {len(translations)} merged, {len(missing)} still missing"
          + (" (dry run)" if args.dry_run else ""))


if __name__ == "__main__":
    main()
