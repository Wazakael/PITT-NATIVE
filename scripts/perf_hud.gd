extends CanvasLayer

# Interactive Live Performance HUD for Project P.I.T.T. (Android)
# - Free finger drag anywhere on screen with strict viewport-edge clamping (never clips off-screen!)
# - Short tap (without dragging) toggles between:
#     * Mode 0: Inline horizontal bar
#     * Mode 1: Compact / stacked block
# - Clearly displays Frame Generation status & real Native + Generated = Total FPS
# - Persists user's preferred position & layout mode in user://perf_hud.cfg

const UPDATE_INTERVAL := 0.5
const EDGE_MARGIN := 10.0
const TAP_MAX_DIST := 14.0
const TAP_MAX_MS := 320
const DOUBLE_TAP_WINDOW := 0.28
const PREFS_PATH := "user://perf_hud.cfg"
const PIXEL_FONT: FontFile = preload("res://launcher/PublicPixel-rv0pA.ttf")
const PITT_YELLOW := Color(0.9686, 0.7294, 0.0784, 1.0)

var _panel: PanelContainer = null
var _inline_box: HBoxContainer = null
var _compact_box: VBoxContainer = null

# Inline widgets
var _accent_bar: ColorRect = null
var _fps_lbl: Label = null
var _fg_lbl: Label = null
var _fg_sep: ColorRect = null
var _upscaler_lbl: Label = null
var _cpu_lbl: Label = null
var _ram_sep: ColorRect = null
var _ram_lbl: Label = null
var _bat_lbl: Label = null
var _ping_sep: ColorRect = null
var _ping_lbl: Label = null

# Compact widgets
var _c_fps_lbl: Label = null
var _c_fg_lbl: Label = null
var _c_up_lbl: Label = null
var _c_hw_lbl: Label = null
var _c_ram_lbl: Label = null
var _c_ping_lbl: Label = null

var _compact_mode: bool = false
var _show_ram: bool = false
var _thermal_hot_ticks: int = 0
var _thermal_cool_ticks: int = 0
var _thermal_orig_scale: float = -1.0
var _low_bat_saved: bool = false

const LOW_BAT_MSG_I18N := {
	"en": "Low battery (<10%) — Emergency auto-save complete!",
	"fr": "Batterie faible (<10%) — Auto-sauvegarde d'urgence effectuée !",
	"es": "¡Batería baja (<10%) — Autoguardado de emergencia listo!",
	"de": "Akku schwach (<10%) — Notfall-Speicherung abgeschlossen!",
	"pt-br": "Bateria fraca (<10%) — Salvamento de emergência concluído!",
	"pl": "Niski poziom baterii (<10%) — Zapis awaryjny wykonany!",
	"ru": "Низкий заряд (<10%) — Аварийное сохранение выполнено!",
	"cn": "电量不足 (<10%) — 已完成紧急自动保存！",
	"jp": "バッテリー残量低下 (<10%) — 緊急オートセーブ完了！",
	"ko": "배터리 부족 (<10%) — 긴급 자동 저장 완료!",
}
var hud_pos_preset: int = 0
var _accum: float = 0.0
var _android_plugin: Object = null

# Touch drag, short-tap & double-tap state
var _drag_touch_id: int = -1
var _drag_start_pos: Vector2 = Vector2.ZERO
var _drag_panel_start: Vector2 = Vector2.ZERO
var _drag_start_ms: int = 0
var _drag_moved: float = 0.0
var _pending_single_tap: bool = false
var _single_tap_timer: float = 0.0


func _ready() -> void :
	name = "PerfHUD"
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Engine.has_singleton("PittTelemetry"):
		_android_plugin = Engine.get_singleton("PittTelemetry")
	_build_ui()
	_load_prefs()
	_apply_layout_mode()
	_refresh_text()
	var vp := get_viewport()
	if vp and not vp.size_changed.is_connected(_clamp_to_viewport):
		vp.size_changed.connect(_clamp_to_viewport)


func _make_badge_label(font_sz: int, default_color: Color) -> Label:
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if PIXEL_FONT:
		lbl.add_theme_font_override("font", PIXEL_FONT)
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", default_color)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return lbl


