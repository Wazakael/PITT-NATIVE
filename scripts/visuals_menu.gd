extends CanvasLayer


@onready var psx_toggle = $Background / MenuContainer / TabContainer / PostProcess / HBoxContainerPixelation / CheckBox
@onready var graphics_preset_dropdown = $Background / MenuContainer / TabContainer / PostProcess / HBoxContainerDither / OptionButton
@onready var brightness_slider = $Background / MenuContainer / TabContainer / PostProcess / HBoxContainerBrightness / HSlider
@onready var brightness_label = $Background / MenuContainer / TabContainer / PostProcess / HBoxContainerBrightness / BrightnessValue
@onready var fps_limit_dropdown = $Background / MenuContainer / TabContainer / Resolution / HBoxContainerRenderScale / OptionButton
@onready var resolution_dropdown = $Background / MenuContainer / TabContainer / Resolution / HBoxContainerResolution / OptionButton
@onready var window_mode_dropdown = $Background / MenuContainer / TabContainer / Resolution / HBoxContainerWindowMode / OptionButton
@onready var fov_slider = $Background / MenuContainer / TabContainer / Resolution / HBoxContainerFOV / HBoxContainer / HSlider
@onready var fov_label = $Background / MenuContainer / TabContainer / Resolution / HBoxContainerFOV / HBoxContainer / FOVValue
@onready var ui_scale_dropdown = $Background / MenuContainer / TabContainer / PostProcess / HBoxContainerUIScale / OptionButton
@onready var screen_shake_slider = $Background / MenuContainer / TabContainer / Accessibility / HBoxContainerScreenShake / HBoxContainer / HSlider
@onready var screen_shake_label = $Background / MenuContainer / TabContainer / Accessibility / HBoxContainerScreenShake / HBoxContainer / ShakeValue
@onready var dynamic_fov_toggle = $Background / MenuContainer / TabContainer / Accessibility / HBoxContainerDynamicFOV / CheckBox
@onready var crouch_mode_dropdown = $Background / MenuContainer / TabContainer / Accessibility / HBoxContainerCrouchMode / OptionButton
@onready var sprint_mode_dropdown = $Background / MenuContainer / TabContainer / Accessibility / HBoxContainerSprintMode / OptionButton
@onready var auto_craft_toggle = $Background / MenuContainer / TabContainer / General / HBoxContainerAutoCraft / CheckBox
@onready var autosave_dropdown = $Background / MenuContainer / TabContainer / General / HBoxContainerAutosave / OptionButton
@onready var vsync_toggle = $Background / MenuContainer / TabContainer / General / HBoxContainerVSync / CheckBox
@onready var auto_rack_toggle = $Background / MenuContainer / TabContainer / General / HBoxContainerAutoRack / CheckBox

@export var hover_sound: AudioStream
@export var click_sound: AudioStream
var ui_audio_player: = AudioStreamPlayer.new()


var available_resolutions = [
	Vector2i(3840, 2160), 
	Vector2i(3440, 1440), 
	Vector2i(2560, 1600), 
	Vector2i(2560, 1440), 
	Vector2i(2560, 1080), 
	Vector2i(1920, 1200), 
	Vector2i(1920, 1080), 
	Vector2i(1600, 900), 
	Vector2i(1440, 900), 
	Vector2i(1366, 768), 
	Vector2i(1280, 800), 
]

enum WindowModes{
	WINDOWED, 
	FULLSCREEN, 
	BORDERLESS_FULLSCREEN
}


var autosave_timer: Timer
var autosave_delay: float = 0.5


var psx_enabled: bool = true
var fill_screen_toggle: CheckBox = null
var render_scale_dropdown: OptionButton = null
var render_scale_slider: HSlider = null
var render_scale_value_label: Label = null
var aa_dropdown: OptionButton = null
var upscaling_dropdown: OptionButton = null
var aniso_dropdown: OptionButton = null
var retro_res_dropdown: OptionButton = null
var lsfg_dropdown: OptionButton = null
var _lsfg_flow_dropdown: OptionButton = null
var _lsfg_flow_row: Control = null
var _reset_gfx_btn: Button = null
var lsfg_note_label: Label = null
var _lsfg_dll_btn: Button = null
var _lsfg_change_dll_btn: Button = null
var _lsfg_restart_btn: Button = null
var _lsfg_dll_polling: bool = false
var _lsfg_dll_poll_accum: float = 0.0
var perf_hud_toggle: CheckBox = null
var _perf_hud_label: Label = null
var _perf_hud_pos_dropdown: OptionButton = null
var touch_mode_dropdown: OptionButton = null
var _touch_edit_btn: Button = null
var _touch_sens_label: Label = null
var _touch_sens_slider: HSlider = null
var _touch_sens_val_lbl: Label = null
var _touch_haptics_label: Label = null
var _touch_haptics_toggle: CheckBox = null
var _touch_invert_y_label: Label = null
var _touch_invert_y_toggle: CheckBox = null
var _touch_labels_label: Label = null
var _touch_labels_toggle: CheckBox = null
var _backup_save_btn: Button = null
var _restore_save_btn: Button = null
var _diag_report_btn: Button = null
var _last_backup_lbl: Label = null
var _backup_save_status_lbl: Label = null
var _thermal_guard_toggle: CheckBox = null
var _haptics_toggle: CheckBox = null
var _hud_theme_dropdown: OptionButton = null
var _renderer_dropdown: OptionButton = null
var _renderer_restart_btn: Button = null
var _flip_screen_toggle: CheckBox = null
var _check_update_btn: Button = null
var _check_update_status_lbl: Label = null
var _bug_report_btn: Button = null
var _bug_report_status_lbl: Label = null
var _quick_profile_dropdown: OptionButton = null
var _language_dropdown: OptionButton = null
var _fill_screen_label: Label = null
var _render_scale_title_label: Label = null
var _fps_custom_slider: HSlider = null
var _fps_custom_label: Label = null
var _fps_custom_row: Control = null

const QUALITY_TIER_NAMES := [
	"Ultra Qualité",
	"Qualité",
	"Équilibré",
	"Performance",
	"Ultra Performance"
]
const RETRO_RES_STEPS := [360.0, 540.0, 720.0, 0.0]

var _aa_row: Control = null
var _retro_res_row: Control = null
var _tab_scrolls: Array[ScrollContainer] = []
var _touch_scroll_id: int = -1
var _touch_scroll_start_y: float = 0.0
var _touch_scroll_last_y: float = 0.0
var _touch_scroll_dragging: bool = false
var _touch_scroll_active: ScrollContainer = null
var _slider_lock_active: bool = false
var _all_sliders: Array[HSlider] = []

const UI_ROW_TITLE_SIZE := 36
const UI_OPTION_FONT_SIZE := 26
const UI_BTN_FONT_SIZE := 22
const UI_VAL_FONT_SIZE := 26
const UI_NOTE_FONT_SIZE := 18
const TOUCH_SCROLL_DEADZONE_PX := 16.0
const CUSTOM_FPS_ID := 9999

const UI_SCALE_STEPS: = [0.5, 0.6, 0.7, 0.8, 0.9, 1.0]


func _ready():
	add_child(ui_audio_player)
	ui_audio_player.bus = "UI"
	ui_audio_player.volume_db = -8


	autosave_timer = Timer.new()
	autosave_timer.one_shot = true
	autosave_timer.timeout.connect(_on_autosave_timeout)
	add_child(autosave_timer)

	_setup_fill_screen_control()
	setup_ui_controls()
	update_ui_from_settings()
	MenuManager.register_scaled_menu($Background)
	MenuManager.register_scaled_rect($Background / MenuContainer / TabContainer)

	ui_scale_dropdown.clear()
	for s in UI_SCALE_STEPS:
		ui_scale_dropdown.add_item("%d%%" % int(round(s * 100.0)))

	var saved: float = MenuManager.settings.ui.menu_scale

	for i in UI_SCALE_STEPS.size():
		if is_equal_approx(UI_SCALE_STEPS[i], saved):
			ui_scale_dropdown.select(i)

	ui_scale_dropdown.item_selected.connect(_on_ui_scale_selected)
	_setup_accessibility_controls()

	# Envelopper General, Resolution et Accessibility APRÈS que TOUS les contrôles y ont été ajoutés !
	_wrap_tab_in_scroll($Background / MenuContainer / TabContainer / General, "GeneralScroll")
	_wrap_tab_in_scroll($Background / MenuContainer / TabContainer / Resolution, "ResolutionScroll")
	_wrap_tab_in_scroll($Background / MenuContainer / TabContainer / Accessibility, "AccessibilityScroll")
	MenuManager.apply_menu_scales()


func setup_ui_controls():

	psx_toggle.toggled.connect(_on_psx_toggled)


	graphics_preset_dropdown.clear()
	var _g_fr := LocalizationManager != null and LocalizationManager.get_locale().begins_with("fr")
	var _t_low := tr("VISUALS_LOW")
	var _t_med := tr("VISUALS_MEDIUM")
	var _t_high := tr("VISUALS_HIGH")
	if _g_fr:
		if _t_low == "Low" or _t_low == "VISUALS_LOW": _t_low = "Bas"
		if _t_med == "Medium" or _t_med == "VISUALS_MEDIUM": _t_med = "Moyen"
		if _t_high == "High" or _t_high == "VISUALS_HIGH": _t_high = "Élevé"
	graphics_preset_dropdown.add_item("Potato (CPU)", 3)
	graphics_preset_dropdown.add_item(_t_low, 0)
	graphics_preset_dropdown.add_item(_t_med, 1)
	graphics_preset_dropdown.add_item(_t_high, 2)
	graphics_preset_dropdown.item_selected.connect(_on_graphics_preset_selected)









	_populate_fps_limit_dropdown()
	fps_limit_dropdown.item_selected.connect(_on_fps_limit_selected)
	_setup_custom_fps_slider()


	resolution_dropdown.clear()
	for i in range(available_resolutions.size()):
		var res = available_resolutions[i]
		var ratio_text = get_aspect_ratio_text(res)
		resolution_dropdown.add_item(str(res.x) + " x " + str(res.y) + " (" + ratio_text + ")")

	resolution_dropdown.item_selected.connect(_on_resolution_selected)


	window_mode_dropdown.clear()
	window_mode_dropdown.add_item(tr("VISUALS_WINDOWED"))
	window_mode_dropdown.add_item(tr("VISUALS_FULLSCREEN"))
	window_mode_dropdown.add_item(tr("VISUALS_BORDERLESS_FULLSCREEN"))
	window_mode_dropdown.item_selected.connect(_on_window_mode_selected)


	fov_slider.min_value = 60.0
	fov_slider.max_value = 120.0
	fov_slider.step = 1.0
	fov_slider.custom_minimum_size.y = maxf(fov_slider.custom_minimum_size.y, 52.0)
	fov_slider.value_changed.connect(_on_fov_changed)
	_register_slider(fov_slider)


	brightness_slider.min_value = 0.5
	brightness_slider.max_value = 2.0
	brightness_slider.step = 0.01
	brightness_slider.custom_minimum_size.y = maxf(brightness_slider.custom_minimum_size.y, 52.0)
	brightness_slider.value_changed.connect(_on_brightness_changed)
	_register_slider(brightness_slider)


	for dd in [graphics_preset_dropdown, fps_limit_dropdown, resolution_dropdown, window_mode_dropdown]:
		dd.get_popup().popup_hide.connect(_on_dropdown_closed.bind(dd))


func _setup_accessibility_controls():
	var gp: Dictionary = MenuManager.settings.gameplay


	screen_shake_slider.min_value = 0.0
	screen_shake_slider.max_value = 100.0
	screen_shake_slider.step = 5.0
	screen_shake_slider.custom_minimum_size.y = maxf(screen_shake_slider.custom_minimum_size.y, 52.0)
	screen_shake_slider.value = gp.screen_shake * 100.0
	_update_shake_label()
	screen_shake_slider.value_changed.connect(_on_screen_shake_changed)
	_register_slider(screen_shake_slider)


	dynamic_fov_toggle.button_pressed = gp.dynamic_fov

	dynamic_fov_toggle.text = tr("VISUALS_ON") if gp.dynamic_fov else tr("VISUALS_OFF")
	dynamic_fov_toggle.toggled.connect(_on_dynamic_fov_toggled)


	for dd in [crouch_mode_dropdown, sprint_mode_dropdown]:
		dd.clear()
		dd.add_item(tr("VISUALS_MODE_HOLD"), 0)
		dd.add_item(tr("VISUALS_MODE_TOGGLE"), 1)

	crouch_mode_dropdown.select(1 if gp.crouch_toggle else 0)
	sprint_mode_dropdown.select(1 if gp.sprint_toggle else 0)
	crouch_mode_dropdown.item_selected.connect(_on_crouch_mode_selected)
	sprint_mode_dropdown.item_selected.connect(_on_sprint_mode_selected)


	auto_craft_toggle.button_pressed = gp.auto_craft

	auto_craft_toggle.text = tr("VISUALS_ON") if gp.auto_craft else tr("VISUALS_OFF")
	auto_craft_toggle.toggled.connect(_on_auto_craft_toggled)


	auto_rack_toggle.button_pressed = gp.auto_rack

	auto_rack_toggle.text = tr("VISUALS_ON") if gp.auto_rack else tr("VISUALS_OFF")
	auto_rack_toggle.toggled.connect(_on_auto_rack_toggled)


	autosave_dropdown.clear()
	autosave_dropdown.add_item(tr("VISUALS_OFF"), 0)
	autosave_dropdown.add_item(tr("VISUALS_EVERY_MINUTES") % 2, 120)
	autosave_dropdown.add_item(tr("VISUALS_EVERY_MINUTES") % 5, 300)
	autosave_dropdown.add_item(tr("VISUALS_EVERY_MINUTES") % 10, 600)
	_select_autosave_dropdown(gp.autosave_enabled, int(gp.autosave_interval))
	autosave_dropdown.item_selected.connect(_on_autosave_selected)


	vsync_toggle.button_pressed = PostProcessManager.vsync_enabled

	vsync_toggle.text = tr("VISUALS_ON") if PostProcessManager.vsync_enabled else tr("VISUALS_OFF")
	vsync_toggle.toggled.connect(_on_vsync_toggled)

	_setup_perf_hud_control()
	if LocalizationManager and not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)


	for dd in [crouch_mode_dropdown, sprint_mode_dropdown, autosave_dropdown]:
		dd.get_popup().popup_hide.connect(_on_dropdown_closed.bind(dd))


