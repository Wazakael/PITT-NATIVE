extends CanvasLayer

@onready var combo_bar = $ComboBar / Control / TextureProgressBar
@onready var combo_text = $ComboBar / Control / LabelCombo
@onready var result_popup = $ComboResult
@onready var result_text = $ComboResult / Panel / Label
@onready var intro_label: Label = $IntroLabel
@onready var death_label: Label = $DeathLabel
@onready var notification_label: Label = $NotificationLabel
@onready var bonus_particles: GPUParticles2D = $ComboResult / Panel / Label / BonusParticles
@onready var text_audio_3d: AudioStreamPlayer3D = $"../PlayerController/TextAudio3D"
@onready var notification_audio_3d: AudioStreamPlayer3D = $"../PlayerController/NotificationAudio3D"
@onready var save_label: Label = $PlayerHUD / save_label
@onready var gambling_popup: CanvasLayer = $GamblingResult
@onready var gamblin_result_text: Label = $GamblingResult / Panel / Label
@onready var gambling_bonus_particles: GPUParticles2D = $GamblingResult / Panel / Label / BonusParticles



var chain_label: Label
var diversity_icons: HBoxContainer
var rhythm_indicator: ColorRect
var mega_combo_overlay: ColorRect

var buff_display: VBoxContainer
var buff_labels: = {}

var hold_progress_root: Control
var hold_progress_bg: ColorRect
var hold_progress_fill: ColorRect
var hold_progress_label: Label

const HOLD_BAR_SIZE: = Vector2(220, 15)

@export var intro_time: = 1.5
@export var display_time: = 2.0
@export var fade_time: = 1.0
@export var idle_warning_time: = 1800.0
@export var money_max_width_ratio: float = 0.4

var last_color: Color = Color("WHITE")
var last_feed_time: float = 0.0
var idle_warning_shown: bool = false
var restrict_tween: Tween
var notification_tween: Tween
var combo_broken_tween: Tween

var panel_rack_label: Label = null

var _last_diversity_keys: Array = []

const PIXEL_FONT: FontFile = preload("res://assets/PublicPixel-rv0pA.ttf")


var death_messages: = {
	"first": ["DEATH_FIRST_01", "DEATH_FIRST_02", "DEATH_FIRST_03", "DEATH_FIRST_04"], 
	"idle": ["DEATH_IDLE_01", "DEATH_IDLE_02", "DEATH_IDLE_03", "DEATH_IDLE_04", 
		"DEATH_IDLE_05", "DEATH_IDLE_06", "DEATH_IDLE_07", "DEATH_IDLE_08", 
		"DEATH_IDLE_09", "DEATH_IDLE_10", "DEATH_IDLE_11"], 

	"early_game": ["DEATH_EARLY_01", "DEATH_EARLY_02", "DEATH_EARLY_03", 
		"DEATH_EARLY_04", "DEATH_EARLY_05"], 

	"combo_focused": ["DEATH_COMBO_01", "DEATH_COMBO_02", "DEATH_COMBO_03", "DEATH_COMBO_04"], 
	"money_focused": ["DEATH_MONEY_01", "DEATH_MONEY_02", "DEATH_MONEY_03", "DEATH_MONEY_04"], 
	"frequent_deaths": ["DEATH_FREQ_01", "DEATH_FREQ_02", "DEATH_FREQ_03", 
		"DEATH_FREQ_04", "DEATH_FREQ_05", "DEATH_FREQ_06"], 

	"late_game": ["DEATH_LATE_01", "DEATH_LATE_02", "DEATH_LATE_03", 
		"DEATH_LATE_04", "DEATH_LATE_05"], 

	"automation": ["DEATH_AUTO_01", "DEATH_AUTO_02", "DEATH_AUTO_03", "DEATH_AUTO_04"], 
	"speedrun": ["DEATH_SPEED_01", "DEATH_SPEED_02", "DEATH_SPEED_03", "DEATH_SPEED_04"], 
	"perfectionist": ["DEATH_PERF_01", "DEATH_PERF_02", "DEATH_PERF_03", "DEATH_PERF_04"], 
	"chaos": ["DEATH_CHAOS_01", "DEATH_CHAOS_02", "DEATH_CHAOS_03", "DEATH_CHAOS_04", 
		"DEATH_CHAOS_05", "DEATH_CHAOS_06", "DEATH_CHAOS_07", "DEATH_CHAOS_08"], 
}

var message_history: Array[String] = []
var last_death_time: float = 0.0
var quick_death_threshold: float = 30.0


