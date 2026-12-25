---
name: change-database
description: Adds a hand-written Liquibase changelog for schema or data changes that app.jdl cannot express. Use for an index, partial unique constraint, column rename that keeps data, backfill, seed data or extension.
---

# Change the database by hand

New tables, fields and relationships belong in `app.jdl`: use **add-entity**.

## Steps

1. Create `src/main/resources/config/liquibase/changelog/<yyyyMMddHHmmss>_<what>.xml`,
   using the current UTC time.

```xml
<?xml version="1.0" encoding="utf-8"?>
<databaseChangeLog
    xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-latest.xsd">

    <changeSet id="20260101120000-1" author="your-name">
        <createIndex tableName="example" indexName="idx_example_title">
            <column name="title"/>
        </createIndex>
    </changeSet>
</databaseChangeLog>
```

2. Include it in `config/liquibase/master.xml`, directly above the line
   `jhipster-needle-liquibase-add-incremental-changelog`:

```xml
<include file="config/liquibase/changelog/20260101120000_index_example_title.xml" relativeToChangelogFile="false"/>
```

3. For anything Liquibase has no tag for, such as a partial index, use `<sql>` and
   add a `<rollback>`.

## Rules

- One concern per changeSet. Never edit a committed one; add another.
- Order matters when old and new versions run side by side: add, backfill, switch
  the code, remove later.
- Dropping or rewriting data: say what will be lost and ask first.
- Renaming a column: `renameColumn` here. Then rename the field in `app.jdl` and
  regenerate, and delete the drop-and-add changelog JHipster wrote for it, together
  with its include, **before committing**.

## Verify

- [ ] `./mvnw verify` passes; the tests apply every changelog to an empty Postgres
- [ ] No committed changelog changed
