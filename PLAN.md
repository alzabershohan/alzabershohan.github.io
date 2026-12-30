# PLAN — alzabershohan.github.io

A working plan, kept in the repo so we can check decisions off instead of re-arguing them.
Open decisions live in §7. Nothing here is built yet.

---

## 1. What the brief actually asks for

From `instructions.txt`, stripped of adjectives, the site must pass these tests:

| # | Test | How we prove it |
|---|------|-----------------|
| T1 | A stranger lands, understands who I am in under 10 seconds | One screen of Home: name, what I do, status, three doors |
| T2 | Nothing on the page makes someone think "what is this bullshit" | No filler, no icon soup, no decorative animation, no stock art. Every line is a fact or a specific reason |
| T3 | Anything a visitor wants is ≤2 clicks away | Nav is flat, every project and every section has its own URL |
| T4 | It shows competence, not claims of it | Case studies with real decisions and trade-offs, not "passionate developer" |
| T5 | It reads as *me*, not a template | The Vibe page: keyboards, pens, ThinkPads, IEMs, Linux, engines, old tech, films, tinkering |
| T6 | A visitor who likes it can hire me or buy from me without hunting | Contact page says what I take on, email is one click, copy button |
| T7 | It works for a crawler, a link preview and a screen reader | Real HTML at build time, not JS-injected content; unique title/description per page |

T2 and T5 are the whole personality of this project. T4 is the only thing that gets someone paid.

## 2. Why the current `index.html` needs replacing

It is competently written — the tokens, the a11y details, the reduced-motion handling are better than most portfolios. The problems are structural:

1. **The page is empty without JavaScript.** All content is injected from `SITE_DATA` at runtime. Crawlers that don't execute JS, and most link-preview bots, see nothing. The static `<meta>` tags describe content the body doesn't have.
2. **One file mixes four concerns**: content, style, behaviour, markup. Changing a film or a project means editing a string inside a JS object in the middle of the page.
3. **None of the brief's §1.0 is present.** Nothing about keyboards, ThinkPads, pens, IEMs, Linux, engines, VCRs, Fujifilm, films, tinkering, jvscholz. The site is a generic CS-student card. That was the point of the brief.
4. **A modal is not a case study.** "View details" opens 40 words. There is no page anyone can link to and say "look at this work."
5. **No path to conversion.** One email button, no statement of what I take on, no CV, no products.
6. **The tech marquee is decoration.** It reads as filler and repeats the same two facts eight times.

The current file is already in git history (`2f2538e`), so deleting it loses nothing.

## 3. The one idea that decides everything

> A quiet, well-kept notebook that happens to be a shop window.

- **Text is the design.** No hero image, no illustration library, no photographic background. Real photos only where a real object exists (your T480, a keeb, the desk) — and only if you want them.
- **One accent colour, hairlines instead of boxes, generous whitespace.** Structure comes from typography and rules, not cards and shadows.
- **Serif for display, monospace for labels and metadata.** The mono is the nod to terminals and ThinkPads; it also does real work by marking dates, tags and afterthoughts.
- **Restraint is the personality.** The "vibe" content is dry and specific ("X220 because the keyboard", "Cure — the sound design does the horror"), never "I'm passionate about retro tech."
- **Reads like jvscholz's site in spirit**: plain, confident, a bit dry, all substance, zero marketing gloss.

## 4. Site map

```
/                        Home      Who I am in one screen + three doors
/work/                   Work      The catalogue: 4–6 projects, one honest line each
/work/<slug>/            Case      One project: problem → what I built → decisions → links
/about/                  About     The short story, the route here, CV download
/vibe/                   Vibe      The shelf. This is the page people remember
/contact/                Contact   What I take on, email, copy button, socials
```

Reserved, not built yet: `/shop/` — real products (built keyboards, PCBs, prints, whatever actually exists). The nav slot stays empty until there is one real thing to sell. A "coming soon" shop is worse than no shop.

### Page-by-page

**Home** — Monogram, name, one line ("CS student in Dhaka. Backend in Java, terminals, and old hardware."), availability status, and three links: Work, Vibe, Contact. Optional: a four-item "now" strip (current keyboard, current distro, current film, current build). Nothing else.

**Work** — An ordered list, not a card grid. Each entry: title, one sentence of what it is, the honest part of my role, stack tags, year. If it's a team project, say which part was mine. That single habit is what makes a portfolio credible.

**Case study** — Fixed skeleton so pages are comparable and fast to write:
1. What it is (2 sentences)
2. The problem it solves
3. What I built, and exactly which part was mine
4. Two or three decisions with the trade-off I accepted
5. What I'd do differently
6. Links (repo, live), stack, dates

**About** — 200–300 words, first person, no bullet-point "skills". The route: Notre Dame College → DIU CSE → competitive programming → backend → tinkering. Then CV (PDF) and a line on what I'm looking for.

**Vibe** — see §5.

