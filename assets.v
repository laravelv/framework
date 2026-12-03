module laravel

import x.json2
import os

// asset returns a versioned asset URL.
pub fn asset(path string) string {
	return '/assets/' + path.trim_left('/')
}

// mix_manifest reads a Laravel Mix-style manifest file.
pub fn mix(manifest_path string, asset string) string {
	content := os.read_file(manifest_path) or { return asset }
	decoded := json2.decode[map[string]string](content, json2.DecoderOptions{}) or { return asset }
	if value := decoded[asset] {
		return value
	}
	return asset
}
