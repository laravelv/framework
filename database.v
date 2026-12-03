module laravel

// Database manages named ORM connections.
pub struct Database {
mut:
	connections map[string]ORM
}

pub fn new_database() Database {
	return Database{
		connections: map[string]ORM{}
	}
}

pub fn (mut d Database) add(name string, orm ORM) {
	d.connections[name] = orm
}

pub fn (d Database) connection(name string) ?ORM {
	res := d.connections[name] or { return none }
	return res
}

pub fn (d Database) has(name string) bool {
	return name in d.connections
}
