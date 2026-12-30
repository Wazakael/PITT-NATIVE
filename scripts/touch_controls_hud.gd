extends CanvasLayer

# AAA Industrial Touch Controls HUD for Project P.I.T.T. (inspired by Elden Native / Tactical Sci-Fi)
# - Auto-switches seamlessly between physical gamepad (hides on any joypad press) and touch (re-enables on screen touch)
# - Left half (< 50%): floating analog movement joystick ONLY (zero camera conflict)
# - Right half (>= 50%): 1:1 camera look + Quick Tap = Left Click (Grab/Drop) + Double Tap = Right Click (Throw)
# - 7 ergonomically sized tactile medallions:
#     Permanent (4): SAUT (large), INTERAGIR (large), SPRINT (hold + drag camera!), ACCROUPIR (small)
#     Contextual when holding an object (3, medium): ROTATION LIBRE (hold+drag), RESET ROT, DISTANCE MOLETTE (hold+drag up/down)
#   + Discreet top-right Pause button

const PIXEL_FONT: FontFile = preload("res://launcher/PublicPixel-rv0pA.ttf")

const COL_AMBER := Color(0.98, 0.74, 0.12, 1.0)      # #FABD1F Project P.I.T.T. hazard gold
const COL_CRT_GREEN := Color(0.16, 0.96, 0.48, 1.0)  # #29F57A CRT terminal green
const COL_CYAN := Color(0.28, 0.84, 1.0, 1.0)        # #47D6FF industrial cyan
const COL_STEEL := Color(0.78, 0.83, 0.90, 1.0)      # brushed steel
const COL_ORANGE := Color(1.0, 0.52, 0.16, 1.0)      # sprint energy orange

const JOY_MAX_RADIUS := 82.0
const JOY_DEADZONE := 0.14
const TOUCH_LOOK_SENS := 1.85
const TAP_MAX_TIME_MS := 250
const TAP_MAX_DIST_PX := 22.0
const DOUBLE_TAP_WINDOW_MS := 320
const SCROLL_STEP_PX := 26.0
const TOUCH_LAYOUT_PATH := "user://touch_layout.cfg"
const TOUCH_LAYOUT_VERSION := 2
const CTX_POLL_INTERVAL := 0.065
const THROW_LBL_I18N := {
	"en": "THROW", "fr": "JETER", "es": "LANZAR", "de": "WERFEN",
	"pt-br": "JOGAR", "pl": "RZUĆ", "ru": "БРОС", "cn": "投掷", "jp": "投げる", "ko": "던지기",
}
const EQUIP_LBL_I18N := {
	"en": "EQUIP", "fr": "ÉQUIP.", "es": "EQUIP.", "de": "AUSR.",
	"pt-br": "EQUIP.", "pl": "ZAŁÓŻ", "ru": "ВЗЯТЬ", "cn": "装备", "jp": "装備", "ko": "장착",
}
const TORCH_LBL_I18N := {
	"en": "LIGHT", "fr": "LAMPE", "es": "LUZ", "de": "LICHT",
	"pt-br": "LUZ", "pl": "LAT.", "ru": "СВЕТ", "cn": "手电", "jp": "ライト", "ko": "조명",
}
const SNAP_LBL_I18N := {
	"en": "SNAP", "fr": "GRILLE", "es": "REJA", "de": "RAST.",
	"pt-br": "GRADE", "pl": "SIATKA", "ru": "СЕТКА", "cn": "吸附", "jp": "スナップ", "ko": "스냅",
}
const TIER_LBL_I18N := {
	"en": "STEP", "fr": "PALIER", "es": "PASO", "de": "STUFE",
	"pt-br": "PASSO", "pl": "KROK", "ru": "ШАГ", "cn": "档位", "jp": "段階", "ko": "단계",
}

var _root_ctrl: Control = null
var _joy_visual: FloatingJoystickVisual = null
var _ripple_visual: TapRippleVisual = null
var _hud_opacity: float = 1.0
var touch_look_sens_mult: float = 1.0
var haptics_enabled: bool = true
var touch_invert_y: bool = false
var touch_show_labels: bool = true
var _hud_font: Font = null

# Touch Layout Editor state
var _edit_mode: bool = false
var _edit_bg: ColorRect = null
var _edit_panel: PanelContainer = null
var _edit_title_lbl: Label = null
var _edit_hint_lbl: Label = null
var _edit_sel_lbl: Label = null
var _edit_size_lbl: Label = null
var _edit_size_slider: HSlider = null
var _edit_opa_lbl: Label = null
var _edit_opa_slider: HSlider = null
var _edit_reset_btn: Button = null
var _edit_save_btn: Button = null
var _edit_selected_btn: TacticalMedallion = null
var _edit_drag_btn: TacticalMedallion = null
var _edit_drag_touch_id: int = -1
var _edit_drag_last_pos: Vector2 = Vector2.ZERO
var _edit_closed_cb: Callable = Callable()

var _btn_jump: TacticalMedallion = null
var _btn_interact: TacticalMedallion = null
var _btn_sprint: TacticalMedallion = null
var _btn_crouch: TacticalMedallion = null
var _btn_rot: TacticalMedallion = null
var _btn_reset: TacticalMedallion = null
var _btn_dist: TacticalMedallion = null
var _btn_throw: TacticalMedallion = null
var _btn_equip: TacticalMedallion = null
var _btn_torch: TacticalMedallion = null
var _btn_snap: TacticalMedallion = null
var _btn_snap_tier: TacticalMedallion = null
var _btn_pause: TacticalMedallion = null
var _btn_sandbox: TacticalMedallion = null
var _btn_mic: TacticalMedallion = null
var _buttons: Array[TacticalMedallion] = []
var _contextual_buttons: Array[TacticalMedallion] = []
var _upgrade_back_layer: CanvasLayer = null
var _upgrade_back_btn: Button = null

var _touch_auto_active: bool = false
var _preview_force_visible: bool = false
var _holding_object: bool = false
var _context_alpha: float = 0.0
var _cached_cam: Node = null
var _ctx_poll_accum: float = 0.0
var _want_jump: bool = false
var _want_sprint: bool = false
var _want_crouch: bool = false
var _want_interact: bool = false
var _want_reset: bool = false
var _want_throw: bool = false
var _want_equip: bool = false
var _want_snap: bool = false
var _want_snap_tier: bool = false
var _want_torch: bool = false
var _want_sandbox: bool = false
var _want_mic: bool = false

# Multi-touch tracking
var _joy_touch_id: int = -1
var _joy_origin: Vector2 = Vector2.ZERO
var _joy_alpha: float = 0.0

var _look_touch_id: int = -1
var _look_start_pos: Vector2 = Vector2.ZERO
var _look_start_ms: int = 0
var _look_moved_dist: float = 0.0
var _look_delta_pending: Vector2 = Vector2.ZERO
var _look_delta_smoothed: Vector2 = Vector2.ZERO
const LOOK_SMOOTH_RATE := 28.0
const LOOK_MICRO_JITTER_PX := 0.35
var _last_tap_ms: int = -1000
var _last_tap_pos: Vector2 = Vector2.ZERO

# Special hold+drag buttons
var _sprint_touch_id: int = -1
var _rot_touch_id: int = -1
var _dist_touch_id: int = -1
var _mic_touch_id: int = -1
var _dist_accum_y: float = 0.0

var _active_actions: Dictionary = {}
var _pulse_timers: Array[Dictionary] = [] # {action, remaining}