func _make_sep() -> ColorRect:
	var sep := ColorRect.new()
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sep.custom_minimum_size = Vector2(2.0, 18.0)
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sep.color = Color(1.0, 1.0, 1.0, 0.18)
	return sep


func _build_ui() -> void :
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.position = Vector2(18.0, 14.0)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.075, 0.09, 0.86)
	sb.border_color = Color(PITT_YELLOW.r, PITT_YELLOW.g, PITT_YELLOW.b, 0.78)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 4
	sb.content_margin_left = 10.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 7.0
	sb.content_margin_bottom = 7.0
	_panel.add_theme_stylebox_override("panel", sb)

	var wrapper := MarginContainer.new()
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(wrapper)

	# --- MODE 0: INLINE HORIZONTAL BAR ---
	_inline_box = HBoxContainer.new()
	_inline_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inline_box.add_theme_constant_override("separation", 10)
	wrapper.add_child(_inline_box)

	_accent_bar = ColorRect.new()
	_accent_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_accent_bar.custom_minimum_size = Vector2(4.0, 22.0)
	_accent_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_accent_bar.color = Color(0.22, 0.95, 0.48, 1.0)
	_inline_box.add_child(_accent_bar)

	_fps_lbl = _make_badge_label(15, Color(0.22, 0.95, 0.48, 1.0))
	_inline_box.add_child(_fps_lbl)

	_fg_sep = _make_sep()
	_inline_box.add_child(_fg_sep)
	_fg_lbl = _make_badge_label(14, Color(0.25, 0.92, 1.0, 1.0))
	_inline_box.add_child(_fg_lbl)

	_inline_box.add_child(_make_sep())
	_upscaler_lbl = _make_badge_label(14, PITT_YELLOW)
	_inline_box.add_child(_upscaler_lbl)

	_inline_box.add_child(_make_sep())
	_cpu_lbl = _make_badge_label(14, Color(0.85, 0.90, 0.96, 1.0))
	_inline_box.add_child(_cpu_lbl)

	_ram_sep = _make_sep()
	_ram_sep.visible = false
	_inline_box.add_child(_ram_sep)
	_ram_lbl = _make_badge_label(14, Color(0.75, 0.85, 1.0, 1.0))
	_ram_lbl.visible = false
	_inline_box.add_child(_ram_lbl)

	_inline_box.add_child(_make_sep())
	_bat_lbl = _make_badge_label(14, Color(0.45, 0.95, 0.55, 1.0))
	_inline_box.add_child(_bat_lbl)

	_ping_sep = _make_sep()
	_ping_sep.visible = false
	_inline_box.add_child(_ping_sep)
	_ping_lbl = _make_badge_label(14, Color(0.35, 0.95, 0.55, 1.0))
	_ping_lbl.visible = false
	_inline_box.add_child(_ping_lbl)

	# --- MODE 1: COMPACT / STACKED BLOCK ---
	_compact_box = VBoxContainer.new()
	_compact_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_compact_box.add_theme_constant_override("separation", 5)
	_compact_box.visible = false
	wrapper.add_child(_compact_box)

	_c_fps_lbl = _make_badge_label(14, Color(0.22, 0.95, 0.48, 1.0))
	_compact_box.add_child(_c_fps_lbl)

	_c_fg_lbl = _make_badge_label(12, Color(0.25, 0.92, 1.0, 1.0))
	_compact_box.add_child(_c_fg_lbl)

	_c_up_lbl = _make_badge_label(12, PITT_YELLOW)
	_compact_box.add_child(_c_up_lbl)

	_c_hw_lbl = _make_badge_label(12, Color(0.85, 0.92, 0.96, 1.0))
	_compact_box.add_child(_c_hw_lbl)

	_c_ram_lbl = _make_badge_label(12, Color(0.70, 0.88, 1.0, 1.0))
	_c_ram_lbl.visible = false
	_compact_box.add_child(_c_ram_lbl)

	_c_ping_lbl = _make_badge_label(12, Color(0.35, 0.95, 0.55, 1.0))
	_c_ping_lbl.visible = false
	_compact_box.add_child(_c_ping_lbl)

	add_child(_panel)


