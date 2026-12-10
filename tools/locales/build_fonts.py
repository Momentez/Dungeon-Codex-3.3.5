#!/usr/bin/env python3
"""Build static TrueType subsets for the journal from the Google Fonts Noto families."""

import argparse
from pathlib import Path
import tempfile

from fontTools import subset
from fontTools.merge import Merger
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

ROOT = Path(__file__).resolve().parents[2]
LANGUAGE_FONTS = {'JournalSans': 'SC', 'JournalSansTC': 'TC'}


def static_font(path):
    font = TTFont(path, recalcTimestamp=False)
    if 'fvar' in font:
        instantiateVariableFont(font, {'wght': 400}, inplace=True, updateFontNames=True)
    return font


def keep_glyphs(font, glyphs):
    options = subset.Options()
    options.drop_tables += ['BASE', 'GDEF', 'GPOS', 'GSUB', 'STAT', 'VORG', 'vhea', 'vmtx']
    tool = subset.Subsetter(options=options)
    tool.populate(unicodes=glyphs)
    tool.subset(font)
    return font


def rename(font, font_name):
    family = font_name.replace('Sans', ' Sans').replace('TC', ' TC')
    names = {1: family, 2: 'Regular', 3: f'{font_name}-Regular;1.0', 4: family,
             6: f'{font_name}-Regular', 16: family, 17: 'Regular'}
    for record in font['name'].names:
        if record.nameID in names:
            record.string = names[record.nameID]
    font['name'].setName(f'Typeface subset derived from Noto Sans CJK. {family}.', 10, 3, 1, 0x409)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--sources', type=Path, required=True, help='NotoSansSC.ttf, NotoSansTC.ttf, NotoSansKR.ttf')
    parser.add_argument('--output', type=Path, default=ROOT / 'Assets' / 'Fonts')
    args = parser.parse_args()
    output = args.output
    output.mkdir(parents=True, exist_ok=True)
    # Keep entered Latin, Cyrillic and Korean text as well as shipped game terms.
    glyphs = set(range(32, 0x530)) | set(range(0x1100, 0x1200)) | set(range(0x3130, 0x3190))
    glyphs.update(range(0xac00, 0xd7a4))
    # Retain glyphs from the original release that later text changes no longer request.
    glyphs.update(map(ord, '♥写寫拾›'))
    paths = [*(ROOT / 'Locales').rglob('*.lua'), *(ROOT / 'UI').glob('*.lua'),
             ROOT / 'Database' / 'QuestReference.lua']
    for path in paths:
        glyphs.update(map(ord, path.read_text(encoding='utf-8')))
    with tempfile.TemporaryDirectory() as work_path:
        work = Path(work_path)
        for font_name, primary in LANGUAGE_FONTS.items():
            other = 'TC' if primary == 'SC' else 'SC'
            covered, sources = set(), []
            for region in (primary, other, 'KR'):
                original = static_font(args.sources / f'NotoSans{region}.ttf')
                if region == primary:
                    dates = original['head'].created, original['head'].modified
                selected = (glyphs & original.getBestCmap().keys()) - covered
                if selected:
                    path = work / f'{region}.ttf'
                    keep_glyphs(original, selected).save(path)
                    sources.append(str(path))
                    covered.update(selected)
            font = Merger().merge(sources)
            rename(font, font_name)
            # Merger sets the current time; keep the primary face's upstream dates instead.
            font['head'].created, font['head'].modified = dates
            font.recalcTimestamp = False
            font.save(output / f'{font_name}.ttf')
            absent = covered - font.getBestCmap().keys()
            if absent:
                raise ValueError(f'{font_name} lost {len(absent)} available glyphs')
            print(f'{font_name}: {len(font.getBestCmap())} glyph mappings')


if __name__ == '__main__':
    main()