func _ready():
	GameState.money_updated.connect(update_money_display)
	GameState.panel_stack_changed.connect(_on_panel_stack_changed)
	SaveManager.save_loaded.connect(on_loading)
	_last_displayed_money = GameState.money.clone()
	update_money_display(GameState.money)
	_apply_money_safe_margin()
	var _vp := get_viewport()
	if _vp and not _vp.size_changed.is_connected(_apply_money_safe_margin):
		_vp.size_changed.connect(_apply_money_safe_margin)

	combo_bar.visible = false
	result_popup.visible = false
	combo_text.visible = false


	ComboSystem.combo_started.connect(_on_combo_started)
	ComboSystem.combo_updated.connect(_on_combo_updated)
	ComboSystem.combo_ended.connect(_on_combo_ended)
	ComboSystem.combo_broken.connect(_on_combo_broken)


	ComboSystem.chain_combo_triggered.connect(_on_chain_combo_triggered)
	ComboSystem.diversity_bonus_triggered.connect(_on_diversity_bonus_triggered)
	ComboSystem.rhythm_bonus_triggered.connect(_on_rhythm_bonus_triggered)
	ComboSystem.mega_combo_activated.connect(_on_mega_combo_activated)
	GameState.buff_updated.connect(_on_buff_updated)
	GameState.buff_expired.connect(_on_buff_expired)

	intro_label.visible = false
	intro_label.modulate.a = 0.0
	death_label.visible = false
	death_label.modulate.a = 0.0


	_create_advanced_combo_ui()
	_create_hold_progress_ui()
	last_feed_time = Time.get_ticks_msec() / 1000.0

	PostProcessManager.load_graphics_settings()



func _create_advanced_combo_ui():

	chain_label = Label.new()
	chain_label.name = "ChainLabel"
	chain_label.text = ""
	chain_label.add_theme_font_size_override("font_size", 20)
	chain_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.0))
	chain_label.add_theme_font_override("font", PIXEL_FONT)
	chain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chain_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chain_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	chain_label.offset_top = 50
	chain_label.visible = false
	add_child(chain_label)


	diversity_icons = HBoxContainer.new()
	diversity_icons.name = "DiversityIcons"
	diversity_icons.set_anchors_preset(Control.PRESET_TOP_LEFT)
	diversity_icons.position = Vector2(20, 100)
	diversity_icons.add_theme_constant_override("separation", 5)
	diversity_icons.visible = false
	add_child(diversity_icons)


	rhythm_indicator = ColorRect.new()
	rhythm_indicator.name = "RhythmIndicator"
	rhythm_indicator.color = Color(0, 1, 0, 0.5)
	rhythm_indicator.size = Vector2(200, 8)
	rhythm_indicator.set_anchors_preset(Control.PRESET_TOP_LEFT)
	rhythm_indicator.position = Vector2(20, 150)
	rhythm_indicator.visible = false
	add_child(rhythm_indicator)


	mega_combo_overlay = ColorRect.new()
	mega_combo_overlay.name = "MegaComboOverlay"
	mega_combo_overlay.color = Color(1, 0, 0, 0)
	mega_combo_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mega_combo_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mega_combo_overlay.visible = false
	add_child(mega_combo_overlay)


	buff_display = VBoxContainer.new()
	buff_display.name = "BuffDisplay"
	buff_display.set_anchors_preset(Control.PRESET_TOP_LEFT)
	buff_display.offset_left = 10
	buff_display.offset_top = 90
	buff_display.offset_right = -20
	buff_display.add_theme_constant_override("separation", 4)
	buff_display.alignment = BoxContainer.ALIGNMENT_BEGIN
	buff_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(buff_display)


	panel_rack_label = Label.new()
	panel_rack_label.name = "PanelRackLabel"
	panel_rack_label.add_theme_font_override("font", PIXEL_FONT)
	panel_rack_label.add_theme_font_size_override("font_size", 14)
	panel_rack_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	panel_rack_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_rack_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel_rack_label.offset_top = -170
	panel_rack_label.offset_left = -100
	panel_rack_label.offset_right = 100
	panel_rack_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_rack_label.visible = false
	add_child(panel_rack_label)


func _on_panel_stack_changed(count: int, capacity: int) -> void :
	if panel_rack_label == null:
		return

	panel_rack_label.visible = count > 0
	panel_rack_label.text = tr("HUD_PANEL_RACK").format({"count": count, "max": capacity})


func _process(_delta):

	_update_chain_display()
	_update_diversity_display()
	_update_rhythm_display()
	_update_mega_combo_display()

	if GameState.is_game_started:
		var current_time = Time.get_ticks_msec() / 1000.0
		var time_since_feed = current_time - last_feed_time

		if time_since_feed >= idle_warning_time and not idle_warning_shown and not death_label.visible:
			show_idle_warning()
			idle_warning_shown = true



