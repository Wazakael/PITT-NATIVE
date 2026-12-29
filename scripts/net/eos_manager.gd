extends Node

const TextSanitizer := preload("res://scripts/net/text_sanitizer.gd")

# ==============================================================================
# EOSManager.gd (Autoload) — Basé sur les vraies APIs async d'EOSG 3.1.0
#   - HPlatform.setup_eos_async(HCredentials) + HAuth.login_anonymous_async()
#   - Double mode LAN (Wi-Fi ENet) vs En ligne (EOSG P2P + HLobbies + RTC Voice)
#   - Chat vocal RTC haute qualité (platform_aec = true, micro USB -> Intégré -> BT)
#   - Mode Continu / Push-to-Talk (grâce 250 ms, touche Manette/Clavier + bouton tactile)
#   - Liste persistante des joueurs bloqués (user://blocked_players.json)
# ==============================================================================

const _CONFIG_RES_PATH: String = "res://eos_config.json"
const _CONFIG_USER_PATH: String = "user://eos_config.json"
const PRODUCT_ID: String = "YOUR_EPIC_PRODUCT_ID"
const SANDBOX_ID: String = "YOUR_EPIC_SANDBOX_ID"
const DEPLOYMENT_ID: String = "YOUR_EPIC_DEPLOYMENT_ID"
const CLIENT_ID: String = "YOUR_EPIC_CLIENT_ID"
const CLIENT_SECRET: String = "YOUR_EPIC_CLIENT_SECRET"
const ENCRYPTION_KEY: String = "0000000000000000000000000000000000000000000000000000000000000000"

const MAX_PLAYERS: int = 4
const BLOCKED_PATH: String = "user://blocked_players.json"
const VOICE_CFG_PATH: String = "user://voice_settings.cfg"
const DEVICE_UID_PATH: String = "user://pitt_device_uid.txt"
const PTT_RELEASE_GRACE_S: float = 0.25

enum NetMode { LAN = 0, ONLINE_EOS = 1 }
enum VoiceMode { CONTINUOUS = 0, PUSH_TO_TALK = 1 }

signal eos_login_changed(logged_in: bool, status_msg: String)
signal online_lobbies_updated(lobbies: Array)
signal password_prompt_requested(lobby_info: Dictionary)
signal voice_state_changed
signal participant_speaking_changed(uid: String, speaking: bool)
signal blocked_list_changed
signal kicked_or_blocked_notice(message: String)
signal audio_devices_refreshed(devices: Array)

var _cred_product_id: String = PRODUCT_ID
var _cred_sandbox_id: String = SANDBOX_ID
var _cred_deployment_id: String = DEPLOYMENT_ID
var _cred_client_id: String = CLIENT_ID
var _cred_client_secret: String = CLIENT_SECRET
var _cred_encryption_key: String = ENCRYPTION_KEY
var _nick_api_url: String = ""

var current_mode: int = NetMode.LAN
var current_room_name: String = ""
var current_room_code: String = ""
var current_room_private: bool = false
var desired_room_password: String = ""
var current_eos_lobby_id: String = ""
var current_rtc_room_name: String = ""
var local_device_uid: String = ""
var local_puid: String = ""
var eos_initialized: bool = false
var eos_logged_in: bool = false
var _eos_login_in_flight: bool = false
var last_kick_message: String = ""
var last_eos_error: String = ""

# Réglages vocaux
var voice_mode: int = VoiceMode.PUSH_TO_TALK
var local_mic_muted: bool = false
var voice_active_in_lobby: bool = false
var mic_permission_granted: bool = false
var selected_input_device_id: String = ""
var available_input_devices: Array = []
var ptt_action_name: String = "voice_ptt"

var _ptt_hw_held: bool = false
var _ptt_touch_held: bool = false
var _ptt_grace_timer: float = 0.0
var _currently_transmitting: bool = false

var _participant_voice: Dictionary = {}
var _peer_to_uid: Dictionary = {}
var _peer_to_name: Dictionary = {}
var blocked_players: Array = []
var _speaking_layer: CanvasLayer = null
var _speaking_vbox: VBoxContainer = null
var _speaking_font: Font = null


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_eos_secrets()
	_ensure_local_device_uid()
	_load_blocked_players()
	_load_voice_settings()
	_ensure_ptt_input_action()
	_connect_rtc_signals()
	_build_speaking_hud()
	voice_state_changed.connect(_refresh_speaking_hud)
	participant_speaking_changed.connect(func(_u: String, _s: bool): _refresh_speaking_hud())


