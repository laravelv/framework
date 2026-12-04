---
title: Vite
description: Asset builds, dev server, and manifest helpers for Laravel V frontends.
---

# Vite

Vite builds `resources/js` into fingerprinted assets in `public/build`,
with a `manifest.json` the helpers read at runtime.

## Layout

```text
resources/js/app.js      # Vite entry
resources/js/pages/      # Inertia pages
public/build/manifest.json
public/hot               # Vite dev-server URL (dev only)
```

## Helpers

```v
laravel.asset('css/app.css')
// → /assets/css/app.css

laravel.mix('js/app.js') // mix-style fingerprinted URL
```

Reference helpers from views and Inertia layouts instead of hard-coding
`/build/*` paths — fingerprints change on every build.

## Workflow

```sh
npm run dev    # Vite dev server with hot reload
npm run build  # production bundle into public/build
```

During development, edits appear through hot reload; the page refreshes
when a view in `resources/views/` changes.

Next: [Inertia](inertia.md) · [Templates](templates.md)