func _update_chain_display():
	if not ComboSystem.is_feature_unlocked("chain_combos"):
		chain_label.visible = false
		return

	var chain_info = ComboSystem.get_chain_info()

	if chain_info.chain_level > 1:
		chain_label.text = tr("HUD_CHAIN").replace("{level}", str(chain_info.chain_level))
		chain_label.visible = true

		var label_size = chain_label.get_minimum_size()

		if combo_bar and combo_bar.visible:
			var combo_global_pos = combo_bar.global_position
			var combo_size = combo_bar.size
			chain_label.position = Vector2(
				(get_viewport().get_visible_rect().size.x - label_size.x) / 2, 
				combo_global_pos.y + combo_size.y + 10

			)
		else:
			chain_label.position = Vector2(
				(get_viewport().get_visible_rect().size.x - label_size.x) / 2, 
				150

			)

		var base_scale = 1.0 + min(chain_info.chain_level * 0.05, 1.0)
		var time = Time.get_ticks_msec() * 0.001
		var pulse = sin(time * 2.0) * 0.03
		chain_label.scale = Vector2(base_scale + pulse, base_scale + pulse)
		chain_label.rotation = sin(time * 8.0) * 0.02
	else:
		chain_label.visible = false


func _on_chain_combo_triggered(chain_level: int, bonus: int):

	if chain_label:
		var tween = create_tween().set_parallel(true)


		tween.tween_property(chain_label, "scale", chain_label.scale * 1.4, 0.08).set_ease(Tween.EASE_OUT)
		tween.tween_property(chain_label, "scale", chain_label.scale, 0.12).set_delay(0.08).set_ease(Tween.EASE_IN)


		tween.tween_property(chain_label, "rotation", 0.1, 0.05)
		tween.tween_property(chain_label, "rotation", -0.1, 0.05).set_delay(0.05)
		tween.tween_property(chain_label, "rotation", 0.05, 0.05).set_delay(0.1)
		tween.tween_property(chain_label, "rotation", 0.0, 0.05).set_delay(0.15)


	_spawn_special_bonus_text("CHAIN x%d: +$%s" % [chain_level, GameState.format_big_number(bonus)], Color(1.0, 0.8, 0.0))



func _update_diversity_display():
	if not ComboSystem.is_feature_unlocked("diversity_tracker") or not ComboSystem.is_combo_active:
		diversity_icons.visible = false
		_last_diversity_keys.clear()
		return

	var combo_info = ComboSystem.get_combo_info()

	if "products_in_combo" not in combo_info or combo_info.products_in_combo.size() == 0:
		diversity_icons.visible = false
		_last_diversity_keys.clear()
		return

	diversity_icons.visible = true
	var current_keys = combo_info.products_in_combo.keys()

	if current_keys == _last_diversity_keys:
		return

	_last_diversity_keys = current_keys

	for child in diversity_icons.get_children():
		child.queue_free()

	for product_type in current_keys:
		var icon_label = Label.new()
		icon_label.add_theme_font_size_override("font_size", 20)
		icon_label.add_theme_font_override("font", PIXEL_FONT)

		match product_type:
			"duck":
				icon_label.text = "Ducks"
				icon_label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.0))

			"crown":
				icon_label.text = "Crowns"
				icon_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.0))

			"bear":
				icon_label.text = "Bears"
				icon_label.add_theme_color_override("font_color", Color(0.8, 0.4, 0.0))

			"effigy":
				icon_label.text = "Effigies"
				icon_label.add_theme_color_override("font_color", Color(0.5, 0.0, 0.5))

		diversity_icons.add_child(icon_label)


func _on_diversity_bonus_triggered(product_types: Array, bonus: int):

	if diversity_icons:
		var tween = create_tween()
		tween.tween_property(diversity_icons, "modulate", Color(2, 2, 0), 0.1)
		tween.tween_property(diversity_icons, "modulate", Color.WHITE, 0.2)

	_spawn_special_bonus_text("VARIETY x%d: +$%d" % [product_types.size(), GameState.format_big_number(bonus)], Color(0.0, 1.0, 0.5))



func _update_rhythm_display():
	if not ComboSystem.is_feature_unlocked("rhythm_tracker") or not ComboSystem.is_combo_active:
		rhythm_indicator.visible = false
		return

	var combo_info = ComboSystem.get_combo_info()

	if "rhythm_consistency" in combo_info:
		rhythm_indicator.visible = true

		var consistency = combo_info.rhythm_consistency


		if consistency < 0.3:
			rhythm_indicator.color = Color(1, 0, 0, 0.5)
		elif consistency < 0.7:
			rhythm_indicator.color = Color(1, 1, 0, 0.5)
		else:
			rhythm_indicator.color = Color(0, 1, 0, 0.5)


		rhythm_indicator.size.x = 200 * consistency


		if consistency > 0.7:
			var pulse = 1.0 + sin(Time.get_ticks_msec() * 0.01) * 0.2
			rhythm_indicator.scale.y = pulse


