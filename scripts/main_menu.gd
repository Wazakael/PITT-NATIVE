extends CanvasLayer

@export var hover_sound: AudioStream
@export var click_sound: AudioStream
@export var main_music: AudioStream

var ui_audio_player: = AudioStreamPlayer.new()
var music_stream_player_3d: = AudioStreamPlayer.new()
var ignore_input: bool = false


var _pending_new_game: bool = false
var _pending_preset: String = "standard"
var _pending_overrides: Dictionary = {}
const FEEDBACK_FORM_URL = "https://forms.gle/tPnGskHMFMFwpU718"

const SaveSlotRow = preload("res://scenes/save_slot_row.tscn")
const RenameDialog = preload("res://scripts/rename_dialog.gd")

@onready var slot_container: Node = get_node_or_null("Background/MenuLoad/ScrollContainer/SlotContainer")
@onready var rename_button: Button = get_node_or_null("Background/MenuLoad/Rename")


@onready var mode_menu: Control = get_node_or_null("Background/MenuMode")
@onready var monthly_menu: Control = get_node_or_null("Background/MenuMonthly")
@onready var monthly_button: Button = get_node_or_null("Background/MenuButtons/Monthly")
@onready var continue_button: Button = get_node_or_null("Background/MenuButtons/Continue")
@onready var sandbox_button: Button = get_node_or_null("Background/MenuButtons/Sandbox")
@onready var play_button: Button = get_node_or_null("Background/MenuButtons/Play")

@onready var coop_menu: Control = get_node_or_null("Background/MenuCoop")
@onready var coop_button: Button = get_node_or_null("Background/MenuButtons/Coop")
@onready var slot_card = get_node_or_null("Background/SlotCard")
@onready var prompt_bar = get_node_or_null("Background/PromptBar")
var _continue_slot: int = 0
var _mode_from_main: = false
var _sandbox_from_coop: = false
var _monthly_resume: Dictionary = {}
var _new_game_target: int = -1
var _dead_slots: Dictionary = {}
var _was_guest: = false

var _slot_rows: Array[Button] = []
var _slot_group: = ButtonGroup.new()
var _selected_slot: int = 0
const SLOT_COLOR_NORMAL: = Color(0.62, 0.62, 0.62)
const SLOT_COLOR_EMPTY: = Color(0.34, 0.34, 0.34)
const SLOT_COLOR_SELECTED: = Color(1.0, 0.82, 0.2)
const MONEY_SUFFIXES: = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]


func _ready():
	add_child(ui_audio_player)
	ui_audio_player.bus = "UI"
	ui_audio_player.volume_db = -8
	add_child(music_stream_player_3d)
	music_stream_player_3d.bus = "Music"
	music_stream_player_3d.stream = main_music

	if main_music:
		music_stream_player_3d.stream = main_music
		music_stream_player_3d.finished.connect( func(): music_stream_player_3d.play())
		music_stream_player_3d.play()

	music_stream_player_3d.play()
	add_to_group("MainMenu")
	_selected_slot = SaveManager.get_last_used_slot()
	SaveManager.set_active_slot(_selected_slot)
	GameState.sandbox_mode = false
	RunRules.reset()

	if mode_menu:
		mode_menu.start_requested.connect(_on_mode_start)
		mode_menu.back_requested.connect(_on_mode_back)

	if monthly_menu:
		monthly_menu.start_requested.connect(_on_monthly_start)
		monthly_menu.continue_requested.connect(_on_monthly_continue)
		monthly_menu.back_requested.connect(_on_monthly_back)

	if coop_menu:
		coop_menu.play_requested.connect(_on_coop_play)
		coop_menu.back_requested.connect(_on_coop_back)

		if coop_menu.has_signal("sandbox_requested"):
			coop_menu.sandbox_requested.connect(_on_coop_sandbox)

	Net.run_start_received.connect(_on_coop_run_start)

	if monthly_button:
		monthly_button.disabled = not RunRules.is_preset_available(RunRules.PRESET_MONTHLY)

	MenuManager.current_menu = get_tree().get_first_node_in_group("MainMenu")
	MenuManager.apply_ui_mouse_mode()
	MusicManager.no_filter = true
	if OS.has_feature("android"):
		_optimize_main_menu_lights()


	InputManager.input_device_changed.connect(_on_input_device_changed)
	if InputManager.using_gamepad:
		_focus_current_panel.call_deferred()

	_update_version_label()
	PostProcessManager.load_graphics_settings()
	_setup_stats_menu_button()
	MenuManager.register_scaled_menu($Background)


	if slot_container and slot_container.get_parent() is ScrollContainer:
		slot_container.get_parent().follow_focus = true

	_populate_slots()

	_continue_slot = SaveManager.get_last_used_slot()

	# Non-blocking GitHub Releases update checker (v1.1.0)
	var updater_script := load("res://scripts/update_checker.gd") as GDScript
	if updater_script:
		var upd: Node = updater_script.new()
		upd.name = "UpdateChecker"
		add_child(upd)

	_build_top50_leaderboard_widget()
	_refresh_top50_leaderboard_async()


func _on_input_device_changed(is_gamepad: bool):
	if is_gamepad:
		_focus_current_panel()
	else:
		var vp = get_viewport()

		if vp:
			vp.gui_release_focus()

	if slot_card:
		slot_card.show_slot(_selected_slot)


func _focus_current_panel():
	"Focus the first enabled button in whichever panel is currently visible."
	if mode_menu and mode_menu.visible:
		mode_menu.grab_default_focus()
	elif monthly_menu and monthly_menu.visible:
		monthly_menu.grab_default_focus()
	elif coop_menu and coop_menu.visible:
		coop_menu.grab_default_focus()
	elif $Background / MenuButtons.visible:
		_grab_first_button($Background / MenuButtons)
	elif $Background / MenuLoad.visible:
		_refresh_action_buttons()
		_grab_first_action_button()
	elif $Background / MenuSandbox.visible:
		_grab_first_button($Background / MenuSandbox)


func _grab_first_button(container: Node):
	for child in container.get_children():
		if child is ScrollContainer:
			continue

		if child is BaseButton and child.visible and not child.disabled:
			child.grab_focus()
			return


		if child is Control and child.visible:
			_grab_first_button(child)
			var vp = get_viewport()

			if vp and vp.gui_get_focus_owner() != null:
				return


func _process(delta: float) -> void :
	_refresh_action_buttons()
	_refresh_coop()
	_update_menu_context()
	_update_lb_visibility()

	# v1.5.8: Gamepad Right Stick vertical scrolling inside Statistics / Achievements modal
	if _stats_modal != null and is_instance_valid(_stats_modal) and _stats_modal.visible:
		var dev_id: int = InputManager.active_device if (InputManager and InputManager.active_device >= 0) else 0
		var ry := Input.get_joy_axis(dev_id, JOY_AXIS_RIGHT_Y)
		if absf(ry) > 0.20:
			var tabs_n := _stats_modal.find_child("StatsTabs", true, false) as TabContainer
			if tabs_n:
				var cur_sc := tabs_n.get_current_tab_control() as ScrollContainer
				if cur_sc:
					cur_sc.scroll_vertical = maxi(0, cur_sc.scroll_vertical + int(round(ry * 920.0 * delta)))

	if $Background / MenuSandbox.visible:
		$Background / MenuSandbox / Continue.disabled = not SaveManager.slot_has_data(SaveManager.SANDBOX_SAVE_PATH)

		$Background / MenuSandbox / NewCopy.disabled = not SaveManager.slot_occupied(_selected_slot)


func _refresh_action_buttons() -> void :
	var has_data: bool = SaveManager.slot_occupied(_selected_slot)
	$Background / MenuLoad / Load.disabled = not has_data or _dead_slots.get(_selected_slot, false)
	$Background / MenuLoad / Delete.disabled = not has_data

	if rename_button:
		rename_button.disabled = not has_data

	if sandbox_button:
		sandbox_button.disabled = not SaveManager.is_game_completed() or Net.is_guest()

	if continue_button:
		continue_button.visible = SaveManager.slot_occupied(_continue_slot)\
		and not _dead_slots.get(_continue_slot, false)\
		and not Net.is_guest()


func _unhandled_input(event: InputEvent) -> void :

	if $Background / MenuLoad.visible and not ignore_input\
	and event is InputEventJoypadButton and event.pressed\
	and SaveManager.slot_occupied(_selected_slot):

		if event.button_index == JOY_BUTTON_X:
			_on_delete_save_pressed()
			get_viewport().set_input_as_handled()
			return

		if event.button_index == JOY_BUTTON_Y:
			_on_rename_pressed()
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("ui_cancel"):
		if mode_menu and mode_menu.visible:

			mode_menu.go_back()
		elif monthly_menu and monthly_menu.visible:
			monthly_menu.go_back()
		elif coop_menu and coop_menu.visible:
			coop_menu.go_back()
		elif $Background / MenuSandbox.visible:

			_on_return_sandbox()
		elif $Background / MenuLoad.visible:

			_on_return_save_load()
		elif $Background / MenuButtons.visible:

			_on_quit_pressed()

		get_viewport().set_input_as_handled()


func _on_play_pressed():
	if ignore_input or Net.is_guest():
		return


	if mode_menu and not _any_slot_occupied():
		$Background / MenuButtons.visible = false
		_mode_from_main = true
		_on_new_game()
		return

	_play_ui_sound(click_sound)
	_refresh_action_buttons()
	_populate_slots()
	$Background / MenuLoad.visible = true
	$Background / MenuButtons.visible = false
	_temporarily_ignore_input()


	if InputManager.using_gamepad:
		_grab_first_action_button.call_deferred()


func _on_options_pressed():
	if ignore_input:
		return

	_play_ui_sound(click_sound)
	MenuManager.open_options_menu()


func _on_credits_pressed():
	if ignore_input:
		return

	_play_ui_sound(click_sound)
	MenuManager.open_credits_menu()


func _on_quit_pressed():
	if ignore_input:
		return

	_play_ui_sound(click_sound)
	var dialog: = ConfirmDialog.new()
	dialog.setup(
		"MENU_CONFIRM_QUIT_TITLE", 
		"MENU_QUIT_FAREWELL", 
		func(): _safe_quit(), 
		"MENU_QUIT", 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		get_node_or_null("Background/MenuButtons/Quit")

	)
	add_child(dialog)


func _safe_quit() -> void :
	if Net and Net.is_active():
		Net.leave()
	if EOSManager:
		if EOSManager.has_method("end_metrics_session"):
			EOSManager.end_metrics_session()
		if EOSManager.has_method("clear_session_state"):
			EOSManager.clear_session_state()
	var tree := get_tree()
	if tree:
		await tree.process_frame
		await tree.process_frame
	if OS.has_feature("android"):
		var f := FileAccess.open("user://pitt_zip_cmd.txt", FileAccess.WRITE)
		if f:
			f.store_string("QUIT_APP")
			f.close()
			return
	if tree:
		tree.quit()


