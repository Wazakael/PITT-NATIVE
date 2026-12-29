extends CanvasLayer

@export var hover_sound: AudioStream
@export var click_sound: AudioStream

var ui_audio_player: = AudioStreamPlayer.new()



const DEBUG_SEQUENCE: = [
	"ui_up", "ui_up", "ui_down", "ui_down", 
	"ui_left", "ui_right", "ui_left", "ui_right"
]
var _debug_input_buffer: Array[String] = []


const MAX_MODIFIER_ITEMS: = 12
const PLAYERS_TITLE_I18N := {
	"en": "Players", "fr": "Joueurs", "es": "Jugadores", "de": "Spieler",
	"pt-br": "Jogadores", "pl": "Gracze", "ru": "Игроки", "cn": "玩家", "jp": "プレイヤー", "ko": "플레이어",
}
var _players_btn: Button = null
var _players_subpage: VBoxContainer = null
var _players_back_btn: Button = null
var _players_open: bool = false
var _orig_pause_title_text: String = ""


func _tr_players_title() -> String:
	var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
	return String(PLAYERS_TITLE_I18N.get(loc, "Players"))


func _ready():
	add_child(ui_audio_player)
	ui_audio_player.bus = "UI"
	ui_audio_player.volume_db = -8
	add_to_group("PauseMenu")
	hide()
	_setup_players_submenu()
	_setup_focus_neighbors()
	MenuManager.register_scaled_menu($Background)
	MenuManager.register_scaled_menu($Unstuck)
	visibility_changed.connect(_refresh_for_run)


func _setup_players_submenu() -> void :
	var menu_btns := get_node_or_null("Background/MenuContainer/MenuButtons") as VBoxContainer
	var options_btn := get_node_or_null("Background/MenuContainer/MenuButtons/Options") as Button
	var main_theme := load("res://assets/main_menu.tres") as Theme
	var pf := load("res://assets/PublicPixel-rv0pA.ttf") as FontFile
	if menu_btns and options_btn:
		_players_btn = Button.new()
		_players_btn.name = "Players"
		_players_btn.text = _tr_players_title()
		if pf:
			_players_btn.add_theme_font_override("font", pf)
		_players_btn.add_theme_font_size_override("font_size", 104)
		_players_btn.visible = false
		_players_btn.pressed.connect(_on_players_pressed)
		_players_btn.mouse_entered.connect(_on_mouse_entered)
		menu_btns.add_child(_players_btn)
		menu_btns.move_child(_players_btn, options_btn.get_index() + 1)

	# Intègre PlayerPanel comme un VRAI sous-menu natif (même fond, même titre, même style que Options !)
	# Ancrages proportionnels (0.06..0.94 / 0.23..0.94) adaptés à TOUS les téléphones et tablettes (16:9, 20:9, 4:3)
	var menu_container := get_node_or_null("Background/MenuContainer") as Control
	var player_panel := get_node_or_null("Background/MenuContainer/PlayerPanel") as Control
	if menu_container and player_panel:
		_players_subpage = VBoxContainer.new()
		_players_subpage.name = "PlayersSubpage"
		_players_subpage.anchor_left = 0.06
		_players_subpage.anchor_right = 0.94
		_players_subpage.anchor_top = 0.23
		_players_subpage.anchor_bottom = 0.94
		_players_subpage.offset_left = 0.0
		_players_subpage.offset_right = 0.0
		_players_subpage.offset_top = 0.0
		_players_subpage.offset_bottom = 0.0
		_players_subpage.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_players_subpage.grow_vertical = Control.GROW_DIRECTION_BOTH
		_players_subpage.add_theme_constant_override("separation", 18)
		_players_subpage.visible = false
		menu_container.add_child(_players_subpage)

		var card := PanelContainer.new()
		card.name = "PlayersCard"
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(0.055, 0.06, 0.08, 0.90)
		card_sb.border_color = Color(0.9686, 0.7294, 0.0784, 0.88)
		card_sb.set_border_width_all(2)
		card_sb.set_corner_radius_all(6)
		card_sb.set_content_margin_all(18)
		card.add_theme_stylebox_override("panel", card_sb)
		_players_subpage.add_child(card)

		player_panel.reparent(card)
		player_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		player_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

		_players_back_btn = Button.new()
		_players_back_btn.name = "PlayersBackBtn"
		_players_back_btn.text = tr("MENU_BACK")
		_players_back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if main_theme:
			_players_back_btn.theme = main_theme
		if pf:
			_players_back_btn.add_theme_font_override("font", pf)
		_players_back_btn.add_theme_font_size_override("font_size", 64)
		_players_back_btn.pressed.connect(_close_players_subpage)
		_players_back_btn.mouse_entered.connect(_on_mouse_entered)
		_players_subpage.add_child(_players_back_btn)


