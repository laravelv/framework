---
title: Hashing
description: Bcrypt password hashing and verification in Laravel V.
---

# Hashing

Passwords are hashed with bcrypt and verified in constant time. Hash on
registration, compare on login — plaintext never touches storage.

## Hash and Verify

```v
auth := laravel.new_auth()
hash := auth.hash_password('secret') or { panic(err) }
assert auth.check_password('secret', hash)
assert !auth.check_password('wrong', hash)
```

## In a Handler

```v
pub fn users_store(mut ctx laravel.Context) veb.Result {
    data := ctx.validator().validate({
        'password': ctx.req.data
    }, {
        'password': 'required|min:8'
    }) or {
        return ctx.text(err.msg())
    }
    hash := ctx.auth().hash_password(data['password'] or { '' }) or {
        return ctx.server_error(err.msg())
    }
    // ... save the user with `hash`, never the password
    return ctx.text('created')
}
```

Cost factor 10 balances login latency against brute-force resistance on
typical hardware; raise it only after measuring.

Next: [Authentication](authentication.md) · [Validation](../the-basics/validation.md)
