/*
  Annotate: draw, highlight, and type directly on Reveal.js slides, matching the PDF packet
  annotation toolbar (pdf-viewer.js).
  Tools:
    - Hand (Drawing off: click slide links, vocab pop-ups, videos, and timers normally)
    - Pens: Red (#d62828), Blue (#1d4ed8), Green (#16a34a), Black (#111827)
    - Highlighter (#facc15, semi-transparent)
    - Text (T): tap anywhere on the slide and type in the active pen's color (Enter or blur keeps it)
    - Eraser: rub out any stroke or typed text
    - Undo: remove the last stroke/text on this slide
    - Clear: clear all annotations on this slide
  Ink is stored per slide in localStorage ("slide-ink:<pathname>#<h>.<v>") in normalized 0..1
  coordinates inside `.reveal .slides` (1050x700), so annotations stay locked to slide content
  even when the window resizes or sidebars (Packet / Vocab) open and close.
*/
(function () {
  const T = window.ChalklineToolbox;
  if (!T) return;
  const { h } = T;

  const PENS = {
    red:   { label: "Red pen",     color: "#d62828", width: 0.0042 },
    blue:  { label: "Blue pen",    color: "#1d4ed8", width: 0.0042 },
    green: { label: "Green pen",   color: "#16a34a", width: 0.0042 },
    black: { label: "Black pen",   color: "#111827", width: 0.0042 },
    hi:    { label: "Highlighter", color: "#facc15", width: 0.026, alpha: 0.38 },
  };
  const TEXT_SIZE = 0.032; // fraction of slide width (~34px on 1050px slide)
  const STORE = "slide-ink:";
  const inkMemory = new Map();

  const SVG_ICONS = {
    hand: '<path d="M7 11V6.5a1.5 1.5 0 013 0V11m0-1V4.5a1.5 1.5 0 013 0V10m0 0V5.5a1.5 1.5 0 013 0V11m0 0V8.5a1.5 1.5 0 013 0V14a7 7 0 01-7 7h-1a7 7 0 01-6-3.4L4 14.5a1.5 1.5 0 012.6-1.5L8 15"/>',
    text: '<path d="M5 7V5h14v2M12 5v14M9 19h6"/>',
    eraser: '<path d="M4 16l9-9 6 6-7 7H8z"/><path d="M12 20h8"/>',
    undo: '<path d="M9 14L4 9l5-5"/><path d="M4 9h11a5 5 0 010 10h-3"/>',
    clear: '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>',
  };

  function slideId() {
    if (window.Reveal && Reveal.getIndices) {
      const idx = Reveal.getIndices();
      return (idx.h || 0) + "." + (idx.v || 0);
    }
    return "0.0";
  }

  function inkKey(id) {
    return STORE + location.pathname + "#" + (id || slideId());
  }

  function readInk(id) {
    const key = inkKey(id);
    if (!inkMemory.has(key)) {
      let strokes = [];
      try { strokes = JSON.parse(localStorage.getItem(key)) || []; } catch (e) { /* private mode */ }
      inkMemory.set(key, strokes);
    }
    return inkMemory.get(key);
  }

  function writeInk(id, strokes) {
    const key = inkKey(id);
    inkMemory.set(key, strokes);
    try {
      if (strokes.length) localStorage.setItem(key, JSON.stringify(strokes));
      else localStorage.removeItem(key);
    } catch (e) { /* memory only */ }
    drawSlideInk();
  }

  function nearLine(x, y, ax, ay, bx, by) {
    const dx = bx - ax, dy = by - ay, len = dx * dx + dy * dy;
    const t = len ? Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / len)) : 0;
    return Math.hypot(x - (ax + t * dx), y - (ay + t * dy));
  }

  // Shared slide overlay canvas mounted inside `.reveal .slides` so annotations stay on screen even when the toolbar closes
  let stage = null, canvas = null, activeOwner = null;

  function ensureStage() {
    if (stage && stage.isConnected) return stage;
    const slidesEl = document.querySelector(".reveal .slides") || document.body;
    stage = document.createElement("div");
    stage.className = "ct-slide-ink-stage";
    canvas = document.createElement("canvas");
    canvas.className = "ct-slide-ink-canvas";
    canvas.width = 2100;
    canvas.height = 1400;
    stage.appendChild(canvas);
    slidesEl.appendChild(stage);
    bindCanvasEvents();
    drawSlideInk();
    return stage;
  }

  function syncStageMode() {
    ensureStage();
    const tool = activeOwner && activeOwner.tool;
    stage.classList.toggle("ct-drawing", !!tool);
    stage.dataset.tool = tool || "";
  }

  function drawSlideInk() {
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    const W = canvas.width, H = canvas.height;
    ctx.clearRect(0, 0, W, H);
    ctx.lineCap = ctx.lineJoin = "round";
    ctx.textBaseline = "top";
    const strokes = readInk();
    for (const s of strokes) {
      if (s.s != null) {
        ctx.globalAlpha = 1;
        ctx.fillStyle = s.c;
        ctx.font = "700 " + Math.round(s.f * W) + 'px "Source Sans 3", system-ui, sans-serif';
        ctx.fillText(s.s, s.p[0] * W, s.p[1] * H);
        continue;
      }
      ctx.globalAlpha = s.a || 1;
      ctx.strokeStyle = s.c;
      ctx.lineWidth = Math.max(1.5, s.w * W);
      ctx.beginPath();
      ctx.moveTo(s.p[0] * W, s.p[1] * H);
      if (s.p.length === 2) ctx.lineTo(s.p[0] * W + 0.1, s.p[1] * H);
      for (let i = 2; i < s.p.length; i += 2) {
        ctx.lineTo(s.p[i] * W, s.p[i + 1] * H);
      }
      ctx.stroke();
    }
    ctx.globalAlpha = 1;
  }

  function spot(e) {
    const r = canvas.getBoundingClientRect();
    return [
      Math.max(0, Math.min(1, (e.clientX - r.left) / (r.width || 1))),
      Math.max(0, Math.min(1, (e.clientY - r.top) / (r.height || 1)))
    ];
  }

  function typeAt(e) {
    if (!activeOwner) return;
    const [x, y] = spot(e), color = activeOwner.color, f = TEXT_SIZE;
    const box = document.createElement("input");
    box.type = "text";
    box.className = "ct-slide-ink-text";
    box.setAttribute("aria-label", "Type on slide");
    Object.assign(box.style, {
      left: (x * 100) + "%",
      top: (y * 100) + "%",
      color: color,
      fontSize: Math.round(f * 1050) + "px"
    });
    stage.appendChild(box);
    let done = false;
    const finish = function (keep) {
      if (done) return;
      done = true;
      const text = box.value.trim();
      box.remove();
      if (!keep || !text) return;
      const ctx = canvas.getContext("2d");
      ctx.font = "700 " + Math.round(f * canvas.width) + 'px "Source Sans 3", system-ui, sans-serif';
      const tw = ctx.measureText(text).width / canvas.width;
      const strokes = readInk().slice();
      strokes.push({ c: color, f: f, p: [+x.toFixed(4), +y.toFixed(4)], s: text, tw: +tw.toFixed(4) });
      writeInk(slideId(), strokes);
    };
    box.addEventListener("keydown", function (ev) {
      ev.stopPropagation();
      if (ev.key === "Enter") finish(true);
      else if (ev.key === "Escape") finish(false);
    });
    box.addEventListener("blur", function () { finish(true); });
    setTimeout(function () { box.focus(); }, 10);
  }

  function bindCanvasEvents() {
    let stroke = null, erasing = false, frame = 0, last = null;
    const redraw = function () {
      if (!frame) frame = requestAnimationFrame(function () { frame = 0; drawSlideInk(); });
    };
    const erase = function (e) {
      const ratio = 700 / 1050, reach = 0.022;
      const [x, y] = spot(e), [x0, y0] = last || [x, y];
      last = [x, y];
      const steps = Math.ceil(Math.hypot(x - x0, (y - y0) * ratio) / reach) || 1;
      const spots = [];
      for (let k = 1; k <= steps; k++) {
        spots.push([x0 + (x - x0) * k / steps, (y0 + (y - y0) * k / steps) * ratio]);
      }
      const id = slideId();
      const strokes = readInk(id);
      const kept = strokes.filter(function (s) {
        if (s.s != null) {
          const tx = s.p[0], ty = s.p[1] * ratio;
          return !spots.some(function ([ex, ey]) {
            return ex > tx - reach && ex < tx + (s.tw || 0.1) + reach && ey > ty - reach && ey < ty + s.f * 1.2 + reach;
          });
        }
        for (let i = 0; i < s.p.length; i += 2) {
          const j = Math.max(0, i - 2);
          for (const [ex, ey] of spots) {
            if (nearLine(ex, ey, s.p[j], s.p[j + 1] * ratio, s.p[i], s.p[i + 1] * ratio) < reach + (s.w || 0.004) / 2) {
              return false;
            }
          }
        }
        return true;
      });
      if (kept.length !== strokes.length) {
        inkMemory.set(inkKey(id), kept);
        redraw();
      }
    };

    canvas.addEventListener("pointerdown", function (e) {
      const tool = activeOwner && activeOwner.tool;
      if (!tool) return;
      e.preventDefault();
      e.stopPropagation();
      if (tool === "text") { typeAt(e); return; }
      canvas.setPointerCapture(e.pointerId);
      if (tool === "eraser") { erasing = true; last = null; erase(e); return; }
      const pen = PENS[tool];
      if (!pen) return;
      stroke = { c: pen.color, w: pen.width, p: spot(e).map(function (v) { return +v.toFixed(4); }) };
      if (pen.alpha) stroke.a = pen.alpha;
      readInk().push(stroke);
      redraw();
    });

    canvas.addEventListener("pointermove", function (e) {
      if (erasing) { erase(e); return; }
      if (!stroke) return;
      const events = e.getCoalescedEvents ? e.getCoalescedEvents() : [e];
      for (const ev of events) {
        stroke.p.push.apply(stroke.p, spot(ev).map(function (v) { return +v.toFixed(4); }));
      }
      redraw();
    });

    const finish = function () {
      if (!stroke && !erasing) return;
      stroke = null;
      erasing = false;
      writeInk(slideId(), readInk());
    };
    canvas.addEventListener("pointerup", finish);
    canvas.addEventListener("pointercancel", finish);
  }

  // Keep slide ink synced when navigating slides or resetting for next class
  if (window.Reveal) {
    if (Reveal.isReady && Reveal.isReady()) ensureStage();
    else Reveal.on("ready", ensureStage);
    Reveal.on("slidechanged", function () {
      ensureStage();
      drawSlideInk();
    });
  } else {
    window.addEventListener("DOMContentLoaded", ensureStage);
  }

  document.addEventListener("chalkline:reset", function (e) {
    if (!e.detail || (!e.detail.ink && !e.detail.slideInk)) return;
    const prefix = STORE + location.pathname + "#";
    for (const k of Array.from(inkMemory.keys())) {
      if (k.indexOf(prefix) === 0) inkMemory.set(k, []);
    }
    try {
      for (let i = localStorage.length - 1; i >= 0; i--) {
        const k = localStorage.key(i);
        if (k && k.indexOf(prefix) === 0) localStorage.removeItem(k);
      }
    } catch (err) { /* ignore */ }
    drawSlideInk();
  });

  function makeBtn(svgKey, label, onClick, cls) {
    const b = h("button", {
      type: "button",
      class: "ct-ann-btn" + (cls ? " " + cls : ""),
      title: label,
      "aria-label": label,
      onclick: function (e) { e.stopPropagation(); onClick(e); }
    });
    if (svgKey && SVG_ICONS[svgKey]) {
      b.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true">' + SVG_ICONS[svgKey] + "</svg>";
    }
    return b;
  }

  T.tool("annotate", {
    title: "Annotate",
    icon: "pen-line",
    w: 428,
    h: 58,
    minW: 360,
    minH: 54,
    free: true,
    key: { keyCode: 65, key: "A" },
    start: function () {
      const W = window.innerWidth;
      return { x: Math.max(16, Math.round((W - 428) / 2)), y: 12 };
    }
  }, class extends T.ToolElement {
    static shadow = false;
    static css = `
/* Slide ink overlay inside .reveal .slides (1050x700 coordinate space) */
.ct-slide-ink-stage {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  z-index: 45;
  pointer-events: none;
  overflow: hidden;
}
.ct-slide-ink-stage.ct-drawing {
  pointer-events: auto;
  touch-action: none;
  cursor: crosshair;
}
.ct-slide-ink-stage[data-tool="text"] {
  cursor: text;
}
.ct-slide-ink-canvas {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  display: block;
}
.ct-slide-ink-text {
  position: absolute;
  z-index: 2;
  min-width: 120px;
  padding: 2px 6px;
  border: 2px dashed currentColor;
  border-radius: 6px;
  background: rgba(255, 255, 255, 0.92);
  font-family: "Source Sans 3", system-ui, sans-serif;
  font-weight: 700;
  line-height: 1.15;
  outline: none;
}

/* Floating Annotate pen toolbar (matches pdf-viewer.css .pdfv-pens) */
.ct-body.ct-annotate {
  padding: 0;
  display: flex;
}
ct-annotate {
  flex: 1;
  display: flex;
}
.ct-ann-bar {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 3px;
  padding: 5px 34px 5px 10px;
  border-radius: 999px;
  background: #ffffff;
  color: var(--ui-ink, #10233f);
  box-shadow: 0 1px 3px rgba(16, 35, 63, 0.12), 0 14px 36px rgba(16, 35, 63, 0.26);
  border: 1px solid rgba(16, 35, 63, 0.1);
}
.ct-ann-sep {
  width: 1px;
  height: 24px;
  background: var(--ui-line, #d6dee8);
  margin: 0 3px;
}
.ct-ann-btn {
  width: 40px;
  height: 40px;
  flex: none;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0;
  margin: 0;
  border: 0;
  border-radius: 50%;
  background: transparent;
  color: var(--ui-ink, #10233f);
  cursor: pointer;
  touch-action: manipulation;
  transition: background 0.12s, transform 0.06s;
}
.ct-ann-btn:hover {
  background: var(--ui-soft-hover, #e6ebf1);
}
.ct-ann-btn:active {
  transform: scale(0.94);
}
.ct-ann-btn[aria-pressed="true"] {
  background: var(--ui-accent, #003477);
  color: #ffffff;
}
.ct-ann-btn svg {
  width: 21px;
  height: 21px;
  fill: none;
  stroke: currentColor;
  stroke-width: 2;
  stroke-linecap: round;
  stroke-linejoin: round;
}
.ct-ann-swatch::before {
  content: "";
  width: 20px;
  height: 20px;
  border-radius: 50%;
  background: var(--pen);
  box-shadow: inset 0 0 0 1px rgba(0, 0, 0, 0.16);
}
.ct-ann-swatch[aria-pressed="true"]::before {
  box-shadow: 0 0 0 2px #ffffff;
}
.ct-ann-swatch.ct-ann-hi::before {
  width: 26px;
  height: 12px;
  border-radius: 3px;
}
.ct-ann-textbtn:not([aria-pressed="true"]) {
  color: var(--pen, #d62828);
}
`;
    build(root) {
      ensureStage();
      const owner = { tool: "red", color: PENS.red.color };
      activeOwner = owner;
      const bar = h("div", { class: "ct-ann-bar" });
      const buttons = {};

      const pick = function (tool) {
        owner.tool = owner.tool === tool ? null : tool;
        if (PENS[tool] && !PENS[tool].alpha) owner.color = PENS[tool].color;
        if (buttons.text) buttons.text.style.setProperty("--pen", owner.color);
        Object.keys(buttons).forEach(function (name) {
          buttons[name].setAttribute("aria-pressed", String(name === (owner.tool || "hand")));
        });
        syncStageMode();
      };

      buttons.hand = makeBtn("hand", "Drawing off (click slide normally)", function () { pick(null); });
      bar.append(buttons.hand, h("div", { class: "ct-ann-sep" }));

      Object.keys(PENS).forEach(function (name) {
        const pen = PENS[name];
        const b = makeBtn("", pen.label, function () { pick(name); }, "ct-ann-swatch" + (pen.alpha ? " ct-ann-hi" : ""));
        b.style.setProperty("--pen", pen.color);
        buttons[name] = b;
        bar.append(b);
      });

      buttons.text = makeBtn("text", "Text: tap slide to type (in active pen color)", function () { pick("text"); }, "ct-ann-textbtn");
      buttons.eraser = makeBtn("eraser", "Eraser: rub out a line or text", function () { pick("eraser"); });
      bar.append(
        h("div", { class: "ct-ann-sep" }),
        buttons.text,
        buttons.eraser,
        makeBtn("undo", "Undo last mark on this slide", function () {
          const id = slideId(), strokes = readInk(id);
          if (strokes.length) writeInk(id, strokes.slice(0, -1));
        }),
        makeBtn("clear", "Clear all marks on this slide", function () {
          const id = slideId();
          if (readInk(id).length) writeInk(id, []);
        })
      );

      root.append(bar);
      // Start with Red pen selected when opened so teacher can draw right away
      owner.tool = null;
      pick("red");
    }
    close() {
      if (activeOwner) {
        activeOwner.tool = null;
        activeOwner = null;
      }
      syncStageMode();
    }
  });
})();