func _get_pause_title_label() -> Label:
	var mc := get_node_or_null("Background/MenuContainer")
	if mc == null:
		return null
	for ch in mc.get_children():
		if ch is Label and ch.visible:
			return ch as Label
	return null


func _on_players_pressed() -> void :
	_play_ui_sound(click_sound)
	_players_open = true
	var menu_btns := get_node_or_null("Background/MenuContainer/MenuButtons") as Control
	if menu_btns:
		menu_btns.visible = false
	var t_lbl := _get_pause_title_label()
	if t_lbl:
		if _orig_pause_title_text == "":
			_orig_pause_title_text = t_lbl.text
		t_lbl.text = _tr_players_title()
	var run_strip := get_node_or_null("Background/MenuContainer/RunStrip") as Control
	if run_strip:
		run_strip.visible = false
	if has_node("Unstuck"):
		$Unstuck.visible = false
	if has_node("ClearItems"):
		$ClearItems.visible = false
	if _players_subpage:
		_players_subpage.visible = true
		var pp := _players_subpage.get_node_or_null("PlayersCard/PlayerPanel")
		if pp == null:
			pp = _players_subpage.get_node_or_null("PlayerPanel")
		if pp:
			pp.visible = true
			if pp.has_method("_refresh"):
				pp.call("_refresh")
	if _players_back_btn:
		_players_back_btn.text = tr("MENU_BACK")
		if InputManager.using_gamepad:
			_players_back_btn.grab_focus.call_deferred()


func _close_players_subpage() -> void :
	_play_ui_sound(click_sound)
	_players_open = false
	if _players_subpage:
		_players_subpage.visible = false
	var menu_btns := get_node_or_null("Background/MenuContainer/MenuButtons") as Control
	if menu_btns:
		menu_btns.visible = true
	var t_lbl := _get_pause_title_label()
	if t_lbl and _orig_pause_title_text != "":
		t_lbl.text = _orig_pause_title_text
	var run_strip := get_node_or_null("Background/MenuContainer/RunStrip") as Control
	if run_strip:
		run_strip.visible = true
	if has_node("Unstuck"):
		$Unstuck.visible = true
	if has_node("ClearItems"):
		$ClearItems.visible = true
	if InputManager.using_gamepad and _players_btn and _players_btn.visible:
		_players_btn.grab_focus.call_deferred()


func _process(_delta: float) -> void :
	$Background / MenuContainer / MenuButtons / HBoxContainer / Load.disabled = not SaveManager.save_exists() or Net.is_active()


func _on_resume_pressed():
	_play_ui_sound(click_sound)
	MenuManager.close_current_menu()


func _on_options_pressed():
	_play_ui_sound(click_sound)
	MenuManager.open_options_menu()


func _on_main_menu_pressed():
	_play_ui_sound(click_sound)
	_confirm_exit(
		"MENU_CONFIRM_MAIN_MENU_TITLE", 
		"PAUSE_MAIN_MENU", 
		func(): _return_to_main_menu(), 
		$"Background/MenuContainer/MenuButtons/Main Menu"

	)


func _on_quit_pressed():
	_play_ui_sound(click_sound)
	_confirm_exit(
		"MENU_CONFIRM_QUIT_TITLE", 
		"MENU_QUIT", 
		func(): _safe_quit(), 
		$Background / MenuContainer / MenuButtons / Quit

	)




func _confirm_exit(title_key: String, confirm_key: String, on_exit: Callable, focus_node: Control) -> void :


	if RunRules.is_monthly() and GameState.is_game_started:
		var exit_fn: = on_exit
		on_exit = func(): _save_then_exit(exit_fn)

	var dialog: = ConfirmDialog.new()
	dialog.setup(
		title_key, 
		"MENU_CONFIRM_QUIT_BODY", 
		on_exit, 
		confirm_key, 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		focus_node

	)

	if GameState.is_game_started and not Net.is_guest():
		dialog.setup_alt("MENU_SAVE_FIRST", func(): _save_then_exit(on_exit))

	add_child(dialog)


