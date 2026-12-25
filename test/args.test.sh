#!/usr/bin/env bash
# Fast checks of create-app.sh that need no network: bad input is refused and
# a failed build leaves nothing behind.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

# expect <exit-code> <description> <args...>: also checks $work/out stays empty.
expect() {
  local want=$1 what=$2 got=0
  shift 2
  mkdir -p "$work/out"
  "$root/create-app.sh" "$@" > "$work/log" 2>&1 || got=$?
  if [ "$got" -ne "$want" ]; then
    echo "FAIL $what: exit $got, wanted $want"; sed 's/^/     /' "$work/log"; failures=$((failures + 1))
  elif [ -n "$(ls -A "$work/out")" ]; then
    echo "FAIL $what: left files behind: $(ls -A "$work/out")"; failures=$((failures + 1))
  elif [ ! -s "$work/log" ]; then
    echo "FAIL $what: no message"; failures=$((failures + 1))
  else
    echo "ok   $what"
  fi
}

expect 2 "no arguments"
expect 2 "missing package" my-app
expect 2 "too many arguments" my-app com.huy.myapp "$work/out" extra
for name in MyApp "my app" -x 1app my--app my- ""; do
  expect 2 "app name '$name'" "$name" com.huy.myapp "$work/out"
done
for package in myapp com.Huy.app com.new.app com..app com.1x com.my-app .com.app "com.a b"; do
  expect 2 "package '$package'" my-app "$package" "$work/out"
done
expect 2 "missing parent folder" my-app com.huy.myapp "$work/nowhere"

# An existing folder with something in it is refused and left alone.
mkdir -p "$work/taken/my-app" && echo keep > "$work/taken/my-app/file"
expect 2 "existing app folder" my-app com.huy.myapp "$work/taken"
[ "$(cat "$work/taken/my-app/file")" = keep ] || { echo "FAIL existing folder was changed"; failures=$((failures + 1)); }

# JHipster failing midway.
mkdir -p "$work/bin"
printf '#!/bin/sh\necho "generator blew up"\ntouch half-made\nexit 1\n' > "$work/bin/npx"
chmod +x "$work/bin/npx"
PATH="$work/bin:$PATH" expect 1 "JHipster fails" my-app com.huy.myapp "$work/out"
grep -q "generator blew up" "$work/log" || { echo "FAIL JHipster's error was not shown"; failures=$((failures + 1)); }

if [ "$failures" -ne 0 ]; then
  echo "$failures failed."
  exit 1
fi
echo "All passed."
