extends RigidBody3D

# ==============================================================================
# P.I.T.T NATIVE — Retro Industrial 3D Radio (v1.6.0)
# - Buyable at Upgrade Terminal ($100), drops from Tool Tube, draggable/throwable
# - True 3D spatial AudioStreamPlayer3D (volume attenuates with distance!)
# - Plays custom .mp3 / .ogg / .wav from Download/P.I.T.T NATIVE/Music/ & Imports
# - Full Co-op (EOS Online + LAN) state sync + P2P music file sharing cache!
# ==============================================================================

@export var this_name: String = "OBJ_RADIO"
@export var pool_id: String = "toy_radio"

const PIXEL_FONT: FontFile = preload("res://launcher/PublicPixel-rv0pA.ttf")
const RADIO_MUSIC_DIR := "user://radio_music"
const RADIO_NET_CACHE_DIR := "user://radio_net_cache"
const RADIO_STATE_CFG := "user://radio_state.cfg"
const MAX_NET_SHARE_BYTES := 12 * 1024 * 1024 # 12 MB max per shared track in Co-op
const CHUNK_SIZE := 860 # Fits in 1 single unfragmented EOS P2P packet (<= 960 B) — zero drops!

# Custom Net message IDs (safely above NetWorld.Msg, ignored by older clients)
const MSG_RADIO_STATE := 200
const MSG_RADIO_REQ := 201
const MSG_RADIO_CHUNK := 202
const MSG_RADIO_LIST := 203

const BUILTIN_TRACKS := [
	{"name": "P.I.T.T NATIVE Theme", "path": "res://launcher/launcher_music.res", "builtin": true},
]

static var _net_registered: bool = false
static var _active_radios: Array = []
static var _music_duck_effect_idx: int = -1

var is_on: bool = false
var volume_pct: float = 0.80 # 0.0 .. 1.0
var shuffle_mode: bool = false
var loop_one_mode: bool = false
var _tracks: Array[Dictionary] = []
var _track_idx: int = 0
var _current_track_hash: String = ""
var _current_track_name: String = ""
var _current_track_ext: String = ""
var _current_is_builtin: bool = true
var _current_builtin_idx: int = 0
var _current_file_path: String = ""

# 3D Nodes
var _audio_3d: AudioStreamPlayer3D = null
var _click_audio: AudioStreamPlayer3D = null
var _hit_audio: AudioStreamPlayer3D = null
var _speaker_l: MeshInstance3D = null
var _speaker_r: MeshInstance3D = null
var _reel_l: Node3D = null
var _reel_r: Node3D = null
var _label_3d: Label3D = null
var _lcd_mat: StandardMaterial3D = null
var _led_mat: StandardMaterial3D = null
var _vu_bars: Array[MeshInstance3D] = []
var _pulse_time: float = 0.0
var _last_vel: Vector3 = Vector3.ZERO
var _hit_cooldown: float = 0.0

# UI Popup
var _ui_layer: CanvasLayer = null
var _ui_track_lbl: Label = null
var _ui_status_lbl: Label = null
var _ui_play_btn: Button = null
var _ui_shuffle_btn: Button = null
var _ui_loop_btn: Button = null
var _ui_del_btn: Button = null
var _ui_vol_lbl: Label = null
var _ui_vol_slider: HSlider = null
var _music_polling: bool = false
var _music_poll_accum: float = 0.0
var _prev_mouse_mode: int = Input.MOUSE_MODE_CAPTURED

# Co-op P2P Audio Transfer State
var _rx_transfers: Dictionary = {} # hash -> {name, ext, total_chunks, received, chunks: Array, target_pos, start_ms}
var _tx_queue: Array[Dictionary] = [] # [{to_peer, hash, ext, total_chunks, next_chunk, bytes}]
var _remote_tracks: Array[Dictionary] = [] # Shared Co-op tracks advertised by Host/Guests
var _bg_dl_queue: Array[Dictionary] = [] # Missing remote tracks queued for sequential background download
var _net_sync_status: String = ""
var _sync_heartbeat_accum: float = 0.0


func _ready() -> void :
	add_to_group("radio")
	add_to_group("toggle")
	add_to_group("draggable")
	add_to_group("interact")
	add_to_group("toy")
	collision_layer = 4
	collision_mask = 262159
	mass = 3.5
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 1

	_build_visual_and_audio()
	_ensure_dirs()
	_load_saved_prefs()
	_register_net_handlers()
	if not (self in _active_radios):
		_active_radios.append(self)

	_refresh_track_list()
	if OS.has_feature("android"):
		_trigger_android_music_cmd("SYNC_MUSIC")

	body_entered.connect(_on_body_entered)

	# Late-joiner sync: if we are a Guest joining a live Co-op/EOS session, ask Host for current Radio playback state!
	if Net and Net.in_session() and not Net.is_host():
		get_tree().create_timer(0.6).timeout.connect(_request_current_state_from_host)


func _exit_tree() -> void :
	_active_radios.erase(self)
	_close_ui()
	_update_global_music_duck()


func _ensure_dirs() -> void :
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RADIO_MUSIC_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RADIO_NET_CACHE_DIR))


static func _clear_net_cache() -> void :
	var base := ProjectSettings.globalize_path(RADIO_NET_CACHE_DIR)
	var d := DirAccess.open(base)
	if d == null:
		return
	d.list_dir_begin()
	var f := d.get_next()
	while f != "":
		if not d.current_is_dir():
			DirAccess.remove_absolute(base.path_join(f))
		f = d.get_next()
	d.list_dir_end()


func _register_net_handlers() -> void :
	if _net_registered or Net == null:
		return
	_net_registered = true
	if Net.has_method("register_handler"):
		Net.register_handler(MSG_RADIO_STATE, _on_net_radio_message)
		Net.register_handler(MSG_RADIO_REQ, _on_net_radio_message)
		Net.register_handler(MSG_RADIO_CHUNK, _on_net_radio_message)
		Net.register_handler(MSG_RADIO_LIST, _on_net_radio_message)
	if Net.has_signal("session_ended"):
		Net.session_ended.connect(func(_r: String):
			_clear_net_cache()
			for r in _active_radios:
				if is_instance_valid(r):
					r._close_ui()
					r._stop_radio(false)
					r._remote_tracks.clear()
					r._bg_dl_queue.clear()
					r._rx_transfers.clear()
					r._refresh_track_list())


# ==============================================================================
# 3D RETRO INDUSTRIAL BOOMBOX MODEL (100% Procedural P.I.T.T. PSX Aesthetic)
# ==============================================================================