func _save_then_exit(on_exit: Callable) -> void :
	if SaveManager.save_before_exit():
		on_exit.call()
		return



	var hud = get_tree().get_first_node_in_group("HUD")

	if hud:
		hud.show_restrict_message(tr("MENU_SAVE_FAILED"))


func _return_to_main_menu():

	GameState.reset_all()
	UnlockManager.reset()


	GameProgression.reset_run_state()
	GameProgression.current_phase = GameProgression.Phase.PHASE_0
	GameProgression.elevator_exited = false
	GameProgression.can_pause = false


	ComboSystem.reset_runtime()


	WorkbenchSpawning.reset()


	SaveManager.should_load_on_ready = false
	SaveManager.is_press_spawned = false
	SaveManager.autosave_timer = 0.0
	SaveManager.pending_camera_data = {}
	SaveManager.pending_sandbox_grant = false


	for pool_id in ObjectPoolManager._pools:
		var pool = ObjectPoolManager._pools[pool_id]
		var active_copy = pool.active.duplicate()

		for obj in active_copy:
			if is_instance_valid(obj):
				ObjectPoolManager.recycle(obj)


	MusicManager.stop_music()
	MusicManager.no_filter = true


	MenuManager.game_paused = false
	MenuManager.current_menu = null
	MenuManager.upgrade_ui_displayed = false
	MenuManager.menu_stack.clear()


	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _play_ui_sound(stream: AudioStream, pitch_variation: float = 0.05):
	MenuManager.play_ui_sound(stream, pitch_variation)


func _on_mouse_entered() -> void :
	_play_ui_sound(hover_sound)


func _unhandled_input(event: InputEvent) -> void :
	if MenuManager.game_paused and MenuManager.current_menu == self and (event.is_action_pressed("esc") or event.is_action_pressed("ui_cancel")):
		_on_resume_pressed()
		get_viewport().set_input_as_handled()
		return


	if UnlockManager.DEBUG_UNLOCK_ALL or not UnlockManager.DEBUG:
		return




	if not OS.is_debug_build() or Net.is_guest():
		return

	if not (MenuManager.game_paused and MenuManager.current_menu == self):
		return

	if event.is_action_pressed("ui_page_up"):
		GameProgression.next_phase()

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		_debug_solve_keycode()

	for action in DEBUG_SEQUENCE:
		if event.is_action_pressed(action):
			_debug_input_buffer.append(action)
			if _debug_input_buffer.size() > DEBUG_SEQUENCE.size():
				_debug_input_buffer.pop_front()

			if _debug_input_buffer == DEBUG_SEQUENCE:
				_debug_input_buffer.clear()
				UnlockManager.debug_apply_all(true)
				_show_debug_toast()

			get_viewport().set_input_as_handled()
			return


func _debug_solve_keycode() -> void :

	GameState.keypad_revealed = true
	GameState.elevator_hacked = true


	get_tree().call_group("security_elevator", "on_hack_success")

	get_tree().call_group("security_keypad", "reveal")

	_show_debug_toast(">> DEBUG: KEYCODE SOLVED <<")


	_on_resume_pressed()


func _show_debug_toast(msg: String = ">> DEBUG: ALL UNLOCKED <<"):

	var toast: = Label.new()
	toast.text = msg
	toast.add_theme_color_override("font_color", Color("#00ff00"))
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	$Background / MenuContainer.add_child(toast)
	var tween = create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(toast, "modulate:a", 0.0, 0.5)
	tween.tween_callback(toast.queue_free)


func _on_save_pressed():
	_play_ui_sound(click_sound)
	if not SaveManager.manual_save():
		var hud = get_tree().get_first_node_in_group("HUD")

		if hud:
			hud.show_restrict_message(tr("UI_PLEASE_WAIT"))


func _on_load_pressed():
	_play_ui_sound(click_sound)

	if not SaveManager.save_exists():
		return

	if not SaveManager.begin_load_reload():

		var hud = get_tree().get_first_node_in_group("HUD")

		if hud:
			hud.show_restrict_message(tr("UI_PLEASE_WAIT"))


func _on_delete_save_pressed():
	_play_ui_sound(click_sound)
	var dialog: = ConfirmDialog.new()
	dialog.setup(
		"MENU_CONFIRM_DELETE_TITLE", 
		"MENU_CONFIRM_DELETE_BODY", 
		func(): SaveManager.delete_save(), 
		"MENU_DELETE", 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		$Background / MenuContainer / MenuButtons / Delete

	)
	add_child(dialog)