func _on_rhythm_bonus_triggered(consistency: float, bonus: int):
	if rhythm_indicator:
		var tween = create_tween()
		tween.tween_property(rhythm_indicator, "modulate", Color(0, 2, 0), 0.1)
		tween.tween_property(rhythm_indicator, "modulate", Color.WHITE, 0.3)

	var consistency_percent = int(consistency * 100)
	_spawn_special_bonus_text("RHYTHM %d%%: +$%d" % [consistency_percent, GameState.format_big_number(bonus)], Color(0.0, 1.0, 0.0))



func _update_mega_combo_display():
	if not ComboSystem.is_feature_unlocked("mega_combo"):
		mega_combo_overlay.visible = false
		return

	var combo_info = ComboSystem.get_combo_info()

	if "mega_combo_active" in combo_info and combo_info.mega_combo_active:
		mega_combo_overlay.visible = true


		var time = Time.get_ticks_msec() * 0.001
		var hue = fmod(time * 0.5, 1.0)
		var border_color = Color.from_hsv(hue, 1.0, 1.0)


		mega_combo_overlay.color = Color(border_color.r, border_color.g, border_color.b, 0)



	else:
		mega_combo_overlay.visible = false


func _on_mega_combo_activated(multiplier: float):

	mega_combo_overlay.visible = true


	var mega_label = Label.new()
	mega_label.text = "⚡⚡ MEGA COMBO x%.1f ⚡⚡" % multiplier
	mega_label.add_theme_font_size_override("font_size", 48)
	mega_label.add_theme_color_override("font_color", Color(1, 0, 0))
	mega_label.add_theme_font_override("font", PIXEL_FONT)
	mega_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mega_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


	mega_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	mega_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	mega_label.grow_vertical = Control.GROW_DIRECTION_BOTH
	mega_label.custom_minimum_size = Vector2(get_viewport().get_visible_rect().size.x * 0.8, 60)

	add_child(mega_label)


	mega_label.size = Vector2.ZERO
	await get_tree().process_frame


	mega_label.position = Vector2(
		(get_viewport().get_visible_rect().size.x - mega_label.size.x) / 2, 
		get_viewport().get_visible_rect().size.y * 0.3

	)


	var tween = create_tween()
	tween.tween_property(mega_label, "scale", Vector2(2, 2), 0.3).from(Vector2(0, 0))
	tween.tween_property(mega_label, "scale", Vector2(1, 1), 0.2)
	tween.tween_interval(2.0)
	tween.tween_property(mega_label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(mega_label.queue_free)


	var main_camera = get_tree().get_first_node_in_group("main_camera")
	main_camera.apply_screenshake(0.3, 1.0)



func _spawn_special_bonus_text(text: String, color: Color):
	var lbl: = Label.new()
	lbl.text = text
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_font_override("font", PIXEL_FONT)
	lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)


	var combo_pos = combo_bar.global_position if combo_bar else Vector2(get_viewport().size.x / 2, 100)
	lbl.global_position = Vector2(combo_pos.x - 600, combo_pos.y + 100)

	get_tree().current_scene.add_child(lbl)

	var tween = create_tween().set_parallel(true)
	tween.tween_property(lbl, "position:y", lbl.position.y - 180, 1.2).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "modulate:a", 0.0, 3.0).set_ease(Tween.EASE_IN)
	tween.finished.connect( func(): lbl.queue_free())



var _last_displayed_money: BigInt = null