class TacticalMedallion extends Control:
	var action_name: String = ""
	var icon_kind: String = "jump"
	var label_short: String = ""
	var accent_color: Color = Color(0.98, 0.74, 0.12, 1.0)
	var is_contextual: bool = false
	var touch_id: int = -1
	var is_down: bool = false
	var press_anim: float = 0.0
	var fade_alpha: float = 1.0
	var default_offset: Vector2 = Vector2.ZERO
	var default_size: Vector2 = Vector2(96.0, 96.0)
	var btn_scale: float = 1.0
	var is_selected_edit: bool = false
	var show_label: bool = true
	var draw_font: Font = null

	func _process(delta: float) -> void :
		var target := 1.0 if is_down else 0.0
		if not is_equal_approx(press_anim, target):
			press_anim = move_toward(press_anim, target, delta * 14.0)
			queue_redraw()

	func _draw() -> void :
		if fade_alpha <= 0.01:
			return
		var a := fade_alpha
		var rect := Rect2(Vector2(2.0, 2.0), size - Vector2(4.0, 4.0))
		var ch := clampf(minf(size.x, size.y) * 0.14, 7.0, 14.0)
		var press_off := Vector2(0.0, 3.0 * press_anim)
		var r0 := Rect2(rect.position + press_off, rect.size)

		# === PROJECT P.I.T.T. SIGNATURE INDUSTRIAL YELLOW + DARK GREY SIDE-CHASSIS ===
		var YEL_MAIN := Color(0.9686, 0.7294, 0.0784, a)   # #F7BA14 exact P.I.T.T. yellow
		var YEL_HI   := Color(1.0, 0.88, 0.38, a)          # bright bevel highlight
		var YEL_DARK := Color(0.66, 0.48, 0.04, a)         # deep ochre shadow
		var GRY_SIDE := Color(0.18, 0.19, 0.215, 0.94 * a) # dark gunmetal grey side chassis
		var GRY_HI   := Color(0.36, 0.38, 0.42, 0.92 * a)  # brushed steel edge highlight
		var GRY_DEEP := Color(0.09, 0.095, 0.11, 0.95 * a) # deep recessed charcoal
		var INK_DARK := Color(0.08, 0.085, 0.10, a)        # stamped industrial ink

		var is_yellow_face := not is_contextual and icon_kind != "pause" and icon_kind != "sandbox" and icon_kind != "mic_off"

		# 1. Chunky retro pixel drop shadow
		var shadow_pts := _oct_poly(Rect2(rect.position + Vector2(3.0, 6.0), rect.size), ch)
		draw_colored_polygon(shadow_pts, Color(0.0, 0.0, 0.0, 0.65 * a))

		# 2. Outer Dark Gunmetal Grey metallic side-housing
		var outer_pts := _oct_poly(r0, ch)
		draw_colored_polygon(outer_pts, GRY_SIDE)

		# Metallic left & right dark-grey armored side bumpers (slightly raised bevel)
		var side_w := clampf(r0.size.x * 0.11, 6.0, 11.0)
		var face_rect := Rect2(
			Vector2(r0.position.x + side_w, r0.position.y + 4.0),
			Vector2(r0.size.x - side_w * 2.0, r0.size.y - 8.0)
		)
		var face_ch := maxf(ch - 4.0, 4.0)
		var face_pts := _oct_poly(face_rect, face_ch)

		# 3. Inner keycap faceplate: P.I.T.T. Yellow (permanent) OR Dark Charcoal with Yellow accent (contextual/pause)
		if is_yellow_face:
			var y_fill := YEL_MAIN.lerp(YEL_HI, press_anim * 0.35)
			y_fill.a = 0.92 * a
			draw_colored_polygon(face_pts, y_fill)
			# Retro horizontal CRT/machined grooves on yellow face
			var sy := face_rect.position.y + 4.0
			while sy < face_rect.end.y - 3.0:
				draw_line(
					Vector2(face_rect.position.x + 3.0, sy),
					Vector2(face_rect.end.x - 3.0, sy),
					Color(0.52, 0.36, 0.02, 0.14 * a), 1.0, false
				)
				sy += 4.0
			# Classic 3D retro yellow bevel (bright top, ochre bottom)
			draw_line(face_pts[0], face_pts[1], YEL_HI, 2.5, false)
			draw_line(face_pts[4], face_pts[5], YEL_DARK, 3.0, false)
			# Dark-grey outer border + inner dark frame
			var fclosed := face_pts.duplicate()
			fclosed.append(face_pts[0])
			draw_polyline(fclosed, GRY_DEEP, 2.0, false)
		else:
			var g_fill := GRY_DEEP.lerp(Color(0.24, 0.21, 0.10, 0.95 * a), press_anim * 0.7)
			draw_colored_polygon(face_pts, g_fill)
			var sy := face_rect.position.y + 4.0
			while sy < face_rect.end.y - 3.0:
				draw_line(
					Vector2(face_rect.position.x + 3.0, sy),
					Vector2(face_rect.end.x - 3.0, sy),
					Color(0.9686, 0.7294, 0.0784, 0.09 * a), 1.0, false
				)
				sy += 4.0
			# Yellow hazard stripe bars on left & right side flanges for contextual/pause buttons
			draw_rect(Rect2(r0.position.x + 2.0, r0.position.y + ch, side_w - 3.0, r0.size.y - ch * 2.0), Color(0.9686, 0.7294, 0.0784, 0.85 * a), true)
			draw_rect(Rect2(r0.end.x - side_w + 1.0, r0.position.y + ch, side_w - 3.0, r0.size.y - ch * 2.0), Color(0.9686, 0.7294, 0.0784, 0.85 * a), true)
			var fclosed := face_pts.duplicate()
			fclosed.append(face_pts[0])
			draw_polyline(fclosed, YEL_MAIN, 2.0, false)

		# 4. Outer metallic 3D pixel bevel + 4 corner industrial rivets
		draw_line(outer_pts[7], outer_pts[0], GRY_HI, 2.0, false)
		draw_line(outer_pts[0], outer_pts[1], GRY_HI, 2.0, false)
		draw_line(outer_pts[3], outer_pts[4], Color(0.03, 0.03, 0.04, 0.85 * a), 2.5, false)
		draw_line(outer_pts[4], outer_pts[5], Color(0.03, 0.03, 0.04, 0.85 * a), 2.5, false)
		var oclosed := outer_pts.duplicate()
		oclosed.append(outer_pts[0])
		if icon_kind == "mic_on":
			draw_polyline(oclosed, Color(0.20, 1.0, 0.48, 0.98 * a), 4.0, false)
		else:
			draw_polyline(oclosed, YEL_MAIN if press_anim > 0.25 else Color(0.32, 0.34, 0.38, 0.90 * a), 2.0, false)

		# Industrial corner screws on the dark-grey side chassis
		var riv_col := GRY_HI if is_yellow_face else GRY_DEEP
		var rx_l := r0.position.x + side_w * 0.5
		var rx_r := r0.end.x - side_w * 0.5
		var ry_t := r0.position.y + ch + 3.0
		var ry_b := r0.end.y - ch - 3.0
		for rp in [Vector2(rx_l, ry_t), Vector2(rx_r, ry_t), Vector2(rx_l, ry_b), Vector2(rx_r, ry_b)]:
			draw_rect(Rect2(rp - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), riv_col, true)

		# 5. Detailed 16x16 Retro Pixel-Art Emblem stamped on keycap
		var has_lbl := show_label and label_short != "" and minf(size.x, size.y) >= 58.0
		var c := face_rect.get_center()
		var ic := c + Vector2(0.0, -8.5 if has_lbl else 0.0)
		var avail := minf(face_rect.size.x, face_rect.size.y) * (0.56 if has_lbl else 0.68)
		var main_col := INK_DARK if is_yellow_face else YEL_MAIN
		var hi_icon := Color(0.30, 0.26, 0.14, a) if is_yellow_face else YEL_HI
		var sh_icon := Color(1.0, 0.88, 0.38, 0.55 * a) if is_yellow_face else Color(0.0, 0.0, 0.0, 0.82 * a)
		_draw_pixel_logo(ic, avail, main_col, hi_icon, sh_icon)

		# 6. Crisp retro pixel label tucked cleanly in dark-grey footer strip or stamped at bottom
		var fnt: Font = draw_font if draw_font != null else PIXEL_FONT
		if has_lbl and fnt != null:
			var fsz := 10 if size.x >= 96.0 else (9 if size.x >= 80.0 else 8)
			var tw := fnt.get_string_size(label_short, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz).x
			var tpos := Vector2(c.x - tw * 0.5, face_rect.end.y - 5.0)
			if is_yellow_face:
				# Dark stamped plate behind label for ultra-high industrial contrast
				var plate := Rect2(face_rect.position.x + 5.0, face_rect.end.y - fsz - 8.0, face_rect.size.x - 10.0, fsz + 6.0)
				draw_rect(plate, GRY_DEEP, true)
				draw_string(fnt, tpos, label_short, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, YEL_MAIN)
			else:
				draw_string(fnt, tpos + Vector2(1.5, 1.5), label_short, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(0.0, 0.0, 0.0, 0.85 * a))
				draw_string(fnt, tpos, label_short, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, YEL_MAIN)

		# 7. Layout Editor selection highlight frame
		if is_selected_edit:
			var sel_r := Rect2(Vector2(1.0, 1.0), size - Vector2(2.0, 2.0))
			draw_rect(sel_r, Color(0.28, 0.84, 1.0, 0.98), false, 3.0)
			var cs := 10.0
			for cp in [
				sel_r.position,
				Vector2(sel_r.end.x - cs, sel_r.position.y),
				Vector2(sel_r.position.x, sel_r.end.y - cs),
				sel_r.end - Vector2(cs, cs),
			]:
				draw_rect(Rect2(cp, Vector2(cs, cs)), Color(0.98, 0.74, 0.12, 1.0), true)

	func _oct_poly(rc: Rect2, ch: float) -> PackedVector2Array:
		var x0 := rc.position.x
		var y0 := rc.position.y
		var x1 := rc.end.x
		var y1 := rc.end.y
		return PackedVector2Array([
			Vector2(x0 + ch, y0),
			Vector2(x1 - ch, y0),
			Vector2(x1, y0 + ch),
			Vector2(x1, y1 - ch),
			Vector2(x1 - ch, y1),
			Vector2(x0 + ch, y1),
			Vector2(x0, y1 - ch),
			Vector2(x0, y0 + ch),
		])

	func _draw_pixel_logo(center: Vector2, target_px: float, col_main: Color, col_hi: Color, col_sh: Color) -> void :
		var grid: Array[String] = _get_logo_grid(icon_kind)
		if grid.is_empty():
			return
		var rows := grid.size()
		var cols := grid[0].length()
		var cell := maxf(2.0, floorf(target_px / float(maxi(rows, cols))))
		var origin := Vector2(
			floorf(center.x - float(cols) * cell * 0.5),
			floorf(center.y - float(rows) * cell * 0.5)
		)
		# Pass 1: crisp 1-pixel offset shadow / emboss
		for y in range(rows):
			var row: String = grid[y]
			for x in range(cols):
				var ch_c := row[x]
				if ch_c == "#" or ch_c == "H":
					draw_rect(Rect2(origin + Vector2(x * cell + 1.5, y * cell + 1.5), Vector2(cell, cell)), col_sh, true)
		# Pass 2: main retro pixel-art emblem
		for y in range(rows):
			var row: String = grid[y]
			for x in range(cols):
				var ch_c := row[x]
				if ch_c == "#":
					draw_rect(Rect2(origin + Vector2(x * cell, y * cell), Vector2(cell, cell)), col_main, true)
				elif ch_c == "H":
					draw_rect(Rect2(origin + Vector2(x * cell, y * cell), Vector2(cell, cell)), col_hi, true)

	func _get_logo_grid(kind: String) -> Array[String]:
		match kind:
			"jump":
				# Retro industrial hydraulic jump-boot + boost arrow + coiled spring
				return [
					".......##.......",
					"......####......",
					".....######.....",
					".......##.......",
					"....######......",
					"....#HHHH#......",
					"....######......",
					"....#######.....",
					"....##########..",
					"...############.",
					"...############.",
					"....##..##..##..",
					".....########...",
					"....##......##..",
					".....########...",
					"................",
				]
			"interact":
				# Retro industrial gloved hand pressing a console switch
				return [
					"......####......",
					".....#HHHH#.....",
					"......####......",
					".......##.......",
					"......####......",
					"......#HH#......",
					"......####..##..",
					"......#########.",
					"..##..#########.",
					".####.#########.",
					".##############.",
					"..#############.",
					"...###########..",
					"....#########...",
					"....#HHHHHHH#...",
					"....#########...",
				]
			"sprint":
				# Retro running worker with hard-hat + speed lines
				return [
					".........####...",
					"........#HHHH#..",
					".........####...",
					"......#######...",
					".###.########...",
					".....####..##...",
					"..##..#####.....",
					".....#######....",
					"###..###..###...",
					"....###....###..",
					"...###......##..",
					"..###...........",
					".###............",
					"................",
					"..############..",
					"................",
				]
			"crouch":
				# Retro crouched worker ducking under an industrial beam
				return [
					".##############.",
					".#HHHHHHHHHHHH#.",
					"................",
					"......####......",
					".....#HHHH#.....",
					"......####......",
					"....########....",
					"...##########...",
					"...###....###...",
					"..####...####...",
					"..###....###....",
					"..####..####....",
					".#####..#####...",
					"................",
					"................",
					"................",
				]
			"rotate":
				# Retro 3D isometric crate + 360° orbit arrow around it
				return [
					".....######.....",
					"...##......##...",
					"..##...##...##..",
					".##..######..##.",
					"....##HHHH##....",
					"...####..####...",
					"...###.##.###...",
					"...###.##.###...",
					"...####..####...",
					"....########....",
					".##....##....##.",
					"..##........##..",
					"...###....###...",
					".....######..##.",
					"............###.",
					"................",
				]
			"reset":
				# Retro aligned 3D crate locked square inside 4 corner brackets
				return [
					".####......####.",
					".#............#.",
					".#............#.",
					".#...######...#.",
					"....##HHHH##....",
					"....########....",
					"....###..###....",
					"....###..###....",
					"....########....",
					"....########....",
					".#...######...#.",
					".#............#.",
					".#............#.",
					".####......####.",
					"................",
					"................",
				]
			"dist":
				# Retro crate/claw with bold UP & DOWN telescopic distance arrows
				return [
					".......##.......",
					"......####......",
					".....######.....",
					".......##.......",
					"....########....",
					"...##HHHHHH##...",
					"...##########...",
					"...###....###...",
					"...##########...",
					"...##########...",
					"....########....",
					".......##.......",
					".....######.....",
					"......####......",
					".......##.......",
					"................",
				]
			"pause":
				# Retro industrial gear framing bold pause bars
				return [
					"......####......",
					"..##..####..##..",
					".####.####.####.",
					"..##........##..",
					"....###..###....",
					"...####..####...",
					".#####.##.#####.",
					".#####.##.#####.",
					".#####.##.#####.",
					".#####.##.#####.",
					"...####..####...",
					"....###..###....",
					"..##........##..",
					".####.####.####.",
					"..##..####..##..",
					"......####......",
				]
			"sandbox":
				# Retro industrial sandbox toolbox / spawn cube with + emblem
				return [
					".....######.....",
					"....##HHHH##....",
					"..############..",
					".##..........##.",
					".##....##....##.",
					".##....##....##.",
					".##..######..##.",
					".##..#HHHH#..##.",
					".##..######..##.",
					".##....##....##.",
					".##....##....##.",
					".##..........##.",
					"..############..",
					"....########....",
					"................",
					"................",
				]
			"mic_on":
				# Retro industrial studio microphone (active / transmitting)
				return [
					"......####......",
					".....#HHHH#.....",
					".....######.....",
					".....######.....",
					".....######.....",
					".....######.....",
					"..##..####..##..",
					"..##........##..",
					"...##......##...",
					"....########....",
					".......##.......",
					".......##.......",
					"....########....",
					"....########....",
					"................",
					"................",
				]
			"throw":
				# Retro industrial forward-launch throw arrow + speed trails
				return [
					"................",
					"........#######.",
					".........HHHH##.",
					"..........###H#.",
					".........####H#.",
					"........#####.#.",
					".......####..##.",
					"......####......",
					"..##.####.......",
					"....####........",
					"...####.........",
					".####...........",
					"..##..##........",
					".....##.........",
					"................",
					"................",
				]
			"mic_off":
				# Retro industrial microphone crossed out (muted)
				return [
					".##...####......",
					"..##.#HHHH#.....",
					"...########.....",
					"....#######.....",
					".....######.....",
					".....#######....",
					"..##..####.##...",
					"..##........##..",
					"...##......####.",
					"....########.##.",
					".......##.....##",
					".......##.......",
					"....########....",
					"....########....",
					"................",
					"................",
				]
			"equip":
				return [
					"................",
					"......####......",
					".....######.....",
					"....##....##....",
					"....##.##.##....",
					"......####......",
					".......##.......",
					"......####......",
					"......####......",
					".......##.......",
					".......##.......",
					".......##.......",
					"......####......",
					"......####......",
					"................",
					"................",
				]
			"torch":
				return [
					"................",
					".....##..##.....",
					"...##......##...",
					"................",
					"....########....",
					"....########....",
					".....######.....",
					"......####......",
					"......####......",
					"......####......",
					"......####......",
					"......####......",
					"......####......",
					".....######.....",
					"................",
					"................",
				]
			"snap":
				return [
					"................",
					"..##..##..##..##",
					"..##..##..##..##",
					"................",
					"..##..######..##",
					"..##..#....#..##",
					"......#.##.#....",
					"..##..#.##.#..##",
					"..##..#....#..##",
					"......######....",
					"..##..##..##..##",
					"..##..##..##..##",
					"................",
					"..##..##..##..##",
					"................",
					"................",
				]
			"tier":
				return [
					"................",
					"..........####..",
					"..........####..",
					"..........####..",
					"......########..",
					"......########..",
					"......########..",
					"..############..",
					"..############..",
					"..############..",
					"..############..",
					"..############..",
					"..############..",
					"................",
					"................",
					"................",
				]
		return []