func _optimize_main_menu_lights() -> void :
	# Garde les ombres uniquement sur les 3 lumières principales du menu pour éviter de chauffer le téléphone dans Coop !
	var stack: Array[Node] = [self]
	var kept := 0
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		if n is Light3D and (n as Light3D).shadow_enabled:
			kept += 1
			if kept > 3:
				(n as Light3D).shadow_enabled = false


func _on_feedback_pressed():
	_play_ui_sound(click_sound)











	OS.shell_open(FEEDBACK_FORM_URL)
	print("Opening feedback form: ", FEEDBACK_FORM_URL)


func _play_ui_sound(stream: AudioStream, pitch_variation: float = 0.05):
	MenuManager.play_ui_sound(stream, pitch_variation)


func _on_mouse_entered() -> void :
	_play_ui_sound(hover_sound)


func _on_load_pressed():
	if ignore_input:
		return


	if _dead_slots.get(_selected_slot, false):
		return

	_play_ui_sound(click_sound)
	SaveManager.set_active_slot(_selected_slot)
	if SaveManager.save_exists():


		GameProgression.reset_run_state()
		RunRules.apply_save_data(SaveManager.peek_run_rules())


		if RunRules.is_monthly() and not SaveManager.consume_monthly_resume(RunRules.run_id, RunRules.resume_token):
			SaveManager.mark_run_dead(RunRules.run_id)
			RunRules.reset()
			_populate_slots()
			return

		var saved_phase = SaveManager.peek_saved_phase()

		if saved_phase > GameProgression.Phase.PHASE_0:
			GameProgression.current_phase = saved_phase

		SaveManager.should_load_on_ready = true
		_pending_new_game = false
		_launch_game("res://scenes/world.tscn")
		print("Loading game...")
	else:
		print("No save file found!")


func _on_delete_save_pressed():
	_play_ui_sound(click_sound)
	var target: = _selected_slot
	var dialog: = ConfirmDialog.new()
	dialog.setup(
		"MENU_CONFIRM_DELETE_TITLE", 
		"MENU_CONFIRM_DELETE_BODY", 
		func():
			SaveManager.delete_slot(target)
			_populate_slots(), 

		"MENU_DELETE", 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		$Background / MenuLoad / Delete

	)
	add_child(dialog)


func _on_new_game():
	if ignore_input:
		return

	_play_ui_sound(click_sound)
	var target: = _selected_slot

	if SaveManager.slot_occupied(target):
		target = SaveManager.first_free_slot()

	if target < 0:
		_show_slots_full_notice()
		return

	_new_game_target = target

	if mode_menu == null:
		_begin_new_game()
		return



	$Background / MenuLoad.visible = false
	mode_menu.open()
	_temporarily_ignore_input()



func _begin_new_game() -> void :
	var target: = _new_game_target
	_new_game_target = -1

	if target < 0:
		return

	_selected_slot = target
	SaveManager.set_active_slot(target)
	SaveManager.quarantine_if_corrupt()
	SaveManager.pending_camera_data = {}
	RunRules.begin_new_run(_pending_preset, _pending_overrides)
	_pending_new_game = true
	_launch_game("res://scenes/world.tscn")



func start_new_game_with(preset_id: String, overrides: Dictionary = {}) -> void :
	_pending_preset = preset_id
	_pending_overrides = overrides
	var target: = _selected_slot

	if SaveManager.slot_occupied(target):
		target = SaveManager.first_free_slot()

	if target < 0:
		_show_slots_full_notice()
		return

	_new_game_target = target
	_begin_new_game()


func _on_mode_start(preset_id: String, overrides: Dictionary) -> void :
	if ignore_input:
		return

	_pending_preset = preset_id
	_pending_overrides = overrides
	mode_menu.close()
	_begin_new_game()


func _on_mode_back() -> void :
	_new_game_target = -1
	mode_menu.close()
	_temporarily_ignore_input()

	if _mode_from_main:
		_mode_from_main = false
		$Background / MenuButtons.visible = true

		if InputManager.using_gamepad:
			_grab_first_button.call_deferred($Background / MenuButtons)
	else:
		$Background / MenuLoad.visible = true

		if InputManager.using_gamepad:
			_grab_first_action_button.call_deferred()



func _on_monthly_pressed() -> void :
	if ignore_input or monthly_menu == null or Net.is_active():
		return

	_play_ui_sound(click_sound)
	_monthly_resume = _read_monthly_resume()
	$Background / MenuButtons.visible = false
	monthly_menu.open(_monthly_resume)
	_temporarily_ignore_input()



func _read_monthly_resume() -> Dictionary:
	var info: = {"resumable": false, "month": "", "run_id": ""}
	SaveManager.set_active_save_path(SaveManager.MONTHLY_SAVE_PATH)

	if SaveManager.save_exists():
		var rr: = SaveManager.peek_run_rules()
		var run_id: = String(rr.get("run_id", ""))
		info["run_id"] = run_id
		info["month"] = String(rr.get("rules", {}).get("monthly_id", ""))
		info["resumable"] = SaveManager.can_resume_monthly(run_id, int(rr.get("resume_token", 0)))

	SaveManager.set_active_slot(_selected_slot)
	return info


func _on_monthly_start() -> void :
	if ignore_input:
		return

	if not _monthly_resume.get("resumable", false):
		_start_monthly_fresh()
		return

	var dialog: = ConfirmDialog.new()
	dialog.setup(
		"MONTHLY_ABANDON_TITLE", 
		"MONTHLY_ABANDON_BODY", 
		_start_monthly_fresh, 
		"MONTHLY_ABANDON_CONFIRM", 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		null

	)
	add_child(dialog)


func _start_monthly_fresh() -> void :
	if String(_monthly_resume.get("run_id", "")) != "":
		SaveManager.mark_run_dead(_monthly_resume["run_id"])

	SaveManager.clear_monthly_slot()
	SaveManager.set_active_save_path(SaveManager.MONTHLY_SAVE_PATH)
	SaveManager.pending_camera_data = {}
	GameProgression.reset_run_state()
	monthly_menu.close()
	RunRules.begin_new_run(RunRules.PRESET_MONTHLY)
	_pending_new_game = true
	_launch_game("res://scenes/world.tscn")


func _on_monthly_continue() -> void :
	if ignore_input:
		return

	SaveManager.set_active_save_path(SaveManager.MONTHLY_SAVE_PATH)
	GameProgression.reset_run_state()
	RunRules.apply_save_data(SaveManager.peek_run_rules())


	if not SaveManager.consume_monthly_resume(RunRules.run_id, RunRules.resume_token):
		SaveManager.mark_run_dead(RunRules.run_id)
		RunRules.reset()
		_monthly_resume = _read_monthly_resume()
		monthly_menu.open(_monthly_resume)
		return

	var saved_phase = SaveManager.peek_saved_phase()

	if saved_phase > GameProgression.Phase.PHASE_0:
		GameProgression.current_phase = saved_phase

	monthly_menu.close()
	SaveManager.should_load_on_ready = true
	_pending_new_game = false
	_launch_game("res://scenes/world.tscn")


func _on_monthly_back() -> void :
	monthly_menu.close()
	$Background / MenuButtons.visible = true
	_temporarily_ignore_input()

	if InputManager.using_gamepad and monthly_button:
		monthly_button.grab_focus.call_deferred()


func _on_return_save_load():
	if ignore_input:
		return

	_play_ui_sound(click_sound)
	$Background / MenuLoad.visible = false
	$Background / MenuButtons.visible = true
	_temporarily_ignore_input()


	if InputManager.using_gamepad:
		_grab_first_button.call_deferred($Background / MenuButtons)






func _populate_slots() -> void :
	if slot_container == null:
		return

	for child in slot_container.get_children():
		child.queue_free()

	_slot_rows.clear()

	for info in SaveManager.get_all_slot_infos():
		var row: Button = SaveSlotRow.instantiate()
		slot_container.add_child(row)
		row.toggle_mode = true
		row.button_group = _slot_group
		row.focus_mode = Control.FOCUS_ALL
		_slot_rows.append(row)
		_fill_row(row, info)
		row.pressed.connect(_on_slot_row_pressed.bind(int(info["slot"])))
		row.mouse_entered.connect(_on_mouse_entered)
		row.focus_entered.connect(_on_slot_focus_changed)
		row.focus_exited.connect(_on_slot_focus_changed)

	_refresh_slot_ui()



func _on_slot_focus_changed() -> void :
	_refresh_slot_ui.call_deferred()


func _refresh_slot_ui() -> void :
	if _selected_slot >= 0 and _selected_slot < _slot_rows.size():
		var selected_row: = _slot_rows[_selected_slot]

		if is_instance_valid(selected_row):
			selected_row.button_pressed = true

	var focus_owner: Control = null
	var vp: = get_viewport()

	if vp:
		focus_owner = vp.gui_get_focus_owner()

	for i in _slot_rows.size():
		var row: = _slot_rows[i]

		if not is_instance_valid(row):
			continue

		var occupied: bool = bool(row.get_meta("occupied", false))

		var color: Color = SLOT_COLOR_SELECTED if i == _selected_slot\
		else (SLOT_COLOR_NORMAL if occupied else SLOT_COLOR_EMPTY)

		_tint_row(row, color)


		_set_row_label(row, "Number", ("> %02d" if row == focus_owner else "  %02d") % (i + 1))

	_wire_slot_focus_neighbors()

	if slot_card:
		slot_card.show_slot(_selected_slot)


func _tint_row(row: Node, color: Color) -> void :
	_tint_row_label(row, "Number", color)
	_tint_row_label(row, "Name", color)
	_tint_row_label(row, "Info", color * 0.75)


func _tint_row_label(row: Node, label_name: String, color: Color) -> void :
	var node: = row.find_child(label_name, true, false)

	if node is Label:
		node.add_theme_color_override("font_color", color)


