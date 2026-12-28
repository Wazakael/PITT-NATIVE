extends Node

const TextSanitizer := preload("res://scripts/net/text_sanitizer.gd")

# ==============================================================================
# EOSManager.gd (Autoload)
# Gère :
#   1) Le double mode multijoueur : LAN (Wi-Fi ENet) vs En ligne (Epic Online Services / EOSG)
#   2) L'authentification anonyme EOS Connect via Device ID (sans compte Epic)
#   3) Les lobbies EOS (4 joueurs max, code de salle partageable, lobbies publics)
#   4) Le chat vocal EOS RTC haute qualité (AEC, sélection intelligente du micro,
#      mode Continu / Push-to-Talk avec grâce 250 ms, touche manette, mute/volume)
#   5) La liste persistante des joueurs bloqués (user://blocked_players.json)
#   6) Les déconnexions propres et demandes de permission micro Android
# ==============================================================================

# --- IDENTIFIANTS EPIC DEV PORTAL (lus depuis eos_secrets.gd si présent, ignoré par Git !) ---
const _SECRETS_PATH: String = "res://scripts/net/eos_secrets.gd"
const PRODUCT_ID: String = "YOUR_EPIC_PRODUCT_ID"
const SANDBOX_ID: String = "YOUR_EPIC_SANDBOX_ID"
const DEPLOYMENT_ID: String = "YOUR_EPIC_DEPLOYMENT_ID"
const CLIENT_ID: String = "YOUR_EPIC_CLIENT_ID"
const CLIENT_SECRET: String = "YOUR_EPIC_CLIENT_SECRET"
const ENCRYPTION_KEY: String = "0000000000000000000000000000000000000000000000000000000000000000"

var _cred_product_id: String = PRODUCT_ID
var _cred_sandbox_id: String = SANDBOX_ID
var _cred_deployment_id: String = DEPLOYMENT_ID
var _cred_client_id: String = CLIENT_ID
var _cred_client_secret: String = CLIENT_SECRET
var _cred_encryption_key: String = ENCRYPTION_KEY

const MAX_PLAYERS: int = 4
const BLOCKED_PATH: String = "user://blocked_players.json"
const VOICE_CFG_PATH: String = "user://voice_settings.cfg"
const DEVICE_UID_PATH: String = "user://pitt_device_uid.txt"
const PTT_RELEASE_GRACE_S: float = 0.25

enum NetMode { LAN = 0, ONLINE_EOS = 1 }
enum VoiceMode { CONTINUOUS = 0, PUSH_TO_TALK = 1 }

# Signaux exposés à l'UI (CoopMenu, PauseMenu, TouchControlsHUD)
signal eos_login_changed(logged_in: bool, status_msg: String)
signal online_lobbies_updated(lobbies: Array)
signal voice_state_changed
signal participant_speaking_changed(uid: String, speaking: bool)
signal blocked_list_changed
signal kicked_or_blocked_notice(message: String)
signal audio_devices_refreshed(devices: Array)

# État mode & identité
var current_mode: int = NetMode.LAN
var current_room_name: String = ""
var current_room_code: String = ""
var current_eos_lobby_id: String = ""
var local_device_uid: String = ""
var local_puid: String = ""
var eos_initialized: bool = false
var eos_logged_in: bool = false
var last_kick_message: String = ""

# Réglages vocaux (persistés dans user://voice_settings.cfg)
var voice_mode: int = VoiceMode.PUSH_TO_TALK
var local_mic_muted: bool = false
var voice_active_in_lobby: bool = false
var mic_permission_granted: bool = false
var selected_input_device_id: String = ""
var available_input_devices: Array = [] # Array[{ "id": String, "name": String, "priority": int }]
var ptt_action_name: String = "voice_ptt"

# État Push-to-Talk temps réel (clavier/manette + bouton tactile multitouch)
var _ptt_hw_held: bool = false
var _ptt_touch_held: bool = false
var _ptt_grace_timer: float = 0.0
var _currently_transmitting: bool = false