func _on_unstuck_pressed():
	_play_ui_sound(click_sound)

	var player = get_tree().get_first_node_in_group("player") as CharacterBody3D

	if not player:
		return


	player.respawn_safe()
	player.velocity = Vector3.ZERO

	MenuManager.close_current_menu()


func _on_clear_items_pressed() -> void :
	_play_ui_sound(click_sound)

	var count: = ObjectPoolManager.count_loose_items()

	if count <= 0:
		var hud: = get_tree().get_first_node_in_group("HUD")

		if hud:
			hud.show_restrict_message(tr("UI_NOTHING_TO_CLEAR"))

		return

	var dialog: = ConfirmDialog.new()
	dialog.setup(
		"MENU_CONFIRM_PURGE_TITLE", 
		"MENU_CONFIRM_PURGE_BODY", 
		func(): _do_clear_items(), 
		"MENU_PURGE_CONFIRM", 
		"MENU_CANCEL", 
		click_sound, 
		hover_sound, 
		find_child("ClearItems", true, false) as Control

	)
	add_child(dialog)


func _do_clear_items() -> void :
	var removed: = ObjectPoolManager.purge_loose_items()

	_finish_clear_items.call_deferred(removed)


func _finish_clear_items(removed: int) -> void :
	MenuManager.close_current_menu()

	var hud: = get_tree().get_first_node_in_group("HUD")

	if hud:
		hud.show_notification_message(
			tr("NOTIF_SANITATION_COMPLETE").format({"count": removed})

		)


func _setup_focus_neighbors():
	var resume: = $Background / MenuContainer / MenuButtons / Resume
	var options: = $Background / MenuContainer / MenuButtons / Options
	var save: = $Background / MenuContainer / MenuButtons / HBoxContainer / Save
	var load_btn: = $Background / MenuContainer / MenuButtons / HBoxContainer / Load
	var main_menu: = $"Background/MenuContainer/MenuButtons/Main Menu"
	var quit: = $Background / MenuContainer / MenuButtons / Quit

	var unstuck_btn: = find_child("Unstuck", true, false) as Button
	var clear_btn: = find_child("ClearItems", true, false) as Button


	save.focus_neighbor_left = save.get_path_to(load_btn)
	save.focus_neighbor_right = save.get_path_to(load_btn)
	load_btn.focus_neighbor_left = load_btn.get_path_to(save)
	load_btn.focus_neighbor_right = load_btn.get_path_to(save)


	resume.focus_neighbor_bottom = resume.get_path_to(options)
	options.focus_neighbor_top = options.get_path_to(resume)
	options.focus_neighbor_bottom = options.get_path_to(save)
	save.focus_neighbor_top = save.get_path_to(options)
	save.focus_neighbor_bottom = save.get_path_to(main_menu)
	load_btn.focus_neighbor_top = load_btn.get_path_to(options)
	load_btn.focus_neighbor_bottom = load_btn.get_path_to(main_menu)
	main_menu.focus_neighbor_top = main_menu.get_path_to(save)
	main_menu.focus_neighbor_bottom = main_menu.get_path_to(quit)
	quit.focus_neighbor_top = quit.get_path_to(main_menu)

	_setup_bottom_row_focus(resume, quit, unstuck_btn, clear_btn)


func _setup_bottom_row_focus(
		resume: Control, quit: Control, 
		unstuck_btn: Button, clear_btn: Button

	) -> void :
	if not is_instance_valid(unstuck_btn) or not is_instance_valid(clear_btn):
		push_warning("[PauseMenu] Bottom-row buttons not found - controller nav will skip them")
		return



	unstuck_btn.focus_mode = Control.FOCUS_ALL
	clear_btn.focus_mode = Control.FOCUS_ALL



	clear_btn.focus_neighbor_right = clear_btn.get_path_to(unstuck_btn)
	clear_btn.focus_neighbor_left = clear_btn.get_path_to(unstuck_btn)
	unstuck_btn.focus_neighbor_left = unstuck_btn.get_path_to(clear_btn)
	unstuck_btn.focus_neighbor_right = unstuck_btn.get_path_to(clear_btn)


	quit.focus_neighbor_bottom = quit.get_path_to(clear_btn)
	clear_btn.focus_neighbor_top = clear_btn.get_path_to(quit)
	unstuck_btn.focus_neighbor_top = unstuck_btn.get_path_to(quit)


	clear_btn.focus_neighbor_bottom = clear_btn.get_path_to(resume)
	unstuck_btn.focus_neighbor_bottom = unstuck_btn.get_path_to(resume)
	resume.focus_neighbor_top = resume.get_path_to(clear_btn)


	quit.focus_next = quit.get_path_to(clear_btn)
	clear_btn.focus_next = clear_btn.get_path_to(unstuck_btn)
	unstuck_btn.focus_next = unstuck_btn.get_path_to(resume)
	clear_btn.focus_previous = clear_btn.get_path_to(quit)
	unstuck_btn.focus_previous = unstuck_btn.get_path_to(clear_btn)