func _apply_layout_mode() -> void :
	if _inline_box:
		_inline_box.visible = not _compact_mode
	if _compact_box:
		_compact_box.visible = _compact_mode
	if _panel:
		_panel.reset_size()
	_clamp_to_viewport.call_deferred()


func _clamp_to_viewport() -> void :
	if _panel == null:
		return
	var vp := get_viewport()
	if vp == null:
		return
	var vp_sz := vp.get_visible_rect().size
	var min_sz := _panel.get_combined_minimum_size()
	var sz := Vector2(maxf(_panel.size.x, min_sz.x), maxf(_panel.size.y, min_sz.y))
	var ins: Dictionary = PostProcessManager.get_real_safe_insets(vp_sz) if (PostProcessManager and PostProcessManager.has_method("get_real_safe_insets")) else {"left": EDGE_MARGIN, "top": EDGE_MARGIN, "right": EDGE_MARGIN, "bottom": EDGE_MARGIN}
	var pad_l := maxf(EDGE_MARGIN, float(ins.get("left", EDGE_MARGIN)))
	var pad_t := maxf(EDGE_MARGIN, float(ins.get("top", EDGE_MARGIN)))
	var pad_r := maxf(EDGE_MARGIN, float(ins.get("right", EDGE_MARGIN)))
	var pad_b := maxf(EDGE_MARGIN, float(ins.get("bottom", EDGE_MARGIN)))
	var max_x := maxf(pad_l, vp_sz.x - sz.x - pad_r)
	var max_y := maxf(pad_t, vp_sz.y - sz.y - pad_b)
	_panel.position.x = clampf(_panel.position.x, pad_l, max_x)
	_panel.position.y = clampf(_panel.position.y, pad_t, max_y)


func snap_to_preset(preset: int) -> void :
	hud_pos_preset = clampi(preset, 0, 3)
	if _panel == null:
		return
	var vp := get_viewport()
	if vp == null:
		return
	var vp_sz := vp.get_visible_rect().size
	var min_sz := _panel.get_combined_minimum_size()
	var sz := Vector2(maxf(_panel.size.x, min_sz.x), maxf(_panel.size.y, min_sz.y))
	match hud_pos_preset:
		0: # Top-Left
			_panel.position = Vector2(18.0, 14.0)
		1: # Top-Center (avoids left/right camera cutouts)
			_panel.position = Vector2(maxf(EDGE_MARGIN, (vp_sz.x - sz.x) * 0.5), 14.0)
		2: # Top-Right
			_panel.position = Vector2(maxf(EDGE_MARGIN, vp_sz.x - sz.x - 18.0), 14.0)
		3: # Bottom-Left
			_panel.position = Vector2(18.0, maxf(EDGE_MARGIN, vp_sz.y - sz.y - 18.0))
	_clamp_to_viewport()
	_save_prefs()


func _save_prefs() -> void :
	var cfg := ConfigFile.new()
	cfg.set_value("hud", "compact", _compact_mode)
	cfg.set_value("hud", "show_ram", _show_ram)
	cfg.set_value("hud", "pos_preset", hud_pos_preset)
	cfg.set_value("hud", "pos_x", _panel.position.x if _panel else 18.0)
	cfg.set_value("hud", "pos_y", _panel.position.y if _panel else 14.0)
	cfg.save(PREFS_PATH)


func _load_prefs() -> void :
	var cfg := ConfigFile.new()
	if cfg.load(PREFS_PATH) == OK:
		_compact_mode = bool(cfg.get_value("hud", "compact", false))
		_show_ram = bool(cfg.get_value("hud", "show_ram", false))
		hud_pos_preset = clampi(int(cfg.get_value("hud", "pos_preset", 0)), 0, 3)
		if _panel:
			_panel.position = Vector2(
				float(cfg.get_value("hud", "pos_x", 18.0)),
				float(cfg.get_value("hud", "pos_y", 14.0))
			)


