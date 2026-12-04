---
title: Logging
description: Log to stderr and files from Laravel V using V's standard log module.
---

# Logging

Laravel V logs through V's standard `log` module — no global logger, no
facades. Create a logger where you need it and pass it down explicitly.

## Basic Usage

```v
import log

mut l := log.Log{}
l.set_level(.info)
l.info('booted with ${routes} routes')
l.warn('cache miss: ${key}')
l.error('queue failed: ${err}')
```

Log to a file by setting the output:

```v
mut l := log.Log{}
l.set_output_file('storage/app.log') or { panic(err) }
```

## Conventions

- **Errors carry context**: log what was attempted plus the key, id, or
  route involved — never a bare message.
- **One logger per subsystem**: a queue worker and an HTTP handler should
  not share mutable log state; construct small loggers at composition
  points (`bootstrap/`, `commands/`) and pass them in.
- **Keep hot paths quiet**: `info` at startup and lifecycle events, `debug`
  behind a flag, `warn`/`error` for actionables.

> **Roadmap note:** daily-rotated file channels (Laravel's `daily` driver)
> do not exist yet — rotate with the OS (`logrotate`) or an external
> collector for now.

Next: [Errors](errors.md) · [Configuration](../getting-started/configuration.md)
