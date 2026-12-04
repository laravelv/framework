---
title: Queues
description: Laravel V guide to Queues.
---

# Tutorial: Background Jobs & Queues

Dispatch, batch, chain, recover, and schedule background work.

## 1. Define a Job

```v
struct WelcomeEmail {
    user_id int
pub mut:
    mail &laravel.MailerService = unsafe { nil }
}

fn (j WelcomeEmail) handle(mut app laravel.Application) {
    _ = app
    // ... send via j.mail (set explicitly at dispatch, never looked up)
}
```

## 2. Dispatch & Work

Dependencies travel on the job struct, set explicitly at dispatch:

```v
mut q := app.make[laravel.Queue]()       // worker context: explicit composition
q.push(WelcomeEmail{ user_id: 1, mail: app.make[laravel.MailerService]() })
q.work(mut app)
```

```sh
v run . queue:work
```

## 3. Batches & Chains

```v
mut batch := laravel.new_job_batch('onboarding')
batch.add(WelcomeEmail{ user_id: 1 })
batch.dispatch(mut queue)
batch.work_all(mut app)

mut chain := laravel.new_job_chain()
chain = chain.then(WelcomeEmail{ user_id: 1 })
chain.run(mut app) // sequential, order preserved
```

## 4. Failed Jobs

```v
mut failed := laravel.new_failed_job_store()
failed.record('WelcomeEmail', 'smtp timeout')
failed.count() // 1 — inspect, alert, retry
```

## 5. Rate Limit & Schedule

```v
mut limiter := laravel.new_rate_limiter(mut cache)
if limiter.hit('user:1', 10, 60) {
    queue.push(WelcomeEmail{ user_id: 1, mail: app.make[laravel.MailerService]() })
}

sched.hourly('queue-retry', fn (mut app laravel.Application) {
    mut q := app.make[laravel.Queue]()
    q.work(mut app)
})
sched.run_due(mut app, false)
```

Durable state between restarts lives in [Workflows](../digging-deeper/workflows.md); observability rows go to `DatabaseQueueDescriptor`.

Next: [Queues](queues.md) · [Scheduling](../digging-deeper/scheduling.md)
