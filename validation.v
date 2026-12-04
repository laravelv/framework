module laravel

import regex

// Validator performs rule-based validation over string maps.
pub struct Validator {}

// Validatable is implemented by models that validate themselves without
// runtime rule strings. Prefer it for domain invariants; use pipe rules for
// ad-hoc request shapes. The compiler checks the method exists — no stringly
// dispatch, no reflection:
//
// ```v
// fn (t Task) validate() ! {
//     if t.title == '' {
//         return error('validation: title is required')
//     }
// }
// ```
pub interface Validatable {
	validate() !
}

// new_validator creates a Validator.
pub fn new_validator() Validator {
	return Validator{}
}

// validate checks data against pipe-separated rules and returns the input
// unchanged on success. Unknown rules are ignored so custom registries can
// layer on top (see validation_custom.v).
//
// Supported rules:
// required | nullable | min:n | max:n | email | numeric | boolean | url |
// in:a,b,c | same:other | different:other | confirmed | regex:pattern
pub fn (v Validator) validate(data map[string]string, rules map[string]string) !map[string]string {
	mut out := data.clone()
	for field, rule in rules {
		parts := rule.split('|')
		mut is_nullable := false
		mut is_required := false
		for p in parts {
			name := if p.contains(':') { p.all_before(':') } else { p }
			if name == 'nullable' {
				is_nullable = true
			}
			if name == 'required' {
				is_required = true
			}
		}
		val := out[field] or { '' }
		if val == '' && is_nullable && !is_required {
			continue
		}
		for r in parts {
			rule_name := if r.contains(':') { r.all_before(':') } else { r }
			arg := if r.contains(':') { r.all_after(':') } else { '' }
			if rule_name == 'required' {
				if (out[field] or { '' }) == '' {
					return error('validation: ${field} is required')
				}
			}
			if rule_name == 'nullable' {
				continue
			}
			if rule_name == 'min' {
				val2 := out[field] or { '' }
				if arg.int() > 0 && val2.len < arg.int() {
					return error('validation: ${field} is too short')
				}
			}
			if rule_name == 'max' {
				limit := arg.int()
				if (out[field] or { '' }).len > limit {
					return error('validation: ${field} exceeds max length')
				}
			}
			if rule_name == 'email' {
				val2 := out[field] or { '' }
				if !(val2.contains('@') && val2.contains('.')) {
					return error('validation: ${field} must be a valid email')
				}
			}
			if rule_name == 'numeric' {
				val2 := out[field] or { '' }
				if !is_numeric_string(val2) {
					return error('validation: ${field} must be numeric')
				}
			}
			if rule_name == 'boolean' {
				val2 := (out[field] or { '' }).to_lower()
				if val2 !in ['true', 'false', '1', '0', 'yes', 'no'] {
					return error('validation: ${field} must be boolean')
				}
			}
			if rule_name == 'url' {
				val2 := out[field] or { '' }
				if !(val2.starts_with('http://') || val2.starts_with('https://')) {
					return error('validation: ${field} must be a valid URL')
				}
			}
			if rule_name == 'in' {
				val2 := out[field] or { '' }
				mut ok := false
				for option in arg.split(',') {
					if option.trim_space() == val2 {
						ok = true
						break
					}
				}
				if !ok {
					return error('validation: ${field} is invalid')
				}
			}
			if rule_name == 'same' {
				if (out[field] or { '' }) != (out[arg] or { '' }) {
					return error('validation: ${field} must match ${arg}')
				}
			}
			if rule_name == 'different' {
				if (out[field] or { '' }) == (out[arg] or { '' }) {
					return error('validation: ${field} must be different from ${arg}')
				}
			}
			if rule_name == 'confirmed' {
				if (out[field] or { '' }) != (out[field + '_confirmation'] or { '' }) {
					return error('validation: ${field} confirmation does not match')
				}
			}
			if rule_name == 'regex' {
				val2 := out[field] or { '' }
				mut re := regex.regex_opt(arg) or {
					return error('validation: ${field} has an invalid regex')
				}
				if !re.matches_string(val2) {
					return error('validation: ${field} format is invalid')
				}
			}
		}
	}
	return out
}

fn is_numeric_string(s string) bool {
	mut is_num := s != ''
	mut has_digit := false
	for ch in s {
		if ch >= `0` && ch <= `9` {
			has_digit = true
		} else if !(ch == `+` || ch == `-` || ch == `.`) {
			is_num = false
			break
		}
	}
	return is_num && has_digit
}