func _wire_slot_focus_neighbors() -> void :
	if _slot_rows.is_empty():
		return

	var actions: = _enabled_action_buttons()
	var last_row: = _slot_rows.size() - 1


	var entry_row: Button = _slot_rows[clampi(_selected_slot, 0, last_row)]

	for i in _slot_rows.size():
		var row: = _slot_rows[i]

		var above: Control = _slot_rows[i - 1] if i > 0 else row
		var below: Control = row

		if i < last_row:
			below = _slot_rows[i + 1]
		elif not actions.is_empty():
			below = actions[0]

		row.focus_neighbor_top = row.get_path_to(above)
		row.focus_neighbor_bottom = row.get_path_to(below)
		row.focus_previous = row.get_path_to(above)
		row.focus_next = row.get_path_to(below)

		row.focus_neighbor_left = row.get_path_to(row)
		row.focus_neighbor_right = row.get_path_to(row)

	for i in actions.size():
		var btn: = actions[i]

		var prev: Control = actions[i - 1] if i > 0 else entry_row
		var next: Control = actions[i + 1] if i < actions.size() - 1 else btn
		btn.focus_neighbor_top = btn.get_path_to(prev)
		btn.focus_neighbor_bottom = btn.get_path_to(next)
		btn.focus_previous = btn.get_path_to(prev)
		btn.focus_next = btn.get_path_to(next)


func _enabled_action_buttons() -> Array[Button]:
	var out: Array[Button] = []
	_collect_action_buttons($Background / MenuLoad, out)
	out.sort_custom( func(a: Button, b: Button): return a.global_position.y < b.global_position.y)
	return out


func _collect_action_buttons(node: Node, out: Array[Button]) -> void :
	for child in node.get_children():
		if child is ScrollContainer:
			continue

		if child is Button:
			if child.visible and not child.disabled:
				out.append(child)

		elif child is Control and child.visible:
			_collect_action_buttons(child, out)


func _grab_first_action_button() -> void :
	for b in _enabled_action_buttons():
		b.grab_focus()
		return


func _fill_row(row: Button, info: Dictionary) -> void :
	var slot: int = int(info["slot"])
	row.set_meta("occupied", bool(info["occupied"]))
	_dead_slots[slot] = bool(info.get("dead", false))
	_set_row_label(row, "Number", "  %02d" % (slot + 1))

	if not info["occupied"]:
		_set_row_label(row, "Name", tr("MENU_SLOT_EMPTY"))
		_set_row_label(row, "Info", "")
		return

	var display_name: String = str(info.get("name", ""))

	if display_name == "":
		display_name = tr("MENU_SLOT_DEFAULT_NAME") % (slot + 1)

	_set_row_label(row, "Name", display_name)
	_set_row_label(row, "Info", _slot_summary(info))




func _set_row_label(row: Node, label_name: String, text: String) -> void :
	var node: = row.find_child(label_name, true, false)

	if node is Label:
		node.text = text


func _slot_summary(info: Dictionary) -> String:
	var parts: = PackedStringArray()

	if info.get("finished", false):
		parts.append(tr("MENU_SLOT_FINISHED"))
	elif info.get("dead", false):
		parts.append(tr("MENU_SLOT_DEAD"))

	var mode: = String(info.get("mode", RunRules.PRESET_STANDARD))

	if mode != RunRules.PRESET_STANDARD:
		parts.append(tr(RunRules.get_mode_label_key(mode)))

	parts.append(tr("MENU_SLOT_PHASE") % int(info.get("phase", 0)))
	parts.append("%s$" % _compact_money(str(info.get("money", "0"))))
	parts.append(_format_play_time(float(info.get("play_time", 0.0))))
	var ts: = int(info.get("timestamp", 0))

	if ts > 0:
		var d: = Time.get_datetime_dict_from_unix_time(ts)
		parts.append("%04d-%02d-%02d" % [d.year, d.month, d.day])

	return " | ".join(parts)


func _format_play_time(seconds: float) -> String:
	var total: = int(seconds)
	return "%dh%02d" % [total / 3600, (total % 3600) / 60]


func _on_slot_row_pressed(slot: int) -> void :
	if ignore_input:
		return

	_play_ui_sound(click_sound)
	_selected_slot = slot
	SaveManager.set_active_slot(slot)
	_refresh_slot_ui()
	_apply_slot_selection()


func _apply_slot_selection() -> void :
	if _selected_slot >= 0 and _selected_slot < _slot_rows.size():
		var row: = _slot_rows[_selected_slot]

		if is_instance_valid(row):
			row.button_pressed = true


func _on_rename_pressed() -> void :
	if ignore_input or not SaveManager.slot_occupied(_selected_slot):
		return

	_play_ui_sound(click_sound)
	var target: = _selected_slot
	var info: = SaveManager.get_slot_info(target)
	var current: String = str(info.get("name", ""))

	if current == "":
		current = tr("MENU_SLOT_DEFAULT_NAME") % (target + 1)

	var dialog = RenameDialog.new()
	dialog.setup(
		current, 
		func(new_name: String):
			SaveManager.set_slot_name(target, new_name)
			_populate_slots(), 

		click_sound, 
		hover_sound, 
		rename_button

	)
	add_child(dialog)


func _show_slots_full_notice() -> void :
	var dialog: = ConfirmDialog.new()
	dialog.setup(
		"MENU_SLOTS_FULL_TITLE", 
		"MENU_SLOTS_FULL_BODY", 
		Callable(), 
		"MENU_BACK", 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		$Background / MenuLoad / Delete

	)
	add_child(dialog)






func _on_sandbox_pressed():
	if ignore_input or Net.is_guest():
		return

	_play_ui_sound(click_sound)
	$Background / MenuButtons.visible = false
	$Background / MenuSandbox.visible = true
	_temporarily_ignore_input()

	if InputManager.using_gamepad:
		_grab_first_button.call_deferred($Background / MenuSandbox)


func _on_return_sandbox():
	if ignore_input:
		return

	_play_ui_sound(click_sound)
	$Background / MenuSandbox.visible = false

	if _sandbox_from_coop and coop_menu:
		_sandbox_from_coop = false
		coop_menu.open()
		_temporarily_ignore_input()
		return

	$Background / MenuButtons.visible = true
	_temporarily_ignore_input()

	if InputManager.using_gamepad and sandbox_button:
		sandbox_button.grab_focus.call_deferred()


func _on_sandbox_continue():
	if ignore_input:
		return

	_play_ui_sound(click_sound)

	if not SaveManager.slot_has_data(SaveManager.SANDBOX_SAVE_PATH):
		return

	_start_sandbox_load()


func _on_sandbox_new_copy():
	if ignore_input:
		return

	_play_ui_sound(click_sound)

	if not SaveManager.slot_has_data(SaveManager.SAVE_FILE_PATH):
		return

	_confirm_sandbox_overwrite($Background / MenuSandbox / NewCopy, func():
		if SaveManager.copy_normal_save_to_sandbox():
			_start_sandbox_load())


func _on_sandbox_new_fresh():
	if ignore_input:
		return

	_play_ui_sound(click_sound)
	_confirm_sandbox_overwrite($Background / MenuSandbox / NewFresh, func(): _start_sandbox_fresh())



func _confirm_sandbox_overwrite(focus_node: Control, on_confirm: Callable) -> void :
	if not SaveManager.slot_has_data(SaveManager.SANDBOX_SAVE_PATH):
		on_confirm.call()
		return

	var dialog: = ConfirmDialog.new()
	dialog.setup(
		"MENU_SANDBOX_OVERWRITE_TITLE", 
		"MENU_SANDBOX_OVERWRITE_BODY", 
		on_confirm, 
		"MENU_OVERWRITE", 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		focus_node

	)
	add_child(dialog)


func _start_sandbox_load():
	GameState.sandbox_mode = true
	SaveManager.set_active_save_path(SaveManager.SANDBOX_SAVE_PATH)


	GameProgression.reset_run_state()
	RunRules.apply_save_data(SaveManager.peek_run_rules())
	RunRules.to_sandbox()
	var saved_phase = SaveManager.peek_saved_phase()

	if saved_phase > GameProgression.Phase.PHASE_0:
		GameProgression.current_phase = saved_phase

	SaveManager.should_load_on_ready = true
	_pending_new_game = false
	_launch_game("res://scenes/world.tscn")


func _start_sandbox_fresh():
	GameState.sandbox_mode = true
	SaveManager.clear_sandbox_slot()
	SaveManager.set_active_save_path(SaveManager.SANDBOX_SAVE_PATH)
	SaveManager.pending_camera_data = {}

	GameProgression.reset_run_state()
	GameProgression.current_phase = GameProgression.Phase.PHASE_1
	RunRules.begin_new_run(RunRules.PRESET_SANDBOX)
	_pending_new_game = true
	_launch_game("res://scenes/world.tscn")


func _temporarily_ignore_input():
	ignore_input = true


	var timer = get_tree().create_timer(0.15)
	timer.timeout.connect( func(): ignore_input = false)






func _launch_game(scene_path: String):
	Net.host_start_run()
	NetWorld.begin_run()
	hide()
	music_stream_player_3d.stop()
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	MenuManager.game_paused = false
	MenuManager.current_menu = null
	MusicManager.no_filter = false


	var paths: Array[String] = []
	paths.append_array(ObjectPoolManager.get_all_resource_paths())
	paths.append_array(WorkbenchSpawning.get_all_resource_paths())
	paths.append("res://scenes/beams.tscn")
	paths.append("res://scenes/static_body_3d_parkour.tscn")
	paths.append("res://scenes/static_body_3d_room.tscn")
	paths.append("res://scenes/loop_puzzle.tscn")
	paths.append("res://assets/TRACK 1 VERSION 2.mp3")
	paths.append("res://assets/TRACK 2.mp3")
	paths.append("res://assets/Phase3Music.mp3")
	paths.append("res://assets/Phase4Music.mp3")

	if "res://scenes/press.tscn" not in paths:
		paths.append("res://scenes/press.tscn")

	if "res://scenes/gambling_terminal.tscn" not in paths:
		paths.append("res://scenes/gambling_terminal.tscn")


	var unique_paths: Array[String] = []

	for p in paths:
		if p not in unique_paths:
			unique_paths.append(p)


	LoadingScreen.load_resources_then_scene(unique_paths, scene_path, _on_resources_loaded)


func _on_resources_loaded(loaded: Dictionary):
	LoadingScreen.diag_stage = "POOL_INIT"
	await ObjectPoolManager.initialize(loaded)
	LoadingScreen.diag_stage = "WORKBENCH_INIT"
	WorkbenchSpawning.initialize(loaded)
	LoadingScreen.diag_stage = "COMBO_INIT"
	ComboSystem.initialize(loaded)
	LoadingScreen.diag_stage = "PROGRESSION_INIT"
	GameProgression.initialize(loaded)
	GameState.loaded_resources = loaded

	if _pending_new_game:
		LoadingScreen.diag_stage = "SETUP_NEW_GAME"
		_pending_new_game = false
		GameProgression.setup_new_game()
		_apply_starting_cash()

		if GameState.sandbox_mode:
			SaveManager.pending_sandbox_grant = true

		if UnlockManager.DEBUG and UnlockManager.DEBUG_UNLOCK_ALL:
			UnlockManager.debug_apply_all()

	LoadingScreen.proceed_to_scene()




