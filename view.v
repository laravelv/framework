module laravel

import os

// View renders simple templates from resources/views.
pub struct View {}

pub fn new_view() View {
	return View{}
}

pub fn (v View) render(name string, data map[string]string) string {
	if name.contains('..') || name.contains('/') || name.contains('\\') {
		return ''
	}
	path := 'resources/views/${name}'
	content := os.read_file(path) or { return '' }
	mut out := content
	for key, val in data {
		out = out.replace('{{ ${key} }}', val)
		out = out.replace('{{${key}}}', val)
		out = out.replace('{{ ${key}}}', val)
		out = out.replace('{{${key} }}', val)
	}
	return out
}
