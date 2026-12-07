# Changes to the tool

A log of changes to how Chalkline works or looks (code, styles, settings), as opposed to lesson content. AI assistants add an entry here whenever they change a tool file (see "Changing the tool" in `CLAUDE.md`); you can add entries by hand too.

**Why it matters:** this is design feedback. Send this file to John now and then: useful changes may be built into Chalkline for every teacher.

Newest entries first.

<!-- Entries go below this line. Copy this template:

## 2026-12-06: Visible "Style" button that remembers the slide theme
- **Asked for:** "There's still no style button to use to set the slide theme."
- **Why:** the colour-scheme palette was a faint icon, only on the teacher site, hidden under the clock, and forgot the choice on reload.
- **Changed:** `_extensions/chalkline/scheme-picker.html`: labelled "Style" button above the clock; "Every slide" choices are remembered for the deck in this browser; new "Keep for all decks" makes a choice the default for every deck; Reset clears this deck's choice and the all-decks default. `_extensions/chalkline/filter.lua`: the palette shows on the student site too (still off with `palette: false`).
- **Who it helps:** probably every Chalkline course (teachers who present from the public site).
- **AI assistant:** Claude

## YYYY-MM-DD: short title
- **Asked for:** what the teacher wanted, in their words if they gave them.
- **Why:** the reason they gave, or "not given".
- **Changed:** each file and what changed in it.
- **Who it helps:** this course only, or probably every Chalkline course.
- **AI assistant:** which one made the change.
-->

## 2026-12-07: On-screen slide buttons (back, overview, next)
- **Asked for:** "Add functional slide buttons that advance slides (arrow key functions) as well as a central overview button (O function)".
- **Why:** not given.
- **Changed:** new `_extensions/chalkline/slide-nav.html`: three round buttons at the bottom centre of every deck: back (same as ←), overview (same as O), next (same as →). The bouncing ↓ and the timer's small box move up to sit above them. Hidden in PDFs, speaker-view previews and the All slides pictures. `_extensions/chalkline/filter.lua`: adds it to every deck; `slide-nav: false` turns it off.
- **Who it helps:** probably every Chalkline course (classroom touchscreens, clickers, students on phones).
- **AI assistant:** Claude

## 2026-12-06: Hide Unit 2 too; fix where the page-button cleanup runs
- **Asked for:** "Also hide unit 2 on the live site from students/families." Then: the live Unit 1 "should no longer be called "DRAFT" and the one that is hidden can be renamed to "OLD"".
- **Why:** not given.
- **Changed:** `_extensions/chalkline/scripts/student_site.py` (the post-render step that actually runs): drops previous/next page buttons and `<link rel=prev/next>` that point at a removed teachers-only page. `scripts/student_site.py` is back to how it was (the earlier entry put this change in that unused copy by mistake). Content only: every page in `course/units/02-classical-mediterranean/` and `course/summatives/02-unit-2-summative/` is `audience: [teacher]`; the Unit 1 index titles are renamed (folder names kept, so links still work).
- **Who it helps:** probably every Chalkline course.
- **AI assistant:** Claude

## 2026-12-06: Hide a whole unit from the student site
- **Asked for:** "keep the "(Draft)" folder on the live chalkline while deleting the current "Unit 1: Ancient River Civilizations" as it is now redundant." Nate then chose "Hide Unit 1 only" (keep its files).
- **Why:** Unit 1 (Draft) is now the real Unit 1; the old Unit 1 still has 14 items Draft doesn't, so its files stay for teachers.
- **Changed:** `_extensions/chalkline/scripts/catalog.py`: a unit whose `index.qmd` has `audience: [teacher]` is left out of the student site's units, overview and packets (the teacher site keeps it). `scripts/student_site.py`: after a student render, previous/next page buttons that point at a removed teachers-only page are dropped. Every page in `course/units/01-ancient-river-civilizations/` is now `audience: [teacher]`.
- **Who it helps:** probably every Chalkline course (retiring or drafting a unit without deleting it).
- **AI assistant:** Claude

