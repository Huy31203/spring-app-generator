# Agent docs

Edit rules and skills here only, then run:

```bash
.agents/sync-pointers.sh
```

It rewrites the short pointer files that let each tool find them:

- `.claude/skills/*/SKILL.md` for Claude Code
- `.cursor/rules/*.mdc` for Cursor, which finds `.agents/skills/` by itself

To add a rule, create `rules/<name>.mdc`; to add a skill, create
`skills/<name>/SKILL.md`. Copy the frontmatter of an existing one, run the
script, and add a line to the table in `AGENTS.md`.

Keep rules short and true: name real classes, and update the rule in the same
commit as the code it describes.

Adapted from GoldenOwlAsia/java-template (MIT, see `LICENSE-java-template`).
