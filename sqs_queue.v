module laravel

// SQSQueue is an in-memory queue driver with an SQS-compatible API surface.
pub struct SQSQueue {
	Queue
pub mut:
	region    string = 'us-east-1'
	queue_url string
}

pub fn new_sqs_queue() SQSQueue {
	return SQSQueue{
		Queue: new_queue()
	}
}
