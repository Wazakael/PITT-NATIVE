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

var _root_ctrl: Control = null
var _joy_visual: FloatingJoystickVisual = null
var _ripple_visual: TapRippleVisual = null

var _btn_jump: TacticalMedallion = null
var _btn_interact: TacticalMedallion = null
var _btn_sprint: TacticalMedallion = null
var _btn_crouch: TacticalMedallion = null
var _btn_rot: TacticalMedallion = null
var _btn_reset: TacticalMedallion = null
var _btn_dist: TacticalMedallion = null
var _btn_pause: TacticalMedallion = null
var _buttons: Array[TacticalMedallion] = []
var _contextual_buttons: Array[TacticalMedallion] = []
var _upgrade_back_layer: CanvasLayer = null
var _upgrade_back_btn: Button = null

var _touch_auto_active: bool = false
var _preview_force_visible: bool = false
var _holding_object: bool = false
var _context_alpha: float = 0.0

# Multi-touch tracking
var _joy_touch_id: int = -1
var _joy_origin: Vector2 = Vector2.ZERO
var _joy_alpha: float = 0.0

var _look_touch_id: int = -1
var _look_start_pos: Vector2 = Vector2.ZERO
var _look_start_ms: int = 0
var _look_moved_dist: float = 0.0
var _last_tap_ms: int = -1000
var _last_tap_pos: Vector2 = Vector2.ZERO

# Special hold+drag buttons
var _sprint_touch_id: int = -1
var _rot_touch_id: int = -1
var _dist_touch_id: int = -1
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

		var is_yellow_face := not is_contextual and icon_kind != "pause"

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
		var has_lbl := label_short != "" and minf(size.x, size.y) >= 58.0
		var c := face_rect.get_center()
		var ic := c + Vector2(0.0, -8.5 if has_lbl else 0.0)
		var avail := minf(face_rect.size.x, face_rect.size.y) * (0.56 if has_lbl else 0.68)
		var main_col := INK_DARK if is_yellow_face else YEL_MAIN
		var hi_icon := Color(0.30, 0.26, 0.14, a) if is_yellow_face else YEL_HI
		var sh_icon := Color(1.0, 0.88, 0.38, 0.55 * a) if is_yellow_face else Color(0.0, 0.0, 0.0, 0.82 * a)
		_draw_pixel_logo(ic, avail, main_col, hi_icon, sh_icon)

		# 6. Crisp retro pixel label tucked cleanly in dark-grey footer strip or stamped at bottom
		if has_lbl and PIXEL_FONT != null:
			var fsz := 10 if size.x >= 96.0 else (9 if size.x >= 80.0 else 8)
			var tw := PIXEL_FONT.get_string_size(label_short, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz).x
			var tpos := Vector2(c.x - tw * 0.5, face_rect.end.y - 5.0)
			if is_yellow_face:
				# Dark stamped plate behind label for ultra-high industrial contrast
				var plate := Rect2(face_rect.position.x + 5.0, face_rect.end.y - fsz - 8.0, face_rect.size.x - 10.0, fsz + 6.0)
				draw_rect(plate, GRY_DEEP, true)
				draw_string(PIXEL_FONT, tpos, label_short, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, YEL_MAIN)
			else:
				draw_string(PIXEL_FONT, tpos + Vector2(1.5, 1.5), label_short, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(0.0, 0.0, 0.0, 0.85 * a))
				draw_string(PIXEL_FONT, tpos, label_short, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, YEL_MAIN)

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
	_touch_auto_active = OS.has_feature("android") and (not InputManager or not InputManager.using_gamepad)
	_build_ui()
	if LocalizationManager and not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	_on_locale_changed("")
	_update_visibility()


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
	if _upgrade_back_btn:
		_upgrade_back_btn.text = "X RETOUR" if LocalizationManager.get_locale() == "fr" else "X BACK"