func _get_money_scale() -> float:
	var font: Font = $Money.get_theme_font("font")

	if font == null:
		font = PIXEL_FONT

	var font_size: int = $Money.get_theme_font_size("font_size")

	if font_size <= 0:
		font_size = 24

	var text_width: float = font.get_string_size($Money.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x

	if text_width <= 0.0:
		return 1.0

	var max_width: float = get_viewport().get_visible_rect().size.x * money_max_width_ratio
	return clampf(max_width / text_width, 0.05, 1.0)


func _apply_money_safe_margin() -> void :
	if not OS.has_feature("android") or not has_node("Money"):
		return
	var m := $Money as Control
	if m == null:
		return
	if not m.has_meta("orig_offset_right"):
		m.set_meta("orig_offset_right", m.offset_right)
		m.set_meta("orig_offset_top", m.offset_top)
	var orig_r: float = float(m.get_meta("orig_offset_right"))
	var orig_t: float = float(m.get_meta("orig_offset_top"))
	var pad_r := 14.0
	var pad_t := 10.0
	var vp := get_viewport()
	if vp and PostProcessManager and PostProcessManager.has_method("get_real_safe_insets"):
		var ins: Dictionary = PostProcessManager.get_real_safe_insets(vp.get_visible_rect().size)
		pad_r = maxf(14.0, float(ins.get("right", 6.0)) + 8.0)
		pad_t = maxf(10.0, float(ins.get("top", 6.0)) + 4.0)
	m.offset_right = minf(orig_r, -pad_r)
	m.offset_top = maxf(orig_t, pad_t)


func update_money_display(amount):
	var new_money: BigInt = amount if amount is BigInt else BigInt.from_int(int(amount))
	if _last_displayed_money == null:
		_last_displayed_money = BigInt.from_int(0)

	var cmp: = new_money.compare(_last_displayed_money)

	$Money.text = "%s$" % GameState.format_big_number(new_money)

	if cmp != 0:
		var positive: = cmp > 0
		var diff: BigInt
		if positive:
			diff = new_money.clone()
			diff.sub_big(_last_displayed_money)
		else:
			diff = _last_displayed_money.clone()
			diff.sub_big(new_money)

		_spawn_money_delta(diff, positive)

	_last_displayed_money = new_money.clone()

	var pivot_off: Vector2 = $Money.size
	pivot_off.y = 0
	$Money.pivot_offset = pivot_off

	var base_scale: = _get_money_scale()

	var tween = create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	$Money.scale = Vector2(base_scale, base_scale)
	tween.tween_property($Money, "scale", Vector2(base_scale, base_scale) * 1.2, 0.15)
	tween.tween_property($Money, "scale", Vector2(base_scale, base_scale), 0.2).set_delay(0.15)

	if cmp > 0:
		$Money.modulate = Color(0.2, 1.0, 0.2)
	elif cmp < 0:
		$Money.modulate = Color(1.0, 0.2, 0.2)

	tween.tween_property($Money, "modulate", Color.WHITE, 0.3).set_delay(0.1)


func _spawn_money_delta(delta_amount: BigInt, positive: bool):
	var lbl: = Label.new()

	var prefix = "+" if positive else "-"
	lbl.text = "%s%s$" % [prefix, GameState.format_big_number(delta_amount)]

	lbl.add_theme_color_override("font_color", Color(0.2, 1.0, 0.2) if positive else Color(1.0, 0.2, 0.2))
	lbl.add_theme_font_size_override("font_size", 24)
	lbl.add_theme_font_override("font", PIXEL_FONT)
	lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
	lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)
	lbl.size = PIXEL_FONT.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)


	var global_rect = $Money.get_global_transform() * Rect2(Vector2.ZERO, $Money.size)
	var left_edge = global_rect.position.x
	var right_edge = global_rect.position.x + global_rect.size.x


	var viewport_width: = get_viewport().get_visible_rect().size.x



	var delta_width: = lbl.size.x
	var min_x = clamp(left_edge, 0.0, viewport_width)
	var max_x = clamp(right_edge, 0.0, viewport_width - 16.0) - delta_width


	if max_x < min_x:
		max_x = min_x

	var x_pos: = randf_range(min_x, max_x)


	var y_pos = global_rect.position.y + global_rect.size.y * 0.8
	lbl.global_position = Vector2(x_pos, y_pos)

	get_tree().current_scene.add_child.call_deferred(lbl)

	var tween = create_tween().set_parallel(true)
	tween.tween_property(lbl, "position:y", lbl.position.y + 50, 1.5).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "modulate:a", 0.0, 0.8).set_ease(Tween.EASE_IN)
	tween.finished.connect( func(): lbl.queue_free())


func _on_combo_started(combo_level):
	if combo_broken_tween and combo_broken_tween.is_valid():
		combo_broken_tween.kill()

	combo_bar.visible = true
	combo_text.visible = true
	combo_text.modulate.a = 1.0
	combo_bar.value = 100
	combo_text.text = tr("HUD_COMBO").replace("{combo_level}", str(combo_level))
	update_bar_color(combo_level)
	last_feed_time = Time.get_ticks_msec() / 1000.0
	idle_warning_shown = false


func _on_combo_updated(combo_level, progress):
	combo_bar.value = progress * 100
	combo_text.text = tr("HUD_COMBO").replace("{combo_level}", str(combo_level))
	update_bar_color(combo_level)


func _on_combo_ended(combo_level, total_bonus):
	combo_bar.visible = false
	show_result(combo_level, total_bonus)
	combo_text.visible = false





func _on_combo_broken():
	combo_bar.visible = false
	combo_broken_tween = create_tween()
	combo_broken_tween.tween_property(combo_text, "modulate:a", 0.0, 0.5)
	combo_broken_tween.tween_callback( func():
		combo_text.visible = false
		combo_text.modulate.a = 1.0

	)


