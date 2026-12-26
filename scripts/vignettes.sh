#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
case "${1:-}" in
  ""|--check) ;;
  *) printf 'Usage: %s [--check]\n' "$0" >&2; exit 2 ;;
esac
status=0
for source in org/*.org; do
  [[ "$source" == org/README.org ]] && continue
  base=${source##*/}
  target="vignettes/${base%.org}.Rmd"
  guide=$(pandoc --from=org-special_strings --to=markdown-smart-simple_tables-multiline_tables-grid_tables+pipe_tables-header_attributes-inline_code_attributes \
      --lua-filter=scripts/knitr.lua --wrap=preserve "$source")
  if [[ "${1:-}" == --check ]]; then
    diff -u "$target" - <<<"$guide" || status=1
  else
    printf '%s\n' "$guide" > "$target"
  fi
done
exit "$status"
