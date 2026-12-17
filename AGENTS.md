# css-features

`https://css.charmaweb.com`, remote `Karlito8888/css-features`, branch `main`. Project card:
`~/.omp/agent/bank/css-features.md`. Sibling of `~/Bureau/html` with the same mechanics
(sync, previews, showcases, deployment).

## Commands

```bash
vp run sync             # download the sources, rewrite data/features.json and data/sources.json
vp run validate [id...] # send showcase and reference examples (or the named ones) to the W3C Nu HTML Checker (network; by hand, not in CI; CHECKER=http://localhost:8888/?out=json targets a local vnu.jar)
vp run check-examples [id...] # headless Chrome check of the reference examples, contact sheets in /tmp/css-examples-check/ (EXAMPLES_DIR=<folder> checks drafts outside the repo)
bun scripts/preview.ts <id>   # one example as a standalone document in /tmp (Bun APIs, so bun, not vp run)
vp run dev              # http://localhost:4341
vp run gate             # astro check && vp check && astro build
vp run preview          # serve dist/ on 4341 (daemonized: `vpx astro preview stop`)
```

- `vp check` covers Oxfmt and Oxlint through `vite.config.ts`; `.astro` files are covered by
  `astro check` only.

## Data

- `scripts/sync.ts` is the only writer of `data/`; `src/data.ts` holds the types both sides share.
- `data/sources.json` changes on almost every run; the weekly `scripts/sync-pr.sh` (user timer
  `css-sync.timer`, Monday 06:00 UTC) opens a pull request only when `data/features.json` changes.
- Read `docs/agents/sync-rules.md` when changing the sync, feature ids, MDN matching or the
  Modern CSS definition.

## Showcases and examples

- Modern showcases live in `src/showcases/`, reference examples in `src/examples/`; the
  build fails when one never uses its feature's keys (`keyPattern` in `src/showcases.ts`).
  The contract they obey is in `.omp/RULES.md`.
- Read `docs/agents/examples.md` when writing or reviewing a showcase or example, or
  changing preview behaviour: it holds the file formats, the checks, the list of features
  that keep their MDN example, and the local Nu checker setup.

## Deployment

- Cloudflare Worker `css-features` in the `charmaweb11@gmail.com` account, deployed by
  Cloudflare Workers Builds on every push to `main` (build `vp run gate`, settings in the
  dashboard, Settings > Build).
- Preview frames are `srcdoc` documents and inherit the page's Content-Security-Policy
  (`public/_headers`): MDN examples load images, fonts, stylesheets and media from `https:`
  hosts, the paint() example a worklet from `https://mdn.github.io/houdini-examples/`, and
  `<base href="about:srcdoc">` needs `about:` in `base-uri`. An example loading a script from
  another host needs that host in `script-src`.

## Licences

Code MIT (`LICENSE`). Content quotes the W3C CSS specifications (W3C Software and Document
License) through webref and browser-specs (MIT), MDN prose (CC BY-SA 2.5), MDN code examples
and browser-compat-data (CC0), web-features (Apache 2.0); the site content is therefore
CC BY-SA 2.5, credited in the footer.
