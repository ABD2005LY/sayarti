# T-004: Proposal PDFs (English and Arabic)

| | |
|---|---|
| Sprint / date | Proposal · 2026-11-02 |
| Output | [`docs/submissions/01-proposal/`](../submissions/01-proposal/) |

## Goal

Deliver the proposal as a professional PDF, plus a full Arabic version.

## Steps

1. Wrote the content as structured HTML (one module per language) and a shared print stylesheet: A4, running header with the project and student, page numbers, a cover, a table of contents.
2. Drew the architecture and CI/CD diagrams as vector SVG; the Arabic versions are mirrored to read right to left.
3. Captured four prototype screens per language with a headless browser.
4. Printed to PDF with Chromium (Puppeteer). The table of contents uses two passes: print, find each section's page with pdf.js, print again with the numbers.
5. Reviewed every page of both files and fixed layout problems: headings left alone at a page bottom, small tables split across pages, long code blocks pushing white space, reversed Arabic page numbers.

## Decisions and problems

See the problems table in the [2026-11-02 journal](../journal/2026-11-02.md).

## ملخص بالعربي

حوّلنا البروبوزل إلى ملفي PDF بالإنجليزي والعربي بتصميم موحّد: غلاف، وفهرس بأرقام صفحات حقيقية، ومخططات، وصور من البروتوتايب. وراجعنا كل صفحة وأصلحنا مشاكل التنسيق.
