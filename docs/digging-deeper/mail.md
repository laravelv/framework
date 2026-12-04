---
title: Mail
description: Laravel V guide to Mail.
---

# Mail

Send mailables through swappable drivers. The log driver is the default for local development; SMTP carries production.

## Sending Mail

```v
mut mailer := laravel.new_mailer_service(laravel.new_log_mailer('storage/mail.log'))
app.bind[laravel.MailerService](mailer)

mut mailer := app.make[laravel.MailerService]()
mut welcome := laravel.new_mailable('amina@example.com', 'Welcome', '# Hi!\nThanks for joining.')
mailer.send(welcome.as_markdown())!
mailer.sent_count() // 1
```

## Drivers

| Driver | Constructor | Notes |
| ------ | ----------- | ----- |
| Log | `laravel.new_log_mailer(path)` | Appends `timestamp to subject markdown body` lines |
| SMTP | `laravel.new_smtp_mailer(config, fallback_path)` | Validates envelope, records via log fallback in this release |

```v
mut smtp := laravel.new_smtp_mailer(laravel.SmtpConfig{
    host: 'smtp.example.com'
    port: 587
    username: 'user'
    password: 'secret'
    from: 'noreply@example.com'
}, 'storage/mail.log')
```

> [!NOTE]
> The SMTP driver validates the envelope and delegates persistence to the log fallback so tests run offline. Wire `net.smtp` delivery with real credentials when deploying — the `MailerService` surface stays the same.

## Mailables

```v
pub struct Mailable {
pub mut:
    to       string
    subject  string
    body     string
    markdown bool
}
```

`new_mailable(to, subject, body)` builds plaintext; `.as_markdown()` flags Markdown rendering.

Next: [Notifications](notifications.md) · [Queues](queues.md)
