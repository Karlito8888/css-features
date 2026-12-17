# Sync rules

How `scripts/sync.ts` builds `data/features.json`. Open this file before changing the sync,
the feature ids, the MDN matching or the Modern CSS definition.

## Sources

| Source | Used for |
|---|---|
| `@webref/css` (W3C webref) | every feature with name, spec URL, syntax, prose, property definition table, longhands, legacy aliases, at-rule descriptors, `for` scopes |
| `web-specs` (W3C browser-specs) | the module a feature belongs to: series shortname, title, Editor's Draft URL, release status |
| `github.com/mdn/content` (sparse clone of `files/en-us/web/css/reference`) | MDN summary (first paragraph) and example: the `interactive-example` fences with their `interactive-example-choice` value blocks, else the first `## Examples` subsection with HTML and CSS |
| npm `@mdn/browser-compat-data` (BCD) | deprecated / experimental / standard-track flags, first supported version, browser release dates |
| npm `web-features` | Baseline status of each feature, and the named features of the Modern CSS gallery |

## Rules the sync applies

- A module is a spec series (`css-grid`, `css-anchor-position`), sorted by title. Every
  feature webref lists is kept, except types without an MDN page or a BCD entry (grammar
  productions such as `<]-token>`). Entries without a BCD key are badged "Not in any browser
  yet", except legacy aliases (`-webkit-align-items`...), which browsers ship but BCD files
  under the standard name (`shipped` in `src/data.ts`).
- Feature ids: properties keep their name (`--*` is `custom-properties`, a leading `-` becomes
  `prefix-`); other kinds get a prefix (`at-container`, `sel-has`,
  `sel-pseudo-element-before`, `fn-calc`, `type-color`). A function defined for several
  scopes, or a selector with a functional form (`::cue` and `::cue()`), is one feature whose
  syntax lists each form.
- MDN pages are matched by name (`short-title` or the first code span of the title), else by
  the BCD key the sync guesses from the name. Names collide across kinds (the `width`
  property and media feature, the `font-family` property and descriptor), so for properties,
  at-rules and selectors a page matched by name counts only when its BCD key is of that kind.
  `cssxref` macros in summaries link to the MDN page of the named feature when it exists.
- Modern CSS (`data.modern`): a web-features feature filed under the CSS group tree or
  naming at least one `css.*` compat key, not discouraged, that either reached Baseline
  (`baseline_low_date`) in `MODERN_SINCE` or later, or is still limited but had an engine
  first ship one of its keys in that period (BCD release dates). `since` is that date and
  sorts the gallery. `keys` are the reference features its compat keys name (a value-level
  key such as `css.properties.text-wrap.balance` maps to `text-wrap`); `exampleOf` is the
  first key with an MDN example, shown when no showcase is written.
 - `data/sources.json` changes on almost every run (package versions, MDN commit); the
   weekly `scripts/sync-pr.sh` opens a pull request only when `data/features.json` changes.
