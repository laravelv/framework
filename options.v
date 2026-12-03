module laravel

import os
import veb

// RouteSet is a route file: it receives the router and the config, exactly
// like Laravel Go's `func Web(route *routing.Router, cfg *config.Config)`.
// No container reach-in: bootstrap builds both and passes them down.
//
// V adaptation: the router travels as `&Router` rather than by value. Router
// is `@[heap]` and grows its `routes` array as files register; a value copy
// would silently drop appends, so the heap pointer is the honest signature.
pub type RouteSet = fn (mut r &Router, cfg &Config)

// Routes wires the three route sets, mirroring Laravel Go's
// `laravel.Routes{Web, API, Channels, Health}`. Unset fields default to a
// no-op so `run` can call them unconditionally on every V version we support.
pub struct Routes {
pub mut:
	web      RouteSet = default_routes
	api      RouteSet = default_routes
	channels RouteSet = default_routes
	health   string   = '/up'
}

fn default_routes(mut r &Router, cfg &Config) {
	_ = r
	_ = cfg
}

// Options is the explicit application configuration, mirroring Laravel Go's
// `bootstrap.Options()`. There are no globals: providers, routes, and
// commands are listed here and wired by `run` / `build_app`.
pub struct Options {
pub mut:
	routes    Routes
	providers []ServiceProvider
	commands  []ConsoleCommand
}

// default_config builds the base configuration. Providers may bind their own
// `Config` first — `build_app` keeps an existing binding and only installs
// these defaults otherwise.
pub fn default_config() Config {
	mut c := new_config()
	c.load({
		'app.name': 'Laravel V'
		'app.env':  'local'
	})
	return c
}

// register_core registers the health route and snapshots the router into the
// container. Both `run` and console boot call it so HTTP and CLI agree.
pub fn register_core(mut app Application, health string) {
	mut router := app.mut_router()
	router.get(health, health_check)
	app.bind[Router](*app.mut_router())
}

// build_app is the shared composition root: providers, boot, config,
// route files, core routes. `run` and the console boot path both use it,
// so the two can never drift apart.
pub fn build_app(opts Options) &Application {
	mut app := new_application()
	for p in opts.providers {
		app.register_provider(p)
	}
	app.boot()
	if !app.has[Config]() {
		app.bind[Config](default_config())
	}
	mut cfg := app.make[Config]()
	mut r := app.mut_router()
	opts.routes.web(mut r, cfg)
	opts.routes.api(mut r, cfg)
	opts.routes.channels(mut r, cfg)
	register_core(mut app, opts.routes.health)
	return app
}

// run boots the application from `opts` and then either serves HTTP or runs
// the console command named by the first CLI argument:
//
// ```sh
// v run .               # serve on $PORT or 8080
// v run . serve 9000    # serve on 9000
// v run . migrate       # run the migrate command
// ```
pub fn run(opts Options) {
	mut app := build_app(opts)
	mut console := new_console()
	for cmd in opts.commands {
		console.register(cmd)
	}
	args := if os.args.len > 1 { os.args[1..].clone() } else { []string{} }
	if args.len == 0 {
		serve_application(app, default_port())
		return
	}
	if args[0] == 'serve' {
		port := if args.len > 1 { args[1].int() } else { default_port() }
		serve_application(app, port)
		return
	}
	if console.has(args[0]) {
		rest := if args.len > 1 { args[1..].clone() } else { []string{} }
		console.run(mut app, args[0], rest) or { println(err.msg()) }
		return
	}
	println('unknown command `${args[0]}` (commands: serve ${console.names().join(' ')})')
}

pub fn health_check(mut ctx Context) veb.Result {
	return ctx.text('ok')
}

// not_found_handler is the declarative fallback for route files:
// `r.fallback(laravel.not_found_handler)` — no closure, no `veb` import.
pub fn not_found_handler(mut ctx Context) veb.Result {
	return ctx.not_found()
}

fn serve_application(app &Application, port int) {
	mut veb_app := new_app(app)
	veb.run_at[App, Context](mut veb_app, port: port) or { panic(err) }
}

fn default_port() int {
	p := os.getenv('PORT')
	if p != '' {
		return p.int()
	}
	return 8080
}
