



















extends CanvasLayer

@export var hover_sound: AudioStream
@export var click_sound: AudioStream



const AUTO_SCROLL_SPEED: = 28.0

const MANUAL_SCROLL_SPEED: = 600.0

const LOOP_HOLD: = 3.0


const COLOR_HEADER: = Color(0, 1, 0, 1)
const COLOR_ENTRY: = Color(0, 0.6313726, 0, 1)
const COLOR_CLOSING: = Color(0, 0.8, 0, 1)






const SECTIONS: = [
	{"header": "CREDITS_DEVELOPMENT", "id": false, "entries": ["Froke"]}, 
	{"header": "CREDITS_PUBLISHING", "id": false, "entries": [
		"", 
		"Pretty Soon", 
		"", 
		"Alex Michalska", 
		"Jarek Domino", 
		"Nico Gaitan", 
		"Adam Kaczmarek", 
		"Krzysztof Masternak", 
		"Paweł Matykiewicz", 
		"Adrian Miklas", 
		"Jakub Radkowski", 
		"Maksym Sapetto", 
		"Kamila Ścisłowska", 
		"Konrad Wałkuski", 
		"Monika Wosińska", 
	]}, 
	{"header": "CREDITS_MUSIC", "id": false, "entries": ["Miguel Angel"]}, 
	{"header": "CREDITS_KEY_ART", "id": false, "entries": ["Giovanni Fim"]}, 
	{"header": "CREDITS_LOCALIZATION", "id": false, "entries": [
		"", 
		"CREDITS_LANG_FRENCH", 
		"Froke", 
		"", 
		"CREDITS_LANG_POLISH", 
		"Alex Michalska", 
		"", 
		"CREDITS_LANG_SPANISH", 
		"Nico Gaitan", 
		"", 
		"CREDITS_LOC_PARTNER", 
		"Roboto Global", 
		"", 
		"CREDITS_ROLE_FOUNDER_CEO", 
		"Bartosz Lewandowski", 
		"", 
		"CREDITS_ROLE_CSO", 
		"Dominika Szulc-Lewandowska", 
		"", 
		"CREDITS_ROLE_COO", 
		"Jakub Sikora", 
		"", 
		"CREDITS_ROLE_ACCOUNT_MANAGER", 
		"Karol Leszczyński", 
		"", 
		"CREDITS_ROLE_PROJECT_MANAGER", 
		"Błażej Jóźwik", 
		"", 
		"CREDITS_ROLE_HEAD_OF_LOC", 
		"Marco Maffioli", 
		"", 
		"CREDITS_LANG_GERMAN", 
		"Raffaela von Gilardi", 
		"Barbara Rak", 
		"", 
		"CREDITS_LANG_RUSSIAN", 
		"Olga Yakunina", 
		"Andrey Martynov", 
		"", 
		"CREDITS_LANG_FRENCH", 
		"Igor Stork", 
		"Paulo Gorniak", 
		"", 
		"CREDITS_LANG_JAPANESE", 
		"Ryoichi Hirose", 
		"Kohhei Nimura", 
		"", 
		"CREDITS_LANG_KOREAN", 
		"Eunji Jang", 
		"Juhwa Lee", 
	]}, 
	{"header": "CREDITS_BUILT_WITH", "id": false, "entries": [
		"Godot Engine", 
		"GodotSteam", 
		"PublicPixel Font", 
		"Ark-Pixel Font", 
		"Dither Portals Shader"
	]}, 
	{"header": "CREDITS_SPECIAL_THANKS", "id": false, "entries": [
		"AmyCosmic", 
		"SuperChouette", 
		"Pol", 
		"Arachnomonkey", 
		"The Original              StacksMaster", 
		"ProfessorParsnips", 
		"UwU", 
		"andreasthuis", 
		"TheOwlLegend", 
		"baconmemes (Voices in stacksmaster head)", 
		"Celsius2424", 
		"Multirate", 
		"CodBoy", 
		"! Tom", 
		"SmoothSussyCat", 
		"Old Man Life Alert", 
		"ReCoolest", 
		"Despect", 
		"yorpyorpyorp", 
		"iV", 
		"AjgorVirus", 
		"Moki", 
		"davinin", 
		"KapsLockArt", 
		"PetitJusGames", 
		"Rubius", 
		"Blitz", 
		"InterndotGif", 
		"Idle Cub", 
		"GrayStillPlays", 
		"NoPoly", 
		"DangerouslyFunny", 
		"Mynthos", 
	]}, 
]


@onready var credits_list: VBoxContainer = $ColorRect / MarginContainer / VBoxContainer / ScrollContainer / CreditsList
@onready var scroll: ScrollContainer = $ColorRect / MarginContainer / VBoxContainer / ScrollContainer
@onready var back_button: Button = $ColorRect / MarginContainer / VBoxContainer / ButtonContainer / BackButton

var ui_audio_player: = AudioStreamPlayer.new()
var _scroll_accum: = 0.0
var _top_hold: = 0.0
var _bottom_hold: = 0.0
var _employee_id: = 0
var terminal: bool = false
var _touch_drag_id: int = -1
var _touch_drag_pause_s: float = 0.0
const MAIN_MENU_SCENE: = "res://scenes/main_menu.tscn"