func _update_shake_label():
	screen_shake_label.text = "%d%%" % int(round(screen_shake_slider.value))


func _on_screen_shake_changed(value: float):
	MenuManager.settings.gameplay.screen_shake = value / 100.0
	_update_shake_label()
	_play_ui_sound(click_sound)
	MenuManager.save_settings()


func _on_dynamic_fov_toggled(pressed: bool):
	MenuManager.settings.gameplay.dynamic_fov = pressed

	dynamic_fov_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	_play_ui_sound(click_sound)
	MenuManager.save_settings()


func _on_crouch_mode_selected(index: int):
	MenuManager.settings.gameplay.crouch_toggle = (index == 1)
	_play_ui_sound(click_sound)
	MenuManager.save_settings()


func _on_sprint_mode_selected(index: int):
	MenuManager.settings.gameplay.sprint_toggle = (index == 1)
	_play_ui_sound(click_sound)
	MenuManager.save_settings()


func _on_auto_craft_toggled(pressed: bool):
	MenuManager.settings.gameplay.auto_craft = pressed

	auto_craft_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	_play_ui_sound(click_sound)
	MenuManager.save_settings()


func _on_auto_rack_toggled(pressed: bool):
	MenuManager.settings.gameplay.auto_rack = pressed

	auto_rack_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	_play_ui_sound(click_sound)
	MenuManager.save_settings()


func _select_autosave_dropdown(enabled: bool, interval: int):
	if not enabled:
		autosave_dropdown.select(0)
		return

	for i in range(autosave_dropdown.item_count):
		if autosave_dropdown.get_item_id(i) == interval:
			autosave_dropdown.select(i)
			return

	autosave_dropdown.select(2)


func _on_autosave_selected(index: int):
	var seconds = autosave_dropdown.get_item_id(index)

	if seconds == 0:
		MenuManager.settings.gameplay.autosave_enabled = false
	else:
		MenuManager.settings.gameplay.autosave_enabled = true
		MenuManager.settings.gameplay.autosave_interval = float(seconds)

	MenuManager.apply_gameplay_settings()
	_play_ui_sound(click_sound)
	MenuManager.save_settings()


func _on_vsync_toggled(pressed: bool):
	PostProcessManager.vsync_enabled = pressed
	PostProcessManager.apply_vsync()
	vsync_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	_play_ui_sound(click_sound)
	trigger_autosave()


