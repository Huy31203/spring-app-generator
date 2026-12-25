# App Generator Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `./create-app.sh my-app com.huy.myapp` creates a tested JHipster backend with the AI-agent setup in place.

**Architecture:** One bash script renders `template/app.jdl`, runs a pinned JHipster in a temporary folder, copies the rest of `template/` over the result, installs, commits, and moves the folder into place. Agent rules live once under `.agents/`; a small script writes the Claude and Cursor pointers from their frontmatter.

**Tech Stack:** Bash 3.2+ (macOS default), Node/npm, JHipster 9.5.0, GitHub Actions.

**Spec:** `docs/superpowers/specs/2026-12-25-app-generator-design.md`

## Global Constraints

- JHipster `9.5.0`, pinned in one place: `create-app.sh`.
- App: monolith, Maven, `oauth2`, `postgresql`, `redis`, no client, one `Example` entity, `incrementalChangelog true`.
- Scripts run on macOS bash 3.2 and Linux: no `mapfile`, no `${x,,}`, no bare `sed -i`.
- Placeholders: `__APP_NAME__` (my-app), `__BASE_NAME__` (myApp), `__PACKAGE__`, `__PACKAGE_PATH__`.
- Never write into an existing non-empty directory.

## Findings the build relies on (tested against 9.5.0)

- `jhipster jdl app.jdl --force` overwrites hand edits, `.gitignore`, `pom.xml` and config included.
- Files listed as `<pattern> skip` in `.yo-resolve` survive it.
- With `incrementalChangelog true`, a changed entity gets a new changelog; old ones stay untouched.
- Cursor discovers `.agents/skills/` itself, so only its rules need pointers.

## Review Focus

- Bad app or package name, including a Java keyword such as `com.new.app`: rejected before anything is created.
- JHipster or npm fails midway: non-zero exit, output shown, no half-made folder left.
- Parent folder with spaces in its path: works.
- No git identity configured: the app is still created, and the message says how to commit.
- Regenerating after hand edits to protected files: the edits survive.

---

### Task 1: Agent pack

**Files:** Create under `template/`: `app.jdl`, `.yo-resolve`, `.cursorignore`, `AGENTS.md`, `CLAUDE.md`, `.agents/README.md`, `.agents/LICENSE-java-template`, `.agents/sync-pointers.sh`, `.agents/rules/{project,architecture,regeneration,java-spring,api-controllers,exceptions,data-liquibase,security,logging,tests,docker-env}.mdc`, `.agents/skills/{add-entity,change-database,add-endpoint,refactor-code}/SKILL.md`, `.claude/settings.json`, `.claude/hooks/format-java.sh`, `.github/workflows/ci.yml`

**Interfaces:**
- Produces: `.agents/sync-pointers.sh` (no args, run from anywhere) rewrites `.claude/skills/*/SKILL.md` and `.cursor/rules/*.mdc`; `--check` exits 1 if they are stale.
- Produces: `format-java.sh` reads hook JSON on stdin; formats `*.java`; exit 2 with the error if formatting fails; exit 0 otherwise.

- [x] Write the rules from the generated code, not from GoldenOwl's class names.
- [x] Commit.

### Task 2: `create-app.sh`

**Files:** Create `create-app.sh`, `test/args.test.sh`

**Interfaces:**
- Consumes: `template/`.
- Produces: `create-app.sh <app-name> <package> [parent-dir]`; parent defaults to the folder containing this repo. Exit 2 for bad usage, 1 for a failed build.

- [x] Write `test/args.test.sh`: each of these exits 2 and creates nothing: no args; names `MyApp`, `my app`, `-x`, `1app`, `my--app`; packages `myapp`, `com.Huy.app`, `com.new.app`, `com..app`, `com.1x`; missing parent; existing non-empty target. With a fake `npx` first in `PATH` that exits 1: exit 1 and the parent folder stays empty.
- [x] Run it: fails, script missing.
- [x] Implement, run again: passes.
- [x] Commit.

### Task 3: End-to-end check

**Files:** Create `test/check-app.sh`, `test/regenerate.sh`

**Interfaces:**
- Produces: `check-app.sh <app-dir>`; `regenerate.sh <app-dir>` changes the data model of an app made by `create-app.sh`.

- [x] `check-app.sh` asserts: no `__[A-Z_]+__` left; every `.agents/`, `src/` path and every generated class named in the agent docs exists; `sync-pointers.sh --check` passes; `format-java.sh` reformats a badly spaced Java file, returns 2 on a syntax error, ignores a `.md`; `.env` is ignored by git; `npm run prettier:check` passes; git tree is clean.
- [x] `regenerate.sh` follows the `add-entity` skill: hand-edits `pom.xml`, `SecurityConfiguration.java` and `.gitignore`, adds a custom class, adds an entity and a field to `app.jdl`, regenerates. Asserts the edits and class survive, the original changelog is unchanged, and new changelogs exist.
- [x] Create `demo-shop` in a parent path containing a space, run both scripts, then the app's unit and integration tests on the regenerated app.
- [x] Start the app against Postgres, Redis and Keycloak: health is `UP`, `/api/examples` is 401 without a token and 200 with one.
- [x] Commit.

### Task 4: CI and README

**Files:** Create `.github/workflows/ci.yml`, `README.md`

- [x] CI: job `scripts` (shellcheck, `args.test.sh`); job `generated-app` (Java 21, Node 24, `create-app.sh`, `check-app.sh`, `regenerate.sh`, then `./mvnw -B -ntp verify` in the app).
- [x] README: what it is, requirements, the command, what you get, how to move to a newer JHipster, credit.
- [x] Commit and push.
