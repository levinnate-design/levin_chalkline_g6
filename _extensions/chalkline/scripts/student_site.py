"""Tidy the student site (the default build, `_quarto-student.yml`) after each render.

Runs after each render (`post-render` in the extension's _extension.yml) and does nothing in the teacher build.
Quarto leaves the pages the student site skips (the teachers-only "drafts" listed at the end of
_quarto-student.yml) as empty stub pages, and still writes their PDFs. This deletes them,
so the student site only holds what's meant for students. It also removes the vocab
app's teacher page (vocab by STEM Lab lesson).
"""

import os
import re
from pathlib import Path

import yaml

from extension import ROOT  # noqa: E402  (the course folder)
TEACHER_ONLY = ["vocab/app/lessons.html"]


def is_student_build():
    return ("teacher" not in os.environ.get("QUARTO_PROFILE", "").split(",")
            and "teacher" not in os.environ.get("QUARTO_PROJECT_OUTPUT_DIR", ""))


def main():
    if not is_student_build():
        return
    out_dir = ROOT / os.environ.get("QUARTO_PROJECT_OUTPUT_DIR", "_site")
    profile = yaml.safe_load((ROOT / "_quarto-student.yml").read_text(encoding="utf-8"))
    removed = 0
    for draft in profile["website"].get("drafts") or []:
        for suffix in (".html", ".pdf", ".docx"):
            out = out_dir / Path(draft).with_suffix(suffix)
            if out.exists():
                out.unlink()
                removed += 1
    for rel in TEACHER_ONLY:
        if (out_dir / rel).exists():
            (out_dir / rel).unlink()
            removed += 1
    if removed:
        print(f"student_site: removed {removed} teachers-only files")
    unlink_nav(out_dir, profile["website"].get("drafts") or [])


def unlink_nav(out_dir, drafts):
    """G6: drop the previous/next page buttons (and <link rel=prev/next>) that point at a removed page,
    e.g. around a unit hidden from students with `audience: [teacher]` on its index.qmd."""
    gone = {Path(d).with_suffix(".html").as_posix() for d in drafts}
    if not gone:
        return
    fixed = 0
    for page in out_dir.rglob("*.html"):
        text = page.read_text(encoding="utf-8", errors="ignore")
        if "nav-page" not in text and 'rel="next"' not in text and 'rel="prev"' not in text:
            continue

        def dead(href):
            target = (page.parent / href).resolve()
            try:
                return target.relative_to(out_dir.resolve()).as_posix() in gone
            except ValueError:
                return False

        new = re.sub(r'<link href="([^"]+)" rel="(?:next|prev)">\s*',
                     lambda m: "" if dead(m.group(1)) else m.group(0), text)
        new = re.sub(r'(<div class="nav-page nav-page-(?:previous|next)">)\s*<a href="([^"]+)".*?</a>',
                     lambda m: m.group(1) if dead(m.group(2)) else m.group(0), new, flags=re.S)
        if new != text:
            page.write_text(new, encoding="utf-8")
            fixed += 1
    if fixed:
        print(f"student_site: removed links to teachers-only pages from {fixed} page buttons")



if __name__ == "__main__":
    main()