# Suivi par participant (uid -> { "muted": bool, "volume": float, "speaking": bool })
var _participant_voice: Dictionary = {}
# Correspondance peer_id Godot <-> uid unique (PUID EOS en ligne ou device_uid en LAN)
var _peer_to_uid: Dictionary = {}
var _peer_to_name: Dictionary = {}

# Liste persistante des joueurs bloqués : Array[{ "uid": String, "name": String, "date": String }]
var blocked_players: Array = []

# Singleton natif EOSG (résolu dynamiquement pour compiler sans erreur même avant l'install du plugin)
var _eos: Object = null


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_eos_secrets()
	_ensure_local_device_uid()
	_load_blocked_players()
	_load_voice_settings()
	_ensure_ptt_input_action()
	_detect_eos_singleton()


func _process(delta: float) -> void :
	if _eos != null and _eos.has_method("tick"):
		_eos.call("tick")

	if not voice_active_in_lobby:
		return

	# Lecture état matériel Push-to-Talk (manette / clavier)
	if voice_mode == VoiceMode.PUSH_TO_TALK:
		_ptt_hw_held = InputMap.has_action(ptt_action_name) and Input.is_action_pressed(ptt_action_name)
		var held := _ptt_hw_held or _ptt_touch_held
		if held:
			_ptt_grace_timer = PTT_RELEASE_GRACE_S
			_set_rtc_sending(true)
		elif _ptt_grace_timer > 0.0:
			_ptt_grace_timer -= delta
			if _ptt_grace_timer <= 0.0:
				_set_rtc_sending(false)
		else:
			_set_rtc_sending(false)
	else:
		# Mode continu : transmet tant que le micro local n'est pas muté
		_set_rtc_sending(not local_mic_muted)


# ==============================================================================
# 1. IDENTITÉ LOCALE & INITIALISATION EOSG (DEVICE ID ANONYME)
# ==============================================================================

func _ensure_local_device_uid() -> void :
	if FileAccess.file_exists(DEVICE_UID_PATH):
		var f := FileAccess.open(DEVICE_UID_PATH, FileAccess.READ)
		if f:
			local_device_uid = f.get_as_text().strip_edges()
			f.close()
	if local_device_uid.length() < 12:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var hex := ""
		for _i in range(24):
			hex += "0123456789abcdef"[rng.randi_range(0, 15)]
		local_device_uid = "pitt_" + hex
		var wf := FileAccess.open(DEVICE_UID_PATH, FileAccess.WRITE)
		if wf:
			wf.store_string(local_device_uid)
			wf.close()


func get_local_unique_id() -> String:
	if current_mode == NetMode.ONLINE_EOS and local_puid != "":
		return local_puid
	return local_device_uid


func is_eos_plugin_installed() -> bool:
	_detect_eos_singleton()
	return _eos != null


func _load_eos_secrets() -> void :
	if ResourceLoader.exists(_SECRETS_PATH):
		var sc := load(_SECRETS_PATH) as GDScript
		if sc:
			var cmap: Dictionary = sc.get_script_constant_map()
			_cred_product_id = String(cmap.get("PRODUCT_ID", PRODUCT_ID))
			_cred_sandbox_id = String(cmap.get("SANDBOX_ID", SANDBOX_ID))
			_cred_deployment_id = String(cmap.get("DEPLOYMENT_ID", DEPLOYMENT_ID))
			_cred_client_id = String(cmap.get("CLIENT_ID", CLIENT_ID))
			_cred_client_secret = String(cmap.get("CLIENT_SECRET", CLIENT_SECRET))
			_cred_encryption_key = String(cmap.get("ENCRYPTION_KEY", ENCRYPTION_KEY))