func _build_speaking_hud() -> void :
	_speaking_layer = CanvasLayer.new()
	_speaking_layer.name = "VoiceSpeakingHUD"
	_speaking_layer.layer = 55
	_speaking_layer.visible = false
	add_child(_speaking_layer)

	var pf := load("res://assets/PublicPixel-rv0pA.ttf") as FontFile
	if pf:
		var fv := FontVariation.new()
		fv.base_font = pf
		var sf := SystemFont.new()
		sf.font_names = PackedStringArray(["sans-serif", "Roboto", "Noto Sans", "Noto Sans CJK SC", "Arial"])
		fv.fallbacks = [sf]
		_speaking_font = fv
	else:
		_speaking_font = SystemFont.new()

	_speaking_vbox = VBoxContainer.new()
	_speaking_vbox.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_speaking_vbox.offset_left = 20.0
	_speaking_vbox.offset_top = 128.0
	_speaking_vbox.offset_right = 360.0
	_speaking_vbox.offset_bottom = 320.0
	_speaking_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speaking_vbox.add_theme_constant_override("separation", 6)
	_speaking_layer.add_child(_speaking_vbox)


func _refresh_speaking_hud() -> void :
	if _speaking_layer == null or _speaking_vbox == null:
		return
	for ch in _speaking_vbox.get_children():
		ch.queue_free()
	if not voice_active_in_lobby or current_mode != NetMode.ONLINE_EOS:
		_speaking_layer.visible = false
		return

	var speakers: Array[String] = []
	if _currently_transmitting:
		var my_name := String(Net.transport.local_name()) if (Net and Net.transport and Net.transport.has_method("local_name")) else "You"
		speakers.append(my_name)
	for uid in _participant_voice.keys():
		if String(uid) == local_puid:
			continue
		var st: Dictionary = _participant_voice[uid]
		if bool(st.get("speaking", false)) and not bool(st.get("muted", false)):
			var sname := "Player"
			for pid in _peer_to_uid.keys():
				if String(_peer_to_uid[pid]) == String(uid):
					sname = String(_peer_to_name.get(pid, "Player"))
					break
			speakers.append(sname)

	_speaking_layer.visible = not speakers.is_empty()
	if speakers.is_empty():
		return

	var tag := LocalizationManager.tr_ui("EOS_SPEAKING") if LocalizationManager else "SPEAKING"
	for sp in speakers:
		var pill := PanelContainer.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.14, 0.08, 0.84)
		sb.border_color = Color(0.22, 0.96, 0.48, 0.95)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(4)
		sb.set_content_margin_all(6)
		sb.content_margin_left = 10
		sb.content_margin_right = 12
		pill.add_theme_stylebox_override("panel", sb)

		var hb := HBoxContainer.new()
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_theme_constant_override("separation", 8)
		pill.add_child(hb)

		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(10, 10)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.color = Color(0.25, 1.0, 0.50, 1.0)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(dot)

		var lbl := Label.new()
		lbl.text = "%s (%s)" % [sp, tag]
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _speaking_font:
			lbl.add_theme_font_override("font", _speaking_font)
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color(0.88, 1.0, 0.92, 1.0))
		hb.add_child(lbl)

		_speaking_vbox.add_child(pill)


var _duck_effect: AudioEffectAmplify = null
var _duck_current_db: float = 0.0

func _update_voice_audio_ducking(delta: float) -> void :
	var someone_speaking := false
	if voice_active_in_lobby:
		for uid in _participant_voice.keys():
			var st: Dictionary = _participant_voice[uid]
			if bool(st.get("speaking", false)) and not bool(st.get("muted", false)):
				someone_speaking = true
				break
	var target_db := -7.0 if someone_speaking else 0.0
	if is_equal_approx(_duck_current_db, target_db):
		return
	var speed := 28.0 if someone_speaking else 10.0
	_duck_current_db = move_toward(_duck_current_db, target_db, delta * speed)
	var bus_idx := AudioServer.get_bus_index("Music")
	if bus_idx < 0:
		return
	if _duck_effect == null:
		_duck_effect = AudioEffectAmplify.new()
		_duck_effect.volume_db = 0.0
		AudioServer.add_bus_effect(bus_idx, _duck_effect)
	_duck_effect.volume_db = _duck_current_db


