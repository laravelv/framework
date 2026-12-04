---
title: Workflows
description: Laravel V guide to Workflows.
---

# Workflows

Durable, file-backed key/value state for long-running processes. Each workflow persists to `storage/workflows/<id>.json`.

## Basic Usage

```v
mut wf := laravel.new_workflow('order-42')
wf.set('status', 'paid')
wf.set('step', 'ship')

status := wf.get('status') or { 'unknown' }
wf.has('status')   // true
wf.keys()          // ['status', 'step']
wf.delete('step')
wf.exists()        // true once saved
wf.reset()         // clear state (persists empty map)
```

State is saved on every `set`, `delete`, and `reset`. Call `load()` to re-read from disk after external changes:

```v
mut wf := laravel.new_workflow('order-42')
wf.load()
```

> [!WARNING]
> IDs containing `..`, `/`, or `\` are replaced with `invalid` to prevent path traversal. Use slugs like `order-42`, not paths.

Next: [Queues](queues.md) · [Cache](cache.md)
