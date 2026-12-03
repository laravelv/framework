module laravel

import veb

// Container: bind stores, make returns the shared heap reference, has
// reports bindings. Mutations through one handle are visible everywhere.
struct Counter {
mut:
	n int
}

fn test_container_shared_references() {
	mut app := new_application()
	assert !app.has[Counter]()
	app.bind[Counter](Counter{ n: 1 })
	assert app.has[Counter]()
	mut c := app.make[Counter]()
	c.n = 2
	assert app.make[Counter]().n == 2
	app.forget[Counter]()
	assert !app.has[Counter]()
}

fn probe_factory(mut app Application) Counter {
	_ = app
	return Counter{ n: 7 }
}

fn test_remember_memoizes_factory() {
	mut app := new_application()
	svc := app.remember(probe_factory)
	assert svc.n == 7
	assert app.make[Counter]().n == 7
	app.rebind[Counter](Counter{ n: 9 })
	assert app.make[Counter]().n == 9
}

// Router: exact routes, params, groups, fallback, named routes + url_for.
fn test_router_basics() {
	mut app := new_application()
	mut r := app.mut_router()
	r.get('/ping', fn (mut ctx Context) veb.Result { return ctx.text('pong') })
	r.get_named('/users/:id', fn (mut ctx Context) veb.Result { return ctx.text(ctx.param('id')) }, 'users.show')
	r.group('/admin', fn (mut g RouterGroup) {
		g.middleware('auth')
		g.get('/dash', fn (mut ctx Context) veb.Result { return ctx.text('dash') })
	})
	r.fallback(not_found_handler)

	ping := test_request(app, 'GET', '/ping', '') or { panic(err) }
	assert ping.res.body == 'pong'
	user := test_request(app, 'GET', '/users/42', '') or { panic(err) }
	assert user.res.body == '42'
	assert r.url_for('users.show', {
		'id': '42'
	}) == '/users/42'
	assert r.url_for('users.show', map[string]string{}) == '/users/:id'
	assert r.url_for('nope', map[string]string{}) == ''
	missing := test_request(app, 'GET', '/miss', '') or { panic(err) }
	assert missing.res.status_code == 404
	assert r.routes().len == 3
}

// Config: load, get with default.
fn test_config_store() {
	mut c := new_config()
	c.set('app.name', 'Framework')
	assert c.get('app.name', '') == 'Framework'
	assert c.get('missing.key', 'dflt') == 'dflt'
}

// Console: register commands and run them by name.
struct HelloCommand {}

fn (c HelloCommand) name() string {
	return 'hello'
}

fn (c HelloCommand) description() string {
	return 'Says hello.'
}

fn (c HelloCommand) handle(mut app Application, args []string) {
	_ = app
	_ = args
}

fn test_console_registry() {
	mut console := new_console()
	assert !console.has('hello')
	console.register(HelloCommand{})
	assert console.has('hello')
	assert console.names() == ['hello']
	mut a1 := new_application()
	console.run(mut a1, 'hello', []) or { panic(err) }
	mut a2 := new_application()
	mut failed := false
	console.run(mut a2, 'nope', []) or { failed = true }
	assert failed
}

// Options defaults: all route sets default to no-ops, health to /up.
// build_app wires a full app from Options (providers + route files + core).
fn test_options_defaults() {
	opts := Options{}
	assert opts.routes.health == '/up'
	assert opts.providers.len == 0
	assert opts.commands.len == 0
}

fn opts_web(mut r &Router, cfg &Config) {
	_ = cfg
	r.get_named('/w', fn (mut ctx Context) veb.Result { return ctx.text('w') }, 'w')
}

fn test_build_app() {
	mut provs := []ServiceProvider{}
	mut opts := Options{}
	opts.routes.web = opts_web
	opts.providers = provs
	app := build_app(opts)
	assert app.has[Config]()
	home := test_request(app, 'GET', '/w', '') or { panic(err) }
	assert home.res.body == 'w'
	health := test_request(app, 'GET', '/up', '') or { panic(err) }
	assert health.res.body == 'ok'
	assert app.mut_router().url_for('w', map[string]string{}) == '/w'
}

// Real services resolve through the container: cache, queue, validator.
struct PingJob {
pub:
	msg string
}

fn (j PingJob) handle(mut app Application) {
	mut c := app.make[Cache]()
	c.put('ping', j.msg, 60)
}

fn test_real_services() {
	mut app := new_application()
	app.bind[Cache](new_cache())
	app.bind[Queue](new_queue())
	app.bind[Validator](new_validator())
	mut q := app.make[Queue]()
	q.push(PingJob{ msg: 'pong' })
	q.work(mut app)
	assert (app.make[Cache]().get[string]('ping') or { '' }) == 'pong'
	out := app.make[Validator]().validate({
		't': 'x'
	}, {
		't': 'required'
	}) or {
		panic(err)
	}
	assert out['t'] == 'x'
}