func _input(event: InputEvent) -> void :
	if not visible or _panel == null:
		return
	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			if _drag_touch_id == -1 and _panel.get_global_rect().grow(10.0).has_point(ev.position):
				_drag_touch_id = ev.index
				_drag_start_pos = ev.position
				_drag_panel_start = _panel.position
				_drag_start_ms = Time.get_ticks_msec()
				_drag_moved = 0.0
				get_viewport().set_input_as_handled()
		elif ev.index == _drag_touch_id:
			_drag_touch_id = -1
			var elapsed := Time.get_ticks_msec() - _drag_start_ms
			if _drag_moved <= TAP_MAX_DIST and elapsed <= TAP_MAX_MS:
				if _pending_single_tap:
					# Double-tap -> toggle RAM / VRAM telemetry display!
					_pending_single_tap = false
					_single_tap_timer = 0.0
					_show_ram = not _show_ram
					_refresh_text()
					_apply_layout_mode()
					_save_prefs()
				else:
					# Arm single-tap timer (fires after DOUBLE_TAP_WINDOW if no 2nd tap)
					_pending_single_tap = true
					_single_tap_timer = DOUBLE_TAP_WINDOW
			else:
				_pending_single_tap = false
				_single_tap_timer = 0.0
				_clamp_to_viewport()
				_save_prefs()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		if ev.index == _drag_touch_id:
			var delta := ev.position - _drag_start_pos
			_drag_moved = maxf(_drag_moved, delta.length())
			if _drag_moved > TAP_MAX_DIST:
				_pending_single_tap = false
				_single_tap_timer = 0.0
			_panel.position = _drag_panel_start + delta
			_clamp_to_viewport()
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void :
	if visible and _pending_single_tap:
		_single_tap_timer -= delta
		if _single_tap_timer <= 0.0:
			_pending_single_tap = false
			# Single tap -> toggle Inline <-> Compact layout!
			_compact_mode = not _compact_mode
			_apply_layout_mode()
			_save_prefs()
	# Keep Thermal Guard & Low-Battery Auto-Save active even when Perf HUD bar is hidden (1.0s cadence)
	var interval := UPDATE_INTERVAL if visible else 1.0
	_accum += delta
	if _accum >= interval:
		_accum = 0.0
		_refresh_text()