func _apply_starting_cash() -> void :
	var cash: = int(RunRules.get_rule("starting_cash"))

	if cash <= 0:
		return

	GameState.money.add_int(cash)
	GameState.money_updated.emit(GameState.money)


func _update_version_label() -> void :
	var version_label: Label = $Background / Version

	if not version_label:
		return

	var version_string: String = String(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	if FileAccess.file_exists("user://updates/patch.pck") and FileAccess.file_exists("user://updates/patch_version.txt"):
		var pv := FileAccess.get_file_as_string("user://updates/patch_version.txt").strip_edges().trim_prefix("v").trim_prefix("V")
		if pv != "" and UpdateChecker._is_newer_version(pv, version_string):
			version_string = pv
			ProjectSettings.set_setting("application/config/version", pv)

	var prefix: String = "DEMO " if GameState.IS_DEMO else ""
	version_label.text = "%sV%s" % [prefix, version_string]
	if OS.has_feature("android"):
		var vp := get_viewport()
		var vp_sz := vp.get_visible_rect().size if vp else Vector2(1706, 960)
		var ins: Dictionary = PostProcessManager.get_real_safe_insets(vp_sz) if (PostProcessManager and PostProcessManager.has_method("get_real_safe_insets")) else {"left": 14.0}
		var shift_x := maxf(14.0, float(ins.get("left", 6.0)) + 8.0)
		if version_label.offset_left < shift_x:
			var delta_x := shift_x - version_label.offset_left
			version_label.offset_left += delta_x
			version_label.offset_right += delta_x


func _compact_money(digits: String) -> String:
	var s: = digits.lstrip("0")

	if s == "":
		return "0"

	var tier: = (s.length() - 1) / 3

	if tier <= 0:
		return s

	var lead: = s.length() - tier * 3
	var mantissa: = s.substr(0, lead)
	var frac: = s.substr(lead, 2)

	if tier >= MONEY_SUFFIXES.size():
		return "%s.%se%d" % [mantissa, frac, s.length() - 1]

	return "%s.%s%s" % [mantissa, frac, MONEY_SUFFIXES[tier]]



func _on_continue_pressed() -> void :
	if ignore_input or Net.is_guest():
		return

	_selected_slot = _continue_slot
	_on_load_pressed()


func _any_slot_occupied() -> bool:
	for slot in SaveManager.MAX_SAVE_SLOTS:
		if SaveManager.slot_occupied(slot):
			return true

	return false




func _update_menu_context() -> void :
	var load_open: bool = $Background / MenuLoad.visible

	if slot_card:
		slot_card.visible = load_open

	if prompt_bar == null:
		return

	if monthly_menu and monthly_menu.visible:
		prompt_bar.set_prompts(["select", "back", "tabs", "months"])
	elif mode_menu and mode_menu.visible:
		prompt_bar.set_prompts(["change", "select", "back"] if %CustomPanel.visible else ["select", "back"])
	elif coop_menu and coop_menu.visible:
		prompt_bar.set_prompts(["select", "back"])
	elif load_open:
		prompt_bar.set_prompts(["select", "back", "delete", "rename"])
	elif $Background / MenuSandbox.visible:
		prompt_bar.set_prompts(["select", "back"])
	else:
		prompt_bar.set_prompts(["select"])






func _on_coop_pressed() -> void :
	if ignore_input or coop_menu == null:
		return

	_play_ui_sound(click_sound)
	_show_coop_menu()


func _show_coop_menu() -> void :
	_close_side_panels()
	$Background / MenuButtons.visible = false
	coop_menu.open()
	_temporarily_ignore_input()




func _on_coop_play() -> void :
	if ignore_input:
		return

	coop_menu.close()
	$Background / MenuButtons.visible = true
	_on_play_pressed()




func _on_coop_sandbox() -> void :
	if ignore_input:
		return

	coop_menu.close()
	_sandbox_from_coop = true
	_on_sandbox_pressed()


func _on_coop_back() -> void :
	coop_menu.close()
	$Background / MenuButtons.visible = true
	_temporarily_ignore_input()
	if EOSManager and not EOSManager.cached_leaderboard.is_empty():
		_render_lb_data(EOSManager.cached_leaderboard)
	else:
		_update_my_rank_footer(0, _get_best_local_score())
	_update_coop_lobby_badge_async()

	if InputManager.using_gamepad and coop_button:
		coop_button.grab_focus.call_deferred()





func _refresh_coop() -> void :
	var guest: = Net.is_guest()

	if monthly_button:
		monthly_button.disabled = not RunRules.is_preset_available(RunRules.PRESET_MONTHLY)\
		or Net.is_active()

	if coop_button:
		coop_button.visible = Net.is_available()

	if play_button:
		play_button.disabled = guest

	if guest and not _was_guest and coop_menu and not coop_menu.visible:
		_show_coop_menu()

	_was_guest = guest

	if Net.menu_popup_key != "" and not ignore_input:
		_show_coop_popup()


func _show_coop_popup() -> void :
	var rejoin: = Net.can_rejoin()
	var dialog: = ConfirmDialog.new()
	dialog.setup(
		"COOP_POPUP_TITLE", 
		Net.take_menu_popup(), 
		( func(): Net.rejoin()) if rejoin else Callable(), 
		"COOP_REJOIN" if rejoin else "MENU_BACK", 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		coop_button

	)
	add_child(dialog)



func _close_side_panels() -> void :
	if mode_menu and mode_menu.visible:
		mode_menu.close()

	if monthly_menu and monthly_menu.visible:
		monthly_menu.close()

	_new_game_target = -1
	_mode_from_main = false
	_sandbox_from_coop = false
	$Background / MenuLoad.visible = false
	$Background / MenuSandbox.visible = false






func _on_coop_run_start(info: Dictionary) -> void :
	_close_side_panels()

	if coop_menu:
		coop_menu.close()

	var loaded: = String(info.get("save_path", "")) != ""
	GameProgression.reset_run_state()
	GameState.sandbox_mode = bool(info.get("sandbox", false))

	var rules = info.get("rules", {})

	RunRules.apply_save_data(rules if rules is Dictionary else {})

	if loaded and GameState.sandbox_mode:
		RunRules.to_sandbox()

	var phase: = mini(int(info.get("phase", 0)), int(GameProgression.Phase.PHASE_4))

	if phase > GameProgression.Phase.PHASE_0:
		GameProgression.current_phase = phase

	SaveManager.set_active_save_path(Net.GUEST_SAVE_PATH)
	SaveManager.pending_camera_data = {}
	SaveManager.should_load_on_ready = loaded
	_pending_new_game = not loaded
	_launch_game("res://scenes/world.tscn")


# ==============================================================================
# TOP 50 GLOBAL LEADERBOARD WIDGET (Top-Right, Compact, Touch-Scrollable + My Rank)
# ==============================================================================

const LB_TITLE_I18N := {
	"en": "TOP 50 GLOBAL", "fr": "TOP 50 MONDIAL", "es": "TOP 50 GLOBAL",
	"de": "TOP 50 GLOBAL", "pt-br": "TOP 50 GLOBAL", "pl": "TOP 50 ŚWIAT",
	"ru": "ТОП 50 МИР", "cn": "全球前50", "jp": "世界TOP 50", "ko": "글로벌 TOP 50",
}
const LB_YOU_I18N := {
	"en": "YOU", "fr": "TOI", "es": "TÚ", "de": "DU",
	"pt-br": "VOCÊ", "pl": "TY", "ru": "ТЫ", "cn": "你", "jp": "あなた", "ko": "나",
}
const LB_LOADING_I18N := {
	"en": "Loading Top 50...", "fr": "Chargement Top 50...", "es": "Cargando Top 50...",
	"de": "Lade Top 50...", "pt-br": "Carregando Top 50...", "pl": "Ładowanie Top 50...",
	"ru": "Загрузка Топ 50...", "cn": "加载前50...", "jp": "読み込み中...", "ko": "불러오는 중...",
}
const LB_EMPTY_I18N := {
	"en": "No ranked scores yet", "fr": "Aucun score classé", "es": "Sin puntuaciones aún",
	"de": "Noch keine Punkte", "pt-br": "Sem pontuações", "pl": "Brak wyników",
	"ru": "Пока нет рекордов", "cn": "暂无排名", "jp": "記録なし", "ko": "기록 없음",
}
const DEV_PUIDS: PackedStringArray = [
	"0002047c34f142bb8ecf8b45a05dec94",
	"0002caff4a9d4b38a4f54970066f75a0",
]
const DEV_DEFAULT_NAMES := {
	"0002047c34f142bb8ecf8b45a05dec94": "Wazakael",
	"0002caff4a9d4b38a4f54970066f75a0": "TEST",
}
const LB_NICK_TITLE_I18N := {
	"en": "Your Nickname", "fr": "Votre Pseudo", "es": "Tu Apodo",
	"de": "Dein Spitzname", "pt-br": "Seu Apelido", "pl": "Twój Pseudonim",
	"ru": "Ваш никнейм", "cn": "你的昵称", "jp": "ニックネーム", "ko": "닉네임",
}
const LB_CANCEL_I18N := {
	"en": "Cancel", "fr": "Annuler", "es": "Cancelar",
	"de": "Abbrechen", "pt-br": "Cancelar", "pl": "Anuluj",
	"ru": "Отмена", "cn": "取消", "jp": "キャンセル", "ko": "취소",
}
const LB_NICK_ERR_I18N := {
	"en": "Invalid nickname (3-20 chars)", "fr": "Pseudo invalide (3-20 car.)", "es": "Apodo inválido (3-20 car.)",
	"de": "Ungültiger Name (3-20 Z.)", "pt-br": "Apelido inválido (3-20 car.)", "pl": "Nieprawidłowy nick (3-20 zn.)",
	"ru": "Неверный ник (3-20 симв.)", "cn": "昵称无效（3-20个字符）", "jp": "無効な名前（3-20文字）", "ko": "잘못된 닉네임 (3-20자)",
}

var _lb_panel: PanelContainer = null
var _lb_title_lbl: Label = null
var _lb_toggle_btn: Button = null
var _lb_refresh_btn: Button = null
var _lb_body_vbox: VBoxContainer = null
var _lb_scroll: ScrollContainer = null
var _lb_rows_box: VBoxContainer = null
var _lb_my_rank_lbl: Label = null
var _lb_me_btn: Button = null
var _lb_my_row: Control = null
var _lb_rename_btn: Button = null
var _lb_rename_modal: Control = null
var _stats_btn: Button = null
var _stats_modal: Control = null
var _stats_drag_id: int = -1
var _stats_drag_scroll: ScrollContainer = null
var _lb_collapsed: bool = false
var _lb_drag_id: int = -1
var _lb_drag_accum: float = 0.0
var _lb_font: Font = null
var _lb_update_banner_offset: float = 0.0
var _coop_base_text: String = ""
var _coop_active_lobbies: int = 0


func _get_lb_locale() -> String:
	return LocalizationManager.get_locale() if LocalizationManager else "en"


func _get_my_display_name() -> String:
	# 1. Always prefer the exact saved nickname from user://lan_profile.cfg first!
	var cfg := ConfigFile.new()
	if cfg.load("user://lan_profile.cfg") == OK:
		var saved := String(cfg.get_value("lan", "nickname", "")).strip_edges()
		if saved != "":
			return saved
	# 2. Fallback to EOSManager / Net.transport
	if EOSManager and EOSManager.has_method("get_saved_player_name"):
		return EOSManager.get_saved_player_name()
	return "Worker"


func _read_all_slot_stats() -> Dictionary:
	var best_enc: int = 0
	var max_combo: int = int(GameState.max_combo) if GameState else 0
	if ComboSystem != null:
		max_combo = maxi(max_combo, int(ComboSystem.current_combo))
	var total_fed: int = int(GameState.total_products_consumed) if GameState else 0
	var total_play_s: float = 0.0
	var best_phase: int = 0
	var active_saves: int = 0
	var best_solo_big: BigInt = BigInt.from_int(0)
	if SaveManager and SaveManager.has_method("_migrate_existing_local_saves_v170"):
		SaveManager._migrate_existing_local_saves_v170()
	var live_ranked := (SaveManager == null or not SaveManager.current_save_unranked) and (Net == null or not Net.is_guest())
	if live_ranked and GameState and GameState.total_money_gained != null:
		var live_g: String = GameState.total_money_gained.to_plain_string() if GameState.total_money_gained is BigInt else str(GameState.total_money_gained)
		var lb_tmp := BigInt.from_string(live_g)
		if lb_tmp.compare(best_solo_big) > 0:
			best_solo_big = lb_tmp
		best_enc = maxi(best_enc, EOSManager.encode_bigint_score(live_g) if (EOSManager and EOSManager.has_method("encode_bigint_score")) else 0)
	var max_slots: int = SaveManager.MAX_SAVE_SLOTS if (SaveManager and "MAX_SAVE_SLOTS" in SaveManager) else 10
	if SaveManager and SaveManager.has_method("get_slot_info"):
		var slot_fed := 0
		for si in range(max_slots):
			var sinfo: Variant = SaveManager.get_slot_info(si)
			if sinfo is Dictionary and bool(sinfo.get("occupied", false)):
				active_saves += 1
				slot_fed += int(sinfo.get("products", 0))
				total_play_s += float(sinfo.get("play_time", 0.0))
				best_phase = maxi(best_phase, int(sinfo.get("phase", 0)))
				# Read exact total_money_gained & verify device-bound native signature (blocks PC / shared saves from Top 50!)
				var sp: String = String(SaveManager.slot_path(si)) if SaveManager.has_method("slot_path") else ("user://savegame.save" if si == 0 else ("user://savegame_%d.save" % (si + 1)))
				if FileAccess.file_exists(sp):
					var sf: FileAccess = FileAccess.open_encrypted_with_pass(sp, FileAccess.READ, SaveManager.SAVE_PASSWORD) if SaveManager.IS_ENCRYPTED else FileAccess.open(sp, FileAccess.READ)
					if sf == null and SaveManager.IS_ENCRYPTED:
						sf = FileAccess.open(sp, FileAccess.READ)
					if sf:
						var parsed = JSON.parse_string(sf.get_as_text())
						sf.close()
						if parsed is Dictionary:
							var gs = parsed.get("game_state", {})
							if gs is Dictionary:
								max_combo = maxi(max_combo, int(gs.get("max_combo", 0)))
								var slot_ranked: bool = SaveManager.is_save_dict_ranked(parsed) if SaveManager.has_method("is_save_dict_ranked") else true
								if slot_ranked:
									var tg_str: String = str(gs.get("total_money_gained", "0"))
									var m_str2: String = str(gs.get("money", "0"))
									for cand_s in [tg_str, m_str2]:
										var cb := BigInt.from_string(cand_s)
										if cb.compare(best_solo_big) > 0:
											best_solo_big = cb
		total_fed = maxi(total_fed, slot_fed)

	# Add Guest's personal verified Co-op earnings (products personally thrown/pushed/swept into the pit in friends' games)
	var coop_cfg := ConfigFile.new()
	if coop_cfg.load("user://pitt_coop_personal.cfg") == OK:
		var owner_id := SaveManager.get_native_owner_id() if (SaveManager and SaveManager.has_method("get_native_owner_id")) else OS.get_unique_id()
		var c_owner := String(coop_cfg.get_value("coop", "owner_id", ""))
		var c_str := String(coop_cfg.get_value("coop", "earned", "0"))
		var c_sig := String(coop_cfg.get_value("coop", "sig", ""))
		if c_owner == owner_id and c_sig == ("PITT_COOP_V1|" + owner_id + "|" + c_str).sha256_text():
			best_solo_big.add_big(BigInt.from_string(c_str))

	var final_str := best_solo_big.to_plain_string()
	best_enc = EOSManager.encode_bigint_score(final_str) if (EOSManager and EOSManager.has_method("encode_bigint_score")) else best_enc
	return {
		"best_enc": best_enc,
		"max_combo": max_combo,
		"total_fed": total_fed,
		"total_play_s": total_play_s,
		"best_phase": best_phase,
		"active_saves": active_saves,
		"max_slots": max_slots,
	}


func _get_best_local_score() -> int:
	return int(_read_all_slot_stats().get("best_enc", 0))


func _format_score_safe(sc: int) -> String:
	if EOSManager and EOSManager.has_method("format_encoded_score"):
		return "$%s" % EOSManager.format_encoded_score(sc)
	return "$%s" % _compact_money(str(sc))


func _build_top50_leaderboard_widget() -> void :
	var px_font := load("res://launcher/PublicPixel-rv0pA.ttf") as FontFile
	if px_font:
		var fv := FontVariation.new()
		fv.base_font = px_font
		var sf := SystemFont.new()
		sf.font_names = PackedStringArray(["sans-serif", "Roboto", "Noto Sans", "Arial"])
		fv.fallbacks = [sf]
		_lb_font = fv

	_lb_panel = PanelContainer.new()
	_lb_panel.name = "Top50LeaderboardPanel"
	_lb_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_lb_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_lb_panel.offset_left = -428.0
	_lb_panel.offset_right = -48.0
	_lb_panel.offset_top = 22.0
	_lb_panel.offset_bottom = 304.0
	_lb_panel.mouse_filter = Control.MOUSE_FILTER_PASS

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.045, 0.052, 0.072, 0.86)
	sb.border_color = Color(0.98, 0.74, 0.12, 0.90)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_lb_panel.add_theme_stylebox_override("panel", sb)
	add_child(_lb_panel)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 6)
	_lb_panel.add_child(root_vb)

	# Header bar (compact, 1-tap collapse + refresh)
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	root_vb.add_child(hdr)

	_lb_title_lbl = Label.new()
	_lb_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lb_title_lbl.text = String(LB_TITLE_I18N.get(_get_lb_locale(), "TOP 50 GLOBAL"))
	if _lb_font:
		_lb_title_lbl.add_theme_font_override("font", _lb_font)
	_lb_title_lbl.add_theme_font_size_override("font_size", 13)
	_lb_title_lbl.add_theme_color_override("font_color", Color(0.98, 0.74, 0.12, 1.0))
	hdr.add_child(_lb_title_lbl)

	_lb_refresh_btn = Button.new()
	_lb_refresh_btn.text = "↻"
	_lb_refresh_btn.custom_minimum_size = Vector2(30, 26)
	_lb_refresh_btn.add_theme_font_size_override("font_size", 14)
	_lb_refresh_btn.pressed.connect( func(): _refresh_top50_leaderboard_async())
	hdr.add_child(_lb_refresh_btn)

	_lb_toggle_btn = Button.new()
	_lb_toggle_btn.text = "▲"
	_lb_toggle_btn.custom_minimum_size = Vector2(30, 26)
	_lb_toggle_btn.add_theme_font_size_override("font_size", 12)
	_lb_toggle_btn.pressed.connect(_toggle_lb_collapsed)
	hdr.add_child(_lb_toggle_btn)

	# Collapsible body (Scrollable Top 50 + Sticky Your Rank footer)
	_lb_body_vbox = VBoxContainer.new()
	_lb_body_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lb_body_vbox.add_theme_constant_override("separation", 6)
	root_vb.add_child(_lb_body_vbox)

	var sep1 := HSeparator.new()
	_lb_body_vbox.add_child(sep1)

	_lb_scroll = ScrollContainer.new()
	_lb_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lb_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lb_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lb_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_lb_scroll.custom_minimum_size = Vector2(330, 178)
	_lb_body_vbox.add_child(_lb_scroll)

	_lb_rows_box = VBoxContainer.new()
	_lb_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lb_rows_box.add_theme_constant_override("separation", 4)
	_lb_scroll.add_child(_lb_rows_box)

	var sep2 := HSeparator.new()
	_lb_body_vbox.add_child(sep2)

	# Sticky local player global rank row + quick rename button
	var footer_hb := HBoxContainer.new()
	footer_hb.add_theme_constant_override("separation", 6)
	_lb_body_vbox.add_child(footer_hb)

	_lb_my_rank_lbl = Label.new()
	_lb_my_rank_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lb_my_rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _lb_font:
		_lb_my_rank_lbl.add_theme_font_override("font", _lb_font)
	_lb_my_rank_lbl.add_theme_font_size_override("font_size", 12)
	_lb_my_rank_lbl.add_theme_color_override("font_color", Color(0.22, 0.96, 0.52, 1.0))
	footer_hb.add_child(_lb_my_rank_lbl)

	_lb_me_btn = Button.new()
	_lb_me_btn.text = "🎯"
	_lb_me_btn.custom_minimum_size = Vector2(30, 26)
	_lb_me_btn.add_theme_font_size_override("font_size", 13)
	_lb_me_btn.pressed.connect(_scroll_lb_to_me)
	footer_hb.add_child(_lb_me_btn)

	_lb_rename_btn = Button.new()
	_lb_rename_btn.text = "✎"
	_lb_rename_btn.custom_minimum_size = Vector2(30, 26)
	_lb_rename_btn.add_theme_font_size_override("font_size", 14)
	_lb_rename_btn.pressed.connect(_open_quick_rename_modal)
	footer_hb.add_child(_lb_rename_btn)

	if LocalizationManager and not LocalizationManager.locale_changed.is_connected(_on_lb_locale_changed):
		LocalizationManager.locale_changed.connect(_on_lb_locale_changed)
	_apply_lb_safe_area()
	_render_lb_status(String(LB_LOADING_I18N.get(_get_lb_locale(), "Loading Top 50...")))
	_update_my_rank_footer(0, _get_best_local_score())


