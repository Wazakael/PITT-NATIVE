extends Node





var default_bindings = {
	"up": KEY_W, 
	"down": KEY_S, 
	"left": KEY_A, 
	"right": KEY_D, 
	"sprint": KEY_SHIFT, 
	"jump": KEY_SPACE, 
	"crouch": KEY_C, 
	"interact": KEY_F, 
	"rotate": KEY_R, 
	"equip": KEY_E, 
	"action": KEY_Q, 
	"reset": KEY_G, 
	"torch": KEY_T, 
	"rack": KEY_V, 
	"lMouse": MOUSE_BUTTON_LEFT, 
	"rMouse": MOUSE_BUTTON_RIGHT, 
	"mMouse": MOUSE_BUTTON_MIDDLE, 
	"esc": KEY_ESCAPE, 
	"quick_save": KEY_F5, 
	"quick_load": KEY_F9, 
	"scroll_up": MOUSE_BUTTON_WHEEL_UP, 
	"scroll_down": MOUSE_BUTTON_WHEEL_DOWN, 
	"sandbox_menu": KEY_TAB, 
}















var default_gamepad_bindings = {
	"jump": JOY_BUTTON_A, 
	"crouch": JOY_BUTTON_B, 
	"interact": JOY_BUTTON_X, 
	"rotate": JOY_BUTTON_Y, 
	"equip": JOY_BUTTON_LEFT_SHOULDER, 
	"action": JOY_BUTTON_LEFT_SHOULDER, 
	"mMouse": JOY_BUTTON_RIGHT_SHOULDER, 
	"reset": JOY_BUTTON_RIGHT_STICK, 
	"sprint": JOY_BUTTON_LEFT_STICK, 
	"torch": JOY_BUTTON_BACK, 
	"rack": JOY_BUTTON_DPAD_LEFT, 
	"esc": JOY_BUTTON_START, 
	"sandbox_menu": JOY_BUTTON_DPAD_RIGHT, 
}


var gamepad_trigger_bindings = {
	"lMouse": JOY_AXIS_TRIGGER_RIGHT, 
	"rMouse": JOY_AXIS_TRIGGER_LEFT, 
}



const MOUSE_CODE_MIN: = MOUSE_BUTTON_LEFT
const MOUSE_CODE_MAX: = MOUSE_BUTTON_XBUTTON2



const WHEEL_CODES: = [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]


const HOLD_ACTIONS: = ["up", "down", "left", "right", "sprint", "jump", 
	"crouch", "lMouse", "rMouse", "mMouse"]

const SHARED_BINDING_PAIRS: = [["equip", "action"], ["rack", "interact"]]





var using_gamepad: bool = false
var active_device: int = 0
signal input_device_changed(is_gamepad: bool)
var active_joy_device: int = 0

var current_bindings = {}
var current_gamepad_bindings = {}

signal bindings_changed


var gamepad_sprint_toggled: bool = false





enum ControllerType{XBOX, PLAYSTATION, NINTENDO, GENERIC}



enum GlyphOverride{AUTO, XBOX, PLAYSTATION, NINTENDO}

var controller_type: ControllerType = ControllerType.XBOX
var glyph_override: GlyphOverride = GlyphOverride.AUTO

const VENDOR_SONY: = 1356
const VENDOR_NINTENDO: = 1406
const VENDOR_MICROSOFT: = 1118
const DISCONNECT_PAUSE_DELAY: = 0.75

const UI_FONT_PATH: = "res://assets/PublicPixel-rv0pA.ttf"
var _ps_shapes_ok: int = -1

const MOUSE_SWITCH_PX: = 12.0
var _mouse_motion_accum: = 0.0

signal controller_type_changed(new_type: ControllerType)


func rumble(weak: float = 0.25, strong: float = 0.45, duration: float = 0.12) -> void :
	if not using_gamepad:
		return
	if PostProcessManager != null:
		var th := PostProcessManager.get_touch_hud()
		if th != null and not bool(th.get("haptics_enabled")):
			return
	var dev: int = active_device if active_device >= 0 else 0
	if dev in Input.get_connected_joypads():
		Input.start_joy_vibration(dev, clampf(weak, 0.0, 1.0), clampf(strong, 0.0, 1.0), clampf(duration, 0.02, 0.6))