func _make_pixel_tex(w: int, h: int, kind: String) -> ImageTexture:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		for x in range(w):
			var c := Color(0.16, 0.17, 0.19, 1.0)
			if kind == "chassis":
				var n := float((x * 37 + y * 17) % 11) / 110.0
				c = Color(0.15 + n, 0.16 + n, 0.18 + n, 1.0)
				if y == 0 or y == h - 1 or x == 0 or x == w - 1:
					c = Color(0.08, 0.09, 0.10, 1.0)
				elif y >= h - 4 and ((x + y) / 3) % 2 == 0:
					c = Color(0.95, 0.72, 0.08, 1.0) # P.I.T.T. hazard stripe along bottom!
			elif kind == "grille":
				var hole := (x % 2 == 0) and (y % 2 == 0)
				c = Color(0.04, 0.045, 0.05, 1.0) if hole else Color(0.24, 0.26, 0.28, 1.0)
			elif kind == "yellow":
				var n2 := float((x * 13 + y * 29) % 9) / 120.0
				c = Color(0.95 - n2, 0.72 - n2, 0.08, 1.0)
			elif kind == "hazard":
				var stripe := ((x + y) / 4) % 2 == 0
				c = Color(0.95, 0.73, 0.08, 1.0) if stripe else Color(0.08, 0.09, 0.11, 1.0)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _build_visual_and_audio() -> void :
	if has_node("RadioVisualRoot"):
		return
	var root := Node3D.new()
	root.name = "RadioVisualRoot"
	add_child(root)

	# Collision box
	if not has_node("CollisionShape3D"):
		var col := CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var box := BoxShape3D.new()
		box.size = Vector3(0.56, 0.34, 0.24)
		col.shape = box
		col.position = Vector3(0, 0.03, 0)
		add_child(col)

	var mat_body := StandardMaterial3D.new()
	mat_body.albedo_texture = _make_pixel_tex(32, 16, "chassis")
	mat_body.metallic = 0.45
	mat_body.roughness = 0.55
	mat_body.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var mat_yellow := StandardMaterial3D.new()
	mat_yellow.albedo_texture = _make_pixel_tex(16, 16, "yellow")
	mat_yellow.metallic = 0.2
	mat_yellow.roughness = 0.45
	mat_yellow.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var mat_dark := StandardMaterial3D.new()
	mat_dark.albedo_color = Color(0.08, 0.085, 0.095, 1.0)
	mat_dark.roughness = 0.7

	var mat_grille := StandardMaterial3D.new()
	mat_grille.albedo_texture = _make_pixel_tex(16, 16, "grille")
	mat_grille.metallic = 0.6
	mat_grille.roughness = 0.4
	mat_grille.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var mat_chrome := StandardMaterial3D.new()
	mat_chrome.albedo_color = Color(0.78, 0.80, 0.84, 1.0)
	mat_chrome.metallic = 0.9
	mat_chrome.roughness = 0.2

	var mat_hazard := StandardMaterial3D.new()
	mat_hazard.albedo_texture = _make_pixel_tex(32, 8, "hazard")
	mat_hazard.roughness = 0.5
	mat_hazard.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var mat_red := StandardMaterial3D.new()
	mat_red.albedo_color = Color(0.86, 0.22, 0.18, 1.0)
	mat_red.roughness = 0.45

	var mat_faceplate := StandardMaterial3D.new()
	mat_faceplate.albedo_color = Color(0.14, 0.16, 0.20, 1.0)
	mat_faceplate.metallic = 0.35
	mat_faceplate.roughness = 0.6

	# 1. Main steel chassis + recessed dark faceplate
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.52, 0.27, 0.21)
	body.mesh = bm
	body.material_override = mat_body
	root.add_child(body)

	var faceplate := MeshInstance3D.new()
	var fpm := BoxMesh.new()
	fpm.size = Vector3(0.47, 0.225, 0.012)
	faceplate.mesh = fpm
	faceplate.material_override = mat_faceplate
	faceplate.position = Vector3(0, 0.0, 0.103)
	root.add_child(faceplate)

	# Top & bottom yellow/black industrial hazard trim bars (front, back, full top around handle, bottom & sides!)
	for sy in [0.128, -0.128]:
		for sz in [0.104, -0.104]:
			var hbar := MeshInstance3D.new()
			var hbm := BoxMesh.new()
			hbm.size = Vector3(0.44, 0.020, 0.018)
			hbar.mesh = hbm
			hbar.material_override = mat_hazard
			hbar.position = Vector3(0, sy, sz)
			root.add_child(hbar)

	# Full top surface hazard strips (front, middle under handle, and back!)
	for strip_cfg in [[0.070, 0.45, 0.046], [0.0, 0.37, 0.056], [-0.070, 0.45, 0.046]]:
		var top_h := MeshInstance3D.new()
		var thm := BoxMesh.new()
		thm.size = Vector3(float(strip_cfg[1]), 0.010, float(strip_cfg[2]))
		top_h.mesh = thm
		top_h.material_override = mat_hazard
		top_h.position = Vector3(0, 0.136, float(strip_cfg[0]))
		root.add_child(top_h)

	# Bottom full hazard base strip
	var bot_h := MeshInstance3D.new()
	var bhm := BoxMesh.new()
	bhm.size = Vector3(0.45, 0.010, 0.212)
	bot_h.mesh = bhm
	bot_h.material_override = mat_hazard
	bot_h.position = Vector3(0, -0.136, 0)
	root.add_child(bot_h)

	# 2. Bolted heavy tubular safety-yellow roll-cage handle + centered black rubber grip
	for sx in [-0.155, 0.155]:
		var hbar_side := MeshInstance3D.new()
		var hsm := BoxMesh.new()
		hsm.size = Vector3(0.115, 0.036, 0.038)
		hbar_side.mesh = hsm
		hbar_side.material_override = mat_yellow
		hbar_side.position = Vector3(sx, 0.205, 0)
		root.add_child(hbar_side)

	var grip := MeshInstance3D.new()
	var grm := BoxMesh.new()
	grm.size = Vector3(0.195, 0.044, 0.048)
	grip.mesh = grm
	grip.material_override = mat_dark
	grip.position = Vector3(0, 0.205, 0)
	root.add_child(grip)

	for sx in [-0.205, 0.205]:
		var post := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.038, 0.09, 0.038)
		post.mesh = pm
		post.material_override = mat_yellow
		post.position = Vector3(sx, 0.165, 0)
		root.add_child(post)

	# 3. 4 heavy black rubber corner bumpers + side armor ribs
	for sx in [-0.262, 0.262]:
		for sy in [-0.125, 0.125]:
			var corner := MeshInstance3D.new()
			var cm := BoxMesh.new()
			cm.size = Vector3(0.048, 0.058, 0.238)
			corner.mesh = cm
			corner.material_override = mat_dark
			corner.position = Vector3(sx, sy, 0)
			root.add_child(corner)
		var rib := MeshInstance3D.new()
		var rbm := BoxMesh.new()
		rbm.size = Vector3(0.018, 0.145, 0.185)
		rib.mesh = rbm
		rib.material_override = mat_hazard
		rib.position = Vector3(sx, 0, 0)
		root.add_child(rib)

	# 4. Twin Speakers (left & right front)
	for i in range(2):
		var sx := -0.162 if i == 0 else 0.162
		var sp := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.078
		sm.bottom_radius = 0.084
		sm.height = 0.020
		sm.radial_segments = 12
		sp.mesh = sm
		sp.material_override = mat_grille
		sp.rotation_degrees = Vector3(90, 0, 0)
		sp.position = Vector3(sx, -0.004, 0.108)
		root.add_child(sp)
		if i == 0:
			_speaker_l = sp
		else:
			_speaker_r = sp

		# Yellow speaker ring accent
		var ring := MeshInstance3D.new()
		var rm := TorusMesh.new()
		rm.inner_radius = 0.074
		rm.outer_radius = 0.088
		rm.rings = 12
		rm.ring_segments = 6
		ring.mesh = rm
		ring.material_override = mat_yellow
		ring.rotation_degrees = Vector3(90, 0, 0)
		ring.position = Vector3(sx, -0.004, 0.111)
		root.add_child(ring)

	# 5. Center retro LCD frequency screen + 5 animated VU bars
	_lcd_mat = StandardMaterial3D.new()
	_lcd_mat.albedo_color = Color(0.06, 0.10, 0.07, 1.0)
	_lcd_mat.emission_enabled = true
	_lcd_mat.emission = Color(0.05, 0.12, 0.06, 1.0)
	_lcd_mat.emission_energy_multiplier = 0.2

	var lcd := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.145, 0.056, 0.012)
	lcd.mesh = lm
	lcd.material_override = _lcd_mat
	lcd.position = Vector3(0, 0.072, 0.107)
	root.add_child(lcd)

	var vu_mat := StandardMaterial3D.new()
	vu_mat.albedo_color = Color(0.98, 0.78, 0.14, 1.0)
	vu_mat.emission_enabled = true
	vu_mat.emission = Color(0.98, 0.78, 0.14, 1.0)
	vu_mat.emission_energy_multiplier = 1.6
	_vu_bars.clear()
	for b in range(5):
		var bar := MeshInstance3D.new()
		var bmesh := BoxMesh.new()
		bmesh.size = Vector3(0.015, 0.036, 0.008)
		bar.mesh = bmesh
		bar.material_override = vu_mat
		bar.position = Vector3(-0.048 + b * 0.024, 0.068, 0.114)
		bar.visible = false
		root.add_child(bar)
		_vu_bars.append(bar)

	# 5b. Retro Cassette Deck Window with 2 spinning tape reels (spin ONLY while playing!)
	var cass := MeshInstance3D.new()
	var csm := BoxMesh.new()
	csm.size = Vector3(0.142, 0.066, 0.012)
	cass.mesh = csm
	cass.material_override = mat_dark
	cass.position = Vector3(0, 0.002, 0.108)
	root.add_child(cass)

	for ri in range(2):
		var rx := -0.034 if ri == 0 else 0.034
		var reel_pivot := Node3D.new()
		reel_pivot.position = Vector3(rx, 0.002, 0.116)
		root.add_child(reel_pivot)

		var hub := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.017
		hm.bottom_radius = 0.017
		hm.height = 0.006
		hm.radial_segments = 10
		hub.mesh = hm
		hub.material_override = mat_chrome
		hub.rotation_degrees = Vector3(90, 0, 0)
		reel_pivot.add_child(hub)

		var spoke := MeshInstance3D.new()
		var spm := BoxMesh.new()
		spm.size = Vector3(0.028, 0.005, 0.008)
		spoke.mesh = spm
		spoke.material_override = mat_dark
		spoke.position = Vector3(0, 0, 0.002)
		reel_pivot.add_child(spoke)

		if ri == 0:
			_reel_l = reel_pivot
		else:
			_reel_r = reel_pivot

	# 6. Physical front buttons (Red Power + Yellow Prev/Next) + rotary volume knob
	for bi in range(3):
		var btn := MeshInstance3D.new()
		var btm := BoxMesh.new()
		btm.size = Vector3(0.028, 0.022, 0.018)
		btn.mesh = btm
		btn.material_override = mat_red if bi == 0 else mat_yellow
		btn.position = Vector3(-0.052 + bi * 0.034, -0.068, 0.108)
		root.add_child(btn)

	var knob := MeshInstance3D.new()
	var km := CylinderMesh.new()
	km.top_radius = 0.020
	km.bottom_radius = 0.022
	km.height = 0.024
	km.radial_segments = 10
	knob.mesh = km
	knob.material_override = mat_chrome
	knob.rotation_degrees = Vector3(90, 0, 0)
	knob.position = Vector3(0.056, -0.068, 0.112)
	root.add_child(knob)

	# 6b. Detailed rear industrial bay (bolted battery hatch, barcode spec plate, AUX/DC 12V I/O panel, cooling grille)
	var rear_bay := MeshInstance3D.new()
	var rbay_m := BoxMesh.new()
	rbay_m.size = Vector3(0.46, 0.215, 0.010)
	rear_bay.mesh = rbay_m
	rear_bay.material_override = mat_faceplate
	rear_bay.position = Vector3(0, 0, -0.104)
	root.add_child(rear_bay)

	# Bolted battery hatch (left) + 2 chrome screws + yellow release latch
	var hatch := MeshInstance3D.new()
	var htm2 := BoxMesh.new()
	htm2.size = Vector3(0.19, 0.145, 0.014)
	hatch.mesh = htm2
	hatch.material_override = mat_dark
	hatch.position = Vector3(-0.115, 0.0, -0.109)
	root.add_child(hatch)

	for scx in [-0.185, -0.045]:
		var screw := MeshInstance3D.new()
		var scm := CylinderMesh.new()
		scm.top_radius = 0.009
		scm.bottom_radius = 0.009
		scm.height = 0.008
		scm.radial_segments = 8
		screw.mesh = scm
		screw.material_override = mat_chrome
		screw.rotation_degrees = Vector3(90, 0, 0)
		screw.position = Vector3(scx, 0.052, -0.116)
		root.add_child(screw)

	var latch := MeshInstance3D.new()
	var ltm := BoxMesh.new()
	ltm.size = Vector3(0.060, 0.018, 0.010)
	latch.mesh = ltm
	latch.material_override = mat_yellow
	latch.position = Vector3(-0.115, -0.055, -0.116)
	root.add_child(latch)

	# Yellow industrial spec plate with barcode stripes (top right)
	var spec_plate := MeshInstance3D.new()
	var sppl := BoxMesh.new()
	sppl.size = Vector3(0.175, 0.068, 0.010)
	spec_plate.mesh = sppl
	spec_plate.material_override = mat_yellow
	spec_plate.position = Vector3(0.115, 0.055, -0.110)
	root.add_child(spec_plate)

	var spec_hdr := MeshInstance3D.new()
	var shdr_m := BoxMesh.new()
	shdr_m.size = Vector3(0.140, 0.012, 0.004)
	spec_hdr.mesh = shdr_m
	spec_hdr.material_override = mat_dark
	spec_hdr.position = Vector3(0.115, 0.072, -0.116)
	root.add_child(spec_hdr)

	for bci in range(6):
		var barc := MeshInstance3D.new()
		var bcm := BoxMesh.new()
		bcm.size = Vector3(0.009, 0.026, 0.004)
		barc.mesh = bcm
		barc.material_override = mat_dark
		barc.position = Vector3(0.055 + bci * 0.022, 0.042, -0.116)
		root.add_child(barc)

	# Recessed rear I/O panel: Chrome AUX jack + Red DC 12V port + yellow fuse/switch (mid right)
	var io_box := MeshInstance3D.new()
	var iom := BoxMesh.new()
	iom.size = Vector3(0.175, 0.046, 0.010)
	io_box.mesh = iom
	io_box.material_override = mat_dark
	io_box.position = Vector3(0.115, -0.015, -0.110)
	root.add_child(io_box)

	var aux_jack := MeshInstance3D.new()
	var ajm := CylinderMesh.new()
	ajm.top_radius = 0.012
	ajm.bottom_radius = 0.012
	ajm.height = 0.014
	ajm.radial_segments = 8
	aux_jack.mesh = ajm
	aux_jack.material_override = mat_chrome
	aux_jack.rotation_degrees = Vector3(90, 0, 0)
	aux_jack.position = Vector3(0.058, -0.015, -0.117)
	root.add_child(aux_jack)

	var dc_port := MeshInstance3D.new()
	var dcm := CylinderMesh.new()
	dcm.top_radius = 0.014
	dcm.bottom_radius = 0.014
	dcm.height = 0.014
	dcm.radial_segments = 8
	dc_port.mesh = dcm
	dc_port.material_override = mat_red
	dc_port.rotation_degrees = Vector3(90, 0, 0)
	dc_port.position = Vector3(0.110, -0.015, -0.117)
	root.add_child(dc_port)

	var rear_sw := MeshInstance3D.new()
	var rswm := BoxMesh.new()
	rswm.size = Vector3(0.024, 0.018, 0.012)
	rear_sw.mesh = rswm
	rear_sw.material_override = mat_yellow
	rear_sw.position = Vector3(0.165, -0.015, -0.116)
	root.add_child(rear_sw)

	# Perforated cooling grille (bottom right)
	var vents := MeshInstance3D.new()
	var vm := BoxMesh.new()
	vm.size = Vector3(0.175, 0.042, 0.010)
	vents.mesh = vm
	vents.material_override = mat_grille
	vents.position = Vector3(0.115, -0.072, -0.110)
	root.add_child(vents)

	# 7. Telescopic chrome antenna + glowing red power LED tip
	var ant := MeshInstance3D.new()
	var am := CylinderMesh.new()
	am.top_radius = 0.004
	am.bottom_radius = 0.007
	am.height = 0.36
	am.radial_segments = 6
	ant.mesh = am
	ant.material_override = mat_chrome
	ant.position = Vector3(0.21, 0.28, -0.05)
	ant.rotation_degrees = Vector3(0, 0, -14)
	root.add_child(ant)

	_led_mat = StandardMaterial3D.new()
	_led_mat.albedo_color = Color(0.25, 0.04, 0.04, 1.0)
	_led_mat.emission_enabled = true
	_led_mat.emission = Color(1.0, 0.18, 0.12, 1.0)
	_led_mat.emission_energy_multiplier = 0.0
	var tip := MeshInstance3D.new()
	var tm := SphereMesh.new()
	tm.radius = 0.012
	tm.height = 0.024
	tm.radial_segments = 8
	tm.rings = 4
	tip.mesh = tm
	tip.material_override = _led_mat
	tip.position = Vector3(0.252, 0.455, -0.05)
	root.add_child(tip)

	# 7b. Floating 3D retro LCD track label above the Radio (visible up close while playing)
	_label_3d = Label3D.new()
	_label_3d.name = "RadioTrackLabel3D"
	_label_3d.position = Vector3(0, 0.32, 0)
	_label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label_3d.pixel_size = 0.0022
	_label_3d.font_size = 24
	if PIXEL_FONT:
		_label_3d.font = PIXEL_FONT
	_label_3d.modulate = Color(0.98, 0.82, 0.18, 0.95)
	_label_3d.outline_modulate = Color(0.03, 0.04, 0.06, 0.95)
	_label_3d.outline_size = 6
	_label_3d.visibility_range_end = 7.5
	_label_3d.visibility_range_end_margin = 1.5
	_label_3d.visible = false
	root.add_child(_label_3d)

	# 8. True 3D Spatial AudioStreamPlayer3D (with forward speaker directional cone!)
	_audio_3d = AudioStreamPlayer3D.new()
	_audio_3d.name = "RadioAudio3D"
	_audio_3d.bus = "SFX"
	_audio_3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_audio_3d.unit_size = 13.5
	_audio_3d.max_distance = 96.0
	_audio_3d.max_db = 6.0
	# Front speakers face +Z while AudioStreamPlayer3D emits along -Z -> rotate 180 deg Y
	_audio_3d.rotation_degrees = Vector3(0, 180, 0)
	_audio_3d.emission_angle_enabled = true
	_audio_3d.emission_angle_degrees = 50.0 # Focused 100-degree clear cone in front of speakers
	_audio_3d.emission_angle_filter_attenuation_db = -18.0 # Clearly muffled & softer from behind
	_audio_3d.finished.connect(_on_track_finished)
	add_child(_audio_3d)

	_click_audio = AudioStreamPlayer3D.new()
	_click_audio.bus = "SFX"
	_click_audio.stream = load("res://assets/valid_ui.mp3") as AudioStream
	_click_audio.volume_db = -6.0
	add_child(_click_audio)

	_hit_audio = AudioStreamPlayer3D.new()
	_hit_audio.bus = "SFX"
	_hit_audio.stream = load("res://assets/hit.mp3") as AudioStream
	_hit_audio.volume_db = -8.0
	add_child(_hit_audio)


