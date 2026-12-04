# Agent Guide — laravelv/framework

Framework (full `laravel` module). Rules from the skeleton AGENTS.md apply.

## What belongs here

Everything reusable: container, router, HTTP kernel, `Options`/`run`,
config, events, testing utilities, views, PLUS all feature modules (ORM,
validation, cache, session, auth, queue, workflows, mail, notifications,
filesystem, broadcasting, inertia, scheduler). Application code
(`main.v`, `bootstrap/`, `routes/`, `models/`, `providers/`, `commands/`, ...)
lives in `laravelv/laravel` and nowhere else.

## Constraints

- The skeleton consumes this repo as `.vmodules/laravel` — keep `module
  laravel` on every file and never rename the module.
- Root `_test.v` files use `module laravel` (they compile with the package
  under `v test .`).
- Stock V 0.5.2 pinned: no map copies, `x.json2` with explicit options, no
  uppercase fn names, generic `sql` instantiated once per model type,
  **no cross-module fn values in struct fields or fn arguments** (runtime
  crash) — route files use direct calls; see `options.v` note.
- Verify with `v vet .` and `v test .` locally plus the stock loop before push.

## Bundled Docs

`docs/` carries the version-matched Markdown guides (same source as the
[docs site](https://laravelv.github.io/docs)). Agents: read these files on
disk instead of guessing APIs — they describe exactly this tag's behavior
(see `docs/getting-started/lifecycle.md` for the request path).
Keep the bundle byte-identical to `laravelv/docs/docs/` (names and content);
refresh it from the site before tagging a release, and never edit the two
copies independently.
