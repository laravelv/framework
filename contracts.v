module laravel

// ConsoleCommand is implemented by artisan-style commands.
// `handle` receives the application plus CLI args after the command name.
pub interface ConsoleCommand {
	name() string
	description() string
	handle(mut app Application, args []string)
}

// Console is a minimal command registry. Framework commands and app
// commands share the same surface so packages can register their own.
pub struct Console {
mut:
	commands map[string]ConsoleCommand
}

// new_console creates an empty command registry.
pub fn new_console() Console {
	return Console{
		commands: map[string]ConsoleCommand{}
	}
}

// register adds a command, replacing any existing command with the same name.
pub fn (mut c Console) register(cmd ConsoleCommand) {
	c.commands[cmd.name()] = cmd
}

// has reports whether a command is registered.
pub fn (c Console) has(name string) bool {
	return name in c.commands
}

// names returns sorted registered command names.
pub fn (c Console) names() []string {
	mut out := []string{}
	for name, _ in c.commands {
		out << name
	}
	out.sort()
	return out
}

// run executes the named command with args. Returns an error for unknowns.
pub fn (mut c Console) run(mut app Application, name string, args []string) ! {
	if cmd := c.commands[name] {
		cmd.handle(mut app, args)
		return
	}
	return error('console: unknown command `${name}`')
}

// EventSubscriber groups related listener registrations, mirroring
// Laravel's subscriber classes.
pub interface EventSubscriber {
	subscribe(mut e Events)
}

// ModuleManifest describes an optional framework module so apps can opt in
// explicitly. Core stays lean; modules self-register via providers.
pub struct ModuleManifest {
pub:
	name        string
	version     string
	description string
}

// module_manifests returns the built-in optional modules and their versions.
// A full split into separate repositories under laravel-v would publish each
// of these as its own package; until then they live in-tree behind providers.
pub fn module_manifests() []ModuleManifest {
	return [
		ModuleManifest{'orm', '0.2.0', 'Models, schema builder, factories, seeders'},
		ModuleManifest{'auth', '0.2.0', 'Session/token guards, password resets, verification'},
		ModuleManifest{'queue', '0.2.0', 'Database/Redis/SQS drivers, batches, chains, failed jobs'},
		ModuleManifest{'events', '0.2.0', 'Dispatcher, wildcard listeners, subscribers'},
		ModuleManifest{'validation', '0.2.0', 'Rules, custom rules, nested validation'},
		ModuleManifest{'cache', '0.2.0', 'Memory/file/Redis stores, tags, locks'},
		ModuleManifest{'console', '0.2.0', 'Artisan-like commands and generators'},
		ModuleManifest{'testing', '0.2.0', 'HTTP assertions, snapshots, mocks'},
		ModuleManifest{'mail', '0.2.0', 'Log/SMTP drivers, mailables'},
		ModuleManifest{'filesystem', '0.2.0', 'Local/S3-compatible drivers'},
		ModuleManifest{'notifications', '0.2.0', 'Mail/database/broadcast channels'},
		ModuleManifest{'scheduler', '0.2.0', 'Cron-like fluent task scheduler'},
		ModuleManifest{'inertia', '0.1.0', 'Inertia.js page responses'},
	]
}
