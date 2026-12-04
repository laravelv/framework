---
title: Facades
description: Thin explicit helpers that resolve shared services from an application.
---

# Facades

Facades are one-line helpers that resolve a service from an explicit
`&Application` — static in shape, never static in state. No globals, no
hidden container: the application travels as a parameter.

```v
orm       := laravel.app_orm(app)
cache     := laravel.app_cache(app)
validator := laravel.app_validator(app)
events    := laravel.app_events(app)
queue     := laravel.app_queue(app)
auth      := laravel.app_auth(app)
router    := laravel.app_router(app)
```

Every facade returns the same shared heap reference as `app.make[T]()`,
so mutations are visible everywhere. Prefer the typed `ctx.*` accessors
inside handlers and middleware (`ctx.orm()`, `ctx.cache()`, ...); reach
for facades in composition code that already holds `app`.

## Custom Facades

Wrap your own service the same way:

```v
pub fn app_stats(app &laravel.Application) &StatsService {
    return app.make[StatsService]()
}
```

Keep facades honest: one lookup, no logic, no caching beyond the shared
reference the container already provides.

Next: [Service Container](container.md) · [Service Providers](service-providers.md) · [Services](../getting-started/services.md)
