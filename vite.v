module laravel

import x.json2
import os

pub struct ViteManifestEntry {
	file     string
	src      string
	is_entry bool
	imports  []string
	css      []string
}

// vite_asset resolves an entry to its built asset URL.
pub fn vite_asset(entry string) string {
	manifest := os.read_file('public/build/manifest.json') or { return '/build/' + entry }
	decoded := json2.decode[map[string]ViteManifestEntry](manifest, json2.DecoderOptions{}) or { return '/build/' + entry }
	if item := decoded[entry] {
		return '/build/' + item.file
	}
	return '/build/' + entry
}

// vite_scripts returns script tags for an entry.
pub fn vite_scripts(entry string) string {
	return '<script type="module" src="${vite_asset(entry)}"></script>'
}

// vite_hot reads the Vite dev server URL if present.
pub fn vite_hot() string {
	content := os.read_file('public/hot') or { return '' }
	return content.trim_space()
}

// vite_dev returns either the dev server script or the built asset.
pub fn vite_dev(entry string) string {
	hot := vite_hot()
	if hot != '' {
		return '<script type="module" src="${hot}/@vite/client"></script><script type="module" src="${hot}/${entry}"></script>'
	}
	return vite_scripts(entry)
}