func _setup_perf_hud_control():
	var gen_tab: VBoxContainer = $Background / MenuContainer / TabContainer / General
	if not gen_tab:
		return
	var acc_tab: VBoxContainer = get_node_or_null("Background/MenuContainer/TabContainer/Accessibility") as VBoxContainer
	var touch_parent: VBoxContainer = acc_tab if acc_tab else gen_tab
	var touch_return_btn = touch_parent.get_node_or_null("Return")

	var row := VBoxContainer.new()
	row.name = "HBoxContainerPerfHUD"
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var lbl := Label.new()
	lbl.text = LocalizationManager.tr_ui("PERF_HUD")
	_perf_hud_label = lbl
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pixel_font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	if pixel_font:
		lbl.add_theme_font_override("font", pixel_font)
	lbl.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	row.add_child(lbl)

	perf_hud_toggle = CheckBox.new()
	perf_hud_toggle.name = "CheckBox"
	perf_hud_toggle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	perf_hud_toggle.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	perf_hud_toggle.custom_minimum_size = Vector2(220, 54)
	if pixel_font:
		perf_hud_toggle.add_theme_font_override("font", pixel_font)
	perf_hud_toggle.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	perf_hud_toggle.button_pressed = PostProcessManager.show_perf_hud
	perf_hud_toggle.text = tr("VISUALS_ON") if PostProcessManager.show_perf_hud else tr("VISUALS_OFF")
	perf_hud_toggle.toggled.connect(_on_perf_hud_toggled)
	perf_hud_toggle.mouse_entered.connect(_on_mouse_entered)
	row.add_child(perf_hud_toggle)

	gen_tab.add_child(row)
	var return_btn = gen_tab.get_node_or_null("Return")
	if return_btn:
		gen_tab.move_child(row, return_btn.get_index())

	# Touch Controls Mode (Auto / ON / OFF) — regroupé dans Accessibilité (v1.4.0)
	touch_mode_dropdown = _make_option_row(touch_parent, LocalizationManager.tr_ui("TOUCH_CONTROLS"), UI_ROW_TITLE_SIZE)
	_populate_touch_dropdown()
	touch_mode_dropdown.item_selected.connect(_on_touch_mode_selected)

	# Customize Touch Layout button (v1.1.0)
	_touch_edit_btn = Button.new()
	_touch_edit_btn.name = "TouchEditLayoutButton"
	_touch_edit_btn.text = LocalizationManager.tr_ui("TOUCH_EDIT_BTN")
	_touch_edit_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_touch_edit_btn.custom_minimum_size = Vector2(440, 58)
	if pixel_font:
		_touch_edit_btn.add_theme_font_override("font", pixel_font)
	_touch_edit_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
	_touch_edit_btn.add_theme_color_override("font_color", Color(0.98, 0.78, 0.16, 1.0))
	_touch_edit_btn.pressed.connect(_on_touch_edit_pressed)
	_touch_edit_btn.mouse_entered.connect(_on_mouse_entered)
	touch_parent.add_child(_touch_edit_btn)
	if touch_return_btn:
		touch_parent.move_child(_touch_edit_btn, touch_return_btn.get_index())

	# Touch Camera Sensitivity Slider (50% -> 250%) (v1.2.0)
	var sens_row := VBoxContainer.new()
	sens_row.name = "HBoxContainerTouchSens"
	sens_row.add_theme_constant_override("separation", 8)
	_touch_sens_label = Label.new()
	_touch_sens_label.text = LocalizationManager.tr_ui("TOUCH_SENS")
	_touch_sens_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_touch_sens_label.add_theme_font_override("font", pixel_font)
	_touch_sens_label.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	sens_row.add_child(_touch_sens_label)

	var sens_hb := HBoxContainer.new()
	sens_hb.add_theme_constant_override("separation", 14)
	_touch_sens_slider = HSlider.new()
	_touch_sens_slider.min_value = 50.0
	_touch_sens_slider.max_value = 250.0
	_touch_sens_slider.step = 5.0
	_touch_sens_slider.custom_minimum_size = Vector2(280, 54)
	_touch_sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var thud := PostProcessManager.get_touch_hud()
	var init_sens: float = float(thud.get("touch_look_sens_mult")) if thud else 1.0
	_touch_sens_slider.value = round(init_sens * 100.0)
	_touch_sens_slider.value_changed.connect(_on_touch_sens_changed)
	_register_slider(_touch_sens_slider)
	sens_hb.add_child(_touch_sens_slider)

	_touch_sens_val_lbl = Label.new()
	if pixel_font:
		_touch_sens_val_lbl.add_theme_font_override("font", pixel_font)
	_touch_sens_val_lbl.add_theme_font_size_override("font_size", UI_VAL_FONT_SIZE)
	_touch_sens_val_lbl.custom_minimum_size = Vector2(110, 0)
	_touch_sens_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_touch_sens_val_lbl.text = "%d%%" % int(round(_touch_sens_slider.value))
	sens_hb.add_child(_touch_sens_val_lbl)
	sens_row.add_child(sens_hb)
	touch_parent.add_child(sens_row)
	if touch_return_btn:
		touch_parent.move_child(sens_row, touch_return_btn.get_index())

	# Touch Invert Y-Axis Toggle (directly paired with Touch Camera Sensitivity!) (v1.2.2)
	var inv_row := VBoxContainer.new()
	inv_row.name = "HBoxContainerTouchInvertY"
	inv_row.add_theme_constant_override("separation", 8)
	_touch_invert_y_label = Label.new()
	_touch_invert_y_label.text = LocalizationManager.tr_ui("TOUCH_INVERT_Y")
	_touch_invert_y_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_touch_invert_y_label.add_theme_font_override("font", pixel_font)
	_touch_invert_y_label.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	inv_row.add_child(_touch_invert_y_label)

	_touch_invert_y_toggle = CheckBox.new()
	_touch_invert_y_toggle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_touch_invert_y_toggle.custom_minimum_size = Vector2(220, 54)
	if pixel_font:
		_touch_invert_y_toggle.add_theme_font_override("font", pixel_font)
	_touch_invert_y_toggle.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	var init_inv_y: bool = bool(thud.get("touch_invert_y")) if thud else false
	_touch_invert_y_toggle.button_pressed = init_inv_y
	_touch_invert_y_toggle.text = tr("VISUALS_ON") if init_inv_y else tr("VISUALS_OFF")
	_touch_invert_y_toggle.toggled.connect(_on_touch_invert_y_toggled)
	_touch_invert_y_toggle.mouse_entered.connect(_on_mouse_entered)
	inv_row.add_child(_touch_invert_y_toggle)
	touch_parent.add_child(inv_row)
	if touch_return_btn:
		touch_parent.move_child(inv_row, touch_return_btn.get_index())

	# Touch Haptics Toggle (v1.2.0)
	var hap_row := VBoxContainer.new()
	hap_row.name = "HBoxContainerTouchHaptics"
	hap_row.add_theme_constant_override("separation", 8)
	_touch_haptics_label = Label.new()
	_touch_haptics_label.text = LocalizationManager.tr_ui("TOUCH_HAPTICS")
	_touch_haptics_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_touch_haptics_label.add_theme_font_override("font", pixel_font)
	_touch_haptics_label.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	hap_row.add_child(_touch_haptics_label)

	_touch_haptics_toggle = CheckBox.new()
	_touch_haptics_toggle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_touch_haptics_toggle.custom_minimum_size = Vector2(220, 54)
	if pixel_font:
		_touch_haptics_toggle.add_theme_font_override("font", pixel_font)
	_touch_haptics_toggle.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	var init_hap: bool = bool(thud.get("haptics_enabled")) if thud else true
	_touch_haptics_toggle.button_pressed = init_hap
	_touch_haptics_toggle.text = tr("VISUALS_ON") if init_hap else tr("VISUALS_OFF")
	_touch_haptics_toggle.toggled.connect(_on_touch_haptics_toggled)
	_touch_haptics_toggle.mouse_entered.connect(_on_mouse_entered)
	hap_row.add_child(_touch_haptics_toggle)
	touch_parent.add_child(hap_row)
	if touch_return_btn:
		touch_parent.move_child(hap_row, touch_return_btn.get_index())

	# Touch Button Text Labels Toggle (v1.2.2)
	var lbl_row := VBoxContainer.new()
	lbl_row.name = "HBoxContainerTouchLabels"
	lbl_row.add_theme_constant_override("separation", 8)
	_touch_labels_label = Label.new()
	_touch_labels_label.text = LocalizationManager.tr_ui("TOUCH_LABELS")
	_touch_labels_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_touch_labels_label.add_theme_font_override("font", pixel_font)
	_touch_labels_label.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	lbl_row.add_child(_touch_labels_label)

	_touch_labels_toggle = CheckBox.new()
	_touch_labels_toggle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_touch_labels_toggle.custom_minimum_size = Vector2(220, 54)
	if pixel_font:
		_touch_labels_toggle.add_theme_font_override("font", pixel_font)
	_touch_labels_toggle.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	var init_lbls: bool = bool(thud.get("touch_show_labels")) if thud else true
	_touch_labels_toggle.button_pressed = init_lbls
	_touch_labels_toggle.text = tr("VISUALS_ON") if init_lbls else tr("VISUALS_OFF")
	_touch_labels_toggle.toggled.connect(_on_touch_labels_toggled)
	_touch_labels_toggle.mouse_entered.connect(_on_mouse_entered)
	lbl_row.add_child(_touch_labels_toggle)
	touch_parent.add_child(lbl_row)
	if touch_return_btn:
		touch_parent.move_child(lbl_row, touch_return_btn.get_index())

	# Perf HUD Quick Position Preset (anti-notch / punch-hole) (v1.2.2)
	_perf_hud_pos_dropdown = _make_option_row(gen_tab, LocalizationManager.tr_ui("PERF_HUD_POS"), UI_ROW_TITLE_SIZE)
	_populate_perf_hud_pos_dropdown()
	_perf_hud_pos_dropdown.item_selected.connect(_on_perf_hud_pos_selected)

	# Export Save Backup button (v1.2.2)
	var bak_box := VBoxContainer.new()
	bak_box.name = "SaveBackupBox"
	bak_box.add_theme_constant_override("separation", 8)
	_backup_save_btn = Button.new()
	_backup_save_btn.name = "BackupSaveButton"
	_backup_save_btn.text = LocalizationManager.tr_ui("BACKUP_SAVE_BTN")
	_backup_save_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_backup_save_btn.custom_minimum_size = Vector2(440, 58)
	if pixel_font:
		_backup_save_btn.add_theme_font_override("font", pixel_font)
	_backup_save_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
	_backup_save_btn.add_theme_color_override("font_color", Color(0.98, 0.78, 0.22, 1.0))
	_backup_save_btn.pressed.connect(_on_backup_save_pressed)
	_backup_save_btn.mouse_entered.connect(_on_mouse_entered)
	bak_box.add_child(_backup_save_btn)

	# 1-Click Restore Latest Backup (v1.3.3)
	_restore_save_btn = Button.new()
	_restore_save_btn.name = "RestoreSaveButton"
	var _rs_t := LocalizationManager.tr_ui("RESTORE_SAVE_BTN") if LocalizationManager else "RESTORE_SAVE_BTN"
	_restore_save_btn.text = _rs_t if _rs_t != "RESTORE_SAVE_BTN" else ("Restaurer sauvegarde" if (LocalizationManager and LocalizationManager.get_locale() == "fr") else "Restore Latest Backup")
	_restore_save_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_restore_save_btn.custom_minimum_size = Vector2(440, 58)
	if pixel_font:
		_restore_save_btn.add_theme_font_override("font", pixel_font)
	_restore_save_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
	_restore_save_btn.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0, 1.0))
	_restore_save_btn.pressed.connect(_on_restore_save_pressed)
	_restore_save_btn.mouse_entered.connect(_on_mouse_entered)
	bak_box.add_child(_restore_save_btn)

	# 1-Tap Copy Diagnostic Report (GitHub Issues helper)
	_diag_report_btn = Button.new()
	_diag_report_btn.name = "DiagReportButton"
	var _diag_i18n := {
		"en": "Copy Diagnostic Report", "fr": "Copier rapport diagnostic", "es": "Copiar informe diagnóstico",
		"de": "Diagnosebericht kopieren", "pt-br": "Copiar relatório diagnóstico", "pl": "Kopiuj raport diagnostyczny",
		"ru": "Копировать отчёт", "cn": "复制诊断报告", "jp": "診断レポートをコピー", "ko": "진단 보고서 복사",
	}
	var _dloc := LocalizationManager.get_locale() if LocalizationManager else "en"
	_diag_report_btn.text = String(_diag_i18n.get(_dloc, "Copy Diagnostic Report"))
	_diag_report_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_diag_report_btn.custom_minimum_size = Vector2(440, 58)
	if pixel_font:
		_diag_report_btn.add_theme_font_override("font", pixel_font)
	_diag_report_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
	_diag_report_btn.add_theme_color_override("font_color", Color(0.55, 0.96, 0.45, 1.0))
	_diag_report_btn.pressed.connect(_on_copy_diag_report_pressed)
	_diag_report_btn.mouse_entered.connect(_on_mouse_entered)
	bak_box.add_child(_diag_report_btn)

	# Thermal Guard (Auto Cool — OFF par défaut !)
	var tg_row := VBoxContainer.new()
	tg_row.name = "HBoxContainerThermalGuard"
	var tg_lbl := Label.new()
	var _tg_t := LocalizationManager.tr_ui("THERMAL_GUARD") if LocalizationManager else "THERMAL_GUARD"
	tg_lbl.text = _tg_t if _tg_t != "THERMAL_GUARD" else ("Anti-chauffe (Thermal Guard)" if (LocalizationManager and LocalizationManager.get_locale() == "fr") else "Thermal Guard (Auto Cool)")
	tg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		tg_lbl.add_theme_font_override("font", pixel_font)
	tg_lbl.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	tg_row.add_child(tg_lbl)
	_thermal_guard_toggle = CheckBox.new()
	_thermal_guard_toggle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_thermal_guard_toggle.custom_minimum_size = Vector2(220, 54)
	if pixel_font:
		_thermal_guard_toggle.add_theme_font_override("font", pixel_font)
	_thermal_guard_toggle.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	_thermal_guard_toggle.button_pressed = PostProcessManager.thermal_guard_enabled if PostProcessManager else false
	_thermal_guard_toggle.text = tr("VISUALS_ON") if _thermal_guard_toggle.button_pressed else tr("VISUALS_OFF")
	_thermal_guard_toggle.toggled.connect(func(p: bool):
		_play_ui_sound(click_sound)
		if PostProcessManager:
			PostProcessManager.thermal_guard_enabled = p
			PostProcessManager.save_graphics_settings()
		_thermal_guard_toggle.text = tr("VISUALS_ON") if p else tr("VISUALS_OFF"))
	tg_row.add_child(_thermal_guard_toggle)
	gen_tab.add_child(tg_row)
	if return_btn:
		gen_tab.move_child(tg_row, return_btn.get_index())

	# Android Haptic Feedback (Vibrations) toggle + HUD/Terminal Color Theme selector (v1.7.0)
	var _vloc := LocalizationManager.get_locale() if LocalizationManager else "en"
	var _vbase := _vloc.split("-")[0].split("_")[0]
	if OS.has_feature("android"):
		var hap_titles := {
			"en": "📳 Haptic Vibrations", "fr": "📳 Vibrations haptiques", "es": "📳 Vibraciones hápticas",
			"de": "📳 Haptisches Feedback", "pt-br": "📳 Vibração háptica", "pl": "📳 Wibracje haptyczne",
			"ru": "📳 Виброотклик", "cn": "📳 触觉振动", "jp": "📳 触覚フィードバック", "ko": "📳 햅틱 진동"
		}
		var hap_row := HBoxContainer.new()
		hap_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hap_row.alignment = BoxContainer.ALIGNMENT_CENTER
		hap_row.add_theme_constant_override("separation", 18)
		var hap_lbl := Label.new()
		hap_lbl.text = String(hap_titles.get(_vloc, hap_titles.get(_vbase, hap_titles["en"])))
		if pixel_font:
			hap_lbl.add_theme_font_override("font", pixel_font)
		hap_lbl.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
		hap_row.add_child(hap_lbl)
		_haptics_toggle = CheckBox.new()
		_haptics_toggle.custom_minimum_size = Vector2(220, 54)
		if pixel_font:
			_haptics_toggle.add_theme_font_override("font", pixel_font)
		_haptics_toggle.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
		_haptics_toggle.button_pressed = bool(PostProcessManager.get("haptics_enabled")) if (PostProcessManager and "haptics_enabled" in PostProcessManager) else true
		_haptics_toggle.text = tr("VISUALS_ON") if _haptics_toggle.button_pressed else tr("VISUALS_OFF")
		_haptics_toggle.toggled.connect(func(p: bool):
			_play_ui_sound(click_sound)
			if PostProcessManager and "haptics_enabled" in PostProcessManager:
				PostProcessManager.set("haptics_enabled", p)
				PostProcessManager.save_graphics_settings()
				if p and PostProcessManager.has_method("vibrate_ui"):
					PostProcessManager.vibrate_ui(22)
			_haptics_toggle.text = tr("VISUALS_ON") if p else tr("VISUALS_OFF"))
		hap_row.add_child(_haptics_toggle)
		gen_tab.add_child(hap_row)
		if return_btn:
			gen_tab.move_child(hap_row, return_btn.get_index())

	var th_titles := {
		"en": "🎨 HUD / Terminal Theme", "fr": "🎨 Thème HUD / Terminal", "es": "🎨 Tema HUD / Terminal",
		"de": "🎨 HUD / Terminal-Design", "pt-br": "🎨 Tema HUD / Terminal", "pl": "🎨 Motyw HUD / Terminala",
		"ru": "🎨 Тема HUD / Терминала", "cn": "🎨 HUD / 终端主题", "jp": "🎨 HUD / ターミナルテーマ", "ko": "🎨 HUD / 터미널 테마"
	}
	var th_names_map := {
		"fr": ["Jaune P.I.T.T.", "Vert CRT", "Cyan Industriel", "Rouge Alerte"],
		"es": ["Amarillo P.I.T.T.", "Verde CRT", "Cian Industrial", "Rojo Alerta"],
		"de": ["P.I.T.T. Gelb", "CRT Grün", "Industrie-Cyan", "Alarm-Rot"],
		"pt-br": ["Amarelo P.I.T.T.", "Verde CRT", "Ciano Industrial", "Vermelho Alerta"],
		"pl": ["Żółty P.I.T.T.", "Zielony CRT", "Cyjan", "Czerwony Alarm"],
		"ru": ["Жёлтый P.I.T.T.", "Зелёный CRT", "Циан", "Красный"],
		"cn": ["P.I.T.T. 黄", "CRT 绿", "工业青", "警戒红"],
		"jp": ["P.I.T.T. イエロー", "CRT グリーン", "シアン", "レッド"],
		"ko": ["P.I.T.T. 옐로우", "CRT 그린", "시안", "레드"],
	}
	var th_names: Array = th_names_map.get(_vloc, th_names_map.get(_vbase, ["P.I.T.T. Yellow", "CRT Green", "Industrial Cyan", "Alert Red"]))
	var th_row := HBoxContainer.new()
	th_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th_row.alignment = BoxContainer.ALIGNMENT_CENTER
	th_row.add_theme_constant_override("separation", 18)
	var th_lbl := Label.new()
	th_lbl.text = String(th_titles.get(_vloc, th_titles.get(_vbase, th_titles["en"])))
	if pixel_font:
		th_lbl.add_theme_font_override("font", pixel_font)
	th_lbl.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	th_row.add_child(th_lbl)
	_hud_theme_dropdown = OptionButton.new()
	_hud_theme_dropdown.custom_minimum_size = Vector2(280, 54)
	if pixel_font:
		_hud_theme_dropdown.add_theme_font_override("font", pixel_font)
	_hud_theme_dropdown.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	for tn in th_names:
		_hud_theme_dropdown.add_item(String(tn))
	_hud_theme_dropdown.selected = int(PostProcessManager.get("hud_theme_index")) if (PostProcessManager and "hud_theme_index" in PostProcessManager) else 0
	_hud_theme_dropdown.item_selected.connect(func(idx: int):
		_play_ui_sound(click_sound)
		if PostProcessManager and PostProcessManager.has_method("set_hud_theme"):
			PostProcessManager.set_hud_theme(idx)
			if PostProcessManager.has_method("vibrate_ui"):
				PostProcessManager.vibrate_ui(16))
	th_row.add_child(_hud_theme_dropdown)
	gen_tab.add_child(th_row)
	if return_btn:
		gen_tab.move_child(th_row, return_btn.get_index())

	# Graphics Renderer Selector (Auto / Vulkan Forward+ / OpenGL ES 3 Fast) — requires restart on Android
	if OS.has_feature("android"):
		var _rloc := LocalizationManager.get_locale() if LocalizationManager else "en"
		var _r_title := "Moteur de rendu" if _rloc.begins_with("fr") else ("Motor Gráfico" if _rloc.begins_with("es") else "Graphics Renderer")
		_renderer_dropdown = _make_option_row(gen_tab, _r_title, UI_ROW_TITLE_SIZE)
		_renderer_dropdown.add_item("Auto", 0)
		_renderer_dropdown.add_item("Vulkan (Forward+)", 1)
		_renderer_dropdown.add_item("OpenGL ES 3 (" + ("Rapide" if _rloc.begins_with("fr") else ("Rápido" if _rloc.begins_with("es") else "Fast")) + ")", 2)
		var cur_rm := PostProcessManager.get_gpu_compat_mode() if (PostProcessManager and PostProcessManager.has_method("get_gpu_compat_mode")) else "auto"
		_renderer_dropdown.select(1 if cur_rm == "vulkan" else (2 if cur_rm == "opengl3" else 0))
		_renderer_dropdown.item_selected.connect(func(idx: int):
			_play_ui_sound(click_sound)
			var m := "vulkan" if idx == 1 else ("opengl3" if idx == 2 else "auto")
			if PostProcessManager and PostProcessManager.has_method("set_gpu_compat_mode"):
				PostProcessManager.set_gpu_compat_mode(m)
			if _renderer_restart_btn:
				_renderer_restart_btn.visible = true)
		_renderer_restart_btn = Button.new()
		_renderer_restart_btn.name = "RestartRendererButton"
		_renderer_restart_btn.text = LocalizationManager.tr_ui("FG_RESTART_BTN") if LocalizationManager else "Restart Now"
		_renderer_restart_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_renderer_restart_btn.custom_minimum_size = Vector2(440, 54)
		if pixel_font:
			_renderer_restart_btn.add_theme_font_override("font", pixel_font)
		_renderer_restart_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
		_renderer_restart_btn.add_theme_color_override("font_color", Color(0.25, 0.95, 1.0, 1.0))
		_renderer_restart_btn.visible = false
		_renderer_restart_btn.pressed.connect(_on_lsfg_restart_pressed)
		gen_tab.add_child(_renderer_restart_btn)
		if return_btn:
			gen_tab.move_child(_renderer_restart_btn, return_btn.get_index())

	# Flip Screen 180° (Landscape reverse pour câble USB-C)
	var fl_row := VBoxContainer.new()
	fl_row.name = "HBoxContainerFlipScreen"
	var fl_lbl := Label.new()
	var _fl_t := LocalizationManager.tr_ui("FLIP_SCREEN_180") if LocalizationManager else "FLIP_SCREEN_180"
	fl_lbl.text = _fl_t if _fl_t != "FLIP_SCREEN_180" else ("Inverser l'écran (180°)" if (LocalizationManager and LocalizationManager.get_locale() == "fr") else "Flip Screen 180°")
	fl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		fl_lbl.add_theme_font_override("font", pixel_font)
	fl_lbl.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	fl_row.add_child(fl_lbl)
	_flip_screen_toggle = CheckBox.new()
	_flip_screen_toggle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_flip_screen_toggle.custom_minimum_size = Vector2(220, 54)
	if pixel_font:
		_flip_screen_toggle.add_theme_font_override("font", pixel_font)
	_flip_screen_toggle.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	_flip_screen_toggle.button_pressed = PostProcessManager.flip_screen_180 if PostProcessManager else false
	_flip_screen_toggle.text = tr("VISUALS_ON") if _flip_screen_toggle.button_pressed else tr("VISUALS_OFF")
	_flip_screen_toggle.toggled.connect(func(p: bool):
		_play_ui_sound(click_sound)
		if PostProcessManager:
			PostProcessManager.flip_screen_180 = p
			PostProcessManager.apply_screen_flip()
			PostProcessManager.save_graphics_settings()
		_flip_screen_toggle.text = tr("VISUALS_ON") if p else tr("VISUALS_OFF"))
	fl_row.add_child(_flip_screen_toggle)
	touch_parent.add_child(fl_row)
	if touch_return_btn:
		touch_parent.move_child(fl_row, touch_return_btn.get_index())

	_last_backup_lbl = Label.new()
	_last_backup_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_last_backup_lbl.add_theme_font_override("font", pixel_font)
	_last_backup_lbl.add_theme_font_size_override("font_size", UI_NOTE_FONT_SIZE)
	_last_backup_lbl.add_theme_color_override("font_color", Color(0.74, 0.78, 0.84, 0.92))
	bak_box.add_child(_last_backup_lbl)
	_refresh_last_backup_label()

	_backup_save_status_lbl = Label.new()
	_backup_save_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_backup_save_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if pixel_font:
		_backup_save_status_lbl.add_theme_font_override("font", pixel_font)
	_backup_save_status_lbl.add_theme_font_size_override("font_size", UI_NOTE_FONT_SIZE)
	_backup_save_status_lbl.add_theme_color_override("font_color", Color(0.25, 0.96, 0.50, 1.0))
	_backup_save_status_lbl.visible = false
	bak_box.add_child(_backup_save_status_lbl)
	gen_tab.add_child(bak_box)
	if return_btn:
		gen_tab.move_child(bak_box, return_btn.get_index())

	# Manual Check for Updates + Version display (v1.2.0)
	var upd_box := VBoxContainer.new()
	upd_box.name = "CheckUpdateBox"
	upd_box.add_theme_constant_override("separation", 8)
	_check_update_btn = Button.new()
	_check_update_btn.name = "CheckUpdateButton"
	var cur_v: String = UpdateChecker.get_effective_version()
	_check_update_btn.text = "%s (v%s)" % [LocalizationManager.tr_ui("CHECK_UPDATE_BTN"), cur_v]
	_check_update_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_check_update_btn.custom_minimum_size = Vector2(440, 58)
	if pixel_font:
		_check_update_btn.add_theme_font_override("font", pixel_font)
	_check_update_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
	_check_update_btn.add_theme_color_override("font_color", Color(0.25, 0.96, 0.55, 1.0))
	_check_update_btn.pressed.connect(_on_check_update_pressed)
	_check_update_btn.mouse_entered.connect(_on_mouse_entered)
	upd_box.add_child(_check_update_btn)

	_check_update_status_lbl = Label.new()
	_check_update_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_check_update_status_lbl.add_theme_font_override("font", pixel_font)
	_check_update_status_lbl.add_theme_font_size_override("font_size", UI_NOTE_FONT_SIZE)
	_check_update_status_lbl.add_theme_color_override("font_color", Color(0.98, 0.80, 0.22, 1.0))
	_check_update_status_lbl.visible = false
	upd_box.add_child(_check_update_status_lbl)
	gen_tab.add_child(upd_box)
	if return_btn:
		gen_tab.move_child(upd_box, return_btn.get_index())

	# Language selector retiré de Général en v1.4.0 (déjà accessible directement dans le menu Options !)

	# Export Bug Report button + confirmation toast (v1.1.0)
	var bug_box := VBoxContainer.new()
	bug_box.name = "BugReportBox"
	bug_box.add_theme_constant_override("separation", 8)
	_bug_report_btn = Button.new()
	_bug_report_btn.name = "ExportBugReportButton"
	_bug_report_btn.text = LocalizationManager.tr_ui("BUG_REPORT_BTN")
	_bug_report_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bug_report_btn.custom_minimum_size = Vector2(440, 58)
	if pixel_font:
		_bug_report_btn.add_theme_font_override("font", pixel_font)
	_bug_report_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
	_bug_report_btn.add_theme_color_override("font_color", Color(0.35, 0.88, 1.0, 1.0))
	_bug_report_btn.pressed.connect(_on_export_bug_report_pressed)
	_bug_report_btn.mouse_entered.connect(_on_mouse_entered)
	bug_box.add_child(_bug_report_btn)

	_bug_report_status_lbl = Label.new()
	_bug_report_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_bug_report_status_lbl.add_theme_font_override("font", pixel_font)
	_bug_report_status_lbl.add_theme_font_size_override("font_size", UI_NOTE_FONT_SIZE)
	_bug_report_status_lbl.add_theme_color_override("font_color", Color(0.25, 0.96, 0.50, 1.0))
	_bug_report_status_lbl.visible = false
	bug_box.add_child(_bug_report_status_lbl)

	gen_tab.add_child(bug_box)
	if return_btn:
		gen_tab.move_child(bug_box, return_btn.get_index())


