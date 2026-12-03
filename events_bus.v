module laravel

// WildcardEntry pairs a `*`-suffixed pattern with a string-event handler.
struct WildcardEntry {
	pattern string
	handler fn (&Application, string, string) = unsafe { nil }
}

// StringBus is a lightweight named-event bus complementing the typed
// Events dispatcher. Use it for plugin-style hooks (`route.*`, `mail.*`).
pub struct StringBus {
mut:
	exact     map[string][]fn (&Application, string, string)
	wildcards []WildcardEntry
}

// new_string_bus creates an empty named-event bus.
pub fn new_string_bus() StringBus {
	return StringBus{
		exact: map[string][]fn (&Application, string, string){}
	}
}

// listen registers a handler for an exact event name.
pub fn (mut b StringBus) listen(name string, handler fn (&Application, string, string)) {
	if name in b.exact {
		b.exact[name] << handler
	} else {
		b.exact[name] = [handler]
	}
}

// listen_wildcard registers a prefix handler (`route.*` matches
// `route.registered`). Only a trailing `*` is supported.
pub fn (mut b StringBus) listen_wildcard(pattern string, handler fn (&Application, string, string)) {
	b.wildcards << WildcardEntry{pattern, handler}
}

fn wildcard_matches(pattern string, name string) bool {
	if pattern == '*' {
		return true
	}
	if pattern.ends_with('*') {
		return name.starts_with(pattern[..pattern.len - 1])
	}
	return pattern == name
}

// dispatch fires exact listeners then matching wildcard listeners.
pub fn (b StringBus) dispatch(app &Application, name string, payload string) {
	if handlers := b.exact[name] {
		for h in handlers {
			h(app, name, payload)
		}
	}
	for w in b.wildcards {
		if wildcard_matches(w.pattern, name) {
			w.handler(app, name, payload)
		}
	}
}
