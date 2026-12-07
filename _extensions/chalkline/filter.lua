--[[
Classroom filter. Lets content stay plain: authors write semantic markers and
this file turns them into the right thing for each output format.

Slides (reveal.js):
  - the clock is a toolbox tool, open in every deck (clock: false leaves it closed in a deck)
  - adds a ↓ button when a slide has another slide below it (turn off with `down-arrow: false`)
  - makes a {{< video >}} without a width or height fill the room left on its slide (video-fit.html)
  - speaker notes (::: notes) and the classroom toolbox are in the TEACHER build only
    (--profile teacher); the student site leaves them out
  - adds the classroom toolbox to every deck (turn off with `classroom-tools: false`):
    scoreboard, voice level, traffic light, noise meter, QR code, stopwatch and dice,
    in panels that float above the slides (see toolbox/toolbox.js). Optional, in _quarto.yml:
      classroom-tools:
        qr-site: "https://example.github.io/my-course/"   # older name for student-site: (below)
    The QR code points at the deck on the student site: student-site: "https://.../" in _quarto.yml
  - loads the poll code when a slide has  ::: {.poll ...},  ::: {.poll-summary}  or  ::: {.star-survey}
  - turns  ::: {.jeopardy}  and  ::: {.trivia}  into slide games (see below and games/games.js)
  - View source (U, in the toolbox): each slide's source as typed, from toolbox/source.lua
  - turns  ::: {.quick-ref}  into a quick reference slide: key slides + everything in the unit (quickref.lua)
  - turns  ::: {.live-board src=... join=... rooms=...}  into a shared board (Padlet, a whiteboard) with its
    join link and a QR code under it (live-board/live-board.js); on pages and in PDFs, just the link

PDF (Typst): a div with one of these classes becomes a call to a layout
function in typst/typst-template.typ, with the div's attributes passed
as named arguments:
  ::: {.keep}                          keep everything inside on one page
  ::: {.write-in}                      taller table rows for handwriting
  ::: {.value word="Respect" zh="尊重" pinyin="zūnzhòng"}   poster value row
  ::: {.big-quote zh="..."}            poster quote
  ::: {.steps title="..."}             numbered list drawn as a row of cards

Web pages: the same classes are styled in styles/styles.scss; for .value this
file also adds the heading (big first letter, Chinese, pinyin).
]]

local TYPST_FUNCTIONS = {
  ["keep"] = "keep",
  ["write-in"] = "write-in",
  ["value"] = "poster-value",
  ["big-quote"] = "poster-quote",
  ["steps"] = "poster-steps",
}

local included = {}
local function include_once(file)
  if included[file] then return end
  included[file] = true
  quarto.doc.include_file("after-body", quarto.utils.resolve_path(file))
end

-- The teacher build (quarto render --profile teacher): the only one with the classroom toolbox and
-- speaker notes. The student site gets neither.
local function is_teacher()
  for _, profile in ipairs(quarto.project.profile or {}) do
    if profile == "teacher" then return true end
  end
  return false
end

-- The course's units, packets and vocab words, for the toolbox's Vocab and Packet tools: read from
-- generated/ (units.json and packets.json from scripts/catalog.py, vocab-terms.json and frames.json from
-- scripts/vocab_terms.py) and put in the page as JSON. Paths are from the project root; `root` is
-- the way up to it from this deck, and `unit` is this deck's unit folder, if it's in one.
local function course_data()
  local dir = (quarto.project.directory or ".") .. "/generated/"
  local function read(name)
    local f = io.open(dir .. name, "r")
    if not f then return nil end
    local ok, value = pcall(quarto.json.decode, f:read("a"))
    f:close()
    return ok and value or nil
  end
  local here = quarto.doc.input_file and pandoc.path.make_relative(quarto.doc.input_file, quarto.project.directory or "."):gsub("\\", "/") or ""
  local unit_id = here:match("^course/units/([^/]+)/")
               or here:match("^course/summatives/([^/]+)/")
               or here:match("^course/teacher/test%-units/([^/]+)/")
  local data = { root = string.rep("../", select(2, here:gsub("/", ""))), unit = unit_id, page = here, teacher = is_teacher(), units = {}, words = {} }
  local packets = read("packets.json") or {}
  for _, u in ipairs(read("units.json") or {}) do
    local pk = packets[u.id]
    table.insert(data.units, { id = u.id, number = u.number, title = u.short, packet = pk and pk.pdf or nil, items = pk and pk.chapters or nil })
  end
  for _, w in ipairs((read("vocab-terms.json") or {}).terms or {}) do
    if not w.guide then table.insert(data.words, { term = w.term, zh = w.zh, def = w.definition, example = w.example, image = w.image, url = w.url, units = w.units }) end   -- the guide's own words: not in the sidebar
  end
  data.frames = {}   -- the language points (vocab/data/frames.csv, via generated/frames.json), for the Vocab sidebar's Language tab
  for _, f in ipairs((read("frames.json") or {}).frames or {}) do
    if not f.guide then table.insert(data.frames, { id = f.id, kind = f.kind, en = f.en, zh = f.zh, answers_en = f.answers_en, answers_zh = f.answers_zh,
      examples = f.examples, units = f.units }) end
  end
  return '<script type="application/json" id="chalkline-course">' .. quarto.json.encode(data):gsub("</", "<\\/") .. '</script>'
