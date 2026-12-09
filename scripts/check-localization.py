#!/usr/bin/env python3
"""Validate checked-in String Catalogs; this does not prove UI source coverage."""
import argparse
from collections import Counter
import json
from pathlib import Path
import re
import sys


class DuplicateKey(ValueError):
    pass


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise DuplicateKey(f"duplicate JSON key {key!r}")
        result[key] = value
    return result


# Keep length modifiers: %lld and %d are not interchangeable for native interpolation.
# Native localization interpolation does not emit a space flag. Excluding it
# avoids reading literal prose such as "0 % paints them solid" as a %p argument.
PLACEHOLDER = re.compile(r"%(?:(\d+)\$)?[-+#0]*(?:\d+|\*)?(?:\.(?:\d+|\*))?(hh|ll|[hljztL])?([@diuoxXfFeEgGaAcCsSp])")


def placeholders(value):
    value = value.replace('%%', '')
    result = []
    for ordinal, match in enumerate(PLACEHOLDER.finditer(value), 1):
        result.append((int(match.group(1) or ordinal), (match.group(2) or '') + match.group(3)))
    return Counter(result)


def has_unescaped_percent(value):
    index = 0
    while index < len(value):
        if value[index] != '%':
            index += 1
        elif value.startswith('%%', index):
            index += 2
        elif match := PLACEHOLDER.match(value, index):
            index = match.end()
        else:
            return True
    return False


def units(node):
    if isinstance(node, dict):
        if 'stringUnit' in node:
            yield node['stringUnit']
        for key, value in node.items():
            if key != 'stringUnit':
                yield from units(value)
    elif isinstance(node, list):
        for value in node:
            yield from units(value)


def validate(path):
    errors = []
    try:
        catalog = json.loads(path.read_text(), object_pairs_hook=unique_object)
    except (ValueError, OSError) as error:
        return [f'{path}: {error}'], 0
    if catalog.get('sourceLanguage') != 'en':
        errors.append(f'{path}: sourceLanguage must be en')
    for key, entry in catalog.get('strings', {}).items():
        if not key.strip():
            errors.append(f'{path}: empty source key')
        if entry.get('shouldTranslate') is False:
            continue
        source = entry.get('localizations', {}).get('en', {}).get('stringUnit', {}).get('value', key)
        if placeholders(key) and placeholders(key) != placeholders(source):
            errors.append(f'{path}: {key!r}: English source placeholder mismatch')
        for language in ('en', 'zh-Hans'):
            translated = list(units(entry.get('localizations', {}).get(language, {})))
            if not translated:
                errors.append(f'{path}: {key!r}: missing {language} translation')
            for unit in translated:
                value = unit.get('value', '')
                if not value.strip():
                    errors.append(f'{path}: {key!r}: empty {language} translation')
                if unit.get('state') != 'translated':
                    errors.append(f'{path}: {key!r}: {language} state is not translated')
                if placeholders(source) != placeholders(value):
                    errors.append(f'{path}: {key!r}: {language} placeholder mismatch: {value!r}')
                if placeholders(source) and has_unescaped_percent(value):
                    errors.append(f'{path}: {key!r}: {language} has an unescaped literal percent')
    return errors, len(catalog.get('strings', {}))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('paths', nargs='*', type=Path)
    parser.add_argument('--source-report', type=Path, help='Write unresolved direct UI literal candidates to JSON; heuristic, not exhaustive.')
    args = parser.parse_args()
    paths = args.paths or sorted(Path('.').glob('**/*.xcstrings'))
    errors, count = [], 0
    for path in paths:
        found, entries = validate(path)
        errors.extend(found)
        count += entries
    if args.source_report:
        candidates = []
        patterns = [
            re.compile(r'(?:\b(?:Text|Button|Label|TextField|SecureField|LabeledContent|Section|Menu|CommandMenu|Toggle|Picker|Window)|\.help|\.accessibilityLabel|\.accessibilityHint|\.setAccessibilityLabel)\(\s*"([^"\n]+)"'),
            re.compile(r'\b(?:NSMenuItem|NSButton)\(\s*title:\s*"([^"\n]+)"'),
            re.compile(r'\bNSTextField\(\s*(?:labelWithString|string):\s*"([^"\n]+)"'),
            re.compile(r'\.(?:messageText|informativeText|toolTip)\s*=\s*"([^"\n]+)"'),
        ]
        for base in (Path('apps/RedlampMac/Sources'), Path('packages/RedlampUI/Sources')):
            for source in sorted(base.rglob('*.swift')):
                for number, line in enumerate(source.read_text().splitlines(), 1):
                    if line.lstrip().startswith('//'):
                        continue
                    for pattern in patterns:
                        for match in pattern.finditer(line):
                            candidates.append({'path': str(source), 'line': number, 'literal': match.group(1)})
        args.source_report.write_text(json.dumps({'scope': 'Heuristic direct UI literals; excludes dynamic labels and manual bundle lookups. Each candidate needs review.', 'candidates': candidates}, ensure_ascii=False, indent=2) + '\n')
        print(f'Source audit: {len(candidates)} unresolved direct literal candidates written to {args.source_report}.')
    for error in errors:
        print(error, file=sys.stderr)
    print(f'Catalog validation: {len(paths)} catalogs, {count} entries, {len(errors)} errors. Source coverage is not checked.')
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main())
