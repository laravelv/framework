---
title: Sessions
description: Laravel V guide to Sessions.
---

# Sessions

A simple in-memory key/value session store, typically paired with [Authentication](../security/authentication.md) login state.

## Basic Usage

```v
mut session := laravel.new_session()
session.put('user', 'amina')
session.put('auth', 'true')

user := session.get('user') or { 'guest' }
if session.has('auth') {
    // ...
}
all := session.all() // map[string]string clone
session.forget('auth')
session.flush()      // clear everything
```

## API

| Method | Description |
| ------ | ----------- |
| `put(key, value string)` | Store a value |
| `get(key) ?string` | `none` when missing |
| `has(key) bool` | Existence check |
| `all() map[string]string` | Clone of all values |
| `forget(key)` | Remove one key |
| `flush()` | Remove all keys |

## With Auth

`Auth` encodes login as two session keys (`user` + `auth == 'true'`):

```v
auth := laravel.new_auth()
auth.login(mut session, 'amina')
user := auth.user(session) or { 'guest' }
auth.logout(mut session)
```

See [Authentication](../security/authentication.md) for token-based (stateless) auth.

Next: [Authentication](../security/authentication.md) · [Cache](cache.md)
