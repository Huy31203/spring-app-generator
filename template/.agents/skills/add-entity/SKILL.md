---
name: add-entity
description: Adds or changes a JPA entity, field or relationship by editing app.jdl and regenerating with JHipster. Use when the user asks for a new entity, table, model, CRUD API or domain object, or to add, rename or remove a field.
---

# Add or change an entity

## 1. Settle the model

Ask only for what you cannot infer: fields and which are required, relationships,
and who may see or change the rows.

## 2. Start clean

`git status` must show nothing to commit. If it does not, ask the user to commit or
stash first; regenerating overwrites files. Run `npm install` if `node_modules` is missing.

## 3. Edit `app.jdl`

```
entity Order {
  reference String required unique maxlength(40)
  total BigDecimal required min(0)
  placedAt Instant required
}

relationship ManyToOne {
  Order{customer(name) required} to Customer
}
```

The options at the top (`dto *`, `service *`, `pagination *`) already apply to every
entity. JHipster rejects reserved names and says so; choose another.

**Renaming a field drops the old column and its data.** If the table holds real
data, tell the user, and use the **change-database** skill for the rename.

**A new required field fails on a table that already has rows.** Make it optional,
fill it in, then make it required.

## 4. Regenerate

```bash
npx jhipster jdl app.jdl --force --skip-git
```

## 5. Review

Read all of `git status` and `git diff`:

- Only files for the entities you changed should differ, plus `CacheConfiguration`,
  `master.xml`, `.yo-rc.json` and `.jhipster/`.
- New changelogs appear under `config/liquibase/changelog/`. Existing ones must be unchanged.
- If a hand edit vanished, restore it (`git restore -p <file>`) and add the file to `.yo-resolve`.
- Files listed in `.yo-resolve` were skipped; add the new field there by hand if they need it.

## 6. Protect the data

Generated endpoints let every logged-in user read and change every row. Apply
`.agents/rules/security.mdc`, in your own classes or in a generated one that you
then list in `.yo-resolve`.

## 7. Verify

- [ ] `./mvnw verify` passes
- [ ] No existing changelog changed
- [ ] Access to the rows is restricted and tested, or the user agreed that it is open
