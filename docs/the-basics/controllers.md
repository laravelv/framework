---
title: Controllers
description: Laravel V guide to Controllers.
---

# Controllers

Controllers are plain modules of handler functions. No structs, no base
class, no instantiation in route files — mirroring Laravel Go's handler
functions (`posts.Index`).

## Basic Controllers

```v
module controllers

import veb
import laravel
import app.models

pub fn tasks_index(mut ctx laravel.Context) veb.Result {
    tasks := ctx.orm().all[models.Task]()
    return ctx.json(tasks)
}
```

Register functions as route handlers — the type must be exactly `HandlerFn`
(`fn (mut laravel.Context) veb.Result`), which the compiler checks at the
route line:

```v
r.get_named('/tasks', controllers.tasks_index, 'tasks.index')
r.post('/tasks', controllers.tasks_store)
```

## Handling Input

Resolve services through `ctx.app`. Validate before writing:

```v
pub fn tasks_store(mut ctx laravel.Context) veb.Result {
    if ctx.req.data.len > 255 {
        return ctx.text('payload too large')
    }
    validator := ctx.validator()
    data := validator.validate({
        'title': ctx.req.data
    }, {
        'title': 'required|max:255'
    }) or {
        return ctx.text(err.msg())
    }
    mut orm := ctx.orm()
    task := models.Task{ title: data['title'] or { '' } }
    orm.save[models.Task](task) or {
        return ctx.server_error(err.msg())
    }
    return ctx.json(task)
}
```

> [!TIP]
> Controllers stay testable because every dependency arrives through `ctx` — typed accessors in handlers, `services.from(ctx)` for app services. In tests, bind an in-memory ORM and dispatch with `test_request()` — see [Testing](../digging-deeper/testing.md).

## Scaffolding

```sh
v run . make:controller Task
v run . make:model Task
```

This writes `app/controllers/task_controller.v` and `app/models/task.v` stubs. Expand them with `index / show / store / update / destroy` methods as your API grows.

Next: [Requests & Responses](../the-basics/requests.md) · [Validation(../the-basics/validation.md) · [Routing](routing.md)
