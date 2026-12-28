




extends CanvasLayer


@export var tip_messages: Array[String] = [
	"LOADING_TIP_01", "LOADING_TIP_02", "LOADING_TIP_03", "LOADING_TIP_04", 
	"LOADING_TIP_05", "LOADING_TIP_06", "LOADING_TIP_07", "LOADING_TIP_08", 
	"LOADING_TIP_09", "LOADING_TIP_10", 
]


@export var min_display_time: float = 0.8
@export var duck_rotation_speed: float = 180.0
@export var duck_rotation_fps: float = 15.0

var _duck_time_accum: float = 0.0


var title_label: Label = null
var progress_bar: ProgressBar = null
var tip_label: Label = null
var duck: MeshInstance3D = null


var is_loading: bool = false
var target_scene_path: String = ""
var progress: Array = []
var dot_timer: float = 0.0
var dot_count: int = 0
var fake_progress: float = 0.0
var _peak_progress: float = 0.0
var elapsed_time: float = 0.0
var _batch_index: int = 0
var _frame_cooldown: int = 0
var _final_scene_pending: bool = false


var _resource_paths: Array[String] = []
var _loaded_resources: Dictionary = {}
var _post_load_callback: Callable
var _loading_batch: bool = false


var _saved_master_db: float = 0.0
var _master_muted: bool = false
var diag_stage: String = "IDLE"
var diag_failed_paths: Array[String] = []
var _diag_dumped: bool = false
var _stall_timer: float = 0.0


func _ready():
	layer = 99
	process_mode = Node.PROCESS_MODE_ALWAYS
	title_label = get_node_or_null("VBoxContainer/Title") as Label
	progress_bar = get_node_or_null("VBoxContainer/ProgressBar") as ProgressBar
	tip_label = get_node_or_null("Tip") as Label
	duck = get_node_or_null("SubViewport/Duck2") as MeshInstance3D
	if title_label == null or progress_bar == null or tip_label == null:
		_build_procedural_loading_ui()
	visible = false


func _build_procedural_loading_ui() -> void :
	var font: FontFile = load("res://launcher/PublicPixel-rv0pA.ttf")
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.032, 0.04, 1.0)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.custom_minimum_size = Vector2(720, 0)
	vbox.add_theme_constant_override("separation", 24)
	center.add_child(vbox)

	title_label = Label.new()
	title_label.text = "LOADING..."
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if font:
		title_label.add_theme_font_override("font", font)
	title_label.add_theme_font_size_override("font_size", 32)
	title_label.add_theme_color_override("font_color", Color(0.9686, 0.7294, 0.0784, 1.0))
	vbox.add_child(title_label)

	progress_bar = ProgressBar.new()
	progress_bar.min_value = 0.0
	progress_bar.max_value = 100.0
	progress_bar.value = 0.0
	progress_bar.custom_minimum_size = Vector2(680, 34)
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(0.10, 0.11, 0.14, 1.0)
	sb_bg.border_color = Color(0.9686, 0.7294, 0.0784, 0.75)
	sb_bg.set_border_width_all(2)
	var sb_fill := StyleBoxFlat.new()
	sb_fill.bg_color = Color(0.9686, 0.7294, 0.0784, 1.0)
	progress_bar.add_theme_stylebox_override("background", sb_bg)
	progress_bar.add_theme_stylebox_override("fill", sb_fill)
	if font:
		progress_bar.add_theme_font_override("font", font)
	progress_bar.add_theme_font_size_override("font_size", 18)
	vbox.add_child(progress_bar)

	tip_label = Label.new()
	tip_label.text = ""
	tip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if font:
		tip_label.add_theme_font_override("font", font)
	tip_label.add_theme_font_size_override("font_size", 16)
	tip_label.add_theme_color_override("font_color", Color(0.85, 0.87, 0.90, 0.9))
	vbox.add_child(tip_label)


