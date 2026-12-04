module laravel

// resource registers the conventional CRUD routes for `path`, mirroring
// Laravel's `Route::resource`. Handlers are plain `HandlerFn` values —
// typically bound controller methods such as `c.index` — so the mapping
// stays explicit and type-checked on every supported V version:
//
// ```v
// import handlers.task
//
// r.resource('/tasks', task.index, task.show, task.store, task.update, task.destroy)
// ```
//
// This registers:
//
// | Method      | Path         | Handler |
// | ----------- | ------------ | ------- |
// | GET         | /tasks       | index   |
// | POST        | /tasks       | store   |
// | GET         | /tasks/:id   | show    |
// | PUT / PATCH | /tasks/:id   | update  |
// | DELETE      | /tasks/:id   | destroy |
pub fn (mut r Router) resource(path string, index HandlerFn, show HandlerFn, store HandlerFn, update HandlerFn, destroy HandlerFn) {
	base := normalize_path(path)
	r.get(base, index)
	r.post(base, store)
	r.get(base + '/:id', show)
	r.put(base + '/:id', update)
	r.patch(base + '/:id', update)
	r.delete(base + '/:id', destroy)
}

// fallback registers a handler for requests that match no route, mirroring
// Laravel's `Route::fallback`. Without it, unmatched requests get a 404.
pub fn (mut r Router) fallback(handler HandlerFn) {
	r.fallback_handler = handler
	r.has_fallback = true
}
