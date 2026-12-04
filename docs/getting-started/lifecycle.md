---
title: Lifecycle
description: Laravel V guide to Lifecycle.
---

# Request Lifecycle

How a request flows through Laravel V, from socket to response. The whole
path is explicit — no hidden container lookups, no globals.

## 1. Boot (once per process)

```v
// main.v
fn main() {
    mut app := bootstrap.boot()
    laravel.run(app, bootstrap.options())
}
```

`bootstrap.boot()` composes the application in order:

1. **Providers** — `laravel.base_app(options())` registers each
   `ServiceProvider` and calls `boot()`. `register()` binds services
   (`ORM`, `Cache`, `Validator`, `Events`, `Queue`, `Auth`); `boot()`
   runs after every provider has registered.
2. **Config** — `default_config()` is bound unless a provider bound one.
3. **Middleware** — every `Options.middleware` entry is registered by name.
4. **Routes** — `routes.web/api/channels(mut r, cfg)` run with the router
   and config as explicit parameters. No route file touches the container.
5. **Core** — `register_core` adds `GET /up` and snapshots the router.
6. **Listeners** — `listeners.register(mut app)` subscribes typed handlers.

Console commands (`queue:work`, `migrate`, ...) boot the same way through
`commands.boot_app()`, so CLI and HTTP can never drift apart.

## 2. Dispatch (per request)

`veb` hands the connection to `App.handle`, which delegates to
`Router.dispatch(mut ctx)`:

1. The router sets `ctx.app` and matches `METHOD + path` — exact map first,
   then `:param` and wildcard patterns.
2. Named middleware for the route runs in order; the first `false` stops
   dispatch with its own response.
3. The handler runs: `fn (mut ctx laravel.Context) veb.Result`.
4. Unmatched paths get `ctx.not_found()` (or the `fallback` handler).

## 3. Inside a handler

Handlers read everything from `ctx` — typed accessors, never the container:

| Need | API |
| ---- | --- |
| Route parameter | `ctx.param('id') or { return ctx.not_found() }` |
| Query/body/header | `ctx.req` (`data`, `header`, `url`) |
| Authenticated user | `ctx.user` (set by `auth` middleware) |
| Database | `ctx.orm()` |
| Validation | `ctx.validator()` (+ `Validatable` models) |
| Cache / queue / events | `ctx.cache()` / `ctx.queue()` / `ctx.events()` |
| Auth guard / config | `ctx.auth()` / `ctx.config()` |
| URL generation | `ctx.router().url_for('tasks.show', {'id': '7'})` |
| App services | `services.from(ctx)` |

Handlers return `veb.Result` via `ctx.text`, `ctx.json`, `ctx.not_found`,
`ctx.server_error`. Fallible steps use `or` blocks that return early —
the same shape as the rest of V.

## 4. Respond

`veb` writes the response. Background work leaves the request path: push a
`Job` (dependencies set explicitly at dispatch) and return immediately;
`queue:work` runs it in a worker context with the same boot.

See [Services](services.md) · [Routing](../the-basics/routing.md) · [Middleware](../the-basics/middleware.md)