func _refresh_for_run() -> void :
	if not visible:
		if _players_open:
			_close_players_subpage()
		return

	var row: Control = $Background / MenuContainer / MenuButtons / HBoxContainer
	var options: = $Background / MenuContainer / MenuButtons / Options
	var save: = $Background / MenuContainer / MenuButtons / HBoxContainer / Save
	var main_menu: = $"Background/MenuContainer/MenuButtons/Main Menu"

	if _players_btn:
		_players_btn.visible = Net != null and Net.is_active()
		_players_btn.text = _tr_players_title()

	row.visible = not RunRules.is_monthly() and not Net.is_guest()

	var after_opts: Control = save if row.visible else main_menu
	if _players_btn and _players_btn.visible:
		options.focus_neighbor_bottom = options.get_path_to(_players_btn)
		_players_btn.focus_neighbor_top = _players_btn.get_path_to(options)
		_players_btn.focus_neighbor_bottom = _players_btn.get_path_to(after_opts)
		after_opts.focus_neighbor_top = after_opts.get_path_to(_players_btn)
	else:
		options.focus_neighbor_bottom = options.get_path_to(after_opts)
		after_opts.focus_neighbor_top = after_opts.get_path_to(options)

	_fill_run_info()




func _fill_run_info() -> void :
	var parts: = PackedStringArray()
	parts.append(tr(RunRules.get_mode_label_key()))
	parts.append(tr("MENU_SLOT_PHASE") % int(GameProgression.current_phase))
	parts.append(GameState.get_play_time_formatted())
	parts.append(tr("PAUSE_RUN_EARNED").replace("{amount}", 
		"$" + GameState.format_compact_number(GameState.total_money_gained.to_float())))

	if QuotaManager.is_active():
		parts.append(tr("QUOTA_LABEL")
			.replace("{amount}", GameState.format_compact_number(QuotaManager.get_amount()))
			.replace("{time}", _clock(QuotaManager.time_left)))

	if RunTimer.is_active():
		parts.append(tr("PAUSE_RUN_TIME_LEFT").replace("{time}", _clock(RunTimer.time_left)))

	var note: = _run_note()

	if note != "":
		parts.append(note)

	%RunInfo.text = " | ".join(parts)


	var flow: Container = %RunModifiers

	for child in flow.get_children():
		flow.remove_child(child)
		child.queue_free()

	var mods: = _modifier_lines()

	var shown: = mods.size() if mods.size() <= MAX_MODIFIER_ITEMS else MAX_MODIFIER_ITEMS - 1

	for i in shown:
		flow.add_child(_modifier_item(mods[i]))

	if shown < mods.size():
		flow.add_child(_modifier_item(tr("PAUSE_MORE_MODIFIERS").replace("{count}", str(mods.size() - shown))))


func _modifier_item(text: String) -> Label:
	var item: = Label.new()
	item.text = text
	item.add_theme_font_override("font", %RunInfo.get_theme_font("font"))
	item.add_theme_font_size_override("font_size", 16)
	item.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	return item



func _run_note() -> String:
	if RunRules.is_sandbox():
		var key: String = InputManager.get_gamepad_name(JOY_BUTTON_DPAD_RIGHT)\
\
		if InputManager.using_gamepad else InputManager.get_action_key_name("sandbox_menu")

		return tr("PAUSE_SANDBOX_HINT").replace("{key}", key)

	if RunRules.is_monthly():
		return tr("MONTHLY_SAVE_ON_QUIT")

	return ""


func _modifier_lines() -> PackedStringArray:
	var out: = PackedStringArray()

	for key in RunRules.get_active_modifiers():
		if key in ["monthly_id", "unplace_fee", "unlock_all"]:
			continue

		out.append("%s: %s" % [tr(RunRules.get_rule_label_key(key)), 
			RunRules.format_value(key, RunRules.get_rule(key))])

	return out


func _clock(seconds: float) -> String:
	var s: = int(ceil(seconds))
	return "%d:%02d" % [int(s / 60.0), s % 60]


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
		tree.paused = false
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