func is_eos_configured() -> bool:
	if _cred_product_id.begins_with("YOUR_"):
		_load_eos_secrets()
	return (
		_cred_product_id != "" and not _cred_product_id.begins_with("YOUR_")
		and _cred_sandbox_id != "" and not _cred_sandbox_id.begins_with("YOUR_")
		and _cred_deployment_id != "" and not _cred_deployment_id.begins_with("YOUR_")
		and _cred_client_id != "" and not _cred_client_id.begins_with("YOUR_")
		and _cred_client_secret != "" and not _cred_client_secret.begins_with("YOUR_")
	)


func _detect_eos_singleton() -> void :
	if _eos != null:
		return
	if Engine.has_singleton("EOS"):
		_eos = Engine.get_singleton("EOS")
	elif Engine.has_singleton("IEOS"):
		_eos = Engine.get_singleton("IEOS")


## Initialise EOS SDK + Connexion anonyme EOS Connect via Device ID (zéro compte Epic requis).
func ensure_eos_ready(display_name: String) -> bool:
	_detect_eos_singleton()
	if _eos == null:
		eos_login_changed.emit(false, "Plugin EOSG non installé dans addons/")
		return false
	if not is_eos_configured():
		eos_login_changed.emit(false, "Clés Epic Dev Portal non configurées dans EOSManager.gd")
		return false

	if not eos_initialized:
		var init_opts := {
			"product_name": "P.I.T.T NATIVE",
			"product_version": String(ProjectSettings.get_setting("application/config/version", "1.2.2")),
		}
		if _eos.has_method("platform_interface_initialize"):
			_eos.call("platform_interface_initialize", init_opts)
		var create_opts := {
			"product_id": _cred_product_id,
			"sandbox_id": _cred_sandbox_id,
			"deployment_id": _cred_deployment_id,
			"client_id": _cred_client_id,
			"client_secret": _cred_client_secret,
			"encryption_key": _cred_encryption_key,
			"is_server": false,
			"flags": 0,
		}
		if _eos.has_method("platform_interface_create"):
			_eos.call("platform_interface_create", create_opts)
		eos_initialized = true
		_connect_eos_signals()

	if not eos_logged_in:
		var clean_nick := TextSanitizer.sanitize_fallback(display_name, "Worker")
		# Authentification anonyme par Device ID (aucun compte Epic demandé au joueur)
		if _eos.has_method("connect_interface_create_device_id"):
			_eos.call("connect_interface_create_device_id", {"device_model": OS.get_model_name()})
		if _eos.has_method("connect_interface_login"):
			_eos.call("connect_interface_login", {
				"credentials_type": 7, # EOS_ECT_DEVICEID_ACCESS_TOKEN
				"display_name": clean_nick,
			})
		# Fallback si le plugin expose HAuth (wrapper haut niveau EOSG)
		elif has_node("/root/HAuth"):
			var hauth := get_node("/root/HAuth")
			if hauth.has_method("login_anonymous_async"):
				hauth.call("login_anonymous_async", clean_nick)

	return true


func _connect_eos_signals() -> void :
	if _eos == null:
		return
	if _eos.has_signal("connect_interface_login_callback") and not _eos.is_connected("connect_interface_login_callback", _on_eos_connect_login):
		_eos.connect("connect_interface_login_callback", _on_eos_connect_login)
	if _eos.has_signal("rtc_audio_interface_audio_devices_changed_callback") and not _eos.is_connected("rtc_audio_interface_audio_devices_changed_callback", _on_audio_devices_changed):
		_eos.connect("rtc_audio_interface_audio_devices_changed_callback", _on_audio_devices_changed)
	if _eos.has_signal("rtc_audio_interface_participant_updated_callback") and not _eos.is_connected("rtc_audio_interface_participant_updated_callback", _on_rtc_participant_updated):
		_eos.connect("rtc_audio_interface_participant_updated_callback", _on_rtc_participant_updated)


func _on_eos_connect_login(data: Dictionary) -> void :
	var rc: int = int(data.get("result_code", -1))
	if rc == 0:
		local_puid = String(data.get("local_user_id", local_device_uid))
		eos_logged_in = true
		eos_login_changed.emit(true, "Connecté EOS")
		refresh_audio_input_devices()
	else:
		eos_logged_in = false
		eos_login_changed.emit(false, "EOS Login err %d" % rc)


