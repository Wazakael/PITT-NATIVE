






































extends Node

signal lobby_state_changed
signal session_started
signal session_ended(reason: String)


signal run_start_received(info: Dictionary)


signal peer_left(peer: int)

enum Role{NONE, HOST, GUEST}

enum Msg{
	HELLO = 1, 
	WELCOME = 2, 
	REJECT = 3, 
	RUN_START = 4, 
	RUN_CHUNK = 5, 
	RETURN_TO_MENU = 6, 
	BYE = 7, 
	PING = 8, 
	PONG = 9, 
	ROSTER = 10, 
	RELAY = 11, 
	KICK = 12, 
	PLAYER_STATE = 20, 
}



const FIRST_MODULE_MSG: = 32



enum Reject{VERSION = 1, IN_RUN = 2, FULL = 3, BUSY = 4, KICKED = 5, BLOCKED = 6}

const PROTOCOL_VERSION: = 25

const NAME_MAX: = 32
const MAX_MEMBERS: = 4


const SLOT_COLORS: Array[Color] = [
	Color(0.3, 0.9, 1.0), 
	Color(1.0, 0.45, 0.75), 
	Color(0.55, 1.0, 0.35), 
	Color(1.0, 0.6, 0.25), 
]

const CH_EVENTS: = 0
const CH_WORLD: = 1
const CH_PLAYER: = 2
const READ_CHANNELS: Array[int] = [CH_EVENTS, CH_WORLD, CH_PLAYER]

const PLAYER_SEND_INTERVAL: = 1.0 / 30.0
const PING_INTERVAL: = 1.0
const PEER_TIMEOUT_MS: = 30000
const RETURN_DELAY: = 1.0
const MAX_MESSAGES_PER_READ: = 128
const PLAYER_STATE_SIZE: = 29



const SAVE_CHUNK_SIZE: = 32 * 1024
const SAVE_CHUNK_INTERVAL: = 0.016
const MAX_SAVE_ZSIZE: = 32 * 1024 * 1024
const MAX_SAVE_SIZE: = 256 * 1024 * 1024

const FLAG_TORCH: = 1
const FLAG_UV: = 2
const FLAG_SPRINT: = 4
const FLAG_CROUCH: = 8
const FLAG_ELEVATOR: = 16
const FLAG_SLIDE: = 32
const FLAG_AIR: = 64
const FLAG_DIVE: = 128


const REMOTE_FLAGS_MAX_AGE_MS: = 1000

const STEAM_TRANSPORT: = "res://scripts/net/steam_transport.gd"
const ENET_TRANSPORT: = "res://scripts/net/enet_transport.gd"
const EOS_TRANSPORT: = "res://scripts/net/eos_transport.gd"
const OFFLINE_TRANSPORT: = "res://scripts/net/net_transport.gd"


const REMOTE_PLAYER_SCENE: = "res://scenes/remote_player.tscn"
const MAIN_MENU_SCENE: = "res://scenes/main_menu.tscn"



const GUEST_SAVE_PATH: = "user://coop_guest.save"

const JOIN_SAVE_PATH: = "user://coop_join.save"


const REHELLO_MS: = 5000
const ROSTER_POLL_S: = 1.0
const MAX_JOIN_MAP: = 16 * 1024 * 1024
const MAX_JOIN_MAP_SENT: = 400 * 1024


var transport: Node = null
var _lan_broadcaster: LanDiscovery = null

var role: int = Role.NONE
var lobby_id: int = 0

var peer_id: int = 0

var peer_name: String = ""
var connected: bool = false

var rtt_ms: float = 0.0
var _rtt_samples: Array[float] = []
var local_slot: int = 0



var _members: Dictionary = {}
var _puppets: Dictionary = {}
var _launching: = false


var _join_up: Dictionary = {}
var _kicked: Dictionary = {}
var _roster_accum: = 0.0
var _roster_sig: int = 0
var _join_map: = PackedByteArray()
var _join_map_size: int = 0

var _rejoin_lobby: int = 0
var _rejoin_name: String = ""


var menu_popup_key: String = ""
var menu_popup_name: String = ""


var notice_key: String = ""
var notice_name: String = ""

var _open_invite_on_create: = false
var _pending_join_lobby: int = 0
var _last_heard_ms: int = 0
var _hello_ms: int = 0


const HELLO_RETRY_MS: = 1000
var _ping_accum: = 0.0
var _send_accum: = 0.0
var _state_seq: int = 0
var _in_world: = false
var _following_host: = false
var _return_on_arrival: = false
var _reloading: = false
var _reload_ready: = false



var _run_done: = false
var _secret_seen_at_entry: = false
var _pending_run: Dictionary = {}
var remote_flags: int = 0
var _puppet_scene: PackedScene = null
var _puppet_failed: = false
var _handlers: Dictionary = {}


var _out_chunks: Array[PackedByteArray] = []
var _out_index: int = 0
var _out_accum: = 0.0
var _in_info: Dictionary = {}
var _in_data: = PackedByteArray()
var _in_next: int = 0




const STATS_OVERLAY: = "res://scripts/net/net_stats_overlay.gd"
var stat_tx_bytes: = PackedInt64Array([0, 0, 0])
var stat_rx_bytes: = PackedInt64Array([0, 0, 0])
var stat_tx_packets: = PackedInt64Array([0, 0, 0])
var stat_rx_packets: = PackedInt64Array([0, 0, 0])
var stat_kind_tx: = PackedInt64Array()
var stat_kind_rx: = PackedInt64Array()
var _stats_overlay: Node = null


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	transport = _make_transport()
	transport.name = "Transport"
	add_child(transport)
	_lan_broadcaster = LanDiscovery.new()
	_lan_broadcaster.name = "LanBroadcaster"
	add_child(_lan_broadcaster)
	transport.lobby_created.connect(_on_lobby_created)
	transport.lobby_joined.connect(_on_lobby_joined)
	transport.member_left.connect(_on_member_left)
	transport.invite_accepted.connect(_on_invite_accepted)
	stat_kind_tx.resize(256)
	stat_kind_rx.resize(256)
	stat_kind_tx.fill(0)
	stat_kind_rx.fill(0)

	var args: = dev_args()

	if args.has("--coop-stats") or args.has("--coop-stats-log"):
		_ensure_stats_overlay(args.has("--coop-stats"))




func _input(event: InputEvent) -> void :
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		if OS.is_debug_build() or _stats_overlay != null:
			_ensure_stats_overlay(false)
			_stats_overlay.visible = not _stats_overlay.visible


func _ensure_stats_overlay(show: bool) -> void :
	if _stats_overlay == null:
		_stats_overlay = load(STATS_OVERLAY).new()
		_stats_overlay.name = "NetStats"
		_stats_overlay.visible = show
		add_child(_stats_overlay)
	elif show:
		_stats_overlay.visible = true



func _tx(to: int, channel: int, data: PackedByteArray, reliable: bool) -> void :
	transport.send(to, channel, data, reliable)

	if data.is_empty() or channel < 0 or channel >= stat_tx_bytes.size():
		return

	stat_tx_bytes[channel] += data.size()
	stat_tx_packets[channel] += 1
	stat_kind_tx[data[0]] += data.size()



func _make_transport() -> Node:
	var path: = OFFLINE_TRANSPORT

	if OS.has_feature("android") or "--coop-enet" in dev_args():
		path = ENET_TRANSPORT
	elif Steamworks.is_steam_initialized:
		path = STEAM_TRANSPORT

	return load(path).new()