func _ready() -> void :
	add_child(ui_audio_player)
	ui_audio_player.bus = "UI"
	ui_audio_player.volume_db = -8

	add_to_group("CreditsMenu")
	InputManager.input_device_changed.connect(_on_input_device_changed)

	_build_credits()
	if terminal:
		$ColorRect.color.a = 1.0
		back_button.text = tr("END_MAIN_MENU")

	hide()
	MenuManager.register_scaled_menu($ColorRect)


func _on_input_device_changed(is_gamepad: bool) -> void :
	if is_gamepad and visible and back_button:
		back_button.grab_focus()


func _process(delta: float) -> void :
	if not visible or scroll == null:
		return
	if _touch_drag_id != -1:
		return
	if _touch_drag_pause_s > 0.0:
		_touch_drag_pause_s = maxf(0.0, _touch_drag_pause_s - delta)
		return

	var v_bar: = scroll.get_v_scroll_bar()
	var max_scroll: = int(maxf(v_bar.max_value - scroll.size.y, 0.0))


	if max_scroll > 0 and scroll.scroll_vertical >= max_scroll:
		_bottom_hold += delta

		if _bottom_hold >= LOOP_HOLD:
			_bottom_hold = 0.0

			_top_hold = 0.0
			scroll.scroll_vertical = 0

		return


	if scroll.scroll_vertical <= 0 and _top_hold < LOOP_HOLD:
		_top_hold += delta


		if InputManager.using_gamepad and Input.get_axis("ui_up", "ui_down") > 0.0:
			_top_hold = LOOP_HOLD

		return

	_scroll_accum += AUTO_SCROLL_SPEED * delta


	if InputManager.using_gamepad:
		var dir: = Input.get_axis("ui_up", "ui_down")
		_scroll_accum += dir * MANUAL_SCROLL_SPEED * delta

	var whole: = int(_scroll_accum)

	if whole != 0:
		scroll.scroll_vertical += whole
		_scroll_accum -= whole






func _build_credits() -> void :
	for child in credits_list.get_children():
		child.queue_free()

	_employee_id = 0

	for section in SECTIONS:
		_add_header(tr(section["header"]))

		for entry in section["entries"]:
			if section.get("id", false):
				_employee_id += 1

			_add_entry("" if entry.is_empty() else tr(entry))

		_add_spacer()


	_add_closing(tr("CREDITS_CLOSING"))


func _add_header(text: String) -> void :
	var label: = Label.new()
	label.text = text
	label.uppercase = true
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	label.add_theme_color_override("font_color", COLOR_HEADER)
	label.add_theme_font_size_override("font_size", 40)
	credits_list.add_child(label)


func _add_entry(text: String) -> void :
	var label: = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	label.add_theme_color_override("font_color", COLOR_ENTRY)
	label.add_theme_font_size_override("font_size", 30)
	credits_list.add_child(label)


func _add_spacer() -> void :
	var spacer: = Control.new()
	spacer.custom_minimum_size = Vector2(0, 40)
	credits_list.add_child(spacer)


func _add_closing(text: String) -> void :
	var label: = Label.new()
	label.text = text
	label.uppercase = true
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	label.add_theme_color_override("font_color", COLOR_CLOSING)
	label.add_theme_font_size_override("font_size", 30)
	credits_list.add_child(label)






func _on_back_pressed() -> void :
	_play_ui_sound(click_sound)

	if terminal:
		get_tree().paused = false
		Engine.time_scale = 1.0
		MenuManager.current_menu = null
		MenuManager.menu_stack.clear()
		MenuManager.game_paused = false

		ObjectPoolManager.recycle_all_active()
		GameState.reset_all()
		UnlockManager.reset()
		ComboSystem.reset_runtime()
		WorkbenchSpawning.reset()

		GameProgression.reset_run_state()
		GameProgression.current_phase = GameProgression.Phase.PHASE_0
		GameProgression.demo_end_triggered = false
		GameProgression.elevator_exited = false
		GameProgression.can_pause = false


		SaveManager.should_load_on_ready = false
		SaveManager.is_press_spawned = false
		SaveManager.autosave_timer = 0.0
		SaveManager.pending_camera_data = {}
		SaveManager.pending_sandbox_grant = false

		if MusicManager.has_method("stop_music"):
			MusicManager.stop_music()

		LoadingScreen.load_scene(MAIN_MENU_SCENE)
		return

	MenuManager.go_back()


func _input(event: InputEvent) -> void :
	if not visible or scroll == null:
		return
	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			if _touch_drag_id == -1 and scroll.get_global_rect().has_point(ev.position):
				_touch_drag_id = ev.index
		elif ev.index == _touch_drag_id:
			_touch_drag_id = -1
			_touch_drag_pause_s = 1.5
	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		if ev.index == _touch_drag_id:
			scroll.scroll_vertical = maxi(0, scroll.scroll_vertical - int(round(ev.relative.y * 1.15)))
			_touch_drag_pause_s = 1.5
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void :
	if MenuManager.current_menu != self:
		return

	if event.is_action_pressed("esc") or event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()






func _play_ui_sound(stream: AudioStream, pitch_variation: float = 0.05):
	MenuManager.play_ui_sound(stream, pitch_variation)


func _on_mouse_entered() -> void :
	_play_ui_sound(hover_sound)
