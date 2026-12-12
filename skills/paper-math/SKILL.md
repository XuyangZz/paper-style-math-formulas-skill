---
name: paper-math
description: Typeset formulas the way papers do. Use when producing a document, notes, report, handout, derivation or proof that contains math (公式, 推导, 证明, 笔记, 讲义, 文档, 报告), or when the user says formulas look ugly. Writes real LaTeX, compiles it to PDF with the local TeX (xelatex, Chinese works) and checks the rendered pages. Never write math as plain text or Unicode. Also gives the right math syntax for Markdown/Obsidian and Claude Docs targets.
license: MIT
compatibility: Tested with Claude Code on macOS. Needs xelatex and latexmk (TeX Live, MacTeX or TinyTeX). Page images need macOS (Swift or sips).
metadata:
  version: "0.1.0"
---

# paper-math: formulas that look like a paper

Math written as plain text or Unicode (`x² + ∑ᵢ αᵢ`, `∂L/∂θ`), or as TeX in a place that does not render it, looks ugly. Deliver neither. Pick the channel below, write real TeX, and look at the rendered result before handing it over.

`<skill-dir>` below means the folder that contains this SKILL.md.

## 1. Pick the channel

| Deliverable | What to do |
| --- | --- |
| Document, notes, report, handout, derivation or proof (the default whenever there is more than a line or two of math) | PDF route (section 2): write a `.tex` from a template, build it with `build.sh`, hand over the PDF and the `.tex`. |
| Markdown file (Obsidian, GitHub, VS Code) | `$…$` inline, `$$…$$` on their own lines. Not `\(…\)` or `\[…\]`. No space just inside the `$`. Inside Markdown tables write `\mid` rather than a bare vertical bar. |
| Claude Docs (docs connector) | Formulas render only as display blocks: a `latex` fenced code block of bare TeX (no `$`). Inline math is plain text there (as of this writing; the connector's own guide is the authority), so keep symbols inside sentences to a minimum and give every real formula its own block. For derivation-heavy documents, say so and produce the PDF instead. |
| Chat reply | One or two short formulas: `$…$` / `$$…$$`. More than a few lines of math, or the user has complained about how it looks: make the PDF and show the page images. |
| Word (.docx) | Not covered by this skill's tests. If `command -v pandoc` succeeds it can usually convert LaTeX or Markdown to .docx with native equations: open the result and check it by eye, and tell the user it was not verified beyond that. Otherwise offer the PDF, and ask before installing anything. |

Markdown and Docs targets have no preamble, so write plain TeX there: spell out `\mathbb{E}`, `\mathrm{d}`, `\operatorname{…}`; `:=` instead of `\coloneqq`; no custom macros; `aligned` / `cases` / `matrix` only; no `\label` / `\eqref`; `\boldsymbol` instead of `\bm`.

## 2. PDF route

0. Check the tools once: `command -v latexmk xelatex`. If one is missing, tell the user which kind of TeX distribution to install (MacTeX, TeX Live or TinyTeX). Do not install anything without asking.
1. Copy `<skill-dir>/template-en.tex` (English) or `<skill-dir>/template-zh.tex` (Chinese, or Chinese mixed with English) next to the work (the user's project folder, or the working directory), rename it, fill it in.
2. Run `bash <skill-dir>/build.sh notes.tex`. It compiles with `latexmk -xelatex` (aux files in `build/`), prints errors and the warnings that matter (Overfull, Missing character, undefined references), copies the result to `notes.pdf`, and renders each page to `build/page-N.png`.
3. Open the PNGs with the Read tool and look: no equation in the margin, no `??`, no empty glyph boxes, numbering as intended. (`PAPER_MATH_NO_IMAGES=1` skips the images, for machines without a rasterizer.)
4. Fix and rebuild until the output ends with `== result: clean`. Split long equations with `aligned`; never shrink the font to make them fit.
5. Tell the user where `notes.pdf` and `notes.tex` are and show page 1.

The templates only use what a minimal TeX Live ships (amsmath, amssymb, amsthm, bm, xcolor, hyperref, and ctex for the Chinese one). Before adding another package, check that it exists with `kpsewhich name.sty`. Do not run `tlmgr install` without asking.

## 3. Writing conventions

- Setup first: define every symbol on first use, keep one notation throughout, state the assumptions, then Theorem / Lemma / Proof / Remark.
- Derivations: `equation` + `aligned` (one number) or `align` (a number per line, `\notag` where unreferenced). Align on `=`, start continuation lines with `&=`, one transformation per line. Justify a non-obvious step with a short note (`\quad\text{(Jensen)}`) or `\overset{\text{(a)}}{=}` and explain (a) in the next sentence.
- Number only what is referenced: `\label{eq:…}` + `\eqref`; `equation*` / `align*` otherwise.
- Upright operators: `\operatorname{…}` or `\DeclareMathOperator` (`argmax`, `Var`, `tr`, `softmax`, `KL`). Differential `\dd`. Conditional bar `\mid`. Words inside math in `\text{…}`.
- Delimiters: `\left…\right` or `\bigl…\bigr` around tall content.
- Vectors and matrices: pick `\bm{x}` or `\mathbf{x}` once; transpose `^{\top}`; norms `\lVert x\rVert`; `\mathbb{E}`, `\mathbb{R}`, `\mathcal{L}`.
- Big fractions, sums and matrices go in display math; inline stays small. Definitions with `\coloneqq`; `\boxed{}` only for the final result.
- Never type Unicode math characters (∑ ∇ ≤) into TeX source. No `$$…$$` in LaTeX (use `equation` or `\[…\]`), no `\over`, no `\bf`.
- Chinese text is fine in the body of the Chinese template (ctexart + xelatex). Chinese words inside math go in `\text{…}`; Chinese punctuation stays outside math.
- Tables with `booktabs` (add it after checking with `kpsewhich booktabs.sty`). Keep the page one column, A4, 11 pt: the look of a paper draft.

## 4. Before delivering

- The build ended with `== result: clean`, and every page image was actually looked at.
- Every symbol is defined, and the equations referenced in the text carry numbers.
- Say honestly what was not checked (for example, "page 3 not rendered"). The build checks typesetting, not whether the mathematics is correct.