func _on_body_entered(_body: Node) -> void :
	if _hit_cooldown <= 0.0 and _last_vel.length() > 1.8 and _hit_audio and _hit_audio.stream:
		_hit_audio.play()
		_hit_cooldown = 0.25


func _process(delta: float) -> void :
	_last_vel = linear_velocity
	if _hit_cooldown > 0.0:
		_hit_cooldown -= delta

	# Animate speakers, LCD glow, LED & VU bars when playing
	var playing_now := is_on and _audio_3d != null and _audio_3d.playing
	if playing_now:
		_pulse_time += delta * 11.0
		var beat := 1.0 + 0.045 * absf(sin(_pulse_time))
		if _speaker_l:
			_speaker_l.scale = Vector3(beat, 1.0, beat)
		if _speaker_r:
			_speaker_r.scale = Vector3(beat, 1.0, beat)
		if _reel_l:
			_reel_l.rotate_z(-delta * 4.2)
		if _reel_r:
			_reel_r.rotate_z(-delta * 4.2)
		if _lcd_mat:
			_lcd_mat.emission = Color(0.18, 0.85, 0.36, 1.0)
			_lcd_mat.emission_energy_multiplier = 1.4
		if _led_mat:
			_led_mat.emission_energy_multiplier = 2.5
		if _label_3d:
			var t3d := _current_track_name if _current_track_name != "" else "RADIO"
			if t3d.length() > 24:
				t3d = t3d.substr(0, 23) + "…"
			_label_3d.text = "♪ " + t3d
			_label_3d.visible = true
		for i in range(_vu_bars.size()):
			var b := _vu_bars[i]
			b.visible = true
			var h := clampf(0.25 + 0.75 * absf(sin(_pulse_time * (0.9 + i * 0.23) + i * 1.1)), 0.15, 1.0)
			b.scale = Vector3(1.0, h, 1.0)
	else:
		if _speaker_l:
			_speaker_l.scale = Vector3.ONE
		if _speaker_r:
			_speaker_r.scale = Vector3.ONE
		if _lcd_mat:
			_lcd_mat.emission = Color(0.05, 0.12, 0.06, 1.0)
			_lcd_mat.emission_energy_multiplier = 0.15
		if _led_mat:
			_led_mat.emission_energy_multiplier = 0.0
		if _label_3d:
			_label_3d.visible = false
		for b in _vu_bars:
			b.visible = false

	# Poll Android music sync/import status if active
	if _music_polling:
		_music_poll_accum += delta
		if _music_poll_accum >= 0.30:
			_music_poll_accum = 0.0
			_poll_android_music_status()

	# Pump throttled P2P audio chunks (4 chunks/frame, zero gameplay stutter!)
	if not _tx_queue.is_empty():
		_pump_tx_chunks()

	# Periodic silent timestamp heartbeat (every 10s on Host) to keep all Co-op peers tightly in sync (< 0.45s drift)
	if playing_now and Net and Net.in_session() and Net.is_host():
		_sync_heartbeat_accum += delta
		if _sync_heartbeat_accum >= 10.0:
			_sync_heartbeat_accum = 0.0
			_broadcast_radio_state()


# ==============================================================================
# INTERACTION & GAMEPLAY HOOKS
# ==============================================================================

func get_controls() -> Array:
	return [
		{"action": "interact", "label": "RADIO"},
	]


func interact() -> void :
	if _click_audio and _click_audio.stream:
		_click_audio.play()
	if _ui_layer != null and is_instance_valid(_ui_layer):
		_close_ui()
	else:
		_open_ui()


