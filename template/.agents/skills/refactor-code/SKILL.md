---
name: refactor-code
description: Improves existing code without changing behaviour, following this project's rules. Use when the user asks to refactor, clean up, dọn code, chỉnh convention, extract a class, move code between layers or remove duplication.
---

# Refactor

Same behaviour, clearer code, small diff.

## 1. Scope

- Touch only what the user pointed at. Mention other problems; do not fix them.
- A new feature or schema change is not a refactor: use **add-endpoint**,
  **add-entity** or **change-database**.
- Check that tests cover the behaviour. If not, write them first, against the current code.

## 2. Mind the generated code

Tidying a generated class is lost at the next regenerate. Move custom logic out of
it into a class of your own; that is usually the refactor worth doing. See
`.agents/rules/regeneration.mdc`.

## 3. Moves that fit

- Business logic from a `*Resource` into a service
- Custom logic from a generated service into its own class
- Hand-written mapping into MapStruct
- An entity returned by a controller replaced by a DTO with the same JSON
- One large class of yours split within its layer

## 4. Not a refactor

- Changing paths, status codes, JSON fields, roles or transaction boundaries
- New frameworks, base classes or generic helpers
- Renaming across the project, or reformatting untouched files
- Editing Liquibase changelogs

## 5. Verify

- [ ] Existing tests pass without being changed, apart from moved or renamed types
- [ ] `./mvnw verify` passes
- [ ] The diff stays within the agreed scope
