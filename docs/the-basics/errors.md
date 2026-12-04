---
title: Errors
description: Explicit error handling in Laravel V with option types and result propagation.
---

# Errors

V has no exceptions: fallible operations return `?T` (option) or `!T`
(result), and the compiler forces you to handle both. Laravel V leans into
this — every fallible framework API is explicit.

## The `or` Block

```v
task := ctx.orm().find[models.Task](id) or {
    return ctx.not_found()
}
```

Return early with the narrowest response: `not_found` for missing records,
`text(err.msg())` for bad input, `server_error(err.msg())` for failures
the client cannot fix.

## Creating Errors

```v
if title == '' {
    return error('validation: title is required')
}
```

Prefix validation failures with `validation: <field> <reason>` — handlers
and tests rely on the stable format. See `Validatable`:

```v
pub fn (t Task) validate() ! {
    if t.title == '' {
        return error('validation: title is required')
    }
}
```

## Panics Are for Programmers

`panic` means "this can never happen if wired correctly" — unbound
services, unreadable code paths. Never `panic` on user input or request
data; return a response instead.

## Debugging

Run with `v run .` (debug build, full checks). For production-shaped
behavior, build with `v -prod -o vapp .` — the same binary the bench CI
measures. Panics print a stack trace with file and line.

Next: [Logging](logging.md) · [Validation](validation.md) · [Testing](../digging-deeper/testing.md)
