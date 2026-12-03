module laravel

// Facades resolve services from an application without globals.
// They return shared references, mirroring `make`.
//
// Per-type facades for extracted packages live with those packages:
// `orm.app_orm`, `cache.app_cache`, `validation.app_validator`,
// `auth.app_auth`, `queue.app_queue`.
pub fn app_router(app &Application) &Router {
	return unsafe { &app.router }
}

pub fn app_events(app &Application) &Events {
	return app.make[Events]()
}
