module laravel

// CustomRule validates one field value with access to the full dataset.
// Return an error message on failure, or none on success.
pub type CustomRule = fn (field string, value string, data map[string]string) ?string

// RuleRegistry holds named custom rules layered on top of Validator.
// Bind one in your provider: `app.bind[laravel.RuleRegistry](laravel.new_rule_registry())`.
pub struct RuleRegistry {
mut:
	rules map[string]CustomRule
}

// new_rule_registry creates an empty custom rule registry.
pub fn new_rule_registry() RuleRegistry {
	return RuleRegistry{
		rules: map[string]CustomRule{}
	}
}

// register adds or replaces a custom rule.
pub fn (mut r RuleRegistry) register(name string, rule CustomRule) {
	r.rules[name] = rule
}

// has reports whether a custom rule exists.
pub fn (r RuleRegistry) has(name string) bool {
	return name in r.rules
}

// names returns sorted custom rule names.
pub fn (r RuleRegistry) names() []string {
	mut out := []string{}
	for k, _ in r.rules {
		out << k
	}
	out.sort()
	return out
}

// validate runs built-in validation first, then custom rules named in
// `custom` (map of field -> rule name). Custom rules run only when the
// built-in pass succeeds.
pub fn (r RuleRegistry) validate(data map[string]string, rules map[string]string, custom map[string]string) !map[string]string {
	v := new_validator()
	mut out := v.validate(data, rules)!
	for field, rule_name in custom {
		if rule := r.rules[rule_name] {
			val := out[field] or { '' }
			if msg := rule(field, val, out) {
				return error('validation: ${msg}')
			}
		} else {
			return error('validation: unknown custom rule `${rule_name}`')
		}
	}
	return out
}

// validate_nested validates dot-notation nested maps flattened with `.`
// separators (e.g. `user.email`). Flatten with `flatten_nested` first.
pub fn (v Validator) validate_nested(data map[string]string, rules map[string]string) !map[string]string {
	return v.validate(data, rules)
}

// flatten_nested flattens one level of nesting expressed as
// `map[string]map[string]string` into dot keys.
pub fn flatten_nested(data map[string]map[string]string) map[string]string {
	mut out := map[string]string{}
	for group, inner in data {
		for k, val in inner {
			out['${group}.${k}'] = val
		}
	}
	return out
}
