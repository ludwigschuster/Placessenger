#!/usr/bin/env python3
"""Keep the roadmap image and its Markdown summaries in sync.

Run from the repository with Python 3; no third-party packages are needed.
The script renders status supplied by the maintainer. It does not infer that
a milestone is complete from commits, tests, or the passage of time.
"""

import argparse
import json
import math
import sys
from datetime import date
from pathlib import Path
from xml.sax.saxutils import escape


LABELS = {
    "done": "Klappt schon",
    "in_progress": "In Arbeit",
    "needs_check": "Noch prüfen",
    "planned": "Geplant",
}


def load_data(path):
    data = json.loads(path.read_text(encoding="utf-8"))
    date.fromisoformat(data["updated"])
    if not isinstance(data["title"], list) or len(data["title"]) != 2:
        raise ValueError("title must contain two lines")
    if not isinstance(data["steps"], list) or not data["steps"]:
        raise ValueError("steps must be a non-empty list")
    identifiers = set()
    for step in data["steps"]:
        if step["id"] in identifiers or not step["id"]:
            raise ValueError("milestone IDs must be non-empty and unique")
        identifiers.add(step["id"])
        if step["status"] not in LABELS:
            raise ValueError("unknown status: " + step["status"])
        if not isinstance(step["lines"], list) or len(step["lines"]) != 3:
            raise ValueError("each milestone needs three short description lines")
        strings = [step["id"], step["title"], step["footer"], step["result"]] + step["lines"]
        if any(not isinstance(value, str) or not value.strip() for value in strings):
            raise ValueError("milestone text must be non-empty strings")
        if any(len(value) > 46 for value in step["lines"]):
            raise ValueError("shorten description lines to at most 46 characters")
        if len(step["title"]) > 40 or len(step["footer"]) > 52:
            raise ValueError("shorten milestone titles or footers to fit the image")
    return data


def german_date(value):
    current = date.fromisoformat(value)
    months = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]
    return f"{current.day}. {months[current.month - 1]} {current.year}"


