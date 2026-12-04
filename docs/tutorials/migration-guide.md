---
title: Migration Guide
description: Laravel V guide to Migration Guide.
---

# Migration Guide: Laravel PHP → Laravel V

Coming from Laravel? Most concepts transfer; the differences come from V's static typing and explicitness.

## Globals → Container

```php
// Laravel: facades resolve from the container behind the scenes
Cache::put('k', 'v', 60);
```

```v
// Laravel V: the application is always explicit
mut cache := app.make[laravel.Cache]()
cache.put('k', 'v', 60)
// or the facade helper with an explicit app:
cache := laravel.app_cache(app)
```

There are no static facades. Handlers receive `ctx.app`; providers and commands receive `mut app`.

## Dynamic → Typed

| Laravel (PHP) | Laravel V |
| ------------- | --------- |
| `request('name')` mixed | `ctx.param('name') string`, `ctx.req.data string` |
| Eloquent magic attributes | Struct fields with ORM tags |
| `validate()` throws `ValidationException` | `validate() !map` returns `error('validation: …')` |
| `null` returns | `?T` option types with `or { fallback }` |
| `auth()->user()` | `ctx.user` (set by middleware) or `auth.verify_token(t)?` |

## Routing

Same verbs and groups; handlers are plain functions, never struct instances:

```v
r.group('/admin', fn (mut g laravel.RouterGroup) {
    g.middleware('auth')
    g.get('/tasks', controllers.tasks_index)
})
```

## ORM

```php
Task::where('done', false)->get();
```

```v
tasks := orm.all[models.Task]()
open := laravel.filter_items(tasks, fn (t models.Task) bool { return !t.completed })
page := laravel.paginate(open, 1, 15)
```

V's ORM maps structs to SQLite. Dynamic query scopes become `filter_items` predicates (in-memory) or `exec_raw` SQL for large tables. Schema changes use `Schema` builder or `.sql` migrations — see [Migrations](../digging-deeper/migrations.md).

## Auth

Tokens are `payload.signature` strings verified with `verify_token() ?string`. Sessions are explicit `Session` values, not cookie middleware. Gates mirror Laravel's API one-to-one.

## What Doesn't Transfer

- Eloquent relationships as magic properties — use `filter_items` / `paginate` helpers.
- Blade directives — views are `{{ key }}` templates; logic lives in controllers.
- Service container auto-wiring — every binding is an explicit `app.bind[T]()`.

Next: [Introduction(../index.md) · [Architecture](../packages/container.md)