func _refresh_text() -> void :
	if _fps_lbl == null:
		return

	var fps: int = int(round(Engine.get_frames_per_second()))
	var frame_ms: float = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0

	# Read Android Native Telemetry
	var cpu_c: float = -1.0
	var bat_pct: int = -1
	var bat_c: float = -1.0
	var bat_chg: bool = false
	var therm_status: int = -1
	var therm_hr: float = -1.0
	var lsfg_loaded: bool = false

	if FileAccess.file_exists("user://pitt_telemetry.txt"):
		var f := FileAccess.open("user://pitt_telemetry.txt", FileAccess.READ)
		if f:
			while not f.eof_reached():
				var line := f.get_line().strip_edges()
				if line.begins_with("bat_pct="):
					bat_pct = line.trim_prefix("bat_pct=").to_int()
				elif line.begins_with("bat_temp="):
					bat_c = line.trim_prefix("bat_temp=").to_float()
				elif line.begins_with("bat_chg="):
					bat_chg = line.trim_prefix("bat_chg=").to_int() == 1
				elif line.begins_with("cpu_temp="):
					cpu_c = line.trim_prefix("cpu_temp=").to_float()
				elif line.begins_with("therm_status="):
					therm_status = line.trim_prefix("therm_status=").to_int()
				elif line.begins_with("therm_headroom="):
					therm_hr = line.trim_prefix("therm_headroom=").to_float()
				elif line.begins_with("lsfg_loaded="):
					lsfg_loaded = line.trim_prefix("lsfg_loaded=").to_int() == 1
			f.close()
	elif _android_plugin != null and _android_plugin.has_method("getTelemetry"):
		var data: Variant = _android_plugin.call("getTelemetry")
		if data is Dictionary:
			cpu_c = float(data.get("cpu_temp_c", -1.0))
			bat_pct = int(data.get("battery_percent", -1))
			bat_c = float(data.get("battery_temp_c", -1.0))
			bat_chg = bool(data.get("battery_charging", false))
			therm_status = int(data.get("thermal_status", -1))

	var lsfg_volk_status := ""
	if FileAccess.file_exists("user://pitt_lsfg_volk.txt"):
		lsfg_volk_status = FileAccess.get_file_as_string("user://pitt_lsfg_volk.txt").strip_edges()
		if lsfg_volk_status == "ACTIVE":
			lsfg_loaded = true

	# 1. FPS + Frame Generation clear display
	var fg_mult: int = PostProcessManager.lsfg_multiplier if PostProcessManager else 0
	var fg_active: bool = (PostProcessManager != null and PostProcessManager.fg_runtime_active)
	var disp_fps: int = fps
	var fps_str := "%d FPS (%.1fms)" % [fps, frame_ms]
	var fg_str := ""

	if fg_mult >= 2:
		if fg_active:
			var nat_fps: int = PostProcessManager.fg_measured_native_fps
			var gen_fps: int = PostProcessManager.fg_measured_gen_fps
			if nat_fps <= 0 and fps > 0:
				nat_fps = maxi(1, int(round(float(fps) / float(fg_mult))))
				gen_fps = maxi(0, fps - nat_fps)
			disp_fps = nat_fps + gen_fps
			fps_str = "%d FPS" % disp_fps
			fg_str = "FG x%d (%d+%d)" % [fg_mult, nat_fps, gen_fps]
		elif lsfg_loaded:
			var gen_fps: int = fps * (fg_mult - 1)
			disp_fps = fps + gen_fps
			fps_str = "%d FPS" % disp_fps
			fg_str = "LSFG x%d (%d+%d)" % [fg_mult, fps, gen_fps]
		elif lsfg_volk_status != "":
			fg_str = "LSFG x%d (%s)" % [fg_mult, lsfg_volk_status.substr(0, 20)]
		else:
			fg_str = "LSFG x%d (OFF)" % fg_mult

	var fps_col: Color
	if disp_fps >= 55:
		fps_col = Color(0.22, 0.95, 0.48, 1.0)
	elif disp_fps >= 30:
		fps_col = PITT_YELLOW
	else:
		fps_col = Color(1.0, 0.30, 0.30, 1.0)

	_fps_lbl.text = fps_str
	_fps_lbl.add_theme_color_override("font_color", fps_col)
	if _accent_bar:
		_accent_bar.color = fps_col

	var show_fg := fg_str != ""
	_fg_lbl.visible = show_fg
	_fg_sep.visible = show_fg
	_fg_lbl.text = fg_str
	_fg_lbl.add_theme_color_override("font_color", Color(0.25, 0.95, 1.0, 1.0) if (fg_active or lsfg_loaded) else Color(1.0, 0.65, 0.20, 1.0))

	# 2. Upscaler + Scale %
	var up_tag := "NATIF"
	if PostProcessManager:
		if PostProcessManager.psx_enabled:
			up_tag = "RETRO"
		else:
			match PostProcessManager.upscaling_mode:
				0: up_tag = "BILIN"
				1: up_tag = "FSR1"
				2: up_tag = "FSR2"
				3: up_tag = "SGSR1"
				4: up_tag = "SGSR2"
				_: up_tag = "NEAR"
		up_tag += " %d%%" % int(round(PostProcessManager.render_scale * 100.0))
	_upscaler_lbl.text = up_tag

	# 3. CPU / Thermal badge
	var cpu_str := "CPU --"
	var cpu_col := Color(0.65, 0.70, 0.78, 1.0)
	if cpu_c > 0.0:
		cpu_str = "CPU %.1f°C" % cpu_c
		if PostProcessManager and PostProcessManager.thermal_guard_stage >= 2:
			cpu_str += " [COOL2]"
		elif PostProcessManager and PostProcessManager.thermal_guard_stage == 1:
			cpu_str += " [COOL1]"
		cpu_col = Color(0.35, 0.88, 1.0, 1.0)
		if cpu_c >= 78.0: cpu_col = Color(1.0, 0.28, 0.28, 1.0)
		elif cpu_c >= 65.0: cpu_col = Color(1.0, 0.65, 0.20, 1.0)
		elif cpu_c >= 50.0: cpu_col = Color(0.35, 0.95, 0.55, 1.0)
	elif therm_hr >= 0.0:
		var load_pct: int = clampi(int(round(therm_hr * 100.0)), 0, 150)
		cpu_str = "THERM %d%%" % load_pct
		cpu_col = Color(0.35, 0.95, 0.55, 1.0)
		if load_pct >= 90: cpu_col = Color(1.0, 0.28, 0.28, 1.0)
		elif load_pct >= 70: cpu_col = Color(1.0, 0.72, 0.22, 1.0)
	elif therm_status >= 0:
		var t_names := ["OK", "TIEDE", "MODERE", "CHAUD", "CRIT", "URG"]
		cpu_str = "THERM %s" % t_names[clampi(therm_status, 0, t_names.size() - 1)]
		cpu_col = Color(0.35, 0.95, 0.55, 1.0)
		if therm_status >= 3: cpu_col = Color(1.0, 0.28, 0.28, 1.0)
		elif therm_status == 2: cpu_col = Color(1.0, 0.72, 0.22, 1.0)
	_cpu_lbl.text = cpu_str
	_cpu_lbl.add_theme_color_override("font_color", cpu_col)

	# 3b. RAM + VRAM live footprint badge (double-tap Perf HUD bar to toggle!)
	var ram_only_mb: int = int(round(float(OS.get_static_memory_usage()) / 1048576.0))
	var vram_mb: int = int(round(float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)) / 1048576.0))
	var total_mem_mb: int = ram_only_mb + vram_mb
	var ram_str := "RAM %dM VRAM %dM" % [ram_only_mb, vram_mb]
	var ram_col := Color(0.70, 0.88, 1.0, 1.0)
	if total_mem_mb >= 1200:
		ram_col = Color(1.0, 0.30, 0.30, 1.0)
	elif total_mem_mb >= 800:
		ram_col = PITT_YELLOW
	if _ram_sep:
		_ram_sep.visible = _show_ram
	if _ram_lbl:
		_ram_lbl.visible = _show_ram
		_ram_lbl.text = ram_str
		_ram_lbl.add_theme_color_override("font_color", ram_col)
	if _c_ram_lbl:
		_c_ram_lbl.visible = _show_ram
		_c_ram_lbl.text = ram_str
		_c_ram_lbl.add_theme_color_override("font_color", ram_col)

	# 4. Battery badge + Smart 2-Stage Thermal Governor (ON by default on Android, toggleable in Options)
	if PostProcessManager and PostProcessManager.thermal_guard_enabled and PostProcessManager.has_method("set_thermal_guard_stage"):
		var stage: int = PostProcessManager.thermal_guard_stage
		var is_s2_hot: bool = (bat_c >= 43.0) or (cpu_c >= 78.0)
		var is_s1_hot: bool = (bat_c >= 41.0) or (cpu_c >= 68.0)
		var is_emerg: bool = (cpu_c >= 85.0) or (bat_c >= 45.0)
		var is_cool: bool = (bat_c <= 0.0 or bat_c <= 38.0) and (cpu_c <= 0.0 or cpu_c <= 58.0)
		if is_s2_hot:
			_thermal_hot_ticks += 1
			_thermal_cool_ticks = 0
			if _thermal_hot_ticks >= 6 or is_emerg:
				PostProcessManager.set_thermal_guard_stage(2, is_emerg)
		elif is_s1_hot:
			_thermal_hot_ticks += 1
			_thermal_cool_ticks = 0
			if stage == 0 and _thermal_hot_ticks >= 8:
				PostProcessManager.set_thermal_guard_stage(1, false)
			elif stage >= 2 and not is_emerg:
				PostProcessManager.set_thermal_guard_stage(2, false)
		elif is_cool and stage > 0:
			_thermal_cool_ticks += 1
			_thermal_hot_ticks = 0
			if _thermal_cool_ticks >= 12:
				_thermal_cool_ticks = 0
				PostProcessManager.set_thermal_guard_stage(stage - 1, false)
		else:
			_thermal_hot_ticks = 0
			_thermal_cool_ticks = 0
	elif PostProcessManager and PostProcessManager.thermal_guard_stage > 0 and PostProcessManager.has_method("set_thermal_guard_stage"):
		PostProcessManager.set_thermal_guard_stage(0, false)

	# 4a. Emergency Low-Battery Auto-Save (<10% when not charging in Solo mode)
	if bat_pct > 0 and bat_pct <= 10 and not bat_chg:
		if not _low_bat_saved and GameState != null and bool(GameState.get("is_game_started")) and (Net == null or not Net.in_session()):
			_low_bat_saved = true
			if SaveManager != null and SaveManager.has_method("save_game"):
				SaveManager.save_game()
			var hud := get_tree().get_first_node_in_group("HUD")
			if hud != null and hud.has_method("show_notification_message"):
				var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
				hud.call("show_notification_message", String(LOW_BAT_MSG_I18N.get(loc, LOW_BAT_MSG_I18N["en"])))
	elif bat_pct >= 15 or bat_chg:
		_low_bat_saved = false

	var bat_str := "BAT --"
	var bat_col := Color(0.65, 0.70, 0.78, 1.0)
	if bat_pct >= 0:
		bat_str = "BAT %s%d%%" % ["+" if bat_chg else "", bat_pct]
		if bat_c > 0.0:
			bat_str += " %.1f°C" % bat_c
		bat_col = Color(0.35, 0.95, 0.55, 1.0)
		if bat_pct <= 20 or bat_c >= 43.0: bat_col = Color(1.0, 0.30, 0.30, 1.0)
		elif bat_pct <= 35 or bat_c >= 39.0: bat_col = Color(1.0, 0.78, 0.22, 1.0)
	_bat_lbl.text = bat_str
	_bat_lbl.add_theme_color_override("font_color", bat_col)

	# 4b. Live EOS / LAN Ping badge (visible during any active Co-op session — Guest OR Host!)
	var show_ping: bool = Net != null and Net.in_session()
	var ping_ms: int = 0
	if show_ping:
		if Net.is_guest():
			ping_ms = int(round(Net.rtt_ms))
		elif Net.is_host():
			var sum_rtt := 0.0
			var cnt_rtt := 0
			for mid in Net.members():
				var r: float = Net.member_rtt(int(mid))
				if r >= 0.0:
					sum_rtt += r
					cnt_rtt += 1
			if cnt_rtt > 0:
				ping_ms = int(round(sum_rtt / float(cnt_rtt)))
	var is_eos_net: bool = EOSManager != null and EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS
	var ping_prefix := "EOS" if is_eos_net else "LAN"
	var ping_str := "%s %dms" % [ping_prefix, ping_ms]
	var ping_col := Color(0.35, 0.95, 0.55, 1.0)
	if ping_ms >= 120:
		ping_col = Color(1.0, 0.30, 0.30, 1.0)
	elif ping_ms >= 60:
		ping_col = PITT_YELLOW
	if _ping_sep:
		_ping_sep.visible = show_ping
	if _ping_lbl:
		_ping_lbl.visible = show_ping
		_ping_lbl.text = ping_str
		_ping_lbl.add_theme_color_override("font_color", ping_col)

	# 5. Update Compact Block labels
	if _c_fps_lbl:
		_c_fps_lbl.text = fps_str
		_c_fps_lbl.add_theme_color_override("font_color", fps_col)
	if _c_fg_lbl:
		_c_fg_lbl.visible = show_fg
		_c_fg_lbl.text = fg_str
		_c_fg_lbl.add_theme_color_override("font_color", Color(0.25, 0.95, 1.0, 1.0) if (fg_active or lsfg_loaded) else Color(1.0, 0.65, 0.20, 1.0))
	if _c_up_lbl:
		_c_up_lbl.text = up_tag
	if _c_hw_lbl:
		_c_hw_lbl.text = "%s | %s" % [cpu_str, bat_str]
		_c_hw_lbl.add_theme_color_override("font_color", cpu_col)
	if _c_ping_lbl:
		_c_ping_lbl.visible = show_ping
		_c_ping_lbl.text = ping_str
		_c_ping_lbl.add_theme_color_override("font_color", ping_col)

	_clamp_to_viewport.call_deferred()