func _apply_lb_safe_area() -> void :
	if _lb_panel == null:
		return
	var right_pad := 48.0
	var top_pad := 22.0
	if OS.has_feature("android"):
		var vp := get_viewport()
		var vp_sz := vp.get_visible_rect().size if vp else Vector2(1706, 960)
		var ins: Dictionary = PostProcessManager.get_real_safe_insets(vp_sz) if (PostProcessManager and PostProcessManager.has_method("get_real_safe_insets")) else {"right": 16.0, "top": 10.0}
		right_pad = maxf(48.0, float(ins.get("right", 6.0)) + 32.0)
		top_pad = maxf(22.0, float(ins.get("top", 6.0)) + 14.0)
	_lb_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_lb_panel.offset_right = -right_pad
	_lb_panel.offset_left = -right_pad - 380.0
	var final_top := top_pad + _lb_update_banner_offset
	_lb_panel.offset_top = final_top
	_lb_panel.offset_bottom = final_top + (44.0 if _lb_collapsed else 284.0)


func _toggle_lb_collapsed() -> void :
	_lb_collapsed = not _lb_collapsed
	if _lb_body_vbox:
		_lb_body_vbox.visible = not _lb_collapsed
	if _lb_toggle_btn:
		_lb_toggle_btn.text = "▼" if _lb_collapsed else "▲"
	_apply_lb_safe_area()


