module laravel

import time

// ScheduledTask is one cron-like entry. Either `interval_seconds` elapses
// since the last run or the task runs on demand via `run_due(force: true)`.
pub struct ScheduledTask {
pub:
	name             string
	interval_seconds int
mut:
	last_run i64
	task     fn (mut Application) = unsafe { nil }
}

// Scheduler holds fluent, cron-like background tasks.
pub struct Scheduler {
mut:
	tasks []ScheduledTask
}

// new_scheduler creates an empty scheduler.
pub fn new_scheduler() Scheduler {
	return Scheduler{}
}

// call registers a closure task with an interval in seconds.
pub fn (mut s Scheduler) call(name string, interval_seconds int, task fn (mut Application)) {
	s.tasks << ScheduledTask{name, interval_seconds, 0, task}
}

// every_minute registers a 60s task.
pub fn (mut s Scheduler) every_minute(name string, task fn (mut Application)) {
	s.call(name, 60, task)
}

// hourly registers a 3600s task.
pub fn (mut s Scheduler) hourly(name string, task fn (mut Application)) {
	s.call(name, 3600, task)
}

// daily registers a 86400s task.
pub fn (mut s Scheduler) daily(name string, task fn (mut Application)) {
	s.call(name, 86400, task)
}

// names returns sorted task names.
pub fn (s Scheduler) names() []string {
	mut out := []string{}
	for t in s.tasks {
		out << t.name
	}
	out.sort()
	return out
}

// run_due executes every task whose interval elapsed (or all when forced).
// Returns the names that ran.
pub fn (mut s Scheduler) run_due(mut app Application, force bool) []string {
	now := time.now().unix()
	mut ran := []string{}
	for mut t in s.tasks {
		if force || now - t.last_run >= t.interval_seconds {
			t.task(mut app)
			t.last_run = now
			ran << t.name
		}
	}
	return ran
}
