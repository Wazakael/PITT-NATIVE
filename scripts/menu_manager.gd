
extends Node

signal settings_changed

var current_menu: CanvasLayer = null
var previous_menu: CanvasLayer = null
var game_paused: bool = false
var upgrade_ui_displayed: bool = false
var sandbox_panel_displayed: bool = false
var menu_stack: Array[CanvasLayer] = []
const OPTIONS_MENU_SCENE: = "res://scenes/option_menu.tscn"
const AUDIO_MENU_SCENE: = "res://scenes/audio_menu.tscn"
const VISUALS_MENU_SCENE: = "res://scenes/visuals_menu.tscn"
const SESSION_COMPLETE_SCENE: = "res://scenes/session_complete.tscn"
const CONTROLS_MENU_SCENE: = "res://scenes/controls_menu.tscn"
const CREDITS_MENU_SCENE: = "res://scenes/credits.tscn"
const END_OF_GAME_SCENE: = "res://scenes/end_of_game.tscn"

var _menu_scene_cache: Dictionary = {}

var _scaled_menu_roots: Array[Node] = []
var _scaled_rects: Array[Control] = []

var _ui_sound_player: = AudioStreamPlayer.new()
var _last_focus_owner: Control = null

var settings: Dictionary = {
	"controls": {
		"mouse_sensitivity": 0.5, 
		"gamepad_sensitivity": 3.0, 
		"invert_y": false, 
		"invert_x": false
	}, 
	"audio": {
		"master_volume": 0.6, 
		"sfx_volume": 1.0, 
		"music_volume": 0.6, 
		"ui_volume": 1.0
	}, 
	"ui": {
		"menu_scale": 0.7
	}, 
	"gameplay": {
		"autosave_enabled": true, 
		"autosave_interval": 300.0, 
		"auto_craft": true, 
		"crouch_toggle": false, 
		"auto_rack": false, 
		"sprint_toggle": false, 
		"screen_shake": 1.0, 
		"dynamic_fov": true
	}
}


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	InputManager.input_device_changed.connect(_on_input_device_changed)
	_ui_sound_player.bus = "UI"
	_ui_sound_player.volume_db = -8
	_ui_sound_player.max_polyphony = 4
	_ui_sound_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ui_sound_player)


func _on_input_device_changed(is_gamepad: bool):
	if current_menu or is_overlay_open():
		apply_ui_mouse_mode()

	if is_gamepad:
		if is_instance_valid(_last_focus_owner) and _last_focus_owner.is_visible_in_tree()\
		and not (_last_focus_owner is BaseButton and _last_focus_owner.disabled):

			_last_focus_owner.grab_focus()
			return

		if current_menu and is_instance_valid(current_menu):
			_grab_first_focus(current_menu)
		elif upgrade_ui_displayed:
			var upgrade_ui = get_tree().get_first_node_in_group("UpgradeUI")

			if upgrade_ui and upgrade_ui.visible and upgrade_ui.has_method("_focus_first_button"):
				upgrade_ui._focus_first_button.call_deferred()
		elif sandbox_panel_displayed:
			var panel = get_tree().get_first_node_in_group("SandboxPanel")

			if panel:
				panel.grab_default_focus.call_deferred()
	else:
		var viewport = get_viewport()

		if viewport:
			_last_focus_owner = viewport.gui_get_focus_owner()
			viewport.gui_release_focus()


func _grab_first_focus(node: Node) -> bool:
	if node is Control and node.visible and node.focus_mode != Control.FOCUS_NONE:
		if not (node is BaseButton and node.disabled):
			node.grab_focus()
			return true

	for child in node.get_children():
		if child is Control and child.visible:
			if _grab_first_focus(child):
				return true

	return false


func open_menu(menu: CanvasLayer):
	if current_menu:
		menu_stack.append(current_menu)
		current_menu.hide()

	current_menu = menu
	menu.show()
	PostProcessManager.set_menu_throttle(true)
	if menu != get_tree().get_first_node_in_group("MainMenu"):
		get_tree().paused = not Net.in_session()
		apply_ui_mouse_mode()
		game_paused = true

	if InputManager.using_gamepad:
		_grab_first_focus.call_deferred(menu)