func _on_lb_locale_changed(_loc: String) -> void :
	if _lb_title_lbl:
		_lb_title_lbl.text = String(LB_TITLE_I18N.get(_get_lb_locale(), "TOP 50 GLOBAL"))
	if _stats_btn:
		_stats_btn.text = _get_stats_btn_label()
	if EOSManager and not EOSManager.cached_leaderboard.is_empty():
		_render_lb_data(EOSManager.cached_leaderboard)
	if coop_button and _coop_base_text != "":
		if _coop_active_lobbies > 0:
			coop_button.text = "%s (%d)" % [tr(_coop_base_text), _coop_active_lobbies]
		else:
			coop_button.text = _coop_base_text


func _update_lb_visibility() -> void :
	if _lb_panel == null:
		return
	var mb: Control = get_node_or_null("Background/MenuButtons")
	var on_root_main: bool = (MenuManager.current_menu == self) and (mb != null and mb.visible)
	if coop_menu and coop_menu.visible:
		on_root_main = false
	if mode_menu and mode_menu.visible:
		on_root_main = false
	if monthly_menu and monthly_menu.visible:
		on_root_main = false
	_lb_panel.visible = on_root_main
	if on_root_main:
		var want_offset := 0.0
		var upd := get_node_or_null("UpdateCheckerBanner")
		if upd == null:
			upd = get_node_or_null("UpdateChecker")
		if upd != null:
			var up_panel: Variant = upd.get("_panel")
			if up_panel != null and is_instance_valid(up_panel) and bool(up_panel.visible):
				var p_ctrl := up_panel as Control
				var banner_bottom := p_ctrl.get_rect().end.y if p_ctrl != null else 96.0
				want_offset = maxf(104.0, banner_bottom + 14.0)
		if not is_equal_approx(want_offset, _lb_update_banner_offset):
			_lb_update_banner_offset = want_offset
			_apply_lb_safe_area()


func _close_stats_modal() -> void :
	if _stats_modal != null and is_instance_valid(_stats_modal):
		_stats_modal.queue_free()
	_stats_modal = null
	_stats_drag_id = -1
	_stats_drag_scroll = null
	if InputManager and InputManager.using_gamepad and _stats_btn and is_instance_valid(_stats_btn):
		_stats_btn.grab_focus.call_deferred()


func _input(event: InputEvent) -> void :
	# Touch vertical drag scrolling + full Gamepad navigation (L1/R1 tabs, B/Circle back) inside Statistics modal
	if _stats_modal != null and is_instance_valid(_stats_modal) and _stats_modal.visible:
		if event is InputEventJoypadButton and event.pressed:
			var jb := event as InputEventJoypadButton
			if jb.button_index == JOY_BUTTON_B:
				MenuManager.play_ui_sound(click_sound)
				_close_stats_modal()
				get_viewport().set_input_as_handled()
				return
			elif jb.button_index == JOY_BUTTON_LEFT_SHOULDER or jb.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				var tabs_g := _stats_modal.find_child("StatsTabs", true, false) as TabContainer
				if tabs_g and tabs_g.get_tab_count() > 1:
					var step := -1 if jb.button_index == JOY_BUTTON_LEFT_SHOULDER else 1
					tabs_g.current_tab = (tabs_g.current_tab + step + tabs_g.get_tab_count()) % tabs_g.get_tab_count()
					MenuManager.play_ui_sound(click_sound)
				get_viewport().set_input_as_handled()
				return
		elif event.is_action_pressed("ui_cancel"):
			MenuManager.play_ui_sound(click_sound)
			_close_stats_modal()
			get_viewport().set_input_as_handled()
			return
		elif event is InputEventScreenTouch:
			var ev_s := event as InputEventScreenTouch
			if ev_s.pressed:
				var tabs_n := _stats_modal.find_child("StatsTabs", true, false) as TabContainer
				if tabs_n:
					var cur_sc := tabs_n.get_current_tab_control() as ScrollContainer
					if cur_sc and cur_sc.get_global_rect().has_point(ev_s.position):
						_stats_drag_id = ev_s.index
						_stats_drag_scroll = cur_sc
			elif ev_s.index == _stats_drag_id:
				_stats_drag_id = -1
				_stats_drag_scroll = null
		elif event is InputEventScreenDrag:
			var ev_sd := event as InputEventScreenDrag
			if ev_sd.index == _stats_drag_id and is_instance_valid(_stats_drag_scroll):
				_stats_drag_scroll.scroll_vertical = maxi(0, _stats_drag_scroll.scroll_vertical - int(round(ev_sd.relative.y)))
				get_viewport().set_input_as_handled()
		return
	if _lb_panel == null or not _lb_panel.visible or _lb_collapsed or _lb_scroll == null:
		return
	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			if _lb_drag_id == -1 and _lb_scroll.get_global_rect().has_point(ev.position):
				_lb_drag_id = ev.index
				_lb_drag_accum = 0.0
		elif ev.index == _lb_drag_id:
			_lb_drag_id = -1
			_lb_drag_accum = 0.0
	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		if ev.index == _lb_drag_id:
			_lb_drag_accum += absf(ev.relative.y)
			if _lb_drag_accum > 6.0:
				_lb_scroll.scroll_vertical = maxi(0, _lb_scroll.scroll_vertical - int(round(ev.relative.y)))
				get_viewport().set_input_as_handled()


func _refresh_top50_leaderboard_async() -> void :
	if EOSManager == null or not EOSManager.is_eos_plugin_installed() or not EOSManager.is_eos_configured():
		_render_lb_status(String(LB_EMPTY_I18N.get(_get_lb_locale(), "No ranked scores yet")))
		_update_my_rank_footer(0, _get_best_local_score())
		return
	_render_lb_status(String(LB_LOADING_I18N.get(_get_lb_locale(), "Loading Top 50...")))
	var nick: String = _get_my_display_name()
	var ok_login: bool = await EOSManager.ensure_eos_ready_async(nick)
	if not is_instance_valid(self):
		return
	var local_best: int = _get_best_local_score()
	if not ok_login:
		_render_lb_status(String(LB_EMPTY_I18N.get(_get_lb_locale(), "No ranked scores yet")))
		_update_my_rank_footer(0, local_best)
		return
	if EOSManager.has_method("sync_nickname_to_directory") and nick != "" and nick != "Worker":
		EOSManager.sync_nickname_to_directory(EOSManager.local_puid, nick)
	if local_best > 0:
		await EOSManager.submit_leaderboard_score_async(local_best)
	var data: Dictionary = await EOSManager.fetch_top50_leaderboard_async()
	if not is_instance_valid(self):
		return
	_render_lb_data(data)
	_update_coop_lobby_badge_async()


func _update_coop_lobby_badge_async() -> void :
	if coop_button == null or EOSManager == null or not EOSManager.eos_logged_in:
		return
	if _coop_base_text == "":
		_coop_base_text = coop_button.text
	var lobbies: Array = await HLobbies.search_by_bucket_id_async("PITT_NATIVE_V1")
	if not is_instance_valid(self) or coop_button == null:
		return
	_coop_active_lobbies = lobbies.size()
	if _coop_active_lobbies > 0:
		coop_button.text = "%s (%d)" % [tr(_coop_base_text), _coop_active_lobbies]
	else:
		coop_button.text = _coop_base_text


