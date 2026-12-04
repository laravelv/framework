---
title: Encryption
description: Secrets, env handling, and key practices for Laravel V applications.
---

# Encryption

Keep secrets in the environment, never in the repo. Laravel V reads
configuration from the typed `Config` store; populate it from the
environment at boot.

## Env-driven Config

```v
import os

mut cfg := laravel.new_config()
cfg.load({
    'app.env': os.getenv('APP_ENV'),
    'db.path': os.getenv_opt('DB_PATH') or { 'storage/app.sqlite' },
})
app.bind[laravel.Config](cfg)
```

Never commit secrets: `.env`-style files stay out of source control, and
production values arrive as real environment variables.

## Passwords vs Secrets

- **Passwords**: one-way bcrypt hashes — see [Hashing](hashing.md).
- **Tokens**: signed payloads (`issue_token` / `verify_token`) — see
  [Authentication](authentication.md).
- **Cookie/session data**: encrypt at rest when it leaves the process
  (database, cache backends); keep the key in the environment and rotate
  by re-issuing sessions.

## Key Rotation

To rotate a signing secret: deploy the new secret alongside the old one,
accept both during verification for one release, then drop the old.
Tokens are short-lived by design, so the overlap window stays small.

Next: [Hashing](hashing.md) · [Authentication](authentication.md) · [Configuration](../getting-started/configuration.md)