class FloatingJoystickVisual extends Control:
	var origin: Vector2 = Vector2.ZERO
	var knob_offset: Vector2 = Vector2.ZERO
	var max_radius: float = 82.0
	var vis_alpha: float = 0.0

	func _draw() -> void :
		if vis_alpha <= 0.01:
			return
		var a := vis_alpha
		var ring_col := Color(0.98, 0.74, 0.12, 0.72 * a)
		# Retro CRT octagonal pad base
		var r := max_radius
		var ch := r * 0.36
		var rect := Rect2(origin - Vector2(r, r), Vector2(r * 2.0, r * 2.0))
		var pts := PackedVector2Array([
			Vector2(rect.position.x + ch, rect.position.y),
			Vector2(rect.end.x - ch, rect.position.y),
			Vector2(rect.end.x, rect.position.y + ch),
			Vector2(rect.end.x, rect.end.y - ch),
			Vector2(rect.end.x - ch, rect.end.y),
			Vector2(rect.position.x + ch, rect.end.y),
			Vector2(rect.position.x, rect.end.y - ch),
			Vector2(rect.position.x, rect.position.y + ch),
		])
		draw_colored_polygon(pts, Color(0.03, 0.04, 0.05, 0.56 * a))
		# Subtle horizontal CRT scanlines inside pad
		var scan := Color(0.98, 0.74, 0.12, 0.07 * a)
		var sy := rect.position.y + 8.0
		while sy < rect.end.y - 6.0:
			var dy := absf(sy - origin.y)
			var half_w := minf(r - 4.0, (r + (r - ch)) - dy - 4.0)
			if half_w > 6.0:
				draw_line(Vector2(origin.x - half_w, sy), Vector2(origin.x + half_w, sy), scan, 1.0, false)
			sy += 6.0
		# Octagonal retro border + cardinal pixel arrows
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, ring_col, 2.0, false)
		for ang in [0.0, PI * 0.5, PI, PI * 1.5]:
			var dir := Vector2(cos(ang), sin(ang))
			draw_line(origin + dir * (r - 12.0), origin + dir * (r - 4.0), Color(0.98, 0.74, 0.12, 0.55 * a), 2.0, false)
		# Retro crosshair center
		draw_line(origin + Vector2(-8, 0), origin + Vector2(8, 0), Color(1.0, 1.0, 1.0, 0.20 * a), 1.5, false)
		draw_line(origin + Vector2(0, -8), origin + Vector2(0, 8), Color(1.0, 1.0, 1.0, 0.20 * a), 1.5, false)
		# Crisp retro beveled square-octagon knob
		var kp := origin + knob_offset
		var kr := 24.0
		var kch := 7.0
		var krect := Rect2(kp - Vector2(kr, kr), Vector2(kr * 2.0, kr * 2.0))
		var kpts := PackedVector2Array([
			Vector2(krect.position.x + kch, krect.position.y),
			Vector2(krect.end.x - kch, krect.position.y),
			Vector2(krect.end.x, krect.position.y + kch),
			Vector2(krect.end.x, krect.end.y - kch),
			Vector2(krect.end.x - kch, krect.end.y),
			Vector2(krect.position.x + kch, krect.end.y),
			Vector2(krect.position.x, krect.end.y - kch),
			Vector2(krect.position.x, krect.position.y + kch),
		])
		draw_colored_polygon(kpts, Color(0.08, 0.10, 0.12, 0.90 * a))
		var kclosed := kpts.duplicate()
		kclosed.append(kpts[0])
		draw_polyline(kclosed, Color(0.98, 0.74, 0.12, 0.95 * a), 2.2, false)
		draw_rect(Rect2(kp - Vector2(5, 5), Vector2(10, 10)), Color(0.98, 0.74, 0.12, 0.95 * a), true)


class TapRippleVisual extends Control:
	var ripples: Array[Dictionary] = [] # {pos, col, age, dur}

	func spawn(p: Vector2, col: Color) -> void :
		ripples.append({"pos": p, "col": col, "age": 0.0, "dur": 0.28})
		queue_redraw()

	func _process(delta: float) -> void :
		if ripples.is_empty():
			return
		var i := ripples.size() - 1
		while i >= 0:
			ripples[i]["age"] = float(ripples[i]["age"]) + delta
			if float(ripples[i]["age"]) >= float(ripples[i]["dur"]):
				ripples.remove_at(i)
			i -= 1
		queue_redraw()

	func _draw() -> void :
		for r in ripples:
			var t: float = clampf(float(r["age"]) / float(r["dur"]), 0.0, 1.0)
			var col: Color = r["col"]
			col.a = (1.0 - t) * 0.85
			var rad: float = lerpf(12.0, 46.0, t)
			draw_arc(r["pos"], rad, 0.0, TAU, 24, col, 2.4 * (1.0 - t * 0.5), true)


func _ready() -> void :
	name = "TouchControlsHUD"
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().set_quit_on_go_back(false)
	_setup_hud_font()
	_touch_auto_active = OS.has_feature("android") and (not InputManager or not InputManager.using_gamepad)
	_build_ui()
	_load_touch_layout()
	if LocalizationManager and not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	_on_locale_changed("")
	_update_visibility()


func _setup_hud_font() -> void :
	if PIXEL_FONT != null:
		var fv := FontVariation.new()
		fv.base_font = PIXEL_FONT
		var sys_f := SystemFont.new()
		sys_f.font_names = PackedStringArray(["sans-serif", "Roboto", "Noto Sans", "Noto Sans CJK SC", "Arial"])
		fv.fallbacks = [sys_f]
		_hud_font = fv
	else:
		_hud_font = SystemFont.new()


func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_android_back()


func _handle_android_back() -> void :
	if _edit_mode:
		close_layout_editor(true)
		return
	if MenuManager:
		if MenuManager.sandbox_panel_displayed:
			var sp := get_tree().get_first_node_in_group("SandboxPanel")
			if sp and sp.has_method("close"):
				sp.close()
			return
		if MenuManager.upgrade_ui_displayed:
			var up := get_tree().get_first_node_in_group("UpgradeUI")
			if up and up.has_method("hide_menu"):
				up.hide_menu()
			return
		if MenuManager.current_menu != null:
			# Do not accidentally quit from Main Menu on a stray back swipe
			if not MenuManager.current_menu.is_in_group("MainMenu") and MenuManager.current_menu.name != "MainMenu":
				if MenuManager.has_method("go_back"):
					MenuManager.go_back()
				else:
					_pulse_action("ui_cancel", 0.08)
			return
	# Sur le Menu Principal (ex: sous-menu Coop / Mode / Mensuel ouvert), ferme juste le sous-menu sans quitter l'app !
	var mm := get_tree().get_first_node_in_group("MainMenu")
	if mm != null and is_instance_valid(mm):
		for sub_name in ["coop_menu", "mode_menu", "monthly_menu"]:
			var sub = mm.get(sub_name)
			if sub != null and is_instance_valid(sub) and sub.visible and sub.has_method("go_back"):
				sub.go_back()
				return
		return
	if GameState and GameState.is_game_started:
		_trigger_pause()


func _on_locale_changed(_loc: String) -> void :
	if not LocalizationManager:
		return
	if _btn_jump: _btn_jump.label_short = LocalizationManager.tr_ui("BTN_JUMP"); _btn_jump.queue_redraw()
	if _btn_interact: _btn_interact.label_short = LocalizationManager.tr_ui("BTN_USE"); _btn_interact.queue_redraw()
	if _btn_sprint: _btn_sprint.label_short = LocalizationManager.tr_ui("BTN_SPRINT"); _btn_sprint.queue_redraw()
	if _btn_crouch: _btn_crouch.label_short = LocalizationManager.tr_ui("BTN_CROUCH"); _btn_crouch.queue_redraw()
	if _btn_rot: _btn_rot.label_short = LocalizationManager.tr_ui("BTN_ROT"); _btn_rot.queue_redraw()
	if _btn_reset: _btn_reset.label_short = LocalizationManager.tr_ui("BTN_RESET"); _btn_reset.queue_redraw()
	if _btn_dist: _btn_dist.label_short = LocalizationManager.tr_ui("BTN_DIST"); _btn_dist.queue_redraw()
	if _btn_throw:
		var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
		_btn_throw.label_short = String(THROW_LBL_I18N.get(loc, "THROW"))
		_btn_throw.queue_redraw()
	var _loc_ctx := LocalizationManager.get_locale() if LocalizationManager else "en"
	if _btn_equip:
		_btn_equip.label_short = String(EQUIP_LBL_I18N.get(_loc_ctx, "EQUIP"))
		_btn_equip.queue_redraw()
	if _btn_torch:
		_btn_torch.label_short = String(TORCH_LBL_I18N.get(_loc_ctx, "LIGHT"))
		_btn_torch.queue_redraw()
	if _btn_snap:
		_btn_snap.label_short = String(SNAP_LBL_I18N.get(_loc_ctx, "SNAP"))
		_btn_snap.queue_redraw()
	if _btn_snap_tier:
		_btn_snap_tier.label_short = String(TIER_LBL_I18N.get(_loc_ctx, "STEP"))
		_btn_snap_tier.queue_redraw()
	if _upgrade_back_btn:
		_upgrade_back_btn.text = LocalizationManager.tr_ui("BTN_BACK")


