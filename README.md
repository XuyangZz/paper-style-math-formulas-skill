# Paper-Style Math Formulas for Claude Code

**Formulas that look like a paper, in the answers and documents your AI agent writes.**

English | [简体中文](README.zh-CN.md)

`paper-style-math-formulas` (formerly `paper-math`) is a skill for [Claude Code](https://claude.com/product/claude-code). When an answer or a file contains math, it has the agent write real LaTeX. In chat that means formulas the client typesets (`$…$` inline, `$$…$$` for display, one derivation step per line), with no PDF in the way. When you ask for a document, it means LaTeX compiled to a PDF with xelatex, and the rendered pages checked before the result is handed over. No formulas typed as plain text or Unicode, and no raw `$…$` left showing where nothing renders it.

## The problem

Ask an agent for a derivation and the math usually arrives as one of these:

- plain text or Unicode:

  ```text
  ∇θ J(θ) = E_{τ~pθ}[ Σ_{t=0..T} γ^t ∇θ log πθ(a_t | s_t) G_t ]
  ```

- TeX source dumped into a place that does not render it;
- a document editor that renders only part of it. In Claude's Docs connector (as of December 2026) a formula shows up as an equation only when it is a display block, a `latex` code block; inline math inside a sentence stays plain text.

## Before and after

**In chat.** The same request in the Claude desktop app (Code tab): explain and derive the most important formula in information theory. The two images are excerpts of two separate runs, starting at Step 3 of the derivation, so the wording differs.

Without the skill, the formulas are plain text and Unicode inside code blocks: subscripts like `nᵢ`, sums like `Σᵢ`, and the justifications as bracketed text on the right.

![Before: the derivation's formulas written as Unicode text inside code blocks](assets/chat-before.png)

With the skill, the same steps are typeset: one step per line, aligned on `=`, each justification after its line, and the equation number at the end.

![After: the same derivation with typeset formulas, aligned one step per line](assets/chat-after.png)

**As a PDF.** When you ask for a document, the skill builds a PDF instead. The policy gradient derivation from the plain-text example above, typeset:

![The policy gradient theorem and the start of its proof, typeset with paper-style-math-formulas](assets/policy-gradient-en.png)

The full example is [examples/policy-gradient-en/policy-gradient.pdf](examples/policy-gradient-en/policy-gradient.pdf) ([source](examples/policy-gradient-en/policy-gradient.tex)). There is a Chinese one next to it in [examples/policy-gradient-zh](examples/policy-gradient-zh).

## What the skill does

1. **Picks the channel** for what you asked for:

   | Deliverable | Route |
   | --- | --- |
   | Chat reply: a question, an explanation, a derivation, a proof, however long | `$…$` and `$$…$$` in the reply itself, one derivation step per line; no PDF unless you ask |
   | Document, notes, report, handout that you ask for as a file | PDF built from LaTeX |
   | Markdown file (Obsidian, GitHub, VS Code) | `$…$` and `$$…$$`, plain TeX with no custom macros |
   | Claude Docs | display formulas only, as `latex` code blocks; derivation-heavy documents go to PDF instead |

2. **Answers in the chat, typeset.** The reply carries real LaTeX that the client renders: the result first in a box, then the derivation as an `aligned` block with one step per line, a short sentence before each formula, side notes in marked blocks. Nothing is compiled, so there is no wait.
3. **Writes LaTeX from a template** when you ask for a document. [`template-en.tex`](skills/paper-style-math-formulas/template-en.tex) (`article`) or [`template-zh.tex`](skills/paper-style-math-formulas/template-zh.tex) (`ctexart`, for Chinese or mixed text). Both give you the amsmath stack, theorem, lemma, definition and proof environments with one shared counter, a few macros (`\E`, `\dd`, `\argmax`, `\coloneqq`, …) and a compact title block.
4. **Builds and looks.** [`build.sh`](skills/paper-style-math-formulas/build.sh) runs `latexmk -xelatex`, prints the errors and the warnings that matter (overfull boxes, missing glyphs, undefined references), copies the PDF next to the source and renders each page to `build/page-N.png`. The agent opens those images and fixes what it sees before delivering.
5. **Follows paper conventions** in both routes: symbols defined before use, derivations aligned on `=` with one step per line, upright operators, no Unicode math in the source; in PDFs, numbers only on equations that are referenced. The full list is in [SKILL.md](skills/paper-style-math-formulas/SKILL.md).

What `build.sh` prints for a clean document:

```text
== latexmk exit status: 0
== warnings ==
== result: clean
== pdf: /path/to/notes.pdf (2 pages)
/path/to/build/page-1.png
/path/to/build/page-2.png
```

## Install

You need:

- [Claude Code](https://claude.com/product/claude-code).
- For chat replies: a client that renders `$…$` math. The Claude desktop app's Code tab does (see "Tested scope"). A plain terminal does not and shows the raw TeX; ask for a PDF there.
- For PDFs: a TeX distribution that provides `xelatex` and `latexmk` (MacTeX, TeX Live or TinyTeX). The templates use only `amsmath`, `amssymb`, `amsthm`, `bm`, `xcolor` and `hyperref`, plus `ctex` for the Chinese one.
- For the page images of PDFs: macOS. They come from a small Swift helper, so `swiftc` (Xcode Command Line Tools) gives you every page; without it you get page 1 through `sips`.

```bash
git clone https://github.com/XuyangZz/paper-style-math-formulas-skill.git
mkdir -p ~/.claude/skills
cp -R paper-style-math-formulas-skill/skills/paper-style-math-formulas ~/.claude/skills/
```

Then start a new Claude Code session; the skill is listed as `paper-style-math-formulas`. To check that TeX is found:

```bash
command -v latexmk xelatex
```

To update, pull and copy again:

```bash
git -C paper-style-math-formulas-skill pull
rm -rf ~/.claude/skills/paper-style-math-formulas
cp -R paper-style-math-formulas-skill/skills/paper-style-math-formulas ~/.claude/skills/
```

If you installed it under its old name, `paper-math`, delete that folder (`rm -rf ~/.claude/skills/paper-math`) and change the skill name in your `CLAUDE.md` rule to `paper-style-math-formulas`.

## Use

The skill is picked up from its description, so a plain request is enough. A question gets its answer in the chat:

> What is the most important formula in information theory? Derive it.

The agent replies with real LaTeX that the client typesets, and writes no file. Ask for a document and you get a PDF:

> Write up the derivation of the policy gradient theorem as a short PDF note.

The agent copies a template, writes the `.tex`, builds it, looks at the pages and gives you `notes.pdf` and `notes.tex`.

If you want it applied every time, rather than only when Claude decides it fits, add this to `~/.claude/CLAUDE.md` (the same text in English and Chinese is in [snippets/global-rule.md](snippets/global-rule.md)):

```markdown
## Math formatting

When an answer or document contains derivations or formulas, follow the `paper-style-math-formulas` skill:

- In chat, answer directly with LaTeX: `$…$` inline, `$$…$$` for display, one derivation step per line. Don't make a PDF unless I ask for a file. Never write formulas as plain text or Unicode.
- When I ask for a document (notes, report, handout, proof), write LaTeX, compile it to PDF, and look at the rendered pages before delivering. Don't put it in Claude Docs unless I ask (inline math doesn't render there).
- In Markdown files use `$…$` and `$$…$$`.
- If I tell you formulas show up as raw TeX in chat, use the PDF route instead.
```

You can also run the builder yourself:

```bash
bash ~/.claude/skills/paper-style-math-formulas/build.sh notes.tex                        # notes.pdf and build/page-N.png
PAPER_MATH_NO_IMAGES=1 bash ~/.claude/skills/paper-style-math-formulas/build.sh notes.tex  # compile and checks only
```

`build.sh doc.tex [scale] [max_pages]` takes an image scale (default 2) and a page limit for the images (default 6).

## Customizing

- **Paper size.** The templates use A4. For US Letter change `a4paper` to `letterpaper`.
- **Macros.** Edit the "math macros" block near the top of the template. Keep the names short and use them consistently.
- **Another package.** Check that it is installed first with `kpsewhich name.sty`. The templates avoid packages a minimal TeX Live may lack (for example `mathtools`), which is why `\coloneqq` is defined by hand.
- **Why xelatex.** It is what Chinese needs through `ctex`; English documents compile with it as well.

## What's in the repo

```text
skills/paper-style-math-formulas/    the skill: SKILL.md, build.sh, pdf2png.swift, template-en.tex, template-zh.tex
examples/                            the policy gradient theorem, in English and Chinese (.tex and PDF)
tests/selftest.sh                    builds both templates and both examples, checks that a broken file is flagged
snippets/                            the optional global rule for CLAUDE.md
assets/                              images used in this README
```

## Tested scope

Chat replies: tested in the Claude desktop app, Code tab. Inline `$…$`, display `$$…$$` and `aligned` blocks (with `\frac`, `\sum`, `\log`, `\mid`, `\,`) are typeset there. Other standard commands the skill uses (`\boxed`, `\operatorname`, `\text`) are expected to work but were not checked one by one. I have not tried the terminal version of Claude Code, which I expect to show raw TeX. The skill cannot see how a client renders a reply, so it sticks to plain TeX and relies on you telling it when formulas show up raw.

PDFs: tested with Claude Code on macOS with TinyTeX (TeX Live 2026, latexmk 4.89). `bash tests/selftest.sh` builds the two templates and the two examples with no warnings, checks that a deliberately broken file is flagged, and checks that page images are produced.

Not tested: Linux, Windows, agents other than Claude Code, other chat clients, and Word output through pandoc. `SKILL.md` follows the generic Agent Skills layout, so it may load elsewhere, but I have not tried. The Chinese template relies on `ctex` picking up the Songti, Heiti and Kaiti fonts that ship with macOS.

Neither route checks mathematics: the build checks typesetting, and chat checks nothing. The agent can still get a step wrong, so read the proof.

## Related

[amelieloher/math-paper-skills](https://github.com/amelieloher/math-paper-skills) contains agent skills for writing research mathematics in LaTeX. It is aimed at writing papers; `paper-style-math-formulas` is about getting formulas right in the answers and documents an agent hands you.

## License

[MIT](LICENSE) © 2026 XuyangZz