# ==============================================================================
# 2. CODES DE SALLE, LOBBIES PUBLICS & REGISTRE JOUEURS
# ==============================================================================

func generate_room_code() -> String:
	const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var code := ""
	for _i in range(6):
		code += ALPHABET[rng.randi_range(0, ALPHABET.length() - 1)]
	return code


func register_peer(peer_id: int, uid: String, player_name: String) -> void :
	_peer_to_uid[peer_id] = uid
	_peer_to_name[peer_id] = player_name
	if not _participant_voice.has(uid):
		_participant_voice[uid] = {"muted": false, "volume": 1.0, "speaking": false}


func unregister_peer(peer_id: int) -> void :
	var uid: String = String(_peer_to_uid.get(peer_id, ""))
	_peer_to_uid.erase(peer_id)
	_peer_to_name.erase(peer_id)
	if uid != "":
		_participant_voice.erase(uid)


func get_peer_uid(peer_id: int) -> String:
	return String(_peer_to_uid.get(peer_id, "peer_%d" % peer_id))


func clear_session_state() -> void :
	_peer_to_uid.clear()
	_peer_to_name.clear()
	_participant_voice.clear()
	current_room_code = ""
	current_eos_lobby_id = ""
	stop_voice_session()


# ==============================================================================
# 3. JOUEURS BLOQUÉS (PERSISTANCE user://blocked_players.json)
# ==============================================================================