func upgrade_from_pck() -> void :
	if duck != null:
		return
	if not ResourceLoader.exists("res://scenes/loading_screen.tscn"):
		return
	var packed := load("res://scenes/loading_screen.tscn") as PackedScene
	if packed == null:
		return
	var inst := packed.instantiate()
	if inst == null:
		return
	# Clear temporary procedural fallback children
	for old_ch in get_children():
		remove_child(old_ch)
		old_ch.queue_free()
	# Move original loading_screen.tscn children (3D spinning duck, SubViewport, original theme/UI) into this autoload!
	var children := inst.get_children()
	for ch in children:
		inst.remove_child(ch)
		add_child(ch)
	inst.free()
	title_label = get_node_or_null("VBoxContainer/Title") as Label
	progress_bar = get_node_or_null("VBoxContainer/ProgressBar") as ProgressBar
	tip_label = get_node_or_null("Tip") as Label
	duck = get_node_or_null("SubViewport/Duck2") as MeshInstance3D
	var sub_vp := get_node_or_null("SubViewport") as SubViewport
	var duck_rect := get_node_or_null("VBoxContainer/TextureRect") as TextureRect
	if sub_vp and duck_rect:
		sub_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		duck_rect.texture = sub_vp.get_texture()
	print("[LoadingScreen] Upgraded to original 3D spinning-duck loading screen from Steam PCK!")


func _process(delta: float):
	if not is_loading:
		return

	if duck:
		_duck_time_accum += delta
		var step: = 1.0 / duck_rotation_fps

		while _duck_time_accum >= step:
			duck.rotation_degrees.y += duck_rotation_speed * step
			_duck_time_accum -= step

	elapsed_time += delta

	dot_timer += delta

	if dot_timer >= 0.4:
		dot_timer = 0.0
		dot_count = (dot_count + 1) % 4
		title_label.text = tr("LOADING_TITLE") + ".".repeat(dot_count) + " ".repeat(3 - dot_count)

	if _loading_batch:
		_process_batch_loading()
	elif _final_scene_pending:
		_process_final_scene()
	else:
		# Watchdog: if progress >= 95% and still visible for > 8.0s, show exact stage & dump diagnostic!
		if progress_bar and progress_bar.value >= 95.0:
			_stall_timer += delta
			if _stall_timer >= 8.0 and not _diag_dumped:
				_diag_dumped = true
				_dump_stall_diag()


func _dump_stall_diag() -> void :
	var pck_info: String = str(get_meta("pck_diag", "none"))
	var failed_str: String = ", ".join(diag_failed_paths.slice(0, 8)) if not diag_failed_paths.is_empty() else "none"
	var msg := "[DIAG 100%%] stage=%s | pck=%s | failed(%d)=%s | target=%s" % [
		diag_stage, pck_info, diag_failed_paths.size(), failed_str, target_scene_path
	]
	if tip_label:
		tip_label.text = msg
	print(msg)
	var log_txt := msg + "\n"
	var glog := OS.get_user_data_dir() + "/logs/godot.log"
	if FileAccess.file_exists(glog):
		var gf := FileAccess.open(glog, FileAccess.READ)
		if gf:
			var full := gf.get_as_text()
			gf.close()
			log_txt += "\n--- GODOT.LOG TAIL ---\n" + full.substr(maxi(0, full.length() - 6000))
	var f1 := FileAccess.open("user://load_100_diag.txt", FileAccess.WRITE)
	if f1:
		f1.store_string(log_txt)
		f1.close()
	var dl_dir := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if dl_dir != "":
		DirAccess.make_dir_recursive_absolute(dl_dir + "/PITT")
		var f2 := FileAccess.open(dl_dir + "/PITT/load_100_diag.txt", FileAccess.WRITE)
		if f2:
			f2.store_string(log_txt)
			f2.close()


func _process_batch_loading() -> void :


	if _frame_cooldown > 0:
		_frame_cooldown -= 1
		return

	if _batch_index >= _resource_paths.size():
		_on_all_resources_loaded()
		return

	var flagship: bool = ResourceWarmer == null or not ResourceWarmer.has_method("is_flagship_gpu") or ResourceWarmer.is_flagship_gpu()
	var cold: bool = ResourceWarmer != null and ResourceWarmer.is_cold_launch()
	var batch_per_frame: int = 4 if flagship else (1 if cold else 3)
	for _step in range(batch_per_frame):
		if _batch_index >= _resource_paths.size():
			_on_all_resources_loaded()
			return
		var path: String = _resource_paths[_batch_index]
		var res: Resource = load(path)
		if res == null:
			push_error("LoadingScreen: Failed to load resource: " + path)
			diag_failed_paths.append(path)
		else:
			_loaded_resources[path] = res
		_batch_index += 1

	_frame_cooldown = 0


	var total: = float(_resource_paths.size() + 1)
	_peak_progress = max(_peak_progress, float(_batch_index) / total)

	if progress_bar:
		progress_bar.value = _peak_progress * 100.0


