extends Node


var psx_enabled: bool = true
@export_range(1, 4, 0.1) var pixelation_strength: float = 0.8
@export_range(0.0, 1.0, 0.01) var dither_intensity: float = 0.75
@export_range(2, 2560, 1) var color_levels: int = 256
var fps_limit_choice: = 60
var fov_value: = 70.0
var brightness: float = 1.0
var vsync_enabled: bool = true
var fill_screen: bool = true


var render_scale: float = 0.33 if OS.has_feature("android") else 1.0
var quality_preset_index: int = 5 if OS.has_feature("android") else 0 # 5=Custom (33% default on Android)
var window_size: Vector2i = Vector2i(1920, 1080)

# Exact 5-tier scale tables per upscaler mode:
# [Ultra Qualité, Qualité, Équilibré, Performance, Ultra Performance]
const UPSCALER_QUALITY_SCALES := {
	0: [1.00, 0.85, 0.75, 0.60, 0.50], # Désactivé (Bilinéaire)
	1: [0.77, 0.67, 0.59, 0.50, 0.33], # AMD FSR 1.0
	2: [0.77, 0.67, 0.59, 0.50, 0.33], # AMD FSR 2.2 (Temporel)
	3: [0.85, 0.75, 0.67, 0.58, 0.50], # Qualcomm SGSR v1 (Spatial)
	4: [0.77, 0.67, 0.59, 0.50, 0.33], # Qualcomm SGSR v2 (Temporel)
	5: [1.00, 0.85, 0.75, 0.60, 0.50], # Nearest (Pixels)
}


func get_scales_for_upscaler(mode: int) -> Array:
	return UPSCALER_QUALITY_SCALES.get(mode, UPSCALER_QUALITY_SCALES[0])


func set_quality_preset(index: int) -> void :
	quality_preset_index = clampi(index, 0, 5)
	if quality_preset_index < 5:
		var scales := get_scales_for_upscaler(upscaling_mode)
		render_scale = float(scales[quality_preset_index])
	apply_render_scale()
var aa_mode: int = 0 # 0=OFF, 1=FXAA, 2=MSAA 2x, 3=MSAA 4x
var upscaling_mode: int = 0 # 0=Désactivé (Bilinéaire), 1=FSR 1.0, 2=FSR 2.2, 3=SGSR v1, 4=SGSR v2, 5=Nearest
var anisotropic_level: int = 4 # 0=OFF, 1=2x, 2=4x, 3=8x, 4=16x
var retro_target_height: float = 720.0 if OS.has_feature("android") else 360.0 # 360, 540, 720, 0 (native)
var show_perf_hud: bool = false
var touch_controls_mode: int = 0 # 0=Auto (Android sans manette), 1=Activé, 2=Désactivé
var lsfg_multiplier: int = 0 # 0=OFF, 2=x2, 3=x3, 4=x4 (applied at launch via lsfg-vk Vulkan layer)
var lsfg_flow_scale: float = 0.65 # 0.50, 0.65, 0.75, 1.00 (lower = much cooler GPU!)
var thermal_guard_enabled: bool = false # Smart 2-Stage Thermal Governor (OFF par défaut, activable dans Options -> Général)
var thermal_guard_active: bool = false
var thermal_guard_stage: int = 0 # 0=Normal, 1=Soft Cool (SSAO off + 24x24 fog), 2=Active Cool (scale -12% + FPS cap)
var thermal_guard_emergency: bool = false # >=85°C emergency 48 FPS cap
var _thermal_saved_scale: float = -1.0
var flip_screen_180: bool = false # Inverser l'écran paysage à 180° (pratique pour câble USB-C)
var haptics_enabled: bool = true # Retour haptique Android (vibrations fines)
var hud_theme_index: int = 0 # 0=Jaune P.I.T.T., 1=Vert CRT, 2=Cyan, 3=Rouge Alerte
signal hud_theme_changed(col: Color)

const HUD_THEME_COLORS := [
	Color(0.969, 0.729, 0.078, 1.0), # 0: Jaune P.I.T.T. (#F7BA14)
	Color(0.180, 0.910, 0.424, 1.0), # 1: Vert CRT (#2EE86C)
	Color(0.165, 0.831, 0.961, 1.0), # 2: Cyan Industriel (#2AD4F5)
	Color(0.961, 0.259, 0.259, 1.0), # 3: Rouge Alerte (#F54242)
]


func get_hud_theme_color() -> Color:
	return HUD_THEME_COLORS[clampi(hud_theme_index, 0, HUD_THEME_COLORS.size() - 1)]


func set_hud_theme(idx: int) -> void :
	hud_theme_index = clampi(idx, 0, HUD_THEME_COLORS.size() - 1)
	var col := get_hud_theme_color()
	if _touch_hud != null and is_instance_valid(_touch_hud) and _touch_hud.has_method("apply_theme_color"):
		_touch_hud.apply_theme_color(col)
	hud_theme_changed.emit(col)
	save_graphics_settings()


func vibrate_ui(duration_ms: int = 18, amplitude: float = 0.6) -> void :
	if not haptics_enabled or not OS.has_feature("android"):
		return
	Input.vibrate_handheld(clampi(duration_ms, 8, 80), clampf(amplitude, 0.1, 1.0))

var _sgsr_layer: CanvasLayer = null
var _sgsr_material: ShaderMaterial = null
var _sgsr2_effect: SGSRv2CompositorEffect = null
var _sgsr2_compositor: Compositor = null
var _sgsr2_jitter: SGSRv2CameraJitter = null
var fg_measured_native_fps: int = 0
var fg_measured_gen_fps: int = 0
var fg_runtime_active: bool = false
var _perf_hud: CanvasLayer = null
var _touch_hud: CanvasLayer = null
var _menu_throttled: bool = false
var _app_paused: bool = false


var base_resolution: Vector2
var viewport_size: Vector2
var actual_pixelation_strength: float = 1.0
var settings_loaded: bool = false

const PSX_PIXELATION = 0.8
const PSX_DITHER = 0.75
const PSX_COLOR_DEPTH = 256

const NO_PSX_PIXELATION = 0.0
const NO_PSX_DITHER = 0.0
const NO_PSX_COLOR_DEPTH = 2560
const RETRO_TARGET_HEIGHT: = 360.0

var _display_insets_cache: Dictionary = {}
var _display_insets_mtime: int = -1
var _shadowed_lights: Array = []


