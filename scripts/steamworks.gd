extends Node


const APP_ID_DEMO: int = 4636730
const APP_ID_FULL: int = 4026250
const APP_ID_PLAYTEST: int = 4953030


const STEAM_LANG_TO_LOCALE: = {
	"english": "en", 
	"french": "fr", 
	"schinese": "cn", 
	"tchinese": "cn", 
	"spanish": "es", 
	"latam": "es", 
	"polish": "pl", 
	"russian": "ru", 
	"german": "de", 
	"brazilian": "pt-br", 
	"portuguese": "pt-br", 
	"japanese": "jp", 
	"koreana": "ko", 
}


const PHASE_PRESENCE_TOKEN: = {
	1: "#Status_Duck", 
	2: "#Status_Cash", 
	3: "#Status_Pinata", 
	4: "#Status_Anomaly", 
}

const PRESENCE_INTERVAL: = 0.3
const MONEY_SUFFIX: = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]

const TRACKED_INT_STATS: = ["sessions_started", "sessions_completed", "products_crafted_total", "peak_combo"]
const TRACKED_FLOAT_STATS: = ["lifetime_revenue"]









const ACH_STAT: = {
	"QWACK": {"stat": "products_consumed.duck", "threshold": 1}, 
	"MORE": {"stat": "max_combo", "threshold": 100}, 
	"EXTRA": {"stat": "max_combo", "threshold": 200}, 
	"MEGA": {"stat": "max_combo", "threshold": 300}, 
	"GAMBLING": {"stat": "total_wodden_gambling_crates", "threshold": 10}, 
	"RICH": {"stat": "total_money_gained", "threshold": 1000000000000}, 
	"FAST": {"stat": "peak_production_rate", "threshold": 400}, 
	"STUFFED": {"stat": "total_products_consumed", "threshold": 15000}, 
}

const ACH_KEYPAD: = "SECRET"


const ACH_PHASE: = {
	2: "KACHING", 
	3: "FIESTA", 
	4: "WEIRD", 
}



const ACH_GATE: = {
	"gate_shutters": "UP", 
	"gate_weight_plate": "HEAVY", 
	"gate_power_generator": "OPEN", 
}



const ACH_FLOOR: = {
	"MESS": 500, 
	"LAG": 1000, 
}
const FLOOR_CHECK_INTERVAL: = 1.0




const CONSUMERISM_UPGRADES: = [
	"sprint", "slide", "jump", "crouch", "throw", "equip", "luck", 
	"sticky tools", "reset_rotation", "snap_grid", "prop_surf", "remote_tier", 
	"panel_rack", 
]
const CONSUMERISM_TOOLS: = [
	"box", "broom", "sponge", "magnet", "fan", "panel", "press", "trading", 
	"remote", "piston", "spring_pad", "vacuum", "cannon", "tractor_beam", 
	"gravity_inverter", "orbit_tool", "portal", "auto_crafter", "scheduler", 
	"qa_arm", 
]
const CONSUMERISM_TOYS: = [
	"golf_club", "bumper", "stat_sign", "feed_camera", "feed_screen", 
	"basketball_hoop", "gambling_wodden_crate", "gambling_metal_crate", 
	"gambling_plush_crate", "gambling_anomaly_crate", "speed_radar", 
	"bowling_pin_set", "disco_ball", "golden_duck_statue", 
	"stat_sign_big", "feed_screen_big", 
]

const CONSUMERISM_SINGLETONS: = {
	"press": "is_press_spawned", 
	"trading": "is_trading_terminal_spawned", 
	"bowling_pin_set": "is_bowling_set_spawned", 
}

const ACH_ENDING: = {"main": "END_MAIN", "secret": "END_SECRET", "demo": "END"}

var is_steam_initialized: bool = false
var is_steam_deck: bool = false

var _presence_accum: float = 0.0
var _presence_last: String = ""
var _group_last: String = ""

const STATS_PROBE_INTERVAL: = 0.25
const STATS_PROBE_TIMEOUT: = 20.0

