extends "res://scripts/net/net_transport.gd"

const TextSanitizer := preload("res://scripts/net/text_sanitizer.gd")

# ==============================================================================
# EOSTransport.gd — Transport En Ligne P2P + Lobbies + Vocal RTC via EOSG
# Respecte exactement l'interface NetTransport de Project P.I.T.T. :
#   - 100% compatible avec Net / NetWorld (zéro modification du gameplay coop !)
#   - Relais P2P automatique EOS (fonctionne en 4G/5G et derrière tout NAT)
#   - Lobbies 4 joueurs max avec salon vocal RTC (enable_rtc_room = true)
#   - Recherche de lobbies publics & connexion par code de salle court
# ==============================================================================

const SOCKET_NAME: String = "PITT_COOP"
const BUCKET_ID: String = "PITT_NATIVE_V1"

var _eos: Object = null
var _lobby_id_str: String = ""
var _lobby_id_int: int = 0
var _host_puid: String = ""
var _is_host: bool = false
var _local_name: String = "Worker"
var _puid_to_peer: Dictionary = {}   # String PUID -> int peer_id (1 = hôte, 2..N = clients)
var _peer_to_puid: Dictionary = {}   # int peer_id -> String PUID
var _peer_names: Dictionary = {}     # int peer_id -> String
var _next_peer_id: int = 2
var _incoming: Array = [[], [], []]  # 3 canaux compatibles NetTransport


func _ready() -> void :
	_eos = EOSManager._eos if EOSManager else null
	_load_saved_name()


func _load_saved_name() -> void :
	var cfg := ConfigFile.new()
	if cfg.load("user://lan_profile.cfg") == OK:
		var saved := String(cfg.get_value("lan", "nickname", "")).strip_edges()
		if saved != "":
			_local_name = TextSanitizer.sanitize_fallback(saved, "Worker")
			return
	_local_name = "Worker"


func set_local_name(nick: String) -> void :
	var clean := TextSanitizer.sanitize_fallback(nick, "Worker")
	_local_name = clean
	var cfg := ConfigFile.new()
	cfg.load("user://lan_profile.cfg")
	cfg.set_value("lan", "nickname", clean)
	cfg.save("user://lan_profile.cfg")


func is_available() -> bool:
	return EOSManager != null and EOSManager.is_eos_plugin_installed() and EOSManager.is_eos_configured()


func supports_invite_ui() -> bool:
	return false


func local_id() -> int:
	return 1 if _is_host else int(_puid_to_peer.get(EOSManager.local_puid if EOSManager else "", 2))


func local_name() -> String:
	return _local_name


func peer_name(peer: int) -> String:
	return String(_peer_names.get(peer, "Player %d" % peer))


func is_member(peer: int) -> bool:
	return _peer_to_puid.has(peer)


## Crée un lobby EOS public/privé limité à 4 joueurs avec salon vocal RTC activé.
func create_lobby(max_members: int) -> void :
	leave_lobby()
	if not EOSManager or not EOSManager.ensure_eos_ready(_local_name):
		lobby_created.emit.call_deferred(0)
		return
	_eos = EOSManager._eos
	_is_host = true
	_next_peer_id = 2
	var cap := clampi(max_members, 2, EOSManager.MAX_PLAYERS)
	var room_code := EOSManager.generate_room_code()
	EOSManager.current_room_code = room_code
	var room_name := EOSManager.current_room_name
	if room_name == "":
		room_name = "Partie de %s" % _local_name

	if _eos != null and _eos.has_method("lobby_interface_create_lobby"):
		if _eos.has_signal("lobby_interface_create_lobby_callback") and not _eos.is_connected("lobby_interface_create_lobby_callback", _on_eos_lobby_created):
			_eos.connect("lobby_interface_create_lobby_callback", _on_eos_lobby_created)
		_eos.call("lobby_interface_create_lobby", {
			"local_user_id": EOSManager.local_puid,
			"max_lobby_members": cap,
			"permission_level": 0, # EOS_LPL_PUBLICADVERTISED
			"bucket_id": BUCKET_ID,
			"enable_rtc_room": true,
			"allow_invites": true,
			"presence_enabled": false,
		})
	else:
		lobby_created.emit.call_deferred(0)


func _on_eos_lobby_created(data: Dictionary) -> void :
	if int(data.get("result_code", -1)) != 0:
		lobby_created.emit(0)
		return
	_lobby_id_str = String(data.get("lobby_id", ""))
	_lobby_id_int = absi(_lobby_id_str.hash())
	if _lobby_id_int == 0:
		_lobby_id_int = 1
	_host_puid = EOSManager.local_puid
	_puid_to_peer[_host_puid] = 1
	_peer_to_puid[1] = _host_puid
	_peer_names[1] = _local_name
	EOSManager.register_peer(1, _host_puid, _local_name)
	_publish_lobby_attributes()
	EOSManager.start_voice_session(_lobby_id_str)
	lobby_created.emit(_lobby_id_int)


