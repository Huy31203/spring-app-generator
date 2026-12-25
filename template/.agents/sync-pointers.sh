#!/usr/bin/env bash
# Rewrites the tool-specific pointer files from the frontmatter in .agents/.
# With --check, changes nothing and exits 1 if any pointer is out of date.
set -euo pipefail
cd "$(dirname "$0")/.."

out=.
if [ "${1:-}" = "--check" ]; then
  out=$(mktemp -d)
  trap 'rm -rf "$out"' EXIT
fi

# Prints the file's frontmatter, then a line pointing at the full text.
pointer() {
  awk '{ print } /^---$/ && ++n == 2 { exit }' "$1"
  # shellcheck disable=SC2016 # the backticks are Markdown
  printf '\nRead `%s` completely and follow it.\n' "$1"
}

rm -rf "$out/.claude/skills" "$out/.cursor/rules"
mkdir -p "$out/.claude/skills" "$out/.cursor/rules"
for skill in .agents/skills/*/SKILL.md; do
  name=$(basename "$(dirname "$skill")")
  mkdir -p "$out/.claude/skills/$name"
  pointer "$skill" > "$out/.claude/skills/$name/SKILL.md"
done
for rule in .agents/rules/*.mdc; do
  pointer "$rule" > "$out/.cursor/rules/$(basename "$rule")"
done

if [ "$out" != . ]; then
  if ! diff -r "$out/.claude/skills" .claude/skills || ! diff -r "$out/.cursor/rules" .cursor/rules; then
    echo "Pointers are out of date. Run .agents/sync-pointers.sh" >&2
    exit 1
  fi
fi