func _populate_touch_dropdown() -> void :
	if touch_mode_dropdown == null:
		return
	touch_mode_dropdown.clear()
	touch_mode_dropdown.add_item(LocalizationManager.tr_ui("TOUCH_AUTO"), 0)
	touch_mode_dropdown.add_item(tr("VISUALS_ON"), 1)
	touch_mode_dropdown.add_item(tr("VISUALS_OFF"), 2)
	touch_mode_dropdown.select(clampi(PostProcessManager.touch_controls_mode, 0, 2))


func _on_visuals_language_selected(index: int) -> void :
	if index >= 0 and index < LocalizationManager.SUPPORTED_LOCALES.size():
		LocalizationManager.set_locale(LocalizationManager.SUPPORTED_LOCALES[index])
		var upgrade_ui = get_tree().get_first_node_in_group("UpgradeUI")
		if upgrade_ui and upgrade_ui.has_method("update_ui"):
			upgrade_ui.update_ui()
	_play_ui_sound(click_sound)


func _on_locale_changed(_loc: String) -> void :
	_retranslate_custom_ui()


func _set_row_title(dd: OptionButton, title: String) -> void :
	if dd and dd.get_parent() and dd.get_parent().get_child_count() > 0:
		var lbl := dd.get_parent().get_child(0) as Label
		if lbl:
			lbl.text = title


func _retranslate_custom_ui() -> void :
	if _perf_hud_label:
		_perf_hud_label.text = LocalizationManager.tr_ui("PERF_HUD")
	if perf_hud_toggle:
		perf_hud_toggle.text = tr("VISUALS_ON") if PostProcessManager.show_perf_hud else tr("VISUALS_OFF")
	if _fill_screen_label:
		_fill_screen_label.text = LocalizationManager.tr_ui("FILL_SCREEN")
	if fill_screen_toggle:
		fill_screen_toggle.text = tr("VISUALS_ON") if PostProcessManager.fill_screen else tr("VISUALS_OFF")
	if _render_scale_title_label:
		_render_scale_title_label.text = LocalizationManager.tr_ui("RENDER_SCALE")
	_set_row_title(touch_mode_dropdown, LocalizationManager.tr_ui("TOUCH_CONTROLS"))
	_populate_touch_dropdown()
	if _touch_edit_btn:
		_touch_edit_btn.text = LocalizationManager.tr_ui("TOUCH_EDIT_BTN")
	if _touch_sens_label:
		_touch_sens_label.text = LocalizationManager.tr_ui("TOUCH_SENS")
	if _touch_haptics_label:
		_touch_haptics_label.text = LocalizationManager.tr_ui("TOUCH_HAPTICS")
	if _touch_haptics_toggle:
		_touch_haptics_toggle.text = tr("VISUALS_ON") if _touch_haptics_toggle.button_pressed else tr("VISUALS_OFF")
	if _touch_invert_y_label:
		_touch_invert_y_label.text = LocalizationManager.tr_ui("TOUCH_INVERT_Y")
	if _touch_invert_y_toggle:
		_touch_invert_y_toggle.text = tr("VISUALS_ON") if _touch_invert_y_toggle.button_pressed else tr("VISUALS_OFF")
	if _touch_labels_label:
		_touch_labels_label.text = LocalizationManager.tr_ui("TOUCH_LABELS")
	if _touch_labels_toggle:
		_touch_labels_toggle.text = tr("VISUALS_ON") if _touch_labels_toggle.button_pressed else tr("VISUALS_OFF")
	if _perf_hud_pos_dropdown:
		_set_row_title(_perf_hud_pos_dropdown, LocalizationManager.tr_ui("PERF_HUD_POS"))
		_populate_perf_hud_pos_dropdown()
	if _backup_save_btn:
		_backup_save_btn.text = LocalizationManager.tr_ui("BACKUP_SAVE_BTN")
	if _check_update_btn:
		var cur_v: String = String(ProjectSettings.get_setting("application/config/version", "1.2.0"))
		_check_update_btn.text = "%s (v%s)" % [LocalizationManager.tr_ui("CHECK_UPDATE_BTN"), cur_v]
	if _bug_report_btn:
		_bug_report_btn.text = LocalizationManager.tr_ui("BUG_REPORT_BTN")
	_populate_fps_limit_dropdown()
	if _quick_profile_dropdown:
		_set_row_title(_quick_profile_dropdown, LocalizationManager.tr_ui("QUICK_PROFILE"))
		_populate_quick_profiles_dropdown()
	_set_row_title(_language_dropdown, LocalizationManager.tr_ui("LANGUAGE"))
	if _language_dropdown:
		var _cur_loc := LocalizationManager.get_locale().to_lower()
		var cur_loc_idx := LocalizationManager.SUPPORTED_LOCALES.find(_cur_loc)
		if cur_loc_idx < 0:
			cur_loc_idx = LocalizationManager.SUPPORTED_LOCALES.find(_cur_loc.split("_")[0])
		if cur_loc_idx >= 0:
			_language_dropdown.select(cur_loc_idx)
	_set_row_title(aa_dropdown, LocalizationManager.tr_ui("ANTIALIASING"))
	if aa_dropdown:
		aa_dropdown.clear()
		aa_dropdown.add_item(tr("VISUALS_OFF"), 0)
		aa_dropdown.add_item(LocalizationManager.tr_ui("FXAA_FAST"), 1)
		aa_dropdown.add_item("MSAA 2x", 2)
		aa_dropdown.add_item(LocalizationManager.tr_ui("MSAA_4X_HEAVY"), 3)
		aa_dropdown.select(clampi(PostProcessManager.aa_mode, 0, 3))
	_set_row_title(retro_res_dropdown, LocalizationManager.tr_ui("RETRO_RES"))
	if retro_res_dropdown:
		retro_res_dropdown.clear()
		retro_res_dropdown.add_item(LocalizationManager.tr_ui("RETRO_360"), 0)
		retro_res_dropdown.add_item(LocalizationManager.tr_ui("RETRO_540"), 1)
		retro_res_dropdown.add_item(LocalizationManager.tr_ui("RETRO_720"), 2)
		retro_res_dropdown.add_item(LocalizationManager.tr_ui("RETRO_SCALE"), 3)
		var r_idx := 2
		for i in range(RETRO_RES_STEPS.size()):
			if is_equal_approx(RETRO_RES_STEPS[i], PostProcessManager.retro_target_height):
				r_idx = i
				break
		retro_res_dropdown.select(r_idx)
	_set_row_title(upscaling_dropdown, LocalizationManager.tr_ui("UPSCALING"))
	_populate_upscaling_dropdown()
	_set_row_title(render_scale_dropdown, LocalizationManager.tr_ui("UPSCALE_MODE"))
	_populate_quality_dropdown()
	_set_row_title(lsfg_dropdown, LocalizationManager.tr_ui("FRAME_GEN"))
	if lsfg_dropdown:
		lsfg_dropdown.clear()
		lsfg_dropdown.add_item(tr("VISUALS_OFF"), 0)
		lsfg_dropdown.add_item(LocalizationManager.tr_ui("FG_X2"), 2)
		lsfg_dropdown.add_item(LocalizationManager.tr_ui("FG_X3"), 3)
		lsfg_dropdown.add_item(LocalizationManager.tr_ui("FG_X4"), 4)
		var l_idx := [0, 2, 3, 4].find(PostProcessManager.lsfg_multiplier)
		lsfg_dropdown.select(l_idx if l_idx >= 0 else 0)
	if lsfg_note_label:
		lsfg_note_label.text = (LocalizationManager.tr_ui("FG_NOTE_ON") % PostProcessManager.lsfg_multiplier) if PostProcessManager.lsfg_multiplier >= 2 else LocalizationManager.tr_ui("FG_NOTE_OFF")
	if _lsfg_dll_btn:
		_lsfg_dll_btn.text = LocalizationManager.tr_ui("FG_CHOOSE_DLL")
	if _lsfg_change_dll_btn:
		_lsfg_change_dll_btn.text = LocalizationManager.tr_ui("FG_CHANGE_DLL")
	if _lsfg_restart_btn:
		_lsfg_restart_btn.text = LocalizationManager.tr_ui("FG_RESTART_BTN")
	if _lsfg_flow_dropdown:
		_set_row_title(_lsfg_flow_dropdown, LocalizationManager.tr_ui("LSFG_FLOW"))
		_populate_lsfg_flow_dropdown()
	if _reset_gfx_btn:
		_reset_gfx_btn.text = LocalizationManager.tr_ui("RESET_GFX_BTN")
	_refresh_lsfg_dll_ui()
	_set_row_title(aniso_dropdown, LocalizationManager.tr_ui("ANISO"))
	if aniso_dropdown:
		aniso_dropdown.clear()
		aniso_dropdown.add_item(tr("VISUALS_OFF"), 0)
		aniso_dropdown.add_item("4x", 2)
		aniso_dropdown.add_item("8x", 3)
		aniso_dropdown.add_item("16x", 4)
		var a_idx := [0, 2, 3, 4].find(PostProcessManager.anisotropic_level)
		aniso_dropdown.select(a_idx if a_idx >= 0 else 3)


func _on_touch_mode_selected(index: int):
	PostProcessManager.touch_controls_mode = clampi(index, 0, 2)
	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_perf_hud_toggled(pressed: bool):
	PostProcessManager.show_perf_hud = pressed
	PostProcessManager.apply_perf_hud()
	if perf_hud_toggle:
		perf_hud_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_dropdown_closed(dropdown: OptionButton):
	if InputManager.using_gamepad and is_instance_valid(dropdown):
		dropdown.grab_focus.call_deferred()


func get_aspect_ratio_text(resolution: Vector2i) -> String:
	var gcd_value: float = gcd(resolution.x, resolution.y)
	var ratio_x = int(resolution.x / gcd_value)
	var ratio_y = int(resolution.y / gcd_value)
	return str(ratio_x) + ":" + str(ratio_y)


func gcd(a: int, b: int) -> int:
	while b != 0:
		var temp = b
		b = a % b
		a = temp

	return a