func get_local_ip() -> String:
	var fallback := ""
	for addr in IP.get_local_addresses():
		var s := String(addr)
		if s.contains(":") or s == "127.0.0.1" or s.begins_with("169.254."):
			continue
		if s.begins_with("192.168.") or s.begins_with("10.") or s.begins_with("172."):
			return s
		if fallback == "":
			fallback = s
	return fallback if fallback != "" else "127.0.0.1"


func join_lan(ip: String, port: int = 24680) -> void :
	switch_mode(EOSManager.NetMode.LAN)
	if transport != null and transport.has_method("set_join_address"):
		transport.call("set_join_address", ip, port)
	join_lobby(1)


## Bascule dynamiquement le transport actif entre LAN (ENet) et En ligne (EOSG).
func switch_mode(mode: int) -> void :
	if EOSManager:
		EOSManager.current_mode = mode
	var target_path := EOS_TRANSPORT if mode == EOSManager.NetMode.ONLINE_EOS else ENET_TRANSPORT
	if transport != null and transport.get_script() and String(transport.get_script().resource_path) == target_path:
		return
	if is_active():
		leave("switch_mode")
	if transport != null:
		if transport.lobby_created.is_connected(_on_lobby_created):
			transport.lobby_created.disconnect(_on_lobby_created)
		if transport.lobby_joined.is_connected(_on_lobby_joined):
			transport.lobby_joined.disconnect(_on_lobby_joined)
		if transport.member_left.is_connected(_on_member_left):
			transport.member_left.disconnect(_on_member_left)
		if transport.invite_accepted.is_connected(_on_invite_accepted):
			transport.invite_accepted.disconnect(_on_invite_accepted)
		transport.queue_free()
	transport = load(target_path).new()
	transport.name = "Transport"
	add_child(transport)
	transport.lobby_created.connect(_on_lobby_created)
	transport.lobby_joined.connect(_on_lobby_joined)
	transport.member_left.connect(_on_member_left)
	transport.invite_accepted.connect(_on_invite_accepted)


func host_lan_named(room_name: String) -> bool:
	switch_mode(EOSManager.NetMode.LAN)
	if EOSManager:
		EOSManager.current_room_name = room_name
		EOSManager.current_room_code = ""
	return host_lobby(false)


func host_online(room_name: String, room_password: String = "") -> bool:
	switch_mode(EOSManager.NetMode.ONLINE_EOS)
	if EOSManager:
		EOSManager.current_room_name = room_name
		EOSManager.desired_room_password = room_password.strip_edges()
		EOSManager.current_room_private = (EOSManager.desired_room_password != "")
	return host_lobby(false)


func search_online_lobbies(code_filter: String = "", auto_join_first: bool = false) -> void :
	switch_mode(EOSManager.NetMode.ONLINE_EOS)
	if transport != null and transport.has_method("search_lobbies"):
		transport.call("search_lobbies", code_filter, auto_join_first)


func join_online_lobby(eos_lobby_id: String, host_puid: String = "") -> void :
	switch_mode(EOSManager.NetMode.ONLINE_EOS)
	if is_active():
		leave("switch")
	_clear_notice()
	_rejoin_lobby = 0
	_rejoin_name = ""
	role = Role.GUEST
	lobby_id = 0
	if transport != null and transport.has_method("join_eos_lobby"):
		transport.call("join_eos_lobby", eos_lobby_id, host_puid)
	_update_joinable()
	lobby_state_changed.emit()




static func dev_args() -> PackedStringArray:
	var out: = OS.get_cmdline_user_args()

	for arg in OS.get_cmdline_args():
		if arg.begins_with("--coop-") and not out.has(arg):
			out.append(arg)

	return out


func _exit_tree() -> void :
	if is_active():
		leave("quit")

	_delete_guest_save()






func is_available() -> bool:
	return transport != null and transport.is_available()




func supports_invites() -> bool:
	return transport != null and transport.supports_invite_ui()


func is_active() -> bool:
	return role != Role.NONE


func is_host() -> bool:
	return role == Role.HOST


func is_guest() -> bool:
	return role == Role.GUEST


func in_session() -> bool:
	return connected



func members() -> Array:
	return _members.keys()



func player_count() -> int:
	return _members.size() + 1 if connected else 1



func is_full() -> bool:
	return _members.size() >= MAX_MEMBERS - 1


func member_name(peer: int) -> String:
	return String(_members[peer]["name"]) if _members.has(peer) else ""



func member_slot(peer: int) -> int:
	return int(_members[peer]["slot"]) if _members.has(peer) else -1


static func slot_color(slot: int) -> Color:
	return SLOT_COLORS[posmod(slot, SLOT_COLORS.size())]


func member_color(peer: int) -> Color:
	return slot_color(maxi(member_slot(peer), 0))



func is_joining(peer: int) -> bool:
	return _members.has(peer) and bool(_members[peer]["joining"])




func players() -> Array:
	var out: Array = []

	if not connected:
		return out

	out.append({"id": 0, "slot": local_slot, "name": _clean_name(transport.local_name()), 
		"host": is_host(), "me": true, "rtt": rtt_ms if is_guest() else -1.0, "joining": false})

	for id in _members:
		out.append({"id": int(id), "slot": member_slot(id), "name": member_name(id), 
			"host": is_guest() and id == peer_id, "me": false, 
			"rtt": member_rtt(id), "joining": is_joining(id)})

	out.sort_custom( func(a, b): return int(a["slot"]) < int(b["slot"]))
	return out



func puppet_of(peer: int) -> Node3D:
	var p = _puppets.get(peer)
	return p if is_instance_valid(p) and p is Node3D else null



func puppets() -> Array:
	var out: Array = []

	for id in _puppets:
		var p: = puppet_of(id)

		if p:
			out.append(p)

	return out




func set_away(peer: int) -> void :
	if _members.has(peer):
		_members[peer]["away"] = true
		_free_puppet(peer)


func is_away(peer: int) -> bool:
	return _members.has(peer) and bool(_members[peer]["away"])


func _clear_away() -> void :
	for id in _members:
		_members[id]["away"] = false


func _in_car(m: Dictionary) -> bool:
	return (int(m["flags"]) & FLAG_ELEVATOR) != 0\
	and Time.get_ticks_msec() - int(m["flags_ms"]) < REMOTE_FLAGS_MAX_AGE_MS




func remote_in_elevator() -> bool:
	if not connected:
		return false

	for id in _members:
		if not bool(_members[id]["away"]) and _in_car(_members[id]):
			return true

	return false




func everyone_in_elevator() -> bool:
	if not connected:
		return false

	for id in _members:
		if not bool(_members[id]["away"]) and not _in_car(_members[id]):
			return false

	return true



func missing_from_elevator() -> PackedStringArray:
	var out: = PackedStringArray()

	for id in _members:
		if not bool(_members[id]["away"]) and not _in_car(_members[id]):
			out.append(String(_members[id]["name"]))

	return out




func has_authority() -> bool:
	return role != Role.GUEST




func status_text() -> String:
	if notice_key != "" and not connected:
		return tr(notice_key).replace("{name}", notice_name)

	match role:
		Role.HOST:
			if lobby_id == 0:
				return tr("COOP_STATUS_CREATING")

			if not connected:
				return tr("COOP_STATUS_WAITING")

			return tr("COOP_STATUS_READY_HOST").replace("{name}", peer_name) + _count_text()

		Role.GUEST:
			if not connected:
				return tr("COOP_STATUS_JOINING")

			if not _in_info.is_empty():
				return tr("COOP_STATUS_RECEIVING")

			return tr("COOP_STATUS_READY_GUEST").replace("{name}", _everyone_else()) + _count_text()

	return ""