func _load_saved_prefs() -> void :
	var cfg := ConfigFile.new()
	if cfg.load(RADIO_STATE_CFG) == OK:
		volume_pct = clampf(float(cfg.get_value("radio", "volume", 0.80)), 0.0, 1.0)
		_track_idx = maxi(0, int(cfg.get_value("radio", "track_idx", 0)))
		shuffle_mode = bool(cfg.get_value("radio", "shuffle", false))
		loop_one_mode = bool(cfg.get_value("radio", "loop_one", false))


func _save_prefs() -> void :
	var cfg := ConfigFile.new()
	cfg.set_value("radio", "volume", volume_pct)
	cfg.set_value("radio", "track_idx", _track_idx)
	cfg.set_value("radio", "shuffle", shuffle_mode)
	cfg.set_value("radio", "loop_one", loop_one_mode)
	cfg.save(RADIO_STATE_CFG)


# ==============================================================================
# MUSIC LIBRARY LOADING (.mp3 / .ogg / .wav) + BUILT-IN FALLBACK
# ==============================================================================

func _is_audio_ext(fname: String) -> bool:
	var l := fname.to_lower()
	return l.ends_with(".mp3") or l.ends_with(".ogg") or l.ends_with(".wav")


func _refresh_track_list() -> void :
	_tracks.clear()
	var seen: Dictionary = {}
	var scan_dirs: Array[String] = [ProjectSettings.globalize_path(RADIO_MUSIC_DIR)]
	if OS.has_feature("android"):
		scan_dirs.append("/storage/emulated/0/Download/P.I.T.T NATIVE/Music")

	var found_files: Array[Dictionary] = []
	for dir_path in scan_dirs:
		var d := DirAccess.open(dir_path)
		if d == null:
			continue
		d.list_dir_begin()
		var f := d.get_next()
		while f != "":
			if not d.current_is_dir() and _is_audio_ext(f):
				var key := f.to_lower()
				if not seen.has(key):
					seen[key] = true
					found_files.append({
						"name": f.get_basename(),
						"file_name": f,
						"ext": f.get_extension().to_lower(),
						"path": dir_path.path_join(f),
						"builtin": false,
					})
			f = d.get_next()
		d.list_dir_end()

	found_files.sort_custom(func(a, b): return String(a["name"]).naturalnocasecmp_to(String(b["name"])) < 0)
	var seen_hashes: Dictionary = {}
	for lf in found_files:
		var lh := _compute_file_hash(String(lf["path"]))
		lf["hash"] = lh
		seen_hashes[lh] = true

	# Merge remote shared Co-op tracks (from Host / other Guests) so everyone sees the full playlist!
	var merged: Array[Dictionary] = found_files.duplicate()
	for rt in _remote_tracks:
		var rh := String(rt.get("hash", ""))
		if rh == "" or seen_hashes.has(rh):
			continue
		seen_hashes[rh] = true
		var entry: Dictionary = rt.duplicate()
		var cache_p := ProjectSettings.globalize_path(RADIO_NET_CACHE_DIR).path_join("%s.%s" % [rh, String(rt.get("ext", "mp3"))])
		entry["path"] = cache_p
		entry["builtin"] = false
		entry["remote"] = true
		merged.append(entry)

	if not merged.is_empty():
		_tracks = merged
	else:
		# Empty custom folder -> fallback ONLY to our Launcher theme (zero original game tracks)
		for i in range(BUILTIN_TRACKS.size()):
			var bt: Dictionary = BUILTIN_TRACKS[i].duplicate()
			bt["builtin_idx"] = i
			_tracks.append(bt)

	if _track_idx >= _tracks.size():
		_track_idx = 0
	_update_ui_labels()
	if Net and Net.in_session() and not found_files.is_empty():
		_broadcast_playlist_manifest()


func _load_audio_stream_from_path(path: String, is_builtin: bool) -> AudioStream:
	if is_builtin:
		return load(path) as AudioStream
	if not FileAccess.file_exists(path):
		return null
	var ext := path.get_extension().to_lower()
	if ext == "mp3":
		return AudioStreamMP3.load_from_file(path)
	elif ext == "ogg":
		return AudioStreamOggVorbis.load_from_file(path)
	elif ext == "wav":
		return AudioStreamWAV.load_from_file(path)
	return null


func _apply_volume() -> void :
	if _audio_3d == null:
		return
	if volume_pct <= 0.01:
		_audio_3d.volume_db = -80.0
	else:
		_audio_3d.volume_db = linear_to_db(volume_pct * 1.15)


func _update_global_music_duck() -> void :
	var any_playing := false
	for r in _active_radios:
		if is_instance_valid(r) and r.is_on and r.volume_pct > 0.05:
			any_playing = true
			break
	var idx := AudioServer.get_bus_index("Music")
	if idx < 0:
		return
	if _music_duck_effect_idx < 0 or _music_duck_effect_idx >= AudioServer.get_bus_effect_count(idx):
		var eff := AudioEffectAmplify.new()
		eff.volume_db = 0.0
		AudioServer.add_bus_effect(idx, eff)
		_music_duck_effect_idx = AudioServer.get_bus_effect_count(idx) - 1
	var amp := AudioServer.get_bus_effect(idx, _music_duck_effect_idx) as AudioEffectAmplify
	if amp:
		amp.volume_db = -24.0 if any_playing else 0.0


func _play_current_track(seek_sec: float = 0.0, broadcast: bool = true) -> void :
	if _tracks.is_empty():
		_refresh_track_list()
	if _tracks.is_empty():
		return
	_track_idx = (_track_idx % _tracks.size() + _tracks.size()) % _tracks.size()
	var trk: Dictionary = _tracks[_track_idx]
	var is_bt: bool = bool(trk.get("builtin", false))
	var path: String = String(trk.get("path", ""))
	if bool(trk.get("remote", false)) and not FileAccess.file_exists(path):
		# Remote shared track still downloading in background -> prioritize and play automatically once ready!
		_current_is_builtin = false
		_current_track_name = String(trk.get("name", "Track"))
		_current_track_ext = String(trk.get("ext", "mp3"))
		_current_track_hash = String(trk.get("hash", ""))
		_current_file_path = path
		is_on = true
		_request_single_track_download(trk, 0.0)
		_update_ui_labels()
		return
	var st := _load_audio_stream_from_path(path, is_bt)
	if st == null:
		_net_sync_status = "Error loading: " + String(trk.get("name", ""))
		_update_ui_labels()
		return

	_current_is_builtin = is_bt
	_current_builtin_idx = int(trk.get("builtin_idx", 0))
	_current_track_name = String(trk.get("name", "Track"))
	_current_track_ext = String(trk.get("ext", "mp3"))
	_current_file_path = path
	_current_track_hash = _compute_file_hash(path) if not is_bt else ("builtin_%d" % _current_builtin_idx)
	_net_sync_status = ""

	_audio_3d.stream = st
	_apply_volume()
	_audio_3d.play(maxf(0.0, seek_sec))
	is_on = true
	_save_prefs()
	_update_global_music_duck()
	_update_ui_labels()
	if broadcast:
		_broadcast_radio_state()


func _stop_radio(broadcast: bool = true) -> void :
	is_on = false
	if _audio_3d:
		_audio_3d.stop()
	_net_sync_status = ""
	_update_global_music_duck()
	_update_ui_labels()
	if broadcast:
		_broadcast_radio_state()


func _on_track_finished() -> void :
	if not is_on:
		return
	# Only the local player who started playback (or Host in solo) auto-advances
	if Net == null or not Net.in_session() or Net.is_host():
		if loop_one_mode:
			_play_current_track(0.0, true)
			return
		var sz := maxi(1, _tracks.size())
		if shuffle_mode and sz > 1:
			var next_i := _track_idx
			while next_i == _track_idx:
				next_i = randi() % sz
			_track_idx = next_i
		else:
			_track_idx = (_track_idx + 1) % sz
		_play_current_track(0.0, true)


func _delete_current_track() -> void :
	if _tracks.is_empty() or _track_idx >= _tracks.size():
		return
	var trk: Dictionary = _tracks[_track_idx]
	if bool(trk.get("builtin", false)):
		return
	var p := String(trk.get("path", ""))
	if p != "" and FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)
	var was_on := is_on
	_refresh_track_list()
	if was_on:
		_play_current_track(0.0, true)
	else:
		_update_ui_labels()


func _compute_file_hash(path: String) -> String:
	var h := FileAccess.get_md5(path)
	return h if h != "" else str(path.hash())


# ==============================================================================
# CO-OP (EOS ONLINE + LAN) STATE SYNC & P2P MUSIC CACHE SHARING
# ==============================================================================

func _get_my_net_id() -> int:
	return int(get_meta("net_id", 0))


func _request_current_state_from_host() -> void :
	if not is_instance_valid(self) or not is_inside_tree():
		return
	if Net == null or not Net.in_session() or Net.is_host():
		return
	var req := {"nid": _get_my_net_id(), "ask_state": true}
	var pkt := PackedByteArray([MSG_RADIO_REQ])
	pkt.append_array(JSON.stringify(req).to_utf8_buffer())
	Net.send_reliable(pkt)
	_broadcast_playlist_manifest()


func _broadcast_playlist_manifest() -> void :
	if Net == null or not Net.in_session():
		return
	var items: Array = []
	for t in _tracks:
		if bool(t.get("builtin", false)) or bool(t.get("remote", false)):
			continue
		var p := String(t.get("path", ""))
		if p == "" or not FileAccess.file_exists(p):
			continue
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null:
			continue
		var sz := f.get_length()
		f.close()
		if sz <= 1024 or sz > MAX_NET_SHARE_BYTES:
			continue
		var h := String(t.get("hash", ""))
		if h == "":
			h = _compute_file_hash(p)
		items.append({"hash": h, "name": String(t.get("name", "Track")), "ext": String(t.get("ext", "mp3"))})
		if items.size() >= 24:
			break
	if items.is_empty():
		return
	var payload := {"from_host": 1 if Net.is_host() else 0, "tracks": items}
	var raw := PackedByteArray([MSG_RADIO_LIST])
	raw.append_array(JSON.stringify(payload).to_utf8_buffer())
	Net.send_reliable(raw)