func _open_quick_rename_modal() -> void :
	if _lb_rename_modal != null and is_instance_valid(_lb_rename_modal):
		_lb_rename_modal.queue_free()
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.0, 0.0, 0.0, 0.72)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_lb_rename_modal = overlay
	add_child(overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.095, 0.98)
	sb.border_color = Color(0.98, 0.74, 0.12, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	card.add_theme_stylebox_override("panel", sb)
	cc.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var loc := _get_lb_locale()
	var title := Label.new()
	title.text = String(LB_NICK_TITLE_I18N.get(loc, "Your Nickname"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _lb_font:
		title.add_theme_font_override("font", _lb_font)
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(0.98, 0.74, 0.12, 1.0))
	vb.add_child(title)

	var le := LineEdit.new()
	le.text = _get_my_display_name()
	le.max_length = 20
	le.alignment = HORIZONTAL_ALIGNMENT_CENTER
	le.custom_minimum_size = Vector2(0, 52)
	if _lb_font:
		le.add_theme_font_override("font", _lb_font)
	le.add_theme_font_size_override("font_size", 18)
	vb.add_child(le)

	var err_lbl := Label.new()
	err_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	err_lbl.add_theme_font_size_override("font_size", 13)
	err_lbl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.30, 1.0))
	err_lbl.visible = false
	vb.add_child(err_lbl)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 16)
	vb.add_child(btns)

	var b_cancel := Button.new()
	b_cancel.text = String(LB_CANCEL_I18N.get(loc, "Cancel"))
	b_cancel.custom_minimum_size = Vector2(150, 48)
	if _lb_font:
		b_cancel.add_theme_font_override("font", _lb_font)
	b_cancel.add_theme_font_size_override("font_size", 15)
	b_cancel.pressed.connect( func(): overlay.queue_free())
	btns.add_child(b_cancel)

	var b_ok := Button.new()
	b_ok.text = "OK"
	b_ok.custom_minimum_size = Vector2(150, 48)
	if _lb_font:
		b_ok.add_theme_font_override("font", _lb_font)
	b_ok.add_theme_font_size_override("font_size", 15)
	b_ok.add_theme_color_override("font_color", Color(0.22, 0.96, 0.52, 1.0))
	var apply_fn := func():
		var ts_script := load("res://scripts/net/text_sanitizer.gd")
		var res: Dictionary = ts_script.call("validate", le.text, false) if ts_script else {"ok": true, "clean": le.text.strip_edges()}
		if not bool(res.get("ok", false)) or String(res.get("clean", "")) == "":
			err_lbl.text = String(LB_NICK_ERR_I18N.get(loc, "Invalid nickname (3-20 chars)"))
			err_lbl.visible = true
			return
		var clean_n: String = String(res["clean"])
		var cfg := ConfigFile.new()
		cfg.load("user://lan_profile.cfg")
		cfg.set_value("lan", "nickname", clean_n)
		cfg.save("user://lan_profile.cfg")
		if Net and Net.transport and Net.transport.has_method("set_local_name"):
			Net.transport.call("set_local_name", clean_n)
		if coop_menu != null:
			var inp: Variant = coop_menu.get("_lan_nick_input")
			if inp is LineEdit:
				(inp as LineEdit).text = clean_n
		if EOSManager and EOSManager.eos_logged_in and EOSManager.has_method("sync_nickname_to_directory"):
			EOSManager.sync_nickname_to_directory(EOSManager.local_puid, clean_n)
		overlay.queue_free()
		if EOSManager and not EOSManager.cached_leaderboard.is_empty():
			_render_lb_data(EOSManager.cached_leaderboard)
		else:
			_update_my_rank_footer(0, _get_best_local_score())
	b_ok.pressed.connect(apply_fn)
	le.text_submitted.connect( func(_t: String): apply_fn.call())
	btns.add_child(b_ok)
	le.grab_focus()


func _render_lb_status(msg: String) -> void :
	if _lb_rows_box == null:
		return
	for c in _lb_rows_box.get_children():
		c.queue_free()
	var l := Label.new()
	l.text = msg
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _lb_font:
		l.add_theme_font_override("font", _lb_font)
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color(0.75, 0.80, 0.88, 0.85))
	_lb_rows_box.add_child(l)


func _scroll_lb_to_me() -> void :
	if _lb_scroll == null or _lb_my_row == null or not is_instance_valid(_lb_my_row):
		return
	if _lb_collapsed:
		_toggle_lb_collapsed()
	_lb_scroll.ensure_control_visible.call_deferred(_lb_my_row)


func _render_lb_data(data: Dictionary) -> void :
	if _lb_rows_box == null:
		return
	_lb_my_row = null
	for c in _lb_rows_box.get_children():
		c.queue_free()
	var recs: Array = data.get("records", [])
	var my_rank: int = int(data.get("my_rank", 0))
	var my_score: int = maxi(int(data.get("my_score", 0)), _get_best_local_score())
	if recs.is_empty():
		_render_lb_status(String(LB_EMPTY_I18N.get(_get_lb_locale(), "No ranked scores yet")))
		_update_my_rank_footer(my_rank, my_score)
		return
	for r in recs:
		var rnk: int = int(r.get("rank", 0))
		var puid: String = String(r.get("puid", ""))
		var is_me: bool = bool(r.get("is_me", false))
		var is_dev: bool = DEV_PUIDS.has(puid)
		var nm: String = String(r.get("name", ""))
		if is_me:
			nm = _get_my_display_name()
		elif DEV_DEFAULT_NAMES.has(puid) and (nm == "" or nm == "Worker"):
			nm = String(DEV_DEFAULT_NAMES[puid])
		elif nm == "" or nm == "Worker":
			var tag4: String = puid.right(4).to_upper() if puid.length() >= 4 else str(rnk)
			nm = "Worker#%s" % tag4
		if nm.length() > (9 if is_dev else 12):
			nm = nm.substr(0, 8 if is_dev else 11) + "."
		var sc: int = int(r.get("score", 0))
		var row_wrap: Control = null
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 5)
		if rnk <= 3 or is_me:
			var pc := PanelContainer.new()
			pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var psb := StyleBoxFlat.new()
			if is_me:
				psb.bg_color = Color(0.06, 0.20, 0.12, 0.65)
			elif rnk == 1:
				psb.bg_color = Color(0.24, 0.18, 0.02, 0.65)
			elif rnk == 2:
				psb.bg_color = Color(0.16, 0.18, 0.22, 0.55)
			else:
				psb.bg_color = Color(0.20, 0.12, 0.05, 0.55)
			psb.set_corner_radius_all(4)
			psb.content_margin_left = 4
			psb.content_margin_right = 4
			psb.content_margin_top = 2
			psb.content_margin_bottom = 2
			pc.add_theme_stylebox_override("panel", psb)
			pc.add_child(row)
			row_wrap = pc
		else:
			row_wrap = row
		if is_me:
			_lb_my_row = row_wrap
		var col := Color(0.90, 0.93, 0.98, 0.95)
		if is_me:
			col = Color(0.22, 0.96, 0.52, 1.0)
		elif rnk == 1:
			col = Color(1.0, 0.84, 0.18, 1.0)
		elif rnk == 2:
			col = Color(0.86, 0.90, 0.96, 1.0)
		elif rnk == 3:
			col = Color(0.92, 0.58, 0.28, 1.0)

		var l_rk := Label.new()
		l_rk.text = "🥇" if rnk == 1 else ("🥈" if rnk == 2 else ("🥉" if rnk == 3 else ("#%d" % rnk)))
		l_rk.custom_minimum_size = Vector2(38, 0)
		if _lb_font and rnk > 3:
			l_rk.add_theme_font_override("font", _lb_font)
		l_rk.add_theme_font_size_override("font_size", 13 if rnk <= 3 else 11)
		l_rk.add_theme_color_override("font_color", col)
		row.add_child(l_rk)

		if is_dev:
			var dev_pill := PanelContainer.new()
			var dsb := StyleBoxFlat.new()
			dsb.bg_color = Color(0.22, 0.16, 0.02, 0.95)
			dsb.border_color = Color(1.0, 0.80, 0.14, 1.0)
			dsb.set_border_width_all(1)
			dsb.set_corner_radius_all(3)
			dsb.content_margin_left = 4
			dsb.content_margin_right = 4
			dsb.content_margin_top = 1
			dsb.content_margin_bottom = 1
			dev_pill.add_theme_stylebox_override("panel", dsb)
			var dl := Label.new()
			dl.text = "DEV"
			if _lb_font:
				dl.add_theme_font_override("font", _lb_font)
			dl.add_theme_font_size_override("font_size", 9)
			dl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.18, 1.0))
			dev_pill.add_child(dl)
			row.add_child(dev_pill)

		var l_nm := Label.new()
		l_nm.text = nm
		l_nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if _lb_font:
			l_nm.add_theme_font_override("font", _lb_font)
		l_nm.add_theme_font_size_override("font_size", 11)
		l_nm.add_theme_color_override("font_color", col)
		row.add_child(l_nm)

		var l_sc := Label.new()
		l_sc.text = _format_score_safe(sc)
		l_sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if _lb_font:
			l_sc.add_theme_font_override("font", _lb_font)
		l_sc.add_theme_font_size_override("font_size", 11)
		l_sc.add_theme_color_override("font_color", col)
		row.add_child(l_sc)
		_lb_rows_box.add_child(row_wrap)

	_update_my_rank_footer(my_rank, my_score)


func _update_my_rank_footer(my_rank: int, my_score: int) -> void :
	if _lb_my_rank_lbl == null:
		return
	var my_name: String = _get_my_display_name()
	var am_dev: bool = EOSManager != null and DEV_PUIDS.has(EOSManager.local_puid)
	if my_name.length() > 11:
		my_name = my_name.substr(0, 10) + "."
	var prefix: String = "[DEV] " if am_dev else ""
	var score_txt: String = _format_score_safe(my_score)
	if my_rank > 0:
		_lb_my_rank_lbl.text = "%s%s: #%d  •  %s" % [prefix, my_name, my_rank, score_txt]
	elif my_score > 0:
		_lb_my_rank_lbl.text = "%s%s: #50+  •  %s" % [prefix, my_name, score_txt]
	else:
		_lb_my_rank_lbl.text = "%s%s: —  •  $0" % [prefix, my_name]


# ==============================================================================
# v1.5.0: MAIN MENU "STATISTIQUES" BUTTON & 2-TAB MODAL (STATS + ACHIEVEMENTS)
# ==============================================================================
const STATS_BTN_I18N := {
	"en": "Statistics", "fr": "Statistiques", "es": "Estadísticas", "de": "Statistiken",
	"pt-br": "Estatísticas", "pl": "Statystyki", "ru": "Статистика", "cn": "统计与成就", "jp": "統計・実績", "ko": "통계 및 업적",
}
const STATS_TAB_I18N := {
	"en": "Statistics", "fr": "Statistiques", "es": "Estadísticas", "de": "Statistiken",
	"pt-br": "Estatísticas", "pl": "Statystyki", "ru": "Статистика", "cn": "统计", "jp": "統計", "ko": "통계",
}
const ACH_TAB_I18N := {
	"en": "Achievements", "fr": "Succès", "es": "Logros", "de": "Erfolge",
	"pt-br": "Conquistas", "pl": "Osiągnięcia", "ru": "Достижения", "cn": "成就", "jp": "実績", "ko": "업적",
}


func _get_stats_btn_label() -> String:
	return String(STATS_BTN_I18N.get(_get_lb_locale(), "Statistics"))