func _count_text() -> String:
	return "  (%d/%d)" % [player_count(), MAX_MEMBERS]



func _everyone_else() -> String:
	var ids: = _members.keys()
	ids.sort_custom( func(a, b): return member_slot(a) < member_slot(b))
	var names: = PackedStringArray()

	for id in ids:
		names.append(member_name(id))

	return ", ".join(names)






func host_lobby(open_invite: bool = true) -> bool:
	if not is_available() or is_active():
		return false

	_clear_notice()
	role = Role.HOST
	lobby_id = 0
	_open_invite_on_create = open_invite
	transport.create_lobby(MAX_MEMBERS)
	_update_joinable()
	lobby_state_changed.emit()
	return true


func invite_friend() -> void :
	if is_host() and lobby_id != 0:
		transport.open_invite_ui()




func kick(peer: int) -> void :
	if not is_host() or not _members.has(peer):
		return

	print("[Net] Kicking %s" % member_name(peer))
	_kicked[peer] = true
	send_to(peer, PackedByteArray([Msg.KICK]))
	if transport != null and transport.has_method("kick_peer"):
		transport.call("kick_peer", peer)
	if EOSManager:
		EOSManager.unregister_peer(peer)
	_peer_lost(peer, "kicked")


## Bloque définitivement un joueur (user://blocked_players.json), lui notifie le blocage et l'expulse.
func block_and_kick(peer: int) -> void :
	if not is_host() or not _members.has(peer):
		return
	var pname: String = member_name(peer)
	var uid: String = EOSManager.get_peer_uid(peer) if EOSManager else ("peer_%d" % peer)
	if EOSManager:
		EOSManager.block_player(uid, pname)
	_kicked[peer] = true
	_tx(peer, CH_EVENTS, PackedByteArray([Msg.REJECT, Reject.BLOCKED]), true)
	send_to(peer, PackedByteArray([Msg.KICK]))
	if transport != null and transport.has_method("kick_peer"):
		transport.call("kick_peer", peer)
	if EOSManager:
		EOSManager.unregister_peer(peer)
	_peer_lost(peer, "blocked")



func can_rejoin() -> bool:
	return _rejoin_lobby != 0 and not is_active() and is_available()


func rejoin() -> void :
	if can_rejoin():
		join_lobby(_rejoin_lobby)



func take_menu_popup() -> String:
	var text: = tr(menu_popup_key).replace("{name}", menu_popup_name) if menu_popup_key != "" else ""
	menu_popup_key = ""
	menu_popup_name = ""
	return text


func join_lobby(target: int) -> void :
	if not is_available() or target == 0:
		return

	if is_active():
		if lobby_id == target:
			return

		leave("switch")

	_clear_notice()
	_rejoin_lobby = 0
	_rejoin_name = ""
	role = Role.GUEST
	lobby_id = 0
	transport.join_lobby(target)
	_update_joinable()
	lobby_state_changed.emit()




func leave(reason: String = "left") -> void :
	if not is_active():
		return

	if (is_host() and not _members.is_empty()) or (is_guest() and peer_id != 0):
		_send_event(PackedByteArray([Msg.BYE]))

	transport.leave_lobby()
	_reset_state()
	session_ended.emit(reason)
	_update_joinable()
	lobby_state_changed.emit()





func host_start_run(reload: = false) -> void :
	if not (is_host() and connected):
		return

	_run_done = false
	_launching = true
	_join_up.clear()
	_clear_away()
	_update_joinable()

	var info: = {
		"rules": RunRules.get_save_data(), 
		"phase": int(GameProgression.current_phase), 
		"sandbox": bool(GameState.sandbox_mode), 
		"loaded": reload or bool(SaveManager.should_load_on_ready), 
		"reload": reload, 
		"save_size": 0, 
		"save_chunks": 0, 
	}

	_out_chunks.clear()
	_out_index = 0
	_out_accum = SAVE_CHUNK_INTERVAL

	if info["loaded"]:
		var raw: = _read_host_save()

		if raw.is_empty():
			push_warning("[Net] Host save unreadable — the guest starts a fresh run.")
			info["loaded"] = false
		else:
			var z: = raw.compress(FileAccess.COMPRESSION_ZSTD)
			info["save_size"] = raw.size()

			for offset in range(0, z.size(), SAVE_CHUNK_SIZE):
				_out_chunks.append(z.slice(offset, offset + SAVE_CHUNK_SIZE))

			info["save_chunks"] = _out_chunks.size()
			print("[Net] Sending save: %d KB → %d KB in %d chunks" % [raw.size() / 1024, z.size() / 1024, _out_chunks.size()])

	var p: = PackedByteArray([Msg.RUN_START])
	p.append_array(var_to_bytes(info))
	_send_event(p)





func coop_reload_allowed() -> bool:
	if is_guest():
		if not _reload_ready:
			return false

		_reload_ready = false
		_reloading = true
		return true

	if not (is_host() and GameState.sandbox_mode and bool(SaveManager.get("phase_jump_active"))):
		return false

	_reloading = true

	if connected:
		var nw = get_node_or_null("/root/NetWorld")

		if nw and nw.has_method("prepare_reload"):
			nw.prepare_reload()

		host_start_run(true)

	return true




func register_handler(kind: int, handler: Callable) -> void :
	assert (kind >= FIRST_MODULE_MSG and kind <= 255, "[Net] Module kinds start at %d" % FIRST_MODULE_MSG)
	_handlers[kind] = handler



func send_reliable(data: PackedByteArray) -> void :
	if connected:
		_send_event(data)




func send_unreliable(data: PackedByteArray) -> void :
	if connected:
		_broadcast(CH_WORLD, data, false)




func send_to(peer: int, data: PackedByteArray, reliable: = true) -> void :
	if not connected or not (_members.has(peer) if is_host() else peer == peer_id):
		return

	_tx(peer, CH_EVENTS if reliable else CH_WORLD, data, reliable)





func relay(origin: int, data: PackedByteArray, reliable: = true, channel: = -1) -> void :
	if not (is_host() and _members.has(origin)) or data.is_empty():
		return

	var wrapped: = _wrap(origin, data)
	var ch: = channel if channel >= 0 else (CH_EVENTS if reliable else CH_WORLD)

	for id in _members:
		if id != origin:
			_tx(id, ch, wrapped, reliable)




func send_as(origin: int, to: int, data: PackedByteArray, reliable: = true) -> void :
	if not (is_host() and _members.has(to)) or data.is_empty():
		return

	var out: = data if origin == 0 else _wrap(origin, data)
	_tx(to, CH_EVENTS if reliable else CH_WORLD, out, reliable)


func _wrap(origin: int, data: PackedByteArray) -> PackedByteArray:
	var out: = PackedByteArray([Msg.RELAY, member_slot(origin)])
	out.append_array(data)
	return out



func _broadcast(channel: int, data: PackedByteArray, reliable: bool) -> void :
	if is_host():
		for id in _members:
			_tx(id, channel, data, reliable)
	elif peer_id != 0:
		_tx(peer_id, channel, data, reliable)