func update_ui_from_settings():
	if PostProcessManager:

		psx_enabled = PostProcessManager.psx_enabled
		psx_toggle.set_pressed_no_signal(psx_enabled)

		if psx_enabled:
			psx_toggle.text = tr("VISUALS_ON")
		else:
			psx_toggle.text = tr("VISUALS_OFF")


		match PostProcessManager.current_preset:
			"potato": graphics_preset_dropdown.selected = 0
			"low": graphics_preset_dropdown.selected = 1
			"medium": graphics_preset_dropdown.selected = 2
			"high": graphics_preset_dropdown.selected = 3


		for i in range(available_resolutions.size()):
			if available_resolutions[i] == PostProcessManager.window_size:
				resolution_dropdown.selected = i
				break


	var current_mode = DisplayServer.window_get_mode()

	match current_mode:
		DisplayServer.WINDOW_MODE_WINDOWED:
			window_mode_dropdown.selected = WindowModes.WINDOWED

		DisplayServer.WINDOW_MODE_FULLSCREEN:
			window_mode_dropdown.selected = WindowModes.FULLSCREEN

		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			window_mode_dropdown.selected = WindowModes.BORDERLESS_FULLSCREEN


	fov_slider.set_value_no_signal(PostProcessManager.fov_value)
	update_fov_label()


	brightness_slider.set_value_no_signal(PostProcessManager.brightness)
	update_brightness_label()


	_populate_fps_limit_dropdown()
	var limit = PostProcessManager.fps_limit_choice if PostProcessManager else Engine.max_fps
	var found = false

	for i in range(fps_limit_dropdown.item_count):
		if fps_limit_dropdown.get_item_id(i) == limit:
			fps_limit_dropdown.selected = i
			found = true
			break

	if not found:
		var target_id := CUSTOM_FPS_ID if limit > 0 else 0
		for i in range(fps_limit_dropdown.item_count):
			if fps_limit_dropdown.get_item_id(i) == target_id:
				fps_limit_dropdown.selected = i
				break
	var is_custom_sel: bool = fps_limit_dropdown.selected >= 0 and int(fps_limit_dropdown.get_item_id(fps_limit_dropdown.selected)) == CUSTOM_FPS_ID
	_sync_custom_fps_ui(limit, is_custom_sel)


	if fill_screen_toggle and PostProcessManager:
		fill_screen_toggle.set_pressed_no_signal(PostProcessManager.fill_screen)
		fill_screen_toggle.text = tr("VISUALS_ON") if PostProcessManager.fill_screen else tr("VISUALS_OFF")

	if render_scale_dropdown and PostProcessManager:
		_populate_quality_dropdown()
	if render_scale_slider and PostProcessManager:
		render_scale_slider.set_value_no_signal(round(PostProcessManager.render_scale * 100.0))
		_update_render_scale_label()

	if aa_dropdown and PostProcessManager:
		aa_dropdown.select(clampi(PostProcessManager.aa_mode, 0, 3))

	if upscaling_dropdown and PostProcessManager:
		var u_idx := upscaling_dropdown.get_item_index(PostProcessManager.upscaling_mode)
		upscaling_dropdown.select(u_idx if u_idx >= 0 else 0)

	if aniso_dropdown and PostProcessManager:
		var aniso_map := [0, 2, 3, 4]
		var idx := aniso_map.find(PostProcessManager.anisotropic_level)
		aniso_dropdown.select(idx if idx >= 0 else 3)

	if retro_res_dropdown and PostProcessManager:
		var r_idx := 1
		for i in range(RETRO_RES_STEPS.size()):
			if is_equal_approx(RETRO_RES_STEPS[i], PostProcessManager.retro_target_height):
				r_idx = i
				break
		retro_res_dropdown.select(r_idx)

	if lsfg_dropdown and PostProcessManager:
		var mult_map := [0, 2, 3, 4]
		var l_idx := mult_map.find(PostProcessManager.lsfg_multiplier)
		lsfg_dropdown.select(l_idx if l_idx >= 0 else 0)
	if _lsfg_flow_dropdown:
		_populate_lsfg_flow_dropdown()
	_refresh_lsfg_dll_ui()

	_refresh_upscaler_option_visibility()


func _make_option_row(parent_box: VBoxContainer, title_text: String, _font_sz: int = UI_ROW_TITLE_SIZE) -> OptionButton:
	var pixel_font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	var row := VBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)

	var lbl := Label.new()
	lbl.text = title_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		lbl.add_theme_font_override("font", pixel_font)
	lbl.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	row.add_child(lbl)

	var opt := OptionButton.new()
	opt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	opt.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	opt.custom_minimum_size = Vector2(380, 56)
	opt.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		opt.add_theme_font_override("font", pixel_font)
		opt.get_popup().add_theme_font_override("font", pixel_font)
	opt.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	opt.get_popup().add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	opt.mouse_entered.connect(_on_mouse_entered)
	opt.get_popup().popup_hide.connect(_on_dropdown_closed.bind(opt))
	row.add_child(opt)

	parent_box.add_child(row)
	var return_btn = parent_box.get_node_or_null("Return")
	if return_btn:
		parent_box.move_child(row, return_btn.get_index())
	return opt


func _setup_fill_screen_control():
	var res_tab: VBoxContainer = $Background / MenuContainer / TabContainer / Resolution
	if not res_tab:
		return

	if OS.has_feature("android"):
		var res_box = res_tab.get_node_or_null("HBoxContainerResolution")
		var win_box = res_tab.get_node_or_null("HBoxContainerWindowMode")
		if res_box:
			res_box.visible = false
		if win_box:
			win_box.visible = false

	var row: = VBoxContainer.new()
	row.name = "HBoxContainerFillScreen"
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var lbl: = Label.new()
	lbl.name = "FillScreenLabel"
	lbl.text = LocalizationManager.tr_ui("FILL_SCREEN")
	_fill_screen_label = lbl
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pixel_font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	if pixel_font:
		lbl.add_theme_font_override("font", pixel_font)
	lbl.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
	row.add_child(lbl)

	fill_screen_toggle = CheckBox.new()
	fill_screen_toggle.name = "CheckBox"
	fill_screen_toggle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fill_screen_toggle.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	fill_screen_toggle.custom_minimum_size = Vector2(220, 54)
	if pixel_font:
		fill_screen_toggle.add_theme_font_override("font", pixel_font)
	fill_screen_toggle.add_theme_font_size_override("font_size", UI_OPTION_FONT_SIZE)
	fill_screen_toggle.button_pressed = PostProcessManager.fill_screen
	fill_screen_toggle.text = tr("VISUALS_ON") if PostProcessManager.fill_screen else tr("VISUALS_OFF")
	fill_screen_toggle.toggled.connect(_on_fill_screen_toggled)
	fill_screen_toggle.mouse_entered.connect(_on_mouse_entered)
	row.add_child(fill_screen_toggle)

	res_tab.add_child(row)
	var return_btn = res_tab.get_node_or_null("Return")
	if return_btn:
		res_tab.move_child(row, return_btn.get_index())

	# Antialiasing (FXAA fast / MSAA 2x / MSAA 4x) — hidden when FSR 2.2 or SGSR v2 is active
	aa_dropdown = _make_option_row(res_tab, LocalizationManager.tr_ui("ANTIALIASING"), 52)
	_aa_row = aa_dropdown.get_parent() as Control
	aa_dropdown.add_item(tr("VISUALS_OFF"), 0)
	aa_dropdown.add_item(LocalizationManager.tr_ui("FXAA_FAST"), 1)
	aa_dropdown.add_item("MSAA 2x", 2)
	aa_dropdown.add_item(LocalizationManager.tr_ui("MSAA_4X_HEAVY"), 3)
	aa_dropdown.item_selected.connect(_on_aa_selected)

	# PostProcess tab: wrap existing items + ALL upscaling controls in a clean ScrollContainer
	var pp_tab: VBoxContainer = $Background / MenuContainer / TabContainer / PostProcess
	if pp_tab:
		var pp_scroll := ScrollContainer.new()
		pp_scroll.name = "PostProcessScroll"
		pp_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pp_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pp_scroll.custom_minimum_size = Vector2(0, 180)
		pp_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		pp_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
		pp_scroll.clip_contents = true
		pp_scroll.follow_focus = true
		_tab_scrolls.append(pp_scroll)

		var pp_content := VBoxContainer.new()
		pp_content.name = "PostProcessContent"
		pp_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pp_content.add_theme_constant_override("separation", 18)
		pp_scroll.add_child(pp_content)

		var pp_return := pp_tab.get_node_or_null("Return")
		var existing_children: Array[Node] = []
		for ch in pp_tab.get_children():
			if ch != pp_return:
				existing_children.append(ch)
		for ch in existing_children:
			ch.reparent(pp_content)

		pp_tab.add_child(pp_scroll)
		if pp_return:
			pp_tab.move_child(pp_scroll, pp_return.get_index())

		# 0. 1-Click Quick Graphics Profiles (v1.1.0)
		_quick_profile_dropdown = _make_option_row(pp_content, LocalizationManager.tr_ui("QUICK_PROFILE"), 42)
		_populate_quick_profiles_dropdown()
		_quick_profile_dropdown.item_selected.connect(_on_quick_profile_selected)
		pp_content.move_child(_quick_profile_dropdown.get_parent(), 0)

		retro_res_dropdown = _make_option_row(pp_content, LocalizationManager.tr_ui("RETRO_RES"), 40)
		_retro_res_row = retro_res_dropdown.get_parent() as Control
		retro_res_dropdown.add_item(LocalizationManager.tr_ui("RETRO_360"), 0)
		retro_res_dropdown.add_item(LocalizationManager.tr_ui("RETRO_540"), 1)
		retro_res_dropdown.add_item(LocalizationManager.tr_ui("RETRO_720"), 2)
		retro_res_dropdown.add_item(LocalizationManager.tr_ui("RETRO_SCALE"), 3)
		retro_res_dropdown.item_selected.connect(_on_retro_res_selected)

		# Unified Upscaling Block on ONE page:
		# 1. Sharpness / Upscaling (hides Vulkan-only FSR 1.0 / FSR 2.2 / SGSR v2 when in OpenGL ES 3!)
		upscaling_dropdown = _make_option_row(pp_content, LocalizationManager.tr_ui("UPSCALING"), 42)
		_populate_upscaling_dropdown()
		upscaling_dropdown.item_selected.connect(_on_upscaling_selected)

		# 2. Upscaling Mode (Ultra Quality -> Ultra Performance + Custom)
		render_scale_dropdown = _make_option_row(pp_content, LocalizationManager.tr_ui("UPSCALE_MODE"), 42)
		_populate_quality_dropdown()
		render_scale_dropdown.item_selected.connect(_on_render_scale_selected)

		# 3. Render Scale (interactive slider 33% -> 100%, auto-synced with Upscaling Mode)
		var scale_row := VBoxContainer.new()
		scale_row.name = "HBoxContainerRenderScaleSlider"
		var scale_lbl := Label.new()
		scale_lbl.text = LocalizationManager.tr_ui("RENDER_SCALE")
		_render_scale_title_label = scale_lbl
		scale_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if pixel_font:
			scale_lbl.add_theme_font_override("font", pixel_font)
		scale_lbl.add_theme_font_size_override("font_size", UI_ROW_TITLE_SIZE)
		scale_row.add_child(scale_lbl)

		var slider_hbox := HBoxContainer.new()
		slider_hbox.add_theme_constant_override("separation", 16)
		render_scale_slider = HSlider.new()
		render_scale_slider.min_value = 33.0
		render_scale_slider.max_value = 100.0
		render_scale_slider.step = 1.0
		render_scale_slider.custom_minimum_size = Vector2(280, 54)
		render_scale_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		render_scale_slider.value = round(PostProcessManager.render_scale * 100.0)
		render_scale_slider.value_changed.connect(_on_render_scale_slider_changed)
		_register_slider(render_scale_slider)
		slider_hbox.add_child(render_scale_slider)

		render_scale_value_label = Label.new()
		if pixel_font:
			render_scale_value_label.add_theme_font_override("font", pixel_font)
		render_scale_value_label.add_theme_font_size_override("font_size", UI_VAL_FONT_SIZE)
		render_scale_value_label.custom_minimum_size = Vector2(110, 0)
		render_scale_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slider_hbox.add_child(render_scale_value_label)
		scale_row.add_child(slider_hbox)
		pp_content.add_child(scale_row)
		_update_render_scale_label()

		# 4. Frame Generation (Standalone Lossless Scaling LSFG 3.1 — user-supplied Lossless.dll)
		lsfg_dropdown = _make_option_row(pp_content, LocalizationManager.tr_ui("FRAME_GEN"), 40)
		lsfg_dropdown.add_item(tr("VISUALS_OFF"), 0)
		lsfg_dropdown.add_item(LocalizationManager.tr_ui("FG_X2"), 2)
		lsfg_dropdown.add_item(LocalizationManager.tr_ui("FG_X3"), 3)
		lsfg_dropdown.add_item(LocalizationManager.tr_ui("FG_X4"), 4)
		lsfg_dropdown.item_selected.connect(_on_lsfg_selected)

		var lsfg_row := lsfg_dropdown.get_parent() as VBoxContainer
		_lsfg_dll_btn = Button.new()
		_lsfg_dll_btn.name = "ChooseLsfgDllButton"
		_lsfg_dll_btn.text = LocalizationManager.tr_ui("FG_CHOOSE_DLL")
		_lsfg_dll_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_lsfg_dll_btn.custom_minimum_size = Vector2(440, 58)
		if pixel_font:
			_lsfg_dll_btn.add_theme_font_override("font", pixel_font)
		_lsfg_dll_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
		_lsfg_dll_btn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
		_lsfg_dll_btn.pressed.connect(_on_choose_lsfg_dll_pressed)
		_lsfg_dll_btn.mouse_entered.connect(_on_mouse_entered)
		if lsfg_row:
			lsfg_row.add_child(_lsfg_dll_btn)

		_lsfg_change_dll_btn = Button.new()
		_lsfg_change_dll_btn.name = "ChangeLsfgDllButton"
		_lsfg_change_dll_btn.text = LocalizationManager.tr_ui("FG_CHANGE_DLL")
		_lsfg_change_dll_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_lsfg_change_dll_btn.custom_minimum_size = Vector2(360, 48)
		if pixel_font:
			_lsfg_change_dll_btn.add_theme_font_override("font", pixel_font)
		_lsfg_change_dll_btn.add_theme_font_size_override("font_size", UI_NOTE_FONT_SIZE)
		_lsfg_change_dll_btn.add_theme_color_override("font_color", Color(0.82, 0.82, 0.82, 0.92))
		_lsfg_change_dll_btn.pressed.connect(_on_choose_lsfg_dll_pressed)
		_lsfg_change_dll_btn.mouse_entered.connect(_on_mouse_entered)
		if lsfg_row:
			lsfg_row.add_child(_lsfg_change_dll_btn)

		lsfg_note_label = Label.new()
		lsfg_note_label.text = (LocalizationManager.tr_ui("FG_NOTE_ON") % PostProcessManager.lsfg_multiplier) if PostProcessManager.lsfg_multiplier >= 2 else LocalizationManager.tr_ui("FG_NOTE_OFF")
		lsfg_note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if pixel_font:
			lsfg_note_label.add_theme_font_override("font", pixel_font)
		lsfg_note_label.add_theme_font_size_override("font_size", UI_NOTE_FONT_SIZE)
		lsfg_note_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28, 0.9))
		lsfg_note_label.visible = PostProcessManager.lsfg_multiplier >= 2
		pp_content.add_child(lsfg_note_label)

		_lsfg_restart_btn = Button.new()
		_lsfg_restart_btn.name = "RestartLsfgButton"
		_lsfg_restart_btn.text = LocalizationManager.tr_ui("FG_RESTART_BTN")
		_lsfg_restart_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_lsfg_restart_btn.custom_minimum_size = Vector2(440, 58)
		if pixel_font:
			_lsfg_restart_btn.add_theme_font_override("font", pixel_font)
		_lsfg_restart_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
		_lsfg_restart_btn.add_theme_color_override("font_color", Color(0.25, 0.95, 1.0, 1.0))
		_lsfg_restart_btn.visible = false
		_lsfg_restart_btn.pressed.connect(_on_lsfg_restart_pressed)
		_lsfg_restart_btn.mouse_entered.connect(_on_mouse_entered)
		pp_content.add_child(_lsfg_restart_btn)

		# 4b. LSFG Flow Scale (50% / 65% / 75% / 100%) — reduces GPU temp!
		_lsfg_flow_dropdown = _make_option_row(pp_content, LocalizationManager.tr_ui("LSFG_FLOW"), UI_ROW_TITLE_SIZE)
		_lsfg_flow_row = _lsfg_flow_dropdown.get_parent() as Control
		_populate_lsfg_flow_dropdown()
		_lsfg_flow_dropdown.item_selected.connect(_on_lsfg_flow_selected)
		_refresh_lsfg_dll_ui()

		# 5. Anisotropic Filtering
		aniso_dropdown = _make_option_row(pp_content, LocalizationManager.tr_ui("ANISO"), 40)
		aniso_dropdown.add_item(tr("VISUALS_OFF"), 0)
		aniso_dropdown.add_item("4x", 2)
		aniso_dropdown.add_item("8x", 3)
		aniso_dropdown.add_item("16x", 4)
		aniso_dropdown.item_selected.connect(_on_aniso_selected)

		# 6. 1-Click Reset Graphics Defaults button (v1.2.1)
		_reset_gfx_btn = Button.new()
		_reset_gfx_btn.name = "ResetGraphicsButton"
		_reset_gfx_btn.text = LocalizationManager.tr_ui("RESET_GFX_BTN")
		_reset_gfx_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_reset_gfx_btn.custom_minimum_size = Vector2(440, 58)
		if pixel_font:
			_reset_gfx_btn.add_theme_font_override("font", pixel_font)
		_reset_gfx_btn.add_theme_font_size_override("font_size", UI_BTN_FONT_SIZE)
		_reset_gfx_btn.add_theme_color_override("font_color", Color(1.0, 0.55, 0.35, 1.0))
		_reset_gfx_btn.pressed.connect(_on_reset_graphics_pressed)
		_reset_gfx_btn.mouse_entered.connect(_on_mouse_entered)
		pp_content.add_child(_reset_gfx_btn)


