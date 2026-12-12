# paper-math

**Formulas that look like a paper, in the documents your AI agent writes.**

English | [简体中文](README.zh-CN.md)

`paper-math` is a skill for [Claude Code](https://claude.com/product/claude-code). When a document, note, report or proof contains math, it has the agent write real LaTeX, compile it to a PDF with xelatex, and look at the rendered pages before handing the result over. No formulas typed as plain text or Unicode, and no raw `$…$` left showing where nothing renders it.

## The problem

Ask an agent for a derivation and the math usually arrives as one of these:

- plain text or Unicode:

  ```text
  ∇θ J(θ) = E_{τ~pθ}[ Σ_{t=0..T} γ^t ∇θ log πθ(a_t | s_t) G_t ]
  ```

- TeX source dumped into a place that does not render it;
- a document editor that renders only part of it. In Claude's Docs connector (as of December 2026) a formula shows up as an equation only when it is a display block, a `latex` code block; inline math inside a sentence stays plain text.

The same derivation, typeset by this skill:

![The policy gradient theorem and the start of its proof, typeset with paper-math](assets/policy-gradient-en.png)

The full example is [examples/policy-gradient-en/policy-gradient.pdf](examples/policy-gradient-en/policy-gradient.pdf) ([source](examples/policy-gradient-en/policy-gradient.tex)). There is a Chinese one next to it in [examples/policy-gradient-zh](examples/policy-gradient-zh).

## What the skill does

1. **Picks the channel** for what you asked for:

   | Deliverable | Route |
   | --- | --- |
   | Document, notes, report, handout, derivation, proof | PDF built from LaTeX (the default whenever there is more than a line or two of math) |
   | Markdown file (Obsidian, GitHub, VS Code) | `$…$` and `$$…$$`, plain TeX with no custom macros |
   | Claude Docs | display formulas only, as `latex` code blocks; derivation-heavy documents go to PDF instead |
   | Chat reply | short formulas inline; anything long goes to a PDF |

2. **Writes LaTeX from a template.** [`template-en.tex`](skills/paper-math/template-en.tex) (`article`) or [`template-zh.tex`](skills/paper-math/template-zh.tex) (`ctexart`, for Chinese or mixed text). Both give you the amsmath stack, theorem, lemma, definition and proof environments with one shared counter, a few macros (`\E`, `\dd`, `\argmax`, `\coloneqq`, …) and a compact title block.
3. **Builds and looks.** [`build.sh`](skills/paper-math/build.sh) runs `latexmk -xelatex`, prints the errors and the warnings that matter (overfull boxes, missing glyphs, undefined references), copies the PDF next to the source and renders each page to `build/page-N.png`. The agent opens those images and fixes what it sees before delivering.
4. **Follows paper conventions**: symbols defined before use, derivations aligned on `=` with one step per line, numbers only on equations that are referenced, upright operators, no Unicode math in the source. The full list is in [SKILL.md](skills/paper-math/SKILL.md).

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
- A TeX distribution that provides `xelatex` and `latexmk` (MacTeX, TeX Live or TinyTeX). The templates use only `amsmath`, `amssymb`, `amsthm`, `bm`, `xcolor` and `hyperref`, plus `ctex` for the Chinese one.
- macOS, for the page images. They come from a small Swift helper, so `swiftc` (Xcode Command Line Tools) gives you every page; without it you get page 1 through `sips`.

```bash
git clone https://github.com/XuyangZz/paper-math-skill.git
mkdir -p ~/.claude/skills
cp -R paper-math-skill/skills/paper-math ~/.claude/skills/
```

Then start a new Claude Code session; the skill is listed as `paper-math`. To check that TeX is found:

```bash
command -v latexmk xelatex
```

To update, pull and copy again:

```bash
git -C paper-math-skill pull
rm -rf ~/.claude/skills/paper-math
cp -R paper-math-skill/skills/paper-math ~/.claude/skills/
```

## Use

The skill is picked up from its description, so a plain request is enough:

> Write up the derivation of the policy gradient theorem as a short note.

The agent copies a template, writes the `.tex`, builds it, looks at the pages and gives you `notes.pdf` and `notes.tex`.

If you want it applied every time, rather than only when Claude decides it fits, add this to `~/.claude/CLAUDE.md` (the same text in English and Chinese is in [snippets/global-rule.md](snippets/global-rule.md)):

```markdown
## Math formatting

When a document or answer contains derivations or formulas (notes, reports, proofs, handouts), follow the `paper-math` skill:

- Write LaTeX, compile it to PDF, and look at the rendered pages before delivering. Never write formulas as plain text or Unicode.
- Default to a PDF for documents with formulas. Don't put them in Claude Docs unless I ask (inline math doesn't render there).
- In Markdown files use `$…$` and `$$…$$`.
```

You can also run the builder yourself:

```bash
bash ~/.claude/skills/paper-math/build.sh notes.tex                        # notes.pdf and build/page-N.png
PAPER_MATH_NO_IMAGES=1 bash ~/.claude/skills/paper-math/build.sh notes.tex  # compile and checks only
```

`build.sh doc.tex [scale] [max_pages]` takes an image scale (default 2) and a page limit for the images (default 6).

## Customizing

- **Paper size.** The templates use A4. For US Letter change `a4paper` to `letterpaper`.
- **Macros.** Edit the "math macros" block near the top of the template. Keep the names short and use them consistently.
- **Another package.** Check that it is installed first with `kpsewhich name.sty`. The templates avoid packages a minimal TeX Live may lack (for example `mathtools`), which is why `\coloneqq` is defined by hand.
- **Why xelatex.** It is what Chinese needs through `ctex`; English documents compile with it as well.

## What's in the repo

```text
skills/paper-math/    the skill: SKILL.md, build.sh, pdf2png.swift, template-en.tex, template-zh.tex
examples/             the policy gradient theorem, in English and Chinese (.tex and PDF)
tests/selftest.sh     builds both templates and both examples, checks that a broken file is flagged
snippets/             the optional global rule for CLAUDE.md
assets/               images used in this README
```

## Tested scope

Tested: Claude Code on macOS with TinyTeX (TeX Live 2026, latexmk 4.89). `bash tests/selftest.sh` builds the two templates and the two examples with no warnings, checks that a deliberately broken file is flagged, and checks that page images are produced.

Not tested: Linux, Windows, agents other than Claude Code, and Word output through pandoc. `SKILL.md` follows the generic Agent Skills layout, so it may load elsewhere, but I have not tried. The Chinese template relies on `ctex` picking up the Songti, Heiti and Kaiti fonts that ship with macOS.

The build checks typesetting, not mathematics. The agent can still get a step wrong, so read the proof.

## Related

[amelieloher/math-paper-skills](https://github.com/amelieloher/math-paper-skills) contains agent skills for writing research mathematics in LaTeX. It is aimed at writing papers; `paper-math` is about getting formulas right in the documents an agent hands you.

## License

[MIT](LICENSE) © 2026 XuyangZz
