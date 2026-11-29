<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="logo/svg/lockup-horizontal-on-dark.svg">
    <img alt="lysosome" src="logo/svg/lockup-horizontal-on-light.svg" width="300">
  </picture>
</p>

<p align="center"><b>Brand assets, design tokens and guidelines for <a href="https://lysosome.dev">lysosome</a>,<br>the disk cleaner for the agentic coding era.</b></p>

<p align="center">
  <a href="BRAND.md">Guidelines</a> ·
  <a href="tokens/tokens.json">Tokens</a> ·
  <a href="logo/">Logo</a> ·
  <a href="social/">Social</a> ·
  <a href="terminal/">Terminal art</a> ·
  <a href="https://github.com/lysosome-dev/cli">CLI</a>
</p>

---

A lysosome is the cell's recycling organelle: it breaks down what the cell no longer needs.
The look comes from fluorescence microscopy. The page is a dark slide, the organelle is
stained red, and each safety tier has its own stain. Read [BRAND.md](BRAND.md) before
using anything here.

## Logo

| | On dark | On light | Mono |
|---|---|---|---|
| **Mark** | <img src="logo/svg/mark-on-dark.svg" width="56" alt="mark on dark"> | <img src="logo/svg/mark-on-light.svg" width="56" alt="mark on light"> | <img src="logo/svg/mark-mono-black.svg" width="56" alt="mark mono"> |
| **Horizontal** | <img src="logo/svg/lockup-horizontal-on-dark.svg" width="200" alt="horizontal lockup on dark"> | <img src="logo/svg/lockup-horizontal-on-light.svg" width="200" alt="horizontal lockup on light"> | <img src="logo/svg/lockup-horizontal-mono-black.svg" width="200" alt="horizontal lockup mono"> |
| **Stacked** | <img src="logo/svg/lockup-stacked-on-dark.svg" width="110" alt="stacked lockup on dark"> | <img src="logo/svg/lockup-stacked-on-light.svg" width="110" alt="stacked lockup on light"> | <img src="logo/svg/lockup-stacked-mono-black.svg" width="110" alt="stacked lockup mono"> |
| **Avatar / solid** | <img src="logo/png/avatar-500.png" width="96" alt="avatar"> | <img src="logo/svg/mark-solid.svg" width="56" alt="solid badge mark"> | |

The `on-dark` files are drawn for dark backgrounds and `on-light` for light ones, so they
can look washed out in the table on the other GitHub theme. All SVGs use outlined text (no
web fonts). PNGs from 16 to 1024 px are in [`logo/png/`](logo/png/).

## Color

| | Token | Dark | Light | |
|---|---|---|---|---|
| <img src="design/swatches/ff4d7e.svg" width="20" alt=""> | `color.stain` | `#ff4d7e` | `#d11d54` | the organelle, primary actions, links |
| <img src="design/swatches/6ef0b0.svg" width="20" alt=""> | `color.tier.regenerable` | `#6ef0b0` | `#0b8a57` | cheap to rebuild |
| <img src="design/swatches/ffc15e.svg" width="20" alt=""> | `color.tier.expensive` | `#ffc15e` | `#a35f00` | costly to get back |
| <img src="design/swatches/92a9ff.svg" width="20" alt=""> | `color.tier.review` | `#92a9ff` | `#3a57d1` | a human should look first |
| <img src="design/swatches/110d1a.svg" width="20" alt=""> | `color.bg` | `#110d1a` | `#f6f3fa` | the slide |
| <img src="design/swatches/eee8f7.svg" width="20" alt=""> | `color.ink` | `#eee8f7` | `#1b1426` | text |

Typefaces: **Bricolage Grotesque** (display, wordmark), **Instrument Sans** (body),
**JetBrains Mono** (commands, paths, numbers), all SIL OFL 1.1 and included in [`fonts/`](fonts/).

## Social

