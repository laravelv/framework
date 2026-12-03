module laravel

import os

// Config is a string-keyed configuration store with namespaced keys.
// It backs `config:cache` and gives modules a single place to read settings
// without globals: bind one Config in your provider and resolve via make.
pub struct Config {
mut:
	values map[string]string
}

// new_config creates an empty Config store.
pub fn new_config() Config {
	return Config{
		values: map[string]string{}
	}
}

// set stores a value under a dotted key (e.g. `cache.default`).
pub fn (mut c Config) set(key string, value string) {
	c.values[key] = value
}

// get returns the value for key or `default_` when missing.
pub fn (c Config) get(key string, default_ string) string {
	return c.values[key] or { default_ }
}

// has reports whether key is present.
pub fn (c Config) has(key string) bool {
	return key in c.values
}

// all returns a clone of every entry.
pub fn (c Config) all() map[string]string {
	return c.values.clone()
}

// load merges entries, overwriting existing keys.
pub fn (mut c Config) load(entries map[string]string) {
	for k, v in entries {
		c.values[k] = v
	}
}

// save_cache persists the config to a flat `key=value` file.
pub fn (c Config) save_cache(path string) ! {
	mut lines := []string{}
	for k, v in c.values {
		lines << '${k}=${v}'
	}
	lines.sort()
	os.write_file(path, lines.join('\n'))!
}

// load_cache reads a file written by save_cache.
pub fn (mut c Config) load_cache(path string) ! {
	content := os.read_file(path)!
	for line in content.split('\n') {
		if line.trim_space() == '' || !line.contains('=') {
			continue
		}
		c.values[line.all_before('=').trim_space()] = line.all_after('=')
	}
}
