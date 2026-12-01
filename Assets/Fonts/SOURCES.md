# Journal Sans and Journal Sans TC

Both fonts are static TrueType subsets derived from Google Fonts' Noto Sans SC, TC, and KR at weight 400. Journal Sans uses SC Han forms. Journal Sans TC uses TC Han forms. Both include the text shipped in the Lua dictionaries, UI and quest reference, along with base Latin, Cyrillic and Hangul ranges. The build retains four previously shipped glyphs that no longer appear in those files. [SIL Open Font License 1.1](OFL-Noto-CJK.txt)

| Upstream source | SHA-256 |
| --- | --- |
| [NotoSansSC\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanssc) | `a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da` |
| [NotoSansTC\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanstc) | `864727d210d54f2537bbe23b3a839436c3992af72de9322af5270897246bd44f` |
| [NotoSansKR\[wght\].ttf](https://github.com/google/fonts/tree/main/ofl/notosanskr) | `194018e6b2b293a7964f037b25c0249ce1418bc9ab3c971060a03aa57861e252` |

Regenerate the fonts from the repository root with Python and `fonttools`. Put the three source files in the same directory under the names `NotoSansSC.ttf`, `NotoSansTC.ttf`, and `NotoSansKR.ttf`.

```sh
python3 tools/locales/build_fonts.py --sources /path/to/noto-fonts
```

The beta subsets contain 15,705 mapped characters each. Every one of the previous 15,670 mappings retains its outline and horizontal metrics. The update adds 32 Han characters and the three UI marks `•`, `‹` and `›`.

| Subset | Previous bytes | Current bytes | SHA-256 |
| --- | ---: | ---: | --- |
| Journal Sans | 3,593,968 | 3,603,940 | `10def8f8a6a07c2a836d68f159690eced19a455d6d07bf3d9fb17602672998ad` |
| Journal Sans TC | 3,615,272 | 3,625,392 | `e88797d24b8ec067d1b0c43d50d67c5792d003b7c42248dd9852188b652c7d04` |