func _reset_state() -> void :
	role = Role.NONE
	lobby_id = 0
	peer_id = 0
	peer_name = ""
	connected = false
	rtt_ms = 0.0
	_rtt_samples.clear()
	local_slot = 0
	_launching = false
	_join_up.clear()
	_kicked.clear()
	_roster_sig = 0
	_join_map = PackedByteArray()
	_join_map_size = 0
	_open_invite_on_create = false
	_following_host = false
	_reloading = false
	_reload_ready = false
	_run_done = false
	_pending_run = {}
	_out_chunks.clear()
	_in_info = {}
	_in_data = PackedByteArray()
	_free_puppet()
	_members.clear()






func _on_lobby_created(new_lobby_id: int) -> void :
	if role != Role.HOST or lobby_id != 0:
		return

	if new_lobby_id == 0:
		_reset_state()
		_set_notice("COOP_ERR_CREATE_FAILED")
		return

	lobby_id = new_lobby_id

	if _open_invite_on_create:
		_open_invite_on_create = false
		invite_friend()

	_update_joinable()
	lobby_state_changed.emit()


func _on_lobby_joined(joined_id: int, host_id: int) -> void :
	if role != Role.GUEST or lobby_id != 0:
		return

	if joined_id == 0 or host_id == 0:
		var key: String = transport.join_error_key()
		_fail_join(key if key != "" else "COOP_ERR_JOIN_FAILED")
		return

	lobby_id = joined_id
	peer_id = host_id
	peer_name = transport.peer_name(host_id)
	_last_heard_ms = Time.get_ticks_msec()
	_hello_ms = _last_heard_ms
	_send_hello()
	_update_joinable()
	lobby_state_changed.emit()




func _on_member_left(member: int) -> void :
	if member == 0:
		return

	if is_host() and _members.has(member):
		_peer_lost(member)
	elif is_guest() and member == peer_id:
		_host_lost("gone")



func _on_invite_accepted(target_lobby: int) -> void :
	if target_lobby == lobby_id:
		return

	if not _is_on_main_menu():
		_pending_join_lobby = target_lobby
		_hud_notice("COOP_JOIN_FROM_MENU")
		return

	join_lobby(target_lobby)






func _process(delta: float) -> void :
	if transport == null:
		return

	transport.tick()
	_track_scene()
	_track_run_end()

	if _is_on_main_menu():
		_run_done = false

		if not _pending_run.is_empty():
			var info: = _pending_run
			_pending_run = {}
			run_start_received.emit.call_deferred(info)

		if _pending_join_lobby == 0:
			_pending_join_lobby = transport.take_launch_lobby()

		if _pending_join_lobby != 0:
			var target: = _pending_join_lobby
			_pending_join_lobby = 0
			join_lobby(target)

	if not is_active():
		return

	for channel in READ_CHANNELS:
		_read_channel(channel)

		if not is_active():
			return

	if is_guest() and lobby_id != 0 and not connected and Time.get_ticks_msec() - _hello_ms >= HELLO_RETRY_MS:
		_hello_ms = Time.get_ticks_msec()
		_send_hello()

	_check_timeout()

	if connected:
		_tick_save_upload(delta)
		_tick_ping(delta)
		_tick_player(delta)
		_tick_roster(delta)
		_sync_puppet()




func _track_scene() -> void :
	var now_in_world: = _is_in_world()

	if now_in_world == _in_world:
		return

	_in_world = now_in_world
	if is_host() and transport != null and transport.has_method("set_in_game"):
		transport.call("set_in_game", now_in_world)

	if now_in_world:
		_reloading = false
		_launching = false
		_secret_seen_at_entry = GameState.get("secret_ending_seen") == true
		_update_joinable()

		if _return_on_arrival:
			_return_on_arrival = false
			_following_host = is_guest()
			get_tree().create_timer(RETURN_DELAY, true).timeout.connect(_go_to_main_menu)

		return


	if _reloading:
		_free_puppet()
		return

	_launching = false
	_join_up.clear()
	_join_map = PackedByteArray()

	for id in _members:
		_members[id]["joining"] = false

	_clear_away()
	_update_joinable.call_deferred()

	if _run_done:
		_following_host = false
		_free_puppet()
		_delete_guest_save()
		return

	if is_host() and connected:
		_out_chunks.clear()
		_send_event(PackedByteArray([Msg.RETURN_TO_MENU]))
	elif is_guest() and not _following_host:
		leave("left")

	_following_host = false
	_free_puppet()
	_delete_guest_save()



func _track_run_end() -> void :
	if _run_done or not _in_world or not is_active():
		return

	if RunRules.get("run_over") == true or GameProgression.get("ending_active") == true\
	or (GameState.get("secret_ending_seen") == true and not _secret_seen_at_entry):
		_run_done = true


func _check_timeout() -> void :
	if lobby_id == 0:
		return

	var now: = Time.get_ticks_msec()

	if is_host():
		for id in _members.keys():
			if now - int(_members[id]["heard"]) > PEER_TIMEOUT_MS:
				_peer_lost(id, "lost")

		return

	if now - _last_heard_ms <= PEER_TIMEOUT_MS:
		return

	if is_guest():
		if connected:
			_host_lost("lost")
		else:
			print("[Net] join failed: no answer from the host (%d) in %d s — check that both run the same game and build" % [peer_id, PEER_TIMEOUT_MS / 1000])
			_fail_join("COOP_ERR_JOIN_FAILED")






func _read_channel(channel: int) -> void :
	for m in transport.receive(channel, MAX_MESSAGES_PER_READ):
		var data: PackedByteArray = m["data"]

		if not data.is_empty():
			stat_rx_bytes[channel] += data.size()
			stat_rx_packets[channel] += 1
			stat_kind_rx[data[0]] += data.size()

		_handle(int(m["from"]), data)

		if not is_active():
			return


func _handle(sender: int, p: PackedByteArray) -> void :
	var kind: int = p[0]

	if kind == Msg.HELLO:
		_on_hello(sender, p)
		return


	if is_host():
		if not _members.has(sender):
			return

		_members[sender]["heard"] = Time.get_ticks_msec()
		_last_heard_ms = _members[sender]["heard"]
	elif sender != peer_id:
		return
	else:
		_last_heard_ms = Time.get_ticks_msec()

	if kind == Msg.RELAY:
		if is_guest():
			_on_relay(p)

		return

	if kind >= FIRST_MODULE_MSG:
		if connected and _handlers.has(kind):
			_handlers[kind].call(sender, p)

		return

	match kind:
		Msg.WELCOME:
			_on_welcome(p)

		Msg.REJECT:
			_on_reject(p)

		Msg.ROSTER:
			_on_roster(p)

		Msg.RUN_START:
			_on_run_start(p)

		Msg.RUN_CHUNK:
			_on_run_chunk(p)

		Msg.RETURN_TO_MENU:
			_on_return_to_menu()

		Msg.BYE:
			if is_host():
				_peer_lost(sender)
			else:
				_host_lost("bye")

		Msg.KICK:
			if is_guest():
				_host_lost("kicked")

		Msg.PING:
			_send_pong(sender, p)

		Msg.PONG:
			_on_pong(sender, p)

		Msg.PLAYER_STATE:
			_on_player_state(sender, p)




func _on_relay(p: PackedByteArray) -> void :
	if p.size() < 3 or not connected:
		return

	var origin: = 0

	for id in _members:
		if int(_members[id]["slot"]) == p[1] and id != peer_id:
			origin = id
			break

	if origin == 0:
		return

	var inner: = p.slice(2)
	var kind: int = inner[0]

	if kind == Msg.PLAYER_STATE:
		_on_player_state(origin, inner)
	elif kind >= FIRST_MODULE_MSG and _handlers.has(kind):
		_handlers[kind].call(origin, inner)