var _stats_ready: bool = false
var _pending_unlocks: Array[String] = []
var _probe_ids: Array = []
var _probe_accum: float = 0.0
var _probe_elapsed: float = 0.0



const ACH_SAVE_PATH := "user://achievements.cfg"
const ACH_CATALOG: Array[Dictionary] = [
	{"id": "QWACK", "icon": "🦆", "en": ["First Quack", "Feed your first Duck to the Pit"], "fr": ["Premier Coin-Coin", "Jetez votre premier Canard dans le Trou"], "es": ["Primer Cuac", "Lanza tu primer Pato al Pozo"]},
	{"id": "KACHING", "icon": "💵", "en": ["Ka-Ching!", "Reach Phase 2 (Cash)"], "fr": ["Ka-Ching !", "Atteignez la Phase 2 (Billets)"], "es": ["¡Ka-Ching!", "Alcanza la Fase 2 (Dinero)"]},
	{"id": "FIESTA", "icon": "🪅", "en": ["Fiesta!", "Reach Phase 3 (Piñata)"], "fr": ["Fiesta !", "Atteignez la Phase 3 (Piñata)"], "es": ["¡Fiesta!", "Alcanza la Fase 3 (Piñata)"]},
	{"id": "WEIRD", "icon": "🌀", "en": ["Getting Weird", "Reach Phase 4 (Anomaly)"], "fr": ["Ça Devient Bizarre", "Atteignez la Phase 4 (Anomalie)"], "es": ["Algo Raro", "Alcanza la Fase 4 (Anomalía)"]},
	{"id": "MORE", "icon": "🔥", "en": ["More!", "Reach a 100x Combo"], "fr": ["Encore !", "Atteignez un Combo x100"], "es": ["¡Más!", "Alcanza un Combo x100"]},
	{"id": "EXTRA", "icon": "⚡", "en": ["Extra!", "Reach a 200x Combo"], "fr": ["Extra !", "Atteignez un Combo x200"], "es": ["¡Extra!", "Alcanza un Combo x200"]},
	{"id": "MEGA", "icon": "💥", "en": ["MEGA Combo", "Reach a 300x Combo"], "fr": ["MÉGA Combo", "Atteignez un Combo x300"], "es": ["MEGA Combo", "Alcanza un Combo x300"]},
	{"id": "GAMBLING", "icon": "🎲", "en": ["High Roller", "Open 10 Wooden Gambling Crates"], "fr": ["Gros Joueur", "Ouvrez 10 Caisses Mystères en bois"], "es": ["Apostador", "Abre 10 Cajas de Apuesta de madera"]},
	{"id": "FAST", "icon": "🏎️", "en": ["Overdrive", "Reach 400 items/min production rate"], "fr": ["Surrégime", "Atteignez 400 objets/min"], "es": ["Sobremarcha", "Alcanza 400 objetos/min"]},
	{"id": "STUFFED", "icon": "📦", "en": ["Stuffed", "Feed 15,000 products to the Pit"], "fr": ["Gavé", "Envoyez 15 000 objets dans le Trou"], "es": ["Lleno", "Envía 15 000 objetos al Pozo"]},
	{"id": "RICH", "icon": "💰", "en": ["Trillionaire", "Earn 1 Trillion $ total"], "fr": ["Trillionnaire", "Gagnez 1 Trillion de $ au total"], "es": ["Trillonario", "Gana 1 Trillón de $ en total"]},
	{"id": "UP", "icon": "🚪", "en": ["Shutters Up", "Open the Shutters Gate"], "fr": ["Volets Levés", "Ouvrez la porte des Volets"], "es": ["Persianas Arriba", "Abre la puerta de Persianas"]},
	{"id": "HEAVY", "icon": "🏋️", "en": ["Heavy Duty", "Open the Weight Plate Gate"], "fr": ["Poids Lourd", "Ouvrez la porte à Plaque de Poids"], "es": ["Peso Pesado", "Abre la puerta de Placa de Peso"]},
	{"id": "OPEN", "icon": "🔌", "en": ["Powered Up", "Open the Power Generator Gate"], "fr": ["Sous Tension", "Ouvrez la porte du Générateur"], "es": ["Con Energía", "Abre la puerta del Generador"]},
	{"id": "INVISIBLE", "icon": "🔦", "en": ["Ultraviolet", "Unlock the UV Lamp"], "fr": ["Ultraviolet", "Débloquez la Lampe UV"], "es": ["Ultravioleta", "Desbloquea la Lámpara UV"]},
	{"id": "SECRET", "icon": "🔢", "en": ["Hidden Code", "Reveal the secret keypad"], "fr": ["Code Caché", "Révélez le clavier secret"], "es": ["Código Oculto", "Revela el teclado secreto"]},
	{"id": "LOOP", "icon": "♾️", "en": ["Infinite Loop", "Solve the Loop Puzzle"], "fr": ["Boucle Infinie", "Résolvez l'énigme de la Boucle"], "es": ["Bucle Infinito", "Resuelve el puzle del Bucle"]},
	{"id": "BAD", "icon": "📷", "en": ["Bad Employee", "Destroy a Security Camera"], "fr": ["Mauvais Employé", "Détruisez une caméra de sécurité"], "es": ["Mal Empleado", "Destruye una cámara de seguridad"]},
	{"id": "MESS", "icon": "🧹", "en": ["What a Mess", "Have 500 products on the floor"], "fr": ["Quel Bazar", "Ayez 500 objets au sol en même temps"], "es": ["Qué Desorden", "Ten 500 objetos en el suelo"]},
	{"id": "LAG", "icon": "🔥", "en": ["Stress Test", "Have 1,000 products on the floor"], "fr": ["Stress Test", "Ayez 1 000 objets au sol en même temps"], "es": ["Prueba de Estrés", "Ten 1 000 objetos en el suelo"]},
	{"id": "CONSUMERISM", "icon": "🛒", "en": ["Consumerism", "Buy every Upgrade, Tool and Toy"], "fr": ["Consumérisme", "Achetez chaque amélioration, outil et jouet"], "es": ["Consumismo", "Compra todas las mejoras, herramientas y juguetes"]},
	{"id": "END_MAIN", "icon": "🏁", "en": ["Shift Complete", "Complete the Main Ending"], "fr": ["Fin de Service", "Terminez la Fin Principale"], "es": ["Turno Completo", "Completa el Final Principal"]},
	{"id": "END_SECRET", "icon": "👑", "en": ["True Ending", "Complete the Secret Ending"], "fr": ["Vraie Fin", "Terminez la Fin Secrète"], "es": ["Final Verdadero", "Completa el Final Secreto"]},
]