## 2026-12-06: Picture pop-out, slide fit, John's slide styles, slide formatting pass
- **Asked for:** "Also add John's styling and also double check the formatting of slides, add a pop out function for images (so that they can be enlarged in an overlay over the slide text, such that their pane can be better fit into slide text so there isn't as much overflow)"
- **Why:** 65 of 145 slides in the 9 G6 decks ran past the bottom of the 1050 × 700 canvas (some by half a slide), and a row of vocab cards ran off the right edge.
- **Changed:**
  - `_extensions/chalkline/picture-popout.html` (new): click any slide picture to see it large in an overlay; click, ✕ or Esc closes it. `picture-popout: false` turns it off for a deck, `{.no-popout}` for one picture.
  - `_extensions/chalkline/slide-fit.html` (new): a slide that runs past the bottom gets smaller pictures and text in turns (pictures only while that helps; text to 75% at most) when it is shown, in slide PDFs too. `slide-fit: false` / `{.no-fit}` turn it off.
  - `_extensions/chalkline/filter.lua`: includes both on every slide deck.
  - `brand/revealjs.scss`: John's official-deck pieces from upstream v1.0.1 (G6's contrast rules kept); vocab card rows wrap, five to a row.
  - `_quarto.yml`: slides load `brand/themes/official.scss` (the official Mingwan style, picked per deck with `slide-scheme: official` or from the palette); the emblem is copied into the site.
  - `CLAUDE.md`: the image rule mentions the pop-out and slide fit.
  - Slide PDFs (the backups next to each deck): `brand/revealjs.scss` no longer turns every slide's text white in the PDF (the dark-slide rule only follows the slide on screen), and `scripts/slides_pdf.py` waits for the slide fit, which also gives a fitted slide one page instead of spilling onto a second.
  - Content: 9 long slides split into "(continued · 续)" slides, nothing cut (Egypt 6, Unit 1 review 1, draft Mesopotamia 1, plus the Egypt exit ticket and vocab cards on their own slides).
- **Who it helps:** probably every Chalkline course (the pop-out and slide fit).
- **AI assistant:** Claude

## 2026-12-06: Faster publishing with the build cache
- **Asked for:** "I do want the faster publishing, but I don't want to disrupt current files on local/live."
- **Why:** each publish rebuilt every slide PDF and slide picture, even for decks that didn't change.
- **Changed:** `.github/workflows/publish.yml`: keeps `.chalkline-cache` between GitHub builds (actions/cache) and sets `CHALKLINE_CACHE` for the student-site build, as upstream Chalkline v1.0.1 does. Builds on a computer are unchanged (the cache is off unless that variable is set).
- **Who it helps:** this course; upstream already has it.
- **AI assistant:** Claude

