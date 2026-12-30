# How this site is built

Five pages, one stylesheet per concern, two small scripts, no build step. This
file exists so that six months from now you can open any single file, read its
header comment, and know why it is there.

Read this once, then use the tables in §3 and §4 as the map.

---

## 1. Why there is no build step

The site is published by GitHub Pages straight from `main`. Nothing runs between
what is in this repository and what a visitor receives. That has consequences,
and they are worth naming honestly:

| Cost of no build step | How it is handled |
|---|---|
| The header and footer markup is repeated in all five pages | Each copy is wrapped in a loud comment naming the other files. Editing a nav link is five small edits, or one search-and-replace |
| The copyright year is written out by hand | One line per footer, changed each January |
| `sitemap.xml` is maintained manually | Five URLs, changed only when a page is added |
| No shared layouts, no markdown | Case studies are written in HTML, which is also why they read carefully |

Two rules of thumb that keep it manageable:

- **Anything repeated in the three CSS files is already shared.** Only markup is duplicated.
- **If a change needs to happen in more than five places, that is the signal to
  reconsider a generator** — not before.

`assets/js/theme.js` is loaded in `<head>` **without** `defer`, on purpose: it
must set the theme before the first paint or the page flashes white-then-dark.
It is under 3 KB from the same origin. Everything else is deferred.

Scripts are plain classic scripts, not ES modules. Modules are blocked by CORS
when you open an HTML file directly from disk, and there is no local server on
this machine — so classic scripts keep `file://` preview working.

---

## 2. The tree

```
/
├── index.html                     Home — who I am in one screen
├── work/index.html                The catalogue, one entry per project
├── about/index.html               The longer answer: what I do, route, what I want
├── vibe/index.html                The personal half: desk, old tech, Linux, films, making
├── contact/index.html             Hire me / email / copy button
│
├── assets/css/
│   ├── tokens.css                 All values: colour, type, space, width. Draws nothing
│   ├── base.css                   Reset + default look of headings, links, prose lists
│   ├── layout.css                 Page shell, vertical rhythm, site header and footer
│   ├── components.css             Reusable pieces: buttons, entries, tags, kv, timeline, films
│   ├── pages.css                  Rules that belong to one page only (Home hero, Contact block)
│   └── print.css                  media="print" — clean black-on-white, URLs shown
│
├── assets/js/
│   ├── theme.js                   Light/dark, remembered, applied before first paint
│   └── copy-email.js              Contact page only: copies the address from the mailto link
│
├── assets/profile.jpg             Home avatar. 720x720 square, 52 KB. Generated, do not hand-edit
├── assets/profile-source.jpg      The untouched original from the phone, 2277x2830
├── assets/cv/                     (create when the CV PDF exists)
│
├── favicon.png                    64x64 tab icon: the whole photo, scaled down
├── apple-touch-icon.png           180x180 for the iOS home screen
├── tools/resize-photo.ps1         How the avatar is made, so it is reproducible
├── tools/make-favicon.ps1         How the two icons are made
├── sitemap.xml                    Hand-kept list of the five URLs
├── robots.txt                     Everything public, points at the sitemap
├── .nojekyll                      Stops Pages running Jekyll over the CSS
├── PLAN.md                        The plan and the decisions behind it
└── docs/ARCHITECTURE.md           This file
```

**Stylesheet order matters.** Every page links them in this order: tokens →
base → layout → components → pages → print. Later files override earlier ones.
Moving `base.css` after `components.css` would break the design.

---

## 3. Where do I change X?

| I want to change… | File | Notes |
|---|---|---|
| A colour, a spacing step, the reading width, the font stack | `assets/css/tokens.css` | One change, whole site follows |
| Headings, paragraph behaviour, link underlines, focus rings, prose bullets | `assets/css/base.css` | |
| Page width, the gap between blocks, the sticky header, the footer | `assets/css/layout.css` | |
| Buttons, nav, the theme button, entries, tags, key/value lists, films, the email row | `assets/css/components.css` | |
| The Home hero, the Work intro line, Vibe section spacing, the Contact block | `assets/css/pages.css` | Only if it affects one page |
| A nav link (Work / Vibe / About / Contact) | the header block in all five `index.html` files | Search for `SITE HEADER` |
| The footer, or the copyright year | the footer block in all five pages | Search for `SITE FOOTER` |
| The email address | the `mailto:` links (five footers + Contact + About) and `data-contact-email` | The copy button reads the address from that link, so it is never written twice |
| Add a project | `work/index.html` — copy one `<article class="entry">` | Add a matching entry on `index.html` only if it is one of the two or three best |
| Add a film | `vibe/index.html`, section `#films` | Title, year, and a reason only if you have a real one |
| Add a page | Copy a folder (`about/` is the simplest), fix the `../` paths, then add it to the nav in all five pages **and** to `sitemap.xml` | |
| Replace the site icon | Run `tools/make-favicon.ps1` after changing `assets/profile-source.jpg`; it writes both `favicon.png` and `apple-touch-icon.png` | The whole photo is fitted, not cropped: paper bars fill the sides so nothing is lost |
| Replace the profile photo | Put the new original at `assets/profile-source.jpg`, run `tools/resize-photo.ps1`, then fix `width`/`height` in `index.html` and nudge the three crop constants at the top of the script if the face sits elsewhere | Never hand-edit `assets/profile.jpg`; it is generated |
| Change the theme colours only | `[data-theme="dark"]` block at the bottom of `tokens.css` | |