func _setup_stats_menu_button() -> void :
	var mb: Node = get_node_or_null("Background/MenuButtons")
	if mb == null or _stats_btn != null:
		return
	var ref_btn: Button = get_node_or_null("Background/MenuButtons/Options") as Button
	if ref_btn == null:
		ref_btn = coop_button
	_stats_btn = Button.new()
	_stats_btn.name = "Statistics"
	_stats_btn.text = _get_stats_btn_label()
	if ref_btn:
		_stats_btn.theme = ref_btn.theme
		_stats_btn.flat = ref_btn.flat
		_stats_btn.alignment = ref_btn.alignment
		_stats_btn.custom_minimum_size = ref_btn.custom_minimum_size
		_stats_btn.size_flags_horizontal = ref_btn.size_flags_horizontal
		_stats_btn.size_flags_vertical = ref_btn.size_flags_vertical
		var fnt := ref_btn.get_theme_font("font")
		if fnt:
			_stats_btn.add_theme_font_override("font", fnt)
		var fsz := ref_btn.get_theme_font_size("font_size")
		if fsz <= 0:
			fsz = 48
		_stats_btn.add_theme_font_size_override("font_size", fsz)
		for st_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			if ref_btn.has_theme_stylebox_override(st_name):
				_stats_btn.add_theme_stylebox_override(st_name, ref_btn.get_theme_stylebox(st_name))
		for col_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			if ref_btn.has_theme_color_override(col_name):
				_stats_btn.add_theme_color_override(col_name, ref_btn.get_theme_color(col_name))
	_stats_btn.pressed.connect(_open_stats_modal)
	_stats_btn.mouse_entered.connect(func(): MenuManager.play_ui_sound(hover_sound))
	mb.add_child(_stats_btn)
	var opt_node := mb.get_node_or_null("Options")
	if opt_node:
		mb.move_child(_stats_btn, opt_node.get_index())
	if mb is VBoxContainer:
		var vb := mb as VBoxContainer
		vb.add_theme_constant_override("separation", 4)
		vb.offset_top = -100.0


func _open_stats_modal() -> void :
	MenuManager.play_ui_sound(click_sound)
	if _stats_modal != null and is_instance_valid(_stats_modal):
		_stats_modal.queue_free()
	var loc := _get_lb_locale()
	var overlay := ColorRect.new()
	overlay.name = "StatsModalOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.0, 0.0, 0.0, 0.78)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_stats_modal = overlay
	add_child(overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(780, 560)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.055, 0.065, 0.09, 0.98)
	sb.border_color = Color(0.98, 0.74, 0.12, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	card.add_theme_stylebox_override("panel", sb)
	cc.add_child(card)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 12)
	card.add_child(root_vb)

	# Header + Close button
	var hdr := HBoxContainer.new()
	root_vb.add_child(hdr)
	var title := Label.new()
	title.text = "📊  %s" % _get_stats_btn_label().to_upper()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _lb_font:
		title.add_theme_font_override("font", _lb_font)
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.98, 0.74, 0.12, 1.0))
	hdr.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(44, 38)
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.pressed.connect(func():
		MenuManager.play_ui_sound(click_sound)
		_close_stats_modal())
	hdr.add_child(close_btn)

	# 2-Tab Bar: Statistics | Achievements
	var tabs := TabContainer.new()
	tabs.name = "StatsTabs"
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if _lb_font:
		tabs.add_theme_font_override("font", _lb_font)
	tabs.add_theme_font_size_override("font_size", 15)
	root_vb.add_child(tabs)

	# --- TAB 1: STATISTICS ---
	var stats_scroll := ScrollContainer.new()
	stats_scroll.name = "StatsTab"
	stats_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(stats_scroll)
	tabs.set_tab_title(0, "📊 %s" % String(STATS_TAB_I18N.get(loc, "Statistics")))

	var stats_vb := VBoxContainer.new()
	stats_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_vb.add_theme_constant_override("separation", 10)
	stats_scroll.add_child(stats_vb)

	var all_st: Dictionary = _read_all_slot_stats()
	var best_score_enc: int = int(all_st["best_enc"])
	var best_money_txt: String = _format_score_safe(best_score_enc)
	var my_rank: int = int(EOSManager.cached_leaderboard.get("my_rank", 0)) if (EOSManager and not EOSManager.cached_leaderboard.is_empty()) else 0
	var rank_txt := ("#%d" % my_rank) if my_rank > 0 else ("#50+" if best_score_enc > 0 else "—")
	var ach_u: int = Steamworks.get_unlocked_count() if (Steamworks and Steamworks.has_method("get_unlocked_count")) else 0
	var ach_t: int = Steamworks.get_total_count() if (Steamworks and Steamworks.has_method("get_total_count")) else 23
	var total_fed: int = int(all_st["total_fed"])
	var max_combo: int = int(all_st["max_combo"])
	var total_play_s: float = float(all_st["total_play_s"])
	var best_phase: int = int(all_st["best_phase"])
	var active_saves: int = int(all_st["active_saves"])
	var max_slots: int = int(all_st["max_slots"])
	var play_h := int(total_play_s) / 3600
	var play_m := (int(total_play_s) % 3600) / 60
	var play_txt := ("%dh %02dm" % [play_h, play_m]) if play_h > 0 else ("%d min" % play_m)

	var is_fr := loc.begins_with("fr")
	var is_es := loc.begins_with("es")
	var stat_rows := [
		["💰 " + ("Meilleur Gain Total" if is_fr else ("Mejor Ganancia Total" if is_es else "Best Total Earned")), best_money_txt],
		["🌍 " + ("Rang Top 50 Global" if is_fr else ("Rango Top 50 Global" if is_es else "Global Top 50 Rank")), rank_txt],
		["🏆 " + ("Succès Débloqués" if is_fr else ("Logros Desbloqueados" if is_es else "Achievements Unlocked")), "%d / %d (%d%%)" % [ach_u, ach_t, int(round(float(ach_u) * 100.0 / float(maxi(1, ach_t))))]],
		["🔥 " + ("Meilleur Combo" if is_fr else ("Mejor Combo" if is_es else "Best Combo")), "x%d" % max_combo],
		["📦 " + ("Objets Avalés (total)" if is_fr else ("Objetos Consumidos" if is_es else "Total Products Fed")), str(total_fed)],
		["⏱️ " + ("Temps de Jeu Total" if is_fr else ("Tiempo de Juego Total" if is_es else "Total Play Time")), play_txt],
		["🏭 " + ("Phase Max Atteinte" if is_fr else ("Fase Máxima" if is_es else "Highest Phase")), ("Phase %d" % best_phase) if best_phase > 0 else "—"],
		["💾 " + ("Sauvegardes Actives" if is_fr else ("Partidas Guardadas" if is_es else "Active Save Slots")), "%d / %d" % [active_saves, max_slots]],
	]
	for sr in stat_rows:
		var rp := PanelContainer.new()
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(0.09, 0.105, 0.14, 0.9)
		rsb.set_corner_radius_all(6)
		rsb.content_margin_left = 14
		rsb.content_margin_right = 14
		rsb.content_margin_top = 10
		rsb.content_margin_bottom = 10
		rp.add_theme_stylebox_override("panel", rsb)
		var rhb := HBoxContainer.new()
		rp.add_child(rhb)
		var lk := Label.new()
		lk.text = String(sr[0])
		lk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if _lb_font:
			lk.add_theme_font_override("font", _lb_font)
		lk.add_theme_font_size_override("font_size", 14)
		lk.add_theme_color_override("font_color", Color(0.86, 0.90, 0.96, 1.0))
		rhb.add_child(lk)
		var lv := Label.new()
		lv.text = String(sr[1])
		lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if _lb_font:
			lv.add_theme_font_override("font", _lb_font)
		lv.add_theme_font_size_override("font_size", 15)
		lv.add_theme_color_override("font_color", Color(0.98, 0.78, 0.18, 1.0))
		rhb.add_child(lv)
		stats_vb.add_child(rp)

	# --- TAB 2: ACHIEVEMENTS ---
	var ach_scroll := ScrollContainer.new()
	ach_scroll.name = "AchTab"
	ach_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(ach_scroll)
	tabs.set_tab_title(1, "🏆 %s (%d/%d)" % [String(ACH_TAB_I18N.get(loc, "Achievements")), ach_u, ach_t])

	var ach_vb := VBoxContainer.new()
	ach_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ach_vb.add_theme_constant_override("separation", 8)
	ach_scroll.add_child(ach_vb)

	var all_ach: Array[Dictionary] = Steamworks.get_all_achievements() if (Steamworks and Steamworks.has_method("get_all_achievements")) else []
	for a in all_ach:
		var unlocked: bool = bool(a.get("unlocked", false))
		var ap := PanelContainer.new()
		var asb := StyleBoxFlat.new()
		asb.bg_color = Color(0.11, 0.14, 0.10, 0.94) if unlocked else Color(0.08, 0.085, 0.11, 0.78)
		asb.border_color = Color(0.98, 0.76, 0.14, 0.95) if unlocked else Color(0.24, 0.26, 0.32, 0.7)
		asb.set_border_width_all(2 if unlocked else 1)
		asb.set_corner_radius_all(6)
		asb.content_margin_left = 12
		asb.content_margin_right = 12
		asb.content_margin_top = 8
		asb.content_margin_bottom = 8
		ap.add_theme_stylebox_override("panel", asb)
		var ahb := HBoxContainer.new()
		ahb.add_theme_constant_override("separation", 12)
		ap.add_child(ahb)

		var ic := Label.new()
		ic.text = String(a.get("icon", "🏆")) if unlocked else "🔒"
		ic.add_theme_font_size_override("font_size", 24)
		ic.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ahb.add_child(ic)

		var tvb := VBoxContainer.new()
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvb.add_theme_constant_override("separation", 2)
		ahb.add_child(tvb)

		var tl := Label.new()
		tl.text = String(a.get("title", ""))
		if _lb_font:
			tl.add_theme_font_override("font", _lb_font)
		tl.add_theme_font_size_override("font_size", 14)
		tl.add_theme_color_override("font_color", Color(0.98, 0.80, 0.20, 1.0) if unlocked else Color(0.60, 0.64, 0.70, 0.9))
		tvb.add_child(tl)

		var dl := Label.new()
		dl.text = String(a.get("desc", ""))
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", Color(0.84, 0.88, 0.94, 0.95) if unlocked else Color(0.50, 0.54, 0.60, 0.85))
		tvb.add_child(dl)

		var st_l := Label.new()
		st_l.text = "✓" if unlocked else ""
		st_l.add_theme_font_size_override("font_size", 20)
		st_l.add_theme_color_override("font_color", Color(0.22, 0.96, 0.52, 1.0))
		st_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ahb.add_child(st_l)
		ach_vb.add_child(ap)

	# Footer Close button
	var ok_btn := Button.new()
	ok_btn.text = String(LB_CANCEL_I18N.get(loc, "Close"))
	ok_btn.custom_minimum_size = Vector2(180, 44)
	ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if _lb_font:
		ok_btn.add_theme_font_override("font", _lb_font)
	ok_btn.add_theme_font_size_override("font_size", 15)
	ok_btn.pressed.connect(func():
		MenuManager.play_ui_sound(click_sound)
		_close_stats_modal())
	root_vb.add_child(ok_btn)