func _apply_remote_playlist(sender: int, data_dict: Dictionary) -> void :
	var from_host := int(data_dict.get("from_host", 0)) == 1
	var owner_peer: int = 0 if (not Net.is_host() and from_host) else sender
	var incoming = data_dict.get("tracks", [])
	if not (incoming is Array):
		return
	var changed := false
	for item in incoming:
		if not (item is Dictionary):
			continue
		var h := String(item.get("hash", ""))
		if h == "":
			continue
		var exists := false
		for rt in _remote_tracks:
			if String(rt.get("hash", "")) == h:
				exists = true
				break
		if not exists:
			var rec := {
				"hash": h,
				"name": String(item.get("name", "Track")),
				"ext": String(item.get("ext", "mp3")),
				"owner_peer": owner_peer,
				"remote": true,
			}
			_remote_tracks.append(rec)
			changed = true
			if _find_cached_or_local_by_hash(h, String(rec["ext"])) == "":
				_bg_dl_queue.append(rec)
	if changed:
		# Rebuild merged track list WITHOUT re-broadcasting infinitely
		var prev_hash := _current_track_hash
		var local_only: Array[Dictionary] = []
		var seen_h: Dictionary = {}
		for t in _tracks:
			if not bool(t.get("builtin", false)) and not bool(t.get("remote", false)):
				var lh := String(t.get("hash", ""))
				if lh == "":
					lh = _compute_file_hash(String(t.get("path", "")))
				t["hash"] = lh
				seen_h[lh] = true
				local_only.append(t)
		var merged: Array[Dictionary] = local_only.duplicate()
		for rt in _remote_tracks:
			var rh := String(rt.get("hash", ""))
			if rh == "" or seen_h.has(rh):
				continue
			seen_h[rh] = true
			var e: Dictionary = rt.duplicate()
			e["path"] = ProjectSettings.globalize_path(RADIO_NET_CACHE_DIR).path_join("%s.%s" % [rh, String(rt.get("ext", "mp3"))])
			e["builtin"] = false
			merged.append(e)
		if not merged.is_empty():
			_tracks = merged
			# Keep track index pointed at the currently playing track if found
			for ti in range(_tracks.size()):
				if prev_hash != "" and String(_tracks[ti].get("hash", "")) == prev_hash:
					_track_idx = ti
					break
		_update_ui_labels()
		_pump_next_bg_download()


func _request_single_track_download(trk: Dictionary, seek_pos: float) -> void :
	var h := String(trk.get("hash", ""))
	if h == "" or _rx_transfers.has(h):
		return
	var origin_peer := int(trk.get("owner_peer", 0))
	_rx_transfers[h] = {
		"name": String(trk.get("name", "Track")),
		"ext": String(trk.get("ext", "mp3")),
		"total_chunks": 0,
		"received": 0,
		"chunks": [],
		"target_pos": seek_pos,
		"start_ms": Time.get_ticks_msec(),
	}
	var req := {"nid": _get_my_net_id(), "hash": h, "to": origin_peer, "from": 0, "prio": 1 if seek_pos >= 0.0 else 0}
	var pkt := PackedByteArray([MSG_RADIO_REQ])
	pkt.append_array(JSON.stringify(req).to_utf8_buffer())
	if Net.is_host() and origin_peer > 0:
		Net.send_to(origin_peer, pkt, true)
	else:
		Net.send_reliable(pkt)


func _pump_next_bg_download() -> void :
	if Net == null or not Net.in_session() or not _rx_transfers.is_empty():
		return
	while not _bg_dl_queue.is_empty():
		var next_trk: Dictionary = _bg_dl_queue.pop_front()
		var h := String(next_trk.get("hash", ""))
		var ext := String(next_trk.get("ext", "mp3"))
		if h != "" and _find_cached_or_local_by_hash(h, ext) == "":
			_request_single_track_download(next_trk, -1.0)
			return


func _get_local_peer_id() -> int:
	if Net == null:
		return 0
	if Net.is_host():
		return 0
	return int(Net.peer_id) if "peer_id" in Net else 0


func _broadcast_radio_state() -> void :
	if Net == null or not Net.in_session():
		return
	var payload := {
		"nid": _get_my_net_id(),
		"on": is_on,
		"vol": volume_pct,
		"hash": _current_track_hash,
		"name": _current_track_name,
		"ext": _current_track_ext,
		"bt": _current_is_builtin,
		"bti": _current_builtin_idx,
		"pos": _audio_3d.get_playback_position() if (_audio_3d and _audio_3d.playing) else 0.0,
		"from_host": 1 if Net.is_host() else 0,
	}
	var raw := PackedByteArray([MSG_RADIO_STATE])
	raw.append_array(JSON.stringify(payload).to_utf8_buffer())
	Net.send_reliable(raw)


static func _find_radio_by_net_id(nid: int):
	for r in _active_radios:
		if is_instance_valid(r) and (nid == 0 or r._get_my_net_id() == nid):
			return r
	for r in _active_radios:
		if is_instance_valid(r):
			return r
	return null


static func _on_net_radio_message(sender: int, data: PackedByteArray) -> void :
	if data.size() < 2:
		return
	var kind := data[0]
	if kind == MSG_RADIO_STATE:
		# If Host received from a Guest, relay to all other Guests!
		if Net and Net.is_host() and sender > 0:
			Net.relay(sender, data, true)
		var txt := data.slice(1).get_string_from_utf8()
		var parsed = JSON.parse_string(txt)
		if not (parsed is Dictionary):
			return
		var radio = _find_radio_by_net_id(int(parsed.get("nid", 0)))
		if radio:
			radio._apply_remote_state(sender, parsed)
	elif kind == MSG_RADIO_LIST:
		if Net and Net.is_host() and sender > 0:
			Net.relay(sender, data, true)
		var ltxt := data.slice(1).get_string_from_utf8()
		var lparsed = JSON.parse_string(ltxt)
		if lparsed is Dictionary:
			var radio_l = _find_radio_by_net_id(0)
			if radio_l:
				radio_l._apply_remote_playlist(sender, lparsed)
	elif kind == MSG_RADIO_REQ:
		var txt := data.slice(1).get_string_from_utf8()
		var parsed = JSON.parse_string(txt)
		if not (parsed is Dictionary):
			return
		var target_peer: int = int(parsed.get("to", 0))
		if Net and Net.is_host() and not bool(parsed.get("ask_state", false)) and target_peer > 0:
			# Stamp true sender ID so the target guest knows who requested it
			parsed["from"] = sender
			var fwd := PackedByteArray([MSG_RADIO_REQ])
			fwd.append_array(JSON.stringify(parsed).to_utf8_buffer())
			Net.send_to(target_peer, fwd, true)
			return
		var radio = _find_radio_by_net_id(int(parsed.get("nid", 0)))
		if radio:
			if bool(parsed.get("ask_state", false)):
				radio._broadcast_playlist_manifest()
				if radio.is_on:
					radio._broadcast_radio_state()
			else:
				radio._handle_audio_request(sender, parsed)
	elif kind == MSG_RADIO_CHUNK:
		# Binary format: [MSG_RADIO_CHUNK, to_peer(u32), chunk_idx(u16), total_chunks(u16), hash_len(u8), hash_utf8, payload...]
		if data.size() < 10:
			return
		var to_peer := data.decode_u32(1)
		if Net and Net.is_host() and to_peer > 0:
			Net.send_to(to_peer, data, true)
			return
		var radio = _find_radio_by_net_id(0)
		if radio:
			radio._handle_audio_chunk(data)


func _apply_remote_state(sender: int, st: Dictionary) -> void :
	volume_pct = clampf(float(st.get("vol", volume_pct)), 0.0, 1.0)
	_apply_volume()
	var want_on := bool(st.get("on", false))
	if not want_on:
		_stop_radio(false)
		return

	var is_bt := bool(st.get("bt", true))
	var pos := maxf(0.0, float(st.get("pos", 0.0)))
	var t_name := String(st.get("name", "Track"))
	var t_hash := String(st.get("hash", ""))
	var t_ext := String(st.get("ext", "mp3"))
	var bt_idx := int(st.get("bti", 0))

	# If we are ALREADY playing this exact track, just snap playback position if drifted (> 0.45s) — no reload stutter!
	if is_on and _audio_3d and _audio_3d.playing and _current_track_hash == t_hash and t_hash != "":
		if absf(_audio_3d.get_playback_position() - pos) > 0.45:
			_audio_3d.seek(pos)
		return

	if is_bt:
		var idx := clampi(bt_idx, 0, BUILTIN_TRACKS.size() - 1)
		var bt: Dictionary = BUILTIN_TRACKS[idx]
		var stream := load(String(bt["path"])) as AudioStream
		if stream:
			_current_is_builtin = true
			_current_builtin_idx = idx
			_current_track_name = String(bt["name"])
			_current_track_hash = "builtin_%d" % idx
			_net_sync_status = ""
			_audio_3d.stream = stream
			_audio_3d.play(pos)
			is_on = true
			_update_global_music_duck()
			_update_ui_labels()
		return

	# Custom track: check if we already have it locally or in user://radio_net_cache/
	var cached_path := _find_cached_or_local_by_hash(t_hash, t_ext)
	if cached_path != "":
		var stream := _load_audio_stream_from_path(cached_path, false)
		if stream:
			_current_is_builtin = false
			_current_track_name = t_name
			_current_track_hash = t_hash
			_current_track_ext = t_ext
			_current_file_path = cached_path
			_net_sync_status = ""
			_audio_3d.stream = stream
			_audio_3d.play(pos)
			is_on = true
			_update_global_music_duck()
			_update_ui_labels()
		return

	# Request the custom track over P2P from the sender!
	_current_is_builtin = false
	_current_track_name = t_name
	_current_track_hash = t_hash
	_current_track_ext = t_ext
	is_on = true

	# Anti-loop guard: if we are ALREADY downloading this exact track, just refresh target_pos and do NOT reset!
	if _rx_transfers.has(t_hash):
		_rx_transfers[t_hash]["target_pos"] = pos
		_rx_transfers[t_hash]["start_ms"] = Time.get_ticks_msec()
		_update_ui_labels()
		return

	_net_sync_status = "Syncing 0%..."
	_update_ui_labels()

	var origin_peer: int = 0 if (not Net.is_host() and int(st.get("from_host", 0)) == 1) else sender
	_rx_transfers[t_hash] = {
		"name": t_name,
		"ext": t_ext,
		"total_chunks": 0,
		"received": 0,
		"chunks": [],
		"target_pos": pos,
		"start_ms": Time.get_ticks_msec(),
	}
	var req := {"nid": _get_my_net_id(), "hash": t_hash, "to": origin_peer, "from": 0, "prio": 1}
	var pkt := PackedByteArray([MSG_RADIO_REQ])
	pkt.append_array(JSON.stringify(req).to_utf8_buffer())
	if Net.is_host() and origin_peer > 0:
		Net.send_to(origin_peer, pkt, true)
	else:
		Net.send_reliable(pkt)


