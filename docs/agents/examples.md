# Showcases and reference examples

Open this file before writing or reviewing a showcase, a reference example, or a preview
frame behaviour.

## Previews

- Previews are sandboxed `srcdoc` iframes (no `allow-same-origin`), mounted near the
  viewport and sized by a `postMessage` tagged with the example id (`src/scripts/examples.ts`).
- MDN examples get the base styles of MDN's own play runner (`mdn/dex`,
  `cloud-function/src/internal/play`): a 300 px centered stage for choice examples, a plain
  document otherwise.
- A choice is applied through a `MessagePort`: declarations as inline style on
  `#example-element`, a choice holding `{` as the content of a style element. Choices this
  browser cannot parse (`CSS.supports`, or a rule the parser drops) are marked.
- `src/standalone-document.ts` holds the showcase and written-example skins and builds the
  standalone documents (`scripts/example-files.ts` reads both folders).

## Modern showcases

- A showcase is `src/showcases/<web-features id>.html` plus optional `.css` and `.js`, loaded
  by `src/showcases.ts`. The build fails when it uses none of its feature's reference keys
  (`keyPattern`: `name:` for a property, `@name`, the selector text, `name(` for a function);
  the keys it uses are solid chips under the demo, the others dashed.
- Every showcase says inside the frame, through `@supports not (...)`, when the browser lacks
  the feature.
- `vp run validate` checks showcase HTML with the Nu checker. CSS messages are printed and
  tolerated (the checker's CSS parser lags behind modern CSS), as is its one rejection of the
  `interestfor` attribute (Chrome ships it; whatwg/html#11006 is still open).
- A feature without a showcase shows the reference example of its first key that has a
  written one, else the MDN example of its first documented key.

## Reference examples

- Files: `src/examples/<feature id>.html` (the demonstrated element is `#example-element`),
  optional `.css`, optional `.txt` with the value choices (one per blank-line separated
  paragraph), loaded by `src/examples.ts`. The skin is `src/standalone-document.ts`, which
  follows the site theme through `light-dark()`; the bar says "Written for this site".
- The build fails when an example never writes its feature (`keyPattern`). A feature without
  one keeps its MDN example.
- `vp run check-examples` runs headless Chrome at 330 and 900 px, light and dark: no page
  error, no horizontal overflow, every supported choice changes the computed style
  (declared properties, or for rule blocks every element against no choice). Rule blocks
  whose selector cannot match a still frame (`:hover`, `:focus`, `::selection`, media states,
  `@page`...) are listed rather than failed, and their example says in the frame what to do.
- Every feature a browser ships and a still frame can show has a written example, except:
  features that need JavaScript (`:state()`, `::highlight()`, `:fullscreen`, `paint()`), a
  real media track (`:seeking`, `:past`...), a running view transition or navigation (the
  `::view-transition*` family, `:navigation-source`), WebXR (`:xr-overlay`) or paged media
  (`string()`...); features removed from browsers (`background-repeat-x`) or shipped only
  under another name (`line-clamp`, `fit-tolerance`); `::interest-button`, which Chrome 157
  parses but draws only behind the experimental web platform features flag; and legacy
  aliases, whose banner links the standard property and its example. Those keep MDN's example
  if any.
- Write examples from a facts extract of `data/features.json` plus the BCD node each
  feature's `compat` names, never from memory; a second agent reviews each batch on the
  contact sheets before it ships.
- Validate against a local Nu checker (`java -cp vnu.jar nu.validator.servlet.Main 8888`,
  release asset of validator/validator, then `CHECKER=http://localhost:8888/?out=json`): the
  public one rate-limits a batch into timeouts.
