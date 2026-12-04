---
title: Broadcasting
description: Real-time events over WebSockets with channel authorization in Laravel V.
---

# Broadcasting

Broadcast private-channel authorization over HTTP, then push real-time
payloads over WebSockets. Public data needs no auth; private channels
verify a bearer token first.

## Channel Authorization

`routes/channels.v` answers `/broadcasting/auth` — guests get `403`
automatically:

```v
pub fn channels(mut r &laravel.Router, cfg &laravel.Config) {
    _ = cfg
    r.post('/broadcasting/auth', broadcast.auth)
}
```

```v
// handlers/broadcast/auth.v
pub fn auth(mut ctx laravel.Context) veb.Result {
    guard := ctx.auth()
    token := ctx.get_custom_header('Authorization') or { '' }
    guard.verify_token(token.all_after('Bearer ')) or {
        return ctx.text('Forbidden')
    }
    return ctx.json({ 'auth': 'ok' })
}
```

Feature tests cover both paths: denied without a token, `ok` with one.
See [Testing](testing.md).

## WebSockets

`WebSocketServer` wraps `net.websocket` with ping management:

```v
mut w := broadcast.new_websocket_server(8099, '/ws')
w.set_ping_interval(10)
w.on_message(fn (mut c websocket.Client, msg &websocket.Message) ! {})
w.listen()!
```

Never call `listen()` inside tests — assert configuration only.

> **Status:** channel auth plus in-process dispatch exist today. A
> Reverb-style managed WebSocket server is future work; the adapter
> surface above is stable.

Next: [Events](events.md) · [Authentication](../security/authentication.md) · [Testing](testing.md)