func request_auto_pause() -> bool:
	if game_paused or current_menu != null:
		return false

	if not is_instance_valid(GameProgression) or not GameProgression.can_pause:
		return false

	var pause_menu: = get_tree().get_first_node_in_group("PauseMenu")

	if pause_menu == null:
		return false

	open_menu(pause_menu)
	return true


func close_current_menu():
	if current_menu:

		if current_menu.is_in_group("PauseMenu") or current_menu.is_in_group("MainMenu"):
			current_menu.hide()
		else:
			current_menu.queue_free()

		current_menu = null

		if menu_stack.size() > 0:
			current_menu = menu_stack.pop_back()
			current_menu.show()
			if InputManager.using_gamepad:
				_grab_first_focus.call_deferred(current_menu)
		else:
			if game_paused:
				get_tree().paused = false

				if is_overlay_open():
					apply_ui_mouse_mode()
				else:
					Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

				game_paused = false
				PostProcessManager.set_menu_throttle(false)


func go_back():
	if current_menu:
		if current_menu.is_in_group("MainMenu") and menu_stack.is_empty():
			# Ne jamais cacher le Menu Principal s'il n'y a rien derrière (évite le fond 3D vide !)
			current_menu.show()
			return
		if current_menu.is_in_group("PauseMenu") or current_menu.is_in_group("MainMenu"):
			current_menu.hide()
		else:
			current_menu.queue_free()

	if menu_stack.size() > 0:
		current_menu = menu_stack.pop_back()
		if is_instance_valid(current_menu):
			current_menu.show()
			if InputManager.using_gamepad:
				_grab_first_focus.call_deferred(current_menu)
		else:
			current_menu = null
	else:
		var mm := get_tree().get_first_node_in_group("MainMenu")
		if mm != null and is_instance_valid(mm) and not game_paused:
			current_menu = mm
			mm.show()
			if InputManager.using_gamepad:
				_grab_first_focus.call_deferred(mm)
			return
		current_menu = null

		if game_paused:
			get_tree().paused = false

			if is_overlay_open():
				apply_ui_mouse_mode()
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

			game_paused = false
			PostProcessManager.set_menu_throttle(false)


func load_settings():
	var config = ConfigFile.new()
	var err = config.load("user://settings.cfg")

	if err == OK:
		for section in settings.keys():
			for key in settings[section].keys():
				settings[section][key] = config.get_value(section, key, settings[section][key])

		emit_signal("settings_changed")

	apply_audio_settings()
	apply_gameplay_settings()


