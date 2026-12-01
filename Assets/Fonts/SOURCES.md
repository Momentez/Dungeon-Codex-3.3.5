# Journal Sans and Journal Sans TC

Both fonts are static TrueType subsets derived from Google Fonts' Noto Sans SC, TC, and KR at weight 400. Journal Sans uses SC Han forms. Journal Sans TC uses TC Han forms. Both include the Korean glyphs used by the language picker and journal. The font builder includes the text shipped in the Lua dictionaries along with base Latin, Cyrillic, and Hangul ranges. [SIL Open Font License 1.1](OFL-Noto-CJK.txt)

| Upstream source | SHA-256 |
| --- | --- |
| [NotoSansSC\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanssc) | `a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da` |
| [NotoSansTC\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanstc) | `864727d210d54f2537bbe23b3a839436c3992af72de9322af5270897246bd44f` |
| [NotoSansKR\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanskr) | `194018e6b2b293a7964f037b25c0249ce1418bc9ab3c971060a03aa57861e252` |

Regenerate the fonts from the repository root with Python and `fonttools`. Put the three source files in the same directory under the names `NotoSansSC.ttf`, `NotoSansTC.ttf`, and `NotoSansKR.ttf`.

```sh
python3 tools/locales/build_fonts.py --sources /path/to/noto-fonts
```
