module laravel

import os

// run_migrations executes every .sql file in a directory.
pub fn run_migrations(mut orm ORM, dir string) ! {
	files := os.ls(dir) or { return err }
	mut sorted := files.clone()
	sorted.sort()
	for file in sorted {
		if !file.ends_with('.sql') || file.ends_with('.down.sql') {
			continue
		}
		sql_text := os.read_file('${dir}/${file}') or { return err }
		orm.exec_raw(sql_text) or { return err }
	}
}

// run_rollback executes every .down.sql file in reverse order.
pub fn run_rollback(mut orm ORM, dir string) ! {
	files := os.ls(dir) or { return err }
	mut sorted := files.clone()
	sorted.sort()
	sorted.reverse()
	for file in sorted {
		if !file.ends_with('.down.sql') {
			continue
		}
		sql_text := os.read_file('${dir}/${file}') or { return err }
		orm.exec_raw(sql_text) or { return err }
	}
}

// run_seeds executes every .sql file in a seeds directory.
pub fn run_seeds(mut orm ORM, dir string) ! {
	return run_migrations(mut orm, dir)
}
