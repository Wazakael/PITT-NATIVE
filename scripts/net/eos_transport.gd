extends "res://scripts/net/net_transport.gd"

const TextSanitizer := preload("res://scripts/net/text_sanitizer.gd")

# ==============================================================================
# EOSTransport.gd — Transport En Ligne réel sur HLobbies + EOSGMultiplayerPeer
#   - 100% compatible avec Net / NetWorld (zéro modification du gameplay coop !)
#   - Crée de vrais lobbies EOS (4 joueurs max, rtc_room_enabled = true)
#   - Utilise EOSGMultiplayerPeer (relais P2P automatique EOS 4G/5G/NAT)
#   - Recherche lobbies publics + connexion directe par code de salle 6 car.
# ==============================================================================

const SOCKET_NAME: String = "PITTCOOP"
const BUCKET_ID: String = "PITT_NATIVE_V1"

var _peer: EOSGMultiplayerPeer = null
var _lobby: HLobby = null
var _lobby_id_int: int = 0
var _is_host: bool = false
var _local_name: String = "Worker"
var _members: Dictionary = {}        # int peer_id -> true
var _peer_names: Dictionary = {}     # int peer_id -> String
var _incoming: Array = [[], [], []]  # 3 canaux compatibles NetTransport
var _cached_search_lobbies: Dictionary = {} # lobby_id -> HLobby


func _ready() -> void :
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
	return _peer.get_unique_id() if _peer != null else 0


func local_name() -> String:
	return _local_name


func peer_name(peer: int) -> String:
	return String(_peer_names.get(peer, "Player %d" % peer))


func join_error_key() -> String:
	return ""


func is_member(peer: int) -> bool:
	return _members.has(peer)


## Crée un vrai lobby EOS (4 joueurs max + salon vocal RTC) et démarre EOSGMultiplayerPeer serveur.
func create_lobby(max_members: int) -> void :
	_create_lobby_async(max_members)


func _create_lobby_async(max_members: int) -> void :
	leave_lobby()
	if not EOSManager:
		lobby_created.emit(0)
		return
	var ok_login: bool = await EOSManager.ensure_eos_ready_async(_local_name)
	if not ok_login:
		lobby_created.emit(0)
		return

	var cap := clampi(max_members, 2, EOSManager.MAX_PLAYERS)
	var room_code := EOSManager.generate_room_code()
	EOSManager.current_room_code = room_code
	var room_name := EOSManager.current_room_name
	if room_name == "":
		room_name = "Partie de %s" % _local_name
		EOSManager.current_room_name = room_name

	var new_lobby: HLobby = await HLobbies.create_lobby_async({
		max_players = cap,
		bucket_id = BUCKET_ID,
		permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised,
		rtc_room_enabled = true,
		allow_invites = true,
		presence_enabled = false,
		allow_host_migration = false,
		attributes = {
			ROOM_NAME = room_name,
			ROOM_CODE = room_code,
			HOST_NAME = _local_name,
			GAME_VER = String(ProjectSettings.get_setting("application/config/version", "1.3.0")),
		},
	})
	if new_lobby == null:
		EOSManager.last_eos_error = "EOS Lobby: %s" % EOS.result_str(HLobbies.last_result)
		EOSManager.eos_login_changed.emit(false, EOSManager.last_eos_error)
		push_warning("[EOSTransport] create_lobby_async failed: %s" % EOSManager.last_eos_error)
		lobby_created.emit(0)
		return

	var p := EOSGMultiplayerPeer.new()
	var err: int = p.create_server(SOCKET_NAME)
	if err != OK:
		EOSManager.last_eos_error = "EOS P2P Server err %d" % err
		EOSManager.eos_login_changed.emit(false, EOSManager.last_eos_error)
		push_warning("[EOSTransport] EOSGMultiplayerPeer.create_server failed: %d" % err)
		await new_lobby.destroy_async()
		lobby_created.emit(0)
		return

	_lobby = new_lobby
	_peer = p
	_is_host = true
	_lobby_id_int = absi(_lobby.lobby_id.hash())
	if _lobby_id_int == 0:
		_lobby_id_int = 1
	_connect_peer_signals()
	EOSManager.register_peer(1, EOSManager.local_puid, _local_name)
	EOSManager.start_voice_session(_lobby.lobby_id, _lobby.rtc_room_name)
	lobby_created.emit(_lobby_id_int)


