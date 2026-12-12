#!/usr/bin/env bash
# selftest.sh: build both templates and both examples with build.sh, check that a deliberately
# broken fixture is flagged, and check the skill metadata.
#
# usage: bash tests/selftest.sh
# On macOS it also checks that page images are produced (skip with PAPER_MATH_NO_IMAGES=1).
set -u

root="$(cd "$(dirname "$0")/.." && pwd)"
skill="$root/skills/paper-style-math-formulas"
fail=0
ok()  { echo "  ok    $1"; }
bad() { echo "  FAIL  $1"; fail=1; }

for tool in latexmk xelatex; do
  command -v "$tool" > /dev/null 2>&1 || { echo "missing tool: $tool"; exit 3; }
done

echo "== skill metadata"
if [ "$(head -1 "$skill/SKILL.md")" = "---" ]; then ok "frontmatter opens with ---"; else bad "frontmatter does not open with ---"; fi
if grep -q '^name: paper-style-math-formulas$' "$skill/SKILL.md"; then ok "name: paper-style-math-formulas"; else bad "missing 'name: paper-style-math-formulas'"; fi
if grep -q '^description: .\{40,\}' "$skill/SKILL.md"; then ok "description present"; else bad "description missing or too short"; fi
if [ "$(basename "$skill")" = "paper-style-math-formulas" ]; then ok "folder name matches the skill name"; else bad "skill folder must be named paper-style-math-formulas"; fi

tmp="$(mktemp -d "${TMPDIR:-/tmp}/paper-style-math-formulas-selftest.XXXXXX")" || exit 1
trap 'rm -rf "$tmp"' EXIT

check_build() {   # label, source .tex: must compile cleanly
  local label="$1" src="$2" dir="$tmp/$1"
  mkdir -p "$dir" && cp "$src" "$dir/doc.tex"
  local out rc
  out="$(bash "$skill/build.sh" "$dir/doc.tex" 2>&1)"; rc=$?
  echo "== $label"
  if [ "$rc" -ne 0 ]; then bad "build failed (exit $rc)"; echo "$out" | sed 's/^/        /' | head -30; return; fi
  if echo "$out" | grep -q '^== result: clean$'; then ok "compiles with no warnings"; else bad "warnings"; echo "$out" | sed 's/^/        /' | head -30; fi
  if [ -s "$dir/doc.pdf" ]; then ok "PDF written"; else bad "no PDF"; fi
  if [ "$(uname)" = "Darwin" ] && [ "${PAPER_MATH_NO_IMAGES:-0}" != "1" ]; then
    if [ -s "$dir/build/page-1.png" ]; then ok "page image rendered"; else bad "no page image"; fi
  fi
}

check_flags() {   # label, source .tex: compiles, but build.sh must report problems
  local label="$1" src="$2" dir="$tmp/$1"
  mkdir -p "$dir" && cp "$src" "$dir/doc.tex"
  local out rc
  out="$(PAPER_MATH_NO_IMAGES=1 bash "$skill/build.sh" "$dir/doc.tex" 2>&1)"; rc=$?
  echo "== $label (must be flagged)"
  if [ "$rc" -eq 0 ] && echo "$out" | grep -q '^== result: warnings above'; then ok "problems reported"; else bad "problems not reported"; echo "$out" | sed 's/^/        /' | head -30; fi
}

check_build template-en "$skill/template-en.tex"
check_build template-zh "$skill/template-zh.tex"
for ex in "$root"/examples/*/; do
  check_build "ex-$(basename "$ex")" "$ex/policy-gradient.tex"
done
check_flags fixture-broken "$root/tests/fixtures/broken.tex"

echo
if [ "$fail" -eq 0 ]; then echo "all checks passed"; else echo "some checks failed"; exit 1; fi
