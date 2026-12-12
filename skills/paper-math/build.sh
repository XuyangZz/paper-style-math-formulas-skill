#!/usr/bin/env bash
# build.sh: compile a .tex file to PDF with xelatex (via latexmk), report what matters,
# and render the pages to PNG so they can be looked at before delivery.
#
# usage:  build.sh doc.tex [scale=2] [max_pages=6]
# result: doc.pdf next to doc.tex; build/ holds aux files, the log and page-N.png
# env:    PAPER_MATH_NO_IMAGES=1 skips the page images (compile and checks only)
# exit:   0 ok, 2 usage, 3 missing tool, otherwise latexmk's exit status
set -u

tex="${1:-}"; scale="${2:-2}"; maxpages="${3:-6}"
if [ -z "$tex" ] || [ ! -f "$tex" ]; then
  echo "usage: build.sh doc.tex [scale] [max_pages]" >&2
  exit 2
fi
for tool in latexmk xelatex; do
  if ! command -v "$tool" > /dev/null 2>&1; then
    echo "missing tool: $tool (install a TeX distribution such as MacTeX, TeX Live or TinyTeX)" >&2
    exit 3
  fi
done

here="$(cd "$(dirname "$0")" && pwd)"
dir="$(cd "$(dirname "$tex")" && pwd)"
name="$(basename "$tex" .tex)"
cd "$dir" || exit 2
mkdir -p build

# 1. compile (xelatex handles Chinese; latexmk reruns for cross-references)
latexmk -xelatex -interaction=nonstopmode -halt-on-error -outdir=build "$name.tex" > build/latexmk.out 2>&1
status=$?
log="build/$name.log"
echo "== latexmk exit status: $status"
if [ "$status" -ne 0 ]; then
  echo "== errors =="
  errs="$(sed -n '/^!/,+8p' "$log" 2>/dev/null | head -40)"
  if [ -n "$errs" ]; then echo "$errs"; else tail -20 build/latexmk.out; fi
  echo "(full log: $dir/$log)"
  exit "$status"
fi

# 2. warnings that matter (BSD sed on macOS: one -e per pattern, no \|)
echo "== warnings =="
warn="$(sed -n -e '/^Overfull/p' -e '/Missing character/p' -e '/LaTeX Warning: .*undefined/p' "$log" | head -20)"
if [ -n "$warn" ]; then echo "$warn"; fi
under="$(sed -n '/^Underfull/p' "$log" | wc -l | tr -d ' ')"
if [ "$under" -gt 0 ]; then echo "($under Underfull box warnings: usually harmless)"; fi
if [ -z "$warn" ]; then echo "== result: clean"; else echo "== result: warnings above, fix them"; fi

cp "build/$name.pdf" "./$name.pdf"
pages="$(sed -n 's/^Output written on .*(\([0-9][0-9]*\) page.*/\1/p' "$log" | tail -1)"
pages="${pages:-1}"
echo "== pdf: $dir/$name.pdf ($pages pages)"

# 3. render pages to PNG (CoreGraphics helper, built on first use; falls back to sips for page 1)
if [ "${PAPER_MATH_NO_IMAGES:-0}" = "1" ]; then
  echo "(page images skipped: PAPER_MATH_NO_IMAGES=1)"
  exit 0
fi
rm -f build/page-*.png
bin="${TMPDIR:-/tmp}/paper-math-pdf2png"
if command -v swiftc > /dev/null 2>&1; then
  if [ ! -x "$bin" ] || [ "$here/pdf2png.swift" -nt "$bin" ]; then
    swiftc -O "$here/pdf2png.swift" -o "$bin" > build/swiftc.out 2>&1 || bin=""
  fi
else
  bin=""
fi
if [ -z "$bin" ] && ! command -v sips > /dev/null 2>&1; then
  echo "(page images skipped: no rasterizer found; open $dir/$name.pdf instead)"
  exit 0
fi
n="$pages"
if [ "$n" -gt "$maxpages" ]; then
  n="$maxpages"
  echo "(rendering the first $maxpages of $pages pages)"
fi
i=1
while [ "$i" -le "$n" ]; do
  if [ -n "$bin" ]; then
    "$bin" "build/$name.pdf" "build/page-$i.png" "$scale" "$i" || echo "(could not render page $i)"
  elif [ "$i" -eq 1 ]; then
    sips -s format png "build/$name.pdf" --out "build/page-1.png" > /dev/null 2>&1
  fi
  if [ -f "build/page-$i.png" ]; then echo "$dir/build/page-$i.png"; fi
  i=$((i+1))
done
