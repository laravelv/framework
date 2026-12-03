module laravel

import encoding.base64
import crypto.sha256
import crypto.bcrypt

// Auth provides authentication helpers.
pub struct Auth {}

pub fn new_auth() Auth {
	return Auth{}
}

pub fn (a Auth) check_token(token string) bool {
	return a.verify_token(token) != none
}

pub fn (a Auth) user_from_token(token string) ?string {
	return a.verify_token(token)
}

pub fn (a Auth) issue_token(user string) string {
	payload := base64.encode_str(user)
	signature := base64.encode(sha256.sum(('laravel-v' + user).bytes()))
	return payload + '.' + signature
}

pub fn (a Auth) verify_token(token string) ?string {
	parts := token.split('.')
	if parts.len != 2 {
		return none
	}
	user := base64.decode_str(parts[0])
	if user == '' {
		return none
	}
	expected := base64.encode(sha256.sum(('laravel-v' + user).bytes()))
	if expected != parts[1] {
		return none
	}
	return user
}

pub fn (a Auth) issue_refresh_token(user string) string {
	return 'refresh.' + a.issue_token(user)
}

pub fn (a Auth) verify_refresh_token(token string) ?string {
	if !token.starts_with('refresh.') {
		return none
	}
	return a.verify_token(token.all_after('refresh.'))
}

pub fn (a Auth) refresh(refresh_token string) ?string {
	user := a.verify_refresh_token(refresh_token) or { return none }
	return a.issue_token(user)
}

pub fn (a Auth) login(mut session Session, user string) {
	session.put('user', user)
	session.put('auth', 'true')
}

pub fn (a Auth) logout(mut session Session) {
	session.forget('user')
	session.forget('auth')
}

pub fn (a Auth) user(session Session) ?string {
	if session.get('auth') or { '' } != 'true' {
		return none
	}
	return session.get('user')
}

pub fn (a Auth) hash_password(password string) !string {
	return bcrypt.generate_from_password(password.bytes(), 10)
}

pub fn (a Auth) check_password(password string, hash string) bool {
	bcrypt.compare_hash_and_password(password.bytes(), hash.bytes()) or { return false }
	return true
}

// Gate stores simple authorization callbacks.
pub struct Gate {
mut:
	policies map[string]fn (&Application, string) bool
}

pub fn new_gate() Gate {
	return Gate{
		policies: map[string]fn (&Application, string) bool{}
	}
}

pub fn (mut g Gate) define(name string, policy fn (&Application, string) bool) {
	g.policies[name] = policy
}

pub fn (g Gate) allows(app &Application, name string, user string) bool {
	if policy := g.policies[name] {
		return policy(app, user)
	}
	return false
}

pub fn (g Gate) deny(app &Application, name string, user string) bool {
	return !g.allows(app, name, user)
}

pub fn (g Gate) authorize(app &Application, name string, user string) ! {
	if !g.allows(app, name, user) {
		return error('gate: unauthorized')
	}
}

pub fn (mut g Gate) policy(name string, cb fn (&Application, string) bool) {
	g.define(name, cb)
}
