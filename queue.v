module laravel

// Job is implemented by queued work.
pub interface Job {
	handle(mut app Application)
}

// Queue stores jobs in memory.
pub struct Queue {
pub mut:
	jobs []Job
}

pub fn new_queue() Queue {
	return Queue{}
}

pub fn (mut q Queue) push(job Job) {
	q.jobs << job
}

pub fn (mut q Queue) work(mut app Application) {
	for job in q.jobs {
		job.handle(mut app)
	}
	q.jobs = []Job{}
}
