#!/usr/bin/env bash
# Follows the add-entity skill in a generated app and checks that hand-written
# work and old changelogs survive. Leaves the changes in the app, uncommitted.
set -euo pipefail
cd "${1:?usage: test/regenerate.sh <app-folder>}"
java=$(dirname "$(find src/main -name SecurityConfiguration.java)")/..
package=$(node -p 'require("./.yo-rc.json")["generator-jhipster"].packageName')
fail() { echo "FAIL $1"; exit 1; }

# Work an app would typically have by now.
echo '# mine' >> .gitignore
echo '<!-- mine -->' >> pom.xml
echo '# mine' >> src/main/resources/config/application-dev.yml
echo '// mine' >> "$java/config/SecurityConfiguration.java"
printf 'package %s.service;\n\npublic class GreetingService {}\n' "$package" > "$java/service/GreetingService.java"
git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m "Hand-written work"

# A new entity, a new field and a relationship.
sed -i.bak 's/title String required maxlength(200)/&\n  priority Integer/' app.jdl && rm app.jdl.bak
printf '\nentity Category {\n  name String required unique maxlength(80)\n}\n\nrelationship ManyToOne {\n  Example{category(name)} to Category\n}\n' >> app.jdl
log=$(mktemp)
trap 'rm -f "$log"' EXIT
npx jhipster jdl app.jdl --force --skip-git < /dev/null > "$log" 2>&1 || { tail -n 60 "$log"; fail "regenerating failed"; }

for file in .gitignore pom.xml src/main/resources/config/application-dev.yml "$java/config/SecurityConfiguration.java" "$java/service/GreetingService.java"; do
  git diff --quiet HEAD -- "$file" || fail "regenerating changed $file"
done
echo "ok   hand-written work survived"
changelogs=src/main/resources/config/liquibase/changelog
git diff --quiet HEAD -- "$changelogs" || fail "regenerating rewrote an existing changelog"
[ "$(git ls-files -o "$changelogs" | wc -l)" -ge 2 ] || fail "no new changelogs"
echo "ok   old changelogs untouched, new ones added"
[ -f "$java/web/rest/CategoryResource.java" ] || fail "Category was not generated"
grep -q 'Integer priority' "$java/domain/Example.java" || fail "priority was not added"
echo "ok   new entity and field generated"
unrelated=$(git status --porcelain -uall | cut -c4- | grep -vE 'Example|Category|example|category|CacheConfiguration|master\.xml|\.yo-rc\.json|^app\.jdl' || true)
[ -z "$unrelated" ] || fail "regenerating changed unrelated files: $unrelated"
echo "ok   nothing else changed"
.agents/sync-pointers.sh --check
echo "All passed."
