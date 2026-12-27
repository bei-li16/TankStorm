"""Render the two design PDFs and audit page bounds, text and destinations.

Images are review intermediates. Delete the output directory after visual QA.
Requires pypdf, pdfplumber, pypdfium2 and Pillow.
"""
import json
import re
from pathlib import Path
import sys

import pdfplumber
import pypdfium2 as pdfium
from PIL import Image, ImageDraw, ImageFont
from pypdf import PdfReader

ROOT = Path(__file__).resolve().parents[2]
GENERATED = ROOT / "docs/70-architecture-design/generated"
baseline = json.loads((GENERATED / "baseline.json").read_text(encoding="utf-8-sig"))
version, commit = baseline["application"], baseline["commit"]
if not re.fullmatch(r"\d+\.\d+\.\d+", version) or not re.fullmatch("[0-9a-f]{40}", commit):
    raise SystemExit("Invalid version or commit in baseline.json")
edition = (GENERATED / "edition.tex").read_text(encoding="utf-8-sig").splitlines()
for field, value in {
    "TSVersion": version, "TSCommit": commit, "TSShort": commit[:7],
    "TSCommitDate": baseline["commitDate"], "TSDocDate": baseline["documentDate"],
    "TSTestFiles": baseline["testFiles"], "TSTests": baseline["tests"],
}.items():
    if rf"\newcommand{{\{field}}}{{{value}}}" not in edition:
        raise SystemExit(f"edition.tex differs from baseline.json ({field})")


def compact(text):
    return "".join(text.split())


def link_page(dest, named, page_numbers, reader):
    """Resolve named and explicit local destinations to physical PDF page numbers."""
    if hasattr(dest, "get_object"):
        dest = dest.get_object()
    if isinstance(dest, str):
        target = named.get(dest) or named.get(dest.lstrip("/"))
        if target is not None:
            index = reader.get_destination_page_number(target)
            if index is not None and 0 <= index < len(reader.pages):
                return index + 1
    elif isinstance(dest, list) and dest:
        page_ref = dest[0]
        if not hasattr(page_ref, "idnum"):
            page_ref = getattr(page_ref, "indirect_reference", None)
        if page_ref is not None:
            return page_numbers.get(page_ref.idnum)
    return None


OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "tmp/design-docs/visual"
OUT.mkdir(parents=True, exist_ok=True)
targets = [
    ("architecture", ROOT / f"docs/70-architecture-design/TankStorm-Architecture-v{version}.pdf"),
    ("detailed", ROOT / f"docs/71-detailed-design/TankStorm-Detailed-Design-v{version}.pdf"),
]
summary = []
for name, path in targets:
    reader = PdfReader(path)
    raster = pdfium.PdfDocument(path)
    doc_out = OUT / name
    doc_out.mkdir(exist_ok=True)
    texts = []
    issues = []
    count = len(reader.pages)
    outlines = []

    chapters = []

    def inspect_outline(items, depth=0):
        for item in items:
            if isinstance(item, list):
                inspect_outline(item, depth + 1)
            else:
                index = reader.get_destination_page_number(item)
                if index is None or not 0 <= index < count:
                    issues.append({"kind": "bad_outline", "title": item.title})
                elif depth == 0:
                    chapters.append(index + 1)
                outlines.append({"title": item.title, "page": index + 1 if index is not None else None})

    inspect_outline(reader.outline)
    if not chapters:
        issues.append({"kind": "missing_bookmarks"})
    # Both books have one cover, then the table of contents, then numbered chapters.
    first_body = min((p for p in chapters if p > 2), default=count + 1)
    named = reader.named_destinations
    page_numbers = {p.indirect_reference.idnum: i + 1 for i, p in enumerate(reader.pages)}
    toc_links = []
    with pdfplumber.open(path) as positioned:
        for index, page in enumerate(reader.pages):
            text = page.extract_text() or ""
            texts.append(text)
            if not text.strip():
                issues.append({"kind": "empty_page", "page": index + 1})
            if "\ufffd" in text or "??" in text:
                issues.append({"kind": "replacement_or_unresolved", "page": index + 1})
            if 1 < index + 1 < first_body:
                for ref in (page["/Annots"] if "/Annots" in page else []):
                    annotation = ref.get_object()
                    if annotation.get("/Subtype") != "/Link":
                        continue
                    action = annotation["/A"] if "/A" in annotation else {}
                    if "/Dest" not in annotation and action.get("/S") != "/GoTo":
                        continue
                    dest = annotation.get("/Dest", action.get("/D"))
                    target = link_page(dest, named, page_numbers, reader)
                    if target is None or target < first_body:
                        issues.append({"kind": "bad_toc_link", "page": index + 1, "dest": str(dest)})
                    else:
                        toc_links.append({"page": index + 1, "target": target})
            for char in positioned.pages[index].chars:
                if char["x0"] < -0.5 or char["x1"] > float(page.mediabox.width) + 0.5 or char["top"] < -0.5 or char["bottom"] > float(page.mediabox.height) + 0.5:
                    issues.append({"kind": "out_of_page", "page": index + 1, "text": char["text"]})
            bitmap = raster[index].render(scale=1.7)
            image = bitmap.to_pil().convert("RGB")
            image.save(doc_out / f"page-{index + 1:02}.png")
            bitmap.close()
    if not toc_links or "目录" not in compact("".join(texts[1:first_body - 1])):
        issues.append({"kind": "missing_toc_or_links"})
    for target in sorted(set(chapters) - {link["target"] for link in toc_links}):
        if target >= first_body:
            issues.append({"kind": "chapter_missing_toc_link", "page": target})
    whole = compact("".join(texts))
    cover = compact(texts[0])
    for field, value in [("version", "v" + version), ("commit", commit),
                         ("documentDate", baseline["documentDate"]), ("commitDate", baseline["commitDate"])]:
        if value not in cover:
            issues.append({"kind": "cover_mismatch", "field": field, "expected": value})
    if "坦克风云" not in whole:
        issues.append({"kind": "missing_chinese_text"})
    terms = ["viewToken", "存档", "回放", "备份", "增量", "混音器", "等级牌", "源码素材包",
             "assets:check", str(baseline["tests"]) + "项测试"]
    terms += (["未破防", "单次制造", "Attack", "归队", "expectedSaveId", "战力", "科研"]
              if name == "detailed" else ["Godot", "NativeStore", "缓存", "迁移"])
    for term in terms:
        if term not in whole:
            issues.append({"kind": "missing_expected_term", "term": term})
    (doc_out / "extracted.txt").write_text("\n\f\n".join(texts), encoding="utf-8")
    font = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 18)
    for start in range(0, count, 6):
        sheet = Image.new("RGB", (900, 1980), "#dfe6e2")
        draw = ImageDraw.Draw(sheet)
        for offset, index in enumerate(range(start, min(start + 6, count))):
            page_image = Image.open(doc_out / f"page-{index + 1:02}.png")
            page_image.thumbnail((420, 605))
            x, y = 15 + (offset % 2) * 450, 30 + (offset // 2) * 655
            sheet.paste(page_image, (x, y))
            draw.text((x, y + 610), f"{name} | PDF page {index + 1} / {count}", fill="#183630", font=font)
        sheet.save(OUT / f"{name}-contact-{start // 6 + 1:02}.png")
    summary.append({"document": name, "version": version, "commit": commit,
                    "pages": count, "bytes": path.stat().st_size, "characters": sum(map(len, texts)),
                    "outlines": outlines, "toc_link_count": len(toc_links),
                    "toc_links": toc_links, "checked_terms": terms, "issues": issues})
    raster.close()
(OUT / "inspection.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps([{k: v for k, v in item.items() if k not in ("outlines", "toc_links")} for item in summary], ensure_ascii=False, indent=2))
if any(item["issues"] for item in summary):
    raise SystemExit(1)
