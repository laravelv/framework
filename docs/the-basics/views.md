---
title: Views
description: Laravel V guide to Views.
---

# Views

Render `{{ key }}` templates from `resources/views/` with string replacement. No engine to learn.

## Rendering

```v
view := laravel.new_view()
html := view.render('welcome.html', {
    'name': 'Amina'
})
```

`resources/views/welcome.html`:

```html
<h1>Hello, {{ name }}!</h1>
```

All of these placeholders resolve identically: `{{ name }}`, `{{name}}`, `{{ name}}`, `{{name }}`.

> [!WARNING]
> View names must be bare filenames (`welcome.html`). Names containing `..`, `/`, or `\` render as empty strings to prevent path traversal.

Missing files also render as `''` — check output in tests rather than relying on errors.

## Asset Helpers

For cache-busted URLs, use the asset helpers (see [Frontend](../frontend/templates.md)):

```v
laravel.asset('css/app.css')          // → /assets/css/app.css
laravel.mix('public/mix-manifest.json', '/css/app.css')
laravel.vite_asset('resources/js/app.js')
laravel.vite_scripts('resources/js/app.js')
```

Next: [Frontend](../frontend/templates.md) · [Controllers](controllers.md)
