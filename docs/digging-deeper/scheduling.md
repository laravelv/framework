---
title: Scheduling
description: Laravel V guide to Scheduling.
---

# Scheduling

Run closures on a cron-like interval without a system crontab. The scheduler is in-process: call `run_due()` from a loop, a worker, or a timer.

## Defining Tasks

```v
mut sched := laravel.new_scheduler()
app.bind[laravel.Scheduler](sched)

mut sched := app.make[laravel.Scheduler]()
sched.every_minute('prune-tokens', fn (mut app laravel.Application) {
    // ... delete expired tokens
})
sched.hourly('queue-retry', fn (mut app laravel.Application) {
    mut q := app.make[laravel.Queue]()
    q.work(mut app)
})
sched.daily('report', fn (mut app laravel.Application) {
    // ... send daily digest
})
```

| Helper | Interval |
| ------ | -------- |
| `call(name, seconds, task)` | Custom interval |
| `every_minute(name, task)` | 60 s |
| `hourly(name, task)` | 3600 s |
| `daily(name, task)` | 86400 s |

## Running Due Tasks

```v
ran := sched.run_due(mut app, false) // only elapsed tasks
ran := sched.run_due(mut app, true)  // force all (useful in tests)

sched.names() // sorted task names, e.g. for route:list-style listings
```

> [!TIP]
> Pair with `queue:work`: schedule an `hourly` task that works the queue, then run one long-lived process instead of cron + workers.

Next: [Queues](queues.md) · [Artisan CLI](console.md)
