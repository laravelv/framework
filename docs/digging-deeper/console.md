---
title: Console
description: Laravel V guide to Console.
---

# Artisan CLI & MCP

`main.v` is both the HTTP entry point and an artisan-style CLI. The same actions are exposed as MCP tools for AI agents (`v run . mcp`).

## CLI Commands

| Command | Description |
| ------- | ----------- |
| `v run .` | Serve on `:8080` |
| `v run . migrate` | Create tables (`bootstrap.migrate()`) |
| `v run . seed` | Insert sample data (`bootstrap.seed()`) |
| `v run . make:controller Name` | Scaffold `app/controllers/name_controller.v` |
| `v run . make:model Name` | Scaffold `app/models/name.v` |
| `v run . queue:work` | Run all pending jobs, then print `queue processed` |
| `v run . serve [port]` | Serve (default `:8080`) |
| `v run . route:list` | Print sorted `METHOD path [middleware]` rows |
| `v run . route:cache` | Write `storage/routes.cache` table snapshot |
| `v run . route:clear` | Remove `storage/routes.cache` |
| `v run . config:cache` | Write `storage/config.cache` defaults |
| `v run . config:clear` | Remove `storage/config.cache` |
| `v run . make:seeder Name` | Scaffold `database/seeders/name_seeder.v` |
| `v run . new my-app` | Scaffold a new project directory |
| `v run . mcp` | Start the MCP server on stdio |

```sh
v run . make:controller Task
v run . make:model Task
v run . migrate && v run . seed
```

## MCP Tools

For agents, `v run . mcp` serves these tools over stdio:

| Tool | Description |
| ---- | ----------- |
| `migrate` / `seed` | Same as CLI |
| `make_controller` / `make_model` | Args: `{"name": "Task"}` |
| `queue_work` | Process jobs |
| `route_list` | `METHOD path` per line |
| `app_info` | Version string |
| `model_list` / `controller_list` / `view_list` / `workflow_list` | Directory listings |
| `queue_status` | `jobs: N` |

## Adding Commands

Implement `laravel.ConsoleCommand` in `commands/` and list it in `all()`
— commands are registered explicitly, never discovered:

```v
pub struct CacheClearCommand {}

pub fn (c CacheClearCommand) name() string {
    return 'cache:clear'
}

pub fn (c CacheClearCommand) description() string {
    return 'Flush the cache.'
}

pub fn (c CacheClearCommand) handle(mut app laravel.Application, args []string) {
    _ = args
    mut cache := app.make[laravel.Cache]()
    cache.flush()
    println('cache cleared')
}
```

`handle` receives the application explicitly (a composition root like
providers and `boot()`), so container use here is declaration, not magic.

Next: [Testing](testing.md) · [Request Lifecycle](../getting-started/lifecycle.md)