func _find_cached_or_local_by_hash(h: String, ext: String) -> String:
	if h == "":
		return ""
	var cache_file := ProjectSettings.globalize_path(RADIO_NET_CACHE_DIR).path_join("%s.%s" % [h, ext])
	if FileAccess.file_exists(cache_file):
		return cache_file
	for t in _tracks:
		if not bool(t.get("builtin", false)):
			var p := String(t.get("path", ""))
			if _compute_file_hash(p) == h:
				return p
	return ""


func _handle_audio_request(sender: int, req: Dictionary) -> void :
	var h := String(req.get("hash", ""))
	# On Host, sender is ALWAYS the exact Guest key in Net._members! On Guest, req["from"] is 0 (Host) or relayed Guest ID.
	var from_peer := sender if (Net and Net.is_host()) else int(req.get("from", 0))
	if h == "":
		return
	# Find the requested hash across ALL our local custom tracks (supports full playlist background pre-download!)
	var src_path := ""
	if h == _current_track_hash and not _current_is_builtin and _current_file_path != "":
		src_path = _current_file_path
	else:
		for t in _tracks:
			if bool(t.get("builtin", false)) or bool(t.get("remote", false)):
				continue
			var p := String(t.get("path", ""))
			var th := String(t.get("hash", ""))
			if th == "":
				th = _compute_file_hash(p)
			if th == h and FileAccess.file_exists(p):
				src_path = p
				break
	if src_path == "":
		return
	var bytes := FileAccess.get_file_as_bytes(src_path)
	if bytes.is_empty() or bytes.size() > MAX_NET_SHARE_BYTES:
		return
	var total_chunks := int(ceil(float(bytes.size()) / float(CHUNK_SIZE)))
	if total_chunks <= 0 or total_chunks > 16384:
		return
	var is_prio := int(req.get("prio", 0)) == 1
	# Anti-duplicate + Smart Priority: if already queued, promote to front when active track changed!
	for ji in range(_tx_queue.size()):
		var existing_job: Dictionary = _tx_queue[ji]
		if int(existing_job.get("to_peer", -1)) == from_peer and String(existing_job.get("hash", "")) == h:
			if is_prio and ji > 0:
				_tx_queue.remove_at(ji)
				_tx_queue.push_front(existing_job)
			return
	var new_job := {
		"to_peer": from_peer,
		"hash": h,
		"total_chunks": total_chunks,
		"next_chunk": 0,
		"bytes": bytes,
	}
	if is_prio:
		_tx_queue.push_front(new_job)
	else:
		_tx_queue.append(new_job)


func _pump_tx_chunks() -> void :
	if Net == null or not Net.in_session():
		_tx_queue.clear()
		return
	# Fast adaptive transfer rate: 16 chunks/frame on LAN Wi-Fi (~1 MB/s), 10 chunks/frame on EOS Online (~520 KB/s)!
	var is_lan_mode := (EOSManager != null and "current_net_mode" in EOSManager and int(EOSManager.current_net_mode) == 1)
	var max_per_frame := 16 if is_lan_mode else 10
	var sent_this_frame := 0
	while not _tx_queue.is_empty() and sent_this_frame < max_per_frame:
		var job: Dictionary = _tx_queue[0]
		var idx: int = int(job["next_chunk"])
		var total: int = int(job["total_chunks"])
		var bytes: PackedByteArray = job["bytes"]
		var start_off := idx * CHUNK_SIZE
		var end_off := mini(bytes.size(), start_off + CHUNK_SIZE)
		var slice := bytes.slice(start_off, end_off)
		var h_bytes: PackedByteArray = String(job["hash"]).to_utf8_buffer()

		var pkt := PackedByteArray()
		pkt.resize(10)
		pkt[0] = MSG_RADIO_CHUNK
		pkt.encode_u32(1, int(job["to_peer"]))
		pkt.encode_u16(5, idx)
		pkt.encode_u16(7, total)
		pkt[9] = h_bytes.size()
		pkt.append_array(h_bytes)
		pkt.append_array(slice)

		if Net.is_host():
			Net.send_to(int(job["to_peer"]), pkt, true)
		else:
			Net.send_reliable(pkt)

		job["next_chunk"] = idx + 1
		if int(job["next_chunk"]) >= total:
			_tx_queue.pop_front()
		sent_this_frame += 1


func _handle_audio_chunk(data: PackedByteArray) -> void :
	if data.size() < 10:
		return
	var chunk_idx := data.decode_u16(5)
	var total_chunks := data.decode_u16(7)
	var h_len := data[9]
	if data.size() < 10 + h_len or total_chunks <= 0:
		return
	var h := data.slice(10, 10 + h_len).get_string_from_utf8()
	if not _rx_transfers.has(h):
		return
	var rx: Dictionary = _rx_transfers[h]
	if int(rx["total_chunks"]) == 0:
		rx["total_chunks"] = total_chunks
		var arr: Array = []
		arr.resize(total_chunks)
		rx["chunks"] = arr
	var chunks: Array = rx["chunks"]
	if chunk_idx >= chunks.size():
		return
	if chunks[chunk_idx] == null:
		chunks[chunk_idx] = data.slice(10 + h_len)
		rx["received"] = int(rx["received"]) + 1

	var pct := int(round(float(rx["received"]) * 100.0 / float(total_chunks)))
	_net_sync_status = "Syncing %d%%..." % pct
	_update_ui_labels()

	if int(rx["received"]) >= total_chunks:
		var out_path := ProjectSettings.globalize_path(RADIO_NET_CACHE_DIR).path_join("%s.%s" % [h, String(rx["ext"])])
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		if f:
			for c in chunks:
				if c is PackedByteArray:
					f.store_buffer(c)
			f.close()
		_rx_transfers.erase(h)
		_net_sync_status = ""
		if h == _current_track_hash and is_on:
			var elapsed := float(Time.get_ticks_msec() - int(rx["start_ms"])) / 1000.0
			var seek_pos := maxf(0.0, float(rx["target_pos"]) + elapsed)
			var stream := _load_audio_stream_from_path(out_path, false)
			if stream:
				var dur := stream.get_length()
				if dur > 1.0 and seek_pos >= dur:
					seek_pos = fmod(seek_pos, dur)
				_current_file_path = out_path
				_audio_3d.stream = stream
				_apply_volume()
				_audio_3d.play(seek_pos)
				_update_global_music_duck()
				_update_ui_labels()
				# Ask Host for its exact live playback second so any download/decode drift snaps immediately to <0.1s!
				if Net and Net.in_session() and not Net.is_host():
					var ping := {"nid": _get_my_net_id(), "ask_state": true}
					var ppkt := PackedByteArray([MSG_RADIO_REQ])
					ppkt.append_array(JSON.stringify(ping).to_utf8_buffer())
					Net.send_reliable(ppkt)
		else:
			_update_ui_labels()
		# Automatically download the next missing shared track in the playlist!
		_pump_next_bg_download()


# ==============================================================================
# ANDROID MUSIC FOLDER SYNC & MULTI-FILE PICKER BRIDGE
# ==============================================================================

func _trigger_android_music_cmd(cmd: String) -> void :
	if not OS.has_feature("android"):
		_refresh_track_list()
		return
	var st_path := "user://pitt_music_status.txt"
	if FileAccess.file_exists(st_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(st_path))
	var f := FileAccess.open("user://pitt_zip_cmd.txt", FileAccess.WRITE)
	if f:
		f.store_string(cmd)
		f.close()
	_music_polling = true
	_music_poll_accum = 0.0


func _poll_android_music_status() -> void :
	var st_path := "user://pitt_music_status.txt"
	if not FileAccess.file_exists(st_path):
		return
	var txt := FileAccess.get_file_as_string(st_path)
	var state := ""
	for line in txt.split("\n"):
		if line.begins_with("state="):
			state = line.substr(6).strip_edges()
			break
	if state == "" or state == "SYNCING" or state == "PICKING" or state == "IMPORTING":
		return
	_music_polling = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(st_path))
	_refresh_track_list()


# ==============================================================================
# RETRO P.I.T.T. RADIO CONTROL POPUP UI (Touch + Gamepad + Keyboard)
# ==============================================================================