func _load_blocked_players() -> void :
	blocked_players.clear()
	if not FileAccess.file_exists(BLOCKED_PATH):
		return
	var txt := FileAccess.get_file_as_string(BLOCKED_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Array:
		for entry in parsed:
			if entry is Dictionary and String(entry.get("uid", "")) != "":
				blocked_players.append({
					"uid": String(entry.get("uid", "")),
					"name": String(entry.get("name", "Player")),
					"date": String(entry.get("date", "")),
				})


func _save_blocked_players() -> void :
	var f := FileAccess.open(BLOCKED_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(blocked_players, "\t"))
		f.close()


func is_player_blocked(uid: String) -> bool:
	if uid == "":
		return false
	for entry in blocked_players:
		if String(entry.get("uid", "")) == uid:
			return true
	return false


func block_player(uid: String, player_name: String) -> void :
	if uid == "" or uid == get_local_unique_id():
		return
	if is_player_blocked(uid):
		return
	var dt := Time.get_datetime_dict_from_system()
	var date_str := "%04d-%02d-%02d %02d:%02d" % [dt.year, dt.month, dt.day, dt.hour, dt.minute]
	blocked_players.append({
		"uid": uid,
		"name": TextSanitizer.sanitize_fallback(player_name, "Player"),
		"date": date_str,
	})
	_save_blocked_players()
	blocked_list_changed.emit()


func unblock_player(uid: String) -> void :
	for i in range(blocked_players.size() - 1, -1, -1):
		if String(blocked_players[i].get("uid", "")) == uid:
			blocked_players.remove_at(i)
	_save_blocked_players()
	blocked_list_changed.emit()


# ==============================================================================
# 4. CHAT VOCAL EOS RTC HAUTE QUALITÉ, MICRO INTELLIGENT & PUSH-TO-TALK
# ==============================================================================

func request_android_mic_permission() -> void :
	if not OS.has_feature("android"):
		mic_permission_granted = true
		return
	var perms := OS.get_granted_permissions()
	for p in perms:
		if String(p).ends_with("RECORD_AUDIO"):
			mic_permission_granted = true
			return
	# Demande runtime non bloquante — si refusée, la coop continue proprement sans vocal
	OS.request_permissions()
	mic_permission_granted = false


func start_voice_session(lobby_id: String) -> void :
	if current_mode != NetMode.ONLINE_EOS:
		voice_active_in_lobby = false
		return
	current_eos_lobby_id = lobby_id
	request_android_mic_permission()
	voice_active_in_lobby = true
	_ptt_hw_held = false
	_ptt_touch_held = false
	_ptt_grace_timer = 0.0
	_currently_transmitting = false
	refresh_audio_input_devices()
	_apply_input_device_settings()
	_set_rtc_sending(voice_mode == VoiceMode.CONTINUOUS and not local_mic_muted)
	voice_state_changed.emit()


func stop_voice_session() -> void :
	_set_rtc_sending(false)
	voice_active_in_lobby = false
	_ptt_hw_held = false
	_ptt_touch_held = false
	_ptt_grace_timer = 0.0
	_currently_transmitting = false
	voice_state_changed.emit()


func is_voice_hud_visible() -> bool:
	return voice_active_in_lobby and current_mode == NetMode.ONLINE_EOS


func is_transmitting_voice() -> bool:
	return voice_active_in_lobby and _currently_transmitting


## Appelé par le bouton tactile Micro (maintien en PTT, clic simple en Continu).
func set_touch_ptt_pressed(pressed: bool) -> void :
	if not voice_active_in_lobby:
		return
	if voice_mode == VoiceMode.PUSH_TO_TALK:
		_ptt_touch_held = pressed
		if pressed:
			_ptt_grace_timer = PTT_RELEASE_GRACE_S
			_set_rtc_sending(true)
	elif pressed:
		toggle_local_mute()


func toggle_local_mute() -> void :
	local_mic_muted = not local_mic_muted
	if voice_mode == VoiceMode.CONTINUOUS and voice_active_in_lobby:
		_set_rtc_sending(not local_mic_muted)
	_save_voice_settings()
	voice_state_changed.emit()


func set_voice_mode(mode: int) -> void :
	voice_mode = clampi(mode, VoiceMode.CONTINUOUS, VoiceMode.PUSH_TO_TALK)
	if voice_active_in_lobby:
		if voice_mode == VoiceMode.PUSH_TO_TALK:
			_set_rtc_sending(false)
		else:
			_set_rtc_sending(not local_mic_muted)
	_save_voice_settings()
	voice_state_changed.emit()


func _set_rtc_sending(enabled: bool) -> void :
	if _currently_transmitting == enabled:
		return
	_currently_transmitting = enabled
	if _eos != null and current_eos_lobby_id != "" and _eos.has_method("rtc_audio_interface_update_sending"):
		_eos.call("rtc_audio_interface_update_sending", {
			"local_user_id": local_puid,
			"room_name": current_eos_lobby_id,
			"audio_status": 1 if enabled else 2, # 1=Enabled, 2=Disabled
		})
	voice_state_changed.emit()


## Sélection intelligente du meilleur micro :
## 1) Filaire / USB-C externe, 2) Intégré / Défaut système, 3) Bluetooth.
func refresh_audio_input_devices() -> void :
	available_input_devices.clear()
	if _eos != null and _eos.has_method("rtc_audio_interface_query_input_devices_information"):
		var raw: Variant = _eos.call("rtc_audio_interface_query_input_devices_information", {})
		if raw is Array:
			for dev in raw:
				if dev is Dictionary:
					var did := String(dev.get("device_id", ""))
					var dname := String(dev.get("device_name", "Microphone"))
					available_input_devices.append({
						"id": did,
						"name": dname,
						"priority": _classify_mic_priority(dname),
					})
	if available_input_devices.is_empty():
		available_input_devices.append({
			"id": "default",
			"name": "Default Microphone",
			"priority": 2,
		})

	# Tri par priorité croissante (1 = USB/Filaire, 2 = Intégré, 3 = Bluetooth)
	available_input_devices.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["priority"]) < int(b["priority"]))

	# Si l'utilisateur n'a pas forcé un micro précis (ou s'il a été débranché), prendre le meilleur
	var still_present := false
	for d in available_input_devices:
		if String(d["id"]) == selected_input_device_id:
			still_present = true
			break
	if not still_present and not available_input_devices.is_empty():
		selected_input_device_id = String(available_input_devices[0]["id"])
		_apply_input_device_settings()

	audio_devices_refreshed.emit(available_input_devices)


