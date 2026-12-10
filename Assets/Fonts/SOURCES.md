# Journal Sans and Journal Sans TC

Both fonts are static TrueType subsets derived from Google Fonts' Noto Sans SC, TC, and KR at weight 400. Journal Sans uses SC Han forms. Journal Sans TC uses TC Han forms. Both include the text shipped in the Lua dictionaries, UI and quest reference, along with base Latin, Cyrillic and Hangul ranges. The build retains previously shipped glyphs even when the current text no longer uses them. [SIL Open Font License 1.1](OFL-Noto-CJK.txt)

| Upstream source | SHA-256 |
| --- | --- |
| [NotoSansSC\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanssc) | `a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da` |
| [NotoSansTC\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanstc) | `864727d210d54f2537bbe23b3a839436c3992af72de9322af5270897246bd44f` |
| [NotoSansKR\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanskr) | `194018e6b2b293a7964f037b25c0249ce1418bc9ab3c971060a03aa57861e252` |

Regenerate the fonts from the repository root with Python and `fonttools`. Put the three source files in the same directory under the names `NotoSansSC.ttf`, `NotoSansTC.ttf`, and `NotoSansKR.ttf`.

```sh
python3 tools/locales/build_fonts.py --sources /path/to/noto-fonts
```

The first beta brought each subset to 15,705 mapped characters. The loot update adds 38 Han characters required by localized item names, for 15,743 mappings per font. All 15,705 existing glyphs retain their outlines and horizontal metrics, including `•`, `‹` and `›`.

The shipped subsets were generated with fontTools 4.61.1. The generator uses the primary source font's creation and modification dates so repeat builds produce identical bytes.

| Subset | Previous bytes | Current bytes | SHA-256 |
| --- | ---: | ---: | --- |
| Journal Sans | 3,603,940 | 3,618,772 | `fb7701798b9ea04b02254a69291a4483f1bfffe12ec20514dc573ccbc9764495` |
| Journal Sans TC | 3,625,392 | 3,640,300 | `16ced7d18ab7a61b06a185dda9308813b788e2ae9f38315c8fa67efd2c4b3a05` |
