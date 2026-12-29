





extends Node

var _warmed: = false
const WARM_MARKER: = "user://pipeline_warm.cfg"
var _cold_cache: int = -1





func is_flagship_gpu() -> bool:
	if not OS.has_feature("android"):
		return true
	if PostProcessManager != null and PostProcessManager.has_method("detect_gpu_profile"):
		return int(PostProcessManager.detect_gpu_profile().get("tier", 0)) >= 1
	var gpu := RenderingServer.get_video_adapter_name().to_lower()
	for kw in [
		"adreno (tm) 85", "adreno 85",
		"adreno (tm) 84", "adreno 84",
		"adreno (tm) 83", "adreno 83",
		"adreno (tm) 75", "adreno 75",
		"adreno (tm) 74", "adreno 74",
		"immortalis-g9", "immortalis-g72", "xclipse 94", "xclipse 95",
	]:
		if gpu.contains(kw):
			return true
	return false


func warm_up() -> void :
	if _warmed:
		return

	_warmed = true
	_run_warmup_staggered()


func _run_warmup_staggered() -> void :
	var flagship := is_flagship_gpu()
	# Wait briefly so world.tscn's initial Vulkan pipeline compilation finishes cleanly first
	await get_tree().create_timer(0.35 if flagship else 1.0).timeout
	await _warm_label3d()
	if not flagship:
		await get_tree().process_frame
	await _warm_combo_audio()
	await _warm_menus()
	await _warm_paint_shaders(flagship)
	mark_warm()
	print("[ResourceWarmer] Pre-warm complete (flagship=%s)." % str(flagship))


func _warm_label3d() -> void :


	var font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	var label: = Label3D.new()
	label.text = "WARMUP"
	label.font = font
	label.font_size = 64
	label.visible = false
	add_child(label)


	await get_tree().process_frame

	label.queue_free()


func _warm_combo_audio() -> void :
	var paths := [
		"res://assets/combo_hit.mp3",
		"res://assets/bonus1.mp3",
		"res://assets/combo_break.mp3",
		"res://assets/combo_warning.mp3",
		"res://assets/TRACK 1 VERSION 2.mp3",
		"res://assets/TRACK 2.mp3",
		"res://assets/Phase3Music.mp3",
		"res://assets/Phase4Music.mp3",
	]
	var _streams: Array = []
	for p in paths:
		_streams.append(load(p))
		await get_tree().process_frame




func _warm_menus() -> void :
	for path in [
		MenuManager.END_OF_GAME_SCENE, 
		MenuManager.SESSION_COMPLETE_SCENE, 
		MenuManager.CREDITS_MENU_SCENE, 
		MenuManager.OPTIONS_MENU_SCENE, 
	]:
		if not MenuManager._menu_scene_cache.has(path):
			var packed: = load(path) as PackedScene

			if packed:
				MenuManager._menu_scene_cache[path] = packed

		await get_tree().process_frame


func reset():
	_warmed = false




func is_cold_launch() -> bool:
	if _cold_cache != -1:
		return _cold_cache == 1

	var cold: = true
	var config: = ConfigFile.new()

	if config.load(WARM_MARKER) == OK:
		var version: String = ProjectSettings.get_setting("application/config/version", "0.0.0")
		var driver: String = str(OS.get_video_adapter_driver_info())
		cold = config.get_value("warm", "version", "") != version\
		or config.get_value("warm", "driver", "") != driver

	_cold_cache = 1 if cold else 0
	if cold:
		print("[ResourceWarmer] Cold launch detected — gentle loading enabled.")

	return cold



func mark_warm() -> void :
	var config: = ConfigFile.new()
	config.set_value("warm", "version", ProjectSettings.get_setting("application/config/version", "0.0.0"))
	config.set_value("warm", "driver", str(OS.get_video_adapter_driver_info()))
	config.save(WARM_MARKER)
	_cold_cache = 0


func _warm_paint_shaders(flagship: bool = true) -> void :
	var mats: = Paintable.make_warmup_materials()

	if mats.is_empty():
		return

	var cam: = get_viewport().get_camera_3d()
	var box: = BoxMesh.new()
	box.size = Vector3.ONE * 0.001

	# Compile 1 material per frame (or every 2 frames on mid-range GPUs) so Vulkan driver never trips watchdog
	for mat in mats:
		var mi: = MeshInstance3D.new()
		mi.mesh = box
		mi.material_override = mat

		if is_instance_valid(cam):
			cam.add_child(mi)
			mi.position = Vector3(0.0, 0.0, -0.5)
		else:
			add_child(mi)

		await get_tree().process_frame
		if not flagship:
			await get_tree().process_frame
		if is_instance_valid(mi):
			mi.queue_free()
