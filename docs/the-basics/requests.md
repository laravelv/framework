---
title: Requests
description: Reading route parameters, bodies, headers, and query strings from laravel.Context.
---

# Requests

Handlers receive `mut ctx laravel.Context`, which embeds `veb.Context` and
adds the application reference, the authenticated user, and route params.
Read everything through `ctx` — never globals.

## Route Parameters

```v
pub fn tasks_show(mut ctx laravel.Context) veb.Result {
    id := ctx.param('id') or { return ctx.not_found() }
    // ... find task by id
}
```

`param` returns `?string`: a missing parameter is an explicit `or` branch,
not a silent empty string. Wildcards capture the tail:

```v
r.get('/files/:path...', file_handler)
// /files/a/b/c → ctx.param('path') == 'a/b/c'
```

See [Routing](routing.md) for path matching rules.

## Body, Headers, Query

| Source | API |
| ------ | --- |
| Raw body | `ctx.req.data` (length-check before validating) |
| Header | `ctx.get_custom_header('Name') or { '' }` |
| Query string | stripped before matching; on `ctx.req` via veb |

```v
if ctx.req.data.len > 255 {
    return ctx.text('payload too large')
}
token := ctx.get_custom_header('Authorization') or { '' }
```

## Authenticated User

The `auth` middleware verifies the bearer token and sets `ctx.user`:

```v
user := ctx.user // '' when the middleware did not run or failed
```

## Services

Reach services through typed accessors — `ctx.orm()`, `ctx.cache()`,
`ctx.validator()`, `ctx.queue()`, `ctx.events()`, `ctx.auth()`,
`ctx.config()` — and app services via `services.from(ctx)`. See
[Request Lifecycle](../getting-started/lifecycle.md).

Next: [Responses](responses.md) · [Validation](validation.md) · [Middleware](middleware.md)
