#!/usr/bin/env bash
# Rewrites the tool-specific pointer files from the frontmatter in .agents/.
# Touches only files it wrote itself; other skills and rules are left alone.
# With --check, changes nothing and exits 1 if any pointer is out of date.
set -euo pipefail
cd "$(dirname "$0")/.."

check=no
[ "${1:-}" != "--check" ] || check=yes
stale=no

# Prints the file's frontmatter, then a line pointing at the full text.
pointer() {
  awk '{ print } /^---$/ && ++n == 2 { exit }' "$1"
  # shellcheck disable=SC2016 # the backticks are Markdown
  printf '\nRead `%s` completely and follow it.\n' "$1"
}

# sync <source> <pointer-file>
sync() {
  if [ "$check" = yes ]; then
    if [ ! -f "$2" ] || [ "$(pointer "$1")" != "$(cat "$2")" ]; then
      echo "Out of date: $2" >&2
      stale=yes
    fi
  else
    mkdir -p "$(dirname "$2")"
    pointer "$1" > "$2"
  fi
}

for skill in .agents/skills/*/SKILL.md; do
  sync "$skill" ".claude/skills/$(basename "$(dirname "$skill")")/SKILL.md"
done
for rule in .agents/rules/*.mdc; do
  sync "$rule" ".cursor/rules/$(basename "$rule")"
done

# Pointers whose rule or skill is gone.
for file in .claude/skills/*/SKILL.md .cursor/rules/*.mdc; do
  # shellcheck disable=SC2016 # the backticks are Markdown
  source=$(sed -n 's/^Read `\(\.agents\/.*\)` completely and follow it\.$/\1/p' "$file")
  if [ -z "$source" ] || [ -f "$source" ]; then continue; fi
  if [ "$check" = yes ]; then
    echo "Points at nothing: $file" >&2
    stale=yes
  else
    rm "$file"
    rmdir "$(dirname "$file")" 2> /dev/null || true
  fi
done

if [ "$stale" = yes ]; then
  echo "Run .agents/sync-pointers.sh" >&2
  exit 1
fi
