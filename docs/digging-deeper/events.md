---
title: Events
description: Laravel V guide to Events.
---

# Events

A typed, in-process dispatcher. Listeners are keyed by event type — no string names to mistype.

## Defining Events

Events are plain structs:

```v
struct OrderShipped {
    order_id int
}
```

## Listening & Dispatching

```v
mut events := laravel.new_events()
app.bind[laravel.Events](events)

// Register in bootstrap.boot() (explicitly, not in a provider):
listeners.register(mut app)

// The register function subscribes with the typed API — use it directly
// for one-off subscriptions in tests:
mut evts := app.make[laravel.Events]()
evts.listen[OrderShipped](fn (app &laravel.Application, e OrderShipped) {
    println('shipped ${e.order_id}')
})

// Fire:
evts.dispatch[OrderShipped](app, OrderShipped{ order_id: 42 })
```

Multiple listeners per type are all invoked in registration order. Dispatching an event with no listeners is a no-op.

> [!NOTE]
> Events are synchronous and in-process. For work that should survive a restart or run in the background, push a [Job](queues.md) instead.

Next: [Queues](queues.md) · [Cache](cache.md)