**Contact** — "What I'm open to" (internship, freelance backend, small hardware/automation jobs), email as text plus a copy button, GitHub/LinkedIn, and timezone/response expectation. No contact form: a static site's form needs a third party, and email is one click.

## 5. The Vibe page, content plan

Six sections, each a short list with a reason attached. Anchors: `/vibe/#desk`, `#old-tech`, `#linux`, `#films`, `#making`, `#influence`.

| Section | Content from the brief |
|---|---|
| **Desk** (current rotation) | Keyboard, pencil/pen, IEM, the T480 — model + one line on why it's still here. Wishlist: X220, X61, IBM buckling spring. |
| **Old tech** | VCR, CRT TV, audio setup, Fujifilm camera. One line each on what's interesting about it, not a spec sheet. |
| **Linux** | Distros lived in, current daily driver, what I break on purpose. Plain text list. |
| **Films** | Two columns, the two tastes named honestly: *quiet* — Perfect Days, Drive My Car, Paterson, Microhabitat, Intouchables. *No plot armour* — Incendies, Cure, Oldboy, The Wailing, Parasite, Mother. A reason on 3–4 entries only. One line on wanting to watch them on a real VCR/CRT. |
| **Making from scraps** | What I've actually built and repaired. Photos welcome here — this is where the one image budget goes. |
| **Influence** | jvscholz, one line on what I take from him (plainness, substance over polish). |

Rule for writing this page: every bullet is a fact or a specific reason. If a line could belong to any CS student's site, delete it.

## 6. Technology and file tree

**Chosen approach:** build-free multi-file static site. Plain HTML, plain CSS, two classic scripts. No npm, no framework, no build, no third-party scripts, no web fonts.

Why: nothing is installed on this machine (no Node, no Python), GitHub Pages serves the repo root directly, and "reviewable" is the actual requirement. What you open is what ships. Cost: nav and footer markup repeat across ~7 files; mitigated by comment markers so search/replace is trivial.

```
/
├── index.html                  Home
├── work/index.html             Work index
├── work/synapse/index.html     Case study: payments network (Java bank service)
├── work/problem-journal/index.html   Case study: CP write-up journal
├── about/index.html
├── vibe/index.html
├── contact/index.html
│
├── assets/css/
│   ├── tokens.css              Colours, spacing scale, type scale, radii, easings. Edit here first
│   ├── base.css                Reset, element defaults, focus rings, link styles
│   ├── layout.css              Page width, section rhythm, header/footer shell
│   ├── components.css          Buttons, tags, lists, tables, the small bits reused on 3+ pages
│   ├── pages.css               Per-page oddities only (home hero, case study sections)
│   └── print.css               One-page clean print of a case study / CV
├── assets/js/
│   ├── theme.js                Light/dark toggle, remembers choice, respects OS
│   └── copy-email.js           Copy-to-clipboard with a fallback path
│                               (no nav.js and no clock.js — see D5 and §11)
├── assets/img/                 Only real photographs. Empty until you supply them
├── assets/cv/al-zaber-shohan-cv.pdf
├── favicon.png                Tab icon (face crop)
├── apple-touch-icon.png       iOS home screen icon
├── sitemap.xml                 Hand-written, 5 URLs
├── robots.txt
├── .nojekyll                   Stops Pages running Jekyll over the CSS
└── docs/ARCHITECTURE.md        The tree above + "where do I change X" table
```

Every file starts with the same header, so the file explains itself:

```css
/* =========================================================================
   FILE: assets/css/tokens.css
   WHY:  the single source of truth for colour, spacing and type scale.
         Nothing in this stylesheet draws anything.
   USED BY: linked by every page, first in the cascade
   EDIT WHEN: a colour, a size or a rhythm feels wrong anywhere on the site.
   ========================================================================= */
```

**How modules are split** — by role, not by page:
CSS is one concern per file, no nesting deeper than a single level, custom properties only, no preprocessor. Target under ~150 lines per file.
JS is one job per file, written as a classic script (not an ES module, so that opening a page straight from disk still works), and every feature is an enhancement — with JS off, all content, all links and all navigation still work. The nav wraps onto a second row instead of hiding behind a menu button, which is why there is no `nav.js`. Theme falls back to the OS preference.

**Budgets** (checkable): initial page weight under 60 KB, zero web fonts, zero third-party requests, no layout shift, keyboard-operable end to end, AA contrast in both themes, one `<h1>` per page.

**SEO**: unique `<title>` and description per page, canonical, OG/Twitter per page, Person + CreativeWork JSON-LD on the case studies, sitemap, robots.

## 7. Decisions

Resolved on 2026-12-30. Everything below is what gets built; the reasoning that
led here is in §3–§6.

