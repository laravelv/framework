---
title: Queues
description: Laravel V guide to Queues.
---

# Queues

Run deferred work via a `Job` interface. The default driver is in-memory; Redis and SQS structs provide compatible API surfaces for future drivers.

## Defining Jobs

```v
struct SendWelcomeEmail {
    user_id int
pub mut:
    mail &laravel.MailerService = unsafe { nil }
}

fn (j SendWelcomeEmail) handle(mut app laravel.Application) {
    _ = app
    // ... send the email via j.mail (set explicitly at dispatch)
}
```

Any struct implementing `handle(mut app Application)` is a `Job`.
Dependencies travel on the struct — never `app.make` inside `handle`.

## Pushing & Working

```v
mut queue := laravel.new_queue()
app.bind[laravel.Queue](queue)

mut queue := app.make[laravel.Queue]()
queue.push(SendWelcomeEmail{ user_id: 1, mail: app.make[laravel.MailerService]() })
queue.work(mut app) // runs all jobs, then empties the queue
```

Process pending jobs from the CLI:

```sh
v run . queue:work
# → "queue processed"
```

The same call is exposed to agents as the `queue_work` [MCP tool](console.md).

## Queue Drivers

| Type | Constructor | Notes |
| ---- | ----------- | ----- |
| In-memory (default) | `laravel.new_queue()` | Synchronous, emptied by `work()`. Ideal for tests and local dev |
| Redis-compatible | `laravel.new_redis_queue()` | `host` / `port` fields, `connect()`, `is_connected()`; persistence optional |
| SQS-compatible | `laravel.new_sqs_queue()` | `region` / `queue_url` fields; same `push` / `work` surface |

```v
mut rq := laravel.new_redis_queue()
rq.host = '127.0.0.1'
rq.connect() or { panic(err) }
rq.push(SendWelcomeEmail{ user_id: 2 })
```

> [!WARNING]
> All drivers currently execute in-memory. Do not rely on queues for durability yet — track status in the [Database](database.md) or [Workflows](workflows.md) if a restart must not lose work.

Next: [Events](events.md) · [Artisan CLI](console.md)
