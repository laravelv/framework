module laravel

import os
import veb

// Routes wires the three route sets, mirroring Laravel Go's
// `laravel.Routes{Web, API, Channels, Health}`. Each field is a plain
// function receiving the application; unset fields default to a no-op so
// `Run` can call them unconditionally on every V version we support.
pub struct Routes {
pub mut:
	web      fn (app &Application) = default_routes
	api      fn (app &Application) = default_routes
	channels fn (app &Application) = default_routes
	health   string                = '/up'
}

fn default_routes(_app &Application) {}

// Options is the explicit application configuration, mirroring Laravel Go's
// `bootstrap.Options()`. There are no globals: providers, routes, and
// commands are listed here and wired by `Run`.
pub struct Options {
pub mut:
	routes    Routes
	providers []ServiceProvider
	commands  []ConsoleCommand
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
	mut app := new_application()
	for p in opts.providers {
		app.register_provider(p)
	}
	app.boot()
	opts.routes.web(app)
	opts.routes.api(app)
	opts.routes.channels(app)
	health_path := opts.routes.health
	mut router := app.mut_router()
	router.get(health_path, health_check)
	app.bind[Router](*app.mut_router())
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