func _publish_lobby_attributes() -> void :
	if _eos == null or _lobby_id_str == "":
		return
	if _eos.has_method("lobby_interface_update_lobby_modification"):
		_eos.call("lobby_interface_update_lobby_modification", {
			"lobby_id": _lobby_id_str,
			"local_user_id": EOSManager.local_puid,
			"attributes": {
				"ROOM_NAME": EOSManager.current_room_name,
				"ROOM_CODE": EOSManager.current_room_code,
				"HOST_NAME": _local_name,
				"GAME_VER": String(ProjectSettings.get_setting("application/config/version", "1.2.2")),
			},
		})


## Recherche les lobbies publics non pleins ou par code de salle exact.
func search_lobbies(room_code_filter: String = "") -> void :
	if not EOSManager or not EOSManager.ensure_eos_ready(_local_name):
		if EOSManager:
			EOSManager.online_lobbies_updated.emit([])
		return
	_eos = EOSManager._eos
	if _eos == null or not _eos.has_method("lobby_interface_create_lobby_search"):
		EOSManager.online_lobbies_updated.emit([])
		return
	if _eos.has_signal("lobby_search_find_callback") and not _eos.is_connected("lobby_search_find_callback", _on_eos_search_results):
		_eos.connect("lobby_search_find_callback", _on_eos_search_results)
	var params := {
		"bucket_id": BUCKET_ID,
		"max_results": 25,
	}
	if room_code_filter.strip_edges() != "":
		params["ROOM_CODE"] = room_code_filter.strip_edges().to_upper()
	_eos.call("lobby_interface_create_lobby_search", params)


func _on_eos_search_results(data: Dictionary) -> void :
	var out: Array = []
	var raw_list: Variant = data.get("lobbies", [])
	if raw_list is Array:
		for item in raw_list:
			if item is Dictionary:
				var cur: int = int(item.get("current_members", 1))
				var cap: int = int(item.get("max_members", EOSManager.MAX_PLAYERS))
				if cur < cap:
					out.append({
						"lobby_id": String(item.get("lobby_id", "")),
						"name": TextSanitizer.sanitize_fallback(String(item.get("ROOM_NAME", "Partie EOS")), "Partie EOS"),
						"host": TextSanitizer.sanitize_fallback(String(item.get("HOST_NAME", "Host")), "Host"),
						"code": String(item.get("ROOM_CODE", "")),
						"players": cur,
						"max_players": cap,
					})
	if EOSManager:
		EOSManager.online_lobbies_updated.emit(out)


## Rejoint un lobby EOS existant par son identifiant EOS.
func join_eos_lobby(eos_lobby_id: String, host_puid: String = "") -> void :
	leave_lobby()
	if not EOSManager or not EOSManager.ensure_eos_ready(_local_name):
		lobby_joined.emit.call_deferred(0, 0)
		return
	_eos = EOSManager._eos
	_is_host = false
	_lobby_id_str = eos_lobby_id
	_host_puid = host_puid
	if _eos != null and _eos.has_method("lobby_interface_join_lobby"):
		if _eos.has_signal("lobby_interface_join_lobby_callback") and not _eos.is_connected("lobby_interface_join_lobby_callback", _on_eos_lobby_joined):
			_eos.connect("lobby_interface_join_lobby_callback", _on_eos_lobby_joined)
		_eos.call("lobby_interface_join_lobby", {
			"local_user_id": EOSManager.local_puid,
			"lobby_id": eos_lobby_id,
			"presence_enabled": false,
		})
	else:
		lobby_joined.emit.call_deferred(0, 0)


func _on_eos_lobby_joined(data: Dictionary) -> void :
	if int(data.get("result_code", -1)) != 0:
		lobby_joined.emit(0, 0)
		return
	_lobby_id_str = String(data.get("lobby_id", _lobby_id_str))
	_host_puid = String(data.get("owner_id", _host_puid))
	_lobby_id_int = absi(_lobby_id_str.hash())
	if _lobby_id_int == 0:
		_lobby_id_int = 1
	_puid_to_peer[_host_puid] = 1
	_peer_to_puid[1] = _host_puid
	EOSManager.register_peer(1, _host_puid, "Host")
	EOSManager.start_voice_session(_lobby_id_str)
	lobby_joined.emit(_lobby_id_int, 1)


