---
title: Service Providers
description: Registering services and wiring middleware, listeners, and gates in Laravel V.
---

# Service Providers

Providers own composition: `register()` binds services into the container,
`boot()` runs after every provider has registered. The framework calls
each phase in order — providers never run handlers or touch requests.

## Registering Services

```v
pub struct AppServiceProvider {}

pub fn (p AppServiceProvider) register(mut app laravel.Application) {
    mut orm := laravel.new_orm(':memory:') or { panic(err) }
    orm.create_table[models.Task]() or { panic(err) }

    app.bind[laravel.ORM](orm)
    app.bind[laravel.Cache](laravel.new_cache())
    app.bind[laravel.Validator](laravel.new_validator())
    app.bind[laravel.Events](laravel.new_events())
    app.bind[laravel.Queue](laravel.new_queue())
    app.bind[laravel.Auth](laravel.new_auth())
}
```

Bind everything routes need here. `make[T]()` panics on unbound services,
so a missing bind fails at boot, not in production.

## Lifecycle Hooks

```v
pub fn (p AppServiceProvider) boot(mut app laravel.Application) {
    _ = app // middleware and listeners are declared in bootstrap.options()
}
```

Middleware and listeners are declared explicitly in `bootstrap.options()`
(see [Middleware](../the-basics/middleware.md) and [Events](../digging-deeper/events.md)),
so the whole pipeline is visible in one place; providers stay focused on
bindings.

Register providers in order in `bootstrap/app.v`:

```v
mut providers_list := []laravel.ServiceProvider{}
providers_list << providers.AppServiceProvider{}
```

Next: [Service Container](container.md) · [Facades](facades.md) · [Request Lifecycle](../getting-started/lifecycle.md)
