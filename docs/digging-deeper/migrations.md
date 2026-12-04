---
title: Migrations
description: Laravel V guide to Migrations.
---

# Migrations & Seeding

Evolve your schema with versioned `.sql` files. Files run in sorted order; rollbacks run in reverse.

## File Layout

```text
database/migrations/
  001_create_tasks.sql
  001_create_tasks.down.sql
  002_add_user_id.sql
database/seeds/
  001_tasks.sql
```

`run_migrations()` executes every `*.sql` except `*.down.sql`. `run_rollback()` executes every `*.down.sql` in reverse order. `run_seeds()` reuses the migration runner against a seeds directory.

## Running Migrations

```v
mut orm := app.make[laravel.ORM]()
laravel.run_migrations(mut orm, 'database/migrations')!
laravel.run_rollback(mut orm, 'database/migrations')!
laravel.run_seeds(mut orm, 'database/seeds')!
```

Via the CLI:

```sh
v run . migrate  # create_table for the example app
v run . seed     # insert a sample task
```

The example `bootstrap/app.v` implements both with the ORM directly; point them at your own migration directory as you grow.

## Writing Migrations

```sql
-- 001_create_tasks.sql
CREATE TABLE IF NOT EXISTS tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    completed INTEGER DEFAULT 0
);
```

```sql
-- 001_create_tasks.down.sql
DROP TABLE IF EXISTS tasks;
```

> [!TIP]
> Keep migrations additive after release: prefer `002_*.sql` altering tables over editing `001_*`. Rollbacks are for local iteration, not production data recovery.

Next: [Database](database.md) · [Artisan CLI](console.md) · [Seeders](seeders.md)
