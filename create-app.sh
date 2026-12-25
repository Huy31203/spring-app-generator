#!/usr/bin/env bash
# Creates a new Spring Boot backend with JHipster and adds the AI-agent setup.
# Works with bash 3.2, the version macOS ships.
set -euo pipefail
LC_ALL=C # so that [a-z] never matches capitals

# The JHipster release every new app is built with. Change it here, then run the checks in test/.
JHIPSTER_VERSION=9.5.0

root=$(cd "$(dirname "$0")" && pwd)

usage() {
  cat >&2 <<EOF
Usage: ./create-app.sh <app-name> <package> [parent-folder]

  app-name       lowercase words joined by hyphens, such as my-app
  package        Java package, such as com.huy.myapp
  parent-folder  where to create the app; default: $(dirname "$root")
EOF
}

refuse() {
  echo "Error: $1" >&2
  exit 2
}

# --- Check the input ---------------------------------------------------------

if [ $# -lt 2 ] || [ $# -gt 3 ]; then
  usage
  exit 2
fi

name=$1
package=$2
parent=${3:-$(dirname "$root")}

[[ $name =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ ]] ||
  refuse "app name '$name' must be lowercase words joined by hyphens, such as my-app."
[[ $package =~ ^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$ ]] ||
  refuse "package '$package' must have at least two lowercase parts, such as com.huy.myapp."

keywords=" abstract assert boolean break byte case catch char class const continue default do double else enum extends false final finally float for goto if implements import instanceof int interface long native new null package private protected public return short static strictfp super switch synchronized this throw throws transient true try void volatile while "
for part in ${package//./ }; do
  case "$keywords" in
    *" $part "*) refuse "package '$package' contains the Java keyword '$part'." ;;
  esac
done

[ -d "$parent" ] || refuse "folder '$parent' does not exist."
parent=$(cd "$parent" && pwd)
target=$parent/$name
if [ -e "$target" ] && { [ ! -d "$target" ] || [ -n "$(ls -A "$target")" ]; }; then
  refuse "'$target' already exists and is not an empty folder."
fi

for tool in node npm npx git; do
  command -v "$tool" > /dev/null || refuse "'$tool' is not installed."
done

# --- Build in a temporary folder, so a failure leaves nothing behind ---------

# my-app -> myApp
base_name=$(printf '%s' "$name" | awk -F- '{ printf "%s", $1; for (i = 2; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2) }')

# Not a hidden folder: JHipster skips some files inside those.
build=$(mktemp -d "$parent/create-app.XXXXXX")
log=$(mktemp)
trap 'rm -rf "$build" "$log"' EXIT
cd "$build"

# Runs a slow step quietly and shows its output only when it fails.
step() {
  echo "$1..."
  shift
  if ! "$@" > "$log" 2>&1 < /dev/null; then
    tail -n 60 "$log" >&2
    echo "Error: this step failed: $*" >&2
    exit 1
  fi
}

# Fills in the placeholders of the given files. Every value was checked above.
fill_in() {
  local file
  for file in "$@"; do
    sed -i.bak \
      -e "s|__APP_NAME__|$name|g" \
      -e "s|__BASE_NAME__|$base_name|g" \
      -e "s|__PACKAGE_PATH__|${package//.//}|g" \
      -e "s|__PACKAGE__|$package|g" \
      "$file"
    rm "$file.bak"
  done
}

cp "$root/template/app.jdl" .
fill_in app.jdl
step "Generating $name with JHipster $JHIPSTER_VERSION" \
  npx --yes --package "generator-jhipster@$JHIPSTER_VERSION" jhipster jdl app.jdl --force --skip-install --skip-git

echo "Adding the AI-agent setup..."
cp -R "$root/template/." .
fill_in app.jdl .yo-resolve AGENTS.md
printf '\n# Local secrets\n.env\n.env.*\n!.env.example\n' >> .gitignore
.agents/sync-pointers.sh

# Before npm install, so that it can set up the pre-commit hook.
git init -q -b main
step "Installing the formatter and JHipster" npm install --no-audit --no-fund
step "Formatting" npm run prettier:format

git add -A
committed=yes
HUSKY=0 git commit -q -m "Create $name with JHipster $JHIPSTER_VERSION" > "$log" 2>&1 || committed=no

[ ! -d "$target" ] || rmdir "$target"
chmod 755 "$build"
mv "$build" "$target"

echo
echo "Created $target"
if [ "$committed" = no ]; then
  echo "The first commit failed, so the files are only staged:"
  sed 's/^/  /' "$log"
  echo "Fix that, then run: git commit -m \"Create $name\""
fi
cat <<EOF

Next:
  cd "$target"
  ./mvnw          # needs Java 21 and Docker; API on http://localhost:8080
  ./mvnw verify   # runs all tests

For planning with Claude Code, once per computer and app:
  claude plugin install mattpocock-skills@claude-plugins-official --scope project
Then run /setup-matt-pocock-skills in Claude Code.

Data model: app.jdl. Rules for AI agents: AGENTS.md.
EOF
