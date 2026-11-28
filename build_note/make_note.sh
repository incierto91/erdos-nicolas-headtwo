#!/usr/bin/env bash
# note.md -> note.pdf (pandoc -> HTML with MathML -> headless Chrome); used because the box lacks xcolor.sty for pdflatex.
cd "$(dirname "$0")/.."
pandoc note.md -s --mathml --css build_note/style.css --embed-resources -o build_note/note.html
google-chrome --headless=new --no-sandbox --no-pdf-header-footer --print-to-pdf=note.pdf build_note/note.html
