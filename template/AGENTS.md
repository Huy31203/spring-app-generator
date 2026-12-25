# AGENTS.md

Entry point for AI coding agents (Claude Code, Cursor, Codex and others).

Full rules and skills live once, in [`.agents/`](.agents/README.md). Files under
`.claude/skills/` and `.cursor/rules/` are generated pointers to them.
For people: [README.md](README.md).

## Stack

Java 21 · Spring Boot 4.2 · JHipster (backend only) · PostgreSQL + Liquibase ·
Redis cache · OAuth2/OIDC with Keycloak · MapStruct · Testcontainers

## The rule that matters most

Most of this code is generated from `app.jdl`. To add or change an entity or a
field, **edit `app.jdl` and regenerate**; do not hand-edit entities, DTOs or
existing Liquibase changelogs. Regenerating overwrites hand edits to any file
not listed in `.yo-resolve`. Your own logic goes in your own classes.

## Planning

Plan with **mattpocock-skills**, not superpowers: see `.agents/rules/planning.mdc`.

## Map

```text
app.jdl                        data model, source of truth
src/main/java/__PACKAGE_PATH__/
  domain/                      JPA entities (generated)
  repository/                  Spring Data repositories
  service/  service/dto/  service/mapper/
  web/rest/  web/rest/errors/  controllers, error handling
  security/  config/
src/main/resources/config/     application*.yml, liquibase/
src/main/docker/               compose files for local services
```

## Commands

```bash
npm install                                      # once: formatter and JHipster
./mvnw                                           # run in dev; starts the services in Docker
./mvnw -Dtest=ExampleMapperTest test             # one unit test
./mvnw -Dit.test=ExampleResourceIT -Dtest=NoUnitTests -Dsurefire.failIfNoSpecifiedTests=false verify   # one integration test
./mvnw verify                                    # everything; needs Docker
npm run prettier:format                          # format
npx jhipster jdl app.jdl --force --skip-git      # regenerate; read the add-entity skill first
```

## What to open

| Working on | Open |
|---|---|
| Anything | `.agents/rules/project.mdc`, `.agents/rules/architecture.mdc`, `.agents/rules/regeneration.mdc` |
| Planning a feature or a larger change | `.agents/rules/planning.mdc` |
| Java code | `.agents/rules/java-spring.mdc`, `.agents/rules/logging.mdc` |
| Controllers | `.agents/rules/api-controllers.mdc` |
| Errors | `.agents/rules/exceptions.mdc` |
| Entities, repositories, schema | `.agents/rules/data-liquibase.mdc` |
| Login, roles, who may see what | `.agents/rules/security.mdc` |
| Tests | `.agents/rules/tests.mdc` |
| Docker, config, secrets | `.agents/rules/docker-env.mdc` |
| New or changed entity | `.agents/skills/add-entity/SKILL.md` |
| Index, constraint, data fix | `.agents/skills/change-database/SKILL.md` |
| Endpoint beyond plain CRUD | `.agents/skills/add-endpoint/SKILL.md` |
| Cleanup without behaviour change | `.agents/skills/refactor-code/SKILL.md` |
