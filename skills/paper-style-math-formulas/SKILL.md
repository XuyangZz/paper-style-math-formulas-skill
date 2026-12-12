---
name: paper-style-math-formulas
description: Typeset formulas the way papers do, in chat replies and in files. Use whenever an answer or file contains math (公式, 推导, 证明, 笔记, 讲义, 文档, 报告), including a plain request to derive or explain something, or when the user says formulas look ugly. In chat, answer directly with real LaTeX (`$…$`, `$$…$$`), one derivation step per line, without making a PDF. When the user asks for a document or file, write LaTeX, compile it to PDF with the local TeX (xelatex, Chinese works) and check the rendered pages. Never write math as plain text or Unicode. Also gives the right math syntax for Markdown/Obsidian and Claude Docs targets.
license: MIT
compatibility: Chat replies need a client that renders `$…$` math (tested in the Claude desktop app, Code tab; a plain terminal is expected to show raw TeX). The PDF route is tested with Claude Code on macOS and needs xelatex and latexmk (TeX Live, MacTeX or TinyTeX); page images need macOS (Swift or sips).
metadata:
  version: "0.1.0"
---

# paper-style-math-formulas: formulas that look like a paper

Math written as plain text or Unicode (`x² + ∑ᵢ αᵢ`, `∂L/∂θ`), or as TeX in a place that does not render it, looks ugly. Deliver neither. Pick the channel below, write real TeX, and look at the rendered result before handing it over whenever you can see it.

`<skill-dir>` below means the folder that contains this SKILL.md.

## 1. Pick the channel