signal achievement_unlocked(api_name: String)

var _granted: Dictionary = {}
var _floor_accum: float = 0.0
var _toast_layer: CanvasLayer = null
var _toast_queue: Array[String] = []
var _toast_busy: bool = false


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_probe_ids()
	_load_local_achievements()
	initialize_steam()
	call_deferred("_connect_progression")
	call_deferred("_connect_achievements")
	call_deferred("_connect_overlay")


func initialize_steam() -> void :
	# Native Android local achievements engine (no Steam runtime needed!)
	is_steam_initialized = false
	is_steam_deck = false
	_stats_ready = true
	set_process(_has_pending_floor_achievement())


func _load_local_achievements() -> void :
	var cfg := ConfigFile.new()
	if cfg.load(ACH_SAVE_PATH) == OK:
		for k in cfg.get_section_keys("unlocked"):
			if bool(cfg.get_value("unlocked", k, false)):
				_granted[String(k)] = true


func _save_local_achievements() -> void :
	var cfg := ConfigFile.new()
	for k in _granted.keys():
		if _granted[k]:
			cfg.set_value("unlocked", String(k), true)
	cfg.save(ACH_SAVE_PATH)


func get_achievement_info(api_name: String) -> Dictionary:
	var loc := LocalizationManager.get_locale().to_lower() if LocalizationManager else "en"
	var key := "fr" if loc.begins_with("fr") else ("es" if loc.begins_with("es") else "en")
	for entry in ACH_CATALOG:
		if String(entry["id"]) == api_name:
			var pair: Array = entry.get(key, entry["en"])
			return {
				"id": api_name,
				"icon": String(entry["icon"]),
				"title": String(pair[0]),
				"desc": String(pair[1]),
				"unlocked": bool(_granted.get(api_name, false)),
			}
	return {"id": api_name, "icon": "🏆", "title": api_name, "desc": "", "unlocked": bool(_granted.get(api_name, false))}


