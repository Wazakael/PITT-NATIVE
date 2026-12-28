




















extends "res://scripts/net/net_transport.gd"

const DEFAULT_PORT: = 24680
const HOST_PEER: = 1
const LOBBY_ID: = 1
const JOIN_TIMEOUT_MS: = 8000

var _peer: ENetMultiplayerPeer = null
var _port: int = DEFAULT_PORT
var _join_address: String = ""
var _launch_pending: = false
var _joining: = false
var _join_started_ms: int = 0
var _hosting: = false
var _members: Dictionary = {}
var _inbox: Array = []
var _left_queue: Array[int] = []
var _sim_lag_ms: int = 0
var _sim_jitter_ms: int = 0
var _sim_loss: float = 0.0
var _sim_queue: Array = []
var _sim_last_reliable_due: int = 0
var _sim_dropped: int = 0
var _local_name: = ""


const LAN_PROFILE_PATH: = "user://lan_profile.cfg"

func _ready() -> void :
	for i in CHANNEL_COUNT:
		_inbox.append([])

	var cfg := ConfigFile.new()
	if cfg.load(LAN_PROFILE_PATH) == OK:
		_local_name = String(cfg.get_value("lan", "nickname", "")).strip_edges()

	if _local_name == "":
		_local_name = OS.get_model_name() if OS.has_feature("android") else "PLAYER"

	for arg in Net.dev_args():
		if arg.begins_with("--coop-join="):
			_join_address = arg.trim_prefix("--coop-join=")
			_launch_pending = _join_address != ""
		elif arg.begins_with("--coop-port=") and arg.trim_prefix("--coop-port=").is_valid_int():
			_port = arg.trim_prefix("--coop-port=").to_int()
		elif arg.begins_with("--coop-lag="):
			_sim_lag_ms = maxi(0, arg.trim_prefix("--coop-lag=").to_int())
		elif arg.begins_with("--coop-jitter="):
			_sim_jitter_ms = maxi(0, arg.trim_prefix("--coop-jitter=").to_int())
		elif arg.begins_with("--coop-loss="):
			_sim_loss = clampf(arg.trim_prefix("--coop-loss=").to_float() / 100.0, 0.0, 1.0)
		elif arg.begins_with("--coop-name="):
			_local_name = arg.trim_prefix("--coop-name=")

	if _simulating():
		print("[ENetTransport] Link simulator: +%d ms, jitter %d ms, loss %.1f%% (inbound)" % [
			_sim_lag_ms, _sim_jitter_ms, _sim_loss * 100.0])


func _exit_tree() -> void :
	leave_lobby()






func is_available() -> bool:
	return true


func local_id() -> int:
	return _peer.get_unique_id() if _peer else 0


func create_lobby(max_members: int) -> void :
	if _peer:
		lobby_created.emit.call_deferred(0)
		return

	var peer: = ENetMultiplayerPeer.new()


	if peer.create_server(_port, maxi(max_members - 1, 1), CHANNEL_COUNT + 1) != OK:
		push_warning("[ENetTransport] Could not listen on port %d" % _port)
		lobby_created.emit.call_deferred(0)
		return

	_attach(peer)
	_hosting = true
	lobby_created.emit.call_deferred(LOBBY_ID)


func set_join_address(ip: String, port: int = DEFAULT_PORT) -> void :
	_join_address = ip.strip_edges()
	_port = port


func get_port() -> int:
	return _port


func join_lobby(_lobby_id: int) -> void :
	if _peer or _join_address == "":
		lobby_joined.emit.call_deferred(0, 0)
		return

	var peer: = ENetMultiplayerPeer.new()

	if peer.create_client(_join_address, _port, CHANNEL_COUNT + 1) != OK:
		lobby_joined.emit.call_deferred(0, 0)
		return

	_attach(peer)
	_joining = true
	_join_started_ms = Time.get_ticks_msec()


func leave_lobby() -> void :
	if _peer:
		_peer.close()

	_peer = null
	_hosting = false
	_joining = false
	_members.clear()
	_left_queue.clear()
	_sim_queue.clear()

	for q in _inbox:
		q.clear()


func set_joinable(joinable: bool) -> void :
	if _peer and _hosting:
		_peer.refuse_new_connections = not joinable


func is_member(peer: int) -> bool:
	return _members.has(peer)


func peer_name(peer: int) -> String:
	return "HOST" if peer == HOST_PEER else "GUEST %d" % (peer % 1000)


func local_name() -> String:
	return _local_name


