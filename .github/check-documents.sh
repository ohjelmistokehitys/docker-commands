#!/usr/bin/env bash
set -euo pipefail

output_dir=${1:?Pass the directory containing the generated documents}

python3 - "$output_dir" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import re
import subprocess
import sys


class BodyText(HTMLParser):
    def __init__(self):
        super().__init__()
        self.in_body = False
        self.parts = []

    def handle_starttag(self, tag, attrs):
        if tag == "body":
            self.in_body = True

    def handle_endtag(self, tag):
        if tag == "body":
            self.in_body = False

    def handle_data(self, data):
        if self.in_body:
            self.parts.append(data)


def fail(message):
    sys.exit(message)


def normalize(text):
    return re.sub(r"\s+", " ", text).strip()


sources = sorted(Path("docs").glob("*.md"))
if not sources:
    fail("No Markdown sources found in docs/.")

output = Path(sys.argv[1])
html = output / "documents.html"
pdf = output / "documents.pdf"
if not html.is_file() or not html.stat().st_size:
    fail(f"Missing or empty output: {html}")
if not pdf.is_file() or not pdf.stat().st_size:
    fail(f"Missing or empty output: {pdf}")

html_text = html.read_text(encoding="utf-8")
if not re.search(r"<!doctype\s+html\b", html_text, re.IGNORECASE):
    fail(f"Not a standalone HTML document: {html}")
parser = BodyText()
parser.feed(html_text)

result = subprocess.run(
    ["pdftotext", str(pdf), "-"], capture_output=True, text=True
)
if result.returncode:
    fail(f"Cannot read PDF {pdf}: {result.stderr.strip()}")

documents = {
    str(html): normalize(" ".join(parser.parts)),
    str(pdf): normalize(result.stdout),
}
positions = {name: 0 for name in documents}
for source in sources:
    lines = source.read_text(encoding="utf-8").splitlines()
    if not lines or not lines[0].startswith("# "):
        fail(f"Expected a first-level title on the first line of {source}.")
    title = normalize(lines[0][2:])
    if not title:
        fail(f"Expected a nonempty title in {source}.")
    for name, text in documents.items():
        position = text.find(title, positions[name])
        if position < 0:
            fail(f"{name} is missing the title from {source} or it is out of order.")
        positions[name] = position + len(title)

print("Combined HTML and PDF contain all source titles in order.")
PY
