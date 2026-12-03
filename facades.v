module laravel

// Facades resolve services from an application without globals.
// They return shared references, mirroring `make`.
pub fn app_router(app &Application) &Router {
	return unsafe { &app.router }
}

pub fn app_orm(app &Application) &ORM {
	return app.make[ORM]()
}

pub fn app_cache(app &Application) &Cache {
	return app.make[Cache]()
}

pub fn app_validator(app &Application) &Validator {
	return app.make[Validator]()
}

pub fn app_events(app &Application) &Events {
	return app.make[Events]()
}

pub fn app_queue(app &Application) &Queue {
	return app.make[Queue]()
}

pub fn app_auth(app &Application) &Auth {
	return app.make[Auth]()
}
