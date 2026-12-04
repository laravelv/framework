---
title: Factories
description: Pure test-data constructors for Laravel V models.
---

# Factories

Factories build model structs for tests and seeders without touching the
database — fast, deterministic, no cleanup.

## Defining Factories

```v
// database/factories/factories.v
module factories

import app.models

// new_task builds a Task for tests and seeders. Pass explicit fields to
// override the defaults.
pub fn new_task(title string) models.Task {
    return models.Task{ title: title }
}
```

## Using Factories

```v
task := factories.new_task('Write docs')
task.validate() or { panic(err) }  // domain invariants still apply
```

Combine with a real ORM when the test needs persistence:

```v
mut orm := app.make[laravel.ORM]()
orm.save[models.Task](factories.new_task('Seeded'))!
assert orm.all[models.Task]().len == 1
```

Prefer factories over fixtures: a constructor call reads better than a
ten-row SQL file and stays in sync with the struct by construction.

Next: [Seeders](seeders.md) · [Testing](testing.md) · [Models](orm.md)
