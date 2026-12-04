---
title: Service Container
description: Explicit bind-once service storage with typed accessors and no globals.
---

# Service Container

The container stores one instance per type, keyed by type name. It is
bound once at startup (providers, boot) and read through typed accessors
everywhere else. Application code never calls `make` directly.

## Binding

```v
// register() — the only place bindings are created:
app.bind[laravel.Cache](laravel.new_cache())

// Reading in composition roots and tests:
mut cache := app.make[laravel.Cache]()
cache.put('greeting', 'hello', 60)

// Guard before resolving:
if app.has[laravel.Queue]() {
    // ...
}
```

`make[T]()` panics when the service was never bound — bind everything
your routes need in `register()` so miswiring fails at boot.

## Reading in App Code

Handlers and middleware use typed accessors, never `app.make`:

```v
tasks := ctx.orm().all[models.Task]()
data  := ctx.validator().validate(input, rules) or { return ctx.text(err.msg()) }
```

| Accessor | Service |
| -------- | ------- |
| `ctx.orm()` | `ORM` |
| `ctx.cache()` | `Cache` |
| `ctx.validator()` | `Validator` |
| `ctx.events()` | `Events` |
| `ctx.queue()` | `Queue` |
| `ctx.auth()` | `Auth` |
| `ctx.config()` | `Config` |
| `ctx.router()` | `Router` |

App services go through `services.from(ctx)` — see
[Services](../getting-started/services.md).

## Singletons and Mocks

- `remember(factory)` resolves once and memoizes (expensive singletons).
- `rebind(service)` replaces a binding — the facade-mocking primitive
  tests use to swap fakes (`mock_service`).
- `forget[T]()` drops a binding so the next `remember` rebuilds it.

Next: [Service Providers](service-providers.md) · [Facades](facades.md) · [Request Lifecycle](../getting-started/lifecycle.md)
