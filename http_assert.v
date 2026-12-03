module laravel

import os

// assert_status fails the test when the response status differs.
pub fn assert_status(ctx &Context, expected int) {
	assert ctx.res.status_code == expected, 'expected status ${expected}, got ${ctx.res.status_code}: ${ctx.res.body}'
}

// assert_see fails when body does not contain substr.
pub fn assert_see(ctx &Context, substr string) {
	assert ctx.res.body.contains(substr), 'expected body to contain `${substr}`, got `${ctx.res.body}`'
}

// assert_json_field decodes a flat JSON object and compares one field.
pub fn assert_json_field(body string, field string, expected string) {
	needle := '"${field}":"${expected}"'
	needle_spaced := '"${field}": "${expected}"'
	assert body.contains(needle) || body.contains(needle_spaced), 'expected json field ${field}=${expected} in `${body}`'
}

// mock_service replaces a container binding for the test (facade mocking).
// Resolve the mock afterwards with `app.make[T]()`.
pub fn mock_service[T](mut app Application, service T) {
	app.bind[T](service)
}

// Snapshot stores golden response bodies under `dir/<name>.snap`.
pub struct Snapshot {
pub:
	dir string
}

// new_snapshot creates a snapshot helper.
pub fn new_snapshot(dir string) Snapshot {
	return Snapshot{ dir: dir }
}

// assert_match compares body with the stored snapshot, creating it on
// first run. Delete the `.snap` file to re-baseline.
pub fn (s Snapshot) assert_match(name string, body string) ! {
	path := '${s.dir}/${name}.snap'
	existing := os.read_file(path) or { '' }
	if existing == '' {
		os.mkdir_all(s.dir) or { return err }
		os.write_file(path, body)!
		return
	}
	assert existing == body, 'snapshot `${name}` mismatch:\nexpected: `${existing}`\ngot: `${body}`'
}

// with_fresh_app boots a new application for test isolation.
pub fn with_fresh_app(boot fn () &Application) &Application {
	return boot()
}