func _build_ui() -> void :
	_root_ctrl = Control.new()
	_root_ctrl.name = "TouchRoot"
	_root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root_ctrl)
	_apply_safe_area_insets()
	var _vp := get_viewport()
	if _vp and not _vp.size_changed.is_connected(_apply_safe_area_insets):
		_vp.size_changed.connect(_apply_safe_area_insets)

	_joy_visual = FloatingJoystickVisual.new()
	_joy_visual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_joy_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_visual.max_radius = JOY_MAX_RADIUS
	_root_ctrl.add_child(_joy_visual)

	_ripple_visual = TapRippleVisual.new()
	_ripple_visual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ripple_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.add_child(_ripple_visual)

	# --- 4 PERMANENT ACTION MEDALLIONS (Right thumb zone, right edge aligned with top-right Pause button at -22) ---
	# 1. SAUT (primary thumb home, large 114x114 — right edge = -22, aligned with Pause!)
	_btn_jump = _add_btn("jump", "jump", "SAUT", COL_AMBER, Vector2(114, 114), Vector2(-136, -158), Control.PRESET_BOTTOM_RIGHT, false)
	# 2. INTERAGIR (large 104x104, CRT green, left of SAUT)
	_btn_interact = _add_btn("interact", "interact", "USE", COL_CRT_GREEN, Vector2(104, 104), Vector2(-264, -154), Control.PRESET_BOTTOM_RIGHT, false)
	# 3. SPRINT (comfortable 98x98, centered above SAUT — supports HOLD + DRAG CAMERA!)
	_btn_sprint = _add_btn("sprint", "sprint", "SPRINT", COL_ORANGE, Vector2(98, 98), Vector2(-128, -276), Control.PRESET_BOTTOM_RIGHT, false)
	# 4. ACCROUPIR (intentionally small 68x68, bottom-left of USE)
	_btn_crouch = _add_btn("crouch", "crouch", "BAS", COL_STEEL, Vector2(68, 68), Vector2(-356, -118), Control.PRESET_BOTTOM_RIGHT, false)

	# --- CONTEXTUAL HELD-OBJECT MEDALLIONS (Clean grid, zero overlap!) ---
	# 5. ROTATION LIBRE (hold + drag to rotate held object)
	_btn_rot = _add_btn("mMouse", "rotate", "ROT", COL_CYAN, Vector2(86, 86), Vector2(-255, -274), Control.PRESET_BOTTOM_RIGHT, true)
	# 6. REINITIALISER ROTATION (tap to reset orientation)
	_btn_reset = _add_btn("reset", "reset", "RESET", COL_STEEL, Vector2(86, 86), Vector2(-365, -234), Control.PRESET_BOTTOM_RIGHT, true)
	# 7. DISTANCE / MOLETTE (hold + drag UP = scroll_up, DOWN = scroll_down)
	_btn_dist = _add_btn("__dist__", "dist", "DIST", COL_AMBER, Vector2(86, 86), Vector2(-122, -382), Control.PRESET_BOTTOM_RIGHT, true)
	# 8. JETER / THROW (96x96 placé au-dessus de ROT / à gauche de DIST — uniquement quand objet en main + Lancer débloqué)
	_btn_throw = _add_btn("rMouse", "throw", "JETER", COL_ORANGE, Vector2(96, 96), Vector2(-260, -388), Control.PRESET_BOTTOM_RIGHT, true)
	# 9. ÉQUIPER / EQUIP (88x88 — placé proprement à GAUCHE de BAS et RESET, aligné en bas, zéro chevauchement !)
	_btn_equip = _add_btn("equip", "equip", "ÉQUIP.", COL_CRT_GREEN, Vector2(88, 88), Vector2(-475, -138), Control.PRESET_BOTTOM_RIGHT, true)
	# 10. SNAP GRID (82x82 — uniquement quand objet tenu + upgrade Snap Grid débloquée)
	_btn_snap = _add_btn("rotate", "snap", "GRILLE", COL_CYAN, Vector2(82, 82), Vector2(-363, -338), Control.PRESET_BOTTOM_RIGHT, true)
	# 11. PALIER SNAP (74x74 — uniquement quand le mode Snap Grid est actif)
	_btn_snap_tier = _add_btn("action", "tier", "PALIER", COL_AMBER, Vector2(74, 74), Vector2(-359, -430), Control.PRESET_BOTTOM_RIGHT, true)

	# Discreet top-right Pause button (shifted cleanly BELOW the top-right $ dollar counter, right edge = -22)
	_btn_pause = _add_btn("esc", "pause", "", COL_STEEL, Vector2(62, 62), Vector2(-84, 134), Control.PRESET_TOP_RIGHT, false)
	# Contextual Flashlight / UV Lamp button (right edge = -22, aligned with Pause!)
	_btn_torch = _add_btn("torch", "torch", "LAMPE", COL_AMBER, Vector2(72, 72), Vector2(-94, 212), Control.PRESET_TOP_RIGHT, false)
	_btn_torch.visible = false
	_btn_torch.fade_alpha = 0.0
	# Discreet Sandbox panel button (visible ONLY in Sandbox mode, right beside Pause!)
	_btn_sandbox = _add_btn("__sandbox__", "sandbox", "", COL_CYAN, Vector2(62, 62), Vector2(-156, 134), Control.PRESET_TOP_RIGHT, false)
	_btn_sandbox.visible = false
	_btn_sandbox.fade_alpha = 0.0
	# Dedicated Voice Chat Mic Medallion (visible ONLY in Online EOS multiplayer with voice active!)
	_btn_mic = _add_btn("__mic__", "mic_off", "MIC", COL_CRT_GREEN, Vector2(76, 76), Vector2(-244, 134), Control.PRESET_TOP_RIGHT, false)
	_btn_mic.visible = false
	_btn_mic.fade_alpha = 0.0

	# Dedicated Touch Back/ESC button shown whenever ANY overlay (Upgrade Terminal OR Sandbox Panel) is open
	_upgrade_back_layer = CanvasLayer.new()
	_upgrade_back_layer.name = "UpgradeBackLayer"
	_upgrade_back_layer.layer = 115
	_upgrade_back_layer.visible = false
	add_child(_upgrade_back_layer)

	if PostProcessManager and PostProcessManager.has_method("get_hud_theme_color"):
		apply_theme_color(PostProcessManager.get_hud_theme_color())


func apply_theme_color(col: Color) -> void :
	for b in [_btn_jump, _btn_sprint, _btn_dist, _btn_snap_tier, _btn_torch]:
		if b != null and is_instance_valid(b):
			b.accent_color = col
			b.queue_redraw()

	_upgrade_back_btn = Button.new()
	_upgrade_back_btn.name = "UpgradeBackButton"
	_upgrade_back_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_upgrade_back_btn.offset_left = -225.0
	_upgrade_back_btn.offset_top = 18.0
	_upgrade_back_btn.offset_right = -18.0
	_upgrade_back_btn.offset_bottom = 76.0
	if _hud_font:
		_upgrade_back_btn.add_theme_font_override("font", _hud_font)
	elif PIXEL_FONT:
		_upgrade_back_btn.add_theme_font_override("font", PIXEL_FONT)
	_upgrade_back_btn.add_theme_font_size_override("font_size", 18)
	_upgrade_back_btn.add_theme_color_override("font_color", COL_AMBER)
	_upgrade_back_btn.add_theme_color_override("font_pressed_color", Color(0.05, 0.05, 0.06, 1.0))
	var sb_n := StyleBoxFlat.new()
	sb_n.bg_color = Color(0.09, 0.095, 0.11, 0.92)
	sb_n.border_color = COL_AMBER
	sb_n.set_border_width_all(2)
	sb_n.set_corner_radius_all(4)
	var sb_p := sb_n.duplicate()
	sb_p.bg_color = COL_AMBER
	_upgrade_back_btn.add_theme_stylebox_override("normal", sb_n)
	_upgrade_back_btn.add_theme_stylebox_override("hover", sb_n)
	_upgrade_back_btn.add_theme_stylebox_override("focus", sb_n)
	_upgrade_back_btn.add_theme_stylebox_override("pressed", sb_p)
	_upgrade_back_btn.pressed.connect(_on_upgrade_back_pressed)
	_upgrade_back_layer.add_child(_upgrade_back_btn)


func _on_upgrade_back_pressed() -> void :
	if MenuManager and MenuManager.sandbox_panel_displayed:
		var sp := get_tree().get_first_node_in_group("SandboxPanel")
		if sp and sp.has_method("close"):
			sp.close()
			return
	if MenuManager and MenuManager.upgrade_ui_displayed:
		var up := get_tree().get_first_node_in_group("UpgradeUI")
		if up and up.has_method("hide_menu"):
			up.hide_menu()
			return
	_pulse_action("ui_cancel", 0.08)


func _trigger_sandbox() -> void :
	var sp := get_tree().get_first_node_in_group("SandboxPanel")
	if sp:
		if sp.has_method("is_open") and sp.is_open():
			if sp.has_method("close"):
				sp.close()
		elif sp.has_method("open"):
			sp.open()
		return
	_pulse_action("sandbox_menu", 0.08)


