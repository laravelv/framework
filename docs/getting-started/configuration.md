---
title: Configuration
description: Configure a Laravel V application with the typed Config store.
---

# Configuration

All of Laravel V's configuration lives in the typed `Config` store —
flat string keys, no magic files. The framework ships production-shaped
defaults; providers may bind their own `Config` before boot, and values
can be snapshotted to disk for deploys.

## Reading Configuration

```v
cfg := ctx.config()
name := cfg.get('app.name', 'Laravel V')
env  := cfg.get('app.env', 'local')
```

`get` takes a default — there is no `none` case to forget. `has()` checks
presence; `all()` returns the whole map for debugging.

## Setting Values

```v
mut cfg := laravel.new_config()
cfg.load({
    'app.name':  'My App'
    'app.env':   'production'
    'cache.dir': 'storage/cache'
})
app.bind[laravel.Config](cfg)
```

Bind **before** providers boot: `base_app` only installs
`default_config()` when no `Config` is bound, so an explicit binding always
wins.

## Defaults

`laravel.default_config()` provides:

| Key | Default |
| --- | ------- |
| `app.name` | `Laravel V` |
| `app.env` | `local` |

Add your own keys (`mail.from`, `queue.default`, ...) with the same
`load()` call — flat strings keep every consumer honest.

## Caching for Production

Snapshot the config to skip rebuilding it on every boot:

```sh
v run . config:cache    # writes storage/config.cache
v run . config:clear    # removes it
```

Next: [Starter Kits](starter-kits.md) · [Request Lifecycle](lifecycle.md) · [Services](services.md)