## Expulse un membre du lobby EOS (coupe aussi immédiatement son salon vocal RTC !).
func kick_peer(peer: int) -> void :
	if not _is_host or not _peer_to_puid.has(peer):
		return
	var target_puid: String = String(_peer_to_puid[peer])
	if _eos != null and _lobby_id_str != "" and _eos.has_method("lobby_interface_kick_member"):
		_eos.call("lobby_interface_kick_member", {
			"lobby_id": _lobby_id_str,
			"local_user_id": EOSManager.local_puid,
			"target_user_id": target_puid,
		})
	if _eos != null and _eos.has_method("p2p_interface_close_connection"):
		_eos.call("p2p_interface_close_connection", {
			"local_user_id": EOSManager.local_puid,
			"remote_user_id": target_puid,
			"socket_name": SOCKET_NAME,
		})
	_remove_peer(peer)


func _remove_peer(peer: int) -> void :
	if _peer_to_puid.has(peer):
		var puid: String = String(_peer_to_puid[peer])
		_puid_to_peer.erase(puid)
		_peer_to_puid.erase(peer)
		_peer_names.erase(peer)
		if EOSManager:
			EOSManager.unregister_peer(peer)
		member_left.emit(peer)


func leave_lobby() -> void :
	if _eos != null and _lobby_id_str != "":
		if _is_host and _eos.has_method("lobby_interface_destroy_lobby"):
			_eos.call("lobby_interface_destroy_lobby", {
				"lobby_id": _lobby_id_str,
				"local_user_id": EOSManager.local_puid,
			})
		elif _eos.has_method("lobby_interface_leave_lobby"):
			_eos.call("lobby_interface_leave_lobby", {
				"lobby_id": _lobby_id_str,
				"local_user_id": EOSManager.local_puid,
			})
	_lobby_id_str = ""
	_lobby_id_int = 0
	_host_puid = ""
	_is_host = false
	_puid_to_peer.clear()
	_peer_to_puid.clear()
	_peer_names.clear()
	_incoming = [[], [], []]
	if EOSManager:
		EOSManager.clear_session_state()


func send(peer: int, channel: int, data: PackedByteArray, reliable: bool) -> void :
	if _eos == null or not _peer_to_puid.has(peer):
		return
	var target_puid: String = String(_peer_to_puid[peer])
	if _eos.has_method("p2p_interface_send_packet"):
		_eos.call("p2p_interface_send_packet", {
			"local_user_id": EOSManager.local_puid,
			"remote_user_id": target_puid,
			"socket_name": SOCKET_NAME,
			"channel": clampi(channel, 0, CHANNEL_COUNT - 1),
			"data": data,
			"allow_delayed_delivery": true,
			"reliability": 2 if reliable else 0, # 2=ReliableOrdered, 0=UnreliableUnordered
		})


func receive(channel: int, max_count: int) -> Array:
	var ch := clampi(channel, 0, CHANNEL_COUNT - 1)
	var q: Array = _incoming[ch]
	if q.is_empty():
		return []
	var n := mini(q.size(), max_count)
	var out := q.slice(0, n)
	_incoming[ch] = q.slice(n)
	return out


func tick() -> void :
	if _eos == null or _lobby_id_str == "":
		return
	if not _eos.has_method("p2p_interface_receive_packet"):
		return
	for ch in range(CHANNEL_COUNT):
		var safety := 0
		while safety < 64:
			safety += 1
			var pkt: Variant = _eos.call("p2p_interface_receive_packet", {
				"local_user_id": EOSManager.local_puid,
				"requested_channel": ch,
			})
			if not (pkt is Dictionary) or int(pkt.get("result_code", -1)) != 0:
				break
			var sender_puid: String = String(pkt.get("peer_id", ""))
			var bytes: PackedByteArray = pkt.get("data", PackedByteArray())
			if sender_puid == "" or bytes.is_empty():
				break
			var pid: int = _get_or_assign_peer_id(sender_puid)
			if pid > 0:
				_incoming[ch].append({"peer": pid, "data": bytes})


func _get_or_assign_peer_id(puid: String) -> int:
	if _puid_to_peer.has(puid):
		return int(_puid_to_peer[puid])
	if not _is_host:
		return 0
	# Vérification immédiate liste bloquée avant même d'assigner un slot !
	if EOSManager and EOSManager.is_player_blocked(puid):
		if _eos != null and _eos.has_method("lobby_interface_kick_member"):
			_eos.call("lobby_interface_kick_member", {
				"lobby_id": _lobby_id_str,
				"local_user_id": EOSManager.local_puid,
				"target_user_id": puid,
			})
		return 0
	if _peer_to_puid.size() >= EOSManager.MAX_PLAYERS:
		return 0
	var pid := _next_peer_id
	_next_peer_id += 1
	_puid_to_peer[puid] = pid
	_peer_to_puid[pid] = puid
	if EOSManager:
		EOSManager.register_peer(pid, puid, "Player %d" % pid)
	return pid