func _process(delta: float) -> void :
	_update_voice_audio_ducking(delta)
	if not voice_active_in_lobby:
		return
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
		_set_rtc_sending(not local_mic_muted)


# ==============================================================================
# 1. IDENTITÉ LOCALE & INITIALISATION EOSG 3.1.0 (HPlatform + HAuth Device ID)
# ==============================================================================

func _load_eos_secrets() -> void :
	for cfg_path in [_CONFIG_USER_PATH, _CONFIG_RES_PATH]:
		if not FileAccess.file_exists(cfg_path):
			continue
		var f := FileAccess.open(cfg_path, FileAccess.READ)
		if f == null:
			continue
		var parsed = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			var d: Dictionary = parsed
			_cred_product_id = String(d.get("product_id", PRODUCT_ID)).strip_edges()
			_cred_sandbox_id = String(d.get("sandbox_id", SANDBOX_ID)).strip_edges()
			_cred_deployment_id = String(d.get("deployment_id", DEPLOYMENT_ID)).strip_edges()
			_cred_client_id = String(d.get("client_id", CLIENT_ID)).strip_edges()
			_cred_client_secret = String(d.get("client_secret", CLIENT_SECRET)).strip_edges()
			_cred_encryption_key = String(d.get("encryption_key", ENCRYPTION_KEY)).strip_edges()
			_nick_api_url = String(d.get("nick_api_url", "")).strip_edges().trim_suffix("/")
			return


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
	return Engine.has_singleton("IEOS")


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


## Initialise HPlatform + Connexion anonyme Device ID via HAuth.login_anonymous_async().
## Attend réellement la fin de la connexion avant de retourner true !
func ensure_eos_ready_async(display_name: String) -> bool:
	if not is_eos_plugin_installed():
		eos_login_changed.emit(false, "Plugin EOSG absent")
		return false
	if not is_eos_configured():
		eos_login_changed.emit(false, "Clés Epic non configurées")
		return false

	# Si une connexion est déjà en cours, attendre qu'elle finisse
	while _eos_login_in_flight:
		await get_tree().process_frame
		if HAuth.is_logged_in():
			local_puid = HAuth.product_user_id
			eos_logged_in = true
			return true

	if HPlatform.is_ready() and HAuth.is_logged_in():
		local_puid = HAuth.product_user_id
		eos_initialized = true
		eos_logged_in = true
		return true

	_eos_login_in_flight = true
	last_eos_error = ""
	if not HPlatform.is_ready():
		# Créer explicitement le dossier cache EOS (obligatoire sur Android !)
		DirAccess.make_dir_recursive_absolute(HPlatform.cache_directory)
		# Garder le salon vocal RTC actif même si une fenêtre système/permission Android apparaît !
		HPlatform.rtc_options_background_mode = EOS.Platform.RTCBackgroundMode.KeepRoomsAlive
		var creds := HCredentials.new()
		creds.product_name = "PITT NATIVE"
		creds.product_version = String(ProjectSettings.get_setting("application/config/version", "1.3.0"))
		creds.product_id = _cred_product_id
		creds.sandbox_id = _cred_sandbox_id
		creds.deployment_id = _cred_deployment_id
		creds.client_id = _cred_client_id
		creds.client_secret = _cred_client_secret
		creds.encryption_key = _cred_encryption_key
		var ok_plat: bool = await HPlatform.setup_eos_async(creds)
		if not ok_plat and not HPlatform.is_ready():
			_eos_login_in_flight = false
			last_eos_error = "EOS Init: %s (plug=%s)" % [EOS.result_str(HPlatform.last_result), str(Engine.has_singleton("EOSG"))]
			eos_login_changed.emit(false, last_eos_error)
			return false
		eos_initialized = true
		# Autoriser les relais P2P EOS (indispensable en 4G/5G et derrière NAT strict !)
		HP2P.set_relay_control(EOS.P2P.RelayControl.AllowRelays)

	if not HAuth.is_logged_in():
		var clean_nick := TextSanitizer.sanitize_fallback(display_name, "Worker")
		var ok_login: bool = await HAuth.login_anonymous_async(clean_nick)
		if not ok_login or not HAuth.is_logged_in():
			_eos_login_in_flight = false
			eos_logged_in = false
			last_eos_error = "EOS Login: %s" % EOS.result_str(HAuth.last_result)
			eos_login_changed.emit(false, last_eos_error)
			return false

	local_puid = HAuth.product_user_id
	eos_logged_in = true
	_eos_login_in_flight = false
	start_metrics_session(display_name)
	eos_login_changed.emit(true, "Connecté EOS")
	refresh_audio_input_devices()
	return true