| # | Decision | Taken |
|---|---|---|
| D1 | Stack | **Build-free static.** Plain HTML, plain CSS, classic scripts. No npm, no framework, no build step. Rationale in `docs/ARCHITECTURE.md` §1. |
| D2 | Page scope | **Five pages + a case study per project.** Home, Work, Vibe, About, Contact. Shop reserved, not built. |
| D3 | Vibe organisation | **One page, six sections with anchors** (`/vibe/#desk`, `#old-tech`, `#linux`, `#films`, `#making`, `#influence`). |
| D4 | Visual direction | **Paper editorial.** Warm paper, printer's ink, one oxblood accent, serif display, monospace labels, hairlines. |
| D5 | Dhaka clock | **Dropped.** It was motion that carried no information. |
| D6 | Old `index.html` | **Replaced.** It is recoverable at commit `2f2538e`. |
| D7 | Photographs | **Real ones only.** The Home portrait is live: `assets/profile.jpg`, 720×720 square, 52 KB, generated from the untouched original by `tools/resize-photo.ps1`. Next: the desk and the builds, in Vibe. |

## 8. Build order

**Phase 0 — foundations.** `tokens.css`, `base.css`, `layout.css`, header/footer shell, the Home page only. Ship it. This is the design; everything else is content.

**Phase 1 — Work.** `work/index.html` with the two real projects, then one case study (`synapse`) written properly. One is enough to prove the format.

**Phase 2 — Vibe.** The page that carries the personality. Needs your input on the gear and film reasons.

**Phase 3 — About + Contact + CV.** Contact page, copy-email, socials, PDF.

**Phase 4 — finish.** Remaining case studies, `sitemap.xml`, `robots.txt`, OG images, `docs/ARCHITECTURE.md`, print stylesheet.

**Phase 5 — later.** `/shop/` when something is actually for sale. Any real blog only if the CP journal proves it'll be updated.

## 9. Non-goals

No blog engine, no CMS, no dark-pattern newsletter popup, no "scroll to explore", no animated gradient blobs, no testimonials, no skill percentage bars, no framework, no client-side router, no analytics beyond a decision to add none.

## 10. Open questions for you (not blocking the plan)

- Real project list: what besides Synapse and the Problem Analysis Journal is worth a case study? Any course/lab work with something interesting in it?
- CV PDF: do you have one, or should the About page just offer email for now?
- Photos: do you own/have access to decent shots of the desk, the T480, a keyboard build?
- Products: is there anything you'd genuinely sell soon (a build, a PCB, a print, a service like "I'll rebuild your ThinkPad")? If yes, `/shop/` moves from Phase 5 to Phase 2.

## 11. Status

**Version 0.1** — first published build: the structure, the design and the
information architecture are settled. The wording of the entries is not.

**Phase 0 — done (2026-12-30).** The design, the shell, and all five pages, so
that no nav link is dead and the whole thing is reviewable in one pass.

| Item | State |
|---|---|
| `tokens.css`, `base.css`, `layout.css`, `components.css`, `pages.css`, `print.css` | written |
| `theme.js`, `copy-email.js` | written; both enhancements only |
| Home | written |
| Work index (2 projects) | written; case-study pages still to come |
| Vibe (6 sections) | drafted from `instructions.txt` — needs Zaber's own reasons |
| About | written; CV sentence until the PDF exists |
| Contact | written; copy button reads the address from the mailto link |
| `favicon.png`, `apple-touch-icon.png`, `.nojekyll`, `robots.txt`, `sitemap.xml`, `docs/ARCHITECTURE.md` | written |
| Old single-file `index.html` | replaced (recoverable at `2f2538e`) |

Still open, in the order the plan asks for them:

1. **Rewrite the entry copy.** The Work and Vibe descriptions are my words, not
   Zaber's, and they read thin in places. Every line needs a real reason under
   it or it goes. This is the biggest quality gap in 0.1.
2. Case study `/work/synapse/` — the format is specified in `docs/ARCHITECTURE.md` §4.
3. Vibe page: replace my draft reasons with yours; name your actual keyboard, pen, IEM, distro, and the builds worth photographing.
4. About: drop in the CV PDF when it exists.
5. A third project, if there is one worth showing.
6. Decide whether `/shop/` is real. If nothing is for sale, it stays out.

**Phase 0.1 — fixes (2026-12-30).**

- Internal links now name their file (`work/index.html`, never `work/`). A folder
  link makes the browser — or any server without directory-index rules — show a
  bare file listing instead of the page. Named files work from disk and from
  Pages alike; the trade-off is an `index.html` visible in the URL bar.
- The Home hero carries the portrait as a circle, larger, text left and image
  right at 15rem, stacked above the name at 9.5rem below 34rem.
- The 2277×2830 / 607 KB original became a 720×720 square / 52 KB crop via
  `tools/resize-photo.ps1`. The original is kept as `assets/profile-source.jpg`.
- The tab and home-screen icons are the whole photograph scaled down (`favicon.png`,
  `apple-touch-icon.png`, both from `tools/make-favicon.ps1`, fitted rather than
  cropped), replacing the AZ monogram SVG.