var graphics_presets = {
	"potato": {
		"msaa": Viewport.MSAA_DISABLED,
		"screen_space_aa": Viewport.SCREEN_SPACE_AA_DISABLED,
		"ssao": false,
		"ssil": false,
		"glow": false,
		"volumetric_fog": false,
		"fog": false,
		"sdfgi": false,
		"adjustment": false,
		"directional_shadow_size": 0,
		"directional_shadow_16_bits": true,
		"directional_shadow_filter": "hard",
		"positional_shadow_size": 0,
		"positional_shadow_16_bits": true,
		"positional_shadow_filter": "hard",
		"positional_quadrant_subdiv": [
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_DISABLED,
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_DISABLED,
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_DISABLED,
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_DISABLED
		],
	},
	"low": {

		"msaa": Viewport.MSAA_DISABLED, 
		"screen_space_aa": Viewport.SCREEN_SPACE_AA_DISABLED, 


		"ssao": false, 
		"ssil": false, 
		"glow": false, 
		"volumetric_fog": false, 
		"fog": true, 
		"sdfgi": false, 
		"adjustment": true, 


		"directional_shadow_size": 0, 
		"directional_shadow_16_bits": true, 
		"directional_shadow_filter": "hard", 

		"positional_shadow_size": 0, 
		"positional_shadow_16_bits": true, 
		"positional_shadow_filter": "hard", 

		"positional_quadrant_subdiv": [
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_DISABLED, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_DISABLED, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_DISABLED, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_DISABLED
		], 
	}, 

	"medium": {

		"msaa": Viewport.MSAA_DISABLED, 
		"screen_space_aa": Viewport.SCREEN_SPACE_AA_DISABLED, 


		"ssao": false, 
		"ssil": false, 
		"glow": true, 
		"volumetric_fog": true, 
		"fog": false, 
		"sdfgi": false, 
		"adjustment": true, 


		"directional_shadow_size": 2048, 
		"directional_shadow_16_bits": false, 
		"directional_shadow_filter": "pcf5", 

		"positional_shadow_size": 2048, 
		"positional_shadow_16_bits": false, 
		"positional_shadow_filter": "pcf5", 

		"positional_quadrant_subdiv": [
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16
		], 
	}, 

	"high": {

		"msaa": Viewport.MSAA_DISABLED, 
		"screen_space_aa": Viewport.SCREEN_SPACE_AA_DISABLED, 


		"ssao": true, 
		"ssil": false, 
		"glow": true, 
		"volumetric_fog": true, 
		"fog": false, 
		"sdfgi": false, 
		"adjustment": true, 


		"directional_shadow_size": 4096, 
		"directional_shadow_16_bits": false, 
		"directional_shadow_filter": "pcf5", 

		"positional_shadow_size": 4096, 
		"positional_shadow_16_bits": false, 
		"positional_shadow_filter": "pcf5", 

		"positional_quadrant_subdiv": [
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16, 
			Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16
		], 
	}
}

var current_preset: String = "low" if OS.has_feature("android") else "medium"


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_sgsr_overlay()
	_setup_sgsr2_pipeline()
	_setup_perf_hud()
	if OS.has_feature("android"):
		DisplayServer.screen_set_keep_on(true)
		_check_legacy_mali_compat()
	_setup_touch_hud()
	await get_tree().process_frame
	load_graphics_settings()
	if OS.has_feature("android"):
		# Re-apply V-Sync (VSYNC_MAILBOX) & FPS limit after Android surface & refresh-rate negotiation settle
		# so the swapchain never stays stuck on FIFO 48 FPS (144Hz/3) at boot!
		get_tree().create_timer(0.6).timeout.connect(func():
			apply_vsync()
			apply_fps_limit()
		)
		get_tree().create_timer(1.8).timeout.connect(func():
			apply_vsync()
			apply_fps_limit()
		)


func _setup_touch_hud() -> void :
	if _touch_hud != null:
		return
	var script_res := load("res://scripts/touch_controls_hud.gd") as GDScript
	if script_res == null:
		return
	_touch_hud = script_res.new() as CanvasLayer
	if _touch_hud:
		add_child(_touch_hud)


func _setup_sgsr2_pipeline() -> void :
	if _sgsr2_effect != null:
		return
	if RenderingServer.get_rendering_device() == null:
		return # Compatibility (OpenGL ES 3) fallback: SGSR v2 stays unavailable, falls back to SGSR v1
	_sgsr2_effect = SGSRv2CompositorEffect.new()
	_sgsr2_compositor = Compositor.new()
	_sgsr2_compositor.compositor_effects = [_sgsr2_effect]

	_sgsr2_jitter = SGSRv2CameraJitter.new()
	_sgsr2_jitter.name = "SGSRv2CameraJitter"
	_sgsr2_jitter.process_mode = Node.PROCESS_MODE_ALWAYS
	_sgsr2_jitter.set_effect(_sgsr2_effect)
	add_child(_sgsr2_jitter)


func _attach_sgsr2_to_world_envs(enable_sgsr2: bool) -> void :
	if _sgsr2_compositor == null:
		return
	if _sgsr2_effect != null:
		var was_enabled := _sgsr2_effect.enabled
		_sgsr2_effect.enabled = enable_sgsr2
		if enable_sgsr2:
			_sgsr2_effect.request_history_reset()
		elif was_enabled:
			# Free 4x RGBA16F compute history/motion textures immediately when SGSR2 is turned OFF
			RenderingServer.call_on_render_thread(_sgsr2_effect.release_textures)
	if _sgsr2_jitter != null:
		_sgsr2_jitter.set_active(enable_sgsr2)
	for world_env in get_tree().get_nodes_in_group("WorldEnvironment"):
		if is_instance_valid(world_env):
			if enable_sgsr2:
				world_env.compositor = _sgsr2_compositor
			elif world_env.compositor == _sgsr2_compositor:
				world_env.compositor = null


func _process(_delta: float) -> void :
	pass


func _exit_tree() -> void :
	var vp := get_viewport()
	if vp:
		vp.disable_3d = false
	_attach_sgsr2_to_world_envs(false)
	if _sgsr2_effect != null:
		RenderingServer.call_on_render_thread(_sgsr2_effect.cleanup)
	_sgsr2_compositor = null
	_sgsr2_effect = null


func _notification(what: int) -> void :
	if not OS.has_feature("android"):
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_app_paused = true
		apply_fps_limit()
		# Smart Auto-Pause on background/incoming call (Solo only — never pause active LAN Co-op!)
		var is_coop: bool = Net != null and Net.in_session()
		if not is_coop and GameState != null and GameState.is_game_started and GameProgression != null and GameProgression.can_pause:
			if MenuManager != null and not MenuManager.game_paused and MenuManager.current_menu == null and not MenuManager.is_overlay_open():
				var pause_menu := get_tree().get_first_node_in_group("PauseMenu")
				if pause_menu:
					MenuManager.open_menu(pause_menu)
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_app_paused = false
		apply_fps_limit()


func _setup_perf_hud() -> void :
	if _perf_hud != null:
		return
	var script_res := load("res://scripts/perf_hud.gd") as GDScript
	if script_res == null:
		return
	_perf_hud = script_res.new() as CanvasLayer
	if _perf_hud:
		_perf_hud.visible = show_perf_hud
		add_child(_perf_hud)


func apply_perf_hud() -> void :
	if _perf_hud == null:
		_setup_perf_hud()
	if _perf_hud != null:
		_perf_hud.visible = show_perf_hud


func apply_screen_flip() -> void :
	if OS.has_feature("android"):
		DisplayServer.screen_set_orientation(
			DisplayServer.SCREEN_REVERSE_LANDSCAPE if flip_screen_180 else DisplayServer.SCREEN_SENSOR_LANDSCAPE
		)


func get_perf_hud() -> CanvasLayer:
	if _perf_hud == null:
		_setup_perf_hud()
	return _perf_hud


func set_lsfg_multiplier(mult: int) -> void :
	lsfg_multiplier = mult if mult in [0, 2, 3, 4] else 0
	if lsfg_multiplier >= 2:
		# Disable Retro PSX when FrameGen is active for clean optical flow
		if psx_enabled:
			apply_psx_toggle(false)
	_attach_sgsr2_to_world_envs(upscaling_mode == 4 and not psx_enabled)
	apply_fps_limit()
	save_lsfg_bootstrap_config()


func save_lsfg_bootstrap_config() -> void :
	var f := FileAccess.open("user://lsfg_settings.cfg", FileAccess.WRITE)
	if f:
		f.store_line("multiplier=%d" % lsfg_multiplier)
		f.store_line("flow_scale=%.2f" % clampf(lsfg_flow_scale, 0.5, 1.0))
		f.store_line("performance_mode=1")
		f.close()


