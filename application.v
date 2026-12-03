module laravel

// Application holds the service container and provider list.
@[heap]
pub struct Application {
mut:
	services  map[string]voidptr
	providers []ServiceProvider
	router    Router
}

// ServiceProvider mirrors Laravel's provider lifecycle.
pub interface ServiceProvider {
	register(mut app Application)
	boot(mut app Application)
}

// new_application creates an empty application.
pub fn new_application() &Application {
	mut app := &Application{
		services: map[string]voidptr{}
	}
	app.router = new_router(app)
	return app
}

// service_key derives a stable container key from a type.
fn service_key[T]() string {
	x := T{}
	return typeof(x).name
}

// bind stores an already constructed service instance.
pub fn (mut app Application) bind[T](service T) {
	key := service_key[T]()
	mut heap := &T{}
	unsafe { *heap = service }
	app.services[key] = voidptr(heap)
}

// make resolves a service from the container and returns a reference to the
// shared heap instance, so mutations are visible to every caller.
// It panics when the service was never bound.
pub fn (app &Application) make[T]() &T {
	key := service_key[T]()
	ptr := app.services[key] or { panic('service not bound: ${key}') }
	return unsafe { &T(ptr) }
}

// register_provider registers a provider and calls Register.
pub fn (mut app Application) register_provider(p ServiceProvider) {
	p.register(mut app)
	app.providers << p
}

// boot calls Boot on all registered providers in order.
pub fn (mut app Application) boot() {
	for p in app.providers {
		p.boot(mut app)
	}
}

// has reports whether a service is bound.
pub fn (app &Application) has[T]() bool {
	key := service_key[T]()
	return key in app.services
}

pub fn (app &Application) mut_router() &Router {
	return unsafe { &app.router }
}