func _apply_safe_area_insets() -> void :
	if _root_ctrl == null:
		return
	var vp := get_viewport()
	if vp == null:
		return
	var vp_sz := vp.get_visible_rect().size
	if vp_sz.x <= 10.0 or vp_sz.y <= 10.0:
		return
	var ins: Dictionary = PostProcessManager.get_real_safe_insets(vp_sz) if (PostProcessManager and PostProcessManager.has_method("get_real_safe_insets")) else {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
	var has_round: bool = bool(ins.get("has_rounded_corners", false))
	var pad_l := float(ins.get("left", 0.0)) if (has_round or float(ins.get("left", 0.0)) > 8.0) else 0.0
	var pad_t := float(ins.get("top", 0.0)) if (has_round or float(ins.get("top", 0.0)) > 8.0) else 0.0
	var pad_r := float(ins.get("right", 0.0)) if (has_round or float(ins.get("right", 0.0)) > 8.0) else 0.0
	var pad_b := float(ins.get("bottom", 0.0)) if (has_round or float(ins.get("bottom", 0.0)) > 8.0) else 0.0
	_root_ctrl.offset_left = pad_l
	_root_ctrl.offset_top = pad_t
	_root_ctrl.offset_right = -pad_r
	_root_ctrl.offset_bottom = -pad_b


func _add_btn(action: String, kind: String, lbl: String, col: Color, sz: Vector2, offset: Vector2, preset: Control.LayoutPreset, contextual: bool) -> TacticalMedallion:
	var b := TacticalMedallion.new()
	b.action_name = action
	b.icon_kind = kind
	b.label_short = lbl
	b.accent_color = col
	b.is_contextual = contextual
	b.draw_font = _hud_font
	b.show_label = touch_show_labels
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_anchors_preset(preset)
	b.default_offset = offset
	b.default_size = sz
	b.btn_scale = 1.0
	b.offset_left = offset.x
	b.offset_top = offset.y
	b.offset_right = offset.x + sz.x
	b.offset_bottom = offset.y + sz.y
	if contextual:
		b.visible = false
		b.fade_alpha = 0.0
		_contextual_buttons.append(b)
	_root_ctrl.add_child(b)
	_buttons.append(b)
	return b


func set_preview_visible(enable: bool) -> void :
	_preview_force_visible = enable
	visible = enable
	if enable:
		_holding_object = true
		_context_alpha = 1.0
		for b in _contextual_buttons:
			b.visible = true
			b.fade_alpha = 1.0
			b.queue_redraw()
		if _joy_visual:
			_joy_visual.origin = Vector2(210.0, get_viewport().get_visible_rect().size.y - 165.0)
			_joy_visual.knob_offset = Vector2(30.0, -22.0)
			_joy_visual.vis_alpha = 0.90
			_joy_visual.queue_redraw()


func _get_main_cam() -> Node:
	if _cached_cam == null or not is_instance_valid(_cached_cam) or not _cached_cam.is_inside_tree():
		_cached_cam = get_tree().get_first_node_in_group("main_camera")
	return _cached_cam


func _is_holding_object() -> bool:
	if _preview_force_visible:
		return true
	var cam := _get_main_cam()
	if cam != null:
		var obj: Variant = cam.get("picked_object")
		return obj != null and is_instance_valid(obj)
	return false


func _should_be_visible() -> bool:
	if _edit_mode:
		return true
	if _preview_force_visible:
		return true
	if not PostProcessManager:
		return false
	var mode: int = PostProcessManager.touch_controls_mode # 0=Auto, 1=Activé, 2=Désactivé
	if mode == 2:
		return false
	if not _touch_auto_active:
		return false
	# Show touch controls whenever the playable 3D world camera exists (including inside the starting elevator!)
	var in_world := _get_main_cam() != null
	if not in_world and (not GameState or not GameState.is_game_started):
		return false
	if MenuManager and (MenuManager.game_paused or MenuManager.current_menu != null or MenuManager.is_overlay_open()):
		return false
	return true


func _is_upgrade_unlocked(key: String) -> bool:
	if _preview_force_visible:
		return true
	if GameState and GameState.upgrades.has(key):
		return int(GameState.upgrades[key].get("level", 0)) > 0
	return false


func _needs_use_button() -> bool:
	if _preview_force_visible:
		return true
	var cam := _get_main_cam()
	if cam == null:
		return false
	# Show USE only when holding an equipped tool, holding a radio, or aiming at a toggle/radio/rack/equipable
	if cam.get("equipped_item") != null:
		return true
	var picked_obj: Variant = cam.get("picked_object")
	if picked_obj != null and is_instance_valid(picked_obj) and picked_obj is Node and (picked_obj as Node).is_in_group("radio"):
		return true
	var hov: Variant = cam.get("hovered_object")
	if hov != null and is_instance_valid(hov) and (hov.is_in_group("toggle") or hov.is_in_group("radio") or hov.is_in_group("equipable") or hov.is_in_group("rack")):
		return true
	var ray: Variant = cam.get("interact_ray")
	if ray is RayCast3D and (ray as RayCast3D).is_colliding():
		var col: Object = (ray as RayCast3D).get_collider()
		if is_instance_valid(col) and col is Node and ((col as Node).is_in_group("toggle") or (col as Node).is_in_group("radio") or (col as Node).is_in_group("rack")):
			return true
	# Auto-Rack: show USE when Panel Rack is unlocked and player can store/withdraw a panel (no separate RACK button needed!)
	if _should_use_rack(cam):
		return true
	return false


func _should_use_rack(cam: Node) -> bool:
	if GameState == null or not GameState.has_method("panel_rack_capacity"):
		return false
	if int(GameState.panel_rack_capacity()) <= 0:
		return false
	var picked: Variant = cam.get("picked_object")
	var equipped: Variant = cam.get("equipped_item")
	# Hands empty and rack has stored panels -> withdraw via USE
	if picked == null and equipped == null and not GameState.panel_stack.is_empty():
		var ray: Variant = cam.get("interact_ray")
		if ray is RayCast3D and (ray as RayCast3D).is_colliding():
			var col: Object = (ray as RayCast3D).get_collider()
			if is_instance_valid(col) and col is Node and ((col as Node).is_in_group("toggle") or (col as Node).is_in_group("radio")):
				return false
		return true
	# Aiming at a rackable panel while rack has room -> store via USE
	if GameState.panel_stack.size() < int(GameState.panel_rack_capacity()):
		var ray2: Variant = cam.get("interact_ray")
		if ray2 is RayCast3D and (ray2 as RayCast3D).is_colliding():
			var col2: Object = (ray2 as RayCast3D).get_collider()
			if is_instance_valid(col2) and cam.has_method("_is_rackable") and bool(cam.call("_is_rackable", col2)):
				return true
	return false


func _needs_equip_button() -> bool:
	if _preview_force_visible:
		return true
	if not _is_upgrade_unlocked("equip"):
		return false
	var cam := _get_main_cam()
	if cam == null:
		return false
	if cam.get("equipped_item") != null:
		return true
	var picked: Variant = cam.get("picked_object")
	if picked != null and is_instance_valid(picked) and picked is Node and (picked as Node).is_in_group("equipable"):
		return true
	var hov: Variant = cam.get("hovered_object")
	if hov != null and is_instance_valid(hov) and hov is Node and (hov as Node).is_in_group("equipable"):
		return true
	return false


func _is_snap_active() -> bool:
	if _preview_force_visible:
		return true
	var cam := _get_main_cam()
	if cam == null:
		return false
	return bool(cam.get("snap_mode"))


func _update_btn_fade(b: TacticalMedallion, want: bool, delta: float) -> void :
	if b == null:
		return
	var target := 1.0 if want else 0.0
	if not is_equal_approx(b.fade_alpha, target) or b.visible != (b.fade_alpha > 0.02):
		b.fade_alpha = move_toward(b.fade_alpha, target, delta * 9.0)
		b.visible = b.fade_alpha > 0.02
		b.queue_redraw()
		if not b.visible and b.touch_id != -1:
			if b == _btn_sprint:
				_sprint_touch_id = -1
				_set_action("sprint", false)
			elif b == _btn_rot:
				_rot_touch_id = -1
				_set_action("mMouse", false)
			elif b == _btn_dist:
				_dist_touch_id = -1
			else:
				_set_action(b.action_name, false)
			b.touch_id = -1
			b.is_down = false


func _update_visibility() -> void :
	# Update dedicated Overlay Back/ESC button visibility independently (UpgradeUI OR SandboxPanel)
	if _upgrade_back_layer:
		var show_up_back: bool = (
			MenuManager != null
			and MenuManager.is_overlay_open()
			and PostProcessManager != null
			and PostProcessManager.touch_controls_mode != 2
			and _touch_auto_active
		)
		_upgrade_back_layer.visible = show_up_back

	var want := _should_be_visible()
	if visible != want:
		visible = want
		if not visible:
			_release_all_touches()


func _release_all_touches() -> void :
	_joy_touch_id = -1
	_look_touch_id = -1
	_look_delta_pending = Vector2.ZERO
	_look_delta_smoothed = Vector2.ZERO
	_sprint_touch_id = -1
	_rot_touch_id = -1
	_dist_touch_id = -1
	_dist_accum_y = 0.0
	_joy_alpha = 0.0
	for b in _buttons:
		b.touch_id = -1
		b.is_down = false
	for act in _active_actions.keys():
		if _active_actions[act]:
			Input.action_release(act)
	_active_actions.clear()
	_pulse_timers.clear()
	if _joy_visual:
		_joy_visual.vis_alpha = 0.0
		_joy_visual.queue_redraw()


func _set_action(act: String, pressed: bool, strength: float = 1.0) -> void :
	if act == "" or act.begins_with("__"):
		return
	var was: bool = bool(_active_actions.get(act, false))
	if pressed:
		_active_actions[act] = true
		# Dispatch InputEventAction so BOTH _input/_unhandled_input (event.is_action_pressed)
		# AND polling (Input.is_action_pressed / is_action_just_pressed) work reliably!
		if not was:
			var ev := InputEventAction.new()
			ev.action = act
			ev.pressed = true
			ev.strength = strength
			Input.parse_input_event(ev)
		else:
			Input.action_press(act, strength)
	elif was:
		_active_actions[act] = false
		var ev := InputEventAction.new()
		ev.action = act
		ev.pressed = false
		ev.strength = 0.0
		Input.parse_input_event(ev)


func _trigger_pause() -> void :
	if MenuManager and MenuManager.game_paused:
		return
	var cam := get_tree().get_first_node_in_group("main_camera")
	if is_instance_valid(cam) and cam.get("rotation_mode"):
		if cam.has_method("_exit_rotation_mode"):
			cam._exit_rotation_mode()
		return
	if MenuManager and MenuManager.sandbox_panel_displayed:
		var sp := get_tree().get_first_node_in_group("SandboxPanel")
		if sp and sp.has_method("close"):
			sp.close()
		return
	if MenuManager and MenuManager.upgrade_ui_displayed:
		var up := get_tree().get_first_node_in_group("UpgradeUI")
		if up and up.has_method("hide_menu"):
			up.hide_menu()
		return
	if GameProgression and GameProgression.can_pause and MenuManager:
		var pause_menu := get_tree().get_first_node_in_group("PauseMenu")
		if pause_menu:
			MenuManager.open_menu(pause_menu)
			return
	# Fallback: dispatch esc InputEventAction
	_pulse_action("esc", 0.06)


func _pulse_action(act: String, duration: float = 0.06) -> void :
	var ev := InputEventAction.new()
	ev.action = act
	ev.pressed = true
	ev.strength = 1.0
	Input.parse_input_event(ev)
	_active_actions[act] = true
	_pulse_timers.append({"action": act, "remaining": duration})


func _emit_scroll(up: bool) -> void :
	var ev := InputEventAction.new()
	ev.action = "scroll_up" if up else "scroll_down"
	ev.pressed = true
	Input.parse_input_event(ev)


func _haptic(ms: int = 12) -> void :
	if haptics_enabled and OS.has_feature("android"):
		Input.vibrate_handheld(ms)


func set_touch_sensitivity(mult: float) -> void :
	touch_look_sens_mult = clampf(mult, 0.5, 2.5)
	_save_touch_layout()


func set_haptics_enabled(en: bool) -> void :
	haptics_enabled = en
	_save_touch_layout()
	if en:
		_haptic(14)


func set_touch_invert_y(en: bool) -> void :
	touch_invert_y = en
	_save_touch_layout()


func set_touch_show_labels(en: bool) -> void :
	touch_show_labels = en
	for b in _buttons:
		b.show_label = en
		b.queue_redraw()
	_save_touch_layout()


func _send_camera_delta(rel: Vector2, is_object_rot: bool = false) -> void :
	if rel.length_squared() <= 0.0:
		return
	var scaled := rel * (TOUCH_LOOK_SENS * touch_look_sens_mult)
	var cam := get_tree().get_first_node_in_group("main_camera")
	if is_instance_valid(cam):
		# Ensure main_camera uses mouse_motion_this_frame (not gamepad stick) when rotating objects via touch
		if InputManager and InputManager.using_gamepad:
			InputManager.using_gamepad = false
		if is_object_rot or (Input.is_action_pressed("mMouse") and cam.get("picked_object") != null):
			var cur_mm: Variant = cam.get("mouse_motion_this_frame")
			if cur_mm is Vector2:
				cam.set("mouse_motion_this_frame", cur_mm + scaled)
			return
		# Direct camera rotation on Android (bypasses Input.MOUSE_MODE_CAPTURED gate which isn't active on touchscreen!)
		if cam.get("locked"):
			return
		if MenuManager and (MenuManager.current_menu != null or MenuManager.game_paused or MenuManager.is_overlay_open()):
			return
		var player: Node = cam.get("player_controller")
		if is_instance_valid(player) and player is Node3D:
			var sens: float = 0.003
			var raw_sens: Variant = player.get("MOUSE_SENSITIVITY")
			if raw_sens is float or raw_sens is int:
				sens = float(raw_sens)
			var x_mult := 1.0
			var y_mult := -1.0 if touch_invert_y else 1.0
			(player as Node3D).rotate_y(-scaled.x * sens * x_mult)
			(cam as Node3D).rotate_x(-scaled.y * sens * y_mult)
			(cam as Node3D).rotation.x = clampf((cam as Node3D).rotation.x, -PI * 0.5, PI * 0.5)
			return
	# Fallback to InputEventMouseMotion
	var mm := InputEventMouseMotion.new()
	mm.relative = scaled
	Input.parse_input_event(mm)


func _process(delta: float) -> void :
	# v1.5.9: Smooth touch camera look (filters out raw digitizer micro-jitter / tremor on Android!)
	if _look_delta_pending.length_squared() > 0.0001 or _look_delta_smoothed.length_squared() > 0.0001:
		var alpha := 1.0 - exp(-LOOK_SMOOTH_RATE * delta)
		var step := _look_delta_pending * alpha
		_look_delta_pending -= step
		_look_delta_smoothed = _look_delta_smoothed.lerp(step, clampf(alpha * 1.15, 0.25, 1.0))
		if _look_delta_smoothed.length_squared() > 0.0004:
			_send_camera_delta(_look_delta_smoothed)
		else:
			_look_delta_smoothed = Vector2.ZERO
		if _look_delta_pending.length_squared() <= 0.0004:
			_look_delta_pending = Vector2.ZERO

	# Update tap/double-tap pulse releases
	var pi := _pulse_timers.size() - 1
	while pi >= 0:
		_pulse_timers[pi]["remaining"] = float(_pulse_timers[pi]["remaining"]) - delta
		if float(_pulse_timers[pi]["remaining"]) <= 0.0:
			var act: String = String(_pulse_timers[pi]["action"])
			var rev := InputEventAction.new()
			rev.action = act
			rev.pressed = false
			rev.strength = 0.0
			Input.parse_input_event(rev)
			_active_actions[act] = false
			_pulse_timers.remove_at(pi)
		pi -= 1

	_update_visibility()
	if not visible or _preview_force_visible or _edit_mode:
		return

	# Smooth joystick fade in/out
	var target_a := 1.0 if _joy_touch_id != -1 else 0.0
	if not is_equal_approx(_joy_alpha, target_a):
		_joy_alpha = move_toward(_joy_alpha, target_a, delta * 9.0)
		_joy_visual.vis_alpha = _joy_alpha
		_joy_visual.queue_redraw()

	# Throttled contextual state polling (~15 Hz) to save mobile CPU while keeping fade animations at full FPS!
	_ctx_poll_accum += delta
	if _ctx_poll_accum >= CTX_POLL_INTERVAL:
		_ctx_poll_accum = 0.0
		_holding_object = _is_holding_object()
		_want_jump = _is_upgrade_unlocked("jump")
		_want_sprint = _is_upgrade_unlocked("sprint")
		_want_crouch = _is_upgrade_unlocked("crouch")
		_want_interact = _needs_use_button()
		_want_reset = _holding_object and _is_upgrade_unlocked("reset_rotation")
		_want_throw = _holding_object and _is_upgrade_unlocked("throw")
		_want_equip = _needs_equip_button()
		var snap_unlocked := _is_upgrade_unlocked("snap_grid")
		_want_snap = _holding_object and snap_unlocked
		_want_snap_tier = _want_snap and _is_snap_active()
		_want_torch = _preview_force_visible or (GameState != null and (bool(GameState.get("torch_unlocked")) or bool(GameState.get("uv_unlocked"))))
		_want_sandbox = GameState != null and GameState.sandbox_mode
		_want_mic = EOSManager != null and EOSManager.is_voice_hud_visible()

	_update_btn_fade(_btn_jump, _want_jump, delta)
	_update_btn_fade(_btn_sprint, _want_sprint, delta)
	_update_btn_fade(_btn_crouch, _want_crouch, delta)
	_update_btn_fade(_btn_interact, _want_interact, delta)
	_update_btn_fade(_btn_rot, _holding_object, delta)
	_update_btn_fade(_btn_dist, _holding_object, delta)
	_update_btn_fade(_btn_reset, _want_reset, delta)
	_update_btn_fade(_btn_throw, _want_throw, delta)
	_update_btn_fade(_btn_equip, _want_equip, delta)
	_update_btn_fade(_btn_snap, _want_snap, delta)
	_update_btn_fade(_btn_snap_tier, _want_snap_tier, delta)
	_update_btn_fade(_btn_torch, _want_torch, delta)
	_update_btn_fade(_btn_sandbox, _want_sandbox, delta)
	# Bouton Micro tactile STRICTEMENT masqué en solo / menus / LAN sans vocal !
	_update_btn_fade(_btn_mic, _want_mic, delta)
	if _btn_mic and _want_mic:
		var tx_active: bool = EOSManager.is_transmitting_voice()
		var want_kind := "mic_on" if tx_active else "mic_off"
		if _btn_mic.icon_kind != want_kind:
			_btn_mic.icon_kind = want_kind
			_btn_mic.queue_redraw()


func _input(event: InputEvent) -> void :
	if _edit_mode:
		_handle_edit_input(event)
		return
	if _preview_force_visible:
		return

	# Auto-switch: ANY physical gamepad button/stick disables touch HUD immediately;
	# ANY screen touch re-enables touch HUD immediately!
	if event is InputEventJoypadButton and event.pressed:
		if _touch_auto_active:
			_touch_auto_active = false
			_update_visibility()
		return
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.25:
		if _touch_auto_active:
			_touch_auto_active = false
			_update_visibility()
		return
	elif event is InputEventScreenTouch and event.pressed:
		if not _touch_auto_active:
			_touch_auto_active = true
			_update_visibility()

	if not visible:
		return

	# v1.5.8: Block Android touch-emulated mouse motion so dragging the left joystick NEVER rotates the camera!
	if event is InputEventMouseMotion and event.device == InputEvent.DEVICE_ID_EMULATION:
		get_viewport().set_input_as_handled()
		return

	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		var pos := ev.position
		if ev.pressed:
			# 1. Check visible buttons first (generous 8px hit padding)
			for b in _buttons:
				if not b.visible or b.fade_alpha < 0.2:
					continue
				if b.get_global_rect().grow(8.0).has_point(pos) and b.touch_id == -1:
					b.touch_id = ev.index
					b.is_down = true
					_haptic(12)
					if b == _btn_pause:
						_trigger_pause()
					elif b == _btn_sandbox:
						_trigger_sandbox()
					elif b == _btn_mic:
						_mic_touch_id = ev.index
						if EOSManager:
							EOSManager.set_touch_ptt_pressed(true)
					elif b == _btn_reset:
						# Pulse reset (G key) for 90ms so _physics_process Input.is_action_just_pressed("reset") never misses a fast tap!
						_pulse_action("reset", 0.09)
					elif b == _btn_throw:
						# Pulse rMouse for 90ms so _physics_process Input.is_action_just_pressed("rMouse") throws reliably on any FPS!
						_pulse_action("rMouse", 0.09)
						_ripple_visual.spawn(pos, COL_CYAN)
						_haptic(18)
					elif b == _btn_equip:
						_pulse_action("equip", 0.09)
					elif b == _btn_torch:
						_pulse_action("torch", 0.09)
					elif b == _btn_snap:
						_pulse_action("rotate", 0.09)
					elif b == _btn_snap_tier:
						_pulse_action("action", 0.09)
					elif b == _btn_interact:
						var cam_use := get_tree().get_first_node_in_group("main_camera")
						if is_instance_valid(cam_use) and _should_use_rack(cam_use):
							_pulse_action("rack", 0.09)
						else:
							_pulse_action("interact", 0.09)
					elif b == _btn_sprint:
						_sprint_touch_id = ev.index
						_set_action("sprint", true, 1.0)
					elif b == _btn_rot:
						_rot_touch_id = ev.index
						_set_action("mMouse", true, 1.0)
					elif b == _btn_dist:
						_dist_touch_id = ev.index
						_dist_accum_y = 0.0
					else:
						_set_action(b.action_name, true, 1.0)
					get_viewport().set_input_as_handled()
					return

			# 2. STRICT left/right split:
			#    Left half (< 50%) = Floating joystick ONLY (zero camera conflict!)
			#    Right half (>= 50%) = Camera look + Tap (Grab) / Double-Tap (Throw)
			var vp_w := get_viewport().get_visible_rect().size.x
			if pos.x < vp_w * 0.50:
				if _joy_touch_id == -1:
					_joy_touch_id = ev.index
					_joy_origin = pos
					_joy_visual.origin = pos
					_joy_visual.knob_offset = Vector2.ZERO
					_joy_visual.queue_redraw()
					get_viewport().set_input_as_handled()
			else:
				if _look_touch_id == -1:
					_look_touch_id = ev.index
					_look_start_pos = pos
					_look_start_ms = Time.get_ticks_msec()
					_look_moved_dist = 0.0
					get_viewport().set_input_as_handled()
		else:
			# Touch released
			if ev.index == _sprint_touch_id:
				_sprint_touch_id = -1
				_btn_sprint.touch_id = -1
				_btn_sprint.is_down = false
				_set_action("sprint", false)
				get_viewport().set_input_as_handled()
				return
			if ev.index == _rot_touch_id:
				_rot_touch_id = -1
				_btn_rot.touch_id = -1
				_btn_rot.is_down = false
				_set_action("mMouse", false)
				get_viewport().set_input_as_handled()
				return
			if ev.index == _dist_touch_id:
				_dist_touch_id = -1
				_dist_accum_y = 0.0
				_btn_dist.touch_id = -1
				_btn_dist.is_down = false
				get_viewport().set_input_as_handled()
				return
			if ev.index == _mic_touch_id:
				_mic_touch_id = -1
				if _btn_mic:
					_btn_mic.touch_id = -1
					_btn_mic.is_down = false
				if EOSManager:
					EOSManager.set_touch_ptt_pressed(false)
				get_viewport().set_input_as_handled()
				return

			for b in _buttons:
				if b.touch_id == ev.index:
					b.touch_id = -1
					b.is_down = false
					if b != _btn_reset and b != _btn_throw and b != _btn_pause:
						_set_action(b.action_name, false)
					get_viewport().set_input_as_handled()
					return

			if ev.index == _joy_touch_id:
				_joy_touch_id = -1
				_apply_joystick_actions(Vector2.ZERO)
				_joy_visual.knob_offset = Vector2.ZERO
				_joy_visual.queue_redraw()
				get_viewport().set_input_as_handled()
			elif ev.index == _look_touch_id:
				_look_touch_id = -1
				var now := Time.get_ticks_msec()
				var elapsed := now - _look_start_ms
				if elapsed <= TAP_MAX_TIME_MS and _look_moved_dist <= TAP_MAX_DIST_PX:
					# Instant single-tap = Left Click (Grab / Drop); dedicated JETER/THROW medallion handles throwing with 0ms delay!
					_last_tap_ms = now
					_last_tap_pos = pos
					_pulse_action("lMouse", 0.06)
					_ripple_visual.spawn(pos, COL_AMBER)
					_haptic(10)
				get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		if ev.index == _joy_touch_id:
			var diff := ev.position - _joy_origin
			var clamped := diff.limit_length(JOY_MAX_RADIUS)
			_joy_visual.knob_offset = clamped
			_joy_visual.queue_redraw()
			_apply_joystick_actions(clamped / JOY_MAX_RADIUS)
			get_viewport().set_input_as_handled()
		elif ev.index == _sprint_touch_id:
			# Hold Sprint + drag anywhere -> stays sprinting AND smoothly turns camera!
			if ev.relative.length() >= LOOK_MICRO_JITTER_PX:
				_look_delta_pending += ev.relative
			get_viewport().set_input_as_handled()
		elif ev.index == _rot_touch_id:
			# Hold Free Rotate + drag -> smoothly rotates held object!
			_send_camera_delta(ev.relative, true)
			get_viewport().set_input_as_handled()
		elif ev.index == _dist_touch_id:
			# Hold Distance + drag UP -> scroll_up, drag DOWN -> scroll_down!
			_dist_accum_y += ev.relative.y
			while _dist_accum_y <= -SCROLL_STEP_PX:
				_dist_accum_y += SCROLL_STEP_PX
				_emit_scroll(true)
			while _dist_accum_y >= SCROLL_STEP_PX:
				_dist_accum_y -= SCROLL_STEP_PX
				_emit_scroll(false)
			get_viewport().set_input_as_handled()
		elif ev.index == _look_touch_id:
			var dlen := ev.relative.length()
			_look_moved_dist += dlen
			if dlen >= LOOK_MICRO_JITTER_PX:
				_look_delta_pending += ev.relative
			get_viewport().set_input_as_handled()


func _apply_joystick_actions(v: Vector2) -> void :
	var ax := v.x if absf(v.x) > JOY_DEADZONE else 0.0
	var ay := v.y if absf(v.y) > JOY_DEADZONE else 0.0
	_set_action("right", ax > 0.0, absf(ax))
	_set_action("left",  ax < 0.0, absf(ax))
	_set_action("down",  ay > 0.0, absf(ay))
	_set_action("up",    ay < 0.0, absf(ay))


# ==============================================================================
# TOUCH LAYOUT EDITOR (v1.1.0) — Drag to Move, Resize per Button, Global Opacity
# ==============================================================================

func _apply_button_scale(b: TacticalMedallion, sc: float) -> void :
	sc = clampf(sc, 0.60, 1.60)
	var old_center := Vector2((b.offset_left + b.offset_right) * 0.5, (b.offset_top + b.offset_bottom) * 0.5)
	b.btn_scale = sc
	var new_sz := b.default_size * sc
	b.offset_left = old_center.x - new_sz.x * 0.5
	b.offset_top = old_center.y - new_sz.y * 0.5
	b.offset_right = old_center.x + new_sz.x * 0.5
	b.offset_bottom = old_center.y + new_sz.y * 0.5
	_clamp_button_to_viewport(b)
	b.queue_redraw()


func _clamp_button_to_viewport(b: TacticalMedallion) -> void :
	var vp := get_viewport()
	if vp == null:
		return
	var vs := vp.get_visible_rect().size
	if vs.x <= 10.0 or vs.y <= 10.0:
		return
	var gr := b.get_global_rect()
	var dx := 0.0
	var dy := 0.0
	if gr.position.x < 8.0:
		dx = 8.0 - gr.position.x
	elif gr.end.x > vs.x - 8.0:
		dx = (vs.x - 8.0) - gr.end.x
	if gr.position.y < 8.0:
		dy = 8.0 - gr.position.y
	elif gr.end.y > vs.y - 8.0:
		dy = (vs.y - 8.0) - gr.end.y
	if dx != 0.0 or dy != 0.0:
		b.offset_left += dx
		b.offset_right += dx
		b.offset_top += dy
		b.offset_bottom += dy


func _apply_hud_opacity() -> void :
	if _root_ctrl:
		_root_ctrl.modulate = Color(1.0, 1.0, 1.0, clampf(_hud_opacity, 0.30, 1.0))


func _save_touch_layout() -> void :
	var cfg := ConfigFile.new()
	cfg.set_value("global", "layout_version", TOUCH_LAYOUT_VERSION)
	cfg.set_value("global", "opacity", _hud_opacity)
	cfg.set_value("global", "look_sens_mult", touch_look_sens_mult)
	cfg.set_value("global", "haptics", haptics_enabled)
	cfg.set_value("global", "invert_y", touch_invert_y)
	cfg.set_value("global", "show_labels", touch_show_labels)
	for b in _buttons:
		cfg.set_value("buttons", b.icon_kind + "_ox", b.offset_left)
		cfg.set_value("buttons", b.icon_kind + "_oy", b.offset_top)
		cfg.set_value("buttons", b.icon_kind + "_scale", b.btn_scale)
	cfg.save(TOUCH_LAYOUT_PATH)


func _load_touch_layout() -> void :
	var cfg := ConfigFile.new()
	if cfg.load(TOUCH_LAYOUT_PATH) != OK:
		_hud_opacity = 1.0
		touch_look_sens_mult = 1.0
		haptics_enabled = true
		touch_invert_y = false
		touch_show_labels = true
		_apply_hud_opacity()
		return
	_hud_opacity = clampf(float(cfg.get_value("global", "opacity", 1.0)), 0.30, 1.0)
	touch_look_sens_mult = clampf(float(cfg.get_value("global", "look_sens_mult", 1.0)), 0.5, 2.5)
	haptics_enabled = bool(cfg.get_value("global", "haptics", true))
	touch_invert_y = bool(cfg.get_value("global", "invert_y", false))
	touch_show_labels = bool(cfg.get_value("global", "show_labels", true))
	_apply_hud_opacity()
	var saved_ver: int = int(cfg.get_value("global", "layout_version", 1))
	if saved_ver < TOUCH_LAYOUT_VERSION:
		# Auto-migrate old layouts to v1.4.11 aligned positions (keeps user sensitivity, opacity, haptics & labels!)
		for b in _buttons:
			b.show_label = touch_show_labels
			b.btn_scale = 1.0
			b.offset_left = b.default_offset.x
			b.offset_top = b.default_offset.y
			b.offset_right = b.default_offset.x + b.default_size.x
			b.offset_bottom = b.default_offset.y + b.default_size.y
			b.queue_redraw()
		_save_touch_layout()
		return
	for b in _buttons:
		b.show_label = touch_show_labels
		var sc: float = clampf(float(cfg.get_value("buttons", b.icon_kind + "_scale", 1.0)), 0.60, 1.60)
		var ox: float = float(cfg.get_value("buttons", b.icon_kind + "_ox", b.default_offset.x))
		var oy: float = float(cfg.get_value("buttons", b.icon_kind + "_oy", b.default_offset.y))
		var sz := b.default_size * sc
		b.btn_scale = sc
		b.offset_left = ox
		b.offset_top = oy
		b.offset_right = ox + sz.x
		b.offset_bottom = oy + sz.y
		b.queue_redraw()


func _apply_claw_4finger_layout() -> void :
	# Profil optionnel Claw 4 doigts (Saut & Utiliser accessibles aux index en haut)
	_reset_touch_layout_defaults()
	if _btn_jump:
		_btn_jump.offset_left = -210.0
		_btn_jump.offset_top = 150.0
		_btn_jump.offset_right = -210.0 + _btn_jump.default_size.x
		_btn_jump.offset_bottom = 150.0 + _btn_jump.default_size.y
		_btn_jump.queue_redraw()
	if _btn_interact:
		_btn_interact.offset_left = 120.0
		_btn_interact.offset_top = 150.0
		_btn_interact.offset_right = 120.0 + _btn_interact.default_size.x
		_btn_interact.offset_bottom = 150.0 + _btn_interact.default_size.y
		_btn_interact.queue_redraw()
	if _btn_sprint:
		_btn_sprint.offset_left = 230.0
		_btn_sprint.offset_top = 150.0
		_btn_sprint.offset_right = 230.0 + _btn_sprint.default_size.x
		_btn_sprint.offset_bottom = 150.0 + _btn_sprint.default_size.y
		_btn_sprint.queue_redraw()


func _apply_tablet_layout() -> void :
	# Profil optionnel Tablette / Grand écran : boutons 0.86x rapprochés des bords pour un accès pouce confortable
	_reset_touch_layout_defaults()
	var sc := 0.86
	for b in _buttons:
		b.btn_scale = sc
		var w := b.default_size.x * sc
		var h := b.default_size.y * sc
		var nx := b.default_offset.x * 0.84
		var ny := b.default_offset.y * 0.84
		if b.anchor_top > 0.5:
			ny = minf(ny, -h - 14.0)
		b.offset_left = nx
		b.offset_top = ny
		b.offset_right = nx + w
		b.offset_bottom = ny + h
		b.queue_redraw()
	if _edit_selected_btn and _edit_size_slider:
		_edit_size_slider.set_value_no_signal(round(sc * 100.0))
		_update_editor_labels()


func _reset_touch_layout_defaults() -> void :
	_hud_opacity = 1.0
	_apply_hud_opacity()
	for b in _buttons:
		b.btn_scale = 1.0
		b.offset_left = b.default_offset.x
		b.offset_top = b.default_offset.y
		b.offset_right = b.default_offset.x + b.default_size.x
		b.offset_bottom = b.default_offset.y + b.default_size.y
		b.queue_redraw()
	if _edit_opa_slider:
		_edit_opa_slider.set_value_no_signal(100.0)
		_update_editor_labels()
	if _edit_selected_btn and _edit_size_slider:
		_edit_size_slider.set_value_no_signal(100.0)
		_update_editor_labels()


func open_layout_editor(on_closed: Callable = Callable()) -> void :
	_edit_closed_cb = on_closed
	_edit_mode = true
	layer = 130
	_release_all_touches()
	_ensure_editor_ui()
	_edit_bg.visible = true
	_edit_panel.visible = true
	visible = true
	for b in _buttons:
		b.visible = true
		b.fade_alpha = 1.0
		b.is_down = false
		b.is_selected_edit = false
		b.queue_redraw()
	_select_edit_button(_btn_jump if _btn_jump else (_buttons[0] if not _buttons.is_empty() else null))
	if _edit_opa_slider:
		_edit_opa_slider.set_value_no_signal(round(_hud_opacity * 100.0))
	_update_editor_labels()


func close_layout_editor(save_changes: bool = true) -> void :
	if not _edit_mode:
		return
	if save_changes:
		_save_touch_layout()
	else:
		_load_touch_layout()
	_edit_mode = false
	_edit_drag_btn = null
	_edit_drag_touch_id = -1
	for b in _buttons:
		b.is_selected_edit = false
		b.queue_redraw()
	if _edit_bg:
		_edit_bg.visible = false
	if _edit_panel:
		_edit_panel.visible = false
	layer = 50
	_update_visibility()
	if _edit_closed_cb.is_valid():
		var cb := _edit_closed_cb
		_edit_closed_cb = Callable()
		cb.call()


func _select_edit_button(b: TacticalMedallion) -> void :
	for btn in _buttons:
		btn.is_selected_edit = (btn == b)
		btn.queue_redraw()
	_edit_selected_btn = b
	if _edit_size_slider and b:
		_edit_size_slider.set_value_no_signal(round(b.btn_scale * 100.0))
	_update_editor_labels()


func _get_button_display_name(b: TacticalMedallion) -> String:
	if b == null:
		return "-"
	if b.icon_kind == "pause":
		return LocalizationManager.tr_ui("BTN_PAUSE") if LocalizationManager else "PAUSE"
	if b.label_short != "":
		return b.label_short
	return b.icon_kind.to_upper()


func _update_editor_labels() -> void :
	if not _edit_panel:
		return
	var tr_fn := func(k: String) -> String:
		return LocalizationManager.tr_ui(k) if LocalizationManager else k
	if _edit_title_lbl:
		_edit_title_lbl.text = tr_fn.call("TOUCH_ED_TITLE")
	if _edit_hint_lbl:
		_edit_hint_lbl.text = tr_fn.call("TOUCH_ED_HINT")
	if _edit_sel_lbl:
		_edit_sel_lbl.text = "[ %s ]" % _get_button_display_name(_edit_selected_btn)
	if _edit_size_lbl and _edit_size_slider:
		_edit_size_lbl.text = "%s: %d%%" % [tr_fn.call("TOUCH_ED_SIZE"), int(round(_edit_size_slider.value))]
	if _edit_opa_lbl and _edit_opa_slider:
		_edit_opa_lbl.text = "%s: %d%%" % [tr_fn.call("TOUCH_ED_OPACITY"), int(round(_edit_opa_slider.value))]
	if _edit_reset_btn:
		_edit_reset_btn.text = tr_fn.call("TOUCH_ED_RESET")
	if _edit_save_btn:
		_edit_save_btn.text = tr_fn.call("TOUCH_ED_SAVE")


func _ensure_editor_ui() -> void :
	if _edit_panel != null:
		return
	_edit_bg = ColorRect.new()
	_edit_bg.name = "TouchEditorBg"
	_edit_bg.color = Color(0.03, 0.04, 0.06, 0.72)
	_edit_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_edit_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_edit_bg)
	move_child(_edit_bg, 0)

	_edit_panel = PanelContainer.new()
	_edit_panel.name = "TouchEditorToolbar"
	_edit_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_edit_panel.offset_left = 180.0
	_edit_panel.offset_right = -180.0
	_edit_panel.offset_top = 14.0
	_edit_panel.offset_bottom = 178.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.095, 0.115, 0.95)
	sb.border_color = COL_AMBER
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	_edit_panel.add_theme_stylebox_override("panel", sb)
	add_child(_edit_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_edit_panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	top_row.add_theme_constant_override("separation", 18)
	vbox.add_child(top_row)

	_edit_title_lbl = Label.new()
	if PIXEL_FONT:
		_edit_title_lbl.add_theme_font_override("font", PIXEL_FONT)
	_edit_title_lbl.add_theme_font_size_override("font_size", 20)
	_edit_title_lbl.add_theme_color_override("font_color", COL_AMBER)
	top_row.add_child(_edit_title_lbl)

	_edit_sel_lbl = Label.new()
	if PIXEL_FONT:
		_edit_sel_lbl.add_theme_font_override("font", PIXEL_FONT)
	_edit_sel_lbl.add_theme_font_size_override("font_size", 18)
	_edit_sel_lbl.add_theme_color_override("font_color", COL_CYAN)
	top_row.add_child(_edit_sel_lbl)

	_edit_hint_lbl = Label.new()
	_edit_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if PIXEL_FONT:
		_edit_hint_lbl.add_theme_font_override("font", PIXEL_FONT)
	_edit_hint_lbl.add_theme_font_size_override("font_size", 13)
	_edit_hint_lbl.add_theme_color_override("font_color", Color(0.82, 0.85, 0.90, 0.9))
	vbox.add_child(_edit_hint_lbl)

	var sliders_row := HBoxContainer.new()
	sliders_row.add_theme_constant_override("separation", 24)
	vbox.add_child(sliders_row)

	# Size slider
	var sz_box := HBoxContainer.new()
	sz_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sz_box.add_theme_constant_override("separation", 10)
	_edit_size_lbl = Label.new()
	if PIXEL_FONT:
		_edit_size_lbl.add_theme_font_override("font", PIXEL_FONT)
	_edit_size_lbl.add_theme_font_size_override("font_size", 14)
	_edit_size_lbl.custom_minimum_size = Vector2(140, 0)
	sz_box.add_child(_edit_size_lbl)
	_edit_size_slider = HSlider.new()
	_edit_size_slider.min_value = 60.0
	_edit_size_slider.max_value = 160.0
	_edit_size_slider.step = 5.0
	_edit_size_slider.value = 100.0
	_edit_size_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit_size_slider.custom_minimum_size = Vector2(140, 32)
	_edit_size_slider.value_changed.connect(func(v: float):
		if _edit_selected_btn:
			_apply_button_scale(_edit_selected_btn, v / 100.0)
		_update_editor_labels())
	sz_box.add_child(_edit_size_slider)
	sliders_row.add_child(sz_box)

	# Opacity slider
	var op_box := HBoxContainer.new()
	op_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	op_box.add_theme_constant_override("separation", 10)
	_edit_opa_lbl = Label.new()
	if PIXEL_FONT:
		_edit_opa_lbl.add_theme_font_override("font", PIXEL_FONT)
	_edit_opa_lbl.add_theme_font_size_override("font_size", 14)
	_edit_opa_lbl.custom_minimum_size = Vector2(150, 0)
	op_box.add_child(_edit_opa_lbl)
	_edit_opa_slider = HSlider.new()
	_edit_opa_slider.min_value = 30.0
	_edit_opa_slider.max_value = 100.0
	_edit_opa_slider.step = 5.0
	_edit_opa_slider.value = 100.0
	_edit_opa_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit_opa_slider.custom_minimum_size = Vector2(140, 32)
	_edit_opa_slider.value_changed.connect(func(v: float):
		_hud_opacity = clampf(v / 100.0, 0.30, 1.0)
		_apply_hud_opacity()
		_update_editor_labels())
	op_box.add_child(_edit_opa_slider)
	sliders_row.add_child(op_box)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 20)
	vbox.add_child(btn_row)

	_edit_reset_btn = Button.new()
	_edit_reset_btn.custom_minimum_size = Vector2(190, 40)
	if PIXEL_FONT:
		_edit_reset_btn.add_theme_font_override("font", PIXEL_FONT)
	_edit_reset_btn.add_theme_font_size_override("font_size", 15)
	_edit_reset_btn.add_theme_color_override("font_color", Color(1.0, 0.55, 0.35, 1.0))
	_edit_reset_btn.pressed.connect(_reset_touch_layout_defaults)
	btn_row.add_child(_edit_reset_btn)

	var claw_btn := Button.new()
	claw_btn.text = LocalizationManager.tr_ui("TOUCH_PRESET_CLAW") if LocalizationManager else "Claw (4-Finger)"
	claw_btn.custom_minimum_size = Vector2(210, 40)
	if PIXEL_FONT:
		claw_btn.add_theme_font_override("font", PIXEL_FONT)
	claw_btn.add_theme_font_size_override("font_size", 14)
	claw_btn.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0, 1.0))
	claw_btn.pressed.connect(_apply_claw_4finger_layout)
	btn_row.add_child(claw_btn)

	var tablet_btn := Button.new()
	var _tab_i18n := {
		"en": "Tablet", "fr": "Tablette", "es": "Tableta", "de": "Tablet",
		"pt-br": "Tablet", "pl": "Tablet", "ru": "Планшет", "cn": "平板", "jp": "タブレット", "ko": "태블릿",
	}
	var _tloc := LocalizationManager.get_locale() if LocalizationManager else "en"
	tablet_btn.text = String(_tab_i18n.get(_tloc, "Tablet"))
	tablet_btn.custom_minimum_size = Vector2(150, 40)
	if PIXEL_FONT:
		tablet_btn.add_theme_font_override("font", PIXEL_FONT)
	tablet_btn.add_theme_font_size_override("font_size", 14)
	tablet_btn.add_theme_color_override("font_color", Color(0.98, 0.78, 0.22, 1.0))
	tablet_btn.pressed.connect(_apply_tablet_layout)
	btn_row.add_child(tablet_btn)

	_edit_save_btn = Button.new()
	_edit_save_btn.custom_minimum_size = Vector2(220, 40)
	if PIXEL_FONT:
		_edit_save_btn.add_theme_font_override("font", PIXEL_FONT)
	_edit_save_btn.add_theme_font_size_override("font_size", 15)
	_edit_save_btn.add_theme_color_override("font_color", COL_CRT_GREEN)
	_edit_save_btn.pressed.connect(func(): close_layout_editor(true))
	btn_row.add_child(_edit_save_btn)