func _connect_rtc_signals() -> void :
	if not Engine.has_singleton("IEOS"):
		return
	var ieos: Object = Engine.get_singleton("IEOS")
	if ieos.has_signal("rtc_audio_interface_audio_devices_changed") and not ieos.is_connected("rtc_audio_interface_audio_devices_changed", _on_audio_devices_changed):
		ieos.connect("rtc_audio_interface_audio_devices_changed", _on_audio_devices_changed)
	if ieos.has_signal("rtc_audio_interface_participant_updated") and not ieos.is_connected("rtc_audio_interface_participant_updated", _on_rtc_participant_updated):
		ieos.connect("rtc_audio_interface_participant_updated", _on_rtc_participant_updated)
	if ieos.has_signal("lobby_interface_rtc_room_connection_changed") and not ieos.is_connected("lobby_interface_rtc_room_connection_changed", _on_rtc_room_connection_changed):
		ieos.connect("lobby_interface_rtc_room_connection_changed", _on_rtc_room_connection_changed)


func _on_rtc_room_connection_changed(data: Dictionary) -> void :
	if not voice_active_in_lobby:
		return
	if bool(data.get("is_connected", false)):
		refresh_audio_input_devices()
		_apply_input_device_settings()
		var want_tx: bool = (voice_mode == VoiceMode.CONTINUOUS and not local_mic_muted) or (voice_mode == VoiceMode.PUSH_TO_TALK and (_ptt_hw_held or _ptt_touch_held))
		_set_rtc_sending(want_tx, true)


# ==============================================================================
# 2. CODES DE SALLE & REGISTRE JOUEURS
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
	current_room_private = false
	desired_room_password = ""
	current_eos_lobby_id = ""
	current_rtc_room_name = ""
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
	for p in OS.get_granted_permissions():
		if String(p).ends_with("RECORD_AUDIO"):
			mic_permission_granted = true
			return
	OS.request_permissions()
	mic_permission_granted = false


func start_voice_session(lobby_id: String, rtc_room: String = "") -> void :
	if current_mode != NetMode.ONLINE_EOS:
		voice_active_in_lobby = false
		return
	current_eos_lobby_id = lobby_id
	current_rtc_room_name = rtc_room if rtc_room != "" else lobby_id
	request_android_mic_permission()
	voice_active_in_lobby = true
	_ptt_hw_held = false
	_ptt_touch_held = false
	_ptt_grace_timer = 0.0
	_currently_transmitting = false
	refresh_audio_input_devices()
	# S'assurer que la réception vocale globale est bien activée pour toute la salle RTC
	if HPlatform.is_ready() and local_puid != "" and current_rtc_room_name != "":
		var r_opts := EOS.RTCAudio.UpdateReceivingOptions.new()
		r_opts.local_user_id = local_puid
		r_opts.room_name = current_rtc_room_name
		r_opts.participant_id = ""
		r_opts.audio_enabled = true
		EOS.RTCAudio.RTCAudioInterface.update_receiving(r_opts)
	var want_tx: bool = (voice_mode == VoiceMode.CONTINUOUS and not local_mic_muted)
	_set_rtc_sending(want_tx, true)
	# Re-synchronise après connexion asynchrone de la salle RTC EOS
	get_tree().create_timer(1.5).timeout.connect(func():
		if voice_active_in_lobby:
			var cur_want: bool = (voice_mode == VoiceMode.CONTINUOUS and not local_mic_muted) or (voice_mode == VoiceMode.PUSH_TO_TALK and (_ptt_hw_held or _ptt_touch_held))
			_set_rtc_sending(cur_want, true))
	voice_state_changed.emit()


func stop_voice_session() -> void :
	_set_rtc_sending(false, true)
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


