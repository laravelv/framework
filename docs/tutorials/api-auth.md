---
title: Api Auth
description: Laravel V guide to Api Auth.
---

# Tutorial: API + Authentication

Token auth, refresh flow, and gates for a JSON API.

## 1. Issue Tokens on Login

```v
auth := app.make[laravel.Auth]()
token := auth.issue_token('amina')
refresh := auth.issue_refresh_token('amina')
```

## 2. Protect Routes

Middleware is registered once in a provider's `boot()` (see
[Middleware](../the-basics/middleware.md)); route files only apply it by name:

```v
r.group('/api', fn (mut g laravel.RouterGroup) {

```v
r.group('/api', fn (mut g laravel.RouterGroup) {
    g.middleware('auth')
    g.get('/tasks', controllers.tasks_index)
})
```

The middleware accepts `Authorization: Bearer <token>`, verifies it, and sets `ctx.user`.

## 3. Refresh

```v
fresh := auth.refresh(refresh_token) or {
    return ctx.text('Unauthorized')
}
```

## 4. Authorize with Gates

```v
mut gate := laravel.new_gate()
gate.define('update-task', fn (app &laravel.Application, user string) bool {
    return user != ''
})
gate.authorize(app, 'update-task', ctx.user) or {
    return ctx.text('Forbidden')
}
```

## 5. Test It

```v
tok := app.make[laravel.Auth]().issue_token('amina')
ctx := laravel.test_request(app, 'GET', '/api/tasks', '') or { panic(err) }
// add header coverage via middleware unit test with bearer prefix
```

Add password resets and email verification with `PasswordResets` / `EmailVerifier` — see [Authentication](../security/authentication.md).

Next: [Authentication](../security/authentication.md) · [Authorization](../security/authorization.md)