func _on_hello(sender: int, p: PackedByteArray) -> void :
	if not is_host() or lobby_id == 0 or not transport.is_member(sender) or p.size() < 3:
		return

	if _members.has(sender):
		if Time.get_ticks_msec() - int(_members[sender]["joined_ms"]) < REHELLO_MS:
			return


		print("[Net] %s is back: their old session goes" % member_name(sender))
		_peer_lost(sender, "")

	var protocol: = p.decode_u16(1)
	var vlen: int = p[3] if p.size() > 3 else 0
	var version: = p.slice(4, 4 + vlen).get_string_from_utf8() if protocol == PROTOCOL_VERSION else ""
	var raw_tail: String = p.slice(4 + vlen).get_string_from_utf8()
	var tail_parts := raw_tail.split("\t", true, 1)
	var sent_name_str: String = tail_parts[0] if tail_parts.size() > 0 else ""
	var sent_uid: String = tail_parts[1].strip_edges() if tail_parts.size() > 1 else ("peer_%d" % sender)
	var reason: = 0

	if protocol != PROTOCOL_VERSION or version != _build_version():
		reason = Reject.VERSION
	elif EOSManager and EOSManager.is_player_blocked(sent_uid):
		reason = Reject.BLOCKED
	elif _kicked.has(sender):
		reason = Reject.KICKED
	elif is_full():
		reason = Reject.FULL
	else:
		reason = _join_refusal()


	var join: = {}

	if reason == 0 and _in_world:
		join = _prepare_join()

		if join.is_empty():
			reason = Reject.BUSY

	if reason != 0:
		_tx(sender, CH_EVENTS, PackedByteArray([Msg.REJECT, reason]), true)
		if reason == Reject.BLOCKED and transport != null and transport.has_method("kick_peer"):
			transport.call("kick_peer", sender)
		return

	var first: = _members.is_empty()
	_members[sender] = _new_member(_free_slot(), transport.peer_name(sender))
	_members[sender]["heard"] = Time.get_ticks_msec()
	_members[sender]["joining"] = not join.is_empty()
	_take_peer_name(sent_name_str.to_utf8_buffer(), sender)
	if EOSManager:
		EOSManager.register_peer(sender, sent_uid, member_name(sender))
	connected = true
	_clear_notice()
	_update_joinable()
	var welcome: = PackedByteArray([Msg.WELCOME, member_slot(sender)])
	welcome.append_array(_local_name_bytes())
	send_to(sender, welcome)
	_send_roster()

	if first:
		session_started.emit()

	if not join.is_empty():
		_start_join(sender, join)

	_update_joinable()
	lobby_state_changed.emit()



func _join_refusal() -> int:
	if _launching or _reloading:
		return Reject.BUSY

	if not _in_world:
		return 0

	var nw = get_node_or_null("/root/NetWorld")

	if _run_done or RunRules.get("run_over") == true or GameProgression.get("ending_active") == true\
	or SaveManager.save_locked or SaveManager.is_loading or SaveManager.get("phase_jump_active") == true\
	or not GameState.is_game_started or nw == null or not nw.has_method("accepts_join") or not nw.accepts_join():
		return Reject.BUSY

	return 0





func _prepare_join() -> Dictionary:
	var nw = get_node_or_null("/root/NetWorld")

	if nw == null or not nw.has_method("join_map"):
		return {}

	var map: Dictionary = nw.join_map()
	var raw: = _write_join_save()

	if raw.is_empty():
		push_warning("[Net] Could not write the joining guest's save.")
		return {}

	var z: = raw.compress(FileAccess.COMPRESSION_ZSTD)
	var chunks: Array = []

	for offset in range(0, z.size(), SAVE_CHUNK_SIZE):
		chunks.append(z.slice(offset, offset + SAVE_CHUNK_SIZE))

	var info: = {
		"rules": RunRules.get_save_data(), 
		"phase": int(GameProgression.current_phase), 
		"sandbox": bool(GameState.sandbox_mode), 
		"loaded": true, 
		"reload": false, 
		"join": true, 
		"save_size": raw.size(), 
		"save_chunks": chunks.size(), 
	}

	var mb: = var_to_bytes(map)
	var mz: = mb.compress(FileAccess.COMPRESSION_ZSTD)

	if mb.size() <= MAX_JOIN_MAP and mz.size() <= MAX_JOIN_MAP_SENT:
		info["join_map"] = mz
		info["join_map_size"] = mb.size()
	else:
		push_warning("[Net] Join map too big (%d KB): the newcomer's snapshot rebuilds everything." % (mz.size() / 1024))

	print("[Net] Join mid-run: save %d KB → %d KB in %d chunks, map %d KB" % [raw.size() / 1024, z.size() / 1024, chunks.size(), mz.size() / 1024])
	return {"info": info, "chunks": chunks}