func _recheck_android_mic_permission() -> void :
	if mic_permission_granted or not OS.has_feature("android"):
		return
	for p in OS.get_granted_permissions():
		if String(p).ends_with("RECORD_AUDIO"):
			mic_permission_granted = true
			refresh_audio_input_devices()
			_apply_input_device_settings()
			return


func set_touch_ptt_pressed(pressed: bool) -> void :
	if not voice_active_in_lobby:
		return
	_recheck_android_mic_permission()
	if voice_mode == VoiceMode.PUSH_TO_TALK:
		_ptt_touch_held = pressed
		if pressed:
			_ptt_grace_timer = PTT_RELEASE_GRACE_S
			_set_rtc_sending(true, true)
		else:
			_ptt_grace_timer = PTT_RELEASE_GRACE_S
	elif pressed:
		toggle_local_mute()


func toggle_local_mute() -> void :
	_recheck_android_mic_permission()
	local_mic_muted = not local_mic_muted
	if voice_mode == VoiceMode.CONTINUOUS and voice_active_in_lobby:
		_set_rtc_sending(not local_mic_muted, true)
	_save_voice_settings()
	voice_state_changed.emit()


func set_voice_mode(mode: int) -> void :
	voice_mode = clampi(mode, VoiceMode.CONTINUOUS, VoiceMode.PUSH_TO_TALK)
	if voice_active_in_lobby:
		if voice_mode == VoiceMode.PUSH_TO_TALK:
			_set_rtc_sending(false, true)
		else:
			_set_rtc_sending(not local_mic_muted, true)
	_save_voice_settings()
	voice_state_changed.emit()


func _set_rtc_sending(enabled: bool, force: bool = false) -> void :
	if not force and _currently_transmitting == enabled:
		return
	_currently_transmitting = enabled
	if HPlatform.is_ready() and local_puid != "" and current_rtc_room_name != "":
		var opts := EOS.RTCAudio.UpdateSendingOptions.new()
		opts.local_user_id = local_puid
		opts.room_name = current_rtc_room_name
		opts.audio_status = EOS.RTCAudio.RTCAudioStatus.Enabled if enabled else EOS.RTCAudio.RTCAudioStatus.Disabled
		EOS.RTCAudio.RTCAudioInterface.update_sending(opts)
	voice_state_changed.emit()


func refresh_audio_input_devices() -> void :
	_refresh_audio_input_devices_async()


func _refresh_audio_input_devices_async() -> void :
	available_input_devices.clear()
	if HPlatform.is_ready():
		var q_opts := EOS.RTCAudio.QueryInputDevicesInformationOptions.new()
		await EOS.RTCAudio.RTCAudioInterface.query_input_devices_information(q_opts).completed
		var cnt: int = EOS.RTCAudio.RTCAudioInterface.get_input_devices_count()
		for i in range(cnt):
			var c_opts := EOS.RTCAudio.CopyInputDeviceInformationByIndexOptions.new()
			c_opts.device_index = i
			var info: Dictionary = EOS.RTCAudio.RTCAudioInterface.copy_input_device_information_by_index(c_opts)
			if EOS.is_success(info) and info.get("input_device_information") != null:
				var dev: Dictionary = info["input_device_information"]
				var did := String(dev.get("device_id", ""))
				var dname := String(dev.get("device_name", "Microphone"))
				available_input_devices.append({
					"id": did,
					"name": dname,
					"priority": _classify_mic_priority(dname),
				})
	if available_input_devices.is_empty():
		available_input_devices.append({"id": "", "name": "Default Microphone", "priority": 2})

	available_input_devices.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["priority"]) < int(b["priority"]))

	var still_present := false
	for d in available_input_devices:
		if String(d["id"]) == selected_input_device_id:
			still_present = true
			break
	if not still_present and not available_input_devices.is_empty():
		selected_input_device_id = String(available_input_devices[0]["id"])
		if selected_input_device_id != "":
			_apply_input_device_settings()

	audio_devices_refreshed.emit(available_input_devices)


func _classify_mic_priority(dev_name: String) -> int:
	var low := dev_name.to_lower()
	if low.contains("bluetooth") or low.contains("bt ") or low.contains("airpods") or low.contains("buds") or low.contains("hands-free") or low.contains("headset sco"):
		return 3
	if low.contains("usb") or low.contains("wired") or low.contains("headset") or low.contains("external") or low.contains("jack") or low.contains("aux") or low.contains("rode") or low.contains("hyperx"):
		return 1
	return 2