func set_menu_throttle(active: bool) -> void :
	if _menu_throttled == active:
		return
	_menu_throttled = active
	apply_fps_limit()


func _setup_sgsr_overlay() -> void :
	if _sgsr_layer != null:
		return

	var sh := load("res://shaders/sgsr_v1.gdshader") as Shader
	if sh == null:
		push_warning("[PostProcessManager] Could not load res://shaders/sgsr_v1.gdshader")
		return

	_sgsr_material = ShaderMaterial.new()
	_sgsr_material.shader = sh
	_sgsr_material.set_shader_parameter("edge_threshold", 4.0 / 255.0)
	_sgsr_material.set_shader_parameter("edge_sharpness", 2.0)
	_sgsr_material.set_shader_parameter("use_edge_direction", true)

	_sgsr_layer = CanvasLayer.new()
	_sgsr_layer.name = "SGSRv1Layer"
	_sgsr_layer.layer = -100 # Strictly after 3D resolve, strictly before all HUD/Menus (layer >= 1)
	_sgsr_layer.visible = false

	var rect := ColorRect.new()
	rect.name = "SGSRv1Rect"
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.color = Color(1.0, 1.0, 1.0, 1.0)
	rect.material = _sgsr_material
	_sgsr_layer.add_child(rect)
	add_child(_sgsr_layer)

	var vp := get_viewport()
	if vp and not vp.size_changed.is_connected(_update_sgsr_uniforms):
		vp.size_changed.connect(_update_sgsr_uniforms)


func _update_sgsr_uniforms() -> void :
	if _sgsr_material == null:
		return
	var vp := get_viewport()
	if vp == null:
		return
	var tex_size := Vector2(vp.size)
	if tex_size.x < 1.0 or tex_size.y < 1.0:
		tex_size = Vector2(window_size)
	var scale_3d := clampf(vp.scaling_3d_scale, 0.25, 1.0)
	var src_w := maxf(floor(tex_size.x * scale_3d), 1.0)
	var src_h := maxf(floor(tex_size.y * scale_3d), 1.0)
	_sgsr_material.set_shader_parameter("viewport_info", Vector4(1.0 / src_w, 1.0 / src_h, src_w, src_h))


func _update_base_resolution():

	var viewport = get_viewport()

	if viewport and viewport.get_texture():
		viewport_size = viewport.get_texture().get_size()
	else:
		viewport_size = Vector2(window_size)

	base_resolution = viewport_size / 4.0


func set_render_scale(scale: float):
	"Set the actual rendering resolution scale (0.5 = half res, 1.0 = full res)"
	render_scale = clamp(scale, 0.25, 2.0)
	apply_render_scale()


func is_opengl3_compat() -> bool:
	return RenderingServer.get_rendering_device() == null


func apply_render_scale():
	var viewport: = get_viewport()

	if not viewport:
		return

	var use_sgsr1 := false
	var use_sgsr2 := false

	# In OpenGL ES 3 compatibility mode, Vulkan-only upscalers (FSR 1.0, FSR 2.2, SGSR v2) are unavailable
	if is_opengl3_compat() and upscaling_mode in [1, 2, 4]:
		upscaling_mode = 3 if upscaling_mode == 4 else 0

	# Enforce clean compatibility rules per active upscaler:
	# - FSR 1.0 (1), FSR 2.2 (2), SGSR v1 (3), SGSR v2 (4): disable Retro PSX so upscaler actually takes effect!
	# - FSR 2.2 (2), SGSR v2 (4): temporal AA replaces MSAA
	if upscaling_mode in [1, 2, 3, 4] and psx_enabled:
		psx_enabled = false
		for meshPost in get_tree().get_nodes_in_group("retro"):
			meshPost.visible = false
		set_dither_intensity(NO_PSX_DITHER)
		set_color_levels(NO_PSX_COLOR_DEPTH)

	if psx_enabled:
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
		if retro_target_height <= 0.0:
			viewport.scaling_3d_scale = clamp(render_scale, 0.25, 1.0)
		else:
			var win_h: float = max(float(viewport.size.y), 1.0)
			viewport.scaling_3d_scale = clamp(retro_target_height / win_h, 0.25, 1.0)
	else:
		match upscaling_mode:
			0:
				viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			1:
				viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
				viewport.fsr_sharpness = 0.2
			2:
				viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
				viewport.fsr_sharpness = 0.2
			3:
				viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
				use_sgsr1 = true
			4:
				if _sgsr2_effect != null and not _sgsr2_effect._failed:
					# Qualcomm SGSR v2: 2-pass Vulkan Compute temporal accumulation + FSR spatial resolve
					viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
					viewport.fsr_sharpness = 0.25
					use_sgsr2 = true
				else:
					# Fallback to SGSR v1 if Vulkan RenderingDevice is unavailable
					viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
					use_sgsr1 = true
			_:
				viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
		viewport.scaling_3d_scale = clamp(render_scale, 0.25, 1.0 if OS.has_feature("android") else 2.0)

	if _sgsr_layer != null:
		_sgsr_layer.visible = use_sgsr1
		if use_sgsr1:
			_update_sgsr_uniforms()

	_attach_sgsr2_to_world_envs(use_sgsr2)
	apply_quality_extras()

	print("Render scale applied: ", viewport.scaling_3d_scale, " (retro: ", psx_enabled, ")")

	_update_base_resolution()
	update_post_processing()


func _get_retro_resolution() -> Vector2:


	_update_base_resolution()
	if pixelation_strength <= 0.0:
		return viewport_size

	var reference_diagonal: = sqrt(1920.0 * 1920.0 + 1080.0 * 1080.0)
	var current_diagonal: = sqrt(viewport_size.x * viewport_size.x + viewport_size.y * viewport_size.y)
	var strength: = pixelation_strength * (current_diagonal / reference_diagonal)
	var grid_x: = base_resolution.x / strength
	var aspect: = viewport_size.x / viewport_size.y
	return Vector2(grid_x, grid_x / aspect)


func set_window_size(size: Vector2i):
	"Set the resolution. In windowed mode, resizes the window.\n\tIn fullscreen, maps to scaling_3d_scale for the same effect."

	window_size = size

	if OS.has_feature("android"):
		render_scale = 1.0
		apply_render_scale()
		return

	var is_fullscreen = DisplayServer.window_get_mode() in [
		DisplayServer.WINDOW_MODE_FULLSCREEN, 
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	]

	if is_fullscreen:

		var native = DisplayServer.screen_get_size()
		render_scale = float(size.x) / float(native.x)
		render_scale = clamp(render_scale, 0.25, 2.0)
	else:

		DisplayServer.window_set_size(size)
		render_scale = 1.0

	apply_render_scale()


func set_pixelation_strength(strength: float):
	pixelation_strength = clamp(strength, 0.0, 4.0)
	apply_render_scale()


func set_pixelation_strength_raw(strength: float):
	actual_pixelation_strength = clamp(strength, 0.1, 10.0)
	apply_render_scale()


func set_dither_intensity(intensity: float):
	dither_intensity = clamp(intensity, 0.0, 1.0)
	update_post_processing()


func set_color_levels(levels: int):
	color_levels = clamp(levels, 2, 2560)
	update_post_processing()