const RADIO_I18N := {
	"prev": {"en": "Prev", "fr": "Préc.", "es": "Ant.", "de": "Zurück", "pt-br": "Ant.", "pl": "Poprz.", "ru": "Пред.", "cn": "上一首", "jp": "前へ", "ko": "이전"},
	"next": {"en": "Next", "fr": "Suiv.", "es": "Sig.", "de": "Weiter", "pt-br": "Próx.", "pl": "Nast.", "ru": "След.", "cn": "下一首", "jp": "次へ", "ko": "다음"},
	"refresh": {"en": "Refresh", "fr": "Actualiser", "es": "Actualizar", "de": "Aktualisieren", "pt-br": "Atualizar", "pl": "Odśwież", "ru": "Обновить", "cn": "刷新", "jp": "更新", "ko": "새로고침"},
	"import": {"en": "Import MP3/OGG", "fr": "Importer MP3/OGG", "es": "Importar MP3/OGG", "de": "MP3/OGG importieren", "pt-br": "Importar MP3/OGG", "pl": "Importuj MP3/OGG", "ru": "Импорт MP3/OGG", "cn": "导入 MP3/OGG", "jp": "MP3/OGGを取り込む", "ko": "MP3/OGG 가져오기"},
	"shuffle": {"en": "Shuffle", "fr": "Aléatoire", "es": "Aleatorio", "de": "Zufall", "pt-br": "Aleatório", "pl": "Losowo", "ru": "Случайно", "cn": "随机", "jp": "シャッフル", "ko": "셔플"},
	"loop": {"en": "Loop 1", "fr": "Boucle", "es": "Repetir", "de": "Wiederh.", "pt-br": "Repetir", "pl": "Pętla", "ru": "Повтор", "cn": "单曲循环", "jp": "ループ", "ko": "반복"},
	"delete": {"en": "Delete", "fr": "Suppr.", "es": "Borrar", "de": "Löschen", "pt-br": "Apagar", "pl": "Usuń", "ru": "Удалить", "cn": "删除", "jp": "削除", "ko": "삭제"},
	"close": {"en": "Close", "fr": "Fermer", "es": "Cerrar", "de": "Schließen", "pt-br": "Fechar", "pl": "Zamknij", "ru": "Закрыть", "cn": "关闭", "jp": "閉じる", "ko": "닫기"},
	"syncing": {"en": "Syncing %d%%...", "fr": "Synchro %d%%...", "es": "Sincronizando %d%%...", "de": "Synchronisiere %d%%...", "pt-br": "Sincronizando %d%%...", "pl": "Synchronizacja %d%%...", "ru": "Синхр. %d%%...", "cn": "同步中 %d%%...", "jp": "同期中 %d%%...", "ko": "동기화 중 %d%%..."},
	"folder_n": {"en": "Folder: Download/P.I.T.T NATIVE/Music (%d tracks)", "fr": "Dossier : Download/P.I.T.T NATIVE/Music (%d pistes)", "es": "Carpeta: Download/P.I.T.T NATIVE/Music (%d pistas)", "de": "Ordner: Download/P.I.T.T NATIVE/Music (%d Titel)", "pt-br": "Pasta: Download/P.I.T.T NATIVE/Music (%d faixas)", "pl": "Folder: Download/P.I.T.T NATIVE/Music (%d utworów)", "ru": "Папка: Download/P.I.T.T NATIVE/Music (%d трек.)", "cn": "目录: Download/P.I.T.T NATIVE/Music (%d 首)", "jp": "フォルダ: Download/P.I.T.T NATIVE/Music (%d 曲)", "ko": "폴더: Download/P.I.T.T NATIVE/Music (%d곡)"},
	"folder_empty": {"en": "Launcher theme — Import MP3/OGG to play your own music", "fr": "Thème Launcher — Importez vos MP3/OGG pour vos musiques", "es": "Tema del Launcher — Importa tus MP3/OGG", "de": "Launcher-Theme — Importiere deine MP3/OGG", "pt-br": "Tema do Launcher — Importe seus MP3/OGG", "pl": "Motyw Launchera — Zaimportuj własne MP3/OGG", "ru": "Тема лаунчера — импортируйте свои MP3/OGG", "cn": "启动器主题 — 导入 MP3/OGG 播放自定义音乐", "jp": "ランチャーテーマ — MP3/OGGを取り込んで再生", "ko": "런처 테마 — MP3/OGG를 가져와 재생하세요"},
}


func _rt(key: String) -> String:
	var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
	var tbl: Dictionary = RADIO_I18N.get(key, {})
	if tbl.has(loc):
		return String(tbl[loc])
	var base := loc.split("-")[0].split("_")[0]
	if tbl.has(base):
		return String(tbl[base])
	return String(tbl.get("en", key))


func _open_ui() -> void :
	if _ui_layer != null and is_instance_valid(_ui_layer):
		return
	_prev_mouse_mode = Input.get_mouse_mode()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_refresh_track_list()

	_ui_layer = CanvasLayer.new()
	_ui_layer.name = "RadioControlUI"
	_ui_layer.layer = 80
	get_tree().root.add_child(_ui_layer)
	# Block player movement, camera look, jump & interact cleanly while Radio UI is open (without pausing 3D music!)
	if MenuManager and MenuManager.current_menu == null:
		MenuManager.current_menu = _ui_layer

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.62)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui_layer.add_child(bg)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(640, 380)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.09, 0.97)
	sb.border_color = Color(0.98, 0.74, 0.12, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	card.add_theme_stylebox_override("panel", sb)
	cc.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var title := Label.new()
	title.text = "📻  P.I.T.T. RADIO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if PIXEL_FONT:
		title.add_theme_font_override("font", PIXEL_FONT)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.98, 0.74, 0.12, 1.0))
	vb.add_child(title)

	# LCD Track readout
	var lcd_panel := PanelContainer.new()
	var lsb := StyleBoxFlat.new()
	lsb.bg_color = Color(0.03, 0.08, 0.05, 0.95)
	lsb.border_color = Color(0.22, 0.78, 0.36, 0.85)
	lsb.set_border_width_all(2)
	lsb.set_corner_radius_all(6)
	lsb.content_margin_left = 12
	lsb.content_margin_right = 12
	lsb.content_margin_top = 10
	lsb.content_margin_bottom = 10
	lcd_panel.add_theme_stylebox_override("panel", lsb)
	vb.add_child(lcd_panel)

	var lcd_vb := VBoxContainer.new()
	lcd_vb.add_theme_constant_override("separation", 4)
	lcd_panel.add_child(lcd_vb)

	_ui_track_lbl = Label.new()
	_ui_track_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if PIXEL_FONT:
		_ui_track_lbl.add_theme_font_override("font", PIXEL_FONT)
	_ui_track_lbl.add_theme_font_size_override("font_size", 14)
	_ui_track_lbl.add_theme_color_override("font_color", Color(0.32, 0.98, 0.48, 1.0))
	lcd_vb.add_child(_ui_track_lbl)

	_ui_status_lbl = Label.new()
	_ui_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ui_status_lbl.add_theme_font_size_override("font_size", 13)
	_ui_status_lbl.add_theme_color_override("font_color", Color(0.75, 0.85, 0.78, 0.9))
	lcd_vb.add_child(_ui_status_lbl)

	# Transport Row: Prev | ON/OFF | Next
	var tr_hb := HBoxContainer.new()
	tr_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	tr_hb.add_theme_constant_override("separation", 14)
	vb.add_child(tr_hb)

	var prev_btn := _make_btn("⏮️ " + _rt("prev"), 160, Color(0.9, 0.93, 0.98, 1.0))
	prev_btn.pressed.connect(func():
		_play_click()
		_track_idx = (_track_idx - 1 + maxi(1, _tracks.size())) % maxi(1, _tracks.size())
		_play_current_track(0.0, true))
	tr_hb.add_child(prev_btn)

	_ui_play_btn = _make_btn("▶ ON", 180, Color(0.28, 0.98, 0.48, 1.0))
	_ui_play_btn.pressed.connect(func():
		_play_click()
		if is_on:
			_stop_radio(true)
		else:
			_play_current_track(0.0, true))
	tr_hb.add_child(_ui_play_btn)

	var next_btn := _make_btn(_rt("next") + " ⏭️", 160, Color(0.9, 0.93, 0.98, 1.0))
	next_btn.pressed.connect(func():
		_play_click()
		_track_idx = (_track_idx + 1) % maxi(1, _tracks.size())
		_play_current_track(0.0, true))
	tr_hb.add_child(next_btn)

	# Volume Row: - | Slider | + | %
	var vol_hb := HBoxContainer.new()
	vol_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vol_hb.add_theme_constant_override("separation", 10)
	vb.add_child(vol_hb)

	var v_dn := _make_btn("🔉 -", 84, Color(0.9, 0.9, 0.95, 1.0))
	v_dn.pressed.connect(func(): _set_volume(volume_pct - 0.10))
	vol_hb.add_child(v_dn)

	_ui_vol_slider = HSlider.new()
	_ui_vol_slider.min_value = 0.0
	_ui_vol_slider.max_value = 100.0
	_ui_vol_slider.step = 5.0
	_ui_vol_slider.custom_minimum_size = Vector2(260, 44)
	_ui_vol_slider.value = round(volume_pct * 100.0)
	_ui_vol_slider.value_changed.connect(func(v: float): _set_volume(v / 100.0))
	vol_hb.add_child(_ui_vol_slider)

	var v_up := _make_btn("🔊 +", 84, Color(0.9, 0.9, 0.95, 1.0))
	v_up.pressed.connect(func(): _set_volume(volume_pct + 0.10))
	vol_hb.add_child(v_up)

	_ui_vol_lbl = Label.new()
	_ui_vol_lbl.custom_minimum_size = Vector2(72, 0)
	_ui_vol_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if PIXEL_FONT:
		_ui_vol_lbl.add_theme_font_override("font", PIXEL_FONT)
	_ui_vol_lbl.add_theme_font_size_override("font_size", 14)
	_ui_vol_lbl.add_theme_color_override("font_color", Color(0.98, 0.78, 0.18, 1.0))
	vol_hb.add_child(_ui_vol_lbl)

	# Mode Row: Shuffle | Loop 1 | Delete Track
	var md_hb := HBoxContainer.new()
	md_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	md_hb.add_theme_constant_override("separation", 10)
	vb.add_child(md_hb)

	_ui_shuffle_btn = _make_btn("🔀 " + _rt("shuffle"), 170, Color(0.75, 0.80, 0.88, 1.0))
	_ui_shuffle_btn.pressed.connect(func():
		_play_click()
		shuffle_mode = not shuffle_mode
		_save_prefs()
		_update_ui_labels())
	md_hb.add_child(_ui_shuffle_btn)

	_ui_loop_btn = _make_btn("🔁 " + _rt("loop"), 160, Color(0.75, 0.80, 0.88, 1.0))
	_ui_loop_btn.pressed.connect(func():
		_play_click()
		loop_one_mode = not loop_one_mode
		_save_prefs()
		_update_ui_labels())
	md_hb.add_child(_ui_loop_btn)

	_ui_del_btn = _make_btn("🗑️ " + _rt("delete"), 150, Color(1.0, 0.45, 0.40, 1.0))
	_ui_del_btn.pressed.connect(func():
		_play_click()
		_delete_current_track())
	md_hb.add_child(_ui_del_btn)

	# Music Folder Row: Refresh | Import MP3/OGG
	var mf_hb := HBoxContainer.new()
	mf_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	mf_hb.add_theme_constant_override("separation", 12)
	vb.add_child(mf_hb)

	var ref_btn := _make_btn("🔄 " + _rt("refresh"), 220, Color(0.45, 0.88, 1.0, 1.0))
	ref_btn.pressed.connect(func():
		_play_click()
		_trigger_android_music_cmd("SYNC_MUSIC"))
	mf_hb.add_child(ref_btn)

	var imp_btn := _make_btn("📁 " + _rt("import"), 260, Color(0.98, 0.78, 0.18, 1.0))
	imp_btn.pressed.connect(func():
		_play_click()
		_trigger_android_music_cmd("PICK_MUSIC"))
	mf_hb.add_child(imp_btn)

	# Close Button
	var close_btn := _make_btn("✕ " + _rt("close"), 180, Color(1.0, 0.55, 0.45, 1.0))
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func():
		_play_click()
		_close_ui())
	vb.add_child(close_btn)

	# Explicit gamepad focus navigation graph (D-pad / Left Stick)
	for ctrl in [prev_btn, _ui_play_btn, next_btn, v_dn, _ui_vol_slider, v_up, _ui_shuffle_btn, _ui_loop_btn, _ui_del_btn, ref_btn, imp_btn, close_btn]:
		ctrl.focus_mode = Control.FOCUS_ALL
	prev_btn.focus_neighbor_right = _ui_play_btn.get_path()
	prev_btn.focus_neighbor_bottom = v_dn.get_path()
	_ui_play_btn.focus_neighbor_left = prev_btn.get_path()
	_ui_play_btn.focus_neighbor_right = next_btn.get_path()
	_ui_play_btn.focus_neighbor_bottom = _ui_vol_slider.get_path()
	next_btn.focus_neighbor_left = _ui_play_btn.get_path()
	next_btn.focus_neighbor_bottom = v_up.get_path()
	v_dn.focus_neighbor_top = prev_btn.get_path()
	v_dn.focus_neighbor_right = _ui_vol_slider.get_path()
	v_dn.focus_neighbor_bottom = _ui_shuffle_btn.get_path()
	_ui_vol_slider.focus_neighbor_top = _ui_play_btn.get_path()
	_ui_vol_slider.focus_neighbor_left = v_dn.get_path()
	_ui_vol_slider.focus_neighbor_right = v_up.get_path()
	_ui_vol_slider.focus_neighbor_bottom = _ui_loop_btn.get_path()
	v_up.focus_neighbor_top = next_btn.get_path()
	v_up.focus_neighbor_left = _ui_vol_slider.get_path()
	v_up.focus_neighbor_bottom = _ui_del_btn.get_path()
	_ui_shuffle_btn.focus_neighbor_top = v_dn.get_path()
	_ui_shuffle_btn.focus_neighbor_right = _ui_loop_btn.get_path()
	_ui_shuffle_btn.focus_neighbor_bottom = ref_btn.get_path()
	_ui_loop_btn.focus_neighbor_top = _ui_vol_slider.get_path()
	_ui_loop_btn.focus_neighbor_left = _ui_shuffle_btn.get_path()
	_ui_loop_btn.focus_neighbor_right = _ui_del_btn.get_path()
	_ui_loop_btn.focus_neighbor_bottom = ref_btn.get_path()
	_ui_del_btn.focus_neighbor_top = v_up.get_path()
	_ui_del_btn.focus_neighbor_left = _ui_loop_btn.get_path()
	_ui_del_btn.focus_neighbor_bottom = imp_btn.get_path()
	ref_btn.focus_neighbor_top = _ui_shuffle_btn.get_path()
	ref_btn.focus_neighbor_right = imp_btn.get_path()
	ref_btn.focus_neighbor_bottom = close_btn.get_path()
	imp_btn.focus_neighbor_top = _ui_del_btn.get_path()
	imp_btn.focus_neighbor_left = ref_btn.get_path()
	imp_btn.focus_neighbor_bottom = close_btn.get_path()
	close_btn.focus_neighbor_top = ref_btn.get_path()

	_update_ui_labels()
	_ui_play_btn.grab_focus.call_deferred()