func select_input_device(device_id: String) -> void :
	selected_input_device_id = device_id
	_apply_input_device_settings()
	_save_voice_settings()


func _apply_input_device_settings() -> void :
	if not HPlatform.is_ready() or local_puid == "" or selected_input_device_id == "":
		return
	var opts := EOS.RTCAudio.SetInputDeviceSettingsOptions.new()
	opts.local_user_id = local_puid
	opts.real_device_id = selected_input_device_id
	opts.platform_aec = true
	EOS.RTCAudio.RTCAudioInterface.set_input_device_settings(opts)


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
	if HPlatform.is_ready() and local_puid != "" and current_rtc_room_name != "":
		var opts := EOS.RTCAudio.UpdateReceivingOptions.new()
		opts.local_user_id = local_puid
		opts.room_name = current_rtc_room_name
		opts.participant_id = uid
		opts.audio_enabled = not muted
		EOS.RTCAudio.RTCAudioInterface.update_receiving(opts)
	voice_state_changed.emit()


func set_participant_volume(uid: String, vol_0_to_1: float) -> void :
	var v := clampf(vol_0_to_1, 0.0, 1.0)
	if not _participant_voice.has(uid):
		_participant_voice[uid] = {"muted": false, "volume": 1.0, "speaking": false}
	_participant_voice[uid]["volume"] = v
	if HPlatform.is_ready() and local_puid != "" and current_rtc_room_name != "":
		var opts := EOS.RTCAudio.UpdateParticipantVolumeOptions.new()
		opts.local_user_id = local_puid
		opts.room_name = current_rtc_room_name
		opts.participant_id = uid
		opts.volume = v * 100.0
		EOS.RTCAudio.RTCAudioInterface.update_participant_volume(opts)


# ==============================================================================
# 5. TOUCHE MANETTE / CLAVIER PUSH-TO-TALK (user://voice_settings.cfg)
# ==============================================================================

func _ensure_ptt_input_action() -> void :
	if not InputMap.has_action(ptt_action_name):
		InputMap.add_action(ptt_action_name)
	if InputMap.action_get_events(ptt_action_name).is_empty():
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


const LEADERBOARD_ID: String = "top_players"
const LEADERBOARD_STAT_NAME: String = "pitt_score"
const LEADERBOARD_MAX_RECORDS: int = 50

signal leaderboard_updated(data: Dictionary)

var _metrics_session_active: bool = false
var _metrics_account_id: String = ""
var _lb_query_in_flight: bool = false
var cached_leaderboard: Dictionary = {}

func _exit_tree() -> void :
	end_metrics_session()


func get_saved_player_name() -> String:
	if Net and Net.transport and Net.transport.has_method("local_name"):
		var n := String(Net.transport.call("local_name")).strip_edges()
		if n != "":
			return TextSanitizer.sanitize_fallback(n, "Worker")
	var cfg := ConfigFile.new()
	if cfg.load("user://lan_profile.cfg") == OK:
		var saved := String(cfg.get_value("lan", "nickname", "")).strip_edges()
		if saved != "":
			return TextSanitizer.sanitize_fallback(saved, "Worker")
	return "Worker"


func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		end_metrics_session()
	elif what == NOTIFICATION_APPLICATION_RESUMED and eos_logged_in and not _metrics_session_active:
		start_metrics_session(get_saved_player_name())


func start_metrics_session(display_name: String = "Worker") -> void :
	if _metrics_session_active or not eos_logged_in or local_puid == "" or not is_eos_plugin_installed():
		return
	var opts := EOS.Metrics.BeginPlayerSessionOptions.new()
	opts.account_id_type = EOS.Metrics.MetricsAccountIdType.External
	opts.account_id = local_puid
	opts.display_name = TextSanitizer.sanitize_fallback(display_name, "Worker")
	opts.controller_type = EOS.Metrics.UserControllerType.TouchControl if OS.has_feature("android") else EOS.Metrics.UserControllerType.MouseKeyboard
	opts.server_ip = ""
	opts.game_session_id = ""
	var res: int = EOS.Metrics.MetricsInterface.begin_player_session(opts)
	if res == EOS.Result.Success:
		_metrics_session_active = true
		_metrics_account_id = local_puid


