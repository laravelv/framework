---
title: Responses
description: Returning text, JSON, errors, and generated URLs from Laravel V handlers.
---

# Responses

Handlers return `veb.Result` through the `ctx` helpers. Pick the narrowest
one that expresses the outcome:

```v
return ctx.text('Home')          // text/plain
return ctx.json(tasks)           // application/json
return ctx.not_found()           // 404 (used by the router for misses)
return ctx.server_error(msg)     // 500
return ctx.text('Unauthorized')  // 200 + body (set status via veb as needed)
```

## JSON APIs

```v
pub fn tasks_index(mut ctx laravel.Context) veb.Result {
    tasks := ctx.orm().all[models.Task]()
    return ctx.json(tasks)
}
```

Error payloads keep the `field reason` format stable — feature tests assert
on it:

```v
data := validator.validate(input, rules) or {
    return ctx.json({ 'error': err.msg() })
}
```

## Redirects and URLs

Build URLs from named routes instead of concatenating strings:

```v
url := ctx.router().url_for('tasks.show', {'id': '7'}) // '/tasks/7'
```

See [Routing](routing.md) for naming routes with `*_named`.

## OpenAPI

Generate a spec straight from the route table:

```v
mut r := app.mut_router()
json := laravel.openapi_json('Tasks API', r.routes())
```

Serve it from a route (see [Routing](routing.md#open-api-generation)).

Next: [Requests](requests.md) · [Routing](routing.md) · [Testing](../digging-deeper/testing.md)
