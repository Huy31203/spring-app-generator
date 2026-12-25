#!/usr/bin/env bash
# Checks a generated app: the agent docs match the code, and the safeguards work.
set -u
cd "${1:?usage: test/check-app.sh <app-folder>}" || exit 1
failures=0
check() {
  local what=$1
  shift
  if "$@" > /dev/null 2>&1; then echo "ok   $what"; else echo "FAIL $what"; failures=$((failures + 1)); fi
}
exits() { # exits <code> <command...>
  local want=$1 got=0
  shift
  "$@" || got=$?
  [ "$got" -eq "$want" ]
}
java_file() { [ -n "$(find src -name "$1.java")" ]; }
no_placeholders() { ! git grep -nE '__(APP_NAME|BASE_NAME|PACKAGE|PACKAGE_PATH)__'; }

check "no placeholder left" no_placeholders
check "nothing uncommitted" test -z "$(git status --porcelain)"
check "Prettier accepts every file" npm run -s prettier:check
check "agent pointers are current" .agents/sync-pointers.sh --check
check "JHipster is installed for regenerating" test -x node_modules/.bin/jhipster
check "pre-commit hook is active" test "$(git config core.hooksPath)" = .husky/_

# Every file the docs send an agent to.
docs=$(git ls-files AGENTS.md CLAUDE.md .agents)
for path in $(grep -ohE '\.agents/(rules/[a-z-]+\.mdc|skills/[a-z-]+/SKILL\.md)|src/main/docker/[a-z-]+\.yml' $docs | sort -u); do
  check "docs: $path exists" test -f "$path"
done
while read -r pattern action; do
  case "$pattern" in '#'* | '') continue ;; esac
  # shellcheck disable=SC2086 # the pattern is a glob
  check ".yo-resolve: $pattern exists" ls $pattern
done < .yo-resolve

# Every generated class and method the docs name. Fails when JHipster renames one.
for class in AbstractAuditingEntity ApplicationProperties AuthoritiesConstants BadRequestAlertException \
  CacheConfiguration Constants EntityMapper ExampleMapperTest ExampleResource ExampleResourceIT \
  ExceptionTranslator IntegrationTest LoggingAspect SecurityConfiguration SecurityUtils TechnicalStructureTest; do
  check "docs: class $class exists" java_file "$class"
done
check "docs: getCurrentUserLogin exists" git grep -q 'getCurrentUserLogin()' -- 'src/main/**/SecurityUtils.java'
check "docs: /api/admin/ needs ROLE_ADMIN" git grep -q '"/api/admin/\*\*").hasAuthority(AuthoritiesConstants.ADMIN)'
check "docs: changelog marker exists" grep -q jhipster-needle-liquibase-add-incremental-changelog src/main/resources/config/liquibase/master.xml

# The formatting hook, called the way Claude Code calls it.
scratch=$(mktemp -d)
trap 'rm -rf "$scratch" src/HookCheck.java' EXIT
export CLAUDE_PROJECT_DIR=$PWD
hook() { printf '{"tool_name":"Edit","tool_input":{"file_path":"%s"}}' "$1" | .claude/hooks/format-java.sh; }
echo 'class HookCheck{int  a ;}' > src/HookCheck.java
check "hook formats Java" hook "$PWD/src/HookCheck.java"
check "hook changed the file" grep -q '^    int a;$' src/HookCheck.java
echo 'class HookCheck { int = ; }' > src/HookCheck.java
check "hook reports a syntax error" exits 2 hook "$PWD/src/HookCheck.java"
printf '#   Title\n' > "$scratch/a.md"
check "hook ignores other files" hook "$scratch/a.md"
check "hook left the other file alone" grep -q '^#   Title$' "$scratch/a.md"

check ".env is ignored by git" git check-ignore -q .env
check ".env.example is not ignored" exits 1 git check-ignore -q .env.example
check "Claude may not read .env" node -e '
  const deny = JSON.parse(require("fs").readFileSync(".claude/settings.json")).permissions.deny;
  process.exit(deny.includes("Read(./.env)") && deny.includes("Read(./.env.*)") ? 0 : 1)'

[ "$failures" -eq 0 ] && echo "All passed." || { echo "$failures failed."; exit 1; }