func end_metrics_session() -> void :
	if not _metrics_session_active or _metrics_account_id == "" or not is_eos_plugin_installed():
		return
	var opts := EOS.Metrics.EndPlayerSessionOptions.new()
	opts.account_id_type = EOS.Metrics.MetricsAccountIdType.External
	opts.account_id = _metrics_account_id
	EOS.Metrics.MetricsInterface.end_player_session(opts)
	_metrics_session_active = false


func get_nick_api_url() -> String:
	return _nick_api_url


func sync_nickname_to_directory(puid: String, nick: String) -> void :
	if _nick_api_url == "" or puid == "" or nick.strip_edges().length() < 3:
		return
	var http := HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	var body := JSON.stringify({"puid": puid.to_lower(), "name": nick.strip_edges()})
	var headers := PackedStringArray(["Content-Type: application/json"])
	http.request_completed.connect( func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free())
	var err := http.request(_nick_api_url + "/set", headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		http.queue_free()


func fetch_nicknames_from_directory_async(puids: Array) -> Dictionary:
	if _nick_api_url == "" or puids.is_empty():
		return {}
	var http := HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	var body := JSON.stringify({"puids": puids})
	var headers := PackedStringArray(["Content-Type: application/json"])
	var err := http.request(_nick_api_url + "/lookup", headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		http.queue_free()
		return {}
	var res: Array = await http.request_completed
	http.queue_free()
	if res.size() < 4 or int(res[1]) != 200:
		return {}
	var parsed: Variant = JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())
	if parsed is Dictionary and parsed.get("names") is Dictionary:
		return parsed["names"]
	return {}


const SCORE_SUFFIXES := ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td", "Qad", "Qid"]

static func encode_bigint_score(raw_digits: String) -> int:
	# Monotonic hybrid encoding inside EOS signed int32:
	# - < 1,000,000 -> stored verbatim (100% backwards-compatible with existing EOS scores!)
	# - >= 1,000,000 -> 1_000_000 + (digits - 7) * 10_000 + top_4_digits (exact monotonic sort up to 10^200,000!)
	var s := raw_digits.strip_edges().trim_prefix("-")
	var dot := s.find(".")
	if dot >= 0:
		s = s.substr(0, dot)
	s = s.lstrip("0")
	if s == "" or not s.is_valid_int() and s.length() <= 18:
		# Strip any non-digit chars safely
		var clean := ""
		for i in range(s.length()):
			var ch := s[i]
			if ch >= "0" and ch <= "9":
				clean += ch
		s = clean.lstrip("0")
	if s == "":
		return 0
	var n := s.length()
	if n <= 6:
		return clampi(int(s), 0, 999999)
	var top4 := int(s.substr(0, 4))
	var exp := mini(n - 7, 213000)
	return clampi(1000000 + exp * 10000 + top4, 1001000, 2147483647)


static func format_encoded_score(encoded: int) -> String:
	if encoded <= 0:
		return "0"
	if encoded < 1000000:
		if encoded < 1000:
			return str(encoded)
		var whole := encoded / 1000
		var dec := (encoded % 1000) / 100
		if whole >= 100 or dec == 0:
			return "%dK" % whole
		return "%d.%dK" % [whole, dec]
	var rem := encoded - 1000000
	var exp := rem / 10000
	var top4 := clampi(rem % 10000, 1000, 9999)
	var total_digits := exp + 7
	var tier := (total_digits - 1) / 3
	var head := total_digits - tier * 3 # 1, 2, or 3
	var d4 := str(top4)
	var suffix := String(SCORE_SUFFIXES[tier]) if tier < SCORE_SUFFIXES.size() else ("e%d" % (total_digits - 1))
	if head == 1:
		var frac2 := d4.substr(1, 2).rstrip("0")
		return ("%s.%s%s" % [d4.substr(0, 1), frac2, suffix]) if frac2 != "" else ("%s%s" % [d4.substr(0, 1), suffix])
	elif head == 2:
		var frac1 := d4.substr(2, 1)
		return ("%s.%s%s" % [d4.substr(0, 2), frac1, suffix]) if frac1 != "0" else ("%s%s" % [d4.substr(0, 2), suffix])
	return "%s%s" % [d4.substr(0, 3), suffix]


func submit_leaderboard_score_async(score: int) -> bool:
	if not eos_logged_in or local_puid == "" or not is_eos_plugin_installed():
		return false
	var clamped: int = clampi(score, 0, 2147483647)
	if clamped <= 0:
		return false
	var opts := EOS.Stats.IngestStatOptions.new()
	opts.local_user_id = local_puid
	opts.target_user_id = local_puid
	opts.stats = [{"stat_name": LEADERBOARD_STAT_NAME, "ingest_amount": clamped}]
	var ret: Dictionary = await EOS.Stats.StatsInterface.ingest_stat(opts).completed
	return EOS.is_success(ret)


func fetch_top50_leaderboard_async() -> Dictionary:
	if _lb_query_in_flight:
		return cached_leaderboard
	if not eos_logged_in or local_puid == "" or not is_eos_plugin_installed():
		return {"ok": false, "records": [], "my_rank": 0, "my_score": 0, "error": "offline"}
	_lb_query_in_flight = true
	var q_opts := EOS.Leaderboards.QueryLeaderboardRanksOptions.new()
	q_opts.local_user_id = local_puid
	q_opts.leaderboard_id = LEADERBOARD_ID
	var ret: Dictionary = await EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_ranks(q_opts).completed
	if not EOS.is_success(ret):
		_lb_query_in_flight = false
		var err_data := {"ok": false, "records": [], "my_rank": 0, "my_score": 0, "error": EOS.result_str(ret)}
		cached_leaderboard = err_data
		leaderboard_updated.emit(err_data)
		return err_data

	var raw_records: Array = EOS.Leaderboards.LeaderboardsInterface.copy_all_leaderboard_records()
	var records: Array[Dictionary] = []
	var my_rank: int = 0
	var my_score: int = 0
	for rec in raw_records:
		var puid: String = String(rec.get("user_id", ""))
		var rnk: int = int(rec.get("rank", 0))
		var sc: int = int(rec.get("score", 0))
		var nm: String = String(rec.get("user_display_name", ""))
		if nm.strip_edges() == "":
			nm = "Worker"
		else:
			nm = TextSanitizer.sanitize_fallback(nm, "Worker")
		if puid == local_puid:
			my_rank = rnk
			my_score = sc
		if records.size() < LEADERBOARD_MAX_RECORDS:
			records.append({
				"rank": rnk,
				"name": nm,
				"score": sc,
				"puid": puid,
				"is_me": puid == local_puid,
			})

	# If player is ranked outside returned records, query their own exact score
	if my_rank == 0:
		var u_opts := EOS.Leaderboards.QueryLeaderboardUserScoresOptions.new()
		u_opts.local_user_id = local_puid
		u_opts.user_ids = PackedStringArray([local_puid])
		u_opts.stat_info = [{"stat_name": LEADERBOARD_STAT_NAME, "aggregation": EOS.Leaderboards.LeaderboardAggregation.Max}]
		var u_ret: Dictionary = await EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_user_scores(u_opts).completed
		if EOS.is_success(u_ret):
			var c_opts := EOS.Leaderboards.CopyLeaderboardUserScoreByUserIdOptions.new()
			c_opts.user_id = local_puid
			c_opts.stat_name = LEADERBOARD_STAT_NAME
			var sc_ret: Dictionary = EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_user_score_by_user_id(c_opts)
			if EOS.is_success(sc_ret) and sc_ret.has("leaderboard_user_score"):
				my_score = int(sc_ret["leaderboard_user_score"].get("score", 0))

	_lb_query_in_flight = false
	# Resolve real custom nicknames from the optional directory service (configured locally)
	var puid_list: Array = []
	for r in records:
		var p := String(r.get("puid", "")).to_lower()
		if p != "":
			puid_list.append(p)
	var resolved_names: Dictionary = await fetch_nicknames_from_directory_async(puid_list)
	for r in records:
		var p := String(r.get("puid", "")).to_lower()
		if resolved_names.has(p):
			var custom_n := TextSanitizer.sanitize_fallback(String(resolved_names[p]), "")
			if custom_n != "":
				r["name"] = custom_n
	var out := {
		"ok": true,
		"records": records,
		"my_rank": my_rank,
		"my_score": my_score,
		"error": "",
	}
	cached_leaderboard = out
	leaderboard_updated.emit(out)
	return out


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