func get_all_achievements() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in ACH_CATALOG:
		out.append(get_achievement_info(String(entry["id"])))
	return out


func get_unlocked_count() -> int:
	var c := 0
	for entry in ACH_CATALOG:
		if bool(_granted.get(String(entry["id"]), false)):
			c += 1
	return c


func get_total_count() -> int:
	return ACH_CATALOG.size()


func _apply_steam_language() -> void :
	return









func _connect_overlay() -> void :
	return


func _on_overlay_toggled(active: bool, _user_initiated: bool, _app_id: int) -> void :
	_handle_overlay(active)


func _on_overlay_toggled_legacy(active: bool) -> void :
	_handle_overlay(active)




func _handle_overlay(active: bool) -> void :
	if active:
		MenuManager.request_auto_pause()



func _connect_progression() -> void :
	if is_steam_initialized and is_instance_valid(GameProgression):
		if not GameProgression.phase_changed.is_connected(set_phase_presence):
			GameProgression.phase_changed.connect(set_phase_presence)

		set_phase_presence(GameProgression.current_phase)


func set_phase_presence(_phase: int) -> void :
	_push_presence(true)





func _push_presence(_force: bool = false) -> void :
	return




func _abbrev_money(value) -> String:
	var digits: String = value.to_plain_string() if value is BigInt else str(int(value))
	digits = digits.trim_prefix("-")

	var length: = digits.length()

	if length <= 3:
		return digits

	var tier: = (length - 1) / 3

	if tier >= MONEY_SUFFIX.size():
		return "∞"

	var head: = length - tier * 3
	var whole: = digits.substr(0, head)
	var frac: = digits.substr(head, 1)

	if head == 3 or frac == "0":
		return whole + MONEY_SUFFIX[tier]

	return "%s.%s%s" % [whole, frac, MONEY_SUFFIX[tier]]


func clear_presence() -> void :
	_group_last = ""


func _coop_players() -> int:
	var net = get_node_or_null("/root/Net")

	if net == null or not net.in_session():
		return 1

	return int(net.player_count())


func _push_group() -> void :
	return


func unlock_achievement(api_name: String) -> void :
	if _granted.get(api_name, false):
		return

	_granted[api_name] = true
	_save_local_achievements()
	achievement_unlocked.emit(api_name)
	_queue_achievement_toast(api_name)
	if not _has_pending_floor_achievement():
		set_process(false)
	print("[Achievements] Unlocked: %s" % api_name)


func _queue_achievement_toast(api_name: String) -> void :
	_toast_queue.append(api_name)
	if not _toast_busy:
		_show_next_achievement_toast()


