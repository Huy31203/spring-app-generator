---
name: add-endpoint
description: Adds a hand-written REST endpoint and service for behaviour beyond generated CRUD. Use when the user asks for an action, workflow, search, report, upload, integration or custom API.
---

# Add an endpoint beyond CRUD

If it is only storing and reading an entity, use **add-entity** instead.

## 1. Settle

Method and path, input and output, who may call it, and what happens when it is refused.

## 2. Write the tests first

- `src/test/java/.../service/<Name>ServiceTest.java`: the rules, with Mockito.
- `src/test/java/.../web/rest/<Name>ResourceIT.java`: copy the annotations of
  `ExampleResourceIT`. Cover success, invalid input, anonymous (`401`), and another
  user's data (`404`).

Run them and see them fail for the right reason.

## 3. Implement in new classes

1. `service/<Name>Service.java`: `@Service`, `@Transactional`, constructor injection.
   Holds the rules. Reuse the generated repositories.
2. Request and response types: records in `service/dto/`, with validation annotations.
3. `web/rest/<Name>Resource.java`: HTTP only.

Name them after the action (`OrderCheckout`), never after the entity alone:
`OrderService` and `OrderResource` belong to JHipster.

Need a new query? Add your own repository interface, for example
`OrderSearchRepository`, or edit the generated one and list it in `.yo-resolve`.

## 4. Protect

`/api/**` already needs a login. Add role or owner checks as described in
`.agents/rules/security.mdc`.

## 5. Verify

- [ ] The new tests pass
- [ ] `./mvnw verify` passes, architecture test included