func _update_pixelation_only():

	if pixelation_strength == 0.0:
		RenderingServer.global_shader_parameter_set("resolution", Vector2(window_size))
	else:
		var pixel_resolution = base_resolution / actual_pixelation_strength
		RenderingServer.global_shader_parameter_set("resolution", pixel_resolution)


func update_post_processing():
	_update_base_resolution()


	RenderingServer.global_shader_parameter_set("dither_amount", dither_intensity)
	RenderingServer.global_shader_parameter_set("color_depth", float(color_levels))


func apply_graphics_preset(preset_name: String):
	if not graphics_presets.has(preset_name):
		push_warning("Unknown preset: " + preset_name)
		return

	if preset_name == "low" or preset_name == "potato":
		_toggle_shadows(false)
		_adjust_maw_red_glow(false)
	else:
		_toggle_shadows(true)
		_adjust_maw_red_glow(true)

	# Smooth volumetric fog resolution on Android without 4x voxel thermal spike:
	# 48x48 on flagship (clean red halo above the Pit!), 32x32 on mid/low GPUs
	if not OS.has_feature("android"):
		RenderingServer.environment_set_volumetric_fog_volume_size(64, 64)
	elif ResourceWarmer != null and ResourceWarmer.has_method("is_flagship_gpu") and ResourceWarmer.is_flagship_gpu():
		RenderingServer.environment_set_volumetric_fog_volume_size(48, 48)
	else:
		RenderingServer.environment_set_volumetric_fog_volume_size(32, 32)

	# Mode Potato: low-end CPU optimizations (30 Hz physics solo, 60 Hz locked in Co-op LAN to prevent physics desync)
	var vp_root := get_viewport()
	var in_coop: bool = Net != null and Net.in_session()
	if preset_name == "potato":
		Engine.physics_ticks_per_second = 60 if in_coop else 30
		Engine.max_physics_steps_per_frame = 4 if in_coop else 2
		if vp_root:
			vp_root.mesh_lod_threshold = 8.0
	else:
		Engine.physics_ticks_per_second = 60
		Engine.max_physics_steps_per_frame = 4 if OS.has_feature("android") else 8
		if vp_root:
			vp_root.mesh_lod_threshold = 1.0

	current_preset = preset_name
	var preset = graphics_presets[preset_name]


	var viewport = get_viewport()

	if not viewport:
		return


	apply_quality_extras()


	var is_gl3 := is_opengl3_compat()
	for world_env in get_tree().get_nodes_in_group("WorldEnvironment"):
		if world_env and world_env.environment:
			var env = world_env.environment
			if is_gl3:
				if not env.has_meta("base_ambient_energy"):
					env.set_meta("base_ambient_energy", env.ambient_light_energy)
				var base_amb: float = float(env.get_meta("base_ambient_energy"))
				# OpenGL ES 3 has no volumetric fog / SSAO / SSIL / SDFGI:
				# Keep standard depth fog ON across all presets & lift ambient light when shadows are ON (Medium/High)
				env.ssao_enabled = false
				env.ssil_enabled = false
				env.sdfgi_enabled = false
				env.volumetric_fog_enabled = false
				env.fog_enabled = true
				env.glow_enabled = preset.glow
				env.adjustment_enabled = preset.adjustment
				env.ambient_light_energy = maxf(base_amb, 0.58) if (preset_name == "medium" or preset_name == "high") else base_amb
			else:
				env.ssao_enabled = preset.ssao and (thermal_guard_stage < 1)
				env.ssil_enabled = preset.ssil
				env.glow_enabled = preset.glow
				env.volumetric_fog_enabled = preset.volumetric_fog
				env.fog_enabled = preset.fog
				env.sdfgi_enabled = preset.sdfgi
				env.adjustment_enabled = preset.adjustment

	_apply_shadow_settings(preset)
	print("[Graphics] Applied preset: ", preset_name, " (render scale: ", render_scale, ")")


func _apply_shadow_settings(preset: Dictionary):
	var dir_size: int = preset.directional_shadow_size
	var pos_size: int = preset.positional_shadow_size
	if OS.has_feature("android"):
		dir_size = mini(dir_size, 2048)
		pos_size = mini(pos_size, 2048)

	RenderingServer.directional_shadow_atlas_set_size(
		dir_size, 
		preset.directional_shadow_16_bits

	)

	var shadow_filter = _get_shadow_filter_enum(preset.directional_shadow_filter)
	RenderingServer.directional_soft_shadow_filter_set_quality(shadow_filter)


	var viewport = get_viewport()

	if viewport:
		var world_3d = viewport.get_world_3d()

		if world_3d:
			RenderingServer.positional_soft_shadow_filter_set_quality(
				_get_shadow_filter_enum(preset.positional_shadow_filter)

			)

			viewport.positional_shadow_atlas_size = pos_size
			viewport.positional_shadow_atlas_16_bits = preset.positional_shadow_16_bits

			viewport.positional_shadow_atlas_quad_0 = preset.positional_quadrant_subdiv[0]
			viewport.positional_shadow_atlas_quad_1 = preset.positional_quadrant_subdiv[1]
			viewport.positional_shadow_atlas_quad_2 = preset.positional_quadrant_subdiv[2]
			viewport.positional_shadow_atlas_quad_3 = preset.positional_quadrant_subdiv[3]


func _get_shadow_filter_enum(filter_name: String) -> int:
	match filter_name:
		"hard":
			return RenderingServer.SHADOW_QUALITY_HARD

		"pcf5":
			return RenderingServer.SHADOW_QUALITY_SOFT_LOW

		"pcf13":
			return RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM

		"pcf_ultra":
			return RenderingServer.SHADOW_QUALITY_SOFT_ULTRA

		_:
			return RenderingServer.SHADOW_QUALITY_HARD


func save_graphics_settings():
	var config = ConfigFile.new()
	config.set_value("graphics", "psx_enabled", psx_enabled)
	config.set_value("graphics", "preset", current_preset)
	config.set_value("graphics", "render_scale", render_scale)
	config.set_value("graphics", "quality_preset_index", quality_preset_index)
	config.set_value("graphics", "pixelation_strength", pixelation_strength)
	config.set_value("graphics", "dither_intensity", dither_intensity)
	config.set_value("graphics", "color_levels", color_levels)
	config.set_value("graphics", "window_size", window_size)
	config.set_value("graphics", "window_mode", DisplayServer.window_get_mode())
	config.set_value("graphics", "fov", fov_value)
	config.set_value("graphics", "fps_limit", fps_limit_choice)
	config.set_value("graphics", "brightness", brightness)
	config.set_value("graphics", "vsync", vsync_enabled)
	config.set_value("graphics", "fill_screen", fill_screen)
	config.set_value("graphics", "aa_mode", aa_mode)
	config.set_value("graphics", "upscaling_mode", upscaling_mode)
	config.set_value("graphics", "anisotropic_level", anisotropic_level)
	config.set_value("graphics", "retro_target_height", retro_target_height)
	config.set_value("graphics", "show_perf_hud", show_perf_hud)
	config.set_value("graphics", "touch_controls_mode", touch_controls_mode)
	config.set_value("graphics", "lsfg_multiplier", lsfg_multiplier)
	config.set_value("graphics", "lsfg_flow_scale", lsfg_flow_scale)
	config.set_value("graphics", "thermal_guard_enabled", thermal_guard_enabled)
	config.set_value("graphics", "thermal_guard_v2", true)
	config.set_value("graphics", "flip_screen_180", flip_screen_180)
	config.set_value("graphics", "haptics_enabled", haptics_enabled)
	config.set_value("graphics", "hud_theme_index", hud_theme_index)
	config.save("user://graphics_settings.cfg")
	save_lsfg_bootstrap_config()
	print("Graphics settings saved - Window: ", window_size, " Render scale: ", render_scale)