func _write_join_save() -> PackedByteArray:
	var keep: String = SaveManager.active_save_path
	SaveManager.active_save_path = JOIN_SAVE_PATH
	var ok: bool = SaveManager.save_game(true)
	SaveManager.active_save_path = keep
	var raw: = PackedByteArray()

	if ok:
		var text: String = SaveManager._read_save_string(JOIN_SAVE_PATH)

		if text.begins_with("{"):
			raw = text.to_utf8_buffer()

	for path in [JOIN_SAVE_PATH, JOIN_SAVE_PATH + ".bak", JOIN_SAVE_PATH + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

	return raw



func _start_join(peer: int, join: Dictionary) -> void :
	var p: = PackedByteArray([Msg.RUN_START])
	p.append_array(var_to_bytes(join["info"]))
	send_to(peer, p)
	_join_up[peer] = {"chunks": join["chunks"], "i": 0, "acc": SAVE_CHUNK_INTERVAL}

	if _in_world:
		_hud_notice("COOP_PEER_JOINING", member_name(peer))



func member_synced(peer: int) -> void :
	if not (is_host() and _members.has(peer) and bool(_members[peer]["joining"])):
		return

	_members[peer]["joining"] = false
	_hud_notice("COOP_PEER_JOINED", member_name(peer))
	_send_roster()
	_update_joinable()
	lobby_state_changed.emit()


func _new_member(slot: int, member_name: String) -> Dictionary:
	return {"slot": slot, "name": member_name, "flags": 0, "flags_ms": -100000, 
		"heard": Time.get_ticks_msec(), "rtt": 0.0, "samples": [], "away": false, 
		"joined_ms": Time.get_ticks_msec(), "joining": false}



func _free_slot() -> int:
	for slot in range(1, MAX_MEMBERS):
		var taken: = false

		for id in _members:
			if int(_members[id]["slot"]) == slot:
				taken = true
				break

		if not taken:
			return slot

	return MAX_MEMBERS



func _send_roster() -> void :
	if not is_host() or _members.is_empty():
		return

	var list: Array = []

	for id in _members:

		list.append([int(_members[id]["slot"]), int(id), String(_members[id]["name"]), 
			roundi(float(_members[id]["rtt"])), 1 if bool(_members[id]["joining"]) else 0])

	var p: = PackedByteArray([Msg.ROSTER])
	p.append_array(var_to_bytes(list))
	_send_event(p)
	_roster_sig = _roster_signature()
	_refresh_summary()




func _roster_signature() -> int:
	var h: = 17

	for id in _members:
		h = hash([h, int(id), roundi(float(_members[id]["rtt"]) / 10.0), bool(_members[id]["joining"])])

	return h


func _tick_roster(delta: float) -> void :
	if not is_host() or _members.is_empty():
		return

	_roster_accum += delta

	if _roster_accum < ROSTER_POLL_S:
		return

	_roster_accum = 0.0

	if _roster_signature() != _roster_sig:
		_send_roster()
		_update_joinable()
	lobby_state_changed.emit()




func _update_joinable() -> void :
	if is_host() and lobby_id != 0:
		var joinable: bool = not is_full() and not _launching and not _reloading
		transport.set_joinable(joinable)
		if _lan_broadcaster:
			if joinable:
				_lan_broadcaster.start_broadcast()
			else:
				_lan_broadcaster.stop_broadcast()
	elif _lan_broadcaster:
		_lan_broadcaster.stop_broadcast()


func _on_welcome(p: PackedByteArray) -> void :
	if not is_guest() or connected or p.size() < 2:
		return

	local_slot = p[1]
	_members[peer_id] = _new_member(0, peer_name)
	_take_peer_name(p.slice(2), peer_id)
	connected = true
	_clear_notice()
	_rejoin_lobby = 0
	_rejoin_name = ""
	session_started.emit()
	_update_joinable()
	lobby_state_changed.emit()




func _on_roster(p: PackedByteArray) -> void :
	if not is_guest() or not connected or p.size() < 2:
		return

	var list = bytes_to_var(p.slice(1))

	if not (list is Array):
		return

	var keep: = {peer_id: true}

	for e in list:
		if not (e is Array) or e.size() < 3:
			continue

		var slot: = int(e[0])
		var id: = int(e[1])

		if slot <= 0 or slot >= MAX_MEMBERS or slot == local_slot or id == 0 or id == peer_id:
			continue

		var shown: = _clean_name(str(e[2]))
		var joining: bool = e.size() >= 5 and int(e[4]) != 0
		keep[id] = true
		var fresh: = not _members.has(id)

		if _members.has(id):
			_members[id]["slot"] = slot
		else:
			_members[id] = _new_member(slot, "")

		if shown != "" and shown != member_name(id):
			_members[id]["name"] = shown
			_rename_puppet(id)

		if e.size() >= 5:
			_members[id]["rtt"] = clampf(float(e[3]), 0.0, 60000.0)


		if _in_world and fresh and joining:
			_hud_notice("COOP_PEER_JOINING", member_name(id))
		elif _in_world and not fresh and not joining and bool(_members[id]["joining"]):
			_hud_notice("COOP_PEER_JOINED", member_name(id))

		_members[id]["joining"] = joining

	for id in _members.keys():
		if not keep.has(id):
			if _in_world and not _run_done:
				_hud_notice("COOP_PEER_LEFT", member_name(id))

			_drop_member(id)

	_update_joinable()
	lobby_state_changed.emit()



func _drop_member(id: int) -> void :
	_free_puppet(id)
	_members.erase(id)
	_refresh_summary()
	peer_left.emit(id)



func _refresh_summary() -> void :
	if is_host():
		var ids: = _members.keys()
		ids.sort_custom( func(a, b): return member_slot(a) < member_slot(b))
		var names: = PackedStringArray()

		for id in ids:
			names.append(member_name(id))

		peer_name = ", ".join(names)
		peer_id = int(ids[0]) if not ids.is_empty() else 0
	elif _members.has(peer_id):
		peer_name = member_name(peer_id)


func _on_reject(p: PackedByteArray) -> void :
	if not is_guest():
		return

	var reason: int = p[1] if p.size() > 1 else 0

	match reason:
		Reject.VERSION:
			_fail_join("COOP_ERR_VERSION")
		Reject.IN_RUN:
			_fail_join("COOP_ERR_IN_RUN")
		Reject.FULL:
			_fail_join("COOP_ERR_FULL")
		Reject.BUSY:
			_fail_join("COOP_ERR_BUSY")
		Reject.KICKED:
			if EOSManager:
				EOSManager.last_kick_message = "Vous avez été exclu de la partie par l'hôte."
				EOSManager.kicked_or_blocked_notice.emit(EOSManager.last_kick_message)
			_fail_join("COOP_ERR_KICKED")
		Reject.BLOCKED:
			if EOSManager:
				EOSManager.last_kick_message = "Vous avez été bloqué par l'hôte de cette partie."
				EOSManager.kicked_or_blocked_notice.emit(EOSManager.last_kick_message)
			_fail_join("COOP_ERR_KICKED")
		_:
			_fail_join("COOP_ERR_JOIN_FAILED")


func _on_run_start(p: PackedByteArray) -> void :
	if not is_guest() or not connected or p.size() < 2:
		return

	var info = bytes_to_var(p.slice(1))

	if not (info is Dictionary):
		return

	_following_host = false
	_in_data = PackedByteArray()
	_in_next = 0
	info["save_path"] = ""


	_join_map = PackedByteArray()
	_join_map_size = 0
	var jm = info.get("join_map")

	if bool(info.get("join", false)) and jm is PackedByteArray:
		_join_map = jm
		_join_map_size = int(info.get("join_map_size", 0))

	info.erase("join_map")

	var chunks: = int(info.get("save_chunks", 0))
	var size: = int(info.get("save_size", 0))

	if not bool(info.get("loaded", false)) or chunks <= 0:
		info["loaded"] = false
		_in_info = {}
		_deliver_run_start(info)
		return

	if size <= 0 or size > MAX_SAVE_SIZE or chunks * SAVE_CHUNK_SIZE > MAX_SAVE_ZSIZE + SAVE_CHUNK_SIZE:
		push_warning("[Net] Host save refused (size %d, %d chunks)" % [size, chunks])
		leave("bad_save")
		_set_notice("COOP_ERR_JOIN_FAILED")
		return

	_in_info = info
	_update_joinable()
	lobby_state_changed.emit()


func _on_run_chunk(p: PackedByteArray) -> void :
	if not is_guest() or _in_info.is_empty() or p.size() < 4:
		return



	if p.decode_u16(1) != _in_next:
		return

	_in_data.append_array(p.slice(3))
	_in_next += 1

	if _in_data.size() > MAX_SAVE_ZSIZE:
		_abort_save_transfer()
		return

	if _in_next < int(_in_info["save_chunks"]):
		return

	var info: = _in_info
	_in_info = {}

	var raw: = _in_data.decompress(int(info["save_size"]), FileAccess.COMPRESSION_ZSTD)
	_in_data = PackedByteArray()

	if raw.size() != int(info["save_size"]) or not _write_guest_save(raw):
		_abort_save_transfer()
		return

	info["save_path"] = GUEST_SAVE_PATH

	if bool(info.get("reload", false)) and _in_world:
		_reload_world()
		return

	_deliver_run_start(info)




func _deliver_run_start(info: Dictionary) -> void :
	_run_done = false
	_clear_away()

	if _is_on_main_menu():
		run_start_received.emit(info)
	else:
		_pending_run = info




func _reload_world() -> void :
	var nw = get_node_or_null("/root/NetWorld")

	if nw and nw.has_method("prepare_reload"):
		nw.prepare_reload()

	SaveManager.set_active_save_path(GUEST_SAVE_PATH)
	SaveManager.set("phase_jump_active", true)
	SaveManager.set("_phase_jump_respawn", true)
	_reload_ready = true

	if SaveManager.begin_load_reload():
		return

	push_warning("[Net] Co-op reload refused — leaving the session.")
	_reload_ready = false
	_reloading = false
	SaveManager.set("phase_jump_active", false)
	leave("reload_failed")
	_set_notice("COOP_HOST_LEFT")
	_go_to_main_menu()


func _abort_save_transfer() -> void :
	push_warning("[Net] Host save transfer failed.")
	_in_info = {}
	_in_data = PackedByteArray()
	leave("bad_save")
	_set_notice("COOP_ERR_JOIN_FAILED")


func _on_return_to_menu() -> void :
	if not is_guest() or _run_done:
		return

	_in_info = {}
	_join_map = PackedByteArray()

	if _in_world:
		_following_host = true
		_go_to_main_menu()
	elif not _is_on_main_menu():
		_return_on_arrival = true


func _send_pong(sender: int, p: PackedByteArray) -> void :
	if p.size() < 5:
		return

	var reply: = p.duplicate()
	reply.encode_u8(0, Msg.PONG)
	_tx(sender, CH_PLAYER, reply, false)


func _on_pong(sender: int, p: PackedByteArray) -> void :
	if p.size() < 5:
		return

	var sent: = p.decode_u32(1)
	var sample: = float((_now_u32() - sent) & 4294967295)



	if sample >= 10000.0:
		return

	if is_guest():
		rtt_ms = _median_push(_rtt_samples, sample)
		return

	if not _members.has(sender):
		return

	_members[sender]["rtt"] = _median_push(_members[sender]["samples"], sample)
	var worst: = 0.0

	for id in _members:
		worst = maxf(worst, float(_members[id]["rtt"]))

	rtt_ms = worst


func _median_push(samples: Array, sample: float) -> float:
	samples.append(sample)

	if samples.size() > 5:
		samples.pop_front()

	var sorted: = samples.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]




