# Changelog

## 0.2.0 (2026-12-12)

- **Renamed** the skill from `paper-math` to `paper-style-math-formulas`. The folder `skills/paper-math/` is now `skills/paper-style-math-formulas/`, the `name` in `SKILL.md` changed with it, and the GitHub repository is now `paper-style-math-formulas-skill` (GitHub redirects the old address). If you installed the old name, delete `~/.claude/skills/paper-math`, install the new folder, and change the skill name in your `CLAUDE.md` rule.
- **Chat replies carry the math themselves.** Real LaTeX in the reply (`$…$`, `$$…$$`, `aligned` blocks, one derivation step per line, the result first), and no PDF unless you ask for a file. This replaces the 0.1.0 rule that more than a few lines of math in chat meant a PDF. If a client shows formulas as raw TeX, ask for a PDF; the skill switches to the PDF route for the rest of the session.
- `SKILL.md` gets a "Chat route" section with a layout recipe and a worked shape; the PDF route is unchanged, and the writing conventions are split into "both routes" and "PDF route only".
- `snippets/global-rule.md` and both READMEs follow, and the tested scope now says what was checked for chat (Claude desktop app, Code tab) and what was not (terminal, other clients).

## 0.1.0 (2026-12-12)

Initial release.

- `paper-math` skill: routes math in a deliverable to the right channel (PDF via LaTeX, Markdown, Claude Docs, chat), with writing conventions and a delivery checklist.
- English and Chinese LaTeX templates (xelatex; amsmath stack, theorem environments, compact title block).
- `build.sh`: compiles with latexmk and xelatex, reports errors and layout warnings, and renders the pages to PNG for checking (macOS).
- Worked example (policy gradient theorem) in English and Chinese, and a self-test.