func load_graphics_settings():
	var config = ConfigFile.new()
	var is_android: bool = OS.has_feature("android")
	var default_fps: int = 60

	if config.load("user://graphics_settings.cfg") == OK:
		psx_enabled = config.get_value("graphics", "psx_enabled", true)
		current_preset = config.get_value("graphics", "preset", "low" if is_android else "medium")
		render_scale = config.get_value("graphics", "render_scale", 0.33 if is_android else 1.0)
		if is_android:
			render_scale = min(render_scale, 1.0)
		pixelation_strength = config.get_value("graphics", "pixelation_strength", 0.8)
		dither_intensity = config.get_value("graphics", "dither_intensity", 0.75)
		color_levels = config.get_value("graphics", "color_levels", 256)
		fov_value = config.get_value("graphics", "fov", 70.0)
		fps_limit_choice = config.get_value("graphics", "fps_limit", default_fps)
		brightness = config.get_value("graphics", "brightness", 1.0)
		vsync_enabled = config.get_value("graphics", "vsync", true)
		fill_screen = config.get_value("graphics", "fill_screen", true)
		aa_mode = config.get_value("graphics", "aa_mode", 0)
		upscaling_mode = config.get_value("graphics", "upscaling_mode", 0)
		quality_preset_index = clampi(config.get_value("graphics", "quality_preset_index", 5 if is_android else 0), 0, 5)
		if quality_preset_index < 5:
			var q_scales := get_scales_for_upscaler(upscaling_mode)
			render_scale = float(q_scales[quality_preset_index])
		anisotropic_level = config.get_value("graphics", "anisotropic_level", 4)
		retro_target_height = config.get_value("graphics", "retro_target_height", 720.0 if is_android else 360.0)
		show_perf_hud = config.get_value("graphics", "show_perf_hud", false)
		touch_controls_mode = config.get_value("graphics", "touch_controls_mode", 0)
		lsfg_multiplier = config.get_value("graphics", "lsfg_multiplier", 0)
		lsfg_flow_scale = clampf(float(config.get_value("graphics", "lsfg_flow_scale", 0.65)), 0.5, 1.0)
		thermal_guard_enabled = bool(config.get_value("graphics", "thermal_guard_enabled", false))
		flip_screen_180 = bool(config.get_value("graphics", "flip_screen_180", false))
		haptics_enabled = bool(config.get_value("graphics", "haptics_enabled", true))
		hud_theme_index = clampi(int(config.get_value("graphics", "hud_theme_index", 0)), 0, HUD_THEME_COLORS.size() - 1)
		apply_perf_hud()
		apply_screen_flip()
		apply_fill_screen()
		apply_quality_extras()
		apply_vsync()
		apply_fps_limit()
		apply_psx_toggle(psx_enabled)

		window_size = config.get_value("graphics", "window_size", Vector2i(1920, 1080))
		if not is_android:
			var saved_window_mode = config.get_value("graphics", "window_mode", DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_mode(saved_window_mode)
			set_window_size(window_size)

		await get_tree().process_frame


		apply_graphics_preset(current_preset)
		apply_brightness()

		settings_loaded = true
		print("Graphics settings loaded - Window: ", window_size, " Render scale: ", render_scale, " Preset: ", current_preset)
	else:
		if is_android:
			apply_auto_gpu_profile(false)
		else:
			current_preset = _detect_first_run_preset()
			fps_limit_choice = default_fps
			fill_screen = true
			apply_fill_screen()
			window_size = Vector2i(1920, 1080)
			DisplayServer.window_set_size(window_size)

		await get_tree().process_frame

		apply_graphics_preset(current_preset)
		apply_render_scale()
		apply_quality_extras()
		_update_base_resolution()
		update_post_processing()
		apply_vsync()
		apply_fps_limit()
		apply_brightness()
		if is_android:
			save_graphics_settings()
		settings_loaded = true
		print("No saved settings, applied auto GPU profile: ", current_preset, " upscaler=", upscaling_mode, " scale=", render_scale)


func on_resolution_changed(new_size: Vector2i):
	"Called when window size changes"
	window_size = new_size
	apply_render_scale()


func set_thermal_guard_stage(stage: int, emergency: bool = false) -> void :
	stage = clampi(stage, 0, 2)
	if stage == thermal_guard_stage and emergency == thermal_guard_emergency:
		return
	var prev_stage := thermal_guard_stage
	thermal_guard_stage = stage
	thermal_guard_emergency = emergency and stage >= 2
	thermal_guard_active = stage > 0

	# Stage 1+: disable SSAO & lower volumetric fog froxels to 24x24 (keeps red Pit halo & shadows!)
	var preset: Dictionary = graphics_presets.get(current_preset, graphics_presets["low"])
	for world_env in get_tree().get_nodes_in_group("WorldEnvironment"):
		if world_env and world_env.environment:
			world_env.environment.ssao_enabled = bool(preset.get("ssao", false)) and (stage < 1)
	if stage >= 1:
		RenderingServer.environment_set_volumetric_fog_volume_size(24, 24)
	elif not OS.has_feature("android"):
		RenderingServer.environment_set_volumetric_fog_volume_size(64, 64)
	elif ResourceWarmer != null and ResourceWarmer.has_method("is_flagship_gpu") and ResourceWarmer.is_flagship_gpu():
		RenderingServer.environment_set_volumetric_fog_volume_size(48, 48)
	else:
		RenderingServer.environment_set_volumetric_fog_volume_size(32, 32)

	# Stage 2: gently trim render_scale by -12% (min 0.40) and cap FPS; restore when dropping back < 2
	if stage >= 2 and prev_stage < 2:
		if _thermal_saved_scale < 0.0:
			_thermal_saved_scale = render_scale
		render_scale = maxf(0.40, _thermal_saved_scale - 0.12)
		apply_render_scale()
	elif stage < 2 and _thermal_saved_scale > 0.0:
		render_scale = _thermal_saved_scale
		_thermal_saved_scale = -1.0
		apply_render_scale()

	apply_fps_limit()


func apply_fps_limit():
	if _app_paused:
		Engine.max_fps = 15
		return
	# Rescue guard: prevent accidental sub-20 FPS lock (e.g. from v1.2.1 OptionButton ID=5 bug)
	if fps_limit_choice > 0 and fps_limit_choice < 20:
		fps_limit_choice = 60
	var target_fps: int = fps_limit_choice
	# On Android with VSYNC_MAILBOX, uncapped max_fps=0 spins CPU/GPU at 100% discarding frames -> cap to panel Hz!
	if OS.has_feature("android") and target_fps == 0 and vsync_enabled:
		var hz := int(round(DisplayServer.screen_get_refresh_rate()))
		target_fps = hz if (hz >= 40 and hz <= 240) else 60
	# Cool down phone in Main/Pause menus when LSFG is not active
	if OS.has_feature("android") and _menu_throttled and lsfg_multiplier < 2:
		target_fps = 45 if target_fps == 0 else mini(target_fps, 45)
	# Smart Thermal Guard Stage 2 FPS governor (prevents 90-95°C runaway!)
	if thermal_guard_stage >= 2:
		var tcap := 48 if thermal_guard_emergency else 60
		target_fps = tcap if target_fps == 0 else mini(target_fps, tcap)
	Engine.max_fps = target_fps
	# v1.5.8: At <= 35 FPS in Solo on Android (e.g. 30 FPS on 60Hz), match physics to 30 Hz so each frame
	# runs 1 smooth physics step instead of 2 back-to-back CPU bursts that spike DVFS to the Prime core (+7°C)!
	if OS.has_feature("android"):
		var in_coop: bool = Net != null and Net.in_session()
		if not in_coop and target_fps > 0 and target_fps <= 35:
			Engine.physics_ticks_per_second = 30
			Engine.max_physics_steps_per_frame = 2
		elif current_preset != "potato":
			Engine.physics_ticks_per_second = 60
			Engine.max_physics_steps_per_frame = 4
		apply_vsync()


func get_gpu_compat_mode() -> String:
	var p := "user://gpu_compat.cfg"
	if FileAccess.file_exists(p):
		for line in FileAccess.get_file_as_string(p).split("\n"):
			var t := line.strip_edges()
			if t.begins_with("mode="):
				var v := t.substr(5).strip_edges().to_lower()
				if v in ["auto", "vulkan", "opengl3"]:
					return v
	return "auto"


func set_gpu_compat_mode(mode: String) -> void :
	var m := mode.to_lower()
	if not (m in ["auto", "vulkan", "opengl3"]):
		m = "auto"
	var f := FileAccess.open("user://gpu_compat.cfg", FileAccess.WRITE)
	if f:
		f.store_line("mode=" + m)
		f.close()


func _check_legacy_mali_compat() -> void :
	if RenderingServer.get_rendering_device() == null:
		return # Already running OpenGL ES 3 compatibility renderer!
	var gpu := RenderingServer.get_video_adapter_name().to_lower()
	var is_legacy := false
	for kw in ["mali-g5", "mali-g6", "mali-g72", "mali-g76", "mali-g77", "mali-g78", "mali-t", "powervr", "img bxm"]:
		if gpu.contains(kw):
			is_legacy = true
			break
	if not is_legacy:
		return
	var p := "user://gpu_compat.cfg"
	if FileAccess.file_exists(p):
		var txt := FileAccess.get_file_as_string(p)
		if txt.contains("mode=vulkan"):
			return # User explicitly forced Vulkan
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f:
		f.store_line("mode=opengl3")
		f.close()
		print("[Graphics] Legacy Mali/PowerVR GPU (%s) detected -> saved OpenGL ES 3 compat mode" % gpu)


func apply_vsync():
	if vsync_enabled:
		if OS.has_feature("android"):
			var gpu := RenderingServer.get_video_adapter_name().to_lower()
			var hz := int(round(DisplayServer.screen_get_refresh_rate()))
			var capped_below_hz := (fps_limit_choice > 0 and hz >= 40 and fps_limit_choice < hz)
			var use_fifo := (RenderingServer.get_rendering_device() == null) or gpu.contains("mali") or gpu.contains("powervr") or capped_below_hz
			if use_fifo:
				# Standard blocking FIFO V-Sync avoids spin-wait CPU heat when FPS < Hz (e.g. 30 FPS on 60Hz) and Mali/PowerVR bugs
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
			else:
				# Use VSYNC_MAILBOX on Qualcomm Adreno / Xclipse at full refresh rate
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_MAILBOX)
		else:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func apply_fill_screen():
	var win := get_window()
	if not win:
		return
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if fill_screen else Window.CONTENT_SCALE_ASPECT_KEEP
	apply_render_scale()