func member_rtt(peer: int) -> float:
	if is_guest() and peer == peer_id:
		return rtt_ms

	return float(_members[peer]["rtt"]) if _members.has(peer) else 0.0




func take_join_map() -> Dictionary:
	var z: = _join_map
	var size: = _join_map_size
	_join_map = PackedByteArray()
	_join_map_size = 0

	if z.is_empty() or size <= 0 or size > MAX_JOIN_MAP:
		return {}

	var raw: = z.decompress(size, FileAccess.COMPRESSION_ZSTD)

	if raw.size() != size:
		return {}

	var map = bytes_to_var(raw)
	return map if map is Dictionary else {}



func _on_player_state(sender: int, p: PackedByteArray) -> void :
	if p.size() < PLAYER_STATE_SIZE or not _members.has(sender) or bool(_members[sender]["away"]):
		return

	var pos: = Vector3(p.decode_float(7), p.decode_float(11), p.decode_float(15))
	var yaw: = p.decode_float(19)
	var pitch: = p.decode_float(23)

	if not pos.is_finite() or not is_finite(yaw) or not is_finite(pitch):
		return

	if is_host():
		relay(sender, p.slice(0, PLAYER_STATE_SIZE), false, CH_PLAYER)

	remote_flags = p.decode_u8(28)
	_members[sender]["flags"] = remote_flags
	_members[sender]["flags_ms"] = Time.get_ticks_msec()
	var puppet: = puppet_of(sender)

	if puppet == null:
		return

	puppet.call("push_state", {
		"seq": p.decode_u16(1), 
		"t": p.decode_u32(3), 
		"pos": pos, 
		"yaw": yaw, 
		"pitch": clampf(pitch, - PI / 2.0, PI / 2.0), 
		"height": p.decode_u8(27) * 0.01, 
		"flags": p.decode_u8(28), 
	})









func _send_hello() -> void :
	var version: = _build_version().to_utf8_buffer().slice(0, 255)
	var p: = PackedByteArray()
	p.resize(4)
	p.encode_u8(0, Msg.HELLO)
	p.encode_u16(1, PROTOCOL_VERSION)
	p.encode_u8(3, version.size())
	p.append_array(version)
	var local_uid: String = EOSManager.get_local_unique_id() if EOSManager else ""
	var name_and_uid: String = _clean_name(transport.local_name() if transport else "") + "\t" + local_uid
	p.append_array(name_and_uid.to_utf8_buffer())
	_send_event(p)


func _local_name_bytes() -> PackedByteArray:
	return _clean_name(transport.local_name() if transport else "").to_utf8_buffer()




static func _clean_name(raw: String) -> String:
	var out: = ""

	for i in raw.length():
		var c: = raw.unicode_at(i)

		if c >= 32 and c != 127 and not (c >= 128 and c < 160) and c != 8232 and c != 8233:
			out += String.chr(c)

	return out.strip_edges().left(NAME_MAX)


func _take_peer_name(sent: PackedByteArray, peer: int) -> void :
	if not _members.has(peer):
		return

	var shown: = _clean_name(sent.get_string_from_utf8())
	_members[peer]["name"] = shown if shown != "" else transport.peer_name(peer)
	_refresh_summary()
	_rename_puppet(peer)


func _rename_puppet(peer: int) -> void :
	var puppet: = puppet_of(peer)

	if puppet and puppet.has_method("set_peer_name"):
		puppet.set_peer_name(member_name(peer))




func _tick_save_upload(delta: float) -> void :
	_tick_join_uploads(delta)

	if _out_index >= _out_chunks.size():
		return

	_out_accum += delta

	if _out_accum < SAVE_CHUNK_INTERVAL:
		return

	_out_accum = 0.0
	var p: = PackedByteArray()
	p.resize(3)
	p.encode_u8(0, Msg.RUN_CHUNK)
	p.encode_u16(1, _out_index)
	p.append_array(_out_chunks[_out_index])
	_send_event(p)
	_out_index += 1

	if _out_index >= _out_chunks.size():
		_out_chunks.clear()
		_out_index = 0



func _tick_join_uploads(delta: float) -> void :
	for peer in _join_up.keys():
		if not _members.has(peer):
			_join_up.erase(peer)
			continue

		var u: Dictionary = _join_up[peer]
		u["acc"] = float(u["acc"]) + delta

		if float(u["acc"]) < SAVE_CHUNK_INTERVAL:
			continue

		u["acc"] = 0.0
		var i: int = u["i"]
		var p: = PackedByteArray()
		p.resize(3)
		p.encode_u8(0, Msg.RUN_CHUNK)
		p.encode_u16(1, i)
		p.append_array(u["chunks"][i])
		send_to(peer, p)
		u["i"] = i + 1

		if int(u["i"]) >= (u["chunks"] as Array).size():
			_join_up.erase(peer)


func _tick_ping(delta: float) -> void :
	_ping_accum += delta

	if _ping_accum < PING_INTERVAL:
		return

	_ping_accum = 0.0
	var p: = PackedByteArray()
	p.resize(5)
	p.encode_u8(0, Msg.PING)
	p.encode_u32(1, _now_u32())
	_broadcast(CH_PLAYER, p, false)


func _tick_player(delta: float) -> void :
	_send_accum += delta

	if _send_accum < PLAYER_SEND_INTERVAL:
		return

	_send_accum = fmod(_send_accum, PLAYER_SEND_INTERVAL)

	if not _in_world:
		return

	var player: = get_tree().get_first_node_in_group("player") as Node3D

	if player:
		_broadcast(CH_PLAYER, _encode_player_state(player), false)





