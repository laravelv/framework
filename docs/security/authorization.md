---
title: Authorization
description: Laravel V guide to Authorization.
---

# Authorization

Gates define named abilities as closures. Call them from middleware, controllers, or views.

## Defining Abilities

```v
mut gate := laravel.new_gate()
gate.define('admin', fn (app &laravel.Application, user string) bool {
    return user == 'admin'
})
gate.policy('update-task', fn (app &laravel.Application, user string) bool {
    return user != '' // replace with real ownership check
})
```

`policy()` is an alias for `define()`.

## Checking Abilities

```v
if gate.allows(app, 'admin', ctx.user) {
    // ...
}
if gate.deny(app, 'admin', ctx.user) {
    return ctx.text('Forbidden')
}
gate.authorize(app, 'admin', ctx.user) or {
    return ctx.text('Forbidden')
}
```

| Method | Returns |
| ------ | ------- |
| `allows(app, name, user) bool` | `false` for unknown abilities |
| `deny(app, name, user) bool` | Negation of `allows` |
| `authorize(app, name, user) !` | Error `gate: unauthorized` when denied |

> [!TIP]
> Keep gates pure: `(app, user) → bool`. Load models inside the closure via `app.make[laravel.ORM]()` so policies stay testable.

Next: [Authentication](../security/authentication.md) · [Middleware](../the-basics/middleware.md)