func apply_quality_extras():
	var viewport := get_viewport()
	if not viewport:
		return
	# Temporal upscalers (FSR 2.2 = 2, SGSR v2 = 4) handle antialiasing natively -> force MSAA/FXAA OFF
	var effective_aa := 0 if (not psx_enabled and upscaling_mode in [2, 4]) else aa_mode
	match effective_aa:
		1: # FXAA (fast, zero VRAM overhead)
			viewport.msaa_3d = Viewport.MSAA_DISABLED
			viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		2: # MSAA 2x
			viewport.msaa_3d = Viewport.MSAA_2X
			viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		3: # MSAA 4x
			viewport.msaa_3d = Viewport.MSAA_4X
			viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		_:
			viewport.msaa_3d = Viewport.MSAA_DISABLED
			viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.anisotropic_filtering_level = clampi(anisotropic_level, 0, 4) as Viewport.AnisotropicFiltering


func apply_psx_toggle(enabled):
	psx_enabled = enabled

	for meshPost in get_tree().get_nodes_in_group("retro"):
		meshPost.visible = enabled

	if enabled:
		pixelation_strength = PSX_PIXELATION
		set_dither_intensity(PSX_DITHER)
		set_color_levels(PSX_COLOR_DEPTH)
	else:
		set_dither_intensity(NO_PSX_DITHER)
		set_color_levels(NO_PSX_COLOR_DEPTH)

	apply_render_scale()


func apply_brightness():

	for world_env in get_tree().get_nodes_in_group("WorldEnvironment"):
		if world_env and world_env.environment:
			var env = world_env.environment
			env.tonemap_exposure = brightness


func _toggle_shadows(state: bool) -> void :
	if not state:

		if _shadowed_lights.is_empty():
			var stack: Array[Node] = [get_tree().root]

			while not stack.is_empty():
				var node: Node = stack.pop_back()
				stack.append_array(node.get_children())

				if node is Light3D and node.shadow_enabled:
					node.shadow_enabled = false
					_shadowed_lights.append(node)

			print("[Census] shadows OFF on %d lights" % _shadowed_lights.size())
		else:

			var new_lights_found: = false
			var stack: Array[Node] = [get_tree().root]

			while not stack.is_empty():
				var node: Node = stack.pop_back()
				stack.append_array(node.get_children())

				if node is Light3D and node.shadow_enabled:
					if node not in _shadowed_lights:
						node.shadow_enabled = false
						_shadowed_lights.append(node)
						new_lights_found = true

			if new_lights_found:
				print("[Census] shadows OFF on %d lights (%d new found)" % [_shadowed_lights.size(), _shadowed_lights.size()])
	else:
		for l in _shadowed_lights:
			if is_instance_valid(l):
				l.shadow_enabled = true
		_shadowed_lights.clear()
		# Always enforce Android shadow distance-fade on ALL active Omni/Spot lights (even when booting directly in Medium/High!)
		if OS.has_feature("android"):
			var stack: Array[Node] = [get_tree().root]
			var faded_cnt := 0
			while not stack.is_empty():
				var node: Node = stack.pop_back()
				stack.append_array(node.get_children())
				if (node is OmniLight3D or node is SpotLight3D) and (node as Light3D).shadow_enabled:
					var dl := node as Light3D
					# v1.5.9: Tight shadow bias (0.01 / normal 0.35) keeps thin broom shadows 100% solid & visible!
					dl.shadow_bias = 0.01
					dl.shadow_normal_bias = 0.35
					if dl.is_in_group("maw_light"):
						# Never fade out the iconic red Pit halo light!
						dl.distance_fade_enabled = false
						continue
					# Keep room lights visible across the entire 70m room (65m fade begin) and shadow fade at 32m
					# so player shadows NEVER freeze in place near the central yellow circle!
					dl.distance_fade_enabled = true
					dl.distance_fade_begin = maxf(dl.distance_fade_begin, 65.0)
					dl.distance_fade_shadow = 32.0
					dl.distance_fade_length = 15.0
					faded_cnt += 1
			print("[Census] Android distance-fade shadows enforced on %d lights" % faded_cnt)