func local_state(player: Node3D) -> Dictionary:
	var center: Vector3 = player.global_position
	var height: = 1.95
	var shape_node = player.get("collision_shape")

	if shape_node is CollisionShape3D:
		center = shape_node.global_position

		if shape_node.shape is CapsuleShape3D:
			height = shape_node.shape.height

	var pitch: = 0.0
	var cam = player.get("main_camera")

	if cam is Node3D:
		pitch = cam.rotation.x

	var flags: = 0
	var torch = player.get("torch_mode")
	var torch_mode: int = int(torch) if torch != null else 0

	match torch_mode:
		1:
			flags |= FLAG_TORCH
		2:
			flags |= FLAG_UV

	if player.get("is_sprinting") == true:
		flags |= FLAG_SPRINT

	if player.get("is_crouching") == true or player.get("is_sliding") == true:
		flags |= FLAG_CROUCH

	if player.get("is_sliding") == true:
		flags |= FLAG_SLIDE

	if player is CharacterBody3D and not (player as CharacterBody3D).is_on_floor():
		flags |= FLAG_AIR

	if player.get("is_air_diving") == true:
		flags |= FLAG_DIVE

	return {"pos": center, "yaw": player.global_rotation.y, "pitch": pitch, "height": height, "flags": flags}




func _encode_player_state(player: Node3D) -> PackedByteArray:
	var st: = local_state(player)
	var center: Vector3 = st["pos"]
	var height: float = st["height"]
	var pitch: float = st["pitch"]
	var flags: int = st["flags"]
	var lift = get_tree().get_first_node_in_group("security_elevator")

	if lift and lift.get("player_inside") == true:
		flags |= FLAG_ELEVATOR

	_state_seq = (_state_seq + 1) & 65535

	var p: = PackedByteArray()
	p.resize(PLAYER_STATE_SIZE)
	p.encode_u8(0, Msg.PLAYER_STATE)
	p.encode_u16(1, _state_seq)
	p.encode_u32(3, _now_u32())
	p.encode_float(7, center.x)
	p.encode_float(11, center.y)
	p.encode_float(15, center.z)
	p.encode_float(19, player.global_rotation.y)
	p.encode_float(23, pitch)
	p.encode_u8(27, clampi(roundi(height * 100.0), 0, 255))
	p.encode_u8(28, flags)
	return p



func _send_event(data: PackedByteArray) -> void :
	_broadcast(CH_EVENTS, data, true)











func _peer_lost(peer: int, why: String = "left") -> void :
	if not _members.has(peer):
		return

	var who: = member_name(peer)
	var key: String = {"left": "COOP_PEER_LEFT", "lost": "COOP_LINK_LOST", "kicked": "COOP_PEER_KICKED"}.get(why, "")

	if key == "":
		pass
	elif _in_world:
		_hud_notice(key, who)
	else:
		_set_notice(key, who)

	_join_up.erase(peer)
	_drop_member(peer)

	if _members.is_empty():
		connected = false
		peer_id = 0
		peer_name = ""
		_out_chunks.clear()
		session_ended.emit("peer_left")
	else:
		_send_roster()

	_update_joinable()
	_update_joinable()
	lobby_state_changed.emit()






func _host_lost(why: String = "bye") -> void :
	var was_in_world: = _in_world
	var run_done: = _run_done
	var host: = peer_name
	var lobby: = lobby_id
	leave("kicked" if why == "kicked" else "host_left")
	var key: String = {"bye": "COOP_HOST_ENDED", "gone": "COOP_HOST_ENDED", "lost": "COOP_LINK_LOST", "kicked": "COOP_KICKED"}.get(why, "COOP_HOST_LEFT")
	_set_notice(key, host)
	menu_popup_key = key
	menu_popup_name = host

	if why == "lost":
		_rejoin_lobby = lobby
		_rejoin_name = host

	if run_done:
		return

	if was_in_world:
		_go_to_main_menu()
	elif not _is_on_main_menu():
		_return_on_arrival = true


func _fail_join(key: String) -> void :
	print("[Net] join failed: %s" % key)
	leave("join_failed")
	_set_notice(key)



func _go_to_main_menu() -> void :
	if not _is_in_world():
		return

	var pause_menu: = get_tree().get_first_node_in_group("PauseMenu")

	if pause_menu and pause_menu.has_method("_return_to_main_menu"):
		pause_menu.call("_return_to_main_menu")
	else:
		get_tree().paused = false
		get_tree().change_scene_to_file(MAIN_MENU_SCENE)







func _sync_puppet() -> void :
	if not _in_world or _puppet_failed or _run_done:
		return

	var scene: = get_tree().current_scene

	if scene == null:
		return

	for id in _members:
		if bool(_members[id]["away"]) or puppet_of(id) != null:
			continue

		if _puppet_scene == null:
			_puppet_scene = load(REMOTE_PLAYER_SCENE) as PackedScene

			if _puppet_scene == null:
				_puppet_failed = true
				push_error("[Net] Remote player scene missing: %s" % REMOTE_PLAYER_SCENE)
				return

		var puppet = _puppet_scene.instantiate()
		puppet.set("peer_name", member_name(id))
		puppet.set("peer_color", member_color(id))
		scene.add_child(puppet)
		_puppets[id] = puppet



func _free_puppet(peer: int = 0) -> void :
	for id in _puppets.keys():
		if peer != 0 and id != peer:
			continue

		var p = _puppets[id]

		if is_instance_valid(p):
			p.queue_free()

		_puppets.erase(id)








func _read_host_save() -> PackedByteArray:
	for path in [SaveManager.active_save_path, SaveManager.active_save_path + ".bak"]:
		if not FileAccess.file_exists(path):
			continue

		var text: String = SaveManager._read_save_string(path)

		if text.begins_with("{"):
			return text.to_utf8_buffer()

	return PackedByteArray()




func _write_guest_save(raw: PackedByteArray) -> bool:
	var text: = raw.get_string_from_utf8()

	if typeof(JSON.parse_string(text)) != TYPE_DICTIONARY:
		return false

	_delete_guest_save()
	var f: FileAccess

	if SaveManager.IS_ENCRYPTED:
		f = FileAccess.open_encrypted_with_pass(GUEST_SAVE_PATH, FileAccess.WRITE, SaveManager.SAVE_PASSWORD)
	else:
		f = FileAccess.open(GUEST_SAVE_PATH, FileAccess.WRITE)

	if f == null:
		return false

	f.store_string(text)
	f.close()
	return true


func _delete_guest_save() -> void :
	for p in [GUEST_SAVE_PATH, GUEST_SAVE_PATH + ".bak", GUEST_SAVE_PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)






func _is_in_world() -> bool:
	return is_instance_valid(get_tree().get_first_node_in_group("player"))


func _is_on_main_menu() -> bool:
	return is_instance_valid(get_tree().get_first_node_in_group("MainMenu"))


func _build_version() -> String:
	var v: = String(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	return v + ("-demo" if GameState.IS_DEMO else "")


func _now_u32() -> int:
	return Time.get_ticks_msec() & 4294967295


func _set_notice(key: String, who: String = "") -> void :
	notice_key = key
	notice_name = who
	_update_joinable()
	lobby_state_changed.emit()


func _clear_notice() -> void :
	notice_key = ""
	notice_name = ""


func _hud_notice(key: String, who: String = "") -> void :
	var hud: = get_tree().get_first_node_in_group("HUD")

	if hud and hud.has_method("show_notification_message"):
		hud.show_notification_message(tr(key).replace("{name}", who))