| File | Size | Use |
|---|---|---|
| [`social/repo-cli.png`](social/repo-cli.png) | 1280×640 | GitHub social preview for `cli` |
| [`social/repo-homebrew-tap.png`](social/repo-homebrew-tap.png) | 1280×640 | … for `homebrew-tap` |
| [`social/repo-brand.png`](social/repo-brand.png) | 1280×640 | … for `brand` |
| [`social/repo-generic.png`](social/repo-generic.png) | 1280×640 | any other repo, `.github` |
| [`social/banner-dark.png`](social/banner-dark.png), [`banner-light.png`](social/banner-light.png) | 2400×600 | org profile README banner (`<picture>`) |
| [`social/x-header.png`](social/x-header.png) | 1500×500 | X / Twitter header |
| [`social/og.png`](social/og.png) | 1200×630 | Open Graph link card |

<img src="social/repo-cli.png" width="49%" alt="cli social preview"> <img src="social/repo-brand.png" width="49%" alt="brand social preview">

<img src="social/banner-dark.png" alt="org banner">

## Terminal art

Real `lysosome scan` output, captured from a synthetic demo tree
([`terminal/render.sh`](terminal/render.sh)) and rendered to SVG with the brand terminal theme.

<img src="terminal/scan-dark.svg" width="720" alt="lysosome scan output">

`scan-hero-*.svg` (summary + worktrees, for README headers), `scan-*.svg` (worktrees +
projects), `scan-full-*.svg` (with the suggested cleanup commands), each in dark and light,
plus PNGs at 2×.

### Demo recording