func _build_ui() -> void :
	_root_ctrl = Control.new()
	_root_ctrl.name = "TouchRoot"
	_root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root_ctrl)

	_joy_visual = FloatingJoystickVisual.new()
	_joy_visual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_joy_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_visual.max_radius = JOY_MAX_RADIUS
	_root_ctrl.add_child(_joy_visual)

	_ripple_visual = TapRippleVisual.new()
	_ripple_visual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ripple_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.add_child(_ripple_visual)

	# --- 4 PERMANENT ACTION MEDALLIONS (Right thumb zone, ergonomic thumb-arc sizing) ---
	# 1. SAUT (primary thumb home, large 114x114)
	_btn_jump = _add_btn("jump", "jump", "SAUT", COL_AMBER, Vector2(114, 114), Vector2(-176, -158), Control.PRESET_BOTTOM_RIGHT, false)
	# 2. INTERAGIR (large 104x104, CRT green, left of SAUT)
	_btn_interact = _add_btn("interact", "interact", "USE", COL_CRT_GREEN, Vector2(104, 104), Vector2(-304, -154), Control.PRESET_BOTTOM_RIGHT, false)
	# 3. SPRINT (comfortable 98x98, above SAUT — supports HOLD + DRAG CAMERA!)
	_btn_sprint = _add_btn("sprint", "sprint", "SPRINT", COL_ORANGE, Vector2(98, 98), Vector2(-168, -280), Control.PRESET_BOTTOM_RIGHT, false)
	# 4. ACCROUPIR (intentionally small 68x68, least used, bottom-left of arc)
	_btn_crouch = _add_btn("crouch", "crouch", "BAS", COL_STEEL, Vector2(68, 68), Vector2(-396, -118), Control.PRESET_BOTTOM_RIGHT, false)

	# --- 3 CONTEXTUAL HELD-OBJECT MEDALLIONS (Medium 86x86 — ONLY visible when holding an object!) ---
	# 5. ROTATION LIBRE (hold + drag to rotate held object)
	_btn_rot = _add_btn("mMouse", "rotate", "ROT", COL_CYAN, Vector2(86, 86), Vector2(-292, -278), Control.PRESET_BOTTOM_RIGHT, true)
	# 6. REINITIALISER ROTATION (tap to reset orientation)
	_btn_reset = _add_btn("reset", "reset", "RESET", COL_STEEL, Vector2(86, 86), Vector2(-396, -240), Control.PRESET_BOTTOM_RIGHT, true)
	# 7. DISTANCE / MOLETTE (hold + drag UP = scroll_up, DOWN = scroll_down)
	_btn_dist = _add_btn("__dist__", "dist", "DIST", COL_AMBER, Vector2(86, 86), Vector2(-162, -386), Control.PRESET_BOTTOM_RIGHT, true)

	# Discreet top-right Pause button (shifted cleanly BELOW the top-right $ dollar counter)
	_btn_pause = _add_btn("esc", "pause", "", COL_STEEL, Vector2(62, 62), Vector2(-84, 134), Control.PRESET_TOP_RIGHT, false)

	# Dedicated Touch Back/ESC button shown ONLY inside the Upgrade Terminal (UpgradeUI)
	_upgrade_back_layer = CanvasLayer.new()
	_upgrade_back_layer.name = "UpgradeBackLayer"
	_upgrade_back_layer.layer = 115
	_upgrade_back_layer.visible = false
	add_child(_upgrade_back_layer)

	_upgrade_back_btn = Button.new()
	_upgrade_back_btn.name = "UpgradeBackButton"
	_upgrade_back_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_upgrade_back_btn.offset_left = -215.0
	_upgrade_back_btn.offset_top = 18.0
	_upgrade_back_btn.offset_right = -18.0
	_upgrade_back_btn.offset_bottom = 76.0
	if PIXEL_FONT:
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
	var up := get_tree().get_first_node_in_group("UpgradeUI")
	if up and up.has_method("hide_menu"):
		up.hide_menu()
	else:
		_pulse_action("ui_cancel", 0.08)


func _add_btn(action: String, kind: String, lbl: String, col: Color, sz: Vector2, offset: Vector2, preset: Control.LayoutPreset, contextual: bool) -> TacticalMedallion:
	var b := TacticalMedallion.new()
	b.action_name = action
	b.icon_kind = kind
	b.label_short = lbl
	b.accent_color = col
	b.is_contextual = contextual
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_anchors_preset(preset)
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


func _is_holding_object() -> bool:
	if _preview_force_visible:
		return true
	var cam := get_tree().get_first_node_in_group("main_camera")
	if is_instance_valid(cam):
		var obj: Variant = cam.get("picked_object")
		return obj != null and is_instance_valid(obj)
	return false


