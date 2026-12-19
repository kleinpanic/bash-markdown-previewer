#!/usr/bin/env bash
# Offline smoke test: converts the sample wiki in tests/wiki with pandoc.
# The browser is replaced with `true` so nothing is opened.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
script="$here/../vimwiki-markdown-preview.sh"
out=/tmp/vimwikihtml

export VIMWIKI_DIR="$here/wiki"
export VIMWIKI_CSS="$here/../style.css"
export VIMWIKI_BROWSER=true

fail() { echo "FAIL: $*" >&2; exit 1; }

rm -rf "$out" /tmp/markdowndump

# Single-file conversion
bash "$script" --convert "$here/wiki/notes.md" >/dev/null
[[ -f /tmp/markdowndump/notes.html ]] || fail "--convert produced no HTML"
grep -q '<em>emphasis</em>' /tmp/markdowndump/notes.html || fail "--convert HTML missing content"
grep -q '<title>notes</title>' /tmp/markdowndump/notes.html || fail "--convert title wrong"

# Whole-wiki conversion
bash "$script" --index-wiki >/dev/null
for f in index.html notes.html sub/page.html; do
    [[ -f "$out/$f" ]] || fail "--index-wiki did not produce $f"
done
grep -q 'href="notes.html"' "$out/index.html" || fail "wiki link not rewritten to .html"
grep -q '<title>Test Wiki</title>' "$out/index.html" || fail "frontmatter title not used"

echo "smoke test passed"
