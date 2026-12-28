extends Node
class_name LanDiscovery

# Lightweight UDP broadcast LAN discovery (port 24681) for Wi-Fi local multiplayer.
# Host broadcasts "PITT_LAN|<name>|<players>|<max>|<port>" every 1.0s.
# Guests listen on port 24681 and emit `lobbies_updated(lobbies: Array)`.

signal lobbies_updated(lobbies: Array)

const DISCOVERY_PORT := 24681
const BROADCAST_INTERVAL := 1.0
const ENTRY_TTL_MS := 4500

var _broadcaster: PacketPeerUDP = null
var _listener: PacketPeerUDP = null
var _broadcast_accum: float = 0.0
var _found: Dictionary = {} # ip -> {ip, name, players, max_players, port, seen_ms}
var _is_broadcasting: bool = false
var _is_listening: bool = false


func start_broadcast() -> void :
	stop_listen()
	if _is_broadcasting:
		return
	_broadcaster = PacketPeerUDP.new()
	_broadcaster.set_broadcast_enabled(true)
	_broadcaster.set_dest_address("255.255.255.255", DISCOVERY_PORT)
	_is_broadcasting = true
	_broadcast_accum = BROADCAST_INTERVAL # send immediately on next frame


func stop_broadcast() -> void :
	if _broadcaster != null:
		_broadcaster.close()
		_broadcaster = null
	_is_broadcasting = false


func start_listen() -> void :
	stop_broadcast()
	if _is_listening:
		return
	_listener = PacketPeerUDP.new()
	var err := _listener.bind(DISCOVERY_PORT)
	if err == OK:
		_is_listening = true
		_found.clear()
		lobbies_updated.emit([])
	else:
		_listener.close()
		_listener = null


func stop_listen() -> void :
	if _listener != null:
		_listener.close()
		_listener = null
	_is_listening = false
	_found.clear()


func stop_all() -> void :
	stop_broadcast()
	stop_listen()


func get_lobbies() -> Array:
	return _found.values()


func _process(delta: float) -> void :
	if _is_broadcasting and _broadcaster != null:
		_broadcast_accum += delta
		if _broadcast_accum >= BROADCAST_INTERVAL:
			_broadcast_accum = 0.0
			var host_name := OS.get_model_name() if OS.has_feature("android") else "HOST"
			if Net.transport and Net.transport.has_method("local_name"):
				var ln := String(Net.transport.call("local_name")).strip_edges()
				if ln != "":
					host_name = ln.replace("|", "")
			var port := 24680
			if Net.transport and Net.transport.has_method("get_port"):
				port = int(Net.transport.call("get_port"))
			var payload := "PITT_LAN|%s|%d|%d|%d" % [host_name, Net.player_count(), Net.MAX_MEMBERS, port]
			_broadcaster.put_packet(payload.to_utf8_buffer())

	if _is_listening and _listener != null:
		var changed := false
		var now := Time.get_ticks_msec()
		while _listener.get_available_packet_count() > 0:
			var pkt := _listener.get_packet()
			var sender_ip := _listener.get_packet_ip()
			var msg := pkt.get_string_from_utf8()
			if msg.begins_with("PITT_LAN|"):
				var parts := msg.split("|")
				if parts.size() >= 5:
					_found[sender_ip] = {
						"ip": sender_ip,
						"name": parts[1],
						"players": int(parts[2]),
						"max_players": int(parts[3]),
						"port": int(parts[4]),
						"seen_ms": now,
					}
					changed = true

		for ip in _found.keys():
			if now - int(_found[ip]["seen_ms"]) > ENTRY_TTL_MS:
				_found.erase(ip)
				changed = true

		if changed:
			lobbies_updated.emit(_found.values())


func _exit_tree() -> void :
	stop_all()
