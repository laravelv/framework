---
title: CSRF Protection
description: Session-backed CSRF tokens for Laravel V browser forms.
---

# CSRF Protection

Browser forms posting to `routes/web.v` should carry a per-session token
that the server verifies — the standard synchronizer-token pattern, built
on the existing `Session` store.

## The Pattern

Mint a token with the framework's random primitives, keep it in the
session, and compare on POST:

```v
import rand

// GET /tasks/create — mint and embed the token.
mut s := session_for(ctx) // your session lookup, e.g. by secure cookie
token := rand.uuid_v4()
s.put('csrf', token)
return ctx.text('<form method="POST" action="/tasks">
    <input type="hidden" name="_token" value="' + token + '">
</form>')
```

```v
// POST /tasks — verify before touching the database.
mut s := session_for(ctx)
want := s.get('csrf') or { '' }
got := ctx.req.data.all_after('_token=').all_before('&')
if want == '' || got != want {
    return ctx.text('CSRF mismatch')
}
s.forget('csrf') // single-use
// ... validate + save
```

## Scope

Apply CSRF to browser routes (`web.v`) only. Stateless API routes
(`api.v`) authenticate with bearer tokens instead — a secret in the
`Authorization` header is not auto-sent by browsers, so forged
cross-site requests cannot present it. See
[Authentication](../security/authentication.md).

> **Status:** the session store, middleware pipeline, and validation
> primitives this pattern needs all exist; a turnkey `csrf` middleware
> helper is on the roadmap. Wire the snippet above into `auth`-style
> middleware until it lands. See [Middleware](middleware.md).

Next: [Sessions](../digging-deeper/sessions.md) · [Middleware](middleware.md) · [Validation](validation.md)