end

local function typst_string(s)
  return '"' .. s:gsub("\\", "\\\\"):gsub('"', '\\"') .. '"'
end

local function html_escape(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function to_typst(el, fn)
  local args = {}
  for k, v in pairs(el.attributes) do
    table.insert(args, k .. ": " .. typst_string(v))
  end
  table.sort(args)
  local blocks = pandoc.List({ pandoc.RawBlock("typst", "#" .. fn .. "(" .. table.concat(args, ", ") .. ")[") })
  blocks:extend(el.content)
  blocks:insert(pandoc.RawBlock("typst", "]"))
  return blocks
end

local function value_heading_html(el)
  local word = el.attributes["word"] or ""
  local first, rest = word:sub(1, 1), word:sub(2)
  local zh = el.attributes["zh"] or ""
  local pinyin = el.attributes["pinyin"] or ""
  return pandoc.RawBlock("html",
    '<div class="value-head"><span class="value-word"><span class="value-letter">' .. html_escape(first) ..
    '</span>' .. html_escape(rest) .. '</span> <span class="value-zh">' .. html_escape(zh) ..
    '</span> <span class="value-pinyin">' .. html_escape(pinyin) .. '</span></div>')
end

-- Slide games you write yourself (the vocab versions are shortcodes, in shortcodes.lua):
--   ::: {.jeopardy}                       ::: {.trivia seconds="10" title="Greece review"}
--   - **Places**                          - Which city had the first democracy? | Athens
--     - Land with sea on three sides | peninsula     - ...
--     - ... (each row is worth more)      :::
--   - **People**
--     - ...
--   :::
--   ::: {.sort}                           groups to sort into, like jeopardy: each group in bold,
--   - **Athens**                            its items under it. An item can have a picture, and a
--     - Democracy | Citizens voted          reason after a | (shown when it goes in the wrong group).
--     - ![Parthenon](images/parthenon.jpg)  feedback="end": no feedback until Check.
--                                           layout="venn": a Venn diagram of three groups, in the
--                                           order left, both, right.
--   ::: {.matching}  or  ::: {.memory}     pairs to match: a word, a |, then its partner
--   - democracy | Citizens vote on laws
--   :::
-- A clue or question, a |, then its answer. jeopardy: points="100,200,300,400" sets the values;
-- teams="3" starts with 3 teams taking turns (2 to 4; teams="0" for no teams or scores).
local games = dofile(quarto.utils.resolve_path("games/games.lua"))
local quick_ref = dofile(quarto.utils.resolve_path("quickref.lua"))   -- ::: {.quick-ref}: every link in a unit on one slide
local kit_blocks = dofile(quarto.utils.resolve_path("kit-blocks.lua"))   -- printables: the packet kit's pieces as .qmd blocks
local slide_source = dofile(quarto.utils.resolve_path("toolbox/source.lua"))   -- View source (U): each slide's source

local function list_items(blocks)
  for _, b in ipairs(blocks) do
    if b.t == "BulletList" or b.t == "OrderedList" then return b.content end
  end
  return {}
end

local function clue(item)
  local text = {}
  for _, b in ipairs(item) do
    if b.t == "Plain" or b.t == "Para" then table.insert(text, pandoc.utils.stringify(b)) end
  end
  local q, a = games.split(table.concat(text, " "))
  if a == "" then quarto.log.warning('game: no answer after "|" in: ' .. q) end
  return { q = q, a = a }
end

-- A picture named in a game: copy it to the site too (the path is from this file).
local function picture(path)
  if path and path ~= "" and not path:match("^%a+://") then
    quarto.doc.add_resource(pandoc.path.join({ pandoc.path.directory(quarto.doc.input_file), path }))
  end
end

-- One Sort it item: its words, a picture if it has one (![Camel](images/camel.jpg): the picture's
-- description is its name), and the reason after a | ("Camel | Camels need little water.").
local function sort_item(blocks)
  local image, alt = nil, ""
  local rest = pandoc.List()
  for _, b in ipairs(blocks) do
    rest:insert(b:walk({ Image = function(img)
      if not image then
        image = img.src
        alt = pandoc.utils.stringify(img.caption)
      end
      return {}
    end }))
  end
  local text, why = games.split(pandoc.utils.stringify(rest))
  if text == "" then text = alt end
  picture(image)
  return { text = text, why = why, image = image or "" }
end

-- Timelines (timeline.js). Each event is a ::: {.event} div inside the timeline:
--   ::: {.timeline-interactive #rome title="Rome"}   (.timeline-activity: the students' version;
--                                                    plain .timeline is the simple styled list)
--   ::: {.event date="509 BC" title="Rome becomes a republic" image="images/senate.jpg" slide="the-republic"}
--   The Romans remove their last king. ...         (the first paragraph is the summary; all of it shows
--   :::                                             when you zoom in)
--   :::
-- or, for a quick activity, a list: "- 509 BC | Rome becomes a republic", with an optional picture.
-- slide="..." links an event to the slide with that id: it gets a timeline strip (see Pandoc below).
local function timeline_config(el)
  local events = {}
  for _, b in ipairs(el.content) do
    if b.t == "Div" and b.classes:includes("event") then
      local a = b.attributes
      picture(a["image"])
      b.content:walk({ Image = function(img) picture(img.src) end })
      local first = b.content[1]
      table.insert(events, {
        date = a["date"] or "", year = a["year"] or "", title = a["title"] or "", image = a["image"] or "",
        summary = a["summary"] or ((first and (first.t == "Para" or first.t == "Plain")) and pandoc.utils.stringify(first) or ""),
        html = pandoc.write(pandoc.Pandoc(b.content), "html"),
        slide = (a["slide"] or ""):gsub("^#", ""),
      })
    end
  end
  if #events == 0 then
    for _, item in ipairs(list_items(el.content)) do
      local it = sort_item(item)
      local title, summary = games.split(it.why)
      table.insert(events, { date = it.text, year = "", title = title, summary = summary, image = it.image, html = "", slide = "" })
    end
  end
  local a = el.attributes
  return {
    id = el.identifier, title = a["title"] or "", events = events,
    spacing = a["spacing"] or "auto",                                   -- "time", "even" or "auto"
    snap = tonumber(a["snap"] or ""), tolerance = tonumber(a["tolerance"] or ""),
    start = a["start"] or "", ["end"] = a["end"] or "",
  }
end

-- Label it: a picture and its labels. Each line: the label, where its dot is (x,y in % from the
-- top left; press L on the slide to find them), and an optional reason.
--   ::: {.label-it image="images/parthenon-west.jpg"}
--   - Columns | 30,55 | They hold up the roof.
--   :::
local function label_config(el)
  picture(el.attributes["image"])
  local labels = {}
  for _, item in ipairs(list_items(el.content)) do
    local parts = {}
    for part in (pandoc.utils.stringify(item) .. "|"):gmatch("%s*(.-)%s*|") do table.insert(parts, part) end
    local x, y = (parts[2] or ""):match("([%d%.]+)%s*,%s*([%d%.]+)")
    if not x then quarto.log.warning('label-it: no "x,y" place for: ' .. (parts[1] or "")) end
    table.insert(labels, { text = parts[1] or "", x = tonumber(x) or 50, y = tonumber(y) or 50, why = parts[3] or "" })
  end
  return { image = el.attributes["image"] or "", labels = labels }
end

-- Learning activities (activities.js):
--   ::: {.sentence-builder}           one sentence a line; words mix up. Keep words together with /
--   - The Romans / built / long roads.   ("The Romans" stays one tile). After a |, a hint; a picture too.
--   :::
--   ::: {.fill-blanks extra="king, temple"}   a text with the missing words in [square brackets];
--   The Romans built [aqueducts] to carry [water].   extra= adds wrong words to the word bank.
--   :::
--   ::: {.put-in-order first="First" last="Last"}   in the right order; they mix up. A picture and a
--   - Dig a channel | reason (after a |, shown once they're in order) are optional.
--   :::
local function activity_from_div(el)
  if el.classes:includes("sentence-builder") then
    local sentences = {}
    for _, item in ipairs(list_items(el.content)) do
      local it = sort_item(item)
      table.insert(sentences, { text = it.text, hint = it.why, image = it.image })
    end
    return games.div("sentence-builder", { sentences = sentences })
  end
  if el.classes:includes("fill-blanks") then
    el.content:walk({ Image = function(img) picture(img.src) end })
    return games.div("fill-blanks", { html = pandoc.write(pandoc.Pandoc(el.content), "html"), extra = el.attributes["extra"] or "" })
  end
  local items = {}
  for _, item in ipairs(list_items(el.content)) do table.insert(items, sort_item(item)) end
  return games.div("put-in-order", { items = items, first = el.attributes["first"] or "", last = el.attributes["last"] or "" })
end

local function game_from_div(el)
  for _, cls in ipairs({ "sentence-builder", "fill-blanks", "put-in-order" }) do
    if el.classes:includes(cls) then return activity_from_div(el) end
  end
  if el.classes:includes("timeline-interactive") then return games.div("timeline", timeline_config(el)) end
  if el.classes:includes("timeline-activity") then return games.div("timeline-activity", timeline_config(el)) end
  if el.classes:includes("label-it") then return games.div("label-it", label_config(el)) end
  if el.classes:includes("jeopardy") then
    local categories = {}
    for _, item in ipairs(list_items(el.content)) do
      local name = item[1] and pandoc.utils.stringify(item[1]) or ""
      local clues = {}
      for _, c in ipairs(list_items(item)) do table.insert(clues, clue(c)) end
      table.insert(categories, { name = name, clues = clues })
    end
    local points = {}
    for n in (el.attributes["points"] or ""):gmatch("%d+") do table.insert(points, tonumber(n)) end
    return games.div("jeopardy", { categories = categories, points = points, random = false,
      teams = tonumber(el.attributes["teams"] or "2") or 2 })
  end
  if el.classes:includes("sort") then   -- groups in bold, their items under them
    local groups = {}
    for _, item in ipairs(list_items(el.content)) do
      local items = {}
      for _, c in ipairs(list_items(item)) do table.insert(items, sort_item(c)) end
      table.insert(groups, { name = item[1] and pandoc.utils.stringify(item[1]) or "", items = items })
    end
    return games.div("sort", { groups = groups, random = false, feedback = el.attributes["feedback"] or "now",
      layout = el.attributes["layout"] or "" })   -- layout="venn": three groups, the middle one is "both"
  end
  local kind = el.classes:includes("matching") and "matching" or el.classes:includes("memory") and "memory" or nil
  if kind then
    local pairs = {}
    for _, item in ipairs(list_items(el.content)) do table.insert(pairs, clue(item)) end
    return games.div(kind, { pairs = pairs, random = false })
  end
  local questions = {}
  for _, item in ipairs(list_items(el.content)) do table.insert(questions, clue(item)) end
  return games.div("trivia", { questions = questions, random = false,
    seconds = tonumber(el.attributes["seconds"] or "10") or 10, title = el.attributes["title"] or "Quick-fire!" })
end

-- ::: {.live-board src="..." join="..." rooms="excalidraw|wbo"}: a shared board on a slide, with its join
-- link and QR code under it (live-board/live-board.js). On web pages and in PDFs, just the link.
local function live_board(el)
  if quarto.doc.is_format("revealjs") then
    quarto.doc.add_html_dependency({
      name = "live-board",
      version = "1.0.0",
      scripts = { { path = "toolbox/qrcode.js", afterBody = true }, { path = "live-board/live-board.js", afterBody = true } },
      stylesheets = { "live-board/live-board.css" },
    })
    if is_teacher() then el.attributes["data-teacher"] = "true" end   -- Edit link and New room: teacher site only
    return el
  end
  local join = el.attributes["join"] or el.attributes["src"] or ""
  local text = pandoc.utils.stringify(el.content)
  if text == "" then text = "Join the board" end
  local inlines = { pandoc.Strong(pandoc.Str("Live board:")), pandoc.Space(), pandoc.Str(text) }
  if join ~= "" then
    inlines[#inlines + 1] = pandoc.Space()
    inlines[#inlines + 1] = pandoc.Link(join, join)
  else
    inlines[#inlines + 1] = pandoc.Str(" (on the slide)")
  end
  return pandoc.Para(inlines)
end

local function Div(el)
  -- Speaker notes are for the teacher: the student build leaves them out
  if el.classes:includes("notes") and not is_teacher() then return {} end
  -- Printables: the packet kit's pieces (kit-blocks.lua): work spaces, problems, recall, organizers …
  local kit_cls = kit_blocks.handles(el)
  if kit_cls then
    local out = kit_blocks.render(el, kit_cls)
    if out ~= nil then return out end
  end
  if el.classes:includes("quick-ref") then return quick_ref(el) end
  if el.classes:includes("live-board") then return live_board(el) end
  for cls, name in pairs({ jeopardy = "Jeopardy", trivia = "Quick-fire questions", matching = "Matching", memory = "Memory", sort = "Sort it",
                           ["timeline-interactive"] = "Timeline", ["timeline-activity"] = "Timeline activity", ["label-it"] = "Label it",
                           ["sentence-builder"] = "Sentence builder", ["fill-blanks"] = "Fill in the blanks", ["put-in-order"] = "Put it in order" }) do
    if el.classes:includes(cls) then
      if games.web() then return game_from_div(el) end
      return games.placeholder(name)
    end
  end
  if quarto.doc.is_format("typst") then
    for cls, fn in pairs(TYPST_FUNCTIONS) do
      if el.classes:includes(cls) then return to_typst(el, fn) end
    end
    return nil
  end
  if quarto.doc.is_format("html") then
    -- slide kit: a box that starts with its ### title stays a box (pandoc would make it a slide of its own)
    if quarto.doc.is_format("revealjs") and el.classes:includes("box") and el.content[1] and el.content[1].t == "Header" then
      el.content:insert(1, pandoc.RawBlock("html", "<!-- box -->"))
      return el
    end
    if el.classes:includes("poll") or el.classes:includes("poll-summary") or el.classes:includes("star-survey") then
      if quarto.doc.is_format("revealjs") then include_once("poll.html") end
    end
    if el.classes:includes("zoom-image") then
      if quarto.doc.is_format("revealjs") then include_once("zoom.html") end
    end
    if el.classes:includes("mood-meter") or el.classes:includes("pie-vote") then
      if quarto.doc.is_format("revealjs") then include_once("mood.html") end
    end
    if el.classes:includes("value") then
      el.content:insert(1, value_heading_html(el))
      return el
    end
  end
  return nil
end

local function Meta(meta)
  -- The clock is a toolbox tool now; clock: false tells the toolbox to leave it closed in this deck.
  local clock = meta.clock
  local off = clock ~= nil and pandoc.utils.stringify(clock) == "false"
  -- Slides: a ↓ when a slide has another below it (turn off with `down-arrow: false`).
  local down = meta["down-arrow"]
  local down_off = down ~= nil and pandoc.utils.stringify(down) == "false"
  if quarto.doc.is_format("revealjs") and not down_off then include_once("down-arrow.html") end
  -- Slides: a label above each column in the overview (O); turn off with `overview-labels: false`.
  local ovl = meta["overview-labels"]
  if quarto.doc.is_format("revealjs") and not (ovl ~= nil and pandoc.utils.stringify(ovl) == "false") then include_once("overview-labels.html") end
  -- Slides: a {{< video >}} with no size of its own fills the room left on its slide.
  if quarto.doc.is_format("revealjs") then include_once("video-fit.html") end
  -- G6: click a slide picture to see it large (`picture-popout: false` turns it off), and slides whose
  -- content runs past the bottom are fitted: smaller pictures first, then text down to 75% (`slide-fit: false`).
  if quarto.doc.is_format("revealjs") then
    local pp, sf = meta["picture-popout"], meta["slide-fit"]
    if not (pp ~= nil and pandoc.utils.stringify(pp) == "false") then include_once("picture-popout.html") end
    if not (sf ~= nil and pandoc.utils.stringify(sf) == "false") then include_once("slide-fit.html") end
    -- G6: back / overview (O) / next buttons at the bottom centre (`slide-nav: false` turns them off)
    local sn = meta["slide-nav"]
    if not (sn ~= nil and pandoc.utils.stringify(sn) == "false") then include_once("slide-nav.html") end
  end
  -- Slides: colour schemes (styles/schemes.scss) painted behind the slide; `slide-scheme: night` for a whole deck.
  if quarto.doc.is_format("revealjs") then
    local scheme = meta["slide-scheme"] and pandoc.utils.stringify(meta["slide-scheme"]) or ""
    if scheme:match("^[%w-]+$") then
      quarto.doc.include_text("after-body", '<script type="text/plain" id="chalkline-scheme">' .. scheme .. "</script>")
    end
    include_once("schemes.html")
    -- the palette (top right): try the colour schemes on a slide or the deck; both sites in G6, `palette: false` turns it off
    local pal = meta["palette"]
    if not (pal ~= nil and pandoc.utils.stringify(pal) == "false") then include_once("scheme-picker.html") end
  end
  -- Slides: the classroom toolbox (toolbox/toolbox.js; turn off with `classroom-tools: false`).
  -- Teacher build only: students (and families) never see it.
  local tools = meta["classroom-tools"]
  local tools_off = tools ~= nil and pandoc.utils.type(tools) ~= "table" and pandoc.utils.stringify(tools) == "false"
  -- Chalkline's design layer (ui/ui.css) on every page and deck: the tools, games, vocab pop-ups
  -- and the PDF viewer all take their colors, corners and buttons from it.
  if quarto.doc.is_format("html") or quarto.doc.is_format("revealjs") then games.ui() end
  if quarto.doc.is_format("revealjs") and not tools_off then
    -- The QR code sends students to this deck on the STUDENT site (never the teacher site, which has
    -- the answer keys): `student-site:` in _quarto.yml (or the older classroom-tools: qr-site:), plus
    -- this deck's path in the site.
    local site = meta["student-site"] and pandoc.utils.stringify(meta["student-site"])
      or (pandoc.utils.type(tools) == "table" and tools["qr-site"] and pandoc.utils.stringify(tools["qr-site"])) or ""
    local tags = {}
    if site ~= "" then tags["chalkline-student-site"] = site end
    if quarto.doc.input_file and quarto.project.directory then
      local rel = pandoc.path.make_relative(quarto.doc.input_file, quarto.project.directory)
      tags["chalkline-page"] = rel:gsub("\\", "/"):gsub("%.qmd$", ".html")
    end
    if off then tags["chalkline-clock"] = "off" end
    quarto.doc.include_text("after-body", course_data())   -- for Vocab and Packet
    if is_teacher() then
      quarto.doc.include_text("after-body", slide_source.json(meta))   -- for View source: the notes and answer keys too, so teacher only
    end
    quarto.doc.add_html_dependency({   -- the PDF viewer, for Packet (the same files as {{< pdf-viewer >}})
      name = "pdf-viewer",
      version = "1.0.0",
      scripts = { { path = "pdf-viewer/pdf-viewer.js", attribs = { type = "module" }, afterBody = true } },
      stylesheets = { "pdf-viewer/pdf-viewer.css" },
      resources = { "pdf-viewer/pdf.min.mjs", "pdf-viewer/pdf.worker.min.mjs", "pdf-viewer/pdf-lib.esm.min.js" },
    })
    local tool_scripts = {   -- the icons and the kit first, then the tools in their own files, then the toolbox
      { path = "ui/icons.js", afterBody = true },
      { path = "toolbox/kit.js", afterBody = true },
      { path = "toolbox/tools/classes.js", afterBody = true },   -- before picker and groups
      { path = "toolbox/tools/picker.js", afterBody = true },
      { path = "toolbox/tools/groups.js", afterBody = true },
      { path = "toolbox/tools/scoreboard.js", afterBody = true },
      { path = "toolbox/tools/voice.js", afterBody = true },
      { path = "toolbox/tools/traffic.js", afterBody = true },
      { path = "toolbox/tools/spotlight.js", afterBody = true },
      { path = "toolbox/tools/clock.js", afterBody = true },
      { path = "toolbox/tools/stopwatch.js", afterBody = true },
      { path = "toolbox/tools/routines.js", afterBody = true },
      { path = "toolbox/tools/vocab.js", afterBody = true },
      { path = "toolbox/tools/packet.js", afterBody = true },
      { path = "toolbox/tools/annotate.js", afterBody = true },
      { path = "toolbox/tools/qr.js", afterBody = true },
      { path = "toolbox/tools/music.js", afterBody = true },
      { path = "toolbox/tools/dice.js", afterBody = true },
      { path = "toolbox/tools/slide.js", afterBody = true },
      { path = "toolbox/tools/style.js", afterBody = true },   -- Slide style: only in a deck with {.styled} slides, opened from their corner (not the menu)
    }
    if is_teacher() then
      table.insert(tool_scripts, { path = "toolbox/tools/source.js", afterBody = true })
    end
    table.insert(tool_scripts, { path = "toolbox/toolbox.js", afterBody = true })
    quarto.doc.add_html_dependency({
      name = "classroom-tools",
      version = "1.0.0",
      scripts = tool_scripts,
      stylesheets = { "toolbox/toolbox.css" },
      resources = { "toolbox/qrcode.js" },
      meta = next(tags) and tags or nil,
    })
  end
  -- Web pages: links to slideshows open in a new tab (slides-new-tab: false turns it off).
  local nt = meta["slides-new-tab"]
  local nt_off = nt ~= nil and pandoc.utils.stringify(nt) == "false"
  if quarto.doc.is_format("html") and not quarto.doc.is_format("revealjs") and not nt_off then
    include_once("new-tab.html")
  end
  -- PDFs: where the packet kit is (typst/packet/), as a path from the course folder, for typst-template.typ's
  -- imports. Worked out here so it's right wherever Chalkline is installed (_extensions/<owner>/chalkline/).
  if quarto.doc.is_format("typst") and quarto.project.directory then
    local kit = pandoc.path.make_relative(quarto.utils.resolve_path("typst/packet"), quarto.project.directory):gsub("\\", "/")
    meta["chalkline-kit"] = pandoc.MetaInlines({ pandoc.RawInline("typst", "/" .. kit) })   -- raw: no escaping of the _
    -- A loose sheet's footer: "Goes with packet page 5", where this printable starts in its unit packet
    -- (scripts/packets.py writes generated/packet-pages.json from the last packet build).
    if meta["goes-with"] == nil and quarto.doc.input_file then
      local f = io.open(pandoc.path.join({ quarto.project.directory, "generated", "packet-pages.json" }), "r")
      if f then
        local ok, pages = pcall(quarto.json.decode, f:read("a"))
        f:close()
        local me = pandoc.path.make_relative(quarto.doc.input_file, quarto.project.directory):gsub("\\", "/")
        if ok and type(pages) == "table" and pages[me] then meta["goes-with"] = "page " .. tostring(math.floor(pages[me])) end
      end
    end
    return meta
  end
  return nil
end

-- Slides only, before the Div pass: give every timeline an id, and put a timeline strip on each
-- slide an event links to (slide="..."), so that slide shows where it is on the timeline.
local function Pandoc(doc)
  if quarto.doc.is_format("typst") then
    -- A printable that opens with a piece that prints its own title (a Venn, a KWL, a source card, an
    -- investigation, a test) gets no title of its own (kit.worksheet, show-title); the Venn, the KWL and the
    -- test also have their own Name line.
    -- A loose sheet (not a packet): a ::: spread at the top has nothing to face, so it goes (it would leave the
    -- Name line alone on page 1)
    -- (kit-blocks.lua: a packet, or a loose sheet. Set on the module, not as a global: Quarto runs each filter
    -- in its own environment, so a global set here is never seen by a file it loads with dofile.)
    kit_blocks.booklet = doc.meta["packet-booklet"] and true or false
    kit_blocks.classic = doc.meta["classic-pdf"] and true or false   -- G6: classic-pdf keeps tables in the older look
    -- A packet: a chapter that opens with a ::: spread turns to the left-hand page before its title, not after it
    -- (kit.booklet's chapter heading looks for this marker)
    if kit_blocks.booklet then   -- (a packet is one document: look after each chapter's heading, also inside wrappers)
      local at_start = true
      local function scan(blocks)
        for i, b in ipairs(blocks) do
          local about = (b.t == "Div" and (b.classes:includes("page-about") or b.classes:includes("subunit")))
            or b.t == "CodeBlock" or b.t == "RawBlock"   -- (Quarto puts an empty code block after each chapter's heading)
          local spread = b.t == "Div" and b.classes:includes("spread")
          if b.t == "Header" and b.level == 1 then at_start = true
          elseif at_start and spread then
            blocks[i] = pandoc.RawBlock("typst", "#metadata(none) <spread-first>")
            at_start = false
          elseif b.t == "Div" and not about and not spread then
            local inner = b.content; scan(inner); b.content = inner; blocks[i] = b
          elseif not about then at_start = false end
        end
      end
      local top = doc.blocks; scan(top); doc.blocks = top   -- (doc.blocks is a copy: change it, then put it back)
    end
    if not doc.meta["packet-booklet"] then
      local kept, top = {}, true
      for _, b in ipairs(doc.blocks) do
        local about = b.t == "Div" and (b.classes:includes("page-about") or b.classes:includes("subunit"))
        if top and b.t == "Div" and b.classes:includes("spread") then
          -- (dropped)
        else
          if not about then top = false end
          table.insert(kept, b)
        end
      end
      doc.blocks = kept
    end
    local OWN_TITLE = { venn = "name", kwl = "name", ["test-head"] = "name", ["source-card"] = true, investigation = true, ["design-artifact"] = true,
      ["feature-spread"] = "name", ["glossed-reading"] = "name", ["compare-chart"] = "name" }
    for _, b in ipairs(doc.blocks) do
      local skip = b.t == "Div" and (b.classes:includes("page-about") or b.classes:includes("subunit") or b.classes:includes("spread"))
      if not skip then
        local own = b.t == "Div" and (OWN_TITLE[b.classes[1]] or nil)
        if own then doc.meta["opens-own-title"] = true end
        if own == "name" then doc.meta["opens-full-page"] = true end
        break
      end
    end
    -- A heading's instructions stay with what they introduce: a short paragraph right after a heading,
    -- with more to come, sticks to the next block (the heading already sticks to it), so a heading and its
    -- "Draw the …" line are never left at the foot of a page on their own.
    local out = {}
    for i, b in ipairs(doc.blocks) do
      local prev, nxt = doc.blocks[i - 1], doc.blocks[i + 1]
      if b.t == "Para" and prev and prev.t == "Header" and nxt and #pandoc.utils.stringify(b) < 400 then
        out[#out + 1] = pandoc.RawBlock("typst", "#block(sticky: true)[")
        out[#out + 1] = b
        out[#out + 1] = pandoc.RawBlock("typst", "]")
      else
        out[#out + 1] = b
      end
    end
    doc.blocks = out
    return doc
  end
  if not quarto.doc.is_format("revealjs") then return nil end
  local strips, n = {}, 0
  doc = doc:walk({ Div = function(el)
    local teach = el.classes:includes("timeline-interactive")
    if not teach and not el.classes:includes("timeline-activity") then return nil end
    n = n + 1
    if el.identifier == "" then el.identifier = "timeline-" .. n end
    local i = 0
    for _, b in ipairs(el.content) do
      if b.t == "Div" and b.classes:includes("event") then
        local slide = (b.attributes["slide"] or ""):gsub("^#", "")
        if slide ~= "" and teach then strips[slide] = { el.identifier, i } end
        i = i + 1
      end
    end
    return el
  end })
  if not next(strips) then return doc end
  local blocks = pandoc.List()
  for _, b in ipairs(doc.blocks) do
    blocks:insert(b)
    local s = b.t == "Header" and strips[b.identifier]
    if s then
      blocks:insert(pandoc.RawBlock("html", '<div class="cg-strip" data-timeline="' .. s[1] .. '" data-event="' .. s[2] .. '"></div>'))
    end
  end
  doc.blocks = blocks
  return doc
end

return {
  { Meta = Meta },
  { Pandoc = Pandoc },
  { Div = Div, Span = function(el) return kit_blocks.span(el) end,   -- (spans first: a gloss inside a reading block)
    Table = function(el) if kit_blocks.classic then return nil end return kit_blocks.table(el) end },           -- (a printable's tables, in the theme)
}