## Recherche les lobbies publics non pleins (ou un code de salle exact, avec auto-join optionnel).
func search_lobbies(room_code_filter: String = "", auto_join_first: bool = false) -> void :
	_search_lobbies_async(room_code_filter, auto_join_first)


func _search_lobbies_async(room_code_filter: String, auto_join_first: bool) -> void :
	if not EOSManager:
		return
	var ok_login: bool = await EOSManager.ensure_eos_ready_async(_local_name)
	if not ok_login:
		EOSManager.online_lobbies_updated.emit([])
		return

	var found: Array[HLobby] = []
	var code := room_code_filter.strip_edges().to_upper()
	if code != "":
		found = await HLobbies.search_by_attribute_async({ROOM_CODE = code})
	else:
		found = await HLobbies.search_by_bucket_id_async(BUCKET_ID)

	_cached_search_lobbies.clear()
	var out: Array = []
	for lb in found:
		if lb == null or not lb.is_valid():
			continue
		var cur: int = lb.members.size()
		var cap: int = lb.max_members if lb.max_members > 0 else EOSManager.MAX_PLAYERS
		if cur >= cap:
			continue
		_cached_search_lobbies[lb.lobby_id] = lb
		out.append({
			"lobby_id": lb.lobby_id,
			"name": TextSanitizer.sanitize_fallback(String(lb.get_attribute_value("ROOM_NAME", "Partie EOS")), "Partie EOS"),
			"host": TextSanitizer.sanitize_fallback(String(lb.get_attribute_value("HOST_NAME", "Host")), "Host"),
			"code": String(lb.get_attribute_value("ROOM_CODE", "")),
			"players": maxi(1, cur),
			"max_players": cap,
		})

	EOSManager.online_lobbies_updated.emit(out)
	if auto_join_first and not out.is_empty():
		join_eos_lobby(String(out[0]["lobby_id"]))


## Rejoint un lobby EOS existant (par son lobby_id) et démarre EOSGMultiplayerPeer client.
func join_eos_lobby(eos_lobby_id: String, _host_puid: String = "") -> void :
	_join_eos_lobby_async(eos_lobby_id)


func _join_eos_lobby_async(eos_lobby_id: String) -> void :
	leave_lobby()
	if not EOSManager:
		lobby_joined.emit(0, 0)
		return
	var ok_login: bool = await EOSManager.ensure_eos_ready_async(_local_name)
	if not ok_login:
		lobby_joined.emit(0, 0)
		return

	var joined: HLobby = null
	if _cached_search_lobbies.has(eos_lobby_id):
		joined = await HLobbies.join_async(_cached_search_lobbies[eos_lobby_id])
	else:
		joined = await HLobbies.join_by_id_async(eos_lobby_id)

	if joined == null:
		EOSManager.last_eos_error = "EOS JoinLobby: %s" % EOS.result_str(HLobbies.last_result)
		EOSManager.eos_login_changed.emit(false, EOSManager.last_eos_error)
		push_warning("[EOSTransport] join lobby failed: %s" % EOSManager.last_eos_error)
		lobby_joined.emit(0, 0)
		return

	var p := EOSGMultiplayerPeer.new()
	var err: int = p.create_client(SOCKET_NAME, joined.owner_product_user_id)
	if err != OK:
		EOSManager.last_eos_error = "EOS P2P Client err %d" % err
		EOSManager.eos_login_changed.emit(false, EOSManager.last_eos_error)
		push_warning("[EOSTransport] EOSGMultiplayerPeer.create_client failed: %d" % err)
		await joined.leave_async()
		lobby_joined.emit(0, 0)
		return

	_lobby = joined
	_peer = p
	_is_host = false
	_connect_peer_signals()

	# Attendre réellement l'ouverture du tunnel P2P EOS (CONNECTION_CONNECTED) avant d'envoyer HELLO !
	var deadline_ms: int = Time.get_ticks_msec() + 10000
	while _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING and Time.get_ticks_msec() < deadline_ms:
		_peer.poll()
		await get_tree().process_frame

	if _peer == null or _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		EOSManager.last_eos_error = "EOS P2P Timeout (NAT/Relay)"
		EOSManager.eos_login_changed.emit(false, EOSManager.last_eos_error)
		leave_lobby()
		lobby_joined.emit(0, 0)
		return

	_lobby_id_int = absi(_lobby.lobby_id.hash())
	if _lobby_id_int == 0:
		_lobby_id_int = 1
	EOSManager.current_room_name = String(_lobby.get_attribute_value("ROOM_NAME", "Partie EOS"))
	EOSManager.current_room_code = String(_lobby.get_attribute_value("ROOM_CODE", ""))
	_members[1] = true
	EOSManager.register_peer(1, _lobby.owner_product_user_id, String(_lobby.get_attribute_value("HOST_NAME", "Host")))
	EOSManager.start_voice_session(_lobby.lobby_id, _lobby.rtc_room_name)
	lobby_joined.emit(_lobby_id_int, 1)


