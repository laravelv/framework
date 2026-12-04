---
title: Directory Structure
description: Laravel V guide to Directory Structure.
---

# Directory Structure

Laravel V mirrors [Laravel Go's](https://github.com/laravel/go) layout,
adapted to V's module system. The single deliberate divergence: Go's root
`models/` package lives at `app/models/` here, because two directories both
declaring `module models` would collide on import. Everything else maps 1:1.

```text
my-app/
  main.v                        # Thin entry: laravel.run(bootstrap.options())
  bootstrap/
    app.v                       # options() + boot() + migrate() + seed()
  routes/
    web.v                       # Browser routes (session, CSRF)
    api.v                       # Stateless JSON routes under /api
    channels.v                  # Broadcasting authorization
  handlers/
    welcome/show.v              # Plain handler functions (welcome.show)
  app/
    controllers/task_controller.v  # Struct handlers (alternative style)
    models/task.v  post.v  user.v  # Plain ORM structs
    providers/app_service_provider.v  # register() binds, boot() wires
  jobs/send_welcome_email.v     # Queued structs with handle(mut app)
  events/user_registered.v      # Typed event structs
  listeners/send_welcome_email.v# register(mut app) subscriptions
  commands/                     # ConsoleCommand structs + all() + boot_app()
  services/stats.v              # Plain services via services.new(app)
  database/
    migrations/                 # Compiled-in schema builders, run_all()
    seeders/                    # Starter data, run_all()
    factories/                  # Pure test-data constructors
  resources/
    views/                      # {{ key }} templates
    js/pages/                   # Inertia React pages (Welcome.tsx)
  tests/
    feature/                    # Full-stack tests through real routes
    *_test.v                    # Unit + fuzz suites
  laravel/                      # Framework core (do not edit per-app)
  storage/workflows/            # Durable workflow JSON state (created on demand)
  public/build/                 # Built Vite assets + manifest.json
  v.mod                         # Module name + version
```

## Mapping to Laravel Go

| Laravel Go | Laravel V | Notes |
| ---------- | --------- | ----- |
| `main.go` → `laravel.Run(bootstrap.Options())` | `main.v` → `laravel.run(bootstrap.options())` | Lowercase: V bans uppercase fn names |
| `bootstrap/app.go` | `bootstrap/app.v` | `options()` returns `laravel.Options` |
| `routes/web.go, api.go, channels.go` | `routes/web.v, api.v, channels.v` | Same split, same `web(mut r, cfg)` signatures, incl. `/up` health route |
| `handlers/<res>/` | `handlers/<res>/` | Same; e.g. `handlers/welcome/show.v` |
| `models/` | `app/models/` | Diverged (module-name collision); see above |
| `jobs/`, `events/`, `listeners/` | Same | Same subscription/dispatch shape |
| `commands/` | `commands/` | `ConsoleCommand` interface + `all()` registry |
| `database/` | `database/` | `migrations`, `seeders`, `factories` |
| `services/` | `services/` | `services.new(app)` instead of `services.From(ctx)` |
| `tests/feature/` | `tests/feature/` | `test_request` instead of HTTP client |

## Composition Rule

Only `bootstrap/` and `commands/` compose providers and routes, via
`laravel.base_app()` + direct route-file calls + `laravel.register_core()`
— the same steps in `bootstrap.boot()`, `commands.boot_app()`, and the
`laravel.run` app path — so HTTP, console, and tests can never drift
apart. Nothing else imports `bootstrap`, and framework code (`laravel/`)
never imports app code. Route files receive `mut r &laravel.Router` and
`cfg &laravel.Config` as parameters and never reach into the container.

## Handlers vs Controllers

`handlers/` holds plain functions — best for CRUD endpoints. `app/controllers/`
holds plain-function modules per resource (`tasks_index`, `tasks_show`, ...).
Both are first-class; a handler is anything of type
`fn (mut laravel.Context) veb.Result`, checked by the compiler at the route
line. See [Controllers](../the-basics/controllers.md) and the `writing-laravel-v-apps` skill.

## Next Steps

[Request Lifecycle](lifecycle.md) · [Routing](../the-basics/routing.md) · [Testing](../digging-deeper/testing.md)
