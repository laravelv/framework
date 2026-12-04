---
title: Concurrency
description: Fan out work with V's spawn, channels, and waitgroups — and when to use queues instead.
---

# Concurrency

V gives you `spawn`, channels, and `sync.WaitGroup` — use them for
parallel CPU or I/O inside a single process. For work that must survive
restarts or scale across machines, use [Queues](queues.md) instead.

## Fan-out / Fan-in

```v
import sync

mut wg := sync.new_waitgroup()
results := chan string{cap: tasks.len}
for task in tasks {
    wg.go(fn [task, results] () {
        results <- work(task)
    })
}
wg.wait()
mut out := []string{}
for _ in 0 .. tasks.len {
    out << <-results
}
```

Rules that keep concurrent V correct:

- Share by communicating: send values over channels, not through
  unguarded mutables.
- `select` on channels with timeouts rather than busy loops.
- Never hold a request `Context` past the response — copy out what the
  background step needs.

## When Queues Win

Concurrency primitives die with the process. If the work must be
retried, audited, rate-limited, or run later, push a `Job` instead:

```v
mut q := ctx.queue()
q.push(jobs.SendWelcomeEmail{ email: 'a@x.io', cache: ctx.cache() })
```

See [Queues](queues.md) for drivers, batches, chains, and failed-job
storage, and [Task Scheduling](scheduling.md) for cron-like runs.

Next: [Queues](queues.md) · [Task Scheduling](scheduling.md)
