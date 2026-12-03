module laravel

import db.redis

// RedisQueue is a queue driver with a Redis-compatible API surface. Live Redis persistence is optional and not enabled by default.
pub struct RedisQueue {
	Queue
pub mut:
	host string = '127.0.0.1'
	port int    = 6379
mut:
	redis_conn redis.DB
	connected  bool
}

pub fn new_redis_queue() RedisQueue {
	return RedisQueue{
		Queue: new_queue()
	}
}

pub fn (mut q RedisQueue) connect() ! {
	mut db := redis.connect(redis.Config{
		host: q.host
		port: u16(q.port)
	})!
	q.redis_conn = db
	q.connected = true
}

pub fn (q RedisQueue) is_connected() bool {
	return q.connected
}