| Deliverable | What to do |
| --- | --- |
| Chat reply: a question, an explanation, a derivation or a proof, however long | Write the math in the reply itself with `$…$` and `$$…$$` (section 2). No PDF and no files unless the user asks for one. |
| A document the user asks for as a file (notes, report, handout, paper draft), or any request that names PDF, LaTeX or .tex | PDF route (section 3): write a `.tex` from a template, build it with `build.sh`, hand over the PDF and the `.tex`. |
| Markdown file (Obsidian, GitHub, VS Code) | `$…$` inline, `$$…$$` on their own lines. Not `\(…\)` or `\[…\]`. No space just inside the `$`. Inside Markdown tables write `\mid` rather than a bare vertical bar. |
| Claude Docs (docs connector) | Formulas render only as display blocks: a `latex` fenced code block of bare TeX (no `$`). Inline math is plain text there (as of this writing; the connector's own guide is the authority), so keep symbols inside sentences to a minimum and give every real formula its own block. For derivation-heavy documents, say so and produce the PDF instead. |
| Word (.docx) | Not covered by this skill's tests. If `command -v pandoc` succeeds it can usually convert LaTeX or Markdown to .docx with native equations: open the result and check it by eye, and tell the user it was not verified beyond that. Otherwise offer the PDF, and ask before installing anything. |

Questions are chat requests, however much math the answer needs: "explain", "derive", "prove", "why", 讲一讲, 推导一下. Requests for something to keep are file requests: "write it up", "make notes", "give me a handout", 整理成文档, 出一份 PDF. If it is unclear which, answer in chat; a long derivation may end with one line offering a PDF.

Chat, Markdown and Docs targets have no preamble, so write plain TeX there: spell out `\mathbb{E}`, `\mathrm{d}`, `\operatorname{…}`; `:=` instead of `\coloneqq`; no custom macros; `aligned` / `cases` / `matrix` only; no `\label` / `\eqref`; `\boldsymbol` instead of `\bm`.

If the user says formulas look ugly in chat, first check that the reply used real TeX in this plain form, one step per line. If their client shows raw `$…$` or backslashes, it does not render math: say so in one line and use the PDF route from then on.

## 2. Chat route

The client typesets the TeX, so there is nothing to compile and no tool call to make. Write plain TeX (see the paragraph under the table) and lay it out the way a derivation is laid out in a paper.

- Lead with the result. State the answer first as one display formula in `\boxed{}`, then derive it, ending where the derivation reaches that formula. For a theorem, state it first, then prove it.
- Inline `$…$` for a symbol or a short expression inside a sentence. Anything with a fraction, sum, integral or matrix is display math: a line with `$$`, the formula, a line with `$$`, and a blank line before and after. A literal dollar sign is `\$`.
- A derivation is one `aligned` block inside `$$`: aligned on `=`, `&=` on the continuation lines, one transformation per line, a short `\quad\text{(reason)}` after a step that is not obvious. To cite a line later, end it with `\qquad(1)`.
- One short sentence introduces each formula or block ("Substitute the definition:"). Keep derivation chains and long formulas out of paragraphs.
- Paragraphs of about three sentences. A long answer gets `###` headings and bold step labels (**Setup**, **Step 1**, **Conclusion**); a short answer needs neither.
- Side material (a numerical check, a hint, a common mistake) goes in a block quote that starts with a bold label, `> **Check.** …`, with inline math only.
- Define every symbol on first use and keep one notation throughout (section 4).

You cannot see how the client renders the reply, so check the source instead: every `$`, `\begin`, `\left` and `{` is closed, there are no Unicode math characters, and no macro from the templates is used.

The shape of a reply to "what is the variance in terms of moments?":

```markdown
$$
\boxed{\operatorname{Var}(X)=\mathbb{E}[X^2]-\bigl(\mathbb{E}[X]\bigr)^2}
$$

Write $\mu=\mathbb{E}[X]$ and expand the square in the definition:

$$
\begin{aligned}
\operatorname{Var}(X) &= \mathbb{E}\bigl[(X-\mu)^2\bigr]\\
                      &= \mathbb{E}[X^2]-2\mu\,\mathbb{E}[X]+\mu^2\\
                      &= \mathbb{E}[X^2]-\mu^2.
\end{aligned}
$$

> **Check.** For a fair coin $X\in\{0,1\}$: $\mathbb{E}[X^2]=\tfrac12$ and $\mu^2=\tfrac14$, so $\operatorname{Var}(X)=\tfrac14$.
```

## 3. PDF route

0. Check the tools once: `command -v latexmk xelatex`. If one is missing, tell the user which kind of TeX distribution to install (MacTeX, TeX Live or TinyTeX). Do not install anything without asking.
1. Copy `<skill-dir>/template-en.tex` (English) or `<skill-dir>/template-zh.tex` (Chinese, or Chinese mixed with English) next to the work (the user's project folder, or the working directory), rename it, fill it in.
2. Run `bash <skill-dir>/build.sh notes.tex`. It compiles with `latexmk -xelatex` (aux files in `build/`), prints errors and the warnings that matter (Overfull, Missing character, undefined references), copies the result to `notes.pdf`, and renders each page to `build/page-N.png`.
3. Open the PNGs with the Read tool and look: no equation in the margin, no `??`, no empty glyph boxes, numbering as intended. (`PAPER_MATH_NO_IMAGES=1` skips the images, for machines without a rasterizer.)
4. Fix and rebuild until the output ends with `== result: clean`. Split long equations with `aligned`; never shrink the font to make them fit.
5. Tell the user where `notes.pdf` and `notes.tex` are and show page 1.

The templates only use what a minimal TeX Live ships (amsmath, amssymb, amsthm, bm, xcolor, hyperref, and ctex for the Chinese one). Before adding another package, check that it exists with `kpsewhich name.sty`. Do not run `tlmgr install` without asking.

## 4. Writing conventions

Both routes:

- Setup first: define every symbol on first use, keep one notation throughout, state the assumptions, then Theorem / Lemma / Proof / Remark.
- Derivations: align on `=`, start continuation lines with `&=`, one transformation per line. Justify a non-obvious step with a short note (`\quad\text{(Jensen)}`).
- Upright operators: `\operatorname{…}` (`argmax`, `Var`, `tr`, `softmax`, `KL`). Conditional bar `\mid`. Words inside math in `\text{…}`.
- Delimiters: `\left…\right` or `\bigl…\bigr` around tall content.
- Vectors and matrices: pick `\boldsymbol{x}` or `\mathbf{x}` once; transpose `^{\top}`; norms `\lVert x\rVert`; `\mathbb{E}`, `\mathbb{R}`, `\mathcal{L}`.
- Big fractions, sums and matrices go in display math; inline stays small. `\boxed{}` only for the final result.
- Never type Unicode math characters (∑ ∇ ≤) into TeX source. No `\over`, no `\bf`.

PDF route only:

- `equation` + `aligned` (one number) or `align` (a number per line, `\notag` where unreferenced). `\overset{\text{(a)}}{=}` with (a) explained in the next sentence.
- Number only what is referenced: `\label{eq:…}` + `\eqref`; `equation*` / `align*` otherwise.
- The templates provide `\dd` (differential), `\coloneqq` (definitions), `\bm{x}` (bold symbols) and a few operators; add others with `\DeclareMathOperator`.
- No `$$…$$` in LaTeX source (use `equation` or `\[…\]`).
- Chinese text is fine in the body of the Chinese template (ctexart + xelatex). Chinese words inside math go in `\text{…}`; Chinese punctuation stays outside math.
- Tables with `booktabs` (add it after checking with `kpsewhich booktabs.sty`). Keep the page one column, A4, 11 pt: the look of a paper draft.

## 5. Before delivering

- Chat: the TeX source is balanced and plain (section 2), every symbol is defined, and the result is stated once, in a box. You cannot see the client's rendering; if the user reports raw TeX, switch to the PDF route.
- PDF: the build ended with `== result: clean`, and every page image was actually looked at. The equations referenced in the text carry numbers.
- Say honestly what was not checked (for example, "page 3 not rendered"). Neither route checks whether the mathematics is correct: the build checks typesetting, and chat checks nothing.