func _connect_rumble_signals() -> void :
	if ComboSystem != null:
		if ComboSystem.has_signal("mega_combo_activated"):
			ComboSystem.mega_combo_activated.connect(func(_a = null, _b = null): rumble(0.45, 0.75, 0.24))
		if ComboSystem.has_signal("chain_combo_triggered"):
			ComboSystem.chain_combo_triggered.connect(func(_a = null, _b = null): rumble(0.22, 0.35, 0.10))
		if ComboSystem.has_signal("combo_ended"):
			ComboSystem.combo_ended.connect(func(_a = null, _b = null, _c = null): rumble(0.18, 0.30, 0.12))
	if GameProgression != null and GameProgression.has_signal("phase_changed"):
		GameProgression.phase_changed.connect(func(_p: int): rumble(0.55, 0.85, 0.35))


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	current_gamepad_bindings = default_gamepad_bindings.duplicate()
	load_bindings()
	_ensure_ui_actions()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	call_deferred("_connect_rumble_signals")

	var pads: = Input.get_connected_joypads()

	if not pads.is_empty():
		active_device = pads[0]
		if OS.has_feature("android"):
			using_gamepad = true

	_detect_controller_type()


func _on_joy_connection_changed(device: int, connected: bool) -> void :
	if connected:
		if Input.get_connected_joypads().size() == 1:
			active_device = device
	elif device == active_device:
		var remaining: = Input.get_connected_joypads()

		active_device = remaining[0] if not remaining.is_empty() else 0

	_detect_controller_type()

	if not connected:
		_check_controller_loss()


func _check_controller_loss() -> void :

	if not using_gamepad:
		return

	if not Input.get_connected_joypads().is_empty():
		return


	await get_tree().create_timer(DISCONNECT_PAUSE_DELAY, true, false, true).timeout

	if using_gamepad and Input.get_connected_joypads().is_empty():
		MenuManager.request_auto_pause()


func _input(event: InputEvent) -> void :
	var was_gamepad = using_gamepad

	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event is InputEventJoypadMotion and abs(event.axis_value) < 0.15:
			return

		active_device = event.device
		using_gamepad = true
		_mouse_motion_accum = 0.0
	elif event is InputEventMouseMotion:
		if not using_gamepad:
			return

		_mouse_motion_accum += event.relative.length()

		if _mouse_motion_accum < MOUSE_SWITCH_PX:
			return

		using_gamepad = false
	elif event is InputEventKey or event is InputEventMouseButton:
		using_gamepad = false
		_mouse_motion_accum = 0.0

	if was_gamepad != using_gamepad:
		input_device_changed.emit(using_gamepad)






func handle_sprint_toggle(has_movement_input: bool) -> bool:
	if Input.is_action_just_pressed("sprint"):
		gamepad_sprint_toggled = not gamepad_sprint_toggled

	if gamepad_sprint_toggled and not has_movement_input:
		gamepad_sprint_toggled = false

	return gamepad_sprint_toggled






