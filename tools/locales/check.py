#!/usr/bin/env python3
"""Check Lua interface dictionaries and list coverage before English fallback."""

import argparse
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
LOCALES = ('enUS', 'frFR', 'deDE', 'esES', 'ruRU', 'zhCN', 'zhTW', 'koKR', 'ptBR')
QUOTED = r'"(?:[^"\\]|\\.)*"'
ROW = re.compile(rf'\[({QUOTED})\]\s*=\s*({QUOTED}),\s*(?:--.*)?$')
USE = re.compile(rf'\bL\[\s*({QUOTED})\s*\]')
PLACEHOLDER = re.compile(r'%(?:%|[-+ #0]*\d*(?:\.\d+)?[cdiouxXeEfgGqs]|\d+\$[a-zA-Z])')


def load_dictionary(path):
    dictionary, issues = {}, []
    header = f'JournalDeDonjon:RegisterLocale("{path.stem}", {{'
    lines = [(number, line.strip()) for number, line in enumerate(path.read_text(encoding='utf-8').splitlines(), 1)
             if line.strip() and not line.lstrip().startswith('--')]
    if len(lines) < 2 or lines[0][1] != header or lines[-1][1] != '})':
        return {}, [f'{path.name}: expected a single RegisterLocale call for {path.stem}']
    for number, line in lines[1:-1]:
        match = ROW.fullmatch(line)
        location = f'{path.name}:{number}'
        if not match:
            issues.append(f'{location}: expected ["key"] = "translation",')
            continue
        try:
            key, value = (json.loads(literal) for literal in match.groups())
        except json.JSONDecodeError as error:
            issues.append(f'{location}: {error.msg}')
            continue
        if key in dictionary:
            issues.append(f'{location}: duplicate key {key!r}')
        if not key.strip() or not value.strip() or '\ufffd' in value:
            issues.append(f'{location}: empty or corrupt string')
        dictionary[key] = value
    return dictionary, issues


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, default=ROOT)
    args = parser.parse_args()
    root = args.root
    locales = {path.stem: path for path in (root / 'Locales').glob('*.lua') if re.fullmatch(r'[a-z]{2}[A-Z]{2}', path.stem)}
    errors = [f'{name}: dictionary file missing' for name in LOCALES if name not in locales]
    dictionaries = {}
    for name, path in sorted(locales.items()):
        dictionaries[name], issues = load_dictionary(path)
        errors.extend(issues)
    base = dictionaries.get('enUS', {})
    files = [root / 'Core.lua', root / 'Locales' / 'Localization.lua', *(root / 'UI').glob('*.lua')]
    for path in files:
        text = path.read_text(encoding='utf-8')
        for match in USE.finditer(text):
            key = json.loads(match[1])
            if key not in base:
                line = text.count('\n', 0, match.start()) + 1
                errors.append(f'{path.relative_to(root)}:{line}: missing enUS key {key!r}')
    for name, dictionary in dictionaries.items():
        missing = sorted(base.keys() - dictionary.keys())
        extra = sorted(dictionary.keys() - base.keys())
        valid = len(base) - len(missing)
        percent = f'{100 * valid / len(base):.1f}%' if base else 'n/a'
        print(f'{name}: {valid}/{len(base)} UI keys ({percent})')
        errors.extend(f'{name}: missing key {key!r}' for key in missing)
        errors.extend(f'{name}: key has no enUS source {key!r}' for key in extra)
        for key in sorted(base.keys() & dictionary.keys()):
            expected = PLACEHOLDER.findall(base[key])
            found = PLACEHOLDER.findall(dictionary[key])
            if found != expected or any('$' in token for token in found):
                errors.append(f'{name}: {key!r} has placeholders {found}, expected {expected}')
    for error in errors:
        print(error, file=sys.stderr)
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main())
