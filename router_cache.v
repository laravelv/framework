module laravel

import os

// to_table returns sorted `METHOD path -> middleware` rows for listings,
// OpenAPI generation, and cache snapshots.
pub fn (r &Router) to_table() []string {
	mut rows := []string{}
	for route in r.routes {
		mw := if route.middleware.len > 0 { ' [' + route.middleware.join(',') + ']' } else { '' }
		rows << '${route.method} ${route.path}${mw}'
	}
	rows.sort()
	return rows
}

// save_cache persists the route table shape (method, path, middleware).
// Handlers are function values and cannot be serialized; rehydrate them
// at boot with `rehydrate` (see below). Returns the row count.
pub fn (r &Router) save_cache(path string) !int {
	mut lines := []string{}
	for route in r.routes {
		lines << '${route.method}\t${route.path}\t${route.middleware.join(',')}'
	}
	lines.sort()
	os.write_file(path, lines.join('\n'))!
	return lines.len
}

// load_cache restores method/path/middleware rows with placeholder handlers.
// Call `rehydrate` afterwards to attach real handlers, or re-register routes
// normally when no cache file exists.
pub fn (mut r Router) load_cache(path string) !int {
	content := os.read_file(path)!
	mut n := 0
	r.routes = []Route{}
	r.exact = map[string]map[string]int{}
	for line in content.split('\n') {
		if line.trim_space() == '' {
			continue
		}
		parts := line.split('\t')
		if parts.len < 2 {
			continue
		}
		method := parts[0]
		full_path := parts[1]
		mut mw := []string{}
		if parts.len > 2 && parts[2] != '' {
			mw = parts[2].split(',')
		}
		r.routes << Route{ method: method, path: full_path, middleware: mw }
		if method !in r.exact {
			r.exact[method] = map[string]int{}
		}
		r.exact[method][full_path] = r.routes.len - 1
		n++
	}
	return n
}

// rehydrate attaches handlers to cached rows by `METHOD path` key.
// Returns the number of routes that received a handler.
pub fn (mut r Router) rehydrate(handlers map[string]HandlerFn) int {
	mut n := 0
	for i, route in r.routes {
		key := '${route.method} ${route.path}'
		if h := handlers[key] {
			r.routes[i].handler = h
			n++
		}
	}
	// Rebuild exact map so dispatch sees the same rows.
	r.exact = map[string]map[string]int{}
	for idx, route in r.routes {
		if route.method !in r.exact {
			r.exact[route.method] = map[string]int{}
		}
		r.exact[route.method][route.path] = idx
	}
	return n
}

// route_cache_key builds the rehydrate lookup key.
pub fn route_cache_key(method string, path string) string {
	return '${method.to_upper()} ${path}'
}
