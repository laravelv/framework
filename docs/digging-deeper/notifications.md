---
title: Notifications
description: Laravel V guide to Notifications.
---

# Notifications

Fan one event out to mail, database, and broadcast channels with a single call.

## Sending Notifications

```v
mut mail := laravel.new_mailer_service(laravel.new_log_mailer('storage/mail.log'))
mut db := laravel.new_database_channel()
mut bus := laravel.new_string_bus()
mut notifier := laravel.new_notifier(mut mail, mut db, mut bus)

mut n := laravel.new_notification(['mail', 'database', 'broadcast'])
n.mail = laravel.new_mailable('', 'Ship it', 'Your order shipped.')
n.db_kind = 'order.shipped'
n.db_data = 'order:42'
n.bus_name = 'orders'
notifier.send(mut app, 'amina', n)!
```

An empty `mail.to` defaults to the recipient `user`. Unknown channels return `notifications: unknown channel`.

## Database Channel

```v
db.for_user('amina')       // []DbNotification{user, kind, data, read}
db.unread_count('amina')  // 1
db.mark_read('amina')     // mark all read
```

## Broadcast Channel

Broadcast dispatches `(bus_name, db_data)` on the [StringBus](events.md), so websocket or log subscribers react without extra code.

Next: [Mail](mail.md) · [Events](events.md) · [Templates](../frontend/templates.md)