func _wrap_tab_in_scroll(tab_vbox: VBoxContainer, scroll_name: String) -> void :
	if tab_vbox == null or tab_vbox.get_node_or_null(scroll_name) != null:
		return
	var sc := ScrollContainer.new()
	sc.name = scroll_name
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size = Vector2(0, 180)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	sc.clip_contents = true
	sc.follow_focus = true
	var content := VBoxContainer.new()
	content.name = scroll_name + "Content"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 18)
	sc.add_child(content)
	var ret := tab_vbox.get_node_or_null("Return")
	var items: Array[Node] = []
	for ch in tab_vbox.get_children():
		if ch != ret:
			items.append(ch)
	for ch in items:
		ch.reparent(content)
		if ch is Control:
			(ch as Control).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tab_vbox.add_child(sc)
	if ret:
		tab_vbox.move_child(sc, ret.get_index())
	_tab_scrolls.append(sc)


func _get_active_scroll() -> ScrollContainer:
	for sc in _tab_scrolls:
		if is_instance_valid(sc) and sc.is_visible_in_tree():
			return sc
	return null


func _process(delta: float) -> void :
	if _lsfg_dll_polling:
		_lsfg_dll_poll_accum += delta
		if _lsfg_dll_poll_accum >= 0.25:
			_lsfg_dll_poll_accum = 0.0
			_poll_lsfg_dll_status()
	if not visible or MenuManager.current_menu != self:
		return
	# Gamepad Right Stick vertical scroll (JOY_AXIS_RIGHT_Y)
	var dev_id: int = InputManager.active_device if (InputManager and InputManager.active_device >= 0) else 0
	var ry := Input.get_joy_axis(dev_id, JOY_AXIS_RIGHT_Y)
	if absf(ry) > 0.20:
		var sc := _get_active_scroll()
		if sc:
			sc.scroll_vertical = maxi(0, sc.scroll_vertical + int(round(ry * 920.0 * delta)))


func _register_slider(s: HSlider) -> void :
	if s == null or s in _all_sliders:
		return
	_all_sliders.append(s)
	s.drag_started.connect(func():
		_slider_lock_active = true
		_touch_scroll_id = -1
		_touch_scroll_dragging = false
		_touch_scroll_active = null)
	s.drag_ended.connect(func(_changed: bool):
		_slider_lock_active = false)


func _is_point_on_slider(pos: Vector2) -> bool:
	for s in _all_sliders:
		if is_instance_valid(s) and s.is_visible_in_tree():
			var r := s.get_global_rect().grow_individual(12.0, 18.0, 12.0, 18.0)
			if r.has_point(pos):
				return true
	return false


func _input(event: InputEvent) -> void :
	if not visible or MenuManager.current_menu != self:
		return
	# Smooth finger drag vertical scrolling with 16px tap deadzone + strict slider lock!
	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			if _is_point_on_slider(ev.position):
				_slider_lock_active = true
				_touch_scroll_id = -1
				_touch_scroll_dragging = false
				_touch_scroll_active = null
				return
			var sc := _get_active_scroll()
			if sc and sc.get_global_rect().has_point(ev.position):
				_touch_scroll_id = ev.index
				_touch_scroll_start_y = ev.position.y
				_touch_scroll_last_y = ev.position.y
				_touch_scroll_dragging = false
				_touch_scroll_active = sc
		else:
			if ev.index == _touch_scroll_id:
				_touch_scroll_id = -1
				_touch_scroll_dragging = false
				_touch_scroll_active = null
			_slider_lock_active = false
	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		if _slider_lock_active:
			return
		if ev.index == _touch_scroll_id and is_instance_valid(_touch_scroll_active):
			if not _touch_scroll_dragging:
				if absf(ev.position.y - _touch_scroll_start_y) < TOUCH_SCROLL_DEADZONE_PX:
					return
				_touch_scroll_dragging = true
				_touch_scroll_last_y = ev.position.y
			var dy := ev.position.y - _touch_scroll_last_y
			_touch_scroll_last_y = ev.position.y
			if absf(dy) > 0.5:
				_touch_scroll_active.scroll_vertical = maxi(0, _touch_scroll_active.scroll_vertical - int(round(dy * 1.15)))
				get_viewport().set_input_as_handled()


func _on_fill_screen_toggled(pressed: bool):
	PostProcessManager.fill_screen = pressed
	PostProcessManager.apply_fill_screen()
	if fill_screen_toggle:
		fill_screen_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	_play_ui_sound(click_sound)
	trigger_autosave()


func _populate_quality_dropdown() -> void :
	if render_scale_dropdown == null or not PostProcessManager:
		return
	var scales: Array = PostProcessManager.get_scales_for_upscaler(PostProcessManager.upscaling_mode)
	var keys := ["Q_ULTRA_QUALITY", "Q_QUALITY", "Q_BALANCED", "Q_PERFORMANCE", "Q_ULTRA_PERF"]
	render_scale_dropdown.clear()
	for i in range(keys.size()):
		var pct: int = int(round(float(scales[i]) * 100.0))
		render_scale_dropdown.add_item("%s (%d%%)" % [LocalizationManager.tr_ui(keys[i]), pct], i)
	render_scale_dropdown.add_item(LocalizationManager.tr_ui("Q_CUSTOM"), 5)
	render_scale_dropdown.select(clampi(PostProcessManager.quality_preset_index, 0, 5))


func _update_render_scale_label() -> void :
	if render_scale_value_label and render_scale_slider:
		render_scale_value_label.text = "%d%%" % int(round(render_scale_slider.value))


func _on_render_scale_selected(index: int):
	PostProcessManager.set_quality_preset(index)
	if render_scale_slider:
		render_scale_slider.set_value_no_signal(round(PostProcessManager.render_scale * 100.0))
		_update_render_scale_label()
	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_render_scale_slider_changed(value: float):
	PostProcessManager.quality_preset_index = 5 # Personnalisé
	PostProcessManager.set_render_scale(value / 100.0)
	if render_scale_dropdown:
		render_scale_dropdown.select(5)
	_update_render_scale_label()
	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_aa_selected(index: int):
	PostProcessManager.aa_mode = clampi(index, 0, 3)
	PostProcessManager.apply_quality_extras()
	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_retro_res_selected(index: int):
	PostProcessManager.retro_target_height = RETRO_RES_STEPS[clampi(index, 0, RETRO_RES_STEPS.size() - 1)]
	PostProcessManager.apply_render_scale()
	_play_ui_sound(click_sound)
	trigger_autosave()


func _is_opengl3() -> bool:
	return RenderingServer.get_rendering_device() == null


func _populate_upscaling_dropdown() -> void :
	if upscaling_dropdown == null:
		return
	var is_gl3 := _is_opengl3()
	upscaling_dropdown.clear()
	upscaling_dropdown.add_item(LocalizationManager.tr_ui("UPSCALE_OFF"), 0)
	if not is_gl3:
		upscaling_dropdown.add_item(LocalizationManager.tr_ui("UPSCALE_FSR1"), 1)
		upscaling_dropdown.add_item(LocalizationManager.tr_ui("UPSCALE_FSR2"), 2)
	upscaling_dropdown.add_item(LocalizationManager.tr_ui("UPSCALE_SGSR1"), 3)
	if not is_gl3:
		upscaling_dropdown.add_item(LocalizationManager.tr_ui("UPSCALE_SGSR2"), 4)
	upscaling_dropdown.add_item(LocalizationManager.tr_ui("UPSCALE_NEAREST"), 5)
	var cur_mode: int = PostProcessManager.upscaling_mode if PostProcessManager else 0
	var idx := upscaling_dropdown.get_item_index(cur_mode)
	upscaling_dropdown.select(idx if idx >= 0 else 0)


func _on_upscaling_selected(index: int):
	var mode_id: int = upscaling_dropdown.get_item_id(index) if upscaling_dropdown else index
	PostProcessManager.upscaling_mode = clampi(mode_id, 0, 5)
	if PostProcessManager.upscaling_mode in [1, 2, 3, 4]:
		# Disable Retro PSX when FSR 1.0, FSR 2.2, SGSR v1, or SGSR v2 is selected
		psx_enabled = false
		if psx_toggle:
			psx_toggle.set_pressed_no_signal(false)
			psx_toggle.text = tr("VISUALS_OFF")
	PostProcessManager.set_quality_preset(PostProcessManager.quality_preset_index)
	_populate_quality_dropdown()
	if render_scale_slider:
		render_scale_slider.set_value_no_signal(round(PostProcessManager.render_scale * 100.0))
		_update_render_scale_label()
	_refresh_upscaler_option_visibility()
	_play_ui_sound(click_sound)
	trigger_autosave()


func _has_lsfg_dll() -> bool:
	if not OS.has_feature("android"):
		return true
	return FileAccess.file_exists("user://lsfg/Lossless.dll")


func _refresh_lsfg_dll_ui() -> void :
	var is_gl3 := _is_opengl3()
	var lsfg_row := lsfg_dropdown.get_parent() as Control if lsfg_dropdown else null
	if is_gl3:
		# LSFG 3.1 is a Vulkan-only layer -> hide entire Frame Generation section in OpenGL ES 3
		if lsfg_row:
			lsfg_row.visible = false
		if lsfg_note_label:
			lsfg_note_label.visible = false
		if _lsfg_restart_btn:
			_lsfg_restart_btn.visible = false
		if _lsfg_flow_row:
			_lsfg_flow_row.visible = false
		return
	if lsfg_row:
		lsfg_row.visible = true
	var has_dll := _has_lsfg_dll()
	if lsfg_dropdown:
		lsfg_dropdown.visible = has_dll
	if _lsfg_dll_btn:
		_lsfg_dll_btn.visible = not has_dll
	if _lsfg_change_dll_btn:
		_lsfg_change_dll_btn.visible = has_dll and OS.has_feature("android")
	if not has_dll and PostProcessManager and PostProcessManager.lsfg_multiplier >= 2:
		PostProcessManager.set_lsfg_multiplier(0)


func _on_choose_lsfg_dll_pressed() -> void :
	_play_ui_sound(click_sound)
	if not OS.has_feature("android"):
		return
	var st_path := "user://pitt_dll_status.txt"
	if FileAccess.file_exists(st_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(st_path))
	var f := FileAccess.open("user://pitt_zip_cmd.txt", FileAccess.WRITE)
	if f:
		f.store_string("PICK_DLL")
		f.close()
	_lsfg_dll_polling = true
	_lsfg_dll_poll_accum = 0.0
	if lsfg_note_label:
		lsfg_note_label.visible = true
		lsfg_note_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28, 0.95))
		lsfg_note_label.text = LocalizationManager.tr_ui("FG_DLL_IMPORTING")


func _poll_lsfg_dll_status() -> void :
	var st_path := "user://pitt_dll_status.txt"
	if not FileAccess.file_exists(st_path):
		return
	var state := ""
	for line in FileAccess.get_file_as_string(st_path).split("\n"):
		if line.begins_with("state="):
			state = line.substr(6).strip_edges()
			break
	if state == "" or state == "PICKING" or state == "IMPORTING":
		return
	_lsfg_dll_polling = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(st_path))
	if state == "DONE":
		_refresh_lsfg_dll_ui()
		if lsfg_note_label:
			lsfg_note_label.visible = true
			lsfg_note_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.55, 0.95))
			lsfg_note_label.text = LocalizationManager.tr_ui("FG_DLL_OK")
	elif state == "CANCELLED":
		if lsfg_note_label:
			lsfg_note_label.visible = PostProcessManager.lsfg_multiplier >= 2
			lsfg_note_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28, 0.9))
			lsfg_note_label.text = (LocalizationManager.tr_ui("FG_NOTE_ON") % PostProcessManager.lsfg_multiplier) if PostProcessManager.lsfg_multiplier >= 2 else LocalizationManager.tr_ui("FG_NOTE_OFF")
	else:
		if lsfg_note_label:
			lsfg_note_label.visible = true
			lsfg_note_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35, 0.95))
			lsfg_note_label.text = LocalizationManager.tr_ui("FG_DLL_INVALID")


func _on_lsfg_restart_pressed() -> void :
	_play_ui_sound(click_sound)
	save_graphics_settings()
	if OS.has_feature("android"):
		var f := FileAccess.open("user://pitt_zip_cmd.txt", FileAccess.WRITE)
		if f:
			f.store_string("RESTART_APP")
			f.close()


