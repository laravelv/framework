module laravel

fn escape_json(s string) string {
	return s.replace('\\', '\\\\').replace('"', '\\"')
}

// openapi_json generates a minimal OpenAPI document from routes.
pub fn openapi_json(title string, routes []Route) string {
	mut paths := map[string]string{}
	for route in routes {
		method := escape_json(route.method.to_lower())
		entry := '"' + method + '":{"summary":"' + escape_json(route.path) + '"}'
		if existing := paths[route.path] {
			paths[route.path] = existing + ',' + entry
		} else {
			paths[route.path] = entry
		}
	}
	mut path_keys := []string{}
	for path, _ in paths {
		path_keys << path
	}
	path_keys.sort()
	mut out := '{"openapi":"3.0.0","info":{"title":"' + escape_json(title) + '","version":"0.1.0"},"paths":{'
	mut first := true
	for path in path_keys {
		if !first {
			out += ','
		}
		first = false
		out += '"' + escape_json(path) + '":{' + paths[path] + '}'
	}
	out += '}}'
	return out
}