func load_scene(scene_path: String):
	if is_loading:
		return

	target_scene_path = scene_path
	is_loading = true
	elapsed_time = 0.0
	fake_progress = 0.0
	_peak_progress = 0.0
	dot_count = 0
	progress = []
	_loading_batch = false
	_final_scene_pending = true
	_frame_cooldown = 1

	if tip_label:
		if not tip_messages.is_empty():
			tip_label.text = tr(tip_messages[randi() % tip_messages.size()])
		else:
			tip_label.text = ""

	if title_label:
		title_label.text = tr("LOADING_TITLE") + "    "

	if progress_bar:
		progress_bar.value = 0.0

	$SubViewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	visible = true
	_mute_master()


func load_resources_then_scene(paths: Array[String], scene_path: String, callback: Callable = Callable()):

	if is_loading:
		return

	_resource_paths = paths
	_loaded_resources = {}
	diag_failed_paths.clear()
	diag_stage = "BATCH_LOAD"
	_diag_dumped = false
	_stall_timer = 0.0
	_batch_index = 0
	_frame_cooldown = 0
	_post_load_callback = callback
	_loading_batch = true
	_final_scene_pending = false
	target_scene_path = scene_path
	is_loading = true
	elapsed_time = 0.0
	fake_progress = 0.0
	_peak_progress = 0.0
	dot_count = 0
	progress = []

	if tip_label:
		if not tip_messages.is_empty():
			tip_label.text = tr(tip_messages[randi() % tip_messages.size()])
		else:
			tip_label.text = ""

	if title_label:
		title_label.text = tr("LOADING_TITLE") + "    "

	if progress_bar:
		progress_bar.value = 0.0

	$SubViewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	visible = true
	_mute_master()




func _on_all_resources_loaded():
	_loading_batch = false
	diag_stage = "CALLBACK_START"

	if _post_load_callback.is_valid():
		_post_load_callback.call(_loaded_resources)
	else:
		proceed_to_scene()


func proceed_to_scene() -> void :
	diag_stage = "PROCEED_TO_SCENE"
	progress = []
	_loading_batch = false
	_final_scene_pending = true
	_frame_cooldown = 1


func _process_final_scene() -> void :
	if _frame_cooldown > 0:
		_frame_cooldown -= 1
		return

	if elapsed_time < min_display_time:
		return


	_final_scene_pending = false
	diag_stage = "LOAD_TARGET_SCENE"

	var scene: = load(target_scene_path) as PackedScene

	if progress_bar:
		progress_bar.value = 100.0

	if scene:
		diag_stage = "CHANGE_SCENE"
		var err := get_tree().change_scene_to_packed(scene)
		diag_stage = "CHANGE_SCENE_ERR_%d" % err
		ResourceWarmer.mark_warm()
	else:
		diag_stage = "SCENE_LOAD_NULL"
		push_error("LoadingScreen: Failed to load scene: " + target_scene_path)
		_dump_stall_diag()
		return

	_restore_master()
	await get_tree().create_timer(0.2).timeout
	_hide_loading()


func _hide_loading():
	is_loading = false
	_loading_batch = false
	visible = false
	$SubViewport.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _mute_master():
	if _master_muted:
		return

	var master_bus: = AudioServer.get_bus_index("Master")
	_saved_master_db = AudioServer.get_bus_volume_db(master_bus)
	AudioServer.set_bus_volume_db(master_bus, -80.0)
	_master_muted = true


func _restore_master():
	if not _master_muted:
		return

	var master_bus: = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master_bus, _saved_master_db)
	_master_muted = false


func set_manual_progress(f: float) -> void :
	var total: = float(_resource_paths.size() + 1)
	var base: = float(_resource_paths.size()) / total
	_peak_progress = max(_peak_progress, base + (1.0 - base) * clampf(f, 0.0, 1.0))

	if progress_bar:
		progress_bar.value = _peak_progress * 100.0