func _show_next_achievement_toast() -> void :
	if _toast_queue.is_empty():
		_toast_busy = false
		return
	_toast_busy = true
	var api_name: String = _toast_queue.pop_front()
	var info := get_achievement_info(api_name)
	var loc := LocalizationManager.get_locale().to_lower() if LocalizationManager else "en"
	var header_txt := "SUCCÈS DÉBLOQUÉ !" if loc.begins_with("fr") else ("¡LOGRO DESBLOQUEADO!" if loc.begins_with("es") else "ACHIEVEMENT UNLOCKED!")

	if _toast_layer == null or not is_instance_valid(_toast_layer):
		_toast_layer = CanvasLayer.new()
		_toast_layer.name = "AchievementToastLayer"
		_toast_layer.layer = 135
		add_child(_toast_layer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.custom_minimum_size = Vector2(460, 74)
	panel.offset_left = -230.0
	panel.offset_right = 230.0
	panel.offset_top = -90.0
	panel.offset_bottom = -16.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.065, 0.09, 0.96)
	sb.border_color = Color(0.98, 0.76, 0.14, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", sb)
	_toast_layer.add_child(panel)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hb)

	var icon_lbl := Label.new()
	icon_lbl.text = String(info["icon"])
	icon_lbl.add_theme_font_size_override("font_size", 32)
	icon_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(icon_lbl)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(vb)

	var fnt: Font = load("res://assets/PublicPixel-rv0pA.ttf") as Font
	var h_lbl := Label.new()
	h_lbl.text = header_txt
	if fnt:
		h_lbl.add_theme_font_override("font", fnt)
	h_lbl.add_theme_font_size_override("font_size", 11)
	h_lbl.add_theme_color_override("font_color", Color(0.98, 0.76, 0.14, 1.0))
	vb.add_child(h_lbl)

	var t_lbl := Label.new()
	t_lbl.text = String(info["title"])
	if fnt:
		t_lbl.add_theme_font_override("font", fnt)
	t_lbl.add_theme_font_size_override("font_size", 15)
	t_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	vb.add_child(t_lbl)

	var d_lbl := Label.new()
	d_lbl.text = String(info["desc"])
	d_lbl.add_theme_font_size_override("font_size", 12)
	d_lbl.add_theme_color_override("font_color", Color(0.80, 0.84, 0.90, 0.95))
	vb.add_child(d_lbl)

	# Subtle haptic / gamepad rumble on unlock
	if PostProcessManager != null:
		var th := PostProcessManager.get_touch_hud()
		if th != null and bool(th.get("haptics_enabled")):
			if InputManager and InputManager.using_gamepad:
				Input.start_joy_vibration(maxi(0, InputManager.active_device), 0.35, 0.55, 0.18)
			elif OS.has_feature("android"):
				Input.vibrate_handheld(28)

	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(panel, "offset_top", 22.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(panel, "offset_bottom", 96.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.0)
	tw.tween_property(panel, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func():
		if is_instance_valid(panel):
			panel.queue_free()
		_show_next_achievement_toast()
	)






func _connect_achievements() -> void :
	if GameState.has_signal("stat_changed"):
		GameState.stat_changed.connect(_on_stat_changed)

	if is_instance_valid(GameProgression):
		GameProgression.phase_changed.connect(_on_phase_changed_for_achievements)

	if is_instance_valid(SaveManager) and SaveManager.has_signal("save_loaded"):
		SaveManager.save_loaded.connect(_on_save_loaded)


	call_deferred("_connect_gates")
	call_deferred("_evaluate_profile_achievements")




func _connect_gates() -> void :
	for gate in get_tree().get_nodes_in_group("vertical_gate"):
		if not is_instance_valid(gate) or not gate.has_signal("gate_opened"):
			continue

		if not gate.gate_opened.is_connected(on_gate_opened):
			gate.gate_opened.connect(on_gate_opened)


func on_gate_opened(gate_id: String) -> void :
	var api: String = ACH_GATE.get(gate_id, "")

	if api != "":
		unlock_achievement(api)
	else:
		push_warning("[Steamworks] No achievement mapped for gate_id: %s" % gate_id)


func _on_phase_changed_for_achievements(new_phase: int) -> void :

	for phase in ACH_PHASE:
		if new_phase >= phase:
			unlock_achievement(ACH_PHASE[phase])


func _on_stat_changed(stat_name: String, value) -> void :
	for api in ACH_STAT:
		if _granted.get(api, false):
			continue

		var rule: Dictionary = ACH_STAT[api]

		if rule["stat"] != stat_name:
			continue

		if _meets(value, rule["threshold"]):
			unlock_achievement(api)


func _on_save_loaded() -> void :
	_connect_gates()
	backfill_purchased_once()
	migrate_singleton_purchases()
	evaluate_all()




func evaluate_all() -> void :
	for api in ACH_STAT:
		if _granted.get(api, false):
			continue

		var rule: Dictionary = ACH_STAT[api]
		var value = _get_stat(rule["stat"])

		if value != null and _meets(value, rule["threshold"]):
			unlock_achievement(api)

	if is_instance_valid(GameProgression):
		_on_phase_changed_for_achievements(GameProgression.current_phase)

	for gate in get_tree().get_nodes_in_group("vertical_gate"):
		if is_instance_valid(gate) and gate.get("is_solved"):
			on_gate_opened(gate.gate_id)

	if GameState.uv_unlocked:
		unlock_achievement("INVISIBLE")

	if GameState.keypad_revealed:
		unlock_achievement("SECRET")


	var puzzle = get_tree().get_first_node_in_group("loop_puzzle")

	if is_instance_valid(puzzle) and puzzle.get("is_solved"):
		unlock_achievement("LOOP")
	elif SaveManager.pending_loop_puzzle.get("is_solved", false):
		unlock_achievement("LOOP")

	for cam in get_tree().get_nodes_in_group("saveable_camera"):
		if is_instance_valid(cam) and cam.get("is_destroyed"):
			unlock_achievement("BAD")
			break

	_evaluate_profile_achievements()

	check_consumerism()






func _process(delta: float) -> void :
	if not GameState or not GameState.is_game_started or not _has_pending_floor_achievement():
		return
	_floor_accum += delta
	if _floor_accum < 2.0:
		return
	_floor_accum = 0.0
	var cnt := _floor_inventory()
	for api in ACH_FLOOR:
		if not _granted.get(api, false) and cnt >= int(ACH_FLOOR[api]):
			unlock_achievement(api)


func _has_pending_floor_achievement() -> bool:
	for api in ACH_FLOOR:
		if not _granted.get(api, false):
			return true

	return false




func _floor_inventory() -> int:
	var count: = 0

	for node in get_tree().get_nodes_in_group("product"):
		if node is Node3D and node.visible:
			count += 1

	return count






func migrate_singleton_purchases() -> void :
	for key in CONSUMERISM_SINGLETONS:
		if not GameState.purchased_once.get(key, false) and SaveManager.get(CONSUMERISM_SINGLETONS[key]):
			GameState.purchased_once[key] = true




func consumerism_missing() -> Array[String]:
	var missing: Array[String] = []

	for key in CONSUMERISM_UPGRADES:
		if int(GameState.upgrades.get(key, {}).get("level", 0)) <= 0:
			missing.append("upgrade:" + key)

	for key in CONSUMERISM_TOOLS:
		if not GameState.purchased_once.get(key, false):
			missing.append("tool:" + key)

	for key in CONSUMERISM_TOYS:
		if not GameState.purchased_once.get(key, false):
			missing.append("toy:" + key)

	return missing


func consumerism_remaining() -> int:
	return consumerism_missing().size()


func consumerism_total() -> int:
	return CONSUMERISM_UPGRADES.size() + CONSUMERISM_TOOLS.size() + CONSUMERISM_TOYS.size()


func check_consumerism() -> void :
	if _granted.get("CONSUMERISM", false):
		return

	if consumerism_remaining() == 0:
		unlock_achievement("CONSUMERISM")


func debug_consumerism_remaining() -> Array[String]:
	var missing: = consumerism_missing()
	print("[Steamworks] CONSUMERISM missing %d/%d: %s" % [missing.size(), consumerism_total(), missing])
	return missing






func _meets(value, threshold: int) -> bool:
	if value is BigInt:
		return value.compare_int(threshold) >= 0

	return float(value) >= float(threshold)


func _get_stat(stat_path: String):
	var parts: PackedStringArray = stat_path.split(".")
	var value = GameState.get(parts[0])

	if value == null:
		push_warning("[Steamworks] Stat not found: %s" % parts[0])
		return null

	for i in range(1, parts.size()):
		if value is Dictionary and value.has(parts[i]):
			value = value[parts[i]]
		else:
			push_warning("[Steamworks] Nested stat not found: %s" % stat_path)
			return null

	return value



func debug_print_achievements() -> void :
	print("═══════════════════════════════════════")
	print("  ACHIEVEMENTS")
	print("═══════════════════════════════════════")

	for api in ACH_STAT:
		var v = _get_stat(ACH_STAT[api]["stat"])

		var shown: String = "?" if v == null else (v.to_plain_string() if v is BigInt else str(v))
		print("  [%s] %-12s %s/%s" % [
			"✓" if _granted.get(api, false) else "✗", 
			api, shown, str(ACH_STAT[api]["threshold"])
		])

	for api in ACH_FLOOR:
		print("  [%s] %-12s %d/%d" % [
			"✓" if _granted.get(api, false) else "✗", 
			api, _floor_inventory(), ACH_FLOOR[api]
		])

	print("═══════════════════════════════════════")


func backfill_purchased_once() -> void :
	var claimed: = 0

	for pair in [["tool_", CONSUMERISM_TOOLS], ["toy_", CONSUMERISM_TOYS]]:
		for key in pair[1]:
			if GameState.purchased_once.get(key, false):
				continue

			if _purchase_evidence(pair[0] + key) > 0:
				GameState.purchased_once[key] = true
				claimed += 1



	for key in CONSUMERISM_SINGLETONS:
		if not GameState.purchased_once.get(key, false) and SaveManager.get(CONSUMERISM_SINGLETONS[key]):
			GameState.purchased_once[key] = true
			claimed += 1

	if claimed > 0:
		print("[Steamworks] Backfilled %d purchased_once entries from world state" % claimed)


func _purchase_evidence(prefix: String) -> int:
	var pending: Dictionary = SaveManager.pending_pool_data

	if not pending.is_empty():
		var total: = 0

		for id in pending:
			var sid: = String(id)

			if sid == prefix or (sid.begins_with(prefix + "_") and sid.trim_prefix(prefix + "_").is_valid_int()):
				total += (pending[id].get("active_objects", []) as Array).size()

		return total

	return ObjectPoolManager.active_count_for_family(prefix)


func _evaluate_profile_achievements() -> void :
	for kind in ACH_ENDING:
		var api: String = ACH_ENDING[kind]

		if (kind == "demo") != GameState.IS_DEMO:
			continue

		if _granted.get(api, false):
			continue

		if SaveManager.has_ending_seen(kind):
			unlock_achievement(api)


func _build_probe_ids() -> void :
	_probe_ids = []
	_probe_ids.append_array(ACH_STAT.keys())
	_probe_ids.append_array(ACH_FLOOR.keys())
	_probe_ids.append_array(ACH_PHASE.values())
	_probe_ids.append_array(ACH_GATE.values())
	_probe_ids.append_array(ACH_ENDING.values())
	_probe_ids.append_array(["INVISIBLE", "LOOP", "BAD", "CONSUMERISM", ACH_KEYPAD])


func _poll_stats_ready(_delta: float) -> void :
	_on_stats_ready()


func _on_stats_ready() -> void :
	_stats_ready = true
	print("[Steamworks] Stats ready after %.2fs — flushing %d queued unlock(s)"
		%[_probe_elapsed, _pending_unlocks.size()])

	var queued: = _pending_unlocks.duplicate()
	_pending_unlocks.clear()

	for api in queued:
		unlock_achievement(api)

	evaluate_all()
	_evaluate_profile_achievements()


func _resolve_app_id() -> int:
	var launched: = OS.get_environment("SteamAppId").to_int()

	if launched in [APP_ID_FULL, APP_ID_PLAYTEST, APP_ID_DEMO]:
		return launched

	return APP_ID_DEMO if GameState.IS_DEMO else APP_ID_FULL