func set_local_name(nick: String) -> void :
	var clean := nick.strip_edges().substr(0, 20)
	_local_name = clean if clean != "" else (OS.get_model_name() if OS.has_feature("android") else "PLAYER")
	var cfg := ConfigFile.new()
	cfg.set_value("lan", "nickname", clean)
	cfg.save(LAN_PROFILE_PATH)


func send(peer: int, channel: int, data: PackedByteArray, reliable: bool) -> void :
	if _peer == null or not _members.has(peer):
		return

	_peer.set_target_peer(peer)
	_peer.transfer_channel = channel + 1
	_peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable\
	else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE

	_peer.put_packet(data)


func receive(channel: int, max_messages: int) -> Array:
	if channel < 0 or channel >= _inbox.size():
		return []

	var q: Array = _inbox[channel]

	if q.size() <= max_messages:
		var all: = q.duplicate()
		q.clear()
		return all

	var head: = q.slice(0, max_messages)
	_inbox[channel] = q.slice(max_messages)
	return head


func tick() -> void :
	if _peer == null:
		return

	_peer.poll()



	if not _left_queue.is_empty():
		var left: = _left_queue.duplicate()
		_left_queue.clear()

		for id in left:
			member_left.emit(id)

			if _peer == null:
				return

	if _joining and Time.get_ticks_msec() - _join_started_ms > JOIN_TIMEOUT_MS:
		_fail_join()
		return

	if _joining and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		_fail_join()
		return

	while _peer.get_available_packet_count() > 0:

		var from: = _peer.get_packet_peer()
		var channel: = _peer.get_packet_channel() - 1
		var reliable: = _peer.get_packet_mode() == MultiplayerPeer.TRANSFER_MODE_RELIABLE
		var data: = _peer.get_packet()

		if channel >= 0 and channel < _inbox.size() and not data.is_empty():
			if _simulating():
				_sim_hold(channel, reliable, {"from": from, "data": data})
			else:
				_inbox[channel].append({"from": from, "data": data})

	_sim_release()


func link_info(peer: int) -> Dictionary:
	var out: = {}

	if _peer and _members.has(peer):
		var pp: = _peer.get_peer(peer)

		if pp:
			out["enet_rtt_ms"] = pp.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)
			out["enet_loss_pct"] = 100.0 * pp.get_statistic(ENetPacketPeer.PEER_PACKET_LOSS) / ENetPacketPeer.PACKET_LOSS_SCALE

	if _simulating():
		out["sim"] = "+%d ms, jitter %d ms, loss %.1f%%" % [_sim_lag_ms, _sim_jitter_ms, _sim_loss * 100.0]
		out["sim_dropped"] = _sim_dropped

	return out


func take_launch_lobby() -> int:
	if not _launch_pending:
		return 0

	_launch_pending = false
	return LOBBY_ID






func _attach(peer: ENetMultiplayerPeer) -> void :
	_peer = peer
	_members.clear()
	peer.peer_connected.connect(_on_peer_connected)
	peer.peer_disconnected.connect(_on_peer_disconnected)


func _on_peer_connected(id: int) -> void :
	_members[id] = true

	if _joining and id == HOST_PEER:
		_joining = false
		lobby_joined.emit(LOBBY_ID, HOST_PEER)


func _on_peer_disconnected(id: int) -> void :
	_members.erase(id)
	_left_queue.append(id)




func _simulating() -> bool:
	return _sim_lag_ms > 0 or _sim_jitter_ms > 0 or _sim_loss > 0.0




func _sim_hold(channel: int, reliable: bool, m: Dictionary) -> void :
	var due: = Time.get_ticks_msec() + _sim_lag_ms

	if reliable:
		due = maxi(due, _sim_last_reliable_due)
		_sim_last_reliable_due = due
	else:
		if _sim_loss > 0.0 and randf() < _sim_loss:
			_sim_dropped += 1
			return

		if _sim_jitter_ms > 0:
			due += randi_range(0, _sim_jitter_ms)

	var i: = _sim_queue.size()

	while i > 0 and int(_sim_queue[i - 1][0]) > due:
		i -= 1

	_sim_queue.insert(i, [due, channel, m])


func _sim_release() -> void :
	var now: = Time.get_ticks_msec()

	while not _sim_queue.is_empty() and int(_sim_queue[0][0]) <= now:
		var e: Array = _sim_queue.pop_front()
		_inbox[int(e[1])].append(e[2])


func _fail_join() -> void :
	leave_lobby()
	lobby_joined.emit(0, 0)