## 2026-12-06: Merge the conflict-free part of upstream Chalkline v1.0.1
- **Asked for:** "Merge the updates that don't cause conflicts then create a table with changes that I should manually approve."
- **Why:** bring G6 up to date with John's Chalkline (insufficientdoubt/project-chalkline, v1.0.1, 10 Nov 2026) after an audit; G6 was at the 29 Oct 2026 tool.
- **Changed:**
  - `_extensions/chalkline/`: every new upstream file (the guide with the Template Library and example units, packet kit files, live boards, Routines, mood check-ins, frames, vocab gallery, slide overview labels, scheme picker, zoom, build cache, `update.py`) and every upstream update to files G6 had not changed (PDF viewer, games, styles, schemes, toolbox, `blocks.lua`, `chalkline.py`, …).
  - Merged with G6's own changes, both kept: `shortcodes.lua`, `typst-template.typ`, `slide_pictures.py`, `vocab_terms.py` (clean merges); `filter.lua` (Routines added to G6's toolbox list); `catalog.py` (upstream packet code plus G6's summatives, test-unit groups and teacher-folder drafts).
  - Packet kit held back: `classic-pdf: true` in `_quarto.yml` keeps every G6 PDF in the old layout (`typst-show.typ` and the table hook in `filter.lua` check it); `course/guide/_metadata.yml` turns it off for the guide only. `scripts/packets.py` stays G6's version (plus `vocab/` copied into the build folder).
  - `_extension.yml`: upstream's, but G6 keeps the `slide-style` filter; version 1.0.1 with a note not to run `chalkline.py update`.
  - `_quarto-teacher.yml`: "How to use Chalkline" (`auto: course/guide`) in the sidebar. `.gitignore`: the generated guide copy and build cache. `scripts/student_copies.py`: skips the guide.
  - Not merged, waiting for approval: `countdown.html`, `brand/revealjs.scss`, `_quarto.yml`/`_quarto-student.yml` upstream changes, `.github/workflows/publish.yml`, `vocab/config.js`, `vocab/schema.yaml`, `brand/README.md`, the upstream deletions (slide-style experiment, `style.js`, a logo licence) and the VS Code "Update Chalkline" task.
- **Who it helps:** this course (it tracks upstream Chalkline).
- **AI assistant:** Claude

## 2026-12-04: Publish `layout: pdf` support ahead of the Egypt work
- **Asked for:** "Push the recent updates to Indus to G6 Chalkline (live)", only the Indus commits.
- **Why:** the Indus G6 handout uses `layout: pdf`. Without it, its printable PDF had a blank title page and the site header/footer over the packet pages.
- **Changed:** `_extensions/chalkline/typst/typst-template.typ` and `_extensions/chalkline/scripts/packets.py`: the same `layout: pdf` hunks as the local Antigravity commit 8a9a043 (full-bleed embedded PDFs, no extra chapter heading in packets), published on their own.
- **Who it helps:** probably every Chalkline course.
- **AI assistant:** Claude

## 2026-11-26: Full Screen Pop-Out Button in Packet Overlay & PDF Viewer Popup
- **Asked for:** "Can a full screen pop out button be added to the packet overlay?"
- **Why:** To let teachers pop out the currently selected packet from the `P`-key sidebar directly into a full-screen interactive PDF viewer (with pens, zoom, page navigation, and new-tab pop-out).
- **Changed:**
  - `_extensions/chalkline/toolbox/tools/packet.js` — added a `⛶ Full screen` button (`.ct-packet-full`) in the Packet sidebar header that opens the selected packet directly in the full-screen PDF viewer popup.
  - `_extensions/chalkline/pdf-viewer/pdf-viewer.js`, `_extensions/chalkline/pdf-viewer/pdf-viewer.css` — added `window.PdfViewer.openPopup(url, title, n, fullscreen)`, a `⛶` full-screen button in the gallery bar, a `⛶` full-screen toggle button and `↗` pop-out-in-new-tab button in the popup header, and `.pdfv-popup.pdfv-fullscreen` styling above toolbox sidebars (`z-index: 99950`).
  - `_extensions/chalkline/down-arrow.html` — added `setupVerticalSubslides()` so any slide tagged `{.subslide}` automatically nests vertically underneath the preceding slide and displays the bouncing `↓` down-arrow button.
- **Who it helps:** Probably every Chalkline course.
- **AI assistant:** Antigravity

## 2026-11-25: Slide Annotation Tool (`Annotate` / Key `A`) Matching Packet Annotations
- **Asked for:** "Create a tool for annotating slides similar to the annotation tool for the packets."
- **Why:** To allow teachers to draw, highlight, type text, erase, undo, and clear annotations directly on Reveal.js slides with the same floating pen bar and per-slide persistence as the PDF packet viewer.
- **Changed:**
  - `_extensions/chalkline/toolbox/tools/annotate.js` — new classroom toolbox tool (`Annotate`, shortcut `A`) with Hand (drawing off), Red/Blue/Green/Black pens, Highlighter, Text tool (`T`), Eraser, Undo, and Clear, rendering onto a high-DPI canvas locked to `.reveal .slides` (`1050×700`) and saved per slide in `localStorage`.
  - `_extensions/chalkline/filter.lua`, `_extensions/chalkline/toolbox/toolbox.js` — registered `annotate.js` in the classroom toolbox (`This unit` menu group, next to `Vocab` and `Packet`) and connected `"Reset for the next class…"` to clear slide pen marks.
- **Who it helps:** Probably every Chalkline course.
- **AI assistant:** Antigravity

## 2026-11-23: Closeable Slide Countdown Timer & Per-Document Packet Overlay Selector
- **Asked for:** "Check the packet attachment, the ancient egypt (most recent g6 version) does not show up in the overlay. Furthermore, I want the ability to close the built in timer."
- **Why:** In multi-lesson units, the P-key Packet overlay only showed the combined unit packet starting at Page 1 (Mesopotamia) with no way to jump directly to or select the Ancient Egypt Reading Booklet & Activity Packet; and the built-in `{{< timer N >}}` slide widget had no close/dismiss button.
- **Changed:**
  - `_extensions/chalkline/countdown.html` — added a `✕` Close button (`.cd-close-btn`) in the timer header that stops and dismisses the timer (leaving a small `⏱ Show Timer` chip to reopen it if needed, or press `T`).
  - `_extensions/chalkline/scripts/catalog.py`, `_extensions/chalkline/filter.lua`, `_extensions/chalkline/toolbox/tools/packet.js` — exported each unit's individual printable chapters (`title` + `pdf`) into `packets.json` and `#chalkline-course`, added a document selector dropdown inside the P-key Packet sidebar, and auto-selected the matching lesson packet for the current slide deck (e.g., opening `Ancient Egypt Reading Booklet & Activity Packet` automatically on Egypt slides).
  - `_extensions/chalkline/typst/typst-template.typ`, `_extensions/chalkline/scripts/packets.py` — added `layout: pdf` support so external PDFs embedded with `{{< pdf "..." >}}` render full-bleed (`margin: 0pt, header: none, footer: none`) without extra Typst title banners or extra chapter-heading pages in unit packets.
- **Who it helps:** Probably every Chalkline course.
- **AI assistant:** Antigravity

## 2026-11-02: Slide Design Constraints & Image Layout Clamping (1050x700 Canvas)
- **Asked for:** "Enact those 4 constraints."
- **Why:** To eliminate vertical overflow, image blowouts, dark-on-dark contrast failures, and broken slide layouts across all slide decks created or edited by AI assistants.
- **Changed:**
  - `brand/revealjs.scss` — added strict media height clamps (`img:not(.stretch):not(.r-stretch) { max-height: 280px; object-fit: contain; }`, `.column img { max-height: 270px; }`), and compact slide padding for callouts and cards.
  - `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` — codified the 4 Slide Design Constraints into the assistant SOP (1050×700 virtual canvas budget, vertical item budget of max 4-5 items per slide, strict image height constraints, native Quarto layout syntax, and high-contrast color rules).
- **Who it helps:** All teachers and students viewing or designing Chalkline slides.
- **AI assistant:** Antigravity (Gemini)

## 2026-11-01: Draggable & Persistent Slide Timers, High-Contrast Slide Rules, and Slide Style Editor Function
- **Asked for:** "Double check the G6 Chalkline for formatting issues, some slides have poor contrast between text and backgrounds, timers are awkwardly placed (make it such that prebuilt timers can be moved around the slide and follow to other slides if needed). Also pull from John's Chalkline (https://insufficientdoubt.github.io/project-chalkline/course/units/00-start-here/slide-style-slides.html#/schools-of-thought) and push the slide style editor function."
- **Why:** To eliminate text-background contrast issues on dark slides, prevent timers from breaking slide layouts by making them compact, draggable, and capable of following across slides during teacher presentation, and enable John's live Slide Style Editor function for experimenting with slide layouts, looks, and color schemes.
- **Changed:**
  - `_extensions/chalkline/countdown.html` — redesigned the countdown timer into a compact, elegant draggable card with grip handle, 📌 Follow across slides mode, ⤢ Float / ⤓ Dock toggles, and viewport clamping so teachers can reposition timers anywhere on screen and keep them ticking as they switch slides.
  - `brand/revealjs.scss` — expanded dark slide contrast rules to target all `data-background-color` dark sections, `.has-dark-background`, and `.section-slide`, enforcing pure white text, warm golden amber bold highlights (`#ffb347`), luminous turquoise subtitles (`#2de2d6`), and white callout/card backgrounds with dark navy text.
  - `_extensions/chalkline/toolbox/tools/style.js` — enabled `menu: true` so the Slide Style panel can be opened from the Classroom Toolbox (W menu) as well as the top-right corner on styled slides.
  - `course/units/00-start-here/slide-style-slides.qmd` & `slide-style-teacher.css` — placed John's complete Slide Style experiment deck, custom CSS schemes (`bamboo`, `scroll`), and 10 historical images matching John's exact URL path (`course/units/00-start-here/slide-style-slides.html#/schools-of-thought`) with `audience: [teacher, student]` for live student and teacher site deployment.
  - `_quarto-teacher.yml` — registered Slide Style Editor under Teachers Only.
- **Who it helps:** Every Chalkline course using countdown timers and styled slide decks.
- **AI assistant:** Antigravity (Gemini)


## 2026-11-01: Roll out G7/8 tool updates to G6 Chalkline (unified `_extensions/chalkline`, All Slides wall, Bilingual switch, Slide Kit, Review Games & Classroom Toolbox)
- **Asked for:** "Roll out the updates that have been made to the G7/8 Chalkline to the G6 Chalkline"
- **Why:** To bring the Grade 6 course up to date with the latest unified Chalkline architecture (`_extensions/chalkline`, `chalkline.py` CLI, All Slides wall, bilingual language toggle, Slide Kit layouts and brand schemes, review games, and classroom toolbox) while preserving Grade 6 MYP Year 1 rubrics, scaffolded materials, and site identity.
- **Changed:**
  - `_extensions/chalkline/` & `chalkline.py` (replaces legacy `_extensions/classroom/`, `_extensions/pdf-viewer/`, `brand/typst/`, `brand/fonts/print/`, `brand/type-colors.html`) — installed unified Chalkline extension, including bilingual toggle (`[English | 中文]{.bi}`), Slide Kit layout tokens, color schemes (`night`, `sky`, `lagoon`, `sunrise`), slide wall, review games, and Classroom Toolbox.
  - `_quarto.yml`, `_quarto-teacher.yml`, `_quarto-student.yml`, `all-slides.qmd`, `families.qmd`, `index.qmd`, `course/review-games.qmd`, `course/play.qmd` — configured `project: type: chalkline`, `school: "Mingwan School"`, `student-site: "https://levinnate-design.github.io/levin_chalkline_g6/"`, All Slides wall, Review Games, Play at Home, and For Families pages while preserving Grade 6 titles.
  - `course/teacher/start-here/` — updated with Quick Start, Chalkline Tour, and Slide Kit demo decks.
  - `Start Chalkline.command`, `Start Chalkline.bat`, `.vscode/`, `.github/workflows/publish.yml`, `requirements.txt`, `.gitignore`, `CLAUDE.md` — updated launchers, tasks, GitHub Actions publish workflow with font caching, and SOP documentation.
- **Who it helps:** Grade 6 students and teachers.
- **AI assistant:** Antigravity (Gemini)

## 2026-10-22: Add 'Teachers Only 教师专区' section to teacher profile (`_quarto-teacher.yml`)
- **Asked for:** "Add the new onboarding page for my coteacher to the current Chalkline, under a teachers only section"
- **Why:** To provide an exclusive sidebar section in the Teacher Edition (`_site-teacher/`) for teacher onboarding, setup guides, and co-teaching rubrics without exposing internal developer and git credentials on the student or parent sites.
- **Changed:**
  - `_quarto-teacher.yml` — added `Teachers Only 教师专区` section containing `course/teacher/co-teacher-onboarding.qmd` to the teacher sidebar.
  - `course/teacher/co-teacher-onboarding.qmd` — created bilingual co-teacher onboarding and workstation setup guide.
- **Who it helps:** this course and any co-taught course with internal teacher onboarding workflows.
- **AI assistant:** Gemini (Antigravity)

## 2026-10-20: Add MYP Assessment Criteria to sidebar navigation (`_quarto.yml`)
- **Asked for:** "IB Alignment: Create a page on Chalkine that displays the MYP Individuals and Societies Criterion."
- **Why:** To make the official IB MYP Individuals and Societies Year 3 criteria (Criteria A, B, C, D) directly discoverable from the global sidebar navigation alongside the Command Terms reference.
- **Changed:**
  - `_quarto.yml` — added `course/references/assessment-criteria.qmd` ("Assessment Criteria 评估标准") under `website.sidebar.contents` with the `award` icon.
- **Who it helps:** this course and any MYP course needing a prominent sidebar link to its assessment rubrics.
- **AI assistant:** Antigravity (Gemini)

## 2026-10-19: A Student Edition PDF next to every Teacher Edition PDF (`scripts/student_copies.py`)
- **Asked for:** "create both 'Teacher Edition' and 'Student Edition' pdf copies on my chalkline. The 'Student Edition' should not have any 'Teacher Edition' in the top right header."
- **Why:** the teacher build stamps TEACHER EDITION on every PDF and keeps the answer keys, so there was no clean copy to print for class — and the file was still named after students (`student-summative-booklet.pdf`), which reads as a contradiction.
- **Changed:** new `scripts/student_copies.py`, run from `post-render` in `_quarto.yml`. On the teacher site it re-renders each printable *without* the teacher profile and writes it next to the teacher copy as `<name>-student-edition.pdf`: no TEACHER EDITION tab, no `when-profile="teacher"` content. Only printables that actually contain teacher-only content get a second copy. It sits out the quick renders `quarto preview` does on save, the same way packets do.
- **Who it helps:** probably every Chalkline course — any teacher printing from the teacher site.
- **AI assistant:** WorkBuddy

## 2026-10-19: Draw the missing vocab pictures for Units 1 and 2 (`vocab/tools/draw_icons.py`)
- **Asked for:** "Create image links for both unit 1 and 2 vocab terms in chalkline."
- **Why:** Only 45 of the 97 rows in `vocab/data/vocab.csv` had a picture. The gap was almost entirely Unit 1: all 36 `RIV` terms (Ancient River Civilizations) had none, plus the 14 Unit 2 terms added in the previous task (`GRC-014`–`019`, `ROM-013`–`020`) and the 2 `ECO` words. So {{< vocab >}} pop-ups for those words opened with no image at all.
- **Changed:**
  - `vocab/tools/draw_icons.py` — added 52 entries to `ICONS` (`RIV-001`–`036`, `GRC-014`–`019`, `ROM-013`–`020`, `ECO-001`–`002`), drawn with the same flat five-colour style and 240×180 grid as the existing icons. Added reusable helpers above `ICONS`: `crown`, `tablet` (clay tablet with wedge marks), `scroll`, `no_sign` (the red circle-with-slash), `eye`, `sun`, `sprout`, and `caption` (the bold label across the top). Every new icon is original line art, so there is no image licence to worry about and they work offline.
  - Nothing else about the tool changed — no new config, no new build step. Running `python vocab/tools/draw_icons.py` now writes 97 SVGs into `vocab/images/`.
  - *Note:* the `DIAGRAMS` step in the same script still writes `aqueduct-slope.svg` to `course/units/02-ancient-rome/images/`, a unit folder that was renamed to `02-classical-mediterranean`. That leaves an untracked stray folder each time the script runs. Left alone for now because fixing it means deciding where the diagram should actually live.
- **Who it helps:** probably every Chalkline course — any course whose vocab list outgrows its picture set can extend `ICONS` the same way, and the helpers make coloured icons much quicker to draw.
- **AI assistant:** WorkBuddy

## 2026-10-18: Ignore numbered Quarto scratch artifacts (`*.quarto_ipynb*`)
- **Asked for:** "Keep the stray temp file, maybe its worth creating a misc_dump folder for miscellaneous files with a log (advise please)."
- **Why:** Quarto's Jupyter engine leaves `*.quarto_ipynb` scratch files beside each `.qmd`, and when a render is interrupted it numbers the leftovers (`..._1`, `..._2`). The existing pattern `**/*.quarto_ipynb` did not match the numbered ones, so they showed up as untracked and could be committed by mistake. Advised fixing `.gitignore` rather than creating a `_misc_dump/` folder: these files are regenerated on every render, so they are build noise rather than curriculum content, and a dump folder would slowly collect copies of them.
- **Changed:**
  - `.gitignore` — `**/*.quarto_ipynb` widened to `**/*.quarto_ipynb*` so plain and numbered scratch files are both ignored.
- **Who it helps:** probably every Chalkline course that renders pages containing Python code cells.
- **AI assistant:** WorkBuddy

## 2026-10-18: Technical growth report generator (`scripts/growth_report.py`)
- **Asked for:** "Create a script that can be used in Gemini to create a technical description of how my chalkline has grown since it was first cloned from insufficient doubt's chalkline-sample. I will copy and paste this into a notebooklm for my personal learning purposes."
- **Why:** To automatically analyze Git commits, diff statistics, Quarto/Typst/Reveal architecture, vocabulary expansion, and multi-agent workflows since the fork, generating an in-depth technical dossier formatted for ingestion into Google NotebookLM.
- **Changed:**
  - `scripts/growth_report.py` — created script to inspect git history, diffs against clone commit `b1a200e`, parse vocabulary domains, analyze `TOOL-CHANGES.md`, and generate a structured NotebookLM Markdown dossier (`docs/CHALKLINE-GROWTH-DOSSIER.md`).
- **Who it helps:** any Chalkline teacher or developer wanting to track how their custom course fork diverges from upstream or export an architectural summary for NotebookLM/LLM analysis.
- **AI assistant:** Gemini (Antigravity)

## 2026-10-18: Recursive SOP check protocol & live SOP timestamp in `scripts/ai_log.py`
- **Asked for:** "Add a line in the agentic protocols so that they recursively check for updates to their SOP"
- **Why:** So long-running AI sessions (WorkBuddy, Antigravity, etc.) never rely on a stale in-context copy of `CLAUDE.md` and automatically detect and adopt SOP updates before starting or finishing any task.
- **Changed:**
  - `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `AI-ACTIVITY-LOG.md` — added recursive SOP check rule requiring agents to re-read `CLAUDE.md` and `AI-ACTIVITY-LOG.md` from disk on every new task and before handoff.
  - `scripts/ai_log.py` — updated `show` to print a `[SOP Check]` banner displaying the exact last-modified timestamp of `CLAUDE.md`.
- **Who it helps:** any course coordinated by multiple long-running AI sessions.
- **AI assistant:** Gemini (Antigravity)

## 2026-10-18: Unit 2 vocab subdomains `society` and `synthesis`
- **Asked for:** "Update chalkline with Unit 2 materials" — Unit 2: Classical Mediterranean Foundations (Ancient Greece & Rome), built from the Unit 2 reading inquiry booklet, the Classical Mediterranean master deck, and the Rome entry/exit tickets.
- **Why:** Unit 2's vocabulary vaults cover **social structure and forced labour** (helots, metics, latifundia, chattel slavery, corvée labour) and **cross-unit comparison** (continuity), none of which the existing `GRC` / `ROM` / `RIV` subdomains described.
- **Changed:**
  - `vocab/schema.yaml` — `domains`: `GRC` adds `society`, `ROM` adds `society`, `RIV` adds `synthesis`.
  - `vocab/config.js` — `subdomainZh`: added `society: "社会与劳动"` and `synthesis: "跨单元综合"` so the vocab app labels the new cards in 中文.
  - `vocab/data/vocab.csv` — 18 new Unit 2 terms: `GRC-014`–`GRC-019`, `ROM-013`–`ROM-020`, `RIV-033`–`RIV-036`.
  - `course/units/02-classical-mediterranean/` — new unit folder (index + overview + 3-lesson reading packets, guided notes, entry/exit tickets) and `course/vocab/02-classical-mediterranean.yml` (29 terms).
- **Who it helps:** any course whose unit vocabulary includes social structure, coerced labour, or cross-unit synthesis — probably most history and social-science courses.
- **AI assistant:** WorkBuddy

## 2026-10-18: Shared local AI Activity Log (`AI-ACTIVITY-LOG.md` & `scripts/ai_log.py`) for multi-agent sync
- **Asked for:** "I want you include a new Workbuddy account into the chalkline work flow, create something that I can copy and paste into workbuddy to get it set up." / "Create a set up such that the various AI tools have a log on my local storage that they upload to so that all my AI platforms can be up to date with what each of them have been doing."
- **Why:** So multiple AI assistants and accounts (Antigravity subagents, Tencent WorkBuddy accounts, Claude, etc.) working across `chalkline-mingwan` and WeDrive can see what each platform has done or is currently working on without stepping on each other.
- **Changed:**
  - `AI-ACTIVITY-LOG.md` — created shared local activity feed and project snapshot in `chalkline-mingwan` (and mirrored to WeDrive `Social Studies/AI-ACTIVITY-LOG.md`).
  - `scripts/ai_log.py` — added CLI tool (`show`, `add`, `sync`) to read, prepend timestamped activity entries, and automatically mirror `AI-ACTIVITY-LOG.md` between `chalkline-mingwan` and WeDrive.
  - `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` — added canonical paths (`chalkline-mingwan` + WeDrive), GitHub remote, and required `AI-ACTIVITY-LOG.md` read/write rules for all AI assistants.
- **Who it helps:** this course, and any Chalkline teacher using multiple AI assistants on the same course.
- **AI assistant:** Gemini (Antigravity)

## 2026-10-18: Add `RIV` (River Civilizations) vocabulary domain
- **Asked for:** "I want you to rewrite the 'Unit1: Ancient Greece' content and rebrand it as a 'TEST UNIT 1: Ancient Greece' because I want you to upload and format the Unit 1 (Ancient River Civilizations) content to take its place as unit 1 content."
- **Why:** To support Unit 1: Ancient River Civilizations vocabulary (`RIV-001`..`RIV-032`) in the interactive vocab app and inline pop-up glosses across Mesopotamia, Ancient Egypt, and Indus Valley materials.
- **Changed:**
  - `vocab/schema.yaml` — added `RIV` to `id_pattern` and `domains` (`RIV: [geography, mesopotamia, egypt, indus]`).
  - `vocab/config.js` — added `RIV` ("River Civilizations" / "早期河谷文明") and subdomain labels/translations (`mesopotamia`, `egypt`, `indus`).
- **Who it helps:** this course (and any world history Chalkline course covering Ancient River Valley Civilizations).
- **AI assistant:** Gemini (Antigravity)

## 2026-10-18: IB MYP Command Terms vocab topic, dedicated reference page, and instruction glossing
- **Asked for:** "Please add `/Users/nathaniellevin/Library/Containers/com.tencent.WeWorkMac/Data/WeDrive/明湾学校/Social Studies/Curriculum Building` files as a key foundational reference for my chalkline, specifically 'Command Terms' should have their own vocab page on the Chalkline and should be defined similar to vocabulary on any instructions the students see."
- **Why:** To ground all curriculum materials in the IB MYP Individuals & Societies guide and Command Terms, give students a dedicated bilingual Command Terms reference page and interactive vocab cards, and provide inline `{{< vocab >}}` pop-up/print definitions for Command Terms in student-facing instructions across worksheets, slides, and summative booklets.
- **Changed:**
  - `vocab/schema.yaml` — added `CMD` to `id_pattern` and `domains` (`CMD: [knowing, investigating, communicating, thinking]`).
  - `vocab/config.js` — added `CMD` ("Command Terms" / "MYP 指令词"), Criterion A–D subdomain names/translations, and quick-reference links to the Command Terms page and official PDF.
  - `vocab/tools/draw_icons.py` — added 20 custom SVG icons (`CMD-001` to `CMD-020`) illustrating each MYP Command Term.
  - `_quarto.yml` — added `Command Terms 指令词` (`course/references/command-terms.qmd`) to the main sidebar navigation.
  - `CLAUDE.md` — documented the `course/references/curriculum-building/` PDFs as foundational references and added the rule to gloss MYP Command Terms in student instructions.
- **Who it helps:** every IB MYP Chalkline course (and any course that wants instructional command verbs glossed like content vocabulary).
- **AI assistant:** Gemini (Antigravity)

## 2026-10-18: Publish student site (`_site`) to GitHub Pages
- **Asked for:** "create a website link for my chalkline" -> selected "Publish online to GitHub Pages (`https://levinnate-design.github.io/levin_chalkline/`)" and "Student version (`_site/`, without answer keys and teacher notes) so you can share the public URL directly with students".
- **Why:** GitHub Pages is public, so a real course's public website link should serve the student edition without answer keys or teacher-only notes.
- **Changed:**
  - `.github/workflows/publish.yml` — changed `quarto render --profile teacher` / `path: _site-teacher` to `quarto render` / `path: _site`.
- **Who it helps:** every Chalkline course publishing a live student-facing site on GitHub Pages.
- **AI assistant:** Gemini (Antigravity)

## 2026-10-18: Draggable clock & timer overlay, dark-slide text contrast, and vertical `.subslide` drill-downs
- **Asked for:** "1. Can the time be a draggable element that I can reposition on the screen? 2. Some text, such as the Chinese text in the title for Week x Lesson x slides, is the same color as the background, double check to make sure all text is sufficiently contrasted with the layer its directly on. 3. Lesson 1 Step 1.1 has a lot of text and not all of it is being shown, in events like this, can there be an overview slide, then more detailed slides that I could access by pressing down (instead of right to proceed to the next slide), allowing for more depth on a topic, before proceeding?"
- **Why:** To let teachers freely reposition the clock and timer anywhere on the board without blocking slide content, make bold/Chinese text visible on dark navy section slides (`{background-color="#003477"}`), and allow overview slides to have optional vertical drill-down slides underneath them.
- **Changed:**
  - `_extensions/classroom/clock.html` — made `#slide-clock` draggable via pointer events and persisted its position in `localStorage`.
  - `_extensions/classroom/countdown.html` — made both the `F` Classroom Timer overlay (`#cd-overlay`) and the minimized timer pill (`#cd-mini`) freely draggable without a full-screen backdrop blocking the slide; added `setupVerticalSubslides()` so any slide marked `{.subslide}` nests vertically under the preceding overview slide (press `Down` for details or `Right` to skip to the next topic).
  - `brand/revealjs.scss` — added high-contrast text rules for `section.has-dark-background` and `section.section-slide` (`#fff` for headings/text, `$orange` for `strong`, `$turquoise` for `.zh`/links, while keeping dark text inside light callouts/cards).
- **Who it helps:** probably every Chalkline course.
- **AI assistant:** Gemini (Antigravity)

## 2026-10-18: Press `F` timer overlay on any slide & compact inline timer layout
- **Asked for:** "Some pages in the slideshow are cut off, the timers numbers are shown, but the UI (start, reset, +1) is hidden and I can't scroll to see it. Alternatively it would also be helpful I could create a timer overlay on any slide by hitting 'F'. Which isn't set up on my chalkline."
- **Why:** When an inline `{{< timer >}}` is placed below bullets or callouts on a slide, the 3.6em font size pushed the Start/Reset/+1 min buttons off the bottom of the 700px slide frame. Additionally, teachers want to pop up a countdown timer on any slide on the fly by pressing `F`.
- **Changed:**
  - `_extensions/classroom/countdown.html` — added a floating Classroom Timer overlay toggled by pressing `F` on any slide (with `1m`–`30m` presets, `−1 min` / `+1 min`, `Start/Pause`, `Reset`, and automatic minimizing to the `#cd-mini` pill at the bottom of the screen while running); also styled `.countdown:not(:first-child)` more compactly so inline timers placed below slide text never clip their control buttons.
  - `_extensions/classroom/filter.lua` — included `countdown.html` on every `revealjs` slide deck so pressing `F` works on any slide in any deck even without an inline `{{< timer >}}` shortcode.
- **Who it helps:** probably every Chalkline course.
- **AI assistant:** Gemini (Antigravity)

## 2026-10-18: Support dedicated `course/summatives/` directory tree
- **Asked for:** "I am concerned about the file tree naming given that I will add more summatives to the course moving forward, there should be a sub file tree within a 'SUMMATIVES' directory for a 'Unit 2 - Summative'".
- **Why:** To keep multi-week summative assessments organized in their own top-level `Summatives` sidebar section (`course/summatives/<summative-folder>/`) separate from regular instructional units as more summatives are added over the year.
- **Changed:**
  - `_quarto.yml` — added `- auto: course/summatives` to the sidebar navigation below `course/units`.
  - `scripts/catalog.py` — updated `load_units()`, `load_packets()`, `load_catalog()`, and `parent_drafts()` to scan both `course/units/` and `course/summatives/` (`SECTION_DIRS = ("units", "summatives")`).
  - `_extensions/classroom/shortcodes.lua` — updated `packet_for_this_page()` so `{{< packet >}}` works on `course/summatives/<folder>/index.qmd` pages as well as `course/units/<folder>/index.qmd`.
- **Who it helps:** probably every Chalkline course that wants a separate `Summatives` section with per-summative packets and overview groupings.
- **AI assistant:** Gemini (Antigravity)

## 2026-10-15: New "Economics" vocab topic (capitalism, communism)
- **Asked for:** "download the vocab csv but add 'capitalism' and 'communism'".
- **Why:** both words are modern economic systems, so they fit neither Ancient Greece nor Ancient Rome. Asked which way to go; the teacher chose to give them their own topic rather than squeeze them into an existing one.
- **Changed:**
  - `vocab/schema.yaml` — vocab `id_pattern` now allows `ECO` as well as `GRC`/`ROM`; added the domain `ECO: [systems]`.
  - `vocab/config.js` — added `ECO` to `domainNames` ("Economics") and `domainZh` (经济学); added `systems` → 制度 to `subdomainZh`.
  - `vocab/data/vocab.csv` — two content rows: `ECO-001` capitalism, `ECO-002` communism, each cross-linked to the other via `confused_with`. No `image` yet, so the app shows "no image" for these two.
- **Who it helps:** the pattern (a domain that isn't one of the two history units) is probably useful to every Chalkline course; the `ECO` domain itself is this course only.
- **AI assistant:** WorkBuddy