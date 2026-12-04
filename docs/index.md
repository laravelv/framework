---
layout: home

hero:
  name: Laravel V
  text: A full-stack web framework for ambitious V applications.
  tagline: Routing, validation, ORM, queues, auth, Inertia, and testing — batteries included, statically typed, no globals.
  actions:
    - theme: brand
      text: Get Started
      link: /getting-started/installation
    - theme: alt
      text: View on GitHub
      link: https://github.com/laravelv/laravel

features:
  - title: Explicit by design
    details: Routes, middleware, and services are wired as plain values in bootstrap.options(). No container magic, no globals — every dependency is visible.
  - title: Batteries included
    details: Router, SQLite ORM, migrations, validation, cache, events, queues, auth, mail, notifications, sessions, Inertia, and testing out of the box.
  - title: Statically typed
    details: Handler signatures, service accessors, and Validatable models are checked at compile time. V catches what other frameworks leave for production.
  - title: Fast by construction
    details: veB-powered HTTP, in-process dispatch for tests, and a stock V 0.5.2 CI loop that keeps every commit green.
---

## New here?

Start with [Installation](/getting-started/installation), then read
[Request Lifecycle](/getting-started/lifecycle) to see how an application
fits together. Coming from PHP or Go? The
[Tutorials](/tutorials/blog) walk you through a blog, an authenticated API,
queues, and testing.

## At a glance

```v
// routes/web.v
pub fn web(mut r &laravel.Router, cfg &laravel.Config) {
    r.get('/', welcome.show)
    r.get_named('/tasks', controllers.tasks_index, 'tasks.index')
    r.post('/tasks', controllers.tasks_store)
    r.fallback(laravel.not_found_handler)
}
```

```v
// app/controllers/task_controller.v
pub fn tasks_index(mut ctx laravel.Context) veb.Result {
    tasks := ctx.orm().all[models.Task]()
    return ctx.json(tasks)
}
```

<PageFeedback />