func _ensure_ui_actions():
	_add_joypad_button_to_action("ui_accept", JOY_BUTTON_A)
	_add_joypad_button_to_action("ui_cancel", JOY_BUTTON_B)
	_add_joypad_button_to_action("ui_up", JOY_BUTTON_DPAD_UP)
	_add_joypad_button_to_action("ui_down", JOY_BUTTON_DPAD_DOWN)
	_add_joypad_button_to_action("ui_left", JOY_BUTTON_DPAD_LEFT)
	_add_joypad_button_to_action("ui_right", JOY_BUTTON_DPAD_RIGHT)
	_add_joypad_motion_to_action("ui_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_joypad_motion_to_action("ui_down", JOY_AXIS_LEFT_Y, 1.0)
	_add_joypad_motion_to_action("ui_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joypad_motion_to_action("ui_right", JOY_AXIS_LEFT_X, 1.0)

	for a in ["ui_up", "ui_down", "ui_left", "ui_right"]:
		InputMap.action_set_deadzone(a, 0.5)


func _add_joypad_button_to_action(action: String, button: int):
	if not InputMap.has_action(action):
		InputMap.add_action(action)

	for existing in InputMap.action_get_events(action):
		if existing is InputEventJoypadButton and existing.button_index == button:
			return

	var ev = InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)


func _add_joypad_motion_to_action(action: String, axis: int, axis_value: float):
	if not InputMap.has_action(action):
		InputMap.add_action(action)

	for existing in InputMap.action_get_events(action):
		if existing is InputEventJoypadMotion and existing.axis == axis and sign(existing.axis_value) == sign(axis_value):
			return

	var ev = InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = axis_value
	InputMap.action_add_event(action, ev)






func load_bindings():
	var config = ConfigFile.new()
	var err = config.load("user://keybindings.cfg")

	if err == OK:
		for action in default_bindings.keys():
			current_bindings[action] = config.get_value(
				"keybindings", action, default_bindings[action]

			)

		for action in default_gamepad_bindings.keys():
			glyph_override = config.get_value("gamepad_bindings", "glyph_override", GlyphOverride.AUTO)
			current_gamepad_bindings[action] = config.get_value(
				"gamepad_bindings", action, default_gamepad_bindings[action]

			)
	else:
		current_bindings = default_bindings.duplicate()
		current_gamepad_bindings = default_gamepad_bindings.duplicate()

	apply_bindings()


func save_bindings():
	var config = ConfigFile.new()

	for action in current_bindings.keys():
		config.set_value("keybindings", action, current_bindings[action])

	for action in current_gamepad_bindings.keys():
		config.set_value("gamepad_bindings", action, current_gamepad_bindings[action])

	config.set_value("gamepad_bindings", "glyph_override", glyph_override)
	config.save("user://keybindings.cfg")


func apply_bindings():
	for action in current_bindings.keys():
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action)

	for action in current_bindings.keys():
		var code = current_bindings[action]


		if _is_mouse_code(code):
			var ev = InputEventMouseButton.new()
			ev.button_index = code
			InputMap.action_add_event(action, ev)
		else:
			var ev = InputEventKey.new()
			ev.physical_keycode = code
			InputMap.action_add_event(action, ev)


		var gp_code = current_gamepad_bindings.get(action, -1)

		if gp_code >= 0:
			var ev = InputEventJoypadButton.new()
			ev.button_index = gp_code
			InputMap.action_add_event(action, ev)


		var trigger_axis = gamepad_trigger_bindings.get(action, -1)

		if trigger_axis >= 0:
			var ev = InputEventJoypadMotion.new()
			ev.axis = trigger_axis
			ev.axis_value = 1.0
			InputMap.action_add_event(action, ev)

	_register_stick_movement()
	bindings_changed.emit()


func _register_stick_movement():
	var up_ev = InputEventJoypadMotion.new()
	up_ev.axis = JOY_AXIS_LEFT_Y
	up_ev.axis_value = -1.0
	InputMap.action_add_event("up", up_ev)

	var down_ev = InputEventJoypadMotion.new()
	down_ev.axis = JOY_AXIS_LEFT_Y
	down_ev.axis_value = 1.0
	InputMap.action_add_event("down", down_ev)

	var left_ev = InputEventJoypadMotion.new()
	left_ev.axis = JOY_AXIS_LEFT_X
	left_ev.axis_value = -1.0
	InputMap.action_add_event("left", left_ev)

	var right_ev = InputEventJoypadMotion.new()
	right_ev.axis = JOY_AXIS_LEFT_X
	right_ev.axis_value = 1.0
	InputMap.action_add_event("right", right_ev)

	for a in ["up", "down", "left", "right"]:
		InputMap.action_set_deadzone(a, 0.15)


func remap_action(action: String, new_key: int) -> bool:
	if action not in current_bindings:
		return false

	if new_key == 0:
		return false

	if not can_bind(action, new_key):
		return false

	var conflict = get_action_for_key(new_key)

	if conflict != "" and conflict != action and not _bindings_may_share(conflict, action):
		if not can_bind(conflict, current_bindings[action]):
			return false

		current_bindings[conflict] = current_bindings[action]

	current_bindings[action] = new_key
	apply_bindings()
	save_bindings()
	return true


func _is_mouse_code(code: int) -> bool:
	return code >= MOUSE_CODE_MIN and code <= MOUSE_CODE_MAX


func can_bind(action: String, code: int) -> bool:
	if code in WHEEL_CODES and action in HOLD_ACTIONS:
		return false

	return true


func get_action_for_key(code: int) -> String:
	for action in current_bindings:
		if current_bindings[action] == code:
			return action

	return ""


func remap_gamepad_action(action: String, new_button: int) -> bool:
	if action not in current_gamepad_bindings:
		return false


	var conflict = get_gamepad_action_for_button(new_button)

	if conflict != "" and conflict != action and not _bindings_may_share(conflict, action):
		return false

	current_gamepad_bindings[action] = new_button
	apply_bindings()
	save_bindings()
	return true


func get_gamepad_action_for_button(code: int) -> String:
	for action in current_gamepad_bindings:
		if current_gamepad_bindings[action] == code:
			return action

	return ""


