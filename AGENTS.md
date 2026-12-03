# Agent Guide — laravel-v/framework

Framework core. Rules from the skeleton AGENTS.md apply; specifics here.

## What belongs here

Container, providers, router, HTTP kernel (`Context`, `App`), `Options`/`run`,
config, typed + named events, testing utilities, view/vite/assets/openapi
helpers, per-core facades. Nothing else.

## What does NOT belong here

Feature packages: ORM, validation, cache, session, auth, queue, workflows,
mail, notifications, filesystem, broadcasting, inertia, scheduler. Those are
separate repos under `laravel-v/` importing this module as `laravel`.

## Constraints

- No imports except V stdlib. If a change needs a feature-package type, the
  change belongs in that package (possibly with a hook in `contracts.v`).
- Keep `module laravel` on every file; root-level `_test.v` files use
  `module laravel` too (they compile with the package under `v test .`).
- Verify with `v vet .` and `v test .` locally plus the stock 0.5.2 loop
  before pushing.