func _classify_mic_priority(dev_name: String) -> int:
	var low := dev_name.to_lower()
	# 3) Bluetooth en dernier pour éviter le profil HFP basse qualité
	if low.contains("bluetooth") or low.contains("bt ") or low.contains("airpods") or low.contains("buds") or low.contains("hands-free") or low.contains("headset sco"):
		return 3
	# 1) USB-C / Filaire externe en priorité 1
	if low.contains("usb") or low.contains("wired") or low.contains("headset") or low.contains("external") or low.contains("jack") or low.contains("aux") or low.contains("rode") or low.contains("hyperx"):
		return 1
	# 2) Micro intégré / défaut système
	return 2


func select_input_device(device_id: String) -> void :
	selected_input_device_id = device_id
	_apply_input_device_settings()
	_save_voice_settings()


func _apply_input_device_settings() -> void :
	if _eos == null or local_puid == "":
		return
	if _eos.has_method("rtc_audio_interface_set_input_device_settings"):
		_eos.call("rtc_audio_interface_set_input_device_settings", {
			"local_user_id": local_puid,
			"real_device_id": selected_input_device_id,
			"platform_aec": true, # Annulation d'écho matérielle indispensable sur téléphone !
		})


func _on_audio_devices_changed(_data: Variant = null) -> void :
	refresh_audio_input_devices()


func _on_rtc_participant_updated(data: Dictionary) -> void :
	var uid := String(data.get("participant_id", ""))
	var speaking := bool(data.get("speaking", false))
	if uid == "":
		return
	if not _participant_voice.has(uid):
		_participant_voice[uid] = {"muted": false, "volume": 1.0, "speaking": false}
	_participant_voice[uid]["speaking"] = speaking
	participant_speaking_changed.emit(uid, speaking)


func is_participant_speaking(uid: String) -> bool:
	return bool(_participant_voice.get(uid, {}).get("speaking", false))


func is_participant_muted(uid: String) -> bool:
	return bool(_participant_voice.get(uid, {}).get("muted", false))


func get_participant_volume(uid: String) -> float:
	return float(_participant_voice.get(uid, {}).get("volume", 1.0))


func set_participant_muted(uid: String, muted: bool) -> void :
	if not _participant_voice.has(uid):
		_participant_voice[uid] = {"muted": false, "volume": 1.0, "speaking": false}
	_participant_voice[uid]["muted"] = muted
	if _eos != null and current_eos_lobby_id != "" and _eos.has_method("rtc_audio_interface_update_receiving"):
		_eos.call("rtc_audio_interface_update_receiving", {
			"local_user_id": local_puid,
			"room_name": current_eos_lobby_id,
			"participant_id": uid,
			"audio_enabled": not muted,
		})
	voice_state_changed.emit()


func set_participant_volume(uid: String, vol_0_to_1: float) -> void :
	var v := clampf(vol_0_to_1, 0.0, 1.0)
	if not _participant_voice.has(uid):
		_participant_voice[uid] = {"muted": false, "volume": 1.0, "speaking": false}
	_participant_voice[uid]["volume"] = v
	if _eos != null and current_eos_lobby_id != "" and _eos.has_method("rtc_audio_interface_update_participant_volume"):
		_eos.call("rtc_audio_interface_update_participant_volume", {
			"local_user_id": local_puid,
			"room_name": current_eos_lobby_id,
			"participant_id": uid,
			"volume": v * 100.0, # EOS attend 0..100
		})


# ==============================================================================
# 5. TOUCHE MANETTE / CLAVIER PUSH-TO-TALK (user://voice_settings.cfg)
# ==============================================================================