[`terminal/demo-dark.cast`](terminal/demo-dark.cast) is a ~12 s
[asciicast v2](https://docs.asciinema.org/manual/asciicast/v2/) of a real `lysosome scan` followed by a real
`lysosome clean --yes` on the same synthetic tree: real output, real timing, the command typed is the command
run. It is the source for demo videos and ads (ad templates render it, for example with Remotion);
[`terminal/demo-dark.mp4`](terminal/demo-dark.mp4) is a preview. Recorded by
[`terminal/record-demo.sh`](terminal/record-demo.sh), which keeps everything inside a scratch folder (its own
`HOME` and Trash) and refuses to write a recording that still contains the scratch path or your user name.

### Full-machine scan (for ads)

`scan-full-system-{dark,light}.svg` / `.png` and `scan-full-system.ansi` (dark) come from
`lysosome scan ~/code ~/.worktrees` **without** `--no-system`, so the capture shows every
section: worktrees, project build output, **AI models** (Ollama, Hugging Face, LM Studio),
**Xcode**, **package caches** and **Docker**. It's made by
[`terminal/render-full-system.sh`](terminal/render-full-system.sh) on a synthetic home
([`make-demo-system.sh`](terminal/make-demo-system.sh) on top of `make-demo-tree.sh`).
The scan runs under `env -i`, with HOME set to the demo home and a PATH that holds only
`git` plus fake `docker`/`xcrun` tools that answer with synthetic data, so nothing from the
real machine can show up. Paths are rewritten to `/Users/dev`.

<img src="terminal/scan-full-system-dark.png" width="720" alt="lysosome scan of a whole developer machine: worktrees, AI models, Xcode, caches, Docker">

## Mac app screenshots

Dark theme, @2x PNG, in [`app-shots/`](app-shots/). They show the desktop app's real UI on
its built-in example data (synthetic: home is `/Users/me`, and the sidebar is labeled
`example`), at the app's own window sizes.

| File | Shows | Size |
|---|---|---|
| [`app-shots/popover-dark.png`](app-shots/popover-dark.png) | menu bar popover: disk gauge, free space, safe-to-reclaim total, Reclaim button | 760×1160 |
| [`app-shots/overview-dark.png`](app-shots/overview-dark.png) | main window overview: the slide, 257 GB safe to reclaim, tier totals, trial card | 2560×1680 |
| [`app-shots/worktrees-dark.png`](app-shots/worktrees-dark.png) | the labeled list: REMOVABLE / REVIEW worktrees per coding agent, unpushed and uncommitted work left alone | 2560×1680 |
| [`app-shots/models-dark.png`](app-shots/models-dark.png) | the model library: Ollama, Hugging Face, LM Studio, Whisper, simulator runtimes, with re-download cost | 2560×1680 |
| [`app-shots/caches-dark.png`](app-shots/caches-dark.png) | caches & tools | 2560×1680 |
| [`app-shots/caches-compact-dark.png`](app-shots/caches-compact-dark.png) | caches & tools in a narrow 960 px window, so name, size and safety pill sit close together for phone-width ads; secondary text a little brighter. Heading + five package-cache rows (pnpm to Homebrew): [x, y, w, h] = [0.271, 0.050, 0.682, 0.836] | 1920×1400 |
| [`app-shots/models-ai-dark.png`](app-shots/models-ai-dark.png) | the model library with the AI models filter and Largest sort: Ollama, Hugging Face and LM Studio by size, no runtimes or images | 2560×1680 |
| [`app-shots/overview-calm-dark.png`](app-shots/overview-calm-dark.png) | main window overview on a disk that isn't about to fill (`?calm`): no forecast banner, 257 GB safe to reclaim as the one "safe" number | 2560×1680 |

<img src="app-shots/popover-dark.png" width="190" alt="menu bar popover"> <img src="app-shots/worktrees-dark.png" width="520" alt="labeled worktree list">

Regenerate with [`app-shots/capture.mjs`](app-shots/capture.mjs), pointed at a local build of the
app's UI served outside the Tauri shell (any static server; the example data turns on by itself there):

```bash
node app-shots/capture.mjs http://localhost:4106/
```

## Brand file for tools

[`brand.json`](brand.json) is the whole brand in one flat file for tools such as ad and social templates: colors per theme
as hex, fonts with their files, logo paths, voice do/don't, naming, approved copy and the demo recording. It is
generated from `tokens/tokens.json` and [`tokens/voice.json`](tokens/voice.json) by `npm run brand`; CI checks
it is current and that every path in it exists.

## Tokens

[`tokens/tokens.json`](tokens/tokens.json) uses the W3C Design Tokens format; light-theme
values sit in `$extensions["dev.lysosome.modes"].light`. Generate CSS custom properties:

```bash
node scripts/build-tokens.mjs           # writes tokens/tokens.css (no dependencies)
node scripts/build-tokens.mjs --check   # CI: fail if tokens.css is stale
```

```css
@import "tokens/tokens.css";
.button { background: var(--ly-color-stain); color: var(--ly-color-stain-ink); border-radius: var(--ly-radius-pill); }
```

See [BRAND.md → Using the tokens](BRAND.md#using-the-tokens-in-other-repos) for how the
website and READMEs consume them.

## Regenerating

```bash
npm install && npx playwright install chromium     # once, for the PNG renders
pip install fonttools brotli uharfbuzz             # once, for outlining the wordmark
npm run tokens                                     # tokens.css
npm run logo                                       # logo/svg/*.svg + logo/png/*.png (needs rsvg-convert)
terminal/render.sh "$(which lysosome)" "$(mktemp -d)"   # terminal art (macOS)
terminal/record-demo.sh "$(which lysosome)" "$(mktemp -d)"   # demo-dark.cast + .mp4 (macOS; brew install agg)
npm run brand                                      # brand.json
terminal/render-full-system.sh "$(which lysosome)" "$(mktemp -d)"   # full-machine scan (macOS)
npm run render                                     # social/*.png, terminal/*.png
```

Sources: `scripts/build_logo.py` (logo geometry and wordmark outlining),
`design/social.html` (all social art, one template, variants by query string),
`scripts/ansi-to-svg.mjs` (terminal renderer).

## License

Assets: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Scripts: MIT. Fonts:
SIL OFL 1.1. "lysosome" and the lysosome logo are trademarks of lysosome.dev; don't use them
to imply endorsement. Details in [LICENSE](LICENSE).
