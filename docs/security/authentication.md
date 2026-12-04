---
title: Authentication
description: Laravel V guide to Authentication.
---

# Authentication

Laravel V keeps auth explicit: signed tokens for stateless APIs, bcrypt for passwords, and sessions for stateful login. No globals, no hidden guards.

## Tokens

`Auth.issue_token()` creates a `payload.signature` token where the payload is base64(username) and the signature is `sha256('laravel-v' + user)`.

```v
auth := laravel.new_auth()
// or: auth := app.make[laravel.Auth]()

token := auth.issue_token('amina')

user := auth.verify_token(token) or {
    // invalid format, empty user, or bad signature
    return ctx.text('Unauthorized')
}
// user == 'amina'

auth.check_token(token)      // bool shortcut
auth.user_from_token(token)  // ?string alias for verify_token
```

Empty usernames are rejected during verification.

### Refresh Tokens

```v
refresh_token := auth.issue_refresh_token('amina') // 'refresh.' + token
user := auth.verify_refresh_token(refresh_token) or { '' }
fresh := auth.refresh(refresh_token) or { '' }     // new access token
```

`verify_refresh_token()` requires the `refresh.` prefix; `refresh()` verifies then re-issues.

### Middleware Pattern

The default `auth` middleware accepts a raw token or `Bearer <token>`:

```v
mut token := ctx.get_custom_header('Authorization') or { '' }
if token.starts_with('Bearer ') {
    token = token.all_after('Bearer ')
}
user := auth.verify_token(token) or {
    return false, ctx.text('Unauthorized')
}
ctx.user = user
```

Then handlers read `ctx.user`.

## Password Hashing

Bcrypt via `hash_password` / `check_password`:

```v
hash := auth.hash_password('secret') or { panic(err) }
ok := auth.check_password('secret', hash) // true
```

## Session Login

For stateful flows, `Auth` wraps a [Session](../digging-deeper/sessions.md):

```v
mut session := laravel.new_session()
auth.login(mut session, 'amina')  // sets user + auth=true
user := auth.user(session) or { 'guest' } // none unless auth == 'true'
auth.logout(mut session)          // clears both keys
```

## Choosing a Strategy

| Need | Use |
| ---- | --- |
| Mobile / SPA API | Access + refresh tokens |
| Server-rendered app | Session login |
| Passwords | Always `hash_password` / `check_password`, never plaintext |

Next: [Authorization](authorization.md) · [Sessions](../digging-deeper/sessions.md) · [Middleware](../the-basics/middleware.md)