---

## 4. How to add a case study

The plan calls for `/work/<slug>/` pages. When you write the first one:

1. `mkdir work/synapse`, then copy `work/index.html` into it as a starting point.
2. Paths need one more `../` — `../../assets/css/...`, `../../favicon.png`, and
   the nav becomes `../../work/index.html`, `../../vibe/index.html`, and so on.
   The brand link goes to `../../index.html`.
3. Fix the `<head>`: its own `<title>`, description, canonical URL and `og:url`.
4. Replace `main` with the case-study skeleton, in this order, because a reader
   wants these answers in this order:
   - What it is (two sentences)
   - The problem it solves
   - What I built, and exactly which part was mine
   - Two or three decisions, with the trade-off I accepted
   - What I would do differently
   - Links, stack, dates
5. In `work/index.html`, point that entry's `<h2>` at `synapse/` instead of GitHub.
6. Add the URL to `sitemap.xml`.
7. Check it prints: `Ctrl+P` should give clean text, with URLs visible.

---

## 5. Conventions

- **Every file starts with a header block**: `FILE`, `WHY`, `LOADED`/`USED BY`,
  and `EDIT WHEN`. If a block of code does not fit in that description, it
  probably belongs in another file.
- **One concern per file.** `layout.css` positions, `components.css` styles,
  `pages.css` holds the exceptions. A rule goes in `pages.css` only if exactly
  one page needs it.
- **Values come from `tokens.css`.** No hard-coded `#hex` or `px` gap in the
  other stylesheets. If a value is missing from tokens, add it there.
- **HTML comments explain *why*, not *what*.** `<!-- SELECTED WORK: two entries
  only, this is a window not a list -->` is useful; `<!-- section -->` is not.
- **No JavaScript needed to read the site.** Content, navigation and links all
  work with JS off. `theme.js` and `copy-email.js` only add convenience.
- **One `<h1>` per page**, headings in order, every section labelled with
  `aria-labelledby`, one `aria-current="page"` in the nav.
- **Relative paths everywhere** (`../assets/...`), never `/assets/...`, so that
  opening a file directly from disk still works.
- **Always name the file, never the folder.** Link `work/index.html`, not `work/`.
  A folder link relies on the server serving the directory index; opened from
  disk, or on a server without that rule, it shows a bare file listing instead
  of the page. On GitHub Pages both work, so this costs nothing and removes the
  failure mode entirely.

---

## 6. Budgets

| Thing | Target | Where it stands |
|---|---|---|
| Page weight, Home | under 110 KB | **83 KB measured**: 30.6 KB HTML+CSS+JS, 52 KB for the one photograph |
| Page weight, other pages | under 40 KB | 29 KB, no images |
| Requests | under 10 | **9**: one HTML, six stylesheets, one script, one icon (+1 image on Home) |
| Third-party requests | 0 | 0 |
| Web fonts | 0 | 0 |
| Images | hand-optimised, sized to display | one photo, 720x720 square at quality 82. Full resolution is not served |
| JavaScript | enhancement only | 1 file on every page, 1 extra on Contact |
| Contrast | AA or better both themes | stated per colour in `tokens.css` |
| Keyboard | fully operable | skip link, visible focus rings, no traps |

The budget is deliberately generous for one real photograph and tight for
everything else. If a second image is ever added, it needs the same treatment:
resized, then measured.

The CSS is intentionally not minified: on this site, a readable stylesheet is
worth more than 9 KB of transfer.

---

## 7. What is deliberately not here

No framework, no Tailwind, no bundler, no client-side router, no CMS, no
analytics, no cookie banner, no newsletter form, no animations beyond a colour
transition, no stock photography, no skill bars, no testimonial carousel.

If one of those is ever added, it needs a reason written into `PLAN.md` first —
that is what the plan is for.
