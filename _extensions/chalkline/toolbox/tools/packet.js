/*
  Packet: the unit packet (or an individual printable within the unit) as pages in a sidebar at the
  left edge (P opens and closes it); tap one to open it large in the PDF viewer (zoom, pens, arrow
  keys to turn pages). Auto-selects the matching lesson packet for the current slide deck (e.g.,
  Ancient Egypt Reading Booklet when presenting Ancient Egypt slides).
  No shadow root: the PDF viewer expects to be in the page.
*/
(function () {
  const T = window.ChalklineToolbox;
  const { load, save, h, icon, course, unitMenu } = T;

  function pickDefaultDoc(u, pagePath) {
    if (!u || !u.items || !u.items.length) return u ? u.packet : "";
    const slug = ((pagePath || location.pathname).split("/").pop() || "").toLowerCase().replace(/[-_]?slides.*$/, "");
    const tokens = slug.split(/[-_]+/).filter(function (w) { return w.length >= 3 && w !== "ancient" && w !== "unit"; });
    if (tokens.length) {
      const matches = u.items.filter(function (it) {
        const hay = ((it.title || "") + " " + (it.pdf || "")).toLowerCase();
        return tokens.some(function (tk) { return hay.indexOf(tk) !== -1; });
      });
      if (matches.length) {
        const reading = matches.find(function (it) { return !/formative|quiz|test/i.test(it.pdf || it.title); });
        return (reading || matches[0]).pdf;
      }
    }
    return u.packet;
  }

  function build(body, panel) {
    // Starts on this deck's unit; the menu picks another unit or individual packet within the unit.
    const data = course();
    const units = data ? data.units.filter(function (u) { return u.packet; }) : [];
    if (!units.length) { body.append(h("div", { class: "ui-empty", text: "This course has no unit packets yet." })); return {}; }
    let unitObj = units.find(function (u) { return u.id === data.unit; }) || units[0];
    let unit = unitObj.id, teacher = false;
    let selectedPdf = pickDefaultDoc(unitObj, data && data.page);

    const docSelect = h("select", { class: "ui-select ct-packet-doc", "aria-label": "Packet document", onchange: function () {
      selectedPdf = docSelect.value;
      paint();
    } });

    function rebuildDocMenu(u, autoPick) {
      docSelect.replaceChildren();
      const items = (u && u.items) || [];
      items.forEach(function (it) {
        docSelect.append(h("option", { value: it.pdf, text: "📄 " + it.title }));
      });
      if (u && u.packet) {
        docSelect.append(h("option", { value: u.packet, text: "📚 Full Unit Packet (All Printables)" }));
      }
      docSelect.style.display = items.length > 0 ? "" : "none";
      if (autoPick || !selectedPdf) {
        selectedPdf = pickDefaultDoc(u, data && data.page);
      }
      docSelect.value = selectedPdf;
      if (docSelect.value !== selectedPdf && u) {
        selectedPdf = u.packet;
        docSelect.value = selectedPdf;
      }
    }

    const head = h("div", { class: "ct-packet-head" },
      unitMenu(units, unit, null, function (v) {
        unit = v;
        unitObj = units.find(function (x) { return x.id === unit; }) || units[0];
        rebuildDocMenu(unitObj, true);
        paint();
      }),
      docSelect
    );

    if (data && data.teacher) {
      const key = h("button", { class: "ui-btn ui-small ct-packet-key", "aria-pressed": "false", text: "Answer key",
        title: "Show the teacher edition, with the answer keys", onclick: function () {
          teacher = !teacher; key.setAttribute("aria-pressed", String(teacher)); paint();
        } });
      head.append(key);
    }
    const fullBtn = h("button", {
      class: "ui-btn ui-small ct-packet-full",
      title: "Pop out packet full screen with annotation tools",
      onclick: function () {
        const u = units.find(function (x) { return x.id === unit; }) || units[0];
        const pdfPath = selectedPdf || u.packet;
        const itemObj = (u.items || []).find(function (it) { return it.pdf === pdfPath; });
        const label = itemObj ? itemObj.title : (u.title + (teacher ? " · Teacher edition" : " · Packet"));
        const src = new URL(resolveSrc(pdfPath), document.baseURI).href;
        if (window.PdfViewer && window.PdfViewer.openPopup) {
          window.PdfViewer.openPopup(src, label, 1, true);
        } else {
          window.open(src, "_blank", "noopener");
        }
      }
    }, icon("maximize"), h("span", { text: " Full screen" }));
    head.append(fullBtn);
    const pages = h("div", { class: "ct-packet-pages ct-nodrag" });
    body.append(head, pages);

    function resolveSrc(pdfPath) {
      if (!pdfPath) return "";
      if (/-packet\.pdf$/.test(pdfPath)) {
        return data.root + (teacher ? pdfPath.replace(/-packet\.pdf$/, "-teacher-packet.pdf") : pdfPath);
      }
      if (data && data.teacher && !teacher && !/-student\.pdf$/.test(pdfPath) && !/G6_Ancient_Egypt/i.test(pdfPath)) {
        return data.root + pdfPath;
      }
      return data.root + pdfPath;
    }

    function paint() {
      const u = units.find(function (x) { return x.id === unit; }) || units[0];
      const pdfPath = selectedPdf || u.packet;
      const itemObj = (u.items || []).find(function (it) { return it.pdf === pdfPath; });
      const label = itemObj ? itemObj.title : (u.title + (teacher ? " · Teacher edition" : " · Packet"));
      const box = h("div", { class: "pdfv pdfv-gallery", "data-layout": "gallery", "data-ink": "true", "data-prevent-swipe": "",
        "data-src": resolveSrc(pdfPath),
        "data-title": label });
      pages.replaceChildren(box);
      if (window.PdfViewer) window.PdfViewer.start(box);
      else document.addEventListener("pdf-viewer-ready", function () { window.PdfViewer.start(box); }, { once: true });
    }

    rebuildDocMenu(unitObj, true);
    paint();
    return {};
  }

  T.tool("packet", {
    title: "Packet", icon: "files", w: 220, minW: 170, maxW: 440, keys: [],
    // A sidebar at the left edge; the slides move over to make room. P opens and closes it.
    dock: "left", key: { keyCode: 80, key: "P" },
  }, class extends T.ToolElement {
    static shadow = false;
    static css = `
/* A sidebar: the unit menu, document menu, Answer key, and the pages */
.ct-body.ct-packet { padding: 12px 10px 10px; }
ct-packet { gap: 8px; }
.ct-packet-head { flex: none; display: flex; flex-wrap: wrap; gap: 6px; align-items: center; }
.ct-packet-head .ui-select { flex: 1 1 100%; font-size: 12.5px; }
.ct-packet-key { flex: none; font-size: 13px; white-space: nowrap; }
.ct-packet-key[aria-pressed="true"] { border-color: #e07b00; background: #fff7ee; color: #8a4500; }
.ct-packet-pages { flex: 1; min-height: 0; display: flex; }
.ct-packet-pages .pdfv { flex: 1; min-width: 0; min-height: 0; padding: 0; border: 0; border-radius: 0; background: transparent; }
.ct-packet-pages .pdfv-strip { flex: 1; min-height: 0; flex-direction: column; align-items: center; overflow-x: hidden; overflow-y: auto; }
.ct-packet-pages .pdfv-thumb { width: 100%; height: auto !important; aspect-ratio: 0.66; }
.ct-packet-pages .pdfv-bar { flex-wrap: wrap; font-size: 12px; }
.ct-packet-pages .pdfv-title { display: none; }   /* the menus above say which */
`;
    build(root) { this.api = build(root, this.panel) || {}; }
    refresh() { if (this.api.refresh) this.api.refresh(); }
    close() { if (this.api.close) this.api.close(); }
  });
})();