func reset_to_defaults():
	current_bindings = default_bindings.duplicate()
	current_gamepad_bindings = default_gamepad_bindings.duplicate()
	glyph_override = GlyphOverride.AUTO
	apply_bindings()
	save_bindings()
	_detect_controller_type()






func get_action_keycode(action: String) -> int:
	return current_bindings.get(action, 0)


func get_key_name(code: int) -> String:
	if code == 0:
		return "Unbound"

	match code:
		MOUSE_BUTTON_LEFT: return "LMB"
		MOUSE_BUTTON_RIGHT: return "RMB"
		MOUSE_BUTTON_MIDDLE: return "MMB"
		MOUSE_BUTTON_WHEEL_UP: return "Scroll Up"
		MOUSE_BUTTON_WHEEL_DOWN: return "Scroll Down"
		MOUSE_BUTTON_XBUTTON1: return "Mouse 4"
		MOUSE_BUTTON_XBUTTON2: return "Mouse 5"

	var label = DisplayServer.keyboard_get_label_from_physical(code)

	if label != KEY_NONE:
		return OS.get_keycode_string(label)

	return OS.get_keycode_string(code)


func get_scroll_pair_name() -> String:
	var up: int = current_bindings.get("scroll_up", MOUSE_BUTTON_WHEEL_UP)
	var down: int = current_bindings.get("scroll_down", MOUSE_BUTTON_WHEEL_DOWN)

	if up == MOUSE_BUTTON_WHEEL_UP and down == MOUSE_BUTTON_WHEEL_DOWN:
		return tr("KB_SCROLL")


	return "%s/%s" % [get_key_name(up), get_key_name(down)]


func _font_has_ps_shapes() -> bool:
	if _ps_shapes_ok != -1:
		return _ps_shapes_ok == 1

	_ps_shapes_ok = 0

	if ResourceLoader.exists(UI_FONT_PATH):
		var f: = load(UI_FONT_PATH) as Font

		if f and f.has_char(9633) and f.has_char(9651):
			_ps_shapes_ok = 1

	return _ps_shapes_ok == 1


func get_gamepad_name(code: int) -> String:
	match controller_type:
		ControllerType.PLAYSTATION:
			match code:
				JOY_BUTTON_A: return "X"
				JOY_BUTTON_B: return "O"
				JOY_BUTTON_X: return "□" if _font_has_ps_shapes() else "Square"
				JOY_BUTTON_Y: return "△" if _font_has_ps_shapes() else "Triangle"
				JOY_BUTTON_LEFT_SHOULDER: return "L1"
				JOY_BUTTON_RIGHT_SHOULDER: return "R1"
				JOY_BUTTON_LEFT_STICK: return "L3"
				JOY_BUTTON_RIGHT_STICK: return "R3"
				JOY_BUTTON_START: return "Options"
				JOY_BUTTON_BACK: return "Share"
				JOY_BUTTON_DPAD_UP: return "D-Up"
				JOY_BUTTON_DPAD_DOWN: return "D-Down"
				JOY_BUTTON_DPAD_LEFT: return "D-Left"
				JOY_BUTTON_DPAD_RIGHT: return "D-Right"

		ControllerType.NINTENDO:


			match code:
				JOY_BUTTON_A: return "B"
				JOY_BUTTON_B: return "A"
				JOY_BUTTON_X: return "Y"
				JOY_BUTTON_Y: return "X"
				JOY_BUTTON_LEFT_SHOULDER: return "L"
				JOY_BUTTON_RIGHT_SHOULDER: return "R"
				JOY_BUTTON_LEFT_STICK: return "LS"
				JOY_BUTTON_RIGHT_STICK: return "RS"
				JOY_BUTTON_START: return "+"
				JOY_BUTTON_BACK: return "-"
				JOY_BUTTON_DPAD_UP: return "D-Up"
				JOY_BUTTON_DPAD_DOWN: return "D-Down"
				JOY_BUTTON_DPAD_LEFT: return "D-Left"
				JOY_BUTTON_DPAD_RIGHT: return "D-Right"

		_:
			match code:
				JOY_BUTTON_A: return "A"
				JOY_BUTTON_B: return "B"
				JOY_BUTTON_X: return "X"
				JOY_BUTTON_Y: return "Y"
				JOY_BUTTON_LEFT_SHOULDER: return "LB"
				JOY_BUTTON_RIGHT_SHOULDER: return "RB"
				JOY_BUTTON_LEFT_STICK: return "LS"
				JOY_BUTTON_RIGHT_STICK: return "RS"
				JOY_BUTTON_START: return "Start"
				JOY_BUTTON_BACK: return "Select"
				JOY_BUTTON_DPAD_UP: return "D-Up"
				JOY_BUTTON_DPAD_DOWN: return "D-Down"
				JOY_BUTTON_DPAD_LEFT: return "D-Left"
				JOY_BUTTON_DPAD_RIGHT: return "D-Right"

	return "?"