func update_bar_color(combo_level):
	var stylebox = StyleBoxFlat.new()

	var first_transition_point = 50
	var max_combo = 1000

	var color: Color

	if combo_level <= first_transition_point:
		var normalized_level = clamp(combo_level / float(first_transition_point), 0.0, 1.0)
		var start_color = Color(0, 1, 0.5)
		var end_color = Color(0, 0, 1)
		color = start_color.lerp(end_color, normalized_level)
	else:
		var remaining_range = max_combo - first_transition_point
		var normalized_level = clamp((combo_level - first_transition_point) / float(remaining_range), 0.0, 1.0)
		var start_color = Color(0, 0, 1)
		var end_color = Color(1, 0, 0)
		color = start_color.lerp(end_color, normalized_level)

	last_color = color
	stylebox.bg_color = color
	combo_bar.add_theme_stylebox_override("fill", stylebox)
	var time = Time.get_ticks_msec() * 0.002
	var hue_shifted = color.h + sin(time) * 0.02
	color = Color.from_hsv(fmod(hue_shifted, 1.0), color.s, color.v)
	stylebox.bg_color = color
	combo_bar.add_theme_stylebox_override("fill", stylebox)


func show_result(combo_level, total_bonus):
	var combo_gradient: = Gradient.new()
	combo_gradient.add_point(0.0, Color("WHITE"))
	combo_gradient.add_point(1.0, Color("GOLD"))

	var gradient_texture: = GradientTexture2D.new()
	gradient_texture.gradient = combo_gradient
	var off_set = float(clamp(combo_level, 1, 1000) - 1) / 999.0
	var color = combo_gradient.sample(off_set)

	bonus_particles.amount_ratio = clampf(combo_level * 10.0, 10.0, 1000.0) / 1000.0
	var material = bonus_particles.process_material
	material.color = last_color
	material.color_ramp = gradient_texture

	bonus_particles.emitting = true

	result_text.text = tr("HUD_COMBO_RESULT").replace("{combo_level}", str(combo_level)).replace("{total_bonus}", GameState.format_big_number(total_bonus))
	var scale_res: float = 1.0 + min(combo_level - 1, 99) / 99.0
	result_text.scale = Vector2(scale_res, scale_res)
	result_popup.visible = true
	GameState.add_bonus(total_bonus)

	var panel = result_popup.get_node("Panel")
	panel.modulate = Color(1, 1, 1, 1)
	panel.scale = Vector2(1, 1)

	var tween = create_tween()
	tween.tween_property(panel, "scale", Vector2(1.2, 1.2), 0.2)
	tween.tween_property(panel, "scale", Vector2(1, 1), 0.1)
	tween.tween_interval(2.0)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
	tween.tween_callback( func():
		result_popup.visible = false
		panel.modulate.a = 1.0

	)