func _on_lsfg_selected(index: int):
	var mult := lsfg_dropdown.get_item_id(index)
	PostProcessManager.set_lsfg_multiplier(mult)
	if mult >= 2:
		psx_enabled = false
		if psx_toggle:
			psx_toggle.set_pressed_no_signal(false)
			psx_toggle.text = tr("VISUALS_OFF")
	if lsfg_note_label:
		lsfg_note_label.visible = true
		lsfg_note_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28, 0.95))
		lsfg_note_label.text = (LocalizationManager.tr_ui("FG_NOTE_ON") % mult) if mult >= 2 else LocalizationManager.tr_ui("FG_NOTE_OFF")
	if _lsfg_restart_btn and OS.has_feature("android"):
		_lsfg_restart_btn.visible = true
	var is_custom_sel: bool = fps_limit_dropdown != null and fps_limit_dropdown.selected >= 0 and int(fps_limit_dropdown.get_item_id(fps_limit_dropdown.selected)) == CUSTOM_FPS_ID
	_sync_custom_fps_ui(PostProcessManager.fps_limit_choice, is_custom_sel)
	_refresh_upscaler_option_visibility()
	_play_ui_sound(click_sound)
	trigger_autosave()


func _refresh_upscaler_option_visibility() -> void :
	if not PostProcessManager:
		return
	var mode: int = PostProcessManager.upscaling_mode
	var lsfg_on: bool = PostProcessManager.lsfg_multiplier >= 2
	var hide_retro: bool = (mode in [1, 2, 3, 4]) or lsfg_on # FSR 1.0, FSR 2.2, SGSR v1, SGSR v2, LSFG
	var hide_aa: bool = mode in [2, 4]                    # FSR 2.2, SGSR v2 (temporal AA built-in)

	var retro_row := get_node_or_null("Background/MenuContainer/TabContainer/PostProcess/PostProcessScroll/PostProcessContent/HBoxContainerPixelation") as Control
	if retro_row == null:
		retro_row = get_node_or_null("Background/MenuContainer/TabContainer/PostProcess/HBoxContainerPixelation") as Control
	if retro_row:
		retro_row.visible = not hide_retro
	if _retro_res_row:
		_retro_res_row.visible = not hide_retro
	if _aa_row:
		_aa_row.visible = not hide_aa
	if _lsfg_flow_row:
		_lsfg_flow_row.visible = (not _is_opengl3()) and lsfg_on and _has_lsfg_dll()


func _on_aniso_selected(index: int):
	var level_id := aniso_dropdown.get_item_id(index)
	PostProcessManager.anisotropic_level = clampi(level_id, 0, 4)
	PostProcessManager.apply_quality_extras()
	_play_ui_sound(click_sound)
	trigger_autosave()


func update_fov_label():
	if int(fov_slider.value) < 100:
		fov_label.text = " " + str(int(fov_slider.value)) + "°"
	else:
		fov_label.text = str(int(fov_slider.value)) + "°"


func update_brightness_label():
	brightness_label.text = "%.2f" % brightness_slider.value


func _on_psx_toggled(enabled: bool):
	psx_enabled = enabled

	PostProcessManager.apply_psx_toggle(enabled)

	if enabled:
		psx_toggle.text = tr("VISUALS_ON")
	else:
		psx_toggle.text = tr("VISUALS_OFF")

	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_graphics_preset_selected(index: int):
	var preset_name = ""

	match index:
		0: preset_name = "potato"
		1: preset_name = "low"
		2: preset_name = "medium"
		3: preset_name = "high"

	PostProcessManager.apply_graphics_preset(preset_name)
	PostProcessManager.apply_render_scale()
	PostProcessManager.apply_fps_limit()

	_play_ui_sound(click_sound)
	trigger_autosave()


func _get_detected_screen_hz() -> int:
	var raw_hz: float = DisplayServer.screen_get_refresh_rate()
	if raw_hz < 40.0 or raw_hz > 360.0:
		return 60
	return int(round(raw_hz))


func _populate_fps_limit_dropdown() -> void :
	if fps_limit_dropdown == null:
		return
	var hz := _get_detected_screen_hz()
	var prev_id: int = fps_limit_dropdown.get_item_id(fps_limit_dropdown.selected) if (fps_limit_dropdown.item_count > 0 and fps_limit_dropdown.selected >= 0) else -999
	fps_limit_dropdown.clear()
	var added: Dictionary = {}
	for div in [4, 3, 2, 1]:
		var f: int = int(round(float(hz) / float(div)))
		if f >= 20 and not added.has(f):
			added[f] = true
			if div == 1:
				fps_limit_dropdown.add_item("%d FPS (%dHz)" % [f, hz], f)
			else:
				fps_limit_dropdown.add_item("%d FPS (1/%d)" % [f, div], f)
	fps_limit_dropdown.add_item(tr("VISUALS_UNLIMITED"), 0)
	fps_limit_dropdown.add_item(LocalizationManager.tr_ui("Q_CUSTOM"), CUSTOM_FPS_ID)
	if _fps_custom_slider:
		_fps_custom_slider.max_value = float(maxi(hz, 144))
	if prev_id != -999:
		for i in range(fps_limit_dropdown.item_count):
			if fps_limit_dropdown.get_item_id(i) == prev_id:
				fps_limit_dropdown.select(i)
				break


func _setup_custom_fps_slider() -> void :
	if _fps_custom_row != null or fps_limit_dropdown == null:
		return
	var parent_box := fps_limit_dropdown.get_parent()
	if parent_box == null:
		return
	var pixel_font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	var row := HBoxContainer.new()
	row.name = "CustomFpsRow"
	row.add_theme_constant_override("separation", 14)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var max_hz: float = float(maxi(_get_detected_screen_hz(), 144))
	_fps_custom_slider = HSlider.new()
	_fps_custom_slider.min_value = 20.0
	_fps_custom_slider.max_value = max_hz
	_fps_custom_slider.step = 1.0
	_fps_custom_slider.custom_minimum_size = Vector2(280, 54)
	_fps_custom_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fps_custom_slider.value = clampf(float(PostProcessManager.fps_limit_choice if PostProcessManager and PostProcessManager.fps_limit_choice > 0 else 60), 20.0, max_hz)
	_fps_custom_slider.value_changed.connect(_on_custom_fps_slider_changed)
	_register_slider(_fps_custom_slider)
	row.add_child(_fps_custom_slider)

	_fps_custom_label = Label.new()
	if pixel_font:
		_fps_custom_label.add_theme_font_override("font", pixel_font)
	_fps_custom_label.add_theme_font_size_override("font_size", UI_VAL_FONT_SIZE)
	_fps_custom_label.add_theme_color_override("font_color", Color(0.97, 0.78, 0.18, 1.0))
	_fps_custom_label.custom_minimum_size = Vector2(210, 0)
	_fps_custom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_fps_custom_label)

	parent_box.add_child(row)
	_fps_custom_row = row
	_fps_custom_row.visible = false
	_sync_custom_fps_ui(PostProcessManager.fps_limit_choice if PostProcessManager else 60, false)


func _sync_custom_fps_ui(limit: int, show_slider: bool = false) -> void :
	if _fps_custom_row:
		_fps_custom_row.visible = show_slider
	if _fps_custom_slider == null or _fps_custom_label == null:
		return
	var mult: int = PostProcessManager.lsfg_multiplier if PostProcessManager else 0
	if limit <= 0:
		_fps_custom_label.text = tr("VISUALS_UNLIMITED")
	else:
		_fps_custom_slider.set_value_no_signal(clampf(float(limit), 20.0, _fps_custom_slider.max_value))
		if mult >= 2:
			_fps_custom_label.text = "%d -> %d FPS" % [limit, limit * mult]
		else:
			_fps_custom_label.text = "%d FPS" % limit


func _on_custom_fps_slider_changed(value: float) -> void :
	var fps_value := int(round(value))
	PostProcessManager.fps_limit_choice = fps_value
	PostProcessManager.apply_fps_limit()
	_sync_custom_fps_ui(fps_value, true)
	trigger_autosave()


func _on_fps_limit_selected(index: int):
	var sel_id: int = int(fps_limit_dropdown.get_item_id(index))
	var is_custom: bool = (sel_id == CUSTOM_FPS_ID)
	var fps_value: int = sel_id
	if is_custom:
		fps_value = int(round(_fps_custom_slider.value)) if _fps_custom_slider else 60
		if fps_value < 20:
			fps_value = 60
	PostProcessManager.fps_limit_choice = fps_value
	PostProcessManager.apply_fps_limit()
	_sync_custom_fps_ui(fps_value, is_custom)

	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_fov_changed(value: float):
	PostProcessManager.fov_value = value
	update_fov_label()
	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_resolution_selected(index: int):
	var new_resolution = available_resolutions[index]


	if PostProcessManager:
		PostProcessManager.set_window_size(new_resolution)
	else:
		DisplayServer.window_set_size(new_resolution)

	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_window_mode_selected(index: int):
	match index:
		WindowModes.WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

		WindowModes.FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

		WindowModes.BORDERLESS_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)

	_play_ui_sound(click_sound)
	trigger_autosave()



func trigger_autosave():
	autosave_timer.start(autosave_delay)


func _on_autosave_timeout():
	save_graphics_settings()


func save_graphics_settings():
	PostProcessManager.save_graphics_settings()
	print("[VisualsMenu] Settings auto-saved")


func _on_return_pressed():
	_play_ui_sound(click_sound)
	if autosave_timer.time_left > 0:
		save_graphics_settings()

	MenuManager.go_back()


func _play_ui_sound(stream: AudioStream, pitch_variation: float = 0.05):
	MenuManager.play_ui_sound(stream, pitch_variation)


func _on_mouse_entered() -> void :
	_play_ui_sound(hover_sound)


func _unhandled_input(event: InputEvent) -> void :
	if MenuManager.current_menu == self and (event.is_action_pressed("esc") or event.is_action_pressed("ui_cancel")):
		_on_return_pressed()
		get_viewport().set_input_as_handled()
		return

	if not InputManager.using_gamepad:
		return

	if event is InputEventJoypadButton and event.pressed:
		var tabs: TabContainer = $Background / MenuContainer / TabContainer

		match event.button_index:
			JOY_BUTTON_LEFT_SHOULDER:
				tabs.current_tab = wrapi(tabs.current_tab - 1, 0, tabs.get_tab_count())
				MenuManager._grab_first_focus.call_deferred(tabs.get_current_tab_control())
				get_viewport().set_input_as_handled()

			JOY_BUTTON_RIGHT_SHOULDER:
				tabs.current_tab = wrapi(tabs.current_tab + 1, 0, tabs.get_tab_count())
				MenuManager._grab_first_focus.call_deferred(tabs.get_current_tab_control())
				get_viewport().set_input_as_handled()


func _exit_tree():
	if autosave_timer and autosave_timer.time_left > 0:
		save_graphics_settings()


func _on_brightness_changed(value: float):
	PostProcessManager.brightness = value
	PostProcessManager.apply_brightness()

	update_brightness_label()

	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_ui_scale_selected(index: int) -> void :
	_play_ui_sound(click_sound)
	MenuManager.settings.ui.menu_scale = UI_SCALE_STEPS[index]
	MenuManager.apply_menu_scales()
	MenuManager.save_settings()


func _populate_quick_profiles_dropdown() -> void :
	if _quick_profile_dropdown == null:
		return
	var prev_sel := _quick_profile_dropdown.selected
	_quick_profile_dropdown.clear()
	_quick_profile_dropdown.add_item(LocalizationManager.tr_ui("PROF_CUSTOM"), 0)
	var auto_lbl := "Auto (GPU)"
	if PostProcessManager and PostProcessManager.has_method("detect_gpu_profile"):
		var p: Dictionary = PostProcessManager.detect_gpu_profile()
		auto_lbl = "Auto: %s" % String(p.get("label", "GPU"))
	_quick_profile_dropdown.add_item(auto_lbl, 5)
	_quick_profile_dropdown.add_item(LocalizationManager.tr_ui("PROF_POTATO"), 1)
	_quick_profile_dropdown.add_item(LocalizationManager.tr_ui("PROF_BATTERY"), 2)
	if not _is_opengl3():
		_quick_profile_dropdown.add_item(LocalizationManager.tr_ui("PROF_BALANCED"), 3)
		_quick_profile_dropdown.add_item(LocalizationManager.tr_ui("PROF_ULTRA"), 4)
	_quick_profile_dropdown.select(clampi(prev_sel, 0, _quick_profile_dropdown.item_count - 1) if prev_sel >= 0 else 0)


func _on_quick_profile_selected(index: int) -> void :
	var pid := _quick_profile_dropdown.get_item_id(index)
	if pid <= 0:
		return
	var lsfg_changed := false
	if pid == 5 and PostProcessManager.has_method("apply_auto_gpu_profile"):
		lsfg_changed = PostProcessManager.apply_auto_gpu_profile(true)
	else:
		var dll_ok := _has_lsfg_dll()
		lsfg_changed = PostProcessManager.apply_quick_profile(pid, dll_ok)
	update_ui_from_settings()
	if lsfg_changed and _lsfg_restart_btn and OS.has_feature("android"):
		_lsfg_restart_btn.visible = true
	if lsfg_changed and lsfg_note_label:
		lsfg_note_label.visible = true
		lsfg_note_label.text = (LocalizationManager.tr_ui("FG_NOTE_ON") % PostProcessManager.lsfg_multiplier) if PostProcessManager.lsfg_multiplier >= 2 else LocalizationManager.tr_ui("FG_NOTE_OFF")
	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_touch_edit_pressed() -> void :
	_play_ui_sound(click_sound)
	var hud := PostProcessManager.get_touch_hud()
	if hud and hud.has_method("open_layout_editor"):
		hud.call("open_layout_editor")


func _on_touch_sens_changed(value: float) -> void :
	if _touch_sens_val_lbl:
		_touch_sens_val_lbl.text = "%d%%" % int(round(value))
	var hud := PostProcessManager.get_touch_hud()
	if hud and hud.has_method("set_touch_sensitivity"):
		hud.call("set_touch_sensitivity", value / 100.0)


func _on_touch_haptics_toggled(pressed: bool) -> void :
	if _touch_haptics_toggle:
		_touch_haptics_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	var hud := PostProcessManager.get_touch_hud()
	if hud and hud.has_method("set_haptics_enabled"):
		hud.call("set_haptics_enabled", pressed)
	_play_ui_sound(click_sound)