func get_trigger_name(axis: int) -> String:
	match controller_type:
		ControllerType.PLAYSTATION:
			match axis:
				JOY_AXIS_TRIGGER_RIGHT: return "R2"
				JOY_AXIS_TRIGGER_LEFT: return "L2"

		ControllerType.NINTENDO:
			match axis:
				JOY_AXIS_TRIGGER_RIGHT: return "ZR"
				JOY_AXIS_TRIGGER_LEFT: return "ZL"

		_:
			match axis:
				JOY_AXIS_TRIGGER_RIGHT: return "RT"
				JOY_AXIS_TRIGGER_LEFT: return "LT"

	return "?"


func get_action_key_name(action: String) -> String:
	if using_gamepad:
		var trigger_axis = gamepad_trigger_bindings.get(action, -1)

		if trigger_axis >= 0:
			return get_trigger_name(trigger_axis)

		var gp_code = current_gamepad_bindings.get(action, -1)

		if gp_code >= 0:
			return get_gamepad_name(gp_code)

	var code: = get_action_keycode(action)
	return get_key_name(code)


func _joy_vendor_id(info: Dictionary) -> int:
	if not info.has("vendor_id"):
		return 0

	var raw = info["vendor_id"]

	if raw is int:
		return raw

	var s: = str(raw).strip_edges().to_lower()

	if s.begins_with("0x"):
		return s.hex_to_int()

	if s.is_valid_int():
		return s.to_int()

	return 0


func _detect_controller_type() -> void :

	match glyph_override:
		GlyphOverride.XBOX:
			_set_controller_type(ControllerType.XBOX)
			return

		GlyphOverride.PLAYSTATION:
			_set_controller_type(ControllerType.PLAYSTATION)
			return

		GlyphOverride.NINTENDO:
			_set_controller_type(ControllerType.NINTENDO)
			return


	var connected = Input.get_connected_joypads()

	if connected.is_empty():
		_set_controller_type(ControllerType.XBOX)
		return



	var device: int = active_device if active_device in connected else connected[0]

	match _joy_vendor_id(Input.get_joy_info(device)):
		VENDOR_SONY:
			_set_controller_type(ControllerType.PLAYSTATION)
			return

		VENDOR_NINTENDO:
			_set_controller_type(ControllerType.NINTENDO)
			return

		VENDOR_MICROSOFT:
			_set_controller_type(ControllerType.XBOX)
			return

	var name: = Input.get_joy_name(device).to_lower()




	if name == "wireless controller":
		_set_controller_type(ControllerType.PLAYSTATION)
		return


	if "dualsense" in name or "dualshock" in name or "ps3" in name or "ps4" in name or "ps5" in name or "playstation" in name or "sony" in name:
		_set_controller_type(ControllerType.PLAYSTATION)
	elif "switch" in name or "joy-con" in name or "joycon" in name or "nintendo" in name or "pro controller" in name:
		_set_controller_type(ControllerType.NINTENDO)
	elif "xbox" in name or "xinput" in name:
		_set_controller_type(ControllerType.XBOX)
	else:

		_set_controller_type(ControllerType.XBOX)


func _set_controller_type(new_type: ControllerType) -> void :
	if new_type == controller_type:
		return

	controller_type = new_type
	controller_type_changed.emit(new_type)


func set_glyph_override(override: GlyphOverride) -> void :
	"Called by the options menu when the player picks a glyph style."
	glyph_override = override
	_detect_controller_type()
	save_bindings()


func _bindings_may_share(a: String, b: String) -> bool:
	for pair in SHARED_BINDING_PAIRS:
		if a in pair and b in pair:
			return true

	return false


func actions_share_binding(a: String, b: String) -> bool:
	if using_gamepad:
		return current_gamepad_bindings.get(a, -1) == current_gamepad_bindings.get(b, -2)

	return current_bindings.get(a, -1) == current_bindings.get(b, -2)
