---
title: Validation
description: Laravel V guide to Validation.
---

# Validation

Validate `map[string]string` input against pipe-separated rules. Invalid input returns an error; valid input is returned unchanged.

## Basic Usage

```v
validator := ctx.validator()
// or, outside a request: validator := laravel.new_validator()

data := validator.validate({
    'title': ctx.req.data
    'email': email
}, {
    'title': 'required|max:255'
    'email': 'required|email'
}) or {
    return ctx.text(err.msg())
}
```

## Available Rules

| Rule | Example | Meaning |
| ---- | ------- | ------- |
| `required` | `required` | Field must be present and non-empty |
| `min:n` | `min:3` | String length ≥ n |
| `max:n` | `max:255` | String length ≤ n |
| `email` | `email` | Contains `@` and `.` |
| `numeric` | `numeric` | Digits with optional `+` / `-` / `.` |
| `in:a,b,c` | `in:admin,user` | Value must equal one option |

Combine with pipes: `'required|min:3|max:50'`. Rules with arguments use a colon: `max:255`.

## Error Messages

Failures look like `validation: title is required`, `validation: email must be a valid email`, `validation: title exceeds max length`. Forward `err.msg()` to the client or map it to your error shape:

```v
data := validator.validate(input, rules) or {
    return ctx.json({ 'error': err.msg() })
}
```

> [!TIP]
> Guard oversized payloads before validating (`if ctx.req.data.len > 255`), as the example controller does. Validation checks content, not transport limits.

Next: [Controllers](controllers.md) · [Requests & Responses](../the-basics/requests.md)