func _ensure_ptt_input_action() -> void :
	if not InputMap.has_action(ptt_action_name):
		InputMap.add_action(ptt_action_name)
	if InputMap.action_get_events(ptt_action_name).is_empty():
		# Par défaut : touche V au clavier + LB (JOY_BUTTON_LEFT_SHOULDER) à la manette
		var ev_k := InputEventKey.new()
		ev_k.physical_keycode = KEY_V
		InputMap.action_add_event(ptt_action_name, ev_k)
		var ev_j := InputEventJoypadButton.new()
		ev_j.button_index = JOY_BUTTON_LEFT_SHOULDER
		InputMap.action_add_event(ptt_action_name, ev_j)


func rebind_ptt_event(event: InputEvent) -> void :
	if not (event is InputEventJoypadButton or event is InputEventKey):
		return
	if not InputMap.has_action(ptt_action_name):
		InputMap.add_action(ptt_action_name)
	# Remplace uniquement les événements du même type (garde clavier + manette indépendants)
	for existing in InputMap.action_get_events(ptt_action_name):
		if (event is InputEventJoypadButton and existing is InputEventJoypadButton) or (event is InputEventKey and existing is InputEventKey):
			InputMap.action_erase_event(ptt_action_name, existing)
	var clean_ev: InputEvent = event.duplicate()
	if clean_ev is InputEventKey:
		(clean_ev as InputEventKey).pressed = false
	elif clean_ev is InputEventJoypadButton:
		(clean_ev as InputEventJoypadButton).pressed = false
	InputMap.action_add_event(ptt_action_name, clean_ev)
	_save_voice_settings()
	voice_state_changed.emit()


func get_ptt_binding_label() -> String:
	if not InputMap.has_action(ptt_action_name):
		return "LB / V"
	var parts: PackedStringArray = []
	for ev in InputMap.action_get_events(ptt_action_name):
		if ev is InputEventJoypadButton:
			parts.append("Pad Btn %d" % (ev as InputEventJoypadButton).button_index)
		elif ev is InputEventKey:
			parts.append(OS.get_keycode_string((ev as InputEventKey).physical_keycode))
	return " / ".join(parts) if not parts.is_empty() else "LB / V"


func _save_voice_settings() -> void :
	var cfg := ConfigFile.new()
	cfg.set_value("voice", "mode", voice_mode)
	cfg.set_value("voice", "muted", local_mic_muted)
	cfg.set_value("voice", "input_device_id", selected_input_device_id)
	if InputMap.has_action(ptt_action_name):
		for ev in InputMap.action_get_events(ptt_action_name):
			if ev is InputEventJoypadButton:
				cfg.set_value("voice", "ptt_joy_btn", (ev as InputEventJoypadButton).button_index)
			elif ev is InputEventKey:
				cfg.set_value("voice", "ptt_key", (ev as InputEventKey).physical_keycode)
	cfg.save(VOICE_CFG_PATH)


func _load_voice_settings() -> void :
	var cfg := ConfigFile.new()
	if cfg.load(VOICE_CFG_PATH) != OK:
		return
	voice_mode = clampi(int(cfg.get_value("voice", "mode", VoiceMode.PUSH_TO_TALK)), 0, 1)
	local_mic_muted = bool(cfg.get_value("voice", "muted", false))
	selected_input_device_id = String(cfg.get_value("voice", "input_device_id", ""))
	if cfg.has_section_key("voice", "ptt_joy_btn") or cfg.has_section_key("voice", "ptt_key"):
		if not InputMap.has_action(ptt_action_name):
			InputMap.add_action(ptt_action_name)
		InputMap.action_erase_events(ptt_action_name)
		if cfg.has_section_key("voice", "ptt_key"):
			var ek := InputEventKey.new()
			ek.physical_keycode = int(cfg.get_value("voice", "ptt_key", KEY_V))
			InputMap.action_add_event(ptt_action_name, ek)
		if cfg.has_section_key("voice", "ptt_joy_btn"):
			var ej := InputEventJoypadButton.new()
			ej.button_index = int(cfg.get_value("voice", "ptt_joy_btn", JOY_BUTTON_LEFT_SHOULDER))
			InputMap.action_add_event(ptt_action_name, ej)
