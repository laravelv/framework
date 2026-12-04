---
title: Development
description: Laravel V guide to Development.
---

# Packages & Modularity

Laravel V ships as one repository with a lean core and optional in-tree modules. This page explains the architecture decision and how to extend it.

## Decision: Extension Points First, Split Later

Splitting into `laravel-v/orm`, `laravel-v/auth`, `laravel-v/queue`, … was evaluated and deliberately deferred:

1. **Atomic refactors beat cross-repo churn** at this size (~3k LOC framework). Renames and container-key changes stay in one PR.
2. **One CI pipeline** (`v test`, `v fmt -l`, `v vet`, benchmarks) guards every module on every push.
3. **No version-skew**: modules and core compile together; no dependency-range breakage.

When a module grows its own release cadence, it can move out with its provider + container keys unchanged. The manifest below is the split roadmap.

## Module Manifests

`laravel.module_manifests()` lists every optional module:

```v
for m in laravel.module_manifests() {
    println('${m.name} ${m.version} — ${m.description}')
}
// orm, auth, queue, events, validation, cache, console,
// testing, mail, filesystem, notifications, scheduler, inertia
```

## Extension Points

| Concern | Hook |
| ------- | ---- |
| Services | `app.bind[T]()` in providers; read via `ctx.orm()/cache()/...` in handlers, `app.make[T]()` only in composition roots/tests |
| Lifecycle | `ServiceProvider.register / boot` |
| HTTP | `Router`, `MiddlewareFn`, `HandlerFn`, route cache `save/load/rehydrate` |
| CLI | `Console.register(cmd)` with `ConsoleCommand` interface |
| Events | `Events` (typed) + `StringBus` (named, wildcard, queue bridge) + `EventSubscriber` |
| Validation | `Validator` built-ins + `RuleRegistry` custom rules |
| Config | `Config` store with `save_cache / load_cache` |

Opt in per app by binding only what you need:

```v
pub fn (p AppServiceProvider) register(mut app laravel.Application) {
    app.bind[laravel.Config](laravel.new_config())
    app.bind[laravel.Cache](laravel.new_cache())
    app.bind[laravel.RuleRegistry](laravel.new_rule_registry())
    app.bind[laravel.StringBus](laravel.new_string_bus())
    app.bind[laravel.Scheduler](laravel.new_scheduler())
}
```

Next: [Architecture](../packages/container.md) · [Roadmap(https://github.com/laravelv/laravel)