def svg(data):
    rows = math.ceil(len(data["steps"]) / 2)
    bottom = 240 + 282 * rows
    height = bottom + 162
    output = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="{height}" viewBox="0 0 1200 {height}" role="img" aria-labelledby="title desc">',
        '<title id="title">Placessenger – was ich gerade baue</title>',
        '<desc id="desc">Ein persönliches Projekt mit Unterstützung von KI. ' + escape('; '.join(step["title"] + ': ' + LABELS[step["status"]] for step in data["steps"])) + '.</desc>',
        f'<rect width="1200" height="{height}" rx="24" fill="#092b23"/>',
    ]

    def text(x, y, value, size=20, fill="#f4f6ed", bold=False, max_width=None):
        if max_width:
            size = min(size, max_width / max(1, len(value) * 0.62))
        output.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans, Arial, sans-serif" font-size="{size:.2f}" font-weight="{600 if bold else 400}" fill="{fill}">{escape(value)}</text>')

    def box(x, y, w, h, fill, stroke, radius=18, width=1):
        output.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>')

    for index in range(7):
        shift = index * 24
        output.append(f'<path d="M {715+shift} -30 C {690+shift} 35 {860+shift} 52 {815+shift} 125 C {765+shift} 205 {910+shift} 190 {930+shift} 240" fill="none" stroke="#b4d79a" stroke-opacity="0.13" stroke-width="1.5"/>')
    text(56, 66, "PLACESSENGER / WAS ICH GERADE BAUE", 16, "#bdd7bb", True)
    text(56, 126, data["title"][0], 42, bold=True, max_width=820)
    text(56, 178, data["title"][1], 42, bold=True, max_width=1040)
    text(56, 218, data["subtitle"], 21, "#c1d9bf", max_width=1040)
    box(941, 40, 203, 44, "#153d31", "#52765b", radius=22)
    text(977, 69, "iOS zuerst", 20, "#e7efd7", True)
    output.append('<path d="M56 246 H1144" stroke="#315549"/>')

    for index, step in enumerate(data["steps"]):
        x, y = 56 + (index % 2) * 562, 276 + (index // 2) * 282
        status = step["status"]
        light = status in {"done", "in_progress", "needs_check"}
        background = {"done": "#eaf1e7", "in_progress": "#d9ecc7", "needs_check": "#eee5c6", "planned": "#123c31"}[status]
        line = "#a8d675" if status == "in_progress" else "#ab9963" if status == "needs_check" else "#3a6051"
        ink, muted, label = ("#123b2b", "#355344", "#285a3d") if light else ("#f1f3e7", "#c6d6c9", "#b2c7b8")
        box(x, y, 526, 246, background, line, width=2 if status == "in_progress" else 1)
        cx, cy = x + 31, y + 32
        if status == "done":
            output.append(f'<circle cx="{cx}" cy="{cy}" r="8" fill="#327649"/><path d="M{cx-4} {cy} l3 3 l5 -6" stroke="white" stroke-width="1.8" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
        else:
            output.append(f'<circle cx="{cx}" cy="{cy}" r="7" fill="none" stroke="{label}" stroke-width="1.4"/>')
            if status == "in_progress":
                output.append(f'<circle cx="{cx}" cy="{cy}" r="3.5" fill="{label}"/>')
        text(x + 49, y + 37, LABELS[status].upper(), 14, label, True, 350)
        text(x + (432 if step["id"] == "START" else 462), y + 37, step["id"], 14, label, True, 65)
        text(x + 25, y + 88, step["title"], 25, ink, True, 476)
        for line_index, value in enumerate(step["lines"]):
            text(x + 25, y + 125 + line_index * 30, value, 20, muted, max_width=476)
        output.append(f'<path d="M{x+25} {y+207} H{x+501}" stroke="{line}" stroke-opacity="0.65"/>')
        text(x + 25, y + 229, step["footer"], 12, label, True, 476)
    text(56, bottom + 55, "SPÄTER", 14, "#b9d1b8", True)
    text(56, bottom + 89, data["later"], 22, "#eef2df", max_width=1088)
    text(56, bottom + 132, "Stand " + german_date(data["updated"]) + " · Der Plan kann sich beim Bauen ändern.", 14, "#aac0af", max_width=1088)
    return "\n".join(output + ["</svg>"]) + "\n"


def summary(data):
    active = [step["title"] for step in data["steps"] if step["status"] == "in_progress"]
    needs_check = [step["title"] for step in data["steps"] if step["status"] == "needs_check"]
    if active:
        progress = "Gerade dran: " + ", ".join("**" + title + "**" for title in active) + "."
    elif needs_check:
        progress = "Noch zu prüfen: " + ", ".join("**" + title + "**" for title in needs_check) + "."
    else:
        progress = "Den aktuellen Stand halte ich in der Roadmap fest."
    return (
        "Ich entwickle Placessenger mit Unterstützung von KI. Hier zeige ich, was schon klappt und was ich als Nächstes baue.\n\n"
        + progress + "\n\n"
        + "[![Placessenger: was schon klappt, woran ich arbeite und was danach kommt.](docs/assets/placessenger-roadmap.svg)](docs/ROADMAP.md)\n\n"
        + "Die [Roadmap](docs/ROADMAP.md) zeigt auch, was ich noch prüfen muss. Einen festen Veröffentlichungstermin gibt es noch nicht."
    )


def overview(data):
    def cell(value):
        return value.replace("|", "\\|").replace("\n", " ")
    lines = [
        "![Placessenger: was schon klappt, woran ich arbeite und was danach kommt.](assets/placessenger-roadmap.svg)",
        "", "| Schritt | Stand | Woran ich es erkenne |", "|---|---|---|",
    ]
    for step in data["steps"]:
        title = step["title"] if step["id"] == "START" else step["id"] + " – " + step["title"]
        lines.append("| " + " | ".join(map(cell, [title, LABELS[step["status"]], step["result"]])) + " |")
    lines += ["", "Stand: " + german_date(data["updated"]) + ". „Noch prüfen“ heißt: Es ist etwas gebaut, aber wichtige Prüfungen oder mein eigenes Ausprobieren stehen noch aus."]
    return "\n".join(lines)


def replace_block(content, name, replacement):
    start = f"<!-- placessenger-roadmap:{name}:start -->"
    end = f"<!-- placessenger-roadmap:{name}:end -->"
    if content.count(start) != 1 or content.count(end) != 1:
        raise ValueError(f"expected exactly one {name} marker pair")
    begin = content.index(start) + len(start)
    finish = content.index(end)
    if finish < begin:
        raise ValueError("roadmap markers are in the wrong order")
    return content[:begin] + "\n" + replacement + "\n" + content[finish:]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="report stale outputs without writing")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1], help="repository root")
    args = parser.parse_args()
    root = args.root.resolve()
    try:
        data = load_data(root / "docs/roadmap.json")
        readme, roadmap = root / "README.md", root / "docs/ROADMAP.md"
        outputs = {
            root / "docs/assets/placessenger-roadmap.svg": svg(data),
            readme: replace_block(readme.read_text(encoding="utf-8"), "summary", summary(data)),
            roadmap: replace_block(roadmap.read_text(encoding="utf-8"), "overview", overview(data)),
        }
        changed = [path for path, value in outputs.items() if not path.exists() or path.read_bytes() != value.encode("utf-8")]
        if args.check:
            for path in changed:
                print("Out of date: " + str(path.relative_to(root)))
            return 1 if changed else 0
        for path in changed:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(outputs[path].encode("utf-8"))
            print("Updated: " + str(path.relative_to(root)))
        return 0
    except (OSError, ValueError, KeyError, TypeError) as error:
        print("Roadmap: " + str(error), file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