func _connect_peer_signals() -> void :
	if _peer == null:
		return
	if not _peer.peer_connected.is_connected(_on_peer_connected):
		_peer.peer_connected.connect(_on_peer_connected)
	if not _peer.peer_disconnected.is_connected(_on_peer_disconnected):
		_peer.peer_disconnected.connect(_on_peer_disconnected)


func _on_peer_connected(id: int) -> void :
	if _is_host and _peer != null:
		var uid: String = _peer.get_peer_user_id(id)
		if uid != "" and EOSManager and EOSManager.is_player_blocked(uid):
			kick_peer(id)
			return
		if uid != "" and EOSManager:
			EOSManager.register_peer(id, uid, "Player %d" % id)
	_members[id] = true


func _on_peer_disconnected(id: int) -> void :
	_members.erase(id)
	_peer_names.erase(id)
	if EOSManager:
		EOSManager.unregister_peer(id)
	member_left.emit(id)


## Expulse un membre du lobby EOS (coupe aussi immédiatement son vocal RTC) + ferme sa connexion P2P.
func kick_peer(peer: int) -> void :
	if not _is_host:
		return
	var target_puid := ""
	if _peer != null:
		target_puid = _peer.get_peer_user_id(peer)
	if target_puid == "" and EOSManager:
		target_puid = EOSManager.get_peer_uid(peer)
	if _lobby != null and target_puid != "" and EOSManager and EOSManager.local_puid != "":
		var k_opts := EOS.Lobby.KickMemberOptions.new()
		k_opts.lobby_id = _lobby.lobby_id
		k_opts.local_user_id = EOSManager.local_puid
		k_opts.target_user_id = target_puid
		EOS.Lobby.LobbyInterface.kick_member(k_opts)
	if _peer != null:
		_peer.disconnect_peer(peer, true)
	_members.erase(peer)
	_peer_names.erase(peer)
	if EOSManager:
		EOSManager.unregister_peer(peer)
	member_left.emit(peer)


func leave_lobby() -> void :
	if _peer != null:
		_peer.close()
		_peer = null
	if _lobby != null:
		var lb := _lobby
		_lobby = null
		if _is_host:
			lb.destroy_async()
		else:
			lb.leave_async()
	_lobby_id_int = 0
	_is_host = false
	_members.clear()
	_peer_names.clear()
	_incoming = [[], [], []]
	if EOSManager:
		EOSManager.clear_session_state()


func send(peer: int, channel: int, data: PackedByteArray, reliable: bool) -> void :
	if _peer == null or data.is_empty():
		return
	var ch := clampi(channel, 0, CHANNEL_COUNT - 1)
	_peer.set_target_peer(peer)
	# Canal 0 réservé en interne par EOSGMultiplayerPeer : utiliser channel + 1 comme ENetTransport !
	_peer.transfer_channel = ch + 1
	_peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
	_peer.put_packet(data)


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
	if _peer == null:
		return
	_peer.poll()
	var safety := 0
	while _peer.get_available_packet_count() > 0 and safety < 128:
		safety += 1
		var sender := _peer.get_packet_peer()
		var raw_ch := _peer.get_packet_channel()
		var ch := clampi(raw_ch - 1 if raw_ch >= 1 else 0, 0, CHANNEL_COUNT - 1)
		var bytes := _peer.get_packet()
		if sender > 0 and not bytes.is_empty():
			_members[sender] = true
			_incoming[ch].append({"peer": sender, "data": bytes})
