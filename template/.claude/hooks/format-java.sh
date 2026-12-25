#!/usr/bin/env bash
# PostToolUse hook: formats the edited .java file with the project's Prettier.
# Exit 2 sends the error back to Claude.
set -u

file=$(node -e '
  let s = "";
  process.stdin.on("data", d => (s += d)).on("end", () => {
    try { console.log(JSON.parse(s).tool_input.file_path || ""); } catch { }
  });')

case "$file" in
  *.java) ;;
  *) exit 0 ;;
esac

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
if [ ! -x node_modules/.bin/prettier ]; then
  echo "Java formatting skipped: run npm install first." >&2
  exit 0
fi

if ! out=$(node_modules/.bin/prettier --write "$file" 2>&1); then
  echo "Could not format $file:" >&2
  printf '%s\n' "$out" | head -n 20 >&2
  exit 2
fi
