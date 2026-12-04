---
title: Testing
description: Laravel V guide to Testing.
---

# Tutorial: Testing Laravel V

HTTP assertions, database isolation, mocks, and snapshots.

## 1. HTTP Tests

```v
fn test_tasks_index() {
    app := bootstrap.boot()
    ctx := laravel.test_request(app, 'GET', '/tasks', '') or {
        assert false, err.msg()
        return
    }
    laravel.assert_status(ctx, 200)
    laravel.assert_see(ctx, '[]')
}
```

## 2. Database Isolation

Boot a fresh `:memory:` ORM per test — no shared state:

```v
fn test_create_task() {
    app := bootstrap.boot()
    mut orm := app.make[laravel.ORM]()
    orm.save[models.Task](models.Task{ title: 'Test' }) or { panic(err) }
    assert orm.all[models.Task]().len == 1
}
```

## 3. Facade Mocking

Swap any binding before dispatch:

```v
mut app := bootstrap.boot()
laravel.mock_service[laravel.Cache](mut app, laravel.new_cache())
```

`remember / forget / rebind` give the same control without a framework.

## 4. Snapshots

```v
snap := laravel.new_snapshot('tests/snapshots')
snap.assert_match('tasks-index', ctx.res.body)!
```

Delete a `.snap` file to re-baseline.

## 5. Deterministic Fuzz

`tests/router_fuzz_test.v` dispatches a 50-route matrix plus param/wildcard cases; `tests/validation_fuzz_test.v` runs a rule corpus. Extend the matrices when adding routes or rules.

Run it all: `v test tests/`.

Next: [Testing](testing.md) · [Artisan CLI](../digging-deeper/console.md)