func apply_audio_settings():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(settings.audio.master_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(settings.audio.music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(settings.audio.sfx_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("UI"), linear_to_db(settings.audio.ui_volume))


func apply_gameplay_settings():
	SaveManager.autosave_enabled = settings.gameplay.autosave_enabled
	SaveManager.autosave_interval = settings.gameplay.autosave_interval


func save_settings():
	var config = ConfigFile.new()

	for section in settings.keys():
		for key in settings[section].keys():
			config.set_value(section, key, settings[section][key])

	config.save("user://settings.cfg")
	emit_signal("settings_changed")


func _instantiate_menu(path: String) -> CanvasLayer:
	var packed: PackedScene = _menu_scene_cache.get(path)

	if packed == null:
		packed = load(path) as PackedScene

		if packed == null:
			push_error("[MenuManager] Could not load menu scene: %s" % path)
			return null

		_menu_scene_cache[path] = packed

	var menu: = packed.instantiate() as CanvasLayer

	if menu and menu.get_script() == null:
		push_error("[MenuManager] '%s' instantiated WITHOUT its script — the script failed to load. Check the Output panel from the START of the run for a parse error or cyclic dependency." % path)

	return menu


func open_options_menu():
	var option_menu = _instantiate_menu(OPTIONS_MENU_SCENE)

	if option_menu == null:
		return

	get_tree().current_scene.add_child(option_menu)
	open_menu(option_menu)


func open_audio_menu():
	var audio_menu = _instantiate_menu(AUDIO_MENU_SCENE)

	if audio_menu == null:
		return

	get_tree().current_scene.add_child(audio_menu)
	open_menu(audio_menu)


func open_visuals_menu():
	var visuals_menu = _instantiate_menu(VISUALS_MENU_SCENE)

	if visuals_menu == null:
		return

	get_tree().current_scene.add_child(visuals_menu)
	open_menu(visuals_menu)


func open_session_complete_menu():
	var session_complete_menu = _instantiate_menu(SESSION_COMPLETE_SCENE)

	if session_complete_menu == null:
		return

	get_tree().current_scene.add_child(session_complete_menu)
	session_complete_menu.show_session_complete()
	open_menu(session_complete_menu)


func open_keybinding_menu():
	var controls_menu = _instantiate_menu(CONTROLS_MENU_SCENE)

	if controls_menu == null:
		return

	get_tree().current_scene.add_child(controls_menu)
	open_menu(controls_menu)


func open_credits_menu(terminal: bool = false):
	var credits_menu = _instantiate_menu(CREDITS_MENU_SCENE)

	if credits_menu == null:
		return

	credits_menu.terminal = terminal
	get_tree().current_scene.add_child(credits_menu)
	open_menu(credits_menu)


func register_scaled_menu(root: Node) -> void :
	_scaled_menu_roots.append(root)
	root.tree_exited.connect( func(): _scaled_menu_roots.erase(root))
	_apply_font_scale(root)


func apply_menu_scales() -> void :
	for root in _scaled_menu_roots:
		if is_instance_valid(root):
			_apply_font_scale(root)

	for control in _scaled_rects:
		if is_instance_valid(control):
			_apply_rect_scale(control)


func _apply_font_scale(node: Node) -> void :
	if node is Control and not node.has_meta("no_font_scale"):
		if not node.has_meta("base_font_size"):
			node.set_meta("base_font_size", node.get_theme_font_size("font_size"))

		var base: int = node.get_meta("base_font_size")
		node.add_theme_font_size_override("font_size", maxi(1, roundi(base * settings.ui.menu_scale)))

	for child in node.get_children():
		_apply_font_scale(child)


func register_scaled_rect(control: Control) -> void :
	_scaled_rects.append(control)
	control.tree_exited.connect( func(): _scaled_rects.erase(control))
	_apply_rect_scale(control)


func _apply_rect_scale(control: Control) -> void :
	if not control.has_meta("base_offsets"):
		control.set_meta("base_offsets", Vector4(
			control.offset_left, control.offset_top, 
			control.offset_right, control.offset_bottom))

	var base: Vector4 = control.get_meta("base_offsets")
	var f: float = settings.ui.menu_scale
	control.offset_left = base.x * f
	control.offset_top = base.y * f
	control.offset_right = base.z * f
	control.offset_bottom = base.w * f


func open_end_game_menu(secret: bool = false):
	var end_menu = _instantiate_menu(END_OF_GAME_SCENE)

	if end_menu == null:
		push_error("[MenuManager] End game menu unavailable — returning to main menu")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return

	get_tree().current_scene.add_child(end_menu)

	if not end_menu.has_method("show_end_game"):
		push_error("[MenuManager] End game menu has no script — returning to main menu")
		end_menu.queue_free()
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return

	end_menu.show_end_game(secret)
	open_menu(end_menu)



func open_run_over_menu(reason: String):
	var menu = _instantiate_menu(END_OF_GAME_SCENE)

	if menu == null or not menu.has_method("show_run_over"):
		push_error("[MenuManager] Run-over screen unavailable — returning to main menu")

		if menu:
			menu.queue_free()

		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return

	get_tree().current_scene.add_child(menu)
	menu.show_run_over(reason)
	open_menu(menu)


func play_ui_sound(stream: AudioStream, pitch_variation: float = 0.05) -> void :

	if stream == null:
		return

	_ui_sound_player.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	_ui_sound_player.stream = stream
	_ui_sound_player.play()


func apply_ui_mouse_mode() -> void :
	Input.set_mouse_mode(
		Input.MOUSE_MODE_CONFINED_HIDDEN if InputManager.using_gamepad
		else Input.MOUSE_MODE_VISIBLE)


func is_overlay_open() -> bool:
	return upgrade_ui_displayed or sandbox_panel_displayed
