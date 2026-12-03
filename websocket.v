module laravel

import net.websocket

// WebSocketServer wraps V's websocket server for Laravel V.
pub struct WebSocketServer {
pub:
	port  int
	route string
mut:
	server &websocket.Server
}

pub fn new_websocket_server(port int, route string) WebSocketServer {
	return WebSocketServer{
		port:   port
		route:  route
		server: websocket.new_server(.ip, port, route, websocket.ServerOpt{})
	}
}

pub fn (mut w WebSocketServer) on_connect(cb fn (mut websocket.ServerClient) !bool) ! {
	w.server.on_connect(cb)!
}

pub fn (w WebSocketServer) on_message(cb fn (mut websocket.Client, &websocket.Message) !) {
	w.server.on_message(cb)
}

pub fn (w WebSocketServer) on_close(cb fn (mut websocket.Client, int, string) !) {
	w.server.on_close(cb)
}

pub fn (mut w WebSocketServer) set_ping_interval(seconds int) {
	w.server.set_ping_interval(seconds)
}

pub fn (w WebSocketServer) get_ping_interval() int {
	return w.server.get_ping_interval()
}

pub fn (mut w WebSocketServer) listen() ! {
	w.server.listen()!
}