func _handle_edit_input(event: InputEvent) -> void :
	if event.is_action_pressed("esc") or event.is_action_pressed("ui_cancel"):
		close_layout_editor(true)
		get_viewport().set_input_as_handled()
		return
	var panel_rect: Rect2 = _edit_panel.get_global_rect() if _edit_panel else Rect2()
	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			if panel_rect.has_point(ev.position):
				return
			for i in range(_buttons.size() - 1, -1, -1):
				var b := _buttons[i]
				if b.get_global_rect().grow(10.0).has_point(ev.position):
					_select_edit_button(b)
					_edit_drag_btn = b
					_edit_drag_touch_id = ev.index
					_edit_drag_last_pos = ev.position
					get_viewport().set_input_as_handled()
					return
		else:
			if ev.index == _edit_drag_touch_id:
				_edit_drag_btn = null
				_edit_drag_touch_id = -1
				get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		if _edit_drag_btn != null and ev.index == _edit_drag_touch_id:
			var d := ev.position - _edit_drag_last_pos
			_edit_drag_last_pos = ev.position
			_edit_drag_btn.offset_left += d.x
			_edit_drag_btn.offset_right += d.x
			_edit_drag_btn.offset_top += d.y
			_edit_drag_btn.offset_bottom += d.y
			_clamp_button_to_viewport(_edit_drag_btn)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var ev := event as InputEventMouseButton
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				if panel_rect.has_point(ev.position):
					return
				for i in range(_buttons.size() - 1, -1, -1):
					var b := _buttons[i]
					if b.get_global_rect().grow(10.0).has_point(ev.position):
						_select_edit_button(b)
						_edit_drag_btn = b
						_edit_drag_touch_id = -99
						_edit_drag_last_pos = ev.position
						get_viewport().set_input_as_handled()
						return
			else:
				if _edit_drag_touch_id == -99:
					_edit_drag_btn = null
					_edit_drag_touch_id = -1
					get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var ev := event as InputEventMouseMotion
		if _edit_drag_btn != null and _edit_drag_touch_id == -99:
			var d := ev.position - _edit_drag_last_pos
			_edit_drag_last_pos = ev.position
			_edit_drag_btn.offset_left += d.x
			_edit_drag_btn.offset_right += d.x
			_edit_drag_btn.offset_top += d.y
			_edit_drag_btn.offset_bottom += d.y
			_clamp_button_to_viewport(_edit_drag_btn)
			get_viewport().set_input_as_handled()