func _detect_first_run_preset() -> String:
	if OS.has_feature("android"):
		return "low"

	var adapter_type: = RenderingServer.get_video_adapter_type()
	print("[Graphics] First run — adapter: ", RenderingServer.get_video_adapter_name(), " type: ", adapter_type)

	if adapter_type == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU:
		return "medium"

	return "low"


func _adjust_maw_red_glow(shadows_on: bool) -> void :
	var tree := get_tree()
	if tree == null:
		return
	for ml in tree.get_nodes_in_group("maw_light"):
		if ml is Light3D:
			(ml as Light3D).light_energy = 100.0 if shadows_on else 45.0


func get_touch_hud() -> CanvasLayer:
	if _touch_hud == null:
		_setup_touch_hud()
	return _touch_hud


func get_real_safe_insets(vp_sz: Vector2) -> Dictionary:
	# Returns exact per-device viewport insets {left, top, right, bottom, has_rounded_corners, max_corner_px}
	# Square-screen UDC phones (e.g. Nubia Z80 Ultra: corner=0, cutout=0) get crisp flush margins (6px)!
	# Rounded / punch-hole phones get exact hardware corner radius + display cutout clearance.
	var res := {
		"left": 6.0, "top": 6.0, "right": 6.0, "bottom": 6.0,
		"has_rounded_corners": false, "max_corner_px": 0.0,
	}
	if not OS.has_feature("android") or vp_sz.x <= 10.0 or vp_sz.y <= 10.0:
		return res
	var win_sz := Vector2(DisplayServer.window_get_size())
	var sx := vp_sz.x / win_sz.x if win_sz.x > 0.0 else 1.0
	var sy := vp_sz.y / win_sz.y if win_sz.y > 0.0 else 1.0

	var p := "user://pitt_display_insets.txt"
	if FileAccess.file_exists(p):
		var mt := int(FileAccess.get_modified_time(p))
		if mt != _display_insets_mtime or _display_insets_cache.is_empty():
			_display_insets_mtime = mt
			_display_insets_cache.clear()
			for line in FileAccess.get_file_as_string(p).split("\n"):
				var eq := line.find("=")
				if eq > 0:
					_display_insets_cache[line.substr(0, eq).strip_edges()] = int(line.substr(eq + 1).strip_edges())
		var dw := float(_display_insets_cache.get("win_w", 0))
		var dh := float(_display_insets_cache.get("win_h", 0))
		if dw > 0.0 and dh > 0.0:
			sx = vp_sz.x / dw
			sy = vp_sz.y / dh
		var cut_l := float(_display_insets_cache.get("cut_l", 0)) * sx
		var cut_t := float(_display_insets_cache.get("cut_t", 0)) * sy
		var cut_r := float(_display_insets_cache.get("cut_r", 0)) * sx
		var cut_b := float(_display_insets_cache.get("cut_b", 0)) * sy
		var c_tl := float(_display_insets_cache.get("c_tl", 0))
		var c_tr := float(_display_insets_cache.get("c_tr", 0))
		var c_bl := float(_display_insets_cache.get("c_bl", 0))
		var c_br := float(_display_insets_cache.get("c_br", 0))
		var max_c := maxf(maxf(c_tl, c_tr), maxf(c_bl, c_br))
		var rounded := max_c > 8.0
		var rc_l := maxf(c_tl, c_bl) * 0.40 * sx if rounded else 0.0
		var rc_r := maxf(c_tr, c_br) * 0.40 * sx if rounded else 0.0
		var rc_t := maxf(c_tl, c_tr) * 0.24 * sy if rounded else 0.0
		var rc_b := maxf(c_bl, c_br) * 0.24 * sy if rounded else 0.0
		var base_pad := 6.0
		res["left"] = clampf(maxf(base_pad, maxf(cut_l, rc_l)), base_pad, 110.0)
		res["top"] = clampf(maxf(base_pad, maxf(cut_t, rc_t)), base_pad, 72.0)
		res["right"] = clampf(maxf(base_pad, maxf(cut_r, rc_r)), base_pad, 110.0)
		res["bottom"] = clampf(maxf(base_pad, maxf(cut_b, rc_b)), base_pad, 64.0)
		res["has_rounded_corners"] = rounded
		res["max_corner_px"] = max_c
		return res

	# Fallback when native display insets file isn't available yet: trust DisplayServer.get_display_safe_area() only
	var safe := DisplayServer.get_display_safe_area()
	if win_sz.x > 0.0 and win_sz.y > 0.0 and safe.size.x > 0 and safe.size.y > 0:
		var sl := clampf(float(safe.position.x) * sx, 0.0, 110.0)
		var st := clampf(float(safe.position.y) * sy, 0.0, 72.0)
		var sr := clampf((win_sz.x - float(safe.end.x)) * sx, 0.0, 110.0)
		var sb := clampf((win_sz.y - float(safe.end.y)) * sy, 0.0, 64.0)
		res["left"] = maxf(6.0, sl)
		res["top"] = maxf(6.0, st)
		res["right"] = maxf(6.0, sr)
		res["bottom"] = maxf(6.0, sb)
		res["has_rounded_corners"] = (sl > 10.0 or sr > 10.0)
	return res


func detect_gpu_profile() -> Dictionary:
	# Automatic GPU tier detection:
	# - Tier 0 (<= POCO M8 Pro 5G / Adreno 810 & mid/low GPUs): Base config (Low + Retro PSX 720p)
	# - Tier 1 (High-End > POCO M8 Pro 5G): Medium + 50% (Qualcomm -> SGSR v2, Others -> FSR 2.2)
	# - Tier 2 (Ultra Flagship): Medium + 55% (Qualcomm -> SGSR v2, Others -> FSR 2.2)
	var gpu := RenderingServer.get_video_adapter_name().to_lower()
	var vendor := RenderingServer.get_video_adapter_vendor().to_lower()
	var model := OS.get_model_name().to_lower()
	var is_qualcomm := vendor.contains("qualcomm") or gpu.contains("adreno")
	var tier := 0

	if not OS.has_feature("android"):
		tier = 2 if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU else 0
	elif is_qualcomm:
		# Extract Adreno model number (e.g. "Adreno (TM) 830" -> 830, "Adreno 810" -> 810)
		var rx := RegEx.new()
		rx.compile("adreno[^0-9]*([0-9]{3,4})")
		var m := rx.search(gpu)
		var num := int(m.get_string(1)) if m else 0
		# POCO M8 Pro 5G = Adreno 810 (Snapdragon 7s Gen 4) -> Tier 0 (base config)
		# Above POCO M8 Pro 5G: Adreno 740/750/825 -> Tier 1; Adreno 830/840/850+ -> Tier 2
		if num >= 830:
			tier = 2
		elif num >= 820 or (num >= 740 and num < 800):
			tier = 1
		else:
			tier = 0
	else:
		# Non-Qualcomm GPUs: MediaTek (Immortalis/Mali), Samsung Exynos (Xclipse), Google Pixel (Tensor), Huawei (Maleoon)
		if gpu.contains("immortalis-g9") or gpu.contains("immortalis g9") \
			or gpu.contains("immortalis-g72") or gpu.contains("immortalis g72") \
			or gpu.contains("xclipse 95") or gpu.contains("xclipse 96") \
			or gpu.contains("dxt-48") or gpu.contains("dxt48"):
			tier = 2
		elif gpu.contains("immortalis-g715") or gpu.contains("immortalis g715") \
			or gpu.contains("mali-g720") or gpu.contains("mali-g925") \
			or gpu.contains("xclipse 94") or gpu.contains("maleoon 92") \
			or (gpu.contains("mali-g715") and (model.contains("pixel 8") or model.contains("pixel 9") or gpu.contains("mc11") or gpu.contains("mc12"))):
			tier = 1
		else:
			tier = 0

	# On OpenGL ES 3 compatibility renderer (auto or user-selected), disable heavy PSX dither & Vulkan-only upscalers
	if OS.has_feature("android") and is_opengl3_compat():
		var gl_scale := 0.55 if tier >= 1 else 0.45
		return {
			"tier": tier, "is_qualcomm": is_qualcomm, "preset": "low", "psx": false,
			"upscaling_mode": 0, "render_scale": gl_scale, "aniso": 2, "fps": 60,
			"label": "OpenGL ES 3 (Fast %d%%)" % int(round(gl_scale * 100.0))
		}

	if tier == 0:
		return {
			"tier": 0, "is_qualcomm": is_qualcomm, "preset": "low", "psx": true,
			"upscaling_mode": 0, "render_scale": 0.33, "aniso": 4, "fps": 60,
			"label": "Base (Low + Retro)"
		}
	var up_mode := 4 if is_qualcomm else 2 # Qualcomm -> SGSR v2 (4), Non-Qualcomm -> FSR 2.2 (2)
	var scale := 0.55 if tier >= 2 else 0.50
	return {
		"tier": tier, "is_qualcomm": is_qualcomm, "preset": "medium", "psx": false,
		"upscaling_mode": up_mode, "render_scale": scale, "aniso": 4, "fps": 60,
		"label": ("SGSR v2 %d%% (Medium)" if is_qualcomm else "FSR 2.2 %d%% (Medium)") % int(round(scale * 100.0))
	}


