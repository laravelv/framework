---
title: Templates
description: Server-rendered views, asset helpers, and layouts in Laravel V.
---

# Templates

Views are `{{ key }}` templates rendered server-side — the fastest path
to HTML, and the fallback every Inertia page degrades to.

## Rendering

```v
os.mkdir_all('resources/views') or {}
os.write_file('resources/views/hello.html', 'Hello {{ name }}') or {}

v := laravel.new_view()
html := v.render('hello.html', { 'name': 'V' }) // 'Hello V'
```

Views are plain files: no build step, no compile cache to invalidate.
Feature tests render through real routes and assert on the HTML.

## Layouts

Compose pages from partials with the same helper:

```html
<!-- resources/views/layout.html -->
<html><body>{{ content }}</body></html>
```

```v
body := v.render('posts.html', { 'count': '3' })
html := v.render('layout.html', { 'content': body })
```

## Assets

Reference built assets through helpers, never hard-coded paths:

```v
laravel.asset('css/app.css') // → /assets/css/app.css
```

See [Vite](vite.md) for the build pipeline (`resources/js` →
`public/build/manifest.json`) and [Inertia](inertia.md) for client-rendered
pages that share the same props shape.

Next: [Views](../the-basics/views.md) · [Vite](vite.md) · [Inertia](inertia.md)
