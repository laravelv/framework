---
title: Middleware
description: Laravel V guide to Middleware.
---

# Middleware

Middleware runs before a route handler. Return `false` to stop dispatch with your own response.

## Defining Middleware

A `MiddlewareFn` takes `mut ctx laravel.Context` and returns `(bool, veb.Result)`:

```v
fn auth_middleware(mut ctx laravel.Context) (bool, veb.Result) {
    mut token := ctx.get_custom_header('Authorization') or { '' }
    if token.starts_with('Bearer ') {
        token = token.all_after('Bearer ')
    }
    auth := ctx.auth()
    user := auth.verify_token(token) or {
        return false, ctx.text('Unauthorized')
    }
    ctx.user = user
    return true, veb.no_result()
}
```

Declare middleware in `bootstrap.options()` (`middleware:` list); the
framework registers each entry at boot. Services the middleware needs are
passed explicitly when the value is created — never resolved inside.

```v
// bootstrap/app.v
middleware: providers.middleware_defs()

// app/providers/app_service_provider.v
pub fn middleware_defs() []laravel.MiddlewareDef {
    mut out := []laravel.MiddlewareDef{}
    out << laravel.MiddlewareDef{ name: 'auth', mw: auth_middleware }
    return out
}
```

## Applying Middleware

| Scope | How |
| ----- | --- |
| Single route | `r.add('GET', '/admin', h, ['auth'])` |
| Group | `g.middleware('auth')` inside `r.group(...)` |
| Global (subsequent routes) | `r.use(['log'])` |

Unknown middleware names are skipped silently, so typo-check names in tests via `router.routes()`.

## Example: Group Protection

```v
r.group('/admin', fn (mut g laravel.RouterGroup) {
    g.middleware('auth')
    g.get('/tasks', controllers.tasks_index)
})
```

The example `AppServiceProvider` ships an `auth` middleware that verifies an `Auth` token (optionally `Bearer`-prefixed) and stores the user on `ctx.user`. Missing or invalid tokens get a plain-text `Unauthorized` response.

## Writing Good Middleware

- Keep it small: authenticate, authorize, or normalize — then delegate to the handler.
- Use `ctx.orm()` / `ctx.cache()` / ... for services; never stash request state in module globals.
- Return `veb.no_result()` on success; only construct a `Result` when short-circuiting.

Next: [Routing](routing.md) · [Controllers](controllers.md) · [Authentication](../security/authentication.md)
