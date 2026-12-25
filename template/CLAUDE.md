# CLAUDE.md

@AGENTS.md
@.agents/rules/project.mdc
@.agents/rules/planning.mdc
@.agents/rules/architecture.mdc
@.agents/rules/regeneration.mdc

Open the other files in `.agents/rules/` when the table in AGENTS.md says so.

`.claude/settings.json` allows `./mvnw`, blocks reading `.env` files, and runs a
hook that formats each `.java` file you edit. If the hook reports an error, the
file has a syntax error: fix it before going on.
