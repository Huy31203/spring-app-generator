# App generator with AI-agent setup: design

Status: approved 2026-12-25

## Intent

Start every new web app from the same industry-grade Spring Boot backend, with
the AI coding-agent setup already in place, without redoing that work each time.
DocuMind is expected to be the first app created with it.

## Approaches

1. **Generator (chosen).** One command runs a pinned JHipster, then adds the agent
   files using the app's own name and package. Nothing to rename; moving to a newer
   JHipster is a one-line change. Trade-off: this repo holds no app to browse.
2. **Ready-made project to copy.** Visible and runnable at once, but every new app
   needs renaming and the code ages until someone regenerates it.

A JHipster blueprint was dropped: more machinery to maintain than one script.

## What it does

`./create-app.sh my-app com.huy.myapp [parent-dir]`

- **App:** JHipster 9.5.0, backend only, monolith, Maven, Java 21, Spring Boot 4.2,
  PostgreSQL, Redis cache, OAuth2/OIDC with Keycloak, one sample entity.
- **Agent files:** `AGENTS.md` and `CLAUDE.md` as entry points, full rules and skills
  once under `.agents/`, short pointers under `.claude/` and `.cursor/`.
- **Main rule:** the data model changes in the JDL file followed by a regenerate,
  never by hand-editing generated fields.
- **Skills:** add an entity, change the database, add a custom endpoint, refactor.
- **Planning (added after approval, on request):** new apps plan with
  `mattpocock-skills` by default instead of superpowers.
- **Safeguards:** edited Java files are formatted by a hook; agents cannot read `.env`.
- **CI:** a workflow in each new app, and one here that generates an app and tests it.
- **Credit:** GoldenOwlAsia/java-template's MIT notice ships with the adapted files.

## Constraints

- Rules describe what JHipster really generates (layers enforced by ArchUnit,
  Liquibase, ProblemDetail errors, Testcontainers), not GoldenOwl's own classes.
- Never write into an existing non-empty directory.
- Bad names are rejected before anything is generated.

## Out of scope

- A frontend.
- RAG, chat or any LLM feature: these belong in DocuMind.
- Flyway and feature-based modules from the DocuMind plan. JHipster's Liquibase
  and layers win; DocuMind's plan adapts to them.

## Left to the builder

File layout of this repo, placeholder syntax, test tooling, exact rule wording.