func _should_be_visible() -> bool:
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
	var in_world := get_tree().get_first_node_in_group("main_camera") != null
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
	var cam := get_tree().get_first_node_in_group("main_camera")
	if not is_instance_valid(cam):
		return false
	# Show USE only when holding an equipped tool or aiming at a toggle/rack/equipable
	if cam.get("equipped_item") != null:
		return true
	var hov: Variant = cam.get("hovered_object")
	if hov != null and is_instance_valid(hov) and (hov.is_in_group("toggle") or hov.is_in_group("equipable") or hov.is_in_group("rack")):
		return true
	var ray: Variant = cam.get("interact_ray")
	if ray is RayCast3D and (ray as RayCast3D).is_colliding():
		var col: Object = (ray as RayCast3D).get_collider()
		if is_instance_valid(col) and col is Node and ((col as Node).is_in_group("toggle") or (col as Node).is_in_group("rack")):
			return true
	return false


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
	# Update dedicated Upgrade Terminal Back/ESC button visibility independently
	if _upgrade_back_layer:
		var show_up_back: bool = (
			MenuManager != null
			and MenuManager.upgrade_ui_displayed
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


func _send_camera_delta(rel: Vector2, is_object_rot: bool = false) -> void :
	if rel.length_squared() <= 0.0:
		return
	var scaled := rel * TOUCH_LOOK_SENS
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
			var x_mult := -1.0 if (MenuManager and MenuManager.settings.controls.invert_x) else 1.0
			var y_mult := -1.0 if (MenuManager and MenuManager.settings.controls.invert_y) else 1.0
			(player as Node3D).rotate_y(-scaled.x * sens * x_mult)
			(cam as Node3D).rotate_x(-scaled.y * sens * y_mult)
			(cam as Node3D).rotation.x = clampf((cam as Node3D).rotation.x, -PI * 0.5, PI * 0.5)
			return
	# Fallback to InputEventMouseMotion
	var mm := InputEventMouseMotion.new()
	mm.relative = scaled
	Input.parse_input_event(mm)


func _process(delta: float) -> void :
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
	if not visible or _preview_force_visible:
		return

	# Smooth joystick fade in/out
	var target_a := 1.0 if _joy_touch_id != -1 else 0.0
	if not is_equal_approx(_joy_alpha, target_a):
		_joy_alpha = move_toward(_joy_alpha, target_a, delta * 9.0)
		_joy_visual.vis_alpha = _joy_alpha
		_joy_visual.queue_redraw()

	# Smooth unlock-gated + contextual visibility for EVERY touch button!
	_holding_object = _is_holding_object()
	_update_btn_fade(_btn_jump, _is_upgrade_unlocked("jump"), delta)
	_update_btn_fade(_btn_sprint, _is_upgrade_unlocked("sprint"), delta)
	_update_btn_fade(_btn_crouch, _is_upgrade_unlocked("crouch"), delta)
	_update_btn_fade(_btn_interact, _needs_use_button(), delta)
	_update_btn_fade(_btn_rot, _holding_object, delta)
	_update_btn_fade(_btn_dist, _holding_object, delta)
	_update_btn_fade(_btn_reset, _holding_object and _is_upgrade_unlocked("reset_rotation"), delta)


func _input(event: InputEvent) -> void :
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
					if b == _btn_pause:
						_trigger_pause()
					elif b == _btn_reset:
						# Pulse reset (G key) for 90ms so _physics_process Input.is_action_just_pressed("reset") never misses a fast tap!
						_pulse_action("reset", 0.09)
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

			for b in _buttons:
				if b.touch_id == ev.index:
					b.touch_id = -1
					b.is_down = false
					if b != _btn_reset and b != _btn_pause:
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
					# Quick tap on right half: Double-Tap = Right Click (Throw), Single Tap = Left Click (Grab/Drop)
					if (now - _last_tap_ms) <= DOUBLE_TAP_WINDOW_MS and pos.distance_to(_last_tap_pos) <= 90.0:
						_last_tap_ms = -1000
						_pulse_action("rMouse", 0.06)
						_ripple_visual.spawn(pos, COL_CYAN)
					else:
						_last_tap_ms = now
						_last_tap_pos = pos
						_pulse_action("lMouse", 0.06)
						_ripple_visual.spawn(pos, COL_AMBER)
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
			_send_camera_delta(ev.relative)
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
			_look_moved_dist += ev.relative.length()
			_send_camera_delta(ev.relative)
			get_viewport().set_input_as_handled()


func _apply_joystick_actions(v: Vector2) -> void :
	var ax := v.x if absf(v.x) > JOY_DEADZONE else 0.0
	var ay := v.y if absf(v.y) > JOY_DEADZONE else 0.0
	_set_action("right", ax > 0.0, absf(ax))
	_set_action("left",  ax < 0.0, absf(ax))
	_set_action("down",  ay > 0.0, absf(ay))
	_set_action("up",    ay < 0.0, absf(ay))