func show_intro():
	var main_camera = get_tree().get_first_node_in_group("main_camera")
	main_camera.apply_screenshake(0.25, 0.5)
	auto_scale_label_to_fit(intro_label)
	intro_label.visible = true
	text_audio_3d.play()
	var tween = create_tween()
	tween.tween_property(intro_label, "modulate:a", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(display_time)
	tween.tween_property(intro_label, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
	tween.finished.connect( func(): intro_label.visible = false)


func show_death():
	var main_camera = get_tree().get_first_node_in_group("main_camera")
	main_camera.apply_screenshake(0.25, 0.5)
	var message = get_contextual_death_message()
	death_label.text = message
	auto_scale_label_to_fit(death_label)
	death_label.visible = true


	message_history.append(message)
	if message_history.size() > 20:
		message_history.pop_front()

	text_audio_3d.play()
	var tween = create_tween()
	tween.tween_property(death_label, "modulate:a", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(display_time)
	tween.tween_property(death_label, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
	tween.finished.connect( func(): death_label.visible = false)


	var current_time = GameState.total_play_time
	last_death_time = current_time


func show_idle_warning():
	var main_camera = get_tree().get_first_node_in_group("main_camera")
	main_camera.apply_screenshake(0.25, 0.5)
	"Show warning message when player hasn't fed the pit for too long"
	var message = get_idle_message()
	death_label.text = message
	auto_scale_label_to_fit(death_label)
	death_label.visible = true

	text_audio_3d.play()
	var tween = create_tween()
	tween.tween_property(death_label, "modulate:a", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(display_time)
	tween.tween_property(death_label, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
	tween.finished.connect( func(): death_label.visible = false)


func show_restrict_message(message):

	if restrict_tween and restrict_tween.is_valid():
		restrict_tween.kill()
		death_label.visible = false
		death_label.modulate.a = 0.0

	var main_camera = get_tree().get_first_node_in_group("main_camera")
	main_camera.apply_screenshake(0.25, 0.5)
	death_label.text = message
	auto_scale_label_to_fit(death_label)
	death_label.visible = true
	death_label.modulate.a = 1.0

	text_audio_3d.play()
	restrict_tween = create_tween()
	restrict_tween.tween_property(death_label, "modulate:a", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
	restrict_tween.tween_interval(display_time)
	restrict_tween.tween_property(death_label, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
	restrict_tween.finished.connect( func(): death_label.visible = false)


func show_notification_message(message):

	if notification_tween and notification_tween.is_valid():
		notification_tween.kill()
		notification_label.visible = false
		notification_label.modulate.a = 0.0

	var main_camera = get_tree().get_first_node_in_group("main_camera")
	main_camera.apply_screenshake(0.25, 0.5)
	notification_label.text = message
	auto_scale_label_to_fit(notification_label)
	notification_label.visible = true
	notification_label.modulate.a = 1.0

	notification_audio_3d.play()
	notification_tween = create_tween()
	notification_tween.tween_property(notification_label, "modulate:a", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
	notification_tween.tween_interval(display_time)
	notification_tween.tween_property(notification_label, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
	notification_tween.finished.connect( func(): notification_label.visible = false)


func get_idle_message() -> String:
	"Get a random idle warning message"
	return death_messages["idle"][randi() % death_messages["idle"].size()]


func get_contextual_death_message() -> String:
	var deaths = GameState.safety_violations
	var money = GameState.total_money_gained.to_float()
	var combo = GameState.max_combo
	var phase = GameProgression.current_phase
	var time = GameState.total_play_time


	var message_pool = []


	if deaths == 1:
		return death_messages["first"][0]


	if deaths == 2:
		return death_messages["first"][1]


	if deaths == 3:
		return death_messages["first"][2]


	if deaths == 4:
		return death_messages["first"][3]




	if time - last_death_time < quick_death_threshold and deaths > 4:
		message_pool += death_messages["speedrun"]
		message_pool += death_messages["speedrun"]


	if deaths >= 10:
		message_pool += death_messages["frequent_deaths"]
		message_pool += death_messages["frequent_deaths"]


	if combo >= 20 and ComboSystem.is_combo_active:
		message_pool += death_messages["combo_focused"]
		message_pool += death_messages["combo_focused"]


	if money > 50000 and deaths < 8:
		message_pool += death_messages["money_focused"]


	if deaths <= 5 and GameState.total_products > 100:
		message_pool += death_messages["perfectionist"]


	var has_automation = false

	for product in ["duck", "crown", "bear", "effigy"]:
		if GameState.products[product]["auto_machine"]["level"] > 0:
			has_automation = true
			break

	if has_automation:
		message_pool += death_messages["automation"]


	if phase >= GameProgression.Phase.PHASE_3:
		message_pool += death_messages["late_game"]
		message_pool += death_messages["late_game"]
	elif deaths > 4:
		message_pool += death_messages["early_game"]


	message_pool += death_messages["chaos"]


	var available_messages = message_pool.filter( func(msg):
		return not msg in message_history.slice(-5)

	)

	if available_messages.size() == 0:
		available_messages = message_pool

	if available_messages.size() > 0:
		var key = available_messages[randi() % available_messages.size()]
		return tr(key)

	return tr("DEATH_FALLBACK")


func get_death_message_stats() -> Dictionary:
	var stats = {}

	for msg in message_history:
		if msg in stats:
			stats[msg] += 1
		else:
			stats[msg] = 1

	return stats


func auto_scale_label_to_fit(label: Label):
	label.scale = Vector2.ONE
	label.pivot_offset = Vector2.ZERO

	await get_tree().process_frame

	var available_size = get_viewport().get_visible_rect().size * 0.99
	var current_size = label.size

	var scale_x = available_size.x / current_size.x
	var scale_y = available_size.y / current_size.y
	var scale_factor = min(scale_x, scale_y)

	if scale_factor < 1.0:
		label.pivot_offset = label.size / 2.0
		label.scale = Vector2.ONE * scale_factor


func hide_restrict_message():
	if death_label:
		death_label.visible = false


func show_autosave_notification():
	save_label.visible = true
	save_label.text = tr("VISUALS_AUTOSAVE") + "..."
	var tween = create_tween()
	tween.tween_property(save_label, "modulate:a", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(display_time)
	tween.tween_property(save_label, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
	tween.finished.connect( func(): save_label.visible = false)


func _on_buff_updated(buff_type: String, multiplier: float, time_remaining: float, _duration: float) -> void :
	var lbl: Label = buff_labels.get(buff_type)

	if lbl == null or not is_instance_valid(lbl):
		lbl = Label.new()
		lbl.add_theme_font_size_override("font_size", 18)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.8, 0.0))
		lbl.add_theme_font_override("font", PIXEL_FONT)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		buff_display.add_child(lbl)
		buff_labels[buff_type] = lbl

	var mult_str: = ("%.1f" % multiplier).trim_suffix(".0")
	lbl.text = "%s  ×%s  %ds" % [_buff_display_name(buff_type), mult_str, int(ceil(time_remaining))]


func _on_buff_expired(buff_type: String) -> void :
	var lbl = buff_labels.get(buff_type)

	if lbl and is_instance_valid(lbl):
		lbl.queue_free()

	buff_labels.erase(buff_type)


func _buff_display_name(buff_type: String) -> String:
	match buff_type:
		GameState.BUFF_COMBO_WINDOW: return tr("BUFF_COMBO_WINDOW")
		GameState.BUFF_COMBO_VALUE: return tr("BUFF_COMBO_VALUE")
		GameState.BUFF_PRODUCT_VALUE: return tr("BUFF_PRODUCT_VALUE")
		GameState.BUFF_CRAFT_SPEED: return tr("BUFF_CRAFT_SPEED")
		_: return tr("BUFF_GENERIC")


func show_roll_result(multiplier: float, payout: int) -> void :
	var is_bust: = payout <= 0
	var col: Color
	if is_bust:
		col = Color(1, 0.2, 0.18)
	elif multiplier <= 1.0:
		col = Color(0.3, 1.0, 0.4)
	elif multiplier <= 5.0:
		col = Color(0.3, 1.0, 0.4).lerp(Color("GOLD"), (multiplier - 1.0) / 4.0)
	else:
		col = Color("GOLD").lerp(Color(1, 0.55, 0.1), clamp((multiplier - 5.0) / 5.0, 0.0, 1.0))

	gambling_bonus_particles.amount_ratio = clampf(multiplier * 30.0, 20.0, 600.0) / 600.0
	gambling_bonus_particles.process_material.color = col
	gambling_bonus_particles.emitting = not is_bust

	gamblin_result_text.text = "BUST" if is_bust else "x%.1f   +$%s" % [multiplier, GameState.format_big_number(payout)]
	var scale_res: float = 1.0 + clamp(multiplier - 1.0, 0.0, 9.0) / 9.0
	gamblin_result_text.scale = Vector2(scale_res, scale_res)
	gamblin_result_text.modulate = col
	gambling_popup.visible = true

	var panel = gambling_popup.get_node("Panel")
	panel.modulate = Color(1, 1, 1, 1)
	panel.scale = Vector2(1, 1)

	var tween = create_tween()
	tween.tween_property(panel, "scale", Vector2(1.25, 1.25), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "scale", Vector2(1, 1), 0.12)
	tween.tween_interval(2.5)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
	tween.tween_callback( func():
		gambling_popup.visible = false
		panel.modulate.a = 1.0
		gamblin_result_text.modulate = Color(1, 1, 1, 1)

	)


func on_loading():
	await get_tree().process_frame

	if not is_inside_tree():
		return

	update_money_display(GameState.money)
	_on_panel_stack_changed(GameState.panel_stack.size(), GameState.panel_rack_capacity())


func _create_hold_progress_ui() -> void :
	hold_progress_root = Control.new()
	hold_progress_root.name = "HoldProgress"
	hold_progress_root.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hold_progress_root.custom_minimum_size = HOLD_BAR_SIZE
	hold_progress_root.size = HOLD_BAR_SIZE
	hold_progress_root.position = Vector2( - HOLD_BAR_SIZE.x * 0.5, -240)
	hold_progress_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_progress_root.visible = false
	add_child(hold_progress_root)

	hold_progress_bg = ColorRect.new()
	hold_progress_bg.color = Color(0, 0, 0, 0.6)
	hold_progress_bg.size = HOLD_BAR_SIZE
	hold_progress_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_progress_root.add_child(hold_progress_bg)

	hold_progress_fill = ColorRect.new()
	hold_progress_fill.color = Color(0.32, 0.9, 0.23)
	hold_progress_fill.size = Vector2(0, HOLD_BAR_SIZE.y)
	hold_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_progress_root.add_child(hold_progress_fill)

	hold_progress_label = Label.new()
	hold_progress_label.add_theme_font_override("font", PIXEL_FONT)
	hold_progress_label.add_theme_font_size_override("font_size", 10)
	hold_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hold_progress_label.size = Vector2(HOLD_BAR_SIZE.x, 16)
	hold_progress_label.position = Vector2(0, -18)
	hold_progress_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_progress_root.add_child(hold_progress_label)


func show_hold_progress(p: float, text: String = "") -> void :

	if not is_instance_valid(hold_progress_root):
		return

	p = clampf(p, 0.0, 1.0)
	hold_progress_root.visible = true
	hold_progress_fill.size = Vector2(HOLD_BAR_SIZE.x * p, HOLD_BAR_SIZE.y)
	hold_progress_fill.color = Color(0.32, 0.9, 0.23).lerp(Color(1.0, 0.2, 0.15), p)

	if hold_progress_label:
		hold_progress_label.text = text
		hold_progress_label.visible = text != ""


func hide_hold_progress() -> void :
	if is_instance_valid(hold_progress_root):
		hold_progress_root.visible = false