func _on_check_update_pressed() -> void :
	_play_ui_sound(click_sound)
	if _check_update_status_lbl:
		_check_update_status_lbl.text = LocalizationManager.tr_ui("UPDATE_CHECKING")
		_check_update_status_lbl.visible = true
	var checker: Node = get_tree().root.find_child("UpdateCheckerBanner", true, false)
	if checker == null:
		var sc := load("res://scripts/update_checker.gd") as GDScript
		if sc:
			checker = sc.new()
			get_tree().root.add_child(checker)
	if checker and checker.has_method("check_now"):
		checker.call("check_now", func(found: bool, ver: String):
			if _check_update_status_lbl:
				if found:
					_check_update_status_lbl.text = LocalizationManager.tr_ui("UPDATE_AVAIL") % ver
				else:
					_check_update_status_lbl.text = LocalizationManager.tr_ui("UPDATE_UP_TO_DATE") % ver
				_check_update_status_lbl.visible = true)


func _on_export_bug_report_pressed() -> void :
	_play_ui_sound(click_sound)
	PostProcessManager.generate_bug_report()
	if _bug_report_status_lbl:
		_bug_report_status_lbl.text = LocalizationManager.tr_ui("BUG_REPORT_OK")
		_bug_report_status_lbl.visible = true


func _populate_lsfg_flow_dropdown() -> void :
	if _lsfg_flow_dropdown == null:
		return
	_lsfg_flow_dropdown.clear()
	_lsfg_flow_dropdown.add_item(LocalizationManager.tr_ui("LSFG_FLOW_50"), 50)
	_lsfg_flow_dropdown.add_item(LocalizationManager.tr_ui("LSFG_FLOW_65"), 65)
	_lsfg_flow_dropdown.add_item(LocalizationManager.tr_ui("LSFG_FLOW_75"), 75)
	_lsfg_flow_dropdown.add_item(LocalizationManager.tr_ui("LSFG_FLOW_100"), 100)
	var cur_pct: int = int(round((PostProcessManager.lsfg_flow_scale if PostProcessManager else 0.65) * 100.0))
	var sel_idx := 1
	for i in range(_lsfg_flow_dropdown.item_count):
		if _lsfg_flow_dropdown.get_item_id(i) == cur_pct:
			sel_idx = i
			break
	_lsfg_flow_dropdown.select(sel_idx)


func _on_lsfg_flow_selected(index: int) -> void :
	var pct: int = _lsfg_flow_dropdown.get_item_id(index)
	PostProcessManager.lsfg_flow_scale = clampf(float(pct) / 100.0, 0.5, 1.0)
	PostProcessManager.save_lsfg_bootstrap_config()
	if _lsfg_restart_btn and OS.has_feature("android"):
		_lsfg_restart_btn.visible = true
	_play_ui_sound(click_sound)
	trigger_autosave()


func _on_reset_graphics_pressed() -> void :
	_play_ui_sound(click_sound)
	var lsfg_changed: bool = PostProcessManager.reset_graphics_defaults()
	update_ui_from_settings()
	if _quick_profile_dropdown:
		_quick_profile_dropdown.select(0)
	if lsfg_changed and _lsfg_restart_btn and OS.has_feature("android"):
		_lsfg_restart_btn.visible = true


func _on_touch_invert_y_toggled(pressed: bool) -> void :
	if _touch_invert_y_toggle:
		_touch_invert_y_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	var hud := PostProcessManager.get_touch_hud()
	if hud and hud.has_method("set_touch_invert_y"):
		hud.call("set_touch_invert_y", pressed)
	_play_ui_sound(click_sound)


func _on_touch_labels_toggled(pressed: bool) -> void :
	if _touch_labels_toggle:
		_touch_labels_toggle.text = tr("VISUALS_ON") if pressed else tr("VISUALS_OFF")
	var hud := PostProcessManager.get_touch_hud()
	if hud and hud.has_method("set_touch_show_labels"):
		hud.call("set_touch_show_labels", pressed)
	_play_ui_sound(click_sound)


func _populate_perf_hud_pos_dropdown() -> void :
	if _perf_hud_pos_dropdown == null:
		return
	_perf_hud_pos_dropdown.clear()
	_perf_hud_pos_dropdown.add_item(LocalizationManager.tr_ui("POS_TL"), 0)
	_perf_hud_pos_dropdown.add_item(LocalizationManager.tr_ui("POS_TC"), 1)
	_perf_hud_pos_dropdown.add_item(LocalizationManager.tr_ui("POS_TR"), 2)
	_perf_hud_pos_dropdown.add_item(LocalizationManager.tr_ui("POS_BL"), 3)
	var phud := PostProcessManager.get_perf_hud() if PostProcessManager and PostProcessManager.has_method("get_perf_hud") else null
	var cur_p: int = int(phud.get("hud_pos_preset")) if phud else 0
	_perf_hud_pos_dropdown.select(clampi(cur_p, 0, 3))


func _on_perf_hud_pos_selected(index: int) -> void :
	var phud := PostProcessManager.get_perf_hud() if PostProcessManager and PostProcessManager.has_method("get_perf_hud") else null
	if phud and phud.has_method("snap_to_preset"):
		phud.call("snap_to_preset", clampi(index, 0, 3))
	_play_ui_sound(click_sound)


func _on_restore_save_pressed() -> void :
	_play_ui_sound(click_sound)
	var roots: Array[String] = []
	if OS.has_feature("android"):
		roots.append("/storage/emulated/0/Download/P.I.T.T NATIVE/Backups")
		roots.append("/storage/emulated/0/Download/PITT_NATIVE_Backups")
	roots.append(ProjectSettings.globalize_path("user://backups"))
	var latest_dir := ""
	var latest_name := ""
	for r in roots:
		var d := DirAccess.open(r)
		if d == null:
			continue
		d.list_dir_begin()
		var sub := d.get_next()
		while sub != "":
			if d.current_is_dir() and sub.begins_with("backup_") and sub > latest_name:
				latest_name = sub
				latest_dir = r.path_join(sub)
			sub = d.get_next()
		d.list_dir_end()
	if latest_dir == "":
		if _backup_save_status_lbl:
			_backup_save_status_lbl.text = LocalizationManager.tr_ui("RESTORE_SAVE_NONE") if LocalizationManager else "No backup found."
			_backup_save_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.45, 0.30, 1.0))
			_backup_save_status_lbl.visible = true
		return
	var restored := 0
	var bd := DirAccess.open(latest_dir)
	if bd:
		bd.list_dir_begin()
		var fn := bd.get_next()
		while fn != "":
			if not bd.current_is_dir():
				var low := fn.to_lower()
				if low.ends_with(".save") or low.ends_with(".cfg") or low.ends_with(".json") or low.ends_with(".dat"):
					var data := FileAccess.get_file_as_bytes(latest_dir.path_join(fn))
					if data.size() > 0:
						var wf := FileAccess.open("user://" + fn, FileAccess.WRITE)
						if wf:
							wf.store_buffer(data)
							wf.close()
							restored += 1
			fn = bd.get_next()
		bd.list_dir_end()
	if _backup_save_status_lbl:
		var fmt := LocalizationManager.tr_ui("RESTORE_SAVE_OK") if LocalizationManager else "Backup restored (%d files)!"
		_backup_save_status_lbl.text = fmt % restored
		_backup_save_status_lbl.add_theme_color_override("font_color", Color(0.25, 0.96, 0.50, 1.0))
		_backup_save_status_lbl.visible = true


func _on_backup_save_pressed() -> void :
	_play_ui_sound(click_sound)
	var dt := Time.get_datetime_dict_from_system()
	var stamp := "%04d%02d%02d_%02d%02d%02d" % [dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second]
	var dst_root := "/storage/emulated/0/Download/P.I.T.T NATIVE/Backups/backup_" + stamp if OS.has_feature("android") else ProjectSettings.globalize_path("user://backups/backup_" + stamp)
	var mk_err := DirAccess.make_dir_recursive_absolute(dst_root)
	if mk_err != OK:
		dst_root = ProjectSettings.globalize_path("user://backups/backup_" + stamp)
		DirAccess.make_dir_recursive_absolute(dst_root)
	var copied := 0
	var dir := DirAccess.open("user://")
	if dir:
		dir.list_dir_begin()
		var fname := dir.get_next()
		while fname != "":
			if not dir.current_is_dir():
				var low := fname.to_lower()
				if low.ends_with(".save") or low.ends_with(".cfg") or low.ends_with(".json") or low.ends_with(".dat"):
					var src_bytes := FileAccess.get_file_as_bytes("user://" + fname)
					if src_bytes.size() > 0:
						var out_f := FileAccess.open(dst_root + "/" + fname, FileAccess.WRITE)
						if out_f:
							out_f.store_buffer(src_bytes)
							out_f.close()
							copied += 1
			fname = dir.get_next()
		dir.list_dir_end()
	if _backup_save_status_lbl:
		_backup_save_status_lbl.text = LocalizationManager.tr_ui("BACKUP_SAVE_OK") % copied
		_backup_save_status_lbl.visible = true
	_refresh_last_backup_label()


func _refresh_last_backup_label() -> void :
	if _last_backup_lbl == null:
		return
	var roots: Array[String] = []
	if OS.has_feature("android"):
		roots.append("/storage/emulated/0/Download/P.I.T.T NATIVE/Backups")
		roots.append("/storage/emulated/0/Download/PITT_NATIVE_Backups")
	roots.append(ProjectSettings.globalize_path("user://backups"))
	var latest_name := ""
	for r in roots:
		var d := DirAccess.open(r)
		if d == null:
			continue
		d.list_dir_begin()
		var sub := d.get_next()
		while sub != "":
			if d.current_is_dir() and sub.begins_with("backup_") and sub > latest_name:
				latest_name = sub
			sub = d.get_next()
		d.list_dir_end()
	var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
	if latest_name == "":
		var none_i18n := {
			"en": "Last backup: None", "fr": "Dernier backup : Aucun", "es": "Última copia: Ninguna",
			"de": "Letztes Backup: Keins", "pt-br": "Último backup: Nenhum", "pl": "Ostatnia kopia: Brak",
			"ru": "Последний бэкап: Нет", "cn": "上次备份: 无", "jp": "最終バックアップ: なし", "ko": "최근 백업: 없음",
		}
		_last_backup_lbl.text = String(none_i18n.get(loc, "Last backup: None"))
		return
	# Format backup_YYYYMMDD_HHMMSS -> DD/MM HH:MM
	var raw := latest_name.trim_prefix("backup_")
	var pretty := raw
	if raw.length() >= 15:
		pretty = "%s/%s/%s %s:%s" % [raw.substr(6, 2), raw.substr(4, 2), raw.substr(0, 4), raw.substr(9, 2), raw.substr(11, 2)]
	var fmt_i18n := {
		"en": "Last backup: %s", "fr": "Dernier backup : %s", "es": "Última copia: %s",
		"de": "Letztes Backup: %s", "pt-br": "Último backup: %s", "pl": "Ostatnia kopia: %s",
		"ru": "Последний бэкап: %s", "cn": "上次备份: %s", "jp": "最終バックアップ: %s", "ko": "최근 백업: %s",
	}
	_last_backup_lbl.text = String(fmt_i18n.get(loc, "Last backup: %s")) % pretty


func _on_copy_diag_report_pressed() -> void :
	_play_ui_sound(click_sound)
	var base_ver := String(ProjectSettings.get_setting("application/config/version", "unknown"))
	var eff_ver := UpdateChecker.get_effective_version() if ResourceLoader.exists("res://scripts/update_checker.gd") else base_ver
	var vp_sz := get_viewport().get_visible_rect().size if get_viewport() else Vector2.ZERO
	var gpu := RenderingServer.get_video_adapter_name()
	var vendor := RenderingServer.get_video_adapter_vendor()
	var mem_mb := int(round(float(OS.get_static_memory_usage()) / 1048576.0))
	var fps := int(round(Engine.get_frames_per_second()))
	var eos_st := "n/a"
	var mic_st := "n/a"
	if EOSManager:
		eos_st = "logged_in=%s mode=%s" % [str(EOSManager.is_logged_in), "EOS" if EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS else "LAN"]
		mic_st = "voice_mode=%d muted=%s devices=%d" % [EOSManager.voice_mode, str(EOSManager.local_mic_muted), EOSManager.available_input_devices.size()]
	var pp_st := "n/a"
	if PostProcessManager:
		pp_st = "upscaler=%d scale=%.2f fg=x%d thermal=%s flip180=%s" % [
			int(PostProcessManager.upscaling_mode), float(PostProcessManager.render_scale),
			int(PostProcessManager.lsfg_multiplier), str(PostProcessManager.thermal_guard_enabled),
			str(PostProcessManager.flip_screen_180),
		]
	var lines := PackedStringArray([
		"=== P.I.T.T NATIVE Diagnostic Report ===",
		"Version: v%s (Base APK: v%s)" % [eff_ver, base_ver],
		"OS: %s %s | Model: %s" % [OS.get_name(), OS.get_version(), OS.get_model_name()],
		"GPU: %s (%s) | Viewport: %dx%d" % [gpu, vendor, int(vp_sz.x), int(vp_sz.y)],
		"Perf: %d FPS | RAM(static): %d MB" % [fps, mem_mb],
		"Graphics: %s" % pp_st,
		"Locale: %s | Coop: %s | Voice: %s" % [LocalizationManager.get_locale() if LocalizationManager else "en", eos_st, mic_st],
	])
	DisplayServer.clipboard_set("\n".join(lines))
	if _backup_save_status_lbl:
		var ok_i18n := {
			"en": "Diagnostic report copied to clipboard!", "fr": "Rapport diagnostic copié dans le presse-papier !",
			"es": "¡Informe diagnóstico copiado al portapapeles!", "de": "Diagnosebericht kopiert!",
			"pt-br": "Relatório copiado!", "pl": "Raport skopiowany!", "ru": "Отчёт скопирован!",
			"cn": "诊断报告已复制！", "jp": "診断レポートをコピーしました！", "ko": "진단 보고서가 복사되었습니다!",
		}
		var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
		_backup_save_status_lbl.text = String(ok_i18n.get(loc, "Diagnostic report copied to clipboard!"))
		_backup_save_status_lbl.add_theme_color_override("font_color", Color(0.55, 0.96, 0.45, 1.0))
		_backup_save_status_lbl.visible = true