func apply_auto_gpu_profile(save_now: bool = true) -> bool:
	var old_lsfg := lsfg_multiplier
	var prof := detect_gpu_profile()
	current_preset = String(prof["preset"])
	psx_enabled = bool(prof["psx"])
	retro_target_height = 720.0 if OS.has_feature("android") else 360.0
	upscaling_mode = int(prof["upscaling_mode"])
	render_scale = float(prof["render_scale"])
	quality_preset_index = 5
	aa_mode = 0
	anisotropic_level = int(prof["aniso"])
	fps_limit_choice = int(prof["fps"])
	fov_value = 70.0
	brightness = 1.0
	vsync_enabled = true
	fill_screen = true
	lsfg_flow_scale = 0.65
	set_lsfg_multiplier(0)
	apply_graphics_preset(current_preset)
	apply_psx_toggle(psx_enabled)
	apply_render_scale()
	apply_quality_extras()
	apply_fps_limit()
	apply_brightness()
	apply_vsync()
	apply_fill_screen()
	if save_now:
		save_graphics_settings()
	print("[Graphics] Auto GPU profile applied: ", prof["label"], " (GPU=", RenderingServer.get_video_adapter_name(), ")")
	return lsfg_multiplier != old_lsfg


func reset_graphics_defaults() -> bool:
	return apply_auto_gpu_profile(true)


func apply_quick_profile(profile_id: int, lsfg_dll_ready: bool = false) -> bool:
	# Returns true if LSFG multiplier changed (requires restart on Android)
	var old_lsfg := lsfg_multiplier
	match profile_id:
		1: # Potato (Low-End CPU)
			apply_graphics_preset("potato")
			retro_target_height = 360.0
			apply_psx_toggle(true)
			upscaling_mode = 0
			aa_mode = 0
			anisotropic_level = 0
			render_scale = 0.50
			quality_preset_index = 4
			fps_limit_choice = 60
			set_lsfg_multiplier(0)
		2: # Battery Saver (60 FPS)
			apply_graphics_preset("low")
			retro_target_height = 720.0
			apply_psx_toggle(true)
			upscaling_mode = 0
			aa_mode = 0
			anisotropic_level = 4
			render_scale = 0.60
			quality_preset_index = 3
			fps_limit_choice = 60
			set_lsfg_multiplier(0)
		3: # Balanced (SGSR v2)
			apply_graphics_preset("medium")
			apply_psx_toggle(false)
			upscaling_mode = 4 # SGSR v2
			aa_mode = 0
			anisotropic_level = 4
			set_quality_preset(1) # Quality 67%
			fps_limit_choice = 60
			set_lsfg_multiplier(0)
		4: # Ultra 120 FPS (SGSR v2 + LSFG x2)
			apply_graphics_preset("high")
			apply_psx_toggle(false)
			upscaling_mode = 4 # SGSR v2
			aa_mode = 0
			anisotropic_level = 4
			set_quality_preset(2) # Balanced 59%
			fps_limit_choice = 60
			if lsfg_dll_ready:
				set_lsfg_multiplier(2)
			else:
				set_lsfg_multiplier(0)
		_:
			return false
	apply_render_scale()
	apply_quality_extras()
	apply_fps_limit()
	save_graphics_settings()
	return lsfg_multiplier != old_lsfg


func generate_bug_report() -> String:
	var app_ver: String = String(ProjectSettings.get_setting("application/config/version", "1.1.0"))
	var godot_ver: Dictionary = Engine.get_version_info()
	var lsfg_live := "N/A"
	var status_path := OS.get_environment("PITT_LSFG_STATUS_FILE")
	if status_path == "":
		status_path = OS.get_user_data_dir() + "/lsfg_status.txt"
	if FileAccess.file_exists(status_path):
		var sf := FileAccess.open(status_path, FileAccess.READ)
		if sf:
			lsfg_live = sf.get_as_text().strip_edges()
			sf.close()
	var lines := PackedStringArray([
		"=== P.I.T.T NATIVE BUG REPORT ===",
		"App Version: v%s" % app_ver,
		"Godot: %s" % String(godot_ver.get("string", "4.7.2")),
		"OS: %s %s" % [OS.get_name(), OS.get_version()],
		"Device Model: %s" % OS.get_model_name(),
		"CPU: %s (%d threads)" % [OS.get_processor_name(), OS.get_processor_count()],
		"GPU Adapter: %s (%s)" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor()],
		"API Version: %s" % RenderingServer.get_video_adapter_api_version(),
		"Screen: %s" % str(DisplayServer.screen_get_size()),
		"Locale: %s" % (LocalizationManager.get_locale() if LocalizationManager else "en"),
		"--- Graphics Settings ---",
		"Preset: %s | Retro PSX: %s (target_h=%d)" % [current_preset, str(psx_enabled), int(retro_target_height)],
		"Upscaler: %d | Render Scale: %d%% | AA: %d | Aniso: %d" % [upscaling_mode, int(round(render_scale * 100.0)), aa_mode, anisotropic_level],
		"FPS Limit: %d | VSync: %s | Fill Screen: %s" % [fps_limit_choice, str(vsync_enabled), str(fill_screen)],
		"LSFG Config: x%d | LSFG Live Status: %s" % [lsfg_multiplier, lsfg_live],
		"Touch Mode: %d | Perf HUD: %s" % [touch_controls_mode, str(show_perf_hud)],
		"=================================",
	])
	var report := "\n".join(lines)
	var f := FileAccess.open("user://pitt_bug_report.txt", FileAccess.WRITE)
	if f:
		f.store_string(report)
		f.close()
	DisplayServer.clipboard_set(report)
	return report
