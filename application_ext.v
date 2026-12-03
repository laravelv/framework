module laravel

// remember resolves a service or creates it once via factory and binds it.
// This is container caching for expensive singletons: the factory runs at
// most once per application lifetime. Returns the shared instance.
pub fn (mut app Application) remember[T](factory fn (mut Application) T) &T {
	if app.has[T]() {
		return app.make[T]()
	}
	svc := factory(mut app)
	app.bind[T](svc)
	return app.make[T]()
}

// forget removes a binding so the next remember/make rebuilds it.
// Useful in tests to reset state between cases.
pub fn (mut app Application) forget[T]() {
	key := service_key[T]()
	app.services.delete(key)
}

// rebind replaces an existing binding (facade mocking primitive).
pub fn (mut app Application) rebind[T](service T) {
	app.bind[T](service)
}
