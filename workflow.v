module laravel

import x.json2
import os

// Workflow stores durable state in a JSON file.
pub struct Workflow {
pub:
	id string
mut:
	state map[string]string
	path  string
}

pub fn new_workflow(id string) Workflow {
	mut safe_id := id
	if safe_id.contains('..') || safe_id.contains('/') || safe_id.contains('\\') {
		safe_id = 'invalid'
	}
	return Workflow{
		id:    safe_id
		path:  'storage/workflows/${safe_id}.json'
		state: map[string]string{}
	}
}

pub fn (mut w Workflow) set(key string, value string) {
	w.state[key] = value
	w.save()
}

pub fn (w Workflow) get(key string) ?string {
	return w.state[key]
}

pub fn (w Workflow) has(key string) bool {
	return key in w.state
}

pub fn (w Workflow) keys() []string {
	mut out := []string{}
	for k, _ in w.state {
		out << k
	}
	return out
}

pub fn (mut w Workflow) delete(key string) {
	w.state.delete(key)
	w.save()
}

pub fn (w Workflow) exists() bool {
	return os.is_file(w.path)
}

pub fn (mut w Workflow) reset() {
	w.state = map[string]string{}
	w.save()
}

pub fn (mut w Workflow) save() {
	os.mkdir_all('storage/workflows') or {}
	os.write_file(w.path, json2.encode(w.state, json2.EncoderOptions{})) or { return }
}

pub fn (mut w Workflow) load() {
	content := os.read_file(w.path) or { return }
	decoded := json2.decode[map[string]string](content, json2.DecoderOptions{}) or { return }
	w.state = decoded.clone()
}