func _make_btn(txt: String, min_w: float, col: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(min_w, 48)
	if PIXEL_FONT:
		b.add_theme_font_override("font", PIXEL_FONT)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", col)
	return b


func _play_click() -> void :
	if _click_audio and _click_audio.stream:
		_click_audio.play()
	if PostProcessManager and PostProcessManager.has_method("vibrate_ui"):
		PostProcessManager.vibrate_ui(12)


func _set_volume(v: float) -> void :
	volume_pct = clampf(v, 0.0, 1.0)
	_apply_volume()
	_save_prefs()
	_update_global_music_duck()
	_update_ui_labels()
	if is_on:
		_broadcast_radio_state()


func _update_ui_labels() -> void :
	if _ui_layer == null or not is_instance_valid(_ui_layer):
		return
	if _ui_play_btn:
		_ui_play_btn.text = ("⏸ OFF" if is_on else "▶ ON")
		_ui_play_btn.add_theme_color_override("font_color", Color(1.0, 0.45, 0.35, 1.0) if is_on else Color(0.28, 0.98, 0.48, 1.0))
	if _ui_shuffle_btn:
		_ui_shuffle_btn.text = ("🔀 " + _rt("shuffle") + (" ✓" if shuffle_mode else ""))
		_ui_shuffle_btn.add_theme_color_override("font_color", Color(0.28, 0.98, 0.48, 1.0) if shuffle_mode else Color(0.75, 0.80, 0.88, 1.0))
	if _ui_loop_btn:
		_ui_loop_btn.text = ("🔁 " + _rt("loop") + (" ✓" if loop_one_mode else ""))
		_ui_loop_btn.add_theme_color_override("font_color", Color(0.98, 0.78, 0.18, 1.0) if loop_one_mode else Color(0.75, 0.80, 0.88, 1.0))
	if _ui_del_btn:
		var is_cur_bt := _tracks.is_empty() or bool(_tracks[clampi(_track_idx, 0, maxi(0, _tracks.size() - 1))].get("builtin", true))
		_ui_del_btn.disabled = is_cur_bt
	if _ui_vol_lbl:
		_ui_vol_lbl.text = "%d%%" % int(round(volume_pct * 100.0))
	if _ui_vol_slider:
		_ui_vol_slider.set_value_no_signal(round(volume_pct * 100.0))
	if _ui_track_lbl:
		var nm := _current_track_name if _current_track_name != "" else (String(_tracks[_track_idx].get("name", "—")) if not _tracks.is_empty() else "—")
		if nm.length() > 30:
			nm = nm.substr(0, 29) + "…"
		_ui_track_lbl.text = "%02d / %02d  •  %s" % [_track_idx + 1, maxi(1, _tracks.size()), nm]
	if _ui_status_lbl:
		if _net_sync_status != "":
			_ui_status_lbl.text = _net_sync_status
		else:
			var has_custom := (not _tracks.is_empty()) and (not bool(_tracks[0].get("builtin", true)))
			if has_custom:
				_ui_status_lbl.text = _rt("folder_n") % _tracks.size()
			else:
				_ui_status_lbl.text = _rt("folder_empty")


func _close_ui() -> void :
	if MenuManager and MenuManager.current_menu == _ui_layer:
		MenuManager.current_menu = null
	if _ui_layer != null and is_instance_valid(_ui_layer):
		_ui_layer.queue_free()
	_ui_layer = null
	_ui_track_lbl = null
	_ui_status_lbl = null
	_ui_play_btn = null
	_ui_shuffle_btn = null
	_ui_loop_btn = null
	_ui_del_btn = null
	_ui_vol_lbl = null
	_ui_vol_slider = null
	if _prev_mouse_mode == Input.MOUSE_MODE_CAPTURED and (MenuManager == null or MenuManager.current_menu == null):
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _input(event: InputEvent) -> void :
	if _ui_layer == null or not is_instance_valid(_ui_layer):
		return
	# Gamepad shortcuts while Radio UI is open (L1/R1 = Prev/Next track, B/Circle/Esc = Close)
	if event is InputEventJoypadButton and event.pressed:
		var jb := event as InputEventJoypadButton
		if jb.button_index == JOY_BUTTON_B or jb.button_index == JOY_BUTTON_START:
			_play_click()
			_close_ui()
			get_viewport().set_input_as_handled()
			return
		elif jb.button_index == JOY_BUTTON_LEFT_SHOULDER:
			_play_click()
			_track_idx = (_track_idx - 1 + maxi(1, _tracks.size())) % maxi(1, _tracks.size())
			_play_current_track(0.0, true)
			get_viewport().set_input_as_handled()
			return
		elif jb.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			_play_click()
			_track_idx = (_track_idx + 1) % maxi(1, _tracks.size())
			_play_current_track(0.0, true)
			get_viewport().set_input_as_handled()
			return
	elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("esc"):
		_play_click()
		_close_ui()
		get_viewport().set_input_as_handled()
		return
