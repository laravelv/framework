module laravel

import time

// ResetEntry is a password-reset token with expiry.
struct ResetEntry {
	user       string
	expires_at i64
}

// PasswordResets issues single-use, expiring reset tokens.
// Tokens are `reset.<user>.<unix>` suffixed with a counter for uniqueness.
pub struct PasswordResets {
mut:
	tokens  map[string]ResetEntry
	counter int
	ttl     int
}

// new_password_resets creates a store with a TTL in seconds (default 3600).
pub fn new_password_resets(ttl_seconds int) PasswordResets {
	mut ttl := ttl_seconds
	if ttl <= 0 {
		ttl = 3600
	}
	return PasswordResets{
		tokens: map[string]ResetEntry{}
		ttl:    ttl
	}
}

// issue creates a token for user.
pub fn (mut p PasswordResets) issue(user string) string {
	p.counter++
	token := 'reset.${user}.${time.now().unix()}.${p.counter}'
	p.tokens[token] = ResetEntry{user, time.now().unix() + p.ttl}
	return token
}

// verify returns the user when the token is live, else none.
pub fn (p PasswordResets) verify(token string) ?string {
	entry := p.tokens[token] or { return none }
	if time.now().unix() > entry.expires_at {
		return none
	}
	if entry.user == '' {
		return none
	}
	return entry.user
}

// consume verifies then invalidates the token.
pub fn (mut p PasswordResets) consume(token string) ?string {
	user := p.verify(token) or { return none }
	p.tokens.delete(token)
	return user
}

// VerifyEntry backs email verification with the same semantics.
struct VerifyEntry {
	user       string
	expires_at i64
}

// EmailVerifier issues expiring email-verification tokens.
pub struct EmailVerifier {
mut:
	tokens  map[string]VerifyEntry
	counter int
	ttl     int
}

// new_email_verifier creates a verifier with a TTL (default 86400).
pub fn new_email_verifier(ttl_seconds int) EmailVerifier {
	mut ttl := ttl_seconds
	if ttl <= 0 {
		ttl = 86400
	}
	return EmailVerifier{
		tokens: map[string]VerifyEntry{}
		ttl:    ttl
	}
}

// issue creates a verification token.
pub fn (mut e EmailVerifier) issue(user string) string {
	e.counter++
	token := 'verify.${user}.${time.now().unix()}.${e.counter}'
	e.tokens[token] = VerifyEntry{user, time.now().unix() + e.ttl}
	return token
}

// verify returns the user when live, else none.
pub fn (e EmailVerifier) verify(token string) ?string {
	entry := e.tokens[token] or { return none }
	if time.now().unix() > entry.expires_at {
		return none
	}
	if entry.user == '' {
		return none
	}
	return entry.user
}

// consume verifies then invalidates.
pub fn (mut e EmailVerifier) consume(token string) ?string {
	user := e.verify(token) or { return none }
	e.tokens.delete(token)
	return user
}

// RememberToken is a long-lived login token with expiry.
struct RememberEntry {
	user       string
	expires_at i64
}

// RememberMe issues 30-day tokens for "remember me" sessions.
pub struct RememberMe {
mut:
	tokens map[string]RememberEntry
}

// new_remember_me creates an empty remember-me store.
pub fn new_remember_me() RememberMe {
	return RememberMe{
		tokens: map[string]RememberEntry{}
	}
}

// issue creates a token valid for 30 days.
pub fn (mut r RememberMe) issue(user string) string {
	token := 'remember.${user}.${time.now().unix()}'
	r.tokens[token] = RememberEntry{user, time.now().unix() + 30 * 86400}
	return token
}

// verify returns the user when live.
pub fn (r RememberMe) verify(token string) ?string {
	entry := r.tokens[token] or { return none }
	if time.now().unix() > entry.expires_at {
		return none
	}
	return entry.user
}

// forget invalidates a token.
pub fn (mut r RememberMe) forget(token string) {
	r.tokens.delete(token)
}
