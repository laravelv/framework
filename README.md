# Laravel V — Framework Core

The reusable framework module behind Laravel V, analogous to
[`laravel/go-framework`](https://github.com/laravel/go) (`go.laravel.com`):
service container, service providers, facades, HTTP kernel, routing engine,
middleware pipeline, bootstrap options, configuration, views helpers, and
HTTP testing utilities. Application code lives in
[`laravel-v/laravel`](https://github.com/laravel-v/laravel); feature packages
(`orm`, `cache`, `validation`, ...) depend on this module.

## Install

V resolves this module from `.vmodules`. Pin a version next to your app:

```sh
mkdir -p .vmodules
git clone https://github.com/laravel-v/framework .vmodules/laravel
git -C .vmodules/laravel checkout v0.1.0
```

Then `import laravel` in your code. No registry, no globals — the directory
name `laravel` is the module name (files declare `module laravel`).

## Layout

```text
framework/
  application.v        # Container: bind / make (&T shared refs) / has
  application_ext.v    # remember / forget / rebind
  contracts.v          # ServiceProvider, ConsoleCommand, EventSubscriber, ModuleManifest
  router.v             # Router, RouterGroup, Context, App (veb kernel)
  resource_routing.v   # resource() CRUD sets, fallback()
  router_cache.v       # save/load route caches
  options.v            # Options{routes, providers, commands}, run(), health_check
  config.v             # Config store + file cache
  events.v             # Typed Events dispatcher
  events_bus.v         # StringBus named events + wildcards
  testing.v            # test_request / test_request_with_headers (no listener)
  http_assert.v        # assert_status / assert_see / mock_service / Snapshot
  view.v vite.v assets.v openapi.v  # Frontend + API helpers
  facades.v            # app_router / app_events (per-type facades live in packages)
```

## Rules

- This module imports nothing but the V standard library (`veb`, `os`, ...).
  It must never depend on a feature package — packages depend on it.
- `V 0.5.2` pinned (stock `7647ce1`): no map copies, `x.json2` with explicit
  options, no uppercase fn names, interface slices built with append.
- `v fmt -w` touched files before committing.

## Test

```sh
v vet . && v test .
```
